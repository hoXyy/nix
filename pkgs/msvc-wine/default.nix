# msvc-wine: MSVC running under Wine, plus the CMake toolchains, vcpkg
# triplets and msvc-*-cmake / msvc-vcpkg wrappers from the AUR package
# msvc-wine-git (https://aur.archlinux.org/packages/msvc-wine-git).
#
# Layout of $out (mirrors the AUR package, with /opt/msvc -> $out/opt/msvc):
#   bin/msvc-{x86,x64,arm64}-cmake   cmake preconfigured with the MSVC toolchain
#   bin/msvc-vcpkg                   vcpkg with the msvc-wine overlay triplets
#   bin/msvc-wine, msvc-wineserver   Wine with msvc-wine's prefix/env defaults
#   opt/msvc/                        the MSVC root (VC, Windows Kits, MSBuild, ...)
#   opt/msvc/bin/<arch>/             cl, link, lib, rc, ml64, msbuild, ... wrappers
#   opt/msvc/cmake/                  toolchain-<arch>[-lld|-clang].cmake,
#                                    ide/, vcpkg_triplets/, find_root/<arch>/
{
  lib,
  stdenvNoCC,
  callPackage,
  fetchFromGitHub,
  bash,
  cmake,
  llvmPackages_22,
  makeWrapper,
  samba,
  wineWow64Packages,

  # Target architectures. The AUR package uses the same three.
  architectures ? [
    "x86"
    "x64"
    "arm64"
  ],
  # "Full" embeds the wine-mono installer, which MSBuild.exe needs.
  wine ? wineWow64Packages.stableFull,
}:

let
  src = fetchFromGitHub {
    owner = "mstorsjo";
    repo = "msvc-wine";
    rev = "5dd115047b7ddcbb53cbc8b5b14163a20f4334fe";
    hash = "sha256-7EHHCZcFKJL5GVRBwxdcbbY2LRKY6jyheFwzc5NZtjQ=";
  };

  sdk = callPackage ./sdk.nix { inherit src architectures; };

  cmakeProcessor = {
    x86 = "i686";
    x64 = "x86_64";
    arm64 = "aarch64";
  };

  # The MSVC 14.5x STL refuses Clang < 22 (STL1000), and nixpkgs defaults to 21.
  llvmPackages = llvmPackages_22;
  clang = llvmPackages.clang-unwrapped; # clang-cl; the cc-wrapper only targets the host
  inherit (llvmPackages) llvm lld;
