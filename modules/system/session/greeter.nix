{ inputs, ... }:
{
  flake.modules.nixos.aspire =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (inputs.self.constants)
        cursor
        keyboard
        monitors
        username
        ;

      shell = config.home-manager.users.${username}.programs.dux-shell;

      # copied by name, so each needs the name dms gives it
      copy = name: value: "${pkgs.writeTextDir name (builtins.toJSON value)}/${name}";
    in
    {
      services.displayManager.dux-greeter = {
        enable = true;

        # the shell's own look; the greeter copies the theme and wallpaper they point at
        configFiles = [
          (copy "settings.json" shell.settings)
          (copy "session.json" shell.session)
        ];

        compositor = {
          name = "niri";

          customConfig = ''
            hotkey-overlay {
              skip-at-startup
            }

            input {
              keyboard {
                xkb {
                  layout "${keyboard.layout}"
                  options "${keyboard.options}"
                }
              }

              touchpad {
                tap
                natural-scroll
              }
            }

            cursor {
              xcursor-theme "${cursor.name}"
              xcursor-size ${toString cursor.size}
            }

            gestures {
              hot-corners {
                off
              }
            }
          ''
          + lib.concatMapStrings (output: ''
            output "${output}" {
              mode "${monitors.modes.${output}}"
            }
          '') (lib.attrNames monitors.modes);
        };
      };

      # the greeter runs as its own user, without my profile's cursor
      environment.systemPackages = [ pkgs.rose-pine-cursor ];
    };
}
