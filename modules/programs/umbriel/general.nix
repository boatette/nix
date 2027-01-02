{ inputs, ... }:
{
  flake.modules.homeManager.boatette.programs.umbriel.settings.general = {
    focus_on_activate = true;
    lock_output = inputs.self.constants.monitors.primary;
    show_cheatsheet = false;
  };
}
