{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    let
      inherit (inputs.self.constants.glass) radius opacity;
    in
    {
      programs.noctalia.settings.bar.default = {
        thickness = 32;

        background_opacity = opacity;
        border_width = 1.0;

        inherit radius;
        capsule_radius = radius;
        capsule_thickness = 0.75;

        margin_ends = 0;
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
