{
  flake.modules.homeManager.boatette.wayland.windowManager.niri.settings.animations =
    let
      spring = damping-ratio: stiffness: {
        spring._props = {
          inherit damping-ratio stiffness;
          epsilon = 0.0001;
        };
      };
    in
    {
      window-open = spring 0.92 900;
      window-close = spring 1.0 1200;

      horizontal-view-movement = spring 0.85 1000;
      window-movement = spring 0.85 1000;
      window-resize = spring 0.85 1000;

      workspace-switch = spring 0.92 900;
      overview-open-close = spring 0.95 850;
    };
}
