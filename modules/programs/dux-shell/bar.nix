{
  flake.modules.homeManager.boatette.programs.dux-shell.settings.barConfigs = [
    {
      id = "default";
      name = "Main Bar";
      enabled = true;
      screenPreferences = [ "all" ];

      # flush with the edges, so only the bottom outline shows
      attachToScreenEdge = true;
      spacing = 0;
      innerPadding = 0;

      borderEnabled = true;
      borderColor = "surfaceText";
      borderOpacity = 0.2;
      borderThickness = 2;

      noBackground = true;

      leftWidgets = [ "workspaceSwitcher" ];

      centerWidgets = [
        "music"
        "clock"
        "weather"
      ];

      rightWidgets = [
        {
          id = "sysmon";
          metrics = [
            {
              device = "cpu";
              vals = [ "usage" ];
              on = true;
            }
            {
              device = "memory";
              vals = [ "used" ];
              on = true;
            }
          ];
        }

        "screenRecorder"
        "privacyIndicator"
        "systemTray"
        "nixosUpdates"
        "dankscale"
        "controlCenterButton"

        {
          id = "battery";
          showBatteryPercentOnlyOnBattery = true;
        }

        "notificationButton"
      ];
    }
  ];
}
