{
  # pollen records through the portal, which needs none of the nixos module's setcap wrapper
  flake.modules.nixos.aspire =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.gpu-screen-recorder ];
    };
}
