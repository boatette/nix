{ inputs, ... }:
let
  rule = inputs.self.lib.niriWindowRule;
in
{
  flake.modules.homeManager.boatette.wayland.windowManager.niri.settings._children = [
    (rule { app-id = "^dev\\.duxlabs\\.music$"; } {
      open-floating = true;
      opacity = 1.0;
      default-column-width.fixed = 1400;
      default-window-height.fixed = 800;
    })

    # the mini player keeps its own size
    (rule
      {
        app-id = "^dev\\.duxlabs\\.music$";
        title = "^Mini player$";
      }
      {
        default-column-width = { };
        default-window-height = { };
      }
    )
  ];
}
