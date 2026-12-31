{ lib, ... }:
let
  # a trailing space passes an empty last argument
  dms = call: { spawn = lib.splitString " " "dms ipc call ${call}"; };

  locked = bind: bind // { _props.allow-when-locked = true; };

  # one step per notch of the wheel
  cooldown = action: {
    _props.cooldown-ms = 150;
    ${action} = { };
  };

  arrows = {
    H = "Left";
    J = "Down";
    K = "Up";
    L = "Right";
  };

  # each hjkl bind also on its arrow key
  withArrows =
    mods: actions:
    lib.concatMapAttrs (key: action: {
      "${mods}${key}".${action} = { };
      "${mods}${arrows.${key}}".${action} = { };
    }) actions;

  workspaces = lib.concatMapAttrs (key: n: {
    "Mod+${key}".focus-workspace = n;
    "Mod+Shift+${key}".move-window-to-workspace = n;
    "Mod+Ctrl+${key}".move-window-to-workspace = {
      _args = [ n ];
      _props.focus = false;
    };
  }) (lib.genAttrs' (lib.range 1 10) (n: lib.nameValuePair (toString (lib.mod n 10)) n));

  # numlock off and on
  keypad = lib.concatMapAttrs (
    off:
    { on, action }:
    {
      "Mod+${off}" = locked (dms action);
      "Mod+${on}" = locked (dms action);
    }
  );
in
{
  flake.modules.homeManager.boatette.wayland.windowManager.niri.settings.binds =
    withArrows "Mod+" {
      H = "focus-column-left";
      J = "focus-window-down";
      K = "focus-window-up";
      L = "focus-column-right";
    }
    // withArrows "Mod+Shift+" {
      H = "move-column-left";
      J = "move-window-down";
      K = "move-window-up";
      L = "move-column-right";
    }
    // withArrows "Mod+Ctrl+" {
      H = "focus-monitor-left";
      J = "focus-monitor-down";
      K = "focus-monitor-up";
      L = "focus-monitor-right";
    }
    // withArrows "Mod+Shift+Ctrl+" {
      H = "move-column-to-monitor-left";
      J = "move-column-to-monitor-down";
      K = "move-column-to-monitor-up";
      L = "move-column-to-monitor-right";
    }
    // workspaces
    // keypad {
      KP_Left = {
        on = "KP_4";
        action = "mpris previous";
      };
      KP_Begin = {
        on = "KP_5";
        action = "mpris playPause";
      };
      KP_Right = {
        on = "KP_6";
        action = "mpris next";
      };
      KP_Up = {
        on = "KP_8";
        action = "audio increment 5";
      };
      KP_Down = {
        on = "KP_2";
        action = "audio decrement 5";
      };
    }
    // {
      "Mod+T".spawn = "foot";
      "Mod+W".spawn = "qutebrowser";
      "Mod+E".spawn = [
        "dfiles"
        "open"
      ];
      "Mod+Alt+E".spawn = [
        "foot"
        "zsh"
        "-ic"
        "y; exec zsh"
      ];
      "Mod+M".spawn = "dmusic";
      "Ctrl+Shift+Escape".spawn = [
        "foot"
        "-e"
        "btop"
      ];

      "Mod+D" = dms "spotlight toggle";
      "Mod+X" = dms "powermenu toggle";
      "Mod+N" = dms "control-center toggle";
      "Mod+Alt+C" = dms "clipboard toggle";
      "Mod+Comma" = dms "settings focusOrToggle";
      "Mod+I" = dms "powerprofile cycle";

      "Mod+G".toggle-overview = { };
      "Mod+Slash" = dms "keybinds toggle niri";
      "Mod+Shift+Comma".spawn-sh = "niri msg action load-config-file";

      "Mod+Q".close-window = { };
      "Mod+Alt+Q".spawn-sh = "kill -9 $(niri msg --json focused-window | jq .pid)";

      "Mod+C".center-column = { };
      "Mod+V".toggle-window-floating = { };
      "Mod+Shift+V".switch-focus-between-floating-and-tiling = { };

      "Mod+F".maximize-column = { };
      "Mod+Shift+F".fullscreen-window = { };
      "Mod+Ctrl+F".maximize-window-to-edges = { };
      "Mod+R".switch-preset-column-width = { };
      "Mod+Shift+R".switch-preset-column-width-back = { };
      "Mod+Alt+R".switch-preset-window-height = { };
      "Mod+Alt+Shift+R".switch-preset-window-height-back = { };

      "Mod+A".toggle-column-tabbed-display = { };

      # the empty name is dms's default scratchpad
      "Mod+U" = dms "scratchpad toggle ";
      "Mod+Shift+U" = dms "scratchpad move ";
      "Mod+Ctrl+U" = dms "scratchpad restore";

      "Mod+Home".focus-column-first = { };
      "Mod+End".focus-column-last = { };
      "Mod+Shift+Home".move-column-to-first = { };
      "Mod+Shift+End".move-column-to-last = { };

      "Mod+BracketLeft".consume-or-expel-window-left = { };
      "Mod+BracketRight".consume-or-expel-window-right = { };
      "Mod+Period".expel-window-from-column = { };

      "Mod+Minus".set-column-width = "-10%";
      "Mod+Equal".set-column-width = "+10%";
      "Mod+Shift+Minus".set-window-height = "-10%";
      "Mod+Shift+Equal".set-window-height = "+10%";

      "Mod+WheelScrollUp" = cooldown "focus-workspace-up";
      "Mod+WheelScrollDown" = cooldown "focus-workspace-down";
      "Mod+Shift+WheelScrollUp" = cooldown "move-column-to-workspace-up";
      "Mod+Shift+WheelScrollDown" = cooldown "move-column-to-workspace-down";
      "Mod+WheelScrollLeft".focus-column-left = { };
      "Mod+WheelScrollRight".focus-column-right = { };
      "Mod+Ctrl+WheelScrollLeft".move-column-left = { };
      "Mod+Ctrl+WheelScrollRight".move-column-right = { };

      "XF86AudioRaiseVolume" = locked (dms "audio increment 5");
      "XF86AudioLowerVolume" = locked (dms "audio decrement 5");
      "XF86AudioMute" = locked (dms "audio mute");
      "XF86AudioMicMute" = locked (dms "mic mute");
      # the empty device is the default one
      "XF86MonBrightnessUp" = locked (dms "brightness increment 5 ");
      "XF86MonBrightnessDown" = locked (dms "brightness decrement 5 ");
      "Alt+XF86MonBrightnessUp" = locked (dms "brightness increment 1 ");
      "Alt+XF86MonBrightnessDown" = locked (dms "brightness decrement 1 ");
      # the laptop switches the touchpad itself, so these only show it
      "XF86TouchpadOn" = dms "niri showTouchpadOsd true";
      "XF86TouchpadOff" = dms "niri showTouchpadOsd false";

      "Print".screenshot-screen = { };
      "Mod+Shift+S".screenshot = { };
      "Shift+Print" = dms "screenRecorder toggleRecording";
      "Alt+Z".spawn = "record-region";
    };
}
