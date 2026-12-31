{ inputs, ... }:
let
  rule = inputs.self.lib.niriWindowRule;
in
{
  flake.modules.homeManager.boatette.wayland.windowManager.niri.settings._children = [
    (rule { app-id = "^com\\.github\\.PintaProject\\.Pinta$"; } { open-maximized = true; })
    (rule { app-id = "^com\\.stremio\\.Stremio$"; } { open-fullscreen = true; })
  ];
}
