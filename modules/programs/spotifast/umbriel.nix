{
  flake.modules.homeManager.boatette.programs.umbriel.settings.window_rule = [
    # the mini player shares the main window's app_id and title, but its fixed size makes it float
    {
      match = {
        app_id = "^spotifast$";
        is_floating = true;
      };
      border_width = 0;
      outer_border_width = 0;
      shadow = false;
      title_bar = "off";
    }
  ];
}
