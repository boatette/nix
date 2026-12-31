{
  flake.modules.homeManager.boatette.programs.dux-shell.settings = {
    # in their own scopes, so restarting dms doesn't take the apps with it
    launchPrefix = "systemd-run --user --scope --collect --quiet";

    # these two answer every search unless they wait for their triggers
    launcherPluginVisibility = {
      dms_qr_generator.allowWithoutTrigger = false;
      nixPackageRunner.allowWithoutTrigger = false;
    };
  };
}
