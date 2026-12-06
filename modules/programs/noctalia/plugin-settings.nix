{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    { config, osConfig, ... }:
    let
      inherit (inputs.self.lib) rebuild;
    in
    {
      programs.noctalia.settings.plugin_settings = {
        "noctalia/umbriel-companion" = {
          panel_open_near_click = true;
          panel_placement = "floating";
        };

        "dmopp/nixos-updates" = {
          flake_dir = inputs.self.constants.flakeDir;
          notify = false;
          details_open_near_click = true;
          details_position = "auto";
          panel_placement = "floating";
          github_token_file = "${config.xdg.configHome}/noctalia-nixos-updates/github-token";
          update_command = rebuild.upgrade;

          # no flatpak here, and its clean up only runs nix-gc.service, which nh clean replaces
          check_flatpak = false;
          cleanup_button = false;
        };

        # only on the bar while recording, as its stop button
        "noctalia/screen_recorder".hide_inactive = true;

        "riversyx/noctaproton-vpn" = {
          panel_placement = "floating";
          panel_position = "auto";
        };

        "rylos/tailnet" = {
          panel_placement = "floating";
          panel_position = "auto";
        };

        "0rgl/localsend-plus" = {
          alias = osConfig.networking.hostName;
          luciole_menu = true;
          panel_open_near_click = true;
          panel_placement = "floating";
          panel_position = "auto";
        };
      };
    };
}
