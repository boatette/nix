{
  flake.modules.nixos.aspire.programs.dux-shell.enable = true;

  flake.modules.homeManager.boatette =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      json = pkgs.formats.json { };
      cfg = config.programs.dux-shell;

      option =
        description:
        lib.mkOption {
          inherit (json) type;
          inherit description;
          default = { };
        };
    in
    {
      options.programs.dux-shell = {
        settings = option "dms's settings.json";
        session = option "what dms keeps in session.json: the wallpaper, night light and pins";
        pluginSettings = option "each plugin's settings, by its id";
      };

      config = {
        # skips the first-launch setup, which would offer to write over these settings
        xdg.configFile."dms/.firstlaunch".text = "";

        home.mergedJson = {
          # not in config.d, which dux music doesn't read when it follows the shell's look
          "${config.xdg.configHome}/dms/settings.json" = cfg.settings;
          "${config.xdg.configHome}/dms/plugin_settings.json" = cfg.pluginSettings;
          "${config.xdg.stateHome}/dms/session.json" = cfg.session;
        };
      };
    };
}
