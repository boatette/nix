{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    { config, ... }:
    let
      inherit (config.programs.umbriel.settings) layout;
    in
    {
      programs.noctalia.settings.notification = {
        background_opacity = inputs.self.constants.glass.opacity;
        border_width = 2.0;

        # in line with the edge of the windows
        offset_x = layout.struts.right + layout.gap;
      };
    };
}
