{
  pkgs,
  livesplit-one-gtk,
  ...
}:

let
  livesplit-one-gtk-pkg = livesplit-one-gtk.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  environment.systemPackages = [ livesplit-one-gtk-pkg ];

  # Auto splitters read the game's memory, which kernel.yama.ptrace_scope = 1 only
  # allows for processes LiveSplit started itself. Instead of relaxing ptrace_scope
  # system-wide, grant CAP_SYS_PTRACE to LiveSplit's autosplitter helper alone.
  #
  # LiveSplit looks for the helper in /run/wrappers/bin first and itself runs
  # unprivileged, so desktop portals (file dialogs, color scheme) keep working.
  security.wrappers.livesplit-autosplitter = {
    source = "${livesplit-one-gtk-pkg}/lib/livesplit-one-gtk/livesplit-autosplitter";
    capabilities = "cap_sys_ptrace+p";
    owner = "root";
    group = "root";
  };
}
