{
  lib,
  python3Packages,
  src, # the headset-battery-indicator-src flake input, pinned to a release tag
  qt6,
  headsetcontrol,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "headset-battery-indicator";
  # Read from the source, so bumping the tag in flake.nix is all an update needs
  version = (lib.importTOML "${src}/pyproject.toml").project.version;
  pyproject = true;

  inherit src;

  build-system = [ python3Packages.setuptools ];

  dependencies = [ python3Packages.pyside6 ];

  # PySide6 needs the Qt platform plugins (wayland/xcb) at runtime
  nativeBuildInputs = [ qt6.wrapQtAppsHook ];
  buildInputs = [ qt6.qtbase qt6.qtwayland qt6.qtsvg ];
  dontWrapQtApps = true;

  # The app finds headsetcontrol with shutil.which, so put it on PATH
  preFixup = ''
    makeWrapperArgs+=(
      "''${qtWrapperArgs[@]}"
      --prefix PATH : ${lib.makeBinPath [ headsetcontrol ]}
    )
  '';

  postInstall = ''
    install -Dm644 headset-battery-indicator.desktop -t $out/share/applications
    install -Dm644 headset-battery-indicator.png -t $out/share/icons/hicolor/512x512/apps
  '';

  nativeCheckInputs = with python3Packages; [
    pytestCheckHook
    pytest-qt
  ];
  preCheck = ''
    export QT_QPA_PLATFORM=offscreen
    export HOME=$(mktemp -d)
  '';

  pythonImportsCheck = [ "headset_battery_indicator" ];

  meta = {
    description = "System tray icon to monitor headset battery levels, based on HeadsetControl";
    homepage = "https://github.com/ruflas/headset-battery-indicator";
    changelog = "https://github.com/ruflas/headset-battery-indicator/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    mainProgram = "headset-battery-indicator";
    platforms = lib.platforms.linux;
  };
})
