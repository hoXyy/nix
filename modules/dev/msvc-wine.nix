{ pkgs, ... }:
let
  msvc-wine = pkgs.callPackage ../../pkgs/msvc-wine { };
in
{
  # MSVC under Wine (msvc-wine), with the CMake toolchains, vcpkg triplets and
  # msvc-*-cmake / msvc-vcpkg wrappers from the AUR msvc-wine-git package.
  nixpkgs.config.microsoftVisualStudioLicenseAccepted = true;
  environment.systemPackages = [ msvc-wine ];

  # The path the AUR package uses, so it can be referenced from IDE / project configs.
  systemd.tmpfiles.rules = [ "L+ /opt/msvc - - - - ${msvc-wine}/opt/msvc" ];
}
