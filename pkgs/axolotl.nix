{
  lib,
  stdenv,
  fetchFromGitHub,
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
  version = "0.1.6-unstable-2026-08-26";

  src = fetchFromGitHub {
    owner = "mooinglemur";
    repo = "axolotl";
    rev = "a7c2620b9f72a327e049a2f9750a8d21bc0f14dc";
    fetchSubmodules = true;
    hash = "sha256-3INB2BcztWS6asSLJUk+e/xwEWVjluQ8iTwDp4N27cw=";
  };

  # No .git in the store copy, so feed the commit hash to the version script directly
  postPatch = ''
    substituteInPlace tools/generate_version.cmake \
      --replace-fail 'set(GIT_HASH "unknown")' 'set(GIT_HASH "${
        builtins.substring 0 7 finalAttrs.src.rev
      }")'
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
