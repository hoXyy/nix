{ inputs, pkgs, ... }:
{
  imports = [ inputs.dms-greeter.nixosModules.default ];

  # Binary cache for Dux's Qt runtime, which takes a while to build
  nix.settings = {
    extra-substituters = [ "https://nix-cache.duxlabs.dev" ];
    extra-trusted-public-keys = [ "dux-1:lrBykuzHKu9F6WsCbK83C9/uOrfqUY1kflRZtrUcMF0=" ];
  };

  # User details and profile pictures, for Dux and the login screen
  services.accounts-daemon.enable = true;

  # Login screen, for every desktop. Runs on greetd, inside its own niri; remembers the last
  # user and session.
  # Its options are in Dux's settings, under Greeter.
  programs.dms-greeter = {
    enable = true;
    # Look and wallpaper are copied from Dux each time greetd starts
    configHome = "/home/hoxi";

    compositor = {
      name = "niri";
      package = pkgs.niri_git; # same as in modules/desktop/niri, which can be off
      # Replaces the default config, so it has the greeter's basics too.
      # Outputs, keyboard, mouse and cursor are the same as in modules/desktop/niri
      customConfig = ''
        environment {
            DMS_RUN_GREETER "1"
        }
        hotkey-overlay {
            skip-at-startup
        }
        gestures {
            hot-corners {
                off
            }
        }
        layout {
            background-color "#000000"
        }

        input {
            keyboard {
                xkb {
                    layout "pl"
                }
                numlock
            }
            mouse {
                accel-profile "flat"
                accel-speed 0.4
            }
            touchpad {
                tap
            }
        }
        cursor {
            xcursor-theme "Adwaita"
            xcursor-size 24
        }

        output "HDMI-A-1" {
            mode "3840x2160@120"
            scale 1.25
            position x=0 y=0
            focus-at-startup
        }
        output "eDP-1" {
            mode "1920x1200@165"
            scale 1
            position x=3072 y=528
        }
      '';
    };
  };

  # The cursor theme, which is otherwise only installed for the user
  environment.systemPackages = [ pkgs.adwaita-icon-theme ];
}
