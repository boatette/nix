{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    let
      inherit (inputs.self.constants) glass monitors;

      # one column down the middle of the wallpaper's empty left side, centred as the texts' widths vary
      widget =
        offset_y: attrs:
        {
          output = monitors.primary;
          anchor = "top_center";
          offset_x = -410;
          inherit offset_y;
        }
        // attrs;

      # straight on the wallpaper
      bare = {
        background = false;
        shadow = false;
      };
    in
    {
      programs.pollen.settings.desktop_widgets.profile.default.widget = {
        time = widget 200 {
          type = "clock";
          box_width = 560;
          box_height = 200;
          settings = bare;
        };

        # wide enough for "Wednesday, 30 September", so its height alone sets the size
        date = widget 400 {
          type = "clock";
          box_width = 560;
          box_height = 44;
          settings = bare // {
            color = "primary";
            format = "%A, %-d %B";
          };
        };

        weather = widget 484 {
          type = "weather";
          box_width = 560;
          box_height = 190;
          settings = bare // {
            show_forecast = true;
          };
        };

        # as wide as the time's digits
        media = widget 714 {
          type = "media_player";
          box_width = 440;
          box_height = 242;
          settings = {
            background_opacity = glass.opacity;
            background_radius = glass.radius;
            hide_when_no_media = true;
          };
        };
      };
    };
}
