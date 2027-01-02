{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    { config, ... }:
    let
      inherit (config.programs.pollen.settings) bar shell;
      dock = bar.bottom;
    in
    {
      programs.pollen.settings.osd = {
        background_opacity = inputs.self.constants.glass.opacity;
        border_width = 2.0;
        position = "bottom_center";

        # clears the dock and its outline by umbriel's gap
        offset_y =
          dock.margin_edge
          + dock.thickness
          + 2 * builtins.ceil shell.material.outline_width
          + config.programs.umbriel.settings.layout.gap;

        # it changes with the power profile, and would cover that osd
        kinds.caffeine = false;
      };
    };
}
