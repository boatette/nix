{ inputs, ... }:
{
  flake.modules.homeManager.boatette.wayland.windowManager.niri.settings._children = [
    # the wallpaper, behind the workspaces and in the overview
    {
      layer-rule = {
        match._props.namespace = "^quickshell$";
        place-within-backdrop = true;
      };
    }

    # everything but the bar can sit over windows, which the default blur leaves out
    {
      layer-rule = {
        match._props.namespace = "^dms:";
        exclude._props.namespace = "^dms:bar$";
        background-effect.xray = false;
      };
    }

    (inputs.self.lib.niriWindowRule { app-id = "^dev\\.duxlabs\\.shell$"; } {
      open-floating = true;
      opacity = 1.0;
    })
  ];
}
