{
  config,
  inputs,
  lib,
  pkgs,
  unstable,
  ...
}:
let
  plasma = config.my.desktop == "plasma";
  homeDirectory = config.users.users.hoxi.home;
  marketplace =
    (pkgs.nix-vscode-extensions.forVSCodeVersion unstable.vscode-fhs.version).vscode-marketplace;

  # Only used with Dux, so under niri.
  # Dux rewrites the theme when the wallpaper changes, but extensions installed by Nix are
  # read-only. So the theme files in this one are links to where Dux writes them: a folder
  # it takes for its extension, because of the name.
  themeDir = ".vscode/extensions/danklinux.dms-theme-output";
  duxTheme = pkgs.vscode-utils.buildVscodeExtension {
    pname = "dux-vscode-theme";
    version = "0.0.3";
    src = "${inputs.dms}/quickshell/matugen/dms-theme.vsix";
    vscodeExtPublisher = "danklinux";
    vscodeExtName = "dms-theme";
    vscodeExtUniqueId = "danklinux.dms-theme";
    postInstall = ''
      for theme in $out/$installPrefix/themes/*.json; do
        ln -sf "${homeDirectory}/${themeDir}/themes/$(basename "$theme")" "$theme"
      done
    '';
    dontCheckForBrokenSymlinks = true;
  };
in
{
  nixpkgs.overlays = [ inputs.nix-vscode-extensions.overlays.default ];

  home-manager.users.hoxi = {
    programs.vscode = {
      enable = true;
      mutableExtensionsDir = true;
      package = unstable.vscode-fhs;
      profiles.default = {
        extensions = with marketplace; [
          jnoortheen.nix-ide
          rust-lang.rust-analyzer
          dbaeumer.vscode-eslint
          charliermarsh.ruff
          astral-sh.ty
          esbenp.prettier-vscode
          github.vscode-github-actions
          livesplit.splitscript
          redhat.vscode-yaml
          tamasfe.even-better-toml
          (if plasma then github.github-vscode-theme else duxTheme)
        ];

        userSettings = {
          "workbench.colorTheme" = if plasma then "GitHub Dark" else "Dynamic Base16 DankShell (Dark)";
          "workbench.experimental.modernUI" = false;

          "editor.fontFamily" = "'JetBrainsMono Nerd Font', monospace";
          "editor.fontLigatures" = true;
          "terminal.integrated.fontFamily" = "'JetBrainsMono Nerd Font'";

          "chat.disableAIFeatures" = true;

          "nix.enableLanguageServer" = true;
          "nix.serverPath" = "nil";
          "nix.serverSettings" = {
            nil.formatting.command = [ "nixfmt" ];
          };
        };
      };
    };

    # Has to exist for Dux to write the theme
    home.file = lib.mkIf (!plasma) { "${themeDir}/themes/.keep".text = ""; };
  };
}
