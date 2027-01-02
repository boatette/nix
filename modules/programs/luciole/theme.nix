{ inputs, ... }:
{
  flake.modules.homeManager.boatette.programs = {
    # luciole has no rosé pine port, so pollen renders its builtin scheme through its own luciole template
    pollen.settings.theme.templates.builtin_ids = [ "luciole" ];

    # only the window base is glass: menus and dialogs have no blur behind them and stay opaque
    luciole.settings.browser.background_opacity = inputs.self.constants.glass.opacity;
  };
}
