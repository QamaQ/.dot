import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// Menú de la bandeja, debajo de la barra y en el monitor del icono.
// Su altura se ajusta al contenido, también al abrir submenús.
Variants {
    model: Quickshell.screens

    delegate: PanelWindow {
        required property var modelData
        screen: modelData
        visible: Tray.menuOpen && Tray.menuScreen === modelData.name

        anchors {
            top: true
            left: true
        }
        margins {
            top: Config.barHeight + 6
            left: Tray.menuX
        }
        implicitWidth: Config.trayMenuWidth
        implicitHeight: menu.height
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "shell-tray-menu"

        TrayMenu {
            id: menu
            width: Config.trayMenuWidth
            height: implicitHeight
        }
    }
}
