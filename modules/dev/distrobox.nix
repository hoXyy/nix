{
  home-manager.users.hoxi =
    { config, lib, ... }:
    let
      # Inside a distrobox container, drop Nix-specific library paths that break the
      # distro's own apps, and put the container's /usr first with the host tools after.
      distroboxEnv = ''
        if [ -n "''${CONTAINER_ID:-}" ] && [ -z "''${__DBX_NIX_ENV_SOURCED:-}" ]; then
          export __DBX_NIX_ENV_SOURCED=1 ZSH_DISABLE_COMPFIX=true
          unset GDK_PIXBUF_MODULE_FILE GIO_EXTRA_MODULES GTK_PATH LD_LIBRARY_PATH QML2_IMPORT_PATH QT_PLUGIN_PATH
          export XDG_DATA_DIRS="/usr/local/share:/usr/share''${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}"
          export PATH="$PATH:$HOME/.local/bin:${config.home.profileDirectory}/bin:/run/current-system/sw/bin"
        fi
      '';
    in
    {
      # Distrobox: other distros in Podman containers, for software that won't run on NixOS.
      programs.distrobox = {
        enable = true;
        settings = {
          DBX_CONTAINER_CLEAN_PATH = "1";
          # Share the host's Nix store and link the host's system profile into each
          # container, so the NixOS zsh and its tools work inside.
          container_additional_volumes = "/nix/store:/nix/store:ro";
          container_init_hook = lib.concatStringsSep "; " (
            [ "mkdir -p /etc/profiles" ]
            ++ map (p: "ln -sfnT /run/host${p} ${p} || :") [
              "/etc/static"
              "/etc/profiles/per-user"
              "/run/current-system"
            ]
          );
        };
      };
      programs.zsh.envExtra = distroboxEnv;

      # Apps exported from containers (`distrobox-export`) get a /nix/store path to distrobox
      # baked into their .desktop file, which breaks after an update. Point them at the profile.
      home.activation.distroboxDesktopEntries = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        { grep -lsE '/nix/store/[a-z0-9]{32}-distrobox-' ${config.xdg.dataHome}/applications/*.desktop || :; } | while read -r f; do
          run sed -i -E 's|/nix/store/[a-z0-9]{32}-distrobox-[^/]+/bin/|${config.home.profileDirectory}/bin/|g' "$f"
        done
      '';

      home.shellAliases = {
        db = "distrobox";
        dbe = "distrobox enter";
      };
    };
}
