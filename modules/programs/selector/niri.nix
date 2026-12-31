{
  # its blur covers the windows underneath, not only the wallpaper
  flake.modules.homeManager.boatette.wayland.windowManager.niri.settings._children = [
    {
      layer-rule = {
        match._props.namespace = "^selector$";
        background-effect.xray = false;
      };
    }
  ];
}
