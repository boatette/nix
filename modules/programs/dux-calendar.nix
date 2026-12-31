{ inputs, ... }:
{
  # in the background too, for reminders and the shell's calendar
  flake.modules.nixos.aspire.programs.dux-calendar = {
    enable = true;
    systemd.enable = true;
  };

  flake.modules.homeManager.boatette =
    { config, ... }:
    {
      home.mergedJson."${config.xdg.configHome}/dankcal/ui-settings.json" = inputs.self.lib.duxAppStyle;
    };
}
