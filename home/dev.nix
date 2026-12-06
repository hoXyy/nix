{ pkgs, llm-agents, ... }:

let
  clangToolsUnwrapped =
    pkgs.runCommand "clang-tools-unwrapped-${pkgs.llvmPackages_22.clang-unwrapped.version}" { }
      ''
        mkdir -p $out/bin
        for tool in clangd clang-tidy clang-format; do
          ln -s ${pkgs.llvmPackages_22.clang-unwrapped}/bin/$tool $out/bin/$tool
        done
      '';

  llmAgentsPackages = llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  home.packages = with pkgs; [
    clangToolsUnwrapped
    rustup
    gcc
    gnumake
    ninja
    cmake
    llmAgentsPackages.claude-code
    llmAgentsPackages.claude-desktop
    fnm
    llmAgentsPackages.t3code
    llmAgentsPackages.t3code-desktop
    gh
    bruno
  ];

  # Auto-load a project's dev shell / .envrc on cd; nix-direnv caches it.
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };
}
