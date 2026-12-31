{
  # follows the sun at the location its ip address gives
  flake.modules.homeManager.boatette.programs.dux-shell.session = {
    nightModeAutoEnabled = true;
    nightModeAutoMode = "location";
    nightModeUseIPLocation = true;
  };
}
