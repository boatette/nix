{ inputs, ... }:
{
  flake.modules.homeManager.boatette.programs.noctalia.settings.widget =
    let
      # these grow leftward, so with the glyph last it stays under the pointer as the value opens
      peek = {
        peek = true;
        glyph_position = "after";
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
        tooltip_format = "{:%a %d %b}";
      };

      cpu = peek;

      media = peek // {
        hide_when_no_media = true;
      };

      network.show_label = false;

      privacy = {
        active_color = "error";
        hide_inactive = true;
      };

      tray = {
        detached_panel = true;
        drawer = true;
      };

      volume = peek // {
        actions.middle = "volume-mute";
      };

      weather = {
        peek = true;
        show_condition = false;
      };

      workspaces = {
        hide_when_empty = false;
        show_tooltip = false;
        style = "minimal";
      };

      nix_monitor = {
        update_available_color = "error";
        checking_color = "secondary";
        up_to_date_color = "primary";
        show_text = false;
        type = "avivbintangaringga/nix-monitor:nix-monitor";
      };

      noctaproton_vpn.type = "riversyx/noctaproton-vpn:bar";

      recorder.type = "noctalia/screen_recorder:recorder";

      ribbon = {
        type = "luochen1990/niri-ribbon:ribbon";
        inherit (inputs.self.constants.glass) radius;
        hide_non_scrolling = true;
        show_active_window = true;
      };

      scratchpads = {
        type = "samxu29/umbriel-scratchpad:bar";
        group_capsule = false;
        minimal_style = true;
      };

      tailnet.type = "rylos/tailnet:bar";

      umbriel_companion.type = "noctalia/umbriel-companion:bar";
    };
}
