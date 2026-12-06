{ inputs, ... }:
{
  flake-file.inputs.luciole.url = "github:noctalia-dev/luciole/cachix";

  flake.modules.nixos.aspire =
    { pkgs, ... }:
    {
      imports = [ inputs.luciole.nixosModules.default ];

      assertions = [ (inputs.self.lib.glibcAssertion pkgs "luciole") ];

      programs.luciole.enable = true;

      nix.settings = {
        extra-substituters = [ "https://noctalia.cachix.org" ];
        extra-trusted-public-keys = [
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        ];
      };
    };

  flake.modules.homeManager.boatette = {
    imports = [ inputs.luciole.homeModules.default ];

    programs.luciole = {
      enable = true;

      settings.browser = {
        always_show_tab_bar = false;
        chooser_show_hidden = true;
        chooser_show_preview = true;
        corner_radius_scale = inputs.self.constants.glass.radiusScale;
        expandable_folders = true;
        hidden_last = true;
        show_hidden = true;
        show_permanent_deletion = true;
      };
    };
  };
}
