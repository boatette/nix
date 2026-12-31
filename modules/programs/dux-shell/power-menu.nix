{ inputs, ... }:
{
  flake.modules.homeManager.boatette.programs.dux-shell.settings = {
    powerMenuGridLayout = true;

    powerMenuActions = [
      "lock"
      "suspend"
      "logout"
      "reboot"
      "poweroff"
    ];

    customPowerButtons = [
      {
        label = "Rebuild-boot";
        icon = "deployed_code_update";
        command = ''foot sh -c "${inputs.self.lib.rebuild.os "boot"} && systemctl reboot"'';
      }
    ];
  };
}
