{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    let
      inherit (inputs.self.constants.glass) radius opacity;
    in
    {
      programs.noctalia.settings.bar.default = {
        # 33 with the top pixel off screen keeps 32 visible and reserved
        thickness = 33;

        background_opacity = opacity;
        border_width = 1.0;

        inherit radius;
        capsule_radius = radius;
        capsule_thickness = 0.75;

        # one border width off screen on the top and ends, leaving only the bottom outline
        margin_edge = -1;
        margin_ends = -1;
        widget_spacing = 10;

        layer = "auto";

        start = [
          "workspaces"
          "umbriel_companion"
        ];

        center = [
          "clock"
          "audio_visualizer"
          "weather"
        ];

        end = [
          "nix_monitor"
          "tailnet"
          "noctaproton_vpn"
          "network"
          "bluetooth"
          "battery"
          "volume"
          "notifications"
          "tray"
        ];
      };
    };
}
