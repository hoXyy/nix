{
  pkgs,
  livesplit-one-gtk,
  ...
}:

let
  livesplit-one-gtk-pkg = livesplit-one-gtk.packages.${pkgs.stdenv.hostPlatform.system}.default;

  # With CAP_SYS_PTRACE in its permitted set, xdg-desktop-portal can't open
  # /proc/<pid>/root to identify LiveSplit and denies every portal call, so
  # libadwaita never learns the system color scheme and uses its default.
  # Force dark instead (no live switching, but nothing else gets it either).
  livesplit-themed = pkgs.runCommand "livesplit-one-gtk-themed" {
    nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
  } ''
    makeBinaryWrapper ${livesplit-one-gtk-pkg}/bin/livesplit-one-gtk $out/bin/livesplit-one-gtk \
      --set ADW_DEBUG_COLOR_SCHEME prefer-dark
  '';
in
{
  environment.systemPackages = [ livesplit-one-gtk-pkg ];

  # Auto splitters read the game's memory, which kernel.yama.ptrace_scope = 1 only
  # allows for processes LiveSplit started itself. Grant CAP_SYS_PTRACE to LiveSplit
  # alone instead of relaxing ptrace_scope system-wide.
  #
  # The wrapper lands in /run/wrappers/bin, which comes first on PATH, so the desktop
  # entry's `Exec=livesplit-one-gtk` picks it up. It raises the capability as an
  # ambient one, so it survives the GTK wrapper script's exec into the real binary.
  security.wrappers.livesplit-one-gtk = {
    source = "${livesplit-themed}/bin/livesplit-one-gtk";
    capabilities = "cap_sys_ptrace+ep";
    owner = "root";
    group = "root";
  };
}
