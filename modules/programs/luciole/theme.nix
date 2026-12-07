{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    { config, ... }:
    {
      # luciole has no rosé pine port, so noctalia renders its builtin scheme through its own luciole template
      programs.noctalia.settings.theme.templates.user.luciole = {
        input_path = "${config.programs.noctalia.package}/share/noctalia/assets/templates/luciole/colors.toml";
        output_path = "$XDG_CONFIG_HOME/luciole/colors.toml";
      };

      # only the window base is glass: menus and dialogs have no blur behind them and stay opaque
      programs.luciole.settings.browser.background_opacity = inputs.self.constants.glass.opacity;
    };
}
