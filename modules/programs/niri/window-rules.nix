{ inputs, lib, ... }:
let
  inherit (inputs.self.constants.glass) opacity radius;

  rule = inputs.self.lib.niriWindowRule;
  floating = match: rule match { open-floating = true; };
in
{
  flake.modules.homeManager.boatette.wayland.windowManager.niri.settings._children = lib.mkBefore [
    {
      window-rule = {
        geometry-corner-radius = radius;
        clip-to-geometry = true;
        draw-border-with-background = false;
        background-effect.blur = true;
        on-xdg-activate = "focus";
      };
    }

    (rule { is-focused = false; } { inherit opacity; })

    # the default blur samples only the wallpaper, which would show through over a window
    (rule { is-floating = true; } { background-effect.xray = false; })

    (rule { app-id = "^foot$"; } { opacity = 1.0; })

    (rule { app-id = "^xdg-desktop-portal-gtk$"; } {
      open-floating = true;
      default-column-width.fixed = 800;
      default-window-height.fixed = 1000;
    })

    (floating { app-id = "^org\\.gtk\\.FileChooserDialog$"; })
    (floating { title = "Sign in - Google Accounts"; })
    (floating {
      app-id = "^com\\.github\\.PintaProject\\.Pinta";
      title = "^(Open|Save|Select|Import|Export|Rename|Properties|Preferences|Settings)\\b";
    })
    (floating { title = "^Picture-in-Picture$"; })
  ];
}
