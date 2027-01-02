{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    let
      inherit (inputs.self.constants) fonts glass;
      inherit (inputs.self.lib) rebuild;
    in
    {
      programs.pollen.settings.shell = {
        font.family = fonts.mono.name;

        corner_radius_scale = glass.radiusScale;
        popup_shadows = false;

        password_style = "random";
        settings_always_expanded = true;

        launch_apps_as_systemd_services = true;

        # the bar and dock
        material = {
          background_opacity = glass.opacity;
          outline_width = 2.0;
          shadow = false;
        };

        launcher = {
          # typed after a slash
          providers = {
            calculator.prefix = "=";
            emoji.prefix = ":";
            windows.prefix = "@";
          };

          show_app_actions = true;
        };

        panel = {
          list_item_background = true;
          background_opacity = glass.opacity;
          border_width = 2.0;
          shadow = false;

          clipboard_placement = "attached";
          launcher_placement = "attached";

          control_center_position = "top_center";
          launcher_position = "top_center";
          session_position = "top_center";
          wallpaper_position = "top_center";
          workspace_layout_position = "top_center";

          open_near_click_clipboard = true;
          open_near_click_control_center = true;
          open_near_click_workspace_layout = true;
        };

        recording = {
          directory = "~/Videos/Recordings";
          filename_pattern = "Recording from %Y-%m-%d %H-%M-%S";
          replay_filename_pattern = "Replay from %Y-%m-%d %H-%M-%S";
        };

        screenshot = {
          directory = "~/Pictures/Screenshots";
          filename_pattern = "Screenshot from %Y-%m-%d %H-%M-%S";
          confirm_region = true;
          quality = 100;
        };

        session = {
          grid = true;

          actions =
            let
              action = name: shortcut: {
                action = name;
                inherit shortcut;
              };
            in
            [
              (action "lock" "l")
              (action "lock_and_suspend" "u")
              (action "logout" "e")
              (action "reboot" "r")
              (
                (action "command" "b")
                // {
                  command = ''foot sh -c "${rebuild.os "boot"} && systemctl reboot"'';
                  label = "Rebuild-boot";
                }
              )
              ((action "shutdown" "s") // { variant = "destructive"; })
            ];
        };
      };
    };
}
