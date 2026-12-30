{ lib, ... }:
{
  home-manager.users.hoxi.xdg = {
    # What opens files and links. Apps (and Dux's settings) replace this file with their
    # own copy, which made the next switch fail. So a switch always puts this one back.
    configFile."mimeapps.list".force = true;
    mimeApps = {
      enable = true;
      defaultApplications =
        lib.genAttrs [
          "text/html"
          "application/xhtml+xml"
          "x-scheme-handler/http"
          "x-scheme-handler/https"
          "x-scheme-handler/about"
          "x-scheme-handler/unknown"
        ] (_: "helium.desktop")
        // lib.genAttrs [
          "inode/directory"
          "x-scheme-handler/file"
          "x-scheme-handler/sftp"
        ] (_: "org.kde.dolphin.desktop")
        // {
          "x-scheme-handler/bruno" = "bruno.desktop";
          "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
          "x-scheme-handler/t3code" = "com.t3tools.T3Code.desktop";
        };
    };

    # Apps add themselves to `autostart.entries` in their own files
    autostart.enable = true;
  };
}
