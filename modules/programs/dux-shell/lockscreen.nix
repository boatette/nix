{ inputs, ... }:
{
  flake.modules.homeManager.boatette.programs.dux-shell.settings = {
    # the login box is only on the primary output
    screenPreferences.lockScreen = [ inputs.self.constants.monitors.primary ];

    lockScreenBlurStrength = 70;
  };
}
