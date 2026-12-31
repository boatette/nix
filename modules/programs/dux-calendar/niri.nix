{ inputs, ... }:
{
  flake.modules.homeManager.boatette.wayland.windowManager.niri.settings._children = [
    (inputs.self.lib.niriWindowRule { app-id = "^dev\\.duxlabs\\.calendar$"; } {
      open-floating = true;
      opacity = 1.0;
    })
  ];
}
