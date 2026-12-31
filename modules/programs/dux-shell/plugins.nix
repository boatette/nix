{ inputs, ... }:
{
  flake-file.inputs.dux-plugin-registry = {
    url = "github:duxlabs-dev/dux-plugin-registry";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.nixos.aspire =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      registry = inputs.dux-plugin-registry.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      imports = [ inputs.dux-plugin-registry.nixosModules.default ];

      programs.dux-shell.plugins = lib.mkMerge [
        (lib.mapAttrs (_: _: {
          enable = true;
        }) config.home-manager.users.${inputs.self.constants.username}.programs.dux-shell.pluginSettings)

        # each came with an icon size or padding of its own, unlike dms' widgets
        (lib.mapAttrs
          (id: postFixup: {
            src = lib.mkForce (registry.${id}.overrideAttrs { inherit postFixup; });
          })
          {
            dankscale = ''
              substituteInPlace $out/Tailscale.qml \
                --replace-fail "implicitWidth: barIcon.width" "implicitWidth: root.iconSize" \
                --replace-fail "size: root.iconSizeLarge - 4" "size: root.iconSize - 4"
            '';

            nixosUpdates = ''
              substituteInPlace $out/Widget.qml \
                --replace-fail "layout.implicitWidth + Theme.spacingM" "layout.implicitWidth"
            '';

            # the audio mode's icon, which a toast names whenever it changes
            screenRecorder = ''
              substituteInPlace $out/ScreenRecorder.qml \
                --replace-fail 'visible: root.recordState === "idle"' "visible: false"
            '';
          }
        )
      ];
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
