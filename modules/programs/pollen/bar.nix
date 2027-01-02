{
  flake.modules.homeManager.boatette =
    let
      # only folds its widgets into the first, unfolding toward the centre so the hovered glyph stays put
      accordion = id: members: {
        inherit id members;
        accordion = true;
        accordion_direction = "start";
        background.enabled = false;
      };
    in
    {
      programs.pollen.settings.bar = {
        # panels opened by a key drop from the first
        order = [
          "default"
          "bottom"
        ];

        default = {
          # the outline along its bottom makes it 32
          thickness = 30;
          margin_ends = 0;
          widget_spacing = 10;

          layer = "auto";

          start = [
            "workspaces"
            "workspace_layout"
          ];

          center = [
            "media"
            "clock"
            "weather"
          ];

          end = [
            "tray"
            "group:system"
            "screen_recorder"
            "instant_replay"
            "privacy"
            "group:connectivity"
            "volume"
            "battery"
            "notifications"
          ];

          group = [
            (accordion "system" [
              "power_profile"
              "cpu"
              "ram"
              "temp"
            ])
            (accordion "connectivity" [
              "network"
              "bluetooth"
            ])
          ];
        };

        # holds only the dock
        bottom = {
          position = "bottom";
          thickness = 56;
          scale = 1.75;
          fit_content = true;
          margin_edge = 8;

          auto_hide = "smart";
          reserve_space = false;

          start = [ ];
          center = [
            "launcher"
            "dock"
          ];
          end = [ ];
        };
      };
    };
}
