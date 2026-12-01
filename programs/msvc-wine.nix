{
  config,
  lib,
  pkgs,
  unstable,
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
      # Wine from unstable: in nixpkgs 26.05, wine 11.0 ships wine-mono 10.0.0
      # while it requires 10.4.1, so creating a prefix hangs on a "download
      # Mono?" dialog. Unstable pairs it with the right Mono.
      default = pkgs.callPackage ../pkgs/msvc-wine {
        wine = unstable.wineWow64Packages.stableFull;
      };
      defaultText = lib.literalExpression "pkgs.callPackage ../pkgs/msvc-wine { wine = unstable.wineWow64Packages.stableFull; }";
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
