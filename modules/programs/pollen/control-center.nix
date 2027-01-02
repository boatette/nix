{
  flake.modules.homeManager.boatette.programs.pollen.settings.control_center = {
    show_tile_labels = false;

    # no do not disturb tile: the bar's bell toggles it on right click
    home_right = [
      "profile"
      "spacer"
      "tile:wifi"
      "tile:bluetooth"
      "tile:caffeine"
      "tile:nightlight"
      "tile:power_profile"
      "tile:recorder"
      "tile:replay"
      "spacer"
      "volume"
      "microphone"
      "brightness"
      "spacer"
      "system"
    ];

    calendar.show_week_numbers = true;
  };
}
