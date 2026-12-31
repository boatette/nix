{
  # dms' own battery widget can't hide while plugged in
  flake.modules.nixos.aspire.programs.dux-shell.plugins.onBattery.src = ./on-battery;

  flake.modules.homeManager.boatette.programs.dux-shell = {
    pluginSettings.onBattery.enabled = true;

    settings = {
      # performance when plugged in and power saver on battery, by their numbers in quickshell
      acProfileName = "2";
      batteryProfileName = "0";

      batteryAutoPowerSaver = true;
      lowerDisplayRefreshRateOnBattery = true;
    };
  };
}
