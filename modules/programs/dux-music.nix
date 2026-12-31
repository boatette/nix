{ inputs, ... }:
{
  flake-file.inputs.dux-music = {
    url = "github:duxlabs-dev/dux-music";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.homeManager.boatette =
    { pkgs, ... }:
    {
      home.packages = [
        # with the runtime the other dux apps use, already built in nixpkgs' cache
        (inputs.dux-music.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
          duxQtRuntime = pkgs.dux-qt-runtime;
        })
      ];
    };
}
