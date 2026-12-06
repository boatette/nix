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

        "avivbintangaringga/nix-monitor" = {
          branch = inputs.self.constants.nixpkgsBranch;
          panel_open_near_click = false;
          panel_placement = "floating";
          show_update_available_notification = false;
          update_command = rebuild.upgrade;
          clean_command = rebuild.clean;
          hide_optimize_button = true;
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
