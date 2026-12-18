{
  lib,
  fetchFromGitHub,
  hyprlandPlugins,
  lua5_4,
}:
# Plugins only work with the Hyprland version they were built for, so this rebuilds
# with every Hyprland update and may need a newer `rev` to compile.
hyprlandPlugins.mkHyprlandPlugin {
  pluginName = "scrolloverview";
  version = "0-unstable-2026-12-02";

  src = fetchFromGitHub {
    owner = "yayuuu";
    repo = "hyprland-scroll-overview";
    rev = "3f8df16649dc13ddf6015003f05c6739704f69d0";
    hash = "sha256-qDglf+W130IiLabvhaz6R0acai5+Wcg3lkxKy26RDZ0=";
  };

  # Hyprland copies the start of a hooked function without fixing relative jumps. In
  # renderRect that jump is taken when `damage` is unset (any blurred rectangle), and
  # lands in the wrong hook: https://github.com/yayuuu/hyprland-scroll-overview/issues/112
  # Setting it first, like renderRect itself does, avoids the jump.
  postPatch = ''
    substituteInPlace Window.cpp --replace-fail \
      "reinterpret_cast<RectFn>(rectHook->m_original)" \
      "if (!adjusted.damage) adjusted.damage = &ctx.m_data.damage;
        reinterpret_cast<RectFn>(rectHook->m_original)"
  '';
  buildInputs = [ lua5_4 ];
  enableParallelBuilding = true;
  dontUseCmakeConfigure = true;

  installPhase = ''
    runHook preInstall
    install -D scrolloverview.so $out/lib/libscrolloverview.so
    runHook postInstall
  '';

  meta = {
    description = "Niri-like workspace overview for Hyprland";
    homepage = "https://github.com/yayuuu/hyprland-scroll-overview";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
  };
}
