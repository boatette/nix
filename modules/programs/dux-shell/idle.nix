{ lib, ... }:
{
  flake.modules.homeManager.boatette.programs.dux-shell.settings = {
    lockBeforeSuspend = true;
  }
  //
    lib.concatMapAttrs
      (step: seconds: lib.genAttrs [ "ac${step}Timeout" "battery${step}Timeout" ] (_: seconds))
      {
        Lock = 600;
        Monitor = 660;
        Suspend = 900;
      };
}
