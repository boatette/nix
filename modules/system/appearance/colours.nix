{ config, lib, ... }:
let
  inherit (config.flake.constants) palette roles;

  # a palette or role name as rrggbb
  raw = name: palette.${roles.${name} or name};

  channels =
    name:
    map (i: lib.fromHexString (builtins.substring i 2 (raw name))) [
      0
      2
      4
    ];

  byte = n: lib.fixedWidthString 2 "0" (lib.toLower (lib.toHexString n));

  alphaHex = opacity: byte (builtins.floor (opacity * 255 + 0.5));
in
{
  flake.lib.colours = {
    hex = name: "#${raw name}";

    alpha = name: opacity: "#${raw name}${alphaHex opacity}";

    rgb = name: lib.concatMapStringsSep ", " toString (channels name);
  };
}
