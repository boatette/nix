{ inputs, lib, ... }:
{
  flake.modules.homeManager.boatette.programs.umbriel.settings.window_rule = lib.mkBefore [
    {
      blur = true;
      # foot and gtk4 apps send an empty ext-background-effect region unless asked to blur, which beats the rule
      blur_client_requests = false;
    }

    {
      match.is_focused = true;
      opacity = 1.0;
    }

    {
      match.is_focused = false;
      inherit (inputs.self.constants.glass) opacity;
    }

    {
      match.is_floating = true;
      title_bar = "forced";
    }

    {
      match.app_id = "^foot$";
      opacity = 1.0;
    }

    {
      match.app_id = "^xdg-desktop-portal-gtk$";
      default_floating = true;
      default_floating_size_px = {
        width = 800;
        height = 1000;
      };
    }

    {
      match.app_id = "^org\\.gtk\\.FileChooserDialog$";
      default_floating = true;
    }

    {
      match.title = "Sign in - Google Accounts";
      default_floating = true;
    }

    {
      match = {
        app_id = "^com\\.github\\.PintaProject\\.Pinta";
        title = "^(Open|Save|Select|Import|Export|Rename|Properties|Preferences|Settings)\\b";
      };
      default_floating = true;
    }

    {
      match.title = "^Picture-in-Picture$";
      default_floating = true;
    }
  ];
}
