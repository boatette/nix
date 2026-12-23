{
  flake.modules.homeManager.boatette =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      noctalia = lib.getExe config.programs.noctalia.package;
      powerprofilesctl = lib.getExe pkgs.power-profiles-daemon;

      # reads the profile rather than the hook's variable, which isn't set at startup
      caffeineFollowsProfile = ''
        if [ "$(${powerprofilesctl} get)" = performance ]; then
          ${noctalia} msg caffeine-enable
        else
          ${noctalia} msg caffeine-disable
        fi
      '';
    in
    {
      programs.noctalia.settings.hooks = {
        power_profile_changed = caffeineFollowsProfile;

        # the profile survives a restart but caffeine doesn't
        started = caffeineFollowsProfile;
      };
    };
}
