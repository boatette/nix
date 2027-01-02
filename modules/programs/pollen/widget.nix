{
  flake.modules.homeManager.boatette.programs.pollen.settings.widget =
    let
      # these grow leftward, so with the glyph last it stays under the pointer as the value opens
      peek = {
        peek = true;
        glyph_position = "after";
      };

      sysmon = stat: {
        type = "sysmon";
        inherit stat;
        inherit (peek) glyph_position;
      };
    in
    {
      battery = peek // {
        hide_when_full = true;
        hide_when_plugged = true;
      };

      bluetooth.hide_when_no_connected_device = true;

      clock = {
        anchor = true;
        format = "%H:%M";
        tooltip_format = "%a %d %b";
      };

      cpu = sysmon "cpu_usage";
      ram = sysmon "ram_used";
      temp = sysmon "cpu_temp";

      dock = {
        icon_shadow = false;
        pinned = [
          "foot"
          "org.qutebrowser.qutebrowser"
          "vesktop"
          "steam"
          "org.prismlauncher.PrismLauncher"
          "com.stremio.Stremio"
          "dev.noctalia.luciole"
        ];
      };

      launcher.glyph = "grid-dots";

      media = peek // {
        hide_when_no_media = true;
      };

      power_profile.scale = 1.15;

      privacy.active_color = "error";

      # only on the bar while capturing, as their stop buttons
      instant_replay.hide_inactive = true;
      screen_recorder.hide_inactive = true;

      tray = {
        detached_panel = true;
        glyph_position = "after";
        peek = true;
      };

      volume = peek // {
        show_label = true;
        actions.middle = "volume-mute-toggle";
      };

      weather = {
        peek = true;
        show_condition = false;
      };

      workspaces = {
        show_tooltip = false;
        style = "minimal";
      };
    };
}
