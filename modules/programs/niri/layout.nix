{ inputs, ... }:
{
  flake.modules.homeManager.boatette.wayland.windowManager.niri.settings =
    let
      inherit (inputs.self.constants.glass) radius;
      inherit (inputs.self.lib.colours) alpha hex;
    in
    {
      layout = {
        gaps = 8;
        always-center-single-column = { };

        struts = {
          left = 40;
          right = 40;
        };

        focus-ring.off = { };

        border = {
          on = { };
          width = 2;
          active-color = hex "primary";
          inactive-color = hex "overlay";
          urgent-color = hex "error";
        };

        shadow = {
          on = { };
          offset._props = {
            x = 0;
            y = 4;
          };
          softness = 20;
        };

        tab-indicator = {
          width = 8;
          corner-radius = radius;
        };

        insert-hint.color = alpha "tertiary" 0.5;

        # shows the wallpaper, which sits in the backdrop so that the overview has it too
        background-color = "transparent";
      };

      overview.backdrop-color = hex "overlay";

      recent-windows.highlight = {
        active-color = hex "primary";
        urgent-color = hex "error";
        corner-radius = radius;
      };
    };
}
