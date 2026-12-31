let
  tile = w: id: {
    inherit id w;
    enabled = true;
    h = 1;
  };

  small = w: id: tile w id // { small = true; };
in
{
  # they fill rows of seven columns in this order
  flake.modules.homeManager.boatette.programs.dux-shell.settings.controlCenterWidgets = [
    (tile 4 "user")
    (small 1 "settings")
    (small 1 "lock")
    (small 1 "power")

    (small 3.5 "brightnessSlider")
    (small 3.5 "volumeSlider")

    (tile 3.5 "wifi")
    (tile 3.5 "bluetooth")

    (tile 3.5 "audioOutput")
    (tile 3.5 "audioInput")

    (tile 3.5 "builtin_tailscale")
    (tile 3.5 "builtin_vpn")

    (tile 3.5 "airplaneMode")
    (tile 3.5 "doNotDisturb")

    (tile 3.5 "idleInhibitor")
    (tile 3.5 "nightMode")

    (small 6 "runningApps")
    (small 1 "edit")
  ];
}
