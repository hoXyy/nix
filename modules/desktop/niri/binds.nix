{ config, lib, ... }:
let
  cfg = config.wayland.windowManager.niri;

  toBind =
    {
      action,
      on ? "press",
      ...
    }@bind:
    let
      node = if lib.isString action then { ${action} = { }; } else action;
    in
    {
      _props = removeAttrs bind [
        "action"
        "on"
      ];
    }
    // (if on == "release" then { release = node; } else node);
in
{
  # A shorter way to write niri keybinds than Home Manager's `settings.binds`:
  #   "Mod+A" = "focus-column-left";
  #   "Mod+E".action.spawn = "dolphin";
  #   "Mod" = { on = "release"; action = "toggle-overview"; };
  # Anything besides `action` and `on` is a niri bind property (repeat, pass-through, ...).
  options.wayland.windowManager.niri.binds = lib.mkOption {
    type = with lib.types; attrsOf (either str (attrsOf anything));
    default = { };
    description = "niri keybinds, added to `settings.binds`.";
  };

  config.wayland.windowManager.niri.settings.binds = lib.mapAttrs (
    _: bind: toBind (if lib.isString bind then { action = bind; } else bind)
  ) cfg.binds;
}
