{
  # nix-index with a prebuilt weekly database from nix-index-database (the module
  # itself is added in flake.nix). Gives `nix-locate`, zsh's "command not found:
  # provided by ..." hint, and `, <command>` to run something without installing it.
  programs.nix-index-database.comma.enable = true;
}
