{
  flake.modules.homeManager.boatette.programs.umbriel.settings.scratchpad = [
    {
      name = "main";
      hide_when_empty = true;
    }
    {
      name = "rmpc";
      spawn_when_empty = "foot --app-id=rmpc rmpc";
      hide_when_empty = true;
    }
  ];
}
