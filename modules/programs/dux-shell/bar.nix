{ inputs, ... }:
let
  inherit (inputs.self.lib.colours) hex;
in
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
      borderOpacity = 0.25;
      borderThickness = 2;

      noBackground = true;

      maximizeWidgetIcons = true;
      maximizeWidgetText = true;

      # puts the icons as far apart as the workspaces
      widgetPadding = 6;

      # past the last widget, whatever their number
      rightOverflowPosition = 99;

      leftWidgets = [
        {
          id = "workspaceSwitcher";
          workspaceIndicatorStyle = "lines";
          showWorkspaceIndex = true;

          # the focused one is primary and an urgent one error, by default
          workspaceOccupiedColorMode = "secondary";
          workspaceUnfocusedColorMode = "schh";

          # on the output without focus, where only the workspace it shows differs
          workspaceUnfocusedMonitorSeparateAppearance = true;
          workspaceUnfocusedMonitorColorMode = "custom";
          workspaceUnfocusedMonitorFocusedCustomColor = hex "iris";
          workspaceUnfocusedMonitorOccupiedColorMode = "secondary";
          workspaceUnfocusedMonitorUnfocusedColorMode = "schh";
        }
      ];

      # no weather, as the clock's popout has it
      centerWidgets = [
        "music"
        "clock"
      ];

      rightWidgets = [
        # alone in the drawer, so only its arrow is on the bar
        {
          id = "systemTray";
          overflowMode = "always";
          trayAutoOverflow = false;
        }

        "screenRecorder"
        "privacyIndicator"
        "nixosUpdates"

        {
          id = "controlCenterButton";
          showBluetoothIcon = false;
        }

        "onBattery"
        "notificationButton"
      ];
    }
  ];
}
