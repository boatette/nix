{
  # logind ignores the lid while HDMI-A-1 is plugged in; dms locks before any suspend
  flake.modules.homeManager.boatette.wayland.windowManager.niri.settings.switch-events.lid-close.spawn =
    [
      "systemctl"
      "suspend"
    ];
}
