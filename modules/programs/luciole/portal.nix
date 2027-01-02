{ inputs, ... }:
{
  flake.modules.nixos.aspire =
    { pkgs, ... }:
    {
      xdg.portal.extraPortals = [ inputs.pollen.packages.${pkgs.stdenv.hostPlatform.system}.luciole ];
    };
}
