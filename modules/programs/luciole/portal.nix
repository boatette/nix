{
  flake.modules.nixos.aspire =
    { pkgs, ... }:
    {
      xdg.portal.extraPortals = [ pkgs.luciole ];
    };
}
