{
  lib,
  stdenv,
  src, # the axolotl-src flake input, which tracks the tip of main
  cmake,
  ninja,
  pkg-config,
  python3,
  glfw,
  libGL,
  fontconfig,
  nlohmann_json,
  yaml-cpp,
  libzip,
  openssl,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "axolotl";
  # e.g. 0.1.6-unstable-2026-08-25: base version from CMakeLists.txt, date of the locked commit
  version =
    let
      base = builtins.head (
        builtins.match ".*project\\(Axolotl VERSION ([0-9.]+).*" (builtins.readFile "${src}/CMakeLists.txt")
      );
      date = src.lastModifiedDate;
    in
    "${base}-unstable-${builtins.substring 0 4 date}-${builtins.substring 4 2 date}-${builtins.substring 6 2 date}";

  inherit src;

  # No .git in the store copy, so feed the commit hash to the version script directly
  postPatch = ''
    substituteInPlace tools/generate_version.cmake \
      --replace-fail 'set(GIT_HASH "unknown")' 'set(GIT_HASH "${src.shortRev}")'
  '';

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    python3
  ];

  buildInputs = [
    glfw
    libGL
    fontconfig
    nlohmann_json
    yaml-cpp
    libzip
    openssl
    zlib
  ];

  cmakeFlags = [
    (lib.cmakeBool "AXOLOTL_IGNORE_DIRTY" true)
  ];

  postInstall = ''
    install -Dm644 $src/com.mooinglemur.axolotl.desktop -t $out/share/applications
    install -Dm644 $src/com.mooinglemur.axolotl.png -t $out/share/icons/hicolor/128x128/apps
  '';

  meta = {
    description = "Lightweight cross-platform Archipelago multiworld text client";
    homepage = "https://github.com/mooinglemur/axolotl";
    license = lib.licenses.mit;
    mainProgram = "axolotl-apclient";
    platforms = lib.platforms.linux;
  };
})
