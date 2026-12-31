{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    { config, ... }:
    {
      wayland.windowManager.niri.settings = {
        input = {
          keyboard = {
            xkb = inputs.self.constants.keyboard;
            repeat-delay = 200;
            repeat-rate = 35;
          };

          touchpad = {
            dwt = { };
            natural-scroll = { };
            tap = { };
          };
        };

        cursor = {
          xcursor-theme = config.home.pointerCursor.name;
          xcursor-size = config.home.pointerCursor.size;
        };
      };
    };
}
