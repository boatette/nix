{ config, inputs, ... }:
{
  flake-file.inputs.nixpkgs.url = "github:NixOS/nixpkgs/${config.flake.constants.nixpkgsBranch}";

  perSystem =
    { system, ... }:
    {
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [
          inputs.self.overlays.default

          # a property read from a caller the secret service hasn't registered yet returned null without an error,
          # glib aborted, and dbus restarted the daemon locked, so it asked for the login password
          (_final: prev: {
            gnome-keyring = prev.gnome-keyring.overrideAttrs (old: {
              patches = (old.patches or [ ]) ++ [ ./patches/gnome-keyring-unknown-caller.patch ];
            });
          })

          (_final: prev: {
            dux-shell = prev.dux-shell.overrideAttrs (old: {
              preBuild = ''
                chmod -R u+w ../quickshell

                # dms only crops a wallpaper around its centre, which on a portrait monitor leaves out the dragon on the right
                substituteInPlace ../quickshell/Modules/{WallpaperBackground,BlurredWallpaperLive,Lock/LockScreenBackground}.qml \
                  --replace-fail "fillMode: Theme.getFillMode(" "horizontalAlignment: Image.AlignRight; fillMode: Theme.getFillMode("

                # the control centre's icons were closer together than the bar's widgets
                substituteInPlace ../quickshell/Modules/DBar/Widgets/ControlCenterButton.qml \
                  --replace-fail "spacing: Theme.spacingXS" "spacing: root.horizontalPadding * 2 + root.sectionSpacing"
              ''
              + old.preBuild;
            });
          })

          # FIX: mcp 2.3.0 stores an issuer with registered clients, which fastmcp 3.4.7's storage test doesn't expect
          (_final: prev: {
            pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
              (_pyfinal: pyprev: {
                fastmcp = pyprev.fastmcp.overridePythonAttrs (old: {
                  disabledTests = old.disabledTests ++ [ "test_storage_data_structure" ];
                });
              })
            ];
          })

          # fhs envs bundle all 230M of glibc's locales as a fallback for the host's LOCALE_ARCHIVE;
          # this is the same archive the system builds from i18n.supportedLocales
          (final: prev: {
            buildFHSEnvBubblewrap = prev.buildFHSEnvBubblewrap.override {
              callPackage =
                fn: args:
                final.callPackage fn (
                  args
                  // {
                    pkgs = final // {
                      glibcLocales = prev.glibcLocales.override {
                        allLocales = false;
                        locales = config.flake.constants.locales;
                      };
                    };
                  }
                );
            };
          })
        ];
      };
    };
}
