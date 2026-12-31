{
  flake.modules.homeManager.boatette.programs.dux-shell.settings = {
    osdPowerProfileEnabled = true;

    # it changes with the power profile, and would cover that osd
    osdIdleInhibitorEnabled = false;
  };
}
