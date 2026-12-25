{
  config,
  pkgs,
  unstable,
  ...
}:
let
  marketplace =
    (pkgs.nix-vscode-extensions.forVSCodeVersion unstable.vscode-fhs.version).vscode-marketplace;

  # niri + Noctalia only (for Plasma, swap the commented-out lines below).
  # Noctalia rewrites the theme when the wallpaper changes, but extensions installed by Nix
  # are read-only. So the theme file in this one is a link to where Noctalia writes it.
  themeFile = "${config.xdg.dataHome}/noctalia-vscode/theme.json";
  noctaliaTheme = marketplace.noctalia.noctaliatheme.overrideAttrs {
    postInstall = "ln -sf ${themeFile} $out/$installPrefix/themes/NoctaliaTheme-color-theme.json";
    dontCheckForBrokenSymlinks = true;
  };
  themeTemplate = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/noctalia-dev/community-templates/b5b2a09bc7dc81f68548d95631233b02105f9b28/vscode/vscode.json";
    hash = "sha256-+ttwrR5teOo4vIth6oumaC/zbCI8xWCYN7uilzAebC8=";
  };
in
{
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
        noctaliaTheme
        # github.github-vscode-theme # Plasma
      ];

      userSettings = {
        "workbench.colorTheme" = "NoctaliaTheme";
        # "workbench.colorTheme" = "GitHub Dark"; # Plasma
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

  programs.noctalia.settings.theme.templates.user.vscode = {
    input_path = "${themeTemplate}";
    output_path = themeFile;
  };
}
