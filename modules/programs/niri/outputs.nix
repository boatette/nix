{ inputs, lib, ... }:
let
  inherit (inputs.self.constants) monitors;
in
{
  # the start layout; monitor-autorotate turns the outputs over niri's ipc
  flake.modules.homeManager.boatette.wayland.windowManager.niri.settings._children =
    lib.mapAttrsToList
      (
        name: mode:
        let
          layout = monitors.layouts.landscape.${name};
        in
        {
          output = {
            _args = [ name ];
            inherit mode;
            inherit (layout) transform;
            scale = 1;
            position._props = layout.position;
          };
        }
      )
      monitors.modes;
}
