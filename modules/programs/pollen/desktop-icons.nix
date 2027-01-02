{ inputs, ... }:
{
  flake.modules.homeManager.boatette.programs.pollen.settings.desktop_icons = {
    enabled = true;
    insert_hint = true;
    output = inputs.self.constants.monitors.primary;
  };
}
