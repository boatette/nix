{
  flake.modules.homeManager.boatette.programs.dux-shell = {
    settings.dockConfigs = [
      {
        id = "dock";
        name = "Dock";

        iconSize = 40;
        indicatorStyle = "line";

        borderEnabled = true;
        borderColor = "surfaceText";
        borderOpacity = 0.25;
        borderThickness = 2;
      }
    ];

    session.dockPins.dock = [
      "foot"
      "org.qutebrowser.qutebrowser"
      "vesktop"
      "steam"
      "org.prismlauncher.PrismLauncher"
      "com.stremio.Stremio"
      "dev.duxlabs.files"
    ];
  };
}
