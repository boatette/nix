{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    { osConfig, ... }:
    let
      inherit (inputs.self.lib) rebuild;
    in
    {
      programs.noctalia.settings.plugin_settings = {
        "noctalia/umbriel-companion" = {
          panel_open_near_click = false;
          panel_placement = "floating";
        };

        "dmopp/nixos-updates" = {
          flake_dir = inputs.self.constants.flakeDir;
          notify = false;
          panel_open_near_click = false;
          panel_placement = "floating";
          update_command = rebuild.upgrade;

          # no flatpak here, and its clean up only runs nix-gc.service, which nh clean replaces
          check_flatpak = false;
          cleanup_button = false;
        };

        # only on the bar while recording, as its stop button
        "noctalia/screen_recorder".hide_inactive = true;

        "riversyx/noctaproton-vpn" = {
          panel_placement = "floating";
          panel_position = "top_center";
        };

        "rylos/tailnet" = {
          panel_placement = "floating";
          panel_position = "top_center";
        };

        "0rgl/localsend-plus" = {
          alias = osConfig.networking.hostName;
          luciole_menu = true;
          panel_placement = "floating";
          panel_position = "top_center";
        };
      };
    };
}
