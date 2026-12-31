{ inputs, ... }:
let
  rule = inputs.self.lib.niriWindowRule;
in
{
  flake.modules.homeManager.boatette.wayland.windowManager.niri.settings._children = [
    # it draws its own translucency
    (rule { app-id = "^dev\\.duxlabs\\.files(\\.chooser)?$"; } { opacity = 1.0; })

    (rule { app-id = "^dev\\.duxlabs\\.files\\.chooser$"; } { open-floating = true; })
  ];
}
