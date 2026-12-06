{
  flake.modules.homeManager.boatette.programs.noctalia.settings.control_center = {
    sidebar_section = "none";
    show_shortcut_labels = false;

    # no do not disturb tile: the bar's bell toggles it on right click
    shortcuts =
      map
        (type: {
          inherit type;
        })
        [
          "wifi"
          "bluetooth"
          "caffeine"
          "nightlight"
          "power_profile"
          "screen_recorder"
        ];

    calendar.show_week_numbers = true;
  };
}
