{ inputs, ... }:
{
  flake-file.inputs.dux-plugin-registry = {
    url = "github:duxlabs-dev/dux-plugin-registry";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.nixos.aspire =
    { config, lib, ... }:
    {
      imports = [ inputs.dux-plugin-registry.nixosModules.default ];

      programs.dux-shell.plugins = lib.mapAttrs (_: _: {
        enable = true;
      }) config.home-manager.users.${inputs.self.constants.username}.programs.dux-shell.pluginSettings;
    };

  flake.modules.homeManager.boatette =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      # in the plugin browser
      programs.dux-shell.session.showThirdPartyPlugins = true;

      programs.dux-shell.pluginSettings = {
        dankscale.enabled = true;

        nixPackageRunner = {
          enabled = true;
          terminal = lib.getExe pkgs.foot;
        };

        nixosUpdates = {
          enabled = true;
          inherit (inputs.self.constants) flakeDir;
          githubTokenFile = "${config.xdg.configHome}/nixos-updates/github-token";

          # in a terminal, as nh asks for the sudo password
          updateCommand = "foot sh -c ${lib.escapeShellArg inputs.self.lib.rebuild.upgrade}";
        };

        screenRecorder = {
          enabled = true;

          # the first output, without asking through the portal
          captureSource = "screen";
          outputDir = "${config.home.homeDirectory}/Videos/Recordings";
        };
      };
    };
}