in
stdenvNoCC.mkDerivation {
  pname = "msvc-wine";
  version = "${sdk.version}-unstable-2026-11-12";

  inherit src;

  strictDeps = true;
  nativeBuildInputs = [
    clang
    lld
    makeWrapper
  ];
  buildInputs = [ bash ]; # for patchShebangs

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    root=$out/opt/msvc
    mkdir -p "$root/bin" "$out/bin" "$out/libexec/msvc-wine"

    # The MSVC root: everything from the SDK except bin/, which gets
    # patched copies below.
    for entry in ${sdk}/*; do
      name=$(basename "$entry")
      [ "$name" = bin ] || ln -s "$entry" "$root/$name"
    done

    ### Wine launchers ##########################################################

    ln -s ${samba}/bin/ntlm_auth "$out/libexec/msvc-wine/ntlm_auth"
    for tool in wine wineserver; do
      cat > "$out/bin/msvc-$tool" <<EOF
    #!${bash}/bin/bash
    # Wine with msvc-wine's defaults. Anything already set in the environment wins.
    # MSVC_WINE_DIR selects a different Wine (a directory with wine + wineserver).
    : "\''${WINEPREFIX:=\''${XDG_DATA_HOME:-\$HOME/.local/share}/msvc-wine/prefix}"
    export WINEPREFIX
    mkdir -p "\$(dirname "\$WINEPREFIX")" 2>/dev/null || true
    # ntlm_auth (winbind) is needed by mspdbsrv.exe for /Zi and /FS debug info.
    export PATH="\$PATH:$out/libexec/msvc-wine"
    # Keep the prefix from creating .desktop files and file associations.
    export WINEDLLOVERRIDES="\''${WINEDLLOVERRIDES:+\$WINEDLLOVERRIDES;}winemenubuilder.exe=d"
    exec "\''${MSVC_WINE_DIR:-${wine}/bin}/$tool" "\$@"
    EOF
      chmod 755 "$out/bin/msvc-$tool"
    done

    ### Wrappers (cl, link, ...) ################################################
    #
    # Upstream locates the MSVC root and sibling scripts relative to $0, which
    # breaks once they're reached through a profile symlink. Pin them instead.

    for arch in ${lib.concatStringsSep " " architectures}; do
      dir=$root/bin/$arch
      cp -a ${sdk}/bin/$arch "$dir"
      chmod -R u+w "$dir"

      for f in "$dir"/*; do
        [ -L "$f" ] && continue
        substituteInPlace "$f" --replace-quiet '"$(dirname "$0")"' "\"$dir\""
      done
      substituteInPlace "$dir/msvcenv.sh" \
        --replace-fail 'BASE_UNIX=$(cd "$(dirname "''${BASH_SOURCE[0]}")"/.. && pwd)' "BASE_UNIX=$root"
      substituteInPlace "$dir/wine-msvc.sh" \
        --replace-fail 'MSVCTRICKS_EXE="$(dirname $0)/../msvctricks.exe"' "MSVCTRICKS_EXE=$root/bin/msvctricks.exe" \
        --replace-fail 'WINE=$(command -v wine64 || command -v wine || false)' "WINE=$out/bin/msvc-wine"

      if grep -l 'dirname "\$0"\|dirname \$0' "$dir"/*; then
        echo "unpatched \$0-relative path in the wrappers above" >&2
        exit 1
      fi
    done

    # install.sh builds this helper with cl.exe under Wine; build it natively
    # with clang-cl against the same headers/libs instead.
    clang-cl --target=x86_64-pc-windows-msvc -fuse-ld=lld /winsysroot ${sdk} \
      /EHsc /O2 /Brepro msvctricks.cpp /Fe"$root/bin/msvctricks.exe" /link /Brepro
    rm -f msvctricks.obj

    ### CMake toolchains and vcpkg triplets (AUR prepare() + package()) #######

    msvcenv=$(echo "$root"/bin/*/msvcenv.sh | cut -d' ' -f1)
    MSVCVER=$(sed -n 's/^MSVCVER=//p' "$msvcenv")
    SDKVER=$(sed -n 's/^SDKVER=//p' "$msvcenv")
    SDK_UNIX=$(sed -n 's/^SDK_UNIX=//p' "$msvcenv")
    if [ -z "$MSVCVER" ] || [ -z "$SDKVER" ] || [ -z "$SDK_UNIX" ]; then
      echo "could not read MSVC/SDK versions from $msvcenv" >&2
      exit 1
    fi

    INCLUDE_DIRS="include_directories (BEFORE SYSTEM /opt/msvc/vc/tools/msvc/$MSVCVER/include /opt/msvc/$SDK_UNIX/include/$SDKVER/shared /opt/msvc/$SDK_UNIX/include/$SDKVER/ucrt /opt/msvc/$SDK_UNIX/include/$SDKVER/um /opt/msvc/$SDK_UNIX/include/$SDKVER/winrt /opt/msvc/$SDK_UNIX/include/$SDKVER/cppwinrt/winrt)"

    cm=$root/cmake
    mkdir -p "$cm/ide" "$cm/vcpkg_triplets"

    declare -A cmakeProcessor=(${
      lib.concatMapStringsSep " " (a: "[${a}]=${cmakeProcessor.${a}}") architectures
    })
    aur=${./aur}
    for arch in ${lib.concatStringsSep " " architectures}; do
      LINK_DIRS="link_directories (BEFORE /opt/msvc/vc/tools/msvc/$MSVCVER/lib/$arch /opt/msvc/$SDK_UNIX/lib/$SDKVER/ucrt/$arch /opt/msvc/$SDK_UNIX/lib/$SDKVER/um/$arch)"
      sub=(-e "s|@PROCESSOR@|$arch|g" -e "s|@CMAKE_PROCESSOR@|''${cmakeProcessor[$arch]}|g")

      mkdir -p "$cm/find_root/$arch"

      sed "''${sub[@]}" $aur/toolchain-msvc.cmake > "$cm/toolchain-$arch.cmake"

      { sed "''${sub[@]}" $aur/toolchain-msvc-lld.cmake; echo "$INCLUDE_DIRS"; echo "$LINK_DIRS"; } \
        > "$cm/toolchain-$arch-lld.cmake"

      { sed "''${sub[@]}" $aur/toolchain-clang-cl.cmake; echo "$INCLUDE_DIRS"; echo "$LINK_DIRS"; } \
        > "$cm/toolchain-$arch-clang.cmake"

      # For IDEs (VSCode, QtCreator, clangd, ...) to resolve the include dirs.
      # clangd also needs -fms-compatibility-version=19.37 (or newer).
      printf '%s\n' "include (/opt/msvc/cmake/toolchain-$arch.cmake)" "$INCLUDE_DIRS" \
        > "$cm/ide/toolchain-$arch.cmake"
      printf '%s\n' \
        "# NOTE: link.exe can get stuck under Wine; this MSVC+LLD mix is a workaround." \
        "include (/opt/msvc/cmake/toolchain-$arch-lld.cmake)" \
        > "$cm/ide/toolchain-$arch-lld.cmake"

      sed "''${sub[@]}" $aur/triplet-msvc.cmake > "$cm/vcpkg_triplets/$arch-windows.cmake"
      sed "''${sub[@]}" $aur/triplet-msvc-lld.cmake > "$cm/vcpkg_triplets/$arch-windows-lld.cmake"
      sed "''${sub[@]}" $aur/triplet-clang-cl.cmake > "$cm/vcpkg_triplets/$arch-windows-clang.cmake"

      sed "''${sub[@]}" $aur/msvc-cmake.sh > "$out/bin/msvc-$arch-cmake"
    done
    cp $aur/msvc-vcpkg.sh "$out/bin/msvc-vcpkg"
    chmod 755 "$out"/bin/msvc-*-cmake "$out/bin/msvc-vcpkg"

    # llvm-rc preprocesses with `clang` found next to itself or on PATH; on Arch
    # that is /usr/bin/clang, here it has to be provided.
    makeWrapper ${llvm}/bin/llvm-rc "$out/libexec/msvc-wine/llvm-rc" \
      --prefix PATH : ${clang}/bin

    # Point the AUR's Arch paths at the store.
    for f in "$cm"/*.cmake "$cm"/ide/*.cmake "$cm"/vcpkg_triplets/*.cmake \
             "$out"/bin/msvc-*-cmake "$out/bin/msvc-vcpkg"; do
      sed -i \
        -e "s|/opt/msvc|$root|g" \
        -e "s|/usr/bin/wine|$out/bin/msvc-wine|g" \
        -e "s|/usr/bin/lld-link|${lld}/bin/lld-link|g" \
        -e "s|/usr/bin/llvm-rc|$out/libexec/msvc-wine/llvm-rc|g" \
        -e "s|/usr/bin/llvm-|${llvm}/bin/llvm-|g" \
        -e "s|_COMPILER clang-cl)|_COMPILER ${clang}/bin/clang-cl)|" \
        -e "s|^\( *\)cmake |\1${cmake}/bin/cmake |" \
        "$f"
    done
    # (A store path ends in a name character right before its /opt/msvc.)
    if grep -nE '(^|[^a-zA-Z0-9._+-])/(usr|opt)/' "$cm"/*.cmake "$cm"/*/*.cmake "$out"/bin/msvc-*; then
      echo "unrewritten Arch path above" >&2
      exit 1
    fi

    runHook postInstall
  '';

  passthru = {
    inherit sdk wine;
  };

  meta = {
    description = "MSVC compiler under Wine, with CMake toolchains, vcpkg triplets and msvc-*-cmake wrappers";
    homepage = "https://github.com/mstorsjo/msvc-wine";
    license = lib.licenses.unfree; # MSVC itself; msvc-wine's own scripts are ISC
    platforms = [ "x86_64-linux" ];
  };
}
