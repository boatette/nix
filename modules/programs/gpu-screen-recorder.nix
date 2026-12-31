{
  # the recorder behind dms's screenRecorder plugin, with the setcap wrapper that records without a prompt
  flake.modules.nixos.aspire.programs.gpu-screen-recorder.enable = true;

  # the plugin has no region recording
  flake.modules.homeManager.boatette =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.local.record-region ];
    };
}
