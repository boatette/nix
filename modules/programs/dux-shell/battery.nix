{
  # dms' own battery widget can't hide while plugged in
  flake.modules.nixos.aspire.programs.dux-shell.plugins.onBattery.src = ./on-battery;

  flake.modules.homeManager.boatette.programs.dux-shell.pluginSettings.onBattery.enabled = true;
}
