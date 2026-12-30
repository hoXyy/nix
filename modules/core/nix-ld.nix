{ options, pkgs, ... }:
{
  programs.nix-ld = {
    enable = true;

    # Keep nix-ld's defaults (glibc, libstdc++, zlib, openssl, curl, ...) and add
    # what prebuilt GUI apps, Electron apps and games usually expect.
    libraries =
      options.programs.nix-ld.libraries.default
      ++ (with pkgs; [
        # Graphics
        libGL
        libdrm
        libgbm
        vulkan-loader

        # X11 / Wayland
        libx11
        libxcb
        libxext
        libxrender
        libxi
        libxrandr
        libxcursor
        libxfixes
        libxcomposite
        libxdamage
        libxshmfence
        libxkbcommon
        libice # Avalonia (X11 session management)
        libsm

        # GTK / desktop
        glib
        gtk3
        pango
        cairo
        at-spi2-atk
        dbus
        fontconfig
        freetype
        expat
        cups

        # Audio
        alsa-lib
        libpulseaudio

        # Chromium / Electron
        nss
        nspr

        # Misc
        icu
        libuuid
      ]);
  };
}
