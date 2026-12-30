{ inputs, pkgs, ... }:
{
  home-manager.users.hoxi.home.packages =
    with inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
      claude-code
      claude-desktop
      t3code
      t3code-desktop
    ];
}
