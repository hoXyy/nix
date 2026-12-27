{
  lib,
  stdenvNoCC,
  fetchurl,
}:
# Not in nixpkgs yet
stdenvNoCC.mkDerivation {
  pname = "google-sans-flex";
  version = "5.000";

  src = fetchurl {
    name = "GoogleSansFlex.ttf";
    url = "https://raw.githubusercontent.com/google/fonts/fa826bb2a3e26df8c1bee99351fc0d039aeed7d2/ofl/googlesansflex/GoogleSansFlex%5BROND,opsz,slnt,wdth,wght%5D.ttf";
    hash = "sha256-qax3B5iFfV6KxZPO1Csi5Ap8CM7Jgxn5Kw7Mwng6d7o=";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 $src $out/share/fonts/truetype/GoogleSansFlex.ttf
    runHook postInstall
  '';

  meta = {
    description = "Google Sans Flex variable font";
    homepage = "https://fonts.google.com/specimen/Google+Sans+Flex";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
}
