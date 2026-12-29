{
  flake.modules.nixos.aspire =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.spotifast ];

      # spotifast downloads and updates soloist itself, as a generic linux binary
      programs.nix-ld.enable = true;
    };
}
