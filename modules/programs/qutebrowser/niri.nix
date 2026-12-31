{ inputs, ... }:
{
  flake.modules.homeManager.boatette.wayland.windowManager.niri.settings._children = [
    (inputs.self.lib.niriWindowRule { app-id = "^org\\.qutebrowser\\.qutebrowser$"; } {
      open-maximized = true;
    })
  ];
}
