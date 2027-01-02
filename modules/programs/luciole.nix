{ inputs, ... }:
{
  flake.modules.nixos.aspire =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        inputs.pollen.packages.${pkgs.stdenv.hostPlatform.system}.luciole
      ];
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
      settings = toml.generate "luciole-config.toml" config.programs.luciole.settings;
      inherit (inputs.pollen.packages.${pkgs.stdenv.hostPlatform.system}) luciole;
    in
    {
      options.programs.luciole.settings = lib.mkOption {
        inherit (toml) type;
        default = { };
        description = "luciole's config.toml";
      };

      config = {
        # an unknown command or a bad chord invalidates the whole file, so fail the build instead
        xdg.configFile."luciole/config.toml".source = pkgs.runCommand "luciole-config.toml" { } ''
          ${lib.getExe luciole} config validate ${settings}
          cp ${settings} $out
        '';

        programs.luciole.settings.browser = {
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
