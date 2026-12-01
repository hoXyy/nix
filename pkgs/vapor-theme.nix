{
  lib,
  stdenvNoCC,
  fetchurl,
  zstd,
  withDeckVariants ? false, # com.valve.vapor.deck + com.valve.vgui global themes
  withWallpapers ? true,
  withAvatars ? false, # Portal 2 / TF2 user avatars
  withGtk ? true,
  withKonsole ? true,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "steamos-vapor-theme";
  version = "3.9.6-1";

  src = fetchurl {
    url = "https://steamdeck-packages.steamos.cloud/archlinux-mirror/jupiter-main/os/x86_64/steamdeck-kde-presets-${finalAttrs.version}-any.pkg.tar.zst";
    hash = "sha256-yhxNAm7XMJFvMdJGe7S+sE4y2IyfyfaNZSzAkl07B2w=";
  };

  nativeBuildInputs = [ zstd ];
  sourceRoot = ".";
  dontConfigure = true;
  dontBuild = true;
  dontWrapQtApps = true;

  installPhase = ''
    runHook preInstall
    s=usr/share
    d=$out/share

    # Core: global theme, Plasma style, color scheme
    install -d $d/plasma/look-and-feel $d/plasma/desktoptheme $d/color-schemes
    cp -r $s/plasma/look-and-feel/com.valve.vapor.desktop $d/plasma/look-and-feel/
    cp -r $s/plasma/desktoptheme/Vapor                    $d/plasma/desktoptheme/
    cp    $s/color-schemes/Vapor.colors                   $d/color-schemes/

    ${lib.optionalString withDeckVariants ''
      cp -r $s/plasma/look-and-feel/com.valve.vapor.deck.desktop $d/plasma/look-and-feel/
      cp -r $s/plasma/look-and-feel/com.valve.vgui.desktop       $d/plasma/look-and-feel/
      cp    $s/color-schemes/VGUI.colors                         $d/color-schemes/
      # Deck logo icon, used by the Deck variants' launcher setup scripts
      install -Dm644 $s/icons/hicolor/scalable/places/distributor-logo-steamdeck.svg \
        -t $d/icons/hicolor/scalable/places/
    ''}

    ${lib.optionalString withWallpapers ''
      install -d $d/wallpapers
      cp $s/wallpapers/"Steam Deck Logo"*.jpg $d/wallpapers/
    ''}

    ${lib.optionalString withAvatars ''
      install -d $d/plasma/avatars
      cp -r $s/plasma/avatars/{Portal2,tf2} $d/plasma/avatars/
    ''}

    ${lib.optionalString withGtk ''
      install -d $d/themes
      cp -r $s/themes/Vapor $d/themes/
    ''}

    ${lib.optionalString withKonsole ''
      install -Dm644 $s/konsole/Vapor.colorscheme $s/konsole/Vapor.profile -t $d/konsole/
    ''}

    runHook postInstall
  '';

  meta = {
    description = "SteamOS Vapor Plasma theme, extracted from Valve's steamdeck-kde-presets";
    license = lib.licenses.unfree;
    platforms = lib.platforms.linux;
  };
})
