{ inputs, ... }:
let
  rule = inputs.self.lib.niriWindowRule;
in
{
  flake.modules.homeManager.boatette.wayland.windowManager.niri.settings._children = [
    (rule { app-id = "^steam(webhelper)?$"; } { open-floating = true; })

    (rule
      {
        app-id = "^steam$";
        title = "^Steam$";
      }
      {
        open-floating = false;
        open-maximized = true;
      }
    )

    (rule
      {
        app-id = "^steam$";
        title = "^Steam Big Picture Mode$";
      }
      {
        open-floating = false;
        open-fullscreen = true;
      }
    )

    (rule
      {
        app-id = "^steam$";
        title = "^notificationtoasts_\\d+_desktop$";
      }
      {
        open-focused = false;
        default-floating-position._props = {
          x = 10;
          y = 10;
          relative-to = "bottom-right";
        };
      }
    )

    (rule { app-id = "^(gamescope|steam_app_\\d+)$"; } { open-fullscreen = true; })

    # java's app id carries the version and bedrock's is the launcher's, but both titles start the same
    (rule { title = "^Minecraft"; } { open-fullscreen = true; })
  ];
}
