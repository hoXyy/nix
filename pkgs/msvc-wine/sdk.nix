# The MSVC toolchain + Windows SDK, downloaded and unpacked by msvc-wine's
# vsdownload.py and post-processed by its install.sh.
#
# This is a fixed-output derivation: it is pinned to one Visual Studio
# installer manifest (every payload in it is sha256-verified by vsdownload.py),
# and its output contains no Nix store references, so wrapper scripts that
# need store paths live in ./default.nix instead.
#
# The result is NOT redistributable. It is only ever built locally.
{
  lib,
  config,
  stdenvNoCC,
  fetchurl,
  cacert,
  gitMinimal,
  msitools,
  perl,
  python3,

  src,
  architectures,
}:

let
  # To update: see ./README.md.
  vsVersion = "18.12.1";
  manifest = fetchurl {
    name = "VisualStudio-${vsVersion}.vsman";
    url = "https://download.visualstudio.microsoft.com/download/pr/646c5a89-4d3a-4f43-985e-9c4c6771f304/cc6841a1e5de4eadb9d1dec5c4d75dfe081c2e6b39981c220b6e69c50b557f39/VisualStudio.vsman";
    hash = "sha256-pxlLeXaMgHh+/5D/KfcNJva8iVR6h+4hqw4QzWZj0I8=";
  };
in
stdenvNoCC.mkDerivation {
  pname = "msvc-sdk";
  version = vsVersion;

  inherit src;

  nativeBuildInputs = [
    gitMinimal # vsdownload.py applies its patches with `git apply`
    # msiextract, for the Windows SDK MSIs. Its test suite fails wholesale in
    # this nixpkgs (so it is not cached either); the tool itself works.
    (msitools.overrideAttrs { doCheck = false; })
    perl # lowercase / fixinclude
    python3
  ];

  postPatch = ''
    # Only these two are executed directly by install.sh. Do not patch the
    # wrappers: install.sh copies them into $out, and a store reference there
    # is not allowed in a fixed-output derivation.
    patchShebangs lowercase fixinclude
  '';

  buildPhase = ''
    runHook preBuild

    export HOME=$TMPDIR
    # nixpkgs OpenSSL prefers NIX_SSL_CERT_FILE, which stdenv points at a dummy.
    export NIX_SSL_CERT_FILE=${cacert}/etc/ssl/certs/ca-bundle.crt
    export SSL_CERT_FILE=$NIX_SSL_CERT_FILE

    python3 vsdownload.py \
      --accept-license \
      --manifest ${manifest} \
      --architecture ${lib.concatStringsSep " " architectures} \
      --host-arch x64 \
      --cache "$TMPDIR/cache" \
      --dest "$out"

    # Wine is deliberately not available here, so install.sh skips building
    # msvctricks.exe; default.nix builds it natively with clang-cl instead.
    sh install.sh "$out"

    # vsdownload.py's unpack listings and logs aren't needed at runtime.
    rm -f "$out"/*-listing.txt "$out"/merge-shared-assemblies-*.log

    runHook postBuild
  '';

  dontInstall = true;
  dontFixup = true;

  outputHashMode = "recursive";
  outputHashAlgo = "sha256";
  outputHash =
    if !config.microsoftVisualStudioLicenseAccepted then
      throw ''
        msvc-wine: the Microsoft Visual Studio license has not been accepted.
        Read https://go.microsoft.com/fwlink/?LinkId=2086102 and, if you agree, set
          nixpkgs.config.microsoftVisualStudioLicenseAccepted = true;
      ''
    else
      "sha256-tPqxR40dy9EI55P+EewjcojbmNMguYQidU6cBA1XpME=";

  # Several GB, unfree and not on any binary cache.
  preferLocalBuild = true;
  allowSubstitutes = false;

  meta = {
    description = "MSVC Build Tools and Windows SDK, unpacked for use with msvc-wine";
    homepage = "https://github.com/mstorsjo/msvc-wine";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
  };
}
