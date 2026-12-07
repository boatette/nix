{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    let
      inherit (inputs.self.constants.glass) radius opacity;

      # an invisible capsule that only folds its widgets into the first, unfolding toward the centre so the hovered glyph stays put
      accordion = id: members: {
        inherit id members;
        accordion = true;
        accordion_direction = "start";
        opacity = 0.0;
        padding = 0.0;
      };
    in
    {
      programs.noctalia.settings.bar.default = {
        # 33 with the top pixel off screen keeps 32 visible and reserved
        thickness = 34;

        background_opacity = opacity;
        border_width = 2.0;

        inherit radius;
        capsule_radius = radius;
        capsule_thickness = 0.75;

        # one border width off screen on the top and ends, leaving only the bottom outline
        margin_edge = -2;
        margin_ends = -2;
        widget_spacing = 10;

        layer = "auto";

        start = [
          "umbriel_companion"
          "workspaces"
          "ribbon"
          "scratchpads"
        ];

        center = [
          "media"
          "clock"
          "weather"
        ];

        end = [
          "group:system"
          "recorder"
          "privacy"
          "tray"
          "nixos_updates"
          "group:connectivity"
          "volume"
          "battery"
          "notifications"
        ];

        capsule_group = [
          (accordion "system" [
            "cpu"
            "power_profile"
            "ram"
            "temp"
          ])
          (accordion "connectivity" [
            "network"
            "bluetooth"
            "tailnet"
            "noctaproton_vpn"
          ])
        ];
      };
    };
}
