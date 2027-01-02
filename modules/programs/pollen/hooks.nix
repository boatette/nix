{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    { lib, pkgs, ... }:
    let
      inherit (inputs.pollen.packages.${pkgs.stdenv.hostPlatform.system}) pollen-desktop;
      pollen-msg = lib.getExe' pollen-desktop "pollen-msg";
      powerprofilesctl = lib.getExe pkgs.power-profiles-daemon;

      # reads the profile rather than the hook's variable, which isn't set at startup
      caffeineFollowsProfile = [
        ''
          if [ "$(${powerprofilesctl} get)" = performance ]; then
            ${pollen-msg} caffeine-enable
          else
            ${pollen-msg} caffeine-disable
          fi
        ''
      ];
    in
    {
      programs.pollen.settings.hooks = {
        power_profile_changed = caffeineFollowsProfile;

        # the profile survives a restart but caffeine doesn't
        started = caffeineFollowsProfile;
      };
    };
}
