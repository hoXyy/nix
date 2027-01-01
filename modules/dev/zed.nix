{
  config,
  lib,
  unstable,
  ...
}:
let
  plasma = config.my.desktop == "plasma";
in
{
  home-manager.users.hoxi = {
    programs.zed-editor = {
      enable = true;
      # FHS build so language servers Zed downloads itself (ty, ruff, eslint, ...) run on NixOS.
      package = unstable.zed-editor-fhs;

      # rust-analyzer, eslint, prettier, yaml, ruff and ty are built in.
      extensions = [
        "nix"
        "toml"
      ]
      ++ lib.optional plasma "github-theme";

      userSettings = {
        # DankShell is written by Dux, see modules/desktop/dux
        theme = if plasma then "GitHub Dark" else "DankShell Dark";
        buffer_font_family = "JetBrainsMono Nerd Font";
        ui_font_family = "JetBrainsMono Nerd Font";
        terminal.font_family = "JetBrainsMono Nerd Font";

        disable_ai = true;

        languages = {
          Nix.language_servers = [
            "nil"
            "!nixd"
          ];
          Python.language_servers = [
            "ty"
            "!basedpyright"
            "..."
          ];
        };

        lsp.nil.initialization_options.formatting.command = [ "nixfmt" ];
      };
    };
  };
}
