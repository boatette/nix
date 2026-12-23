{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    { config, ... }:
    {
      programs.noctalia.settings.osd = {
        background_opacity = inputs.self.constants.glass.opacity;
        border_width = 2.0;
        position = "bottom_center";

        # clears the dock, which is 68 tall, by umbriel's gap
        offset_y = 68 + config.programs.umbriel.settings.layout.gap;

        # it changes with the power profile, and would cover that osd
        kinds.caffeine = false;
      };
    };
}
