{ inputs, ... }:
{
  flake.modules.nixos.aspire =
    { lib, ... }:
    {
      programs.dux-files = {
        enable = true;
        portal.enable = true;
      };

      # niri's module picks gtk for this itself
      xdg.portal.config.niri."org.freedesktop.impl.portal.FileChooser" = lib.mkForce [ "dfiles" ];
    };

  flake.modules.homeManager.boatette =
    { config, ... }:
    {
      home.mergedJson."${config.xdg.configHome}/dfiles/ui-settings.json" =
        inputs.self.lib.duxAppStyle
        // {
          closeBehavior = "quit";
          defaultView = "grid";
          showHidden = true;
          startupFolder = "home";
          vimKeys = true;
        };
    };
}
