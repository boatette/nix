{ inputs, lib, ... }:
{
  flake-file.inputs.monitor-autorotate = {
    url = "github:boatette/monitor-autorotate";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # turns the monitors between constants.monitors.layouts as the Pico on the arm reports
  flake.modules.nixos.aspire =
    { config, pkgs, ... }:
    let
      profiles = inputs.self.constants.monitors.layouts;

      # niri keeps both until it restarts, which starts it in landscape again
      apply = name: layout: ''
        niri msg output ${name} transform ${layout.transform}
        niri msg output ${name} position set ${toString layout.position.x} ${toString layout.position.y}
      '';

      rotate = pkgs.writeShellApplication {
        name = "monitor-profile";
        runtimeInputs = [
          config.programs.niri.package
          pkgs.jq
        ];
        text = ''
          profile=''${1-}

          # the profile after the current one, for turning by hand until the arm reports
          if [ "$profile" = next ]; then
            names=(${lib.escapeShellArgs (lib.attrNames profiles)})
            current=$(niri msg --json outputs | jq -r --argjson layouts ${lib.escapeShellArg (builtins.toJSON profiles)} '
              (map_values(.logical | values | {
                transform: (.transform | ascii_downcase),
                position: { x, y }
              })) as $now
              | $layouts | to_entries
              | map(select(.value | to_entries | all(.value == $now[.key])))
              | first.key // ""
            ')

            profile=''${names[0]}
            for i in "''${!names[@]}"; do
              if [ "''${names[$i]}" = "$current" ]; then
                profile=''${names[$(((i + 1) % ''${#names[@]}))]}
              fi
            done
          fi

          case "$profile" in
          ${lib.concatStrings (
            lib.mapAttrsToList (profile: monitors: ''
              ${profile})
              ${lib.concatStrings (lib.mapAttrsToList apply monitors)};;
            '') profiles
          )}
          *)
            echo "no monitor profile $profile" >&2
            exit 1
            ;;
          esac
        '';
      };
    in
    {
      imports = [ inputs.monitor-autorotate.nixosModules.default ];

      services.monitor-autorotate = {
        enable = true;
        command = lib.getExe rotate;
      };

      environment.systemPackages = [ rotate ];
    };

  # TODO: drop once the Pico on the arm is reporting
  flake.modules.homeManager.boatette.wayland.windowManager.niri.settings.binds."Mod+Shift+P".spawn = [
    "monitor-profile"
    "next"
  ];
}
