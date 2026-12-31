{
  # dms has no hook for the power profile, so this keeps it awake on performance
  flake.modules.homeManager.boatette =
    {
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      caffeine = pkgs.writeShellApplication {
        name = "caffeine-follows-profile";

        runtimeInputs = [
          osConfig.programs.dux-shell.package
          pkgs.glib
          pkgs.power-profiles-daemon
        ];

        text = ''
          follow() {
            if [ "$(powerprofilesctl get)" = performance ]; then
              dms ipc call inhibit enable
            else
              dms ipc call inhibit disable
            fi
          }

          follow
          gdbus monitor --system --dest net.hadess.PowerProfiles --object-path /net/hadess/PowerProfiles |
            while read -r signal; do
              case "$signal" in *ActiveProfile*) follow ;; esac
            done
        '';
      };
    in
    {
      systemd.user.services.caffeine-follows-profile = {
        Unit = {
          Description = "Keep awake while on the performance profile";
          PartOf = [ "dms.service" ];
          After = [ "dms.service" ];
        };

        Service = {
          ExecStart = lib.getExe caffeine;
          Restart = "always";
          RestartSec = 5;
        };

        Install.WantedBy = [ "dms.service" ];
      };
    };
}
