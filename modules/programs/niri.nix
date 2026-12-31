{
  flake.modules.nixos.aspire.programs.niri = {
    enable = true;
    useNautilus = false;
  };

  flake.modules.homeManager.boatette =
    { osConfig, pkgs, ... }:
    {
      wayland.windowManager.niri = {
        enable = true;
        inherit (osConfig.programs.niri) package;

        # the nixos module brings the session's units and portals
        systemd.enable = false;
        portalPackage = null;

        settings = {
          prefer-no-csd = { };
          hotkey-overlay.skip-at-startup = { };
        };
      };

      home.packages = with pkgs; [
        libnotify
        wl-clipboard
      ];
    };
}
