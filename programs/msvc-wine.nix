{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.msvc-wine;
in
{
  options.programs.msvc-wine = {
    enable = lib.mkEnableOption ''
      MSVC under Wine (msvc-wine), with the CMake toolchains, vcpkg triplets and
      msvc-*-cmake / msvc-vcpkg wrappers from the AUR msvc-wine-git package.
      Requires nixpkgs.config.microsoftVisualStudioLicenseAccepted = true
    '';

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../pkgs/msvc-wine { };
      defaultText = lib.literalExpression "pkgs.callPackage ../pkgs/msvc-wine { }";
      description = "The msvc-wine package to use.";
    };

    optSymlink = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Make /opt/msvc a symlink to the installation, the path the AUR package
        uses, so it can be referenced from IDE / project configs.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    systemd.tmpfiles.rules = lib.mkIf cfg.optSymlink [
      "L+ /opt/msvc - - - - ${cfg.package}/opt/msvc"
    ];
  };
}
