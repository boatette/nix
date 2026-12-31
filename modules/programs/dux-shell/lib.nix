{ inputs, ... }:
let
  inherit (inputs.self.constants) glass;
in
{
  # dux files and calendar take their colours and fonts from dms, but none of these
  flake.lib.duxAppStyle = {
    windowTitleBars = false;

    blurEnabled = true;
    floatingWindowTransparency = glass.opacity;

    # a percentage where 50 is a radius of 12
    radiusStrength = glass.radius * 50 / 12;
  };
}
