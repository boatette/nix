{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    { config, ... }:
    {
      programs.umbriel.settings.input = {
        keyboard = inputs.self.constants.keyboard // {
          numlock_toggle = true;
          repeat_delay = 200;
          repeat_rate = 35;
        };

        mouse.scroll_factor.horizontal = 0.94;

        touchpad = {
          natural_scroll = true;
          scroll_factor.vertical = 0.99;
          sensitivity = -0.01;
        };

        cursor.theme = config.home.pointerCursor.name;
      };
    };
}
