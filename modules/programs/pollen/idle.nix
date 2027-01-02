{ lib, ... }:
{
  # after 10, 11 and 15 minutes
  flake.modules.homeManager.boatette.programs.pollen.settings.idle.behavior =
    lib.genAttrs
      [
        "lock"
        "screen-off"
        "lock-and-suspend"
      ]
      (_: {
        enabled = true;
      });
}
