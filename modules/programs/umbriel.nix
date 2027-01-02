{ inputs, ... }:
{
  flake.modules.nixos.aspire =
    { pkgs, ... }:
    let
      pollen = inputs.pollen.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      programs.umbriel = {
        enable = true;
        package = pollen.umbriel;
        portalPackage = pollen.xdg-desktop-portal-umbriel;
      };
    };

  flake.modules.homeManager.boatette =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      toml = pkgs.formats.toml { };
    in
    {
      options.programs.umbriel.settings = lib.mkOption {
        inherit (toml) type;
        default = { };
        description = "umbriel's config.toml";
      };

      config = {
        xdg.configFile."umbriel/config.toml".source =
          toml.generate "umbriel-config.toml" config.programs.umbriel.settings;

        home.packages = with pkgs; [
          libnotify
          wl-clipboard
        ];
      };
    };
}
