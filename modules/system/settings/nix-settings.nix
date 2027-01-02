{
  flake.modules.nixos.aspire =
    { pkgs, ... }:
    {
      nix = {
        package = pkgs.local.nix-iets;

        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];

          extra-substituters = [ "https://nix-community.cachix.org" ];
          extra-trusted-public-keys = [
            "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          ];
        };

        optimise.automatic = true;
      };

      systemd.services.nix-daemon.serviceConfig = {
        MemoryHigh = "10G";
        MemoryMax = "14G";
      };
    };
}
