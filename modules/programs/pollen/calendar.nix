{
  flake.modules.homeManager.boatette.programs.pollen.settings.calendar = {
    enabled = true;

    account.personal_google = {
      name = "Personal Calendar";
      type = "google";
    };
  };
}
