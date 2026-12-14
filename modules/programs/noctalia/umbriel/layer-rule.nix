{
  # noctalia names its own blur regions through ext-background-effect, so these only tune the blur
  flake.modules.homeManager.boatette.programs.umbriel.settings.layer_rule = [
    {
      match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^\"]*)$";
      # the optimized blur samples only the wallpaper, which would show through over a window
      blur_optimized = false;
      blur_popups = true;
    }

    {
      match.namespace = "^noctalia-window-switcher$";
      blur_optimized = false;
    }
  ];
}
