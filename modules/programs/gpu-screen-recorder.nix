{
  # the recorder behind noctalia's screen_recorder plugin, with the setcap wrapper that records without a prompt
  flake.modules.nixos.aspire.programs.gpu-screen-recorder.enable = true;

  # picks the area for a region recording
  flake.modules.homeManager.boatette =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [ slurp ];
    };
}
