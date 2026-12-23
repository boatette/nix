{ inputs, ... }:
{
  flake-file.inputs.toothless = {
    url = "github:boatette/toothless";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.homeManager.boatette = {
    imports = [ inputs.toothless.homeModules.default ];

    programs.toothless = {
      enable = true;

      settings = {
        corner = "bottom-left";
        margin_y = 0;

        font = inputs.self.constants.fonts.mono.name;
        inherit (inputs.self.constants.glass) opacity;
      };
    };

    # umbriel stacks a layer by creation order, so selector's full-screen bottom surface must come first
    systemd.user.services.toothless.Unit = {
      After = [ "selector.service" ];
      PartOf = [ "selector.service" ];
    };
  };
}
