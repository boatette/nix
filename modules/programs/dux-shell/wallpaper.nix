{ inputs, ... }:
{
  flake.modules.homeManager.boatette.programs.dux-shell.session = {
    wallpaperPath = "${../../../assets/wallpaper.png}";

    # the same picture on both, but the arm's fill mode only counts with this on
    perMonitorWallpaper = true;
    monitorWallpaperFillModes.${inputs.self.constants.monitors.arm} = "Scrolling";
  };
}
