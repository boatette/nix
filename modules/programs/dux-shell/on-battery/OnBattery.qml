import QtQuick
import qs.Common
import qs.Modules.Plugins
import qs.Services

PluginComponent {
    pillIcon: BatteryService.getBatteryIcon()
    pillText: `${BatteryService.displayBatteryLevelText}%`
    pillIconColor: BatteryService.isLowBattery ? Theme.error : Theme.widgetIconColor

    pillClickAction: (x, y, width, section, screen) => {
        // toggleBattery does nothing until the popout has been loaded
        PopoutService.batteryPopoutLoader.active = true;
        PopoutService.toggleBattery(x, y, width, section, screen);
    }

    _visibilityOverride: true
    _visibilityOverrideValue: !BatteryService.isPluggedIn

    Component.onCompleted: BatteryService.addRef()
    Component.onDestruction: BatteryService.removeRef()
}
