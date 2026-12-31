{ inputs, lib, ... }:
{
  # named ones stay while empty, so the primary output always has five
  flake.modules.homeManager.boatette.wayland.windowManager.niri.settings._children = map (n: {
    workspace = {
      _args = [ (toString n) ];
      open-on-output = inputs.self.constants.monitors.primary;
    };
  }) (lib.range 1 5);
}
