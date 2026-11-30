{
  flake.modules.homeManager.boatette.programs.umbriel.settings.window_rule = [
    {
      match.app_id = "^dev\\.noctalia\\.luciole(-chooser)?$";
      opacity = 1.0;
    }

    {
      # browser windows are titled after the open folder, so match the chooser's own app id
      match.app_id = "^dev\\.noctalia\\.luciole-chooser$";
      default_floating = true;
    }
  ];
}
