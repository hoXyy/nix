{ pkgs, ... }:
let
  clangToolsUnwrapped =
    pkgs.runCommand "clang-tools-unwrapped-${pkgs.llvmPackages_22.clang-unwrapped.version}" { }
      ''
        mkdir -p $out/bin
        for tool in clangd clang-tidy clang-format; do
          ln -s ${pkgs.llvmPackages_22.clang-unwrapped}/bin/$tool $out/bin/$tool
        done
      '';
in
{
  home-manager.users.hoxi = {
    home.packages = with pkgs; [
      # C / C++
      clangToolsUnwrapped
      gcc
      gnumake
      ninja
      cmake

      # Nix
      nil
      nixfmt

      rustup
      fnm
      python3
      uv # Python versions and packages per project, like fnm for Node
      android-tools
      bruno
    ];

    # Auto-load a project's dev shell / .envrc on cd; nix-direnv caches it.
    programs.direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
    };
  };
}
