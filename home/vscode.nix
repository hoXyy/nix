{ pkgs, unstable, ... }:
let
  marketplace =
    (pkgs.nix-vscode-extensions.forVSCodeVersion unstable.vscode-fhs.version).vscode-marketplace;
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
      ];

      userSettings = {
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
}
