{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    { config, ... }:
    let
      inherit (inputs.self.lib) rebuild;
    in
    {
      programs.noctalia.settings.plugin_settings = {
        # only on the bar while recording, as its stop button
        "noctalia/screen_recorder".hide_inactive = true;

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

        "riversyx/noctaproton-vpn" = {
          panel_placement = "floating";
          panel_position = "auto";
        };

        "rylos/tailnet" = {
          panel_placement = "floating";
          panel_position = "auto";
        };
      };
    };
}
