import "../services"
import "../components"

PillContainer {
    visible: BarState.hasBattery
    horizontalPadding: 6

    ModuleItem {
        text: BarState.batteryPct + "% " + BarState.batteryIcon
        horizontalPadding: 0
        horizontalMargin: 0
        baseColor: BarState.batteryCritical ? BarState.criticalColor : BarState.accent
        hoverColor: BarState.batteryCritical ? BarState.criticalColor : BarState.hoverColor
    }
}
