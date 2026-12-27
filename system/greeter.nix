{ pkgs, unstable, ... }:
{
  # Login screen. Runs on greetd, inside its own niri; remembers the last user and session.
  # Its options are in Dux's settings, under Greeter.
  services.displayManager.dux-greeter = {
    enable = true;
    # Same version as the shell in home/dux.nix; 26.11 has an older one
    package = unstable.dux-greeter;
    # Look and wallpaper are copied from Dux each time greetd starts
    configHome = "/home/hoxi";

    compositor = {
      name = "niri";
      # Replaces the default config, so it has the greeter's basics too.
      # Outputs, keyboard, mouse and cursor are the same as in home/niri.nix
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
