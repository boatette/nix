{ inputs, ... }:
{
  flake.modules.homeManager.boatette.wayland.windowManager.niri.settings._children = [
    (inputs.self.lib.niriWindowRule { app-id = "^vesktop$"; } { open-maximized = true; })
  ];
}
