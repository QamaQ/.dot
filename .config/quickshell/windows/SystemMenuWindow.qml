import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// Menú del sistema, bajo el icono de la barra, en el monitor donde se abrió
Variants {
    model: Quickshell.screens

    delegate: PanelWindow {
        required property var modelData
        screen: modelData
        visible: SystemMenu.open && SystemMenu.screenName === modelData.name

        anchors {
            top: true
            left: true
        }
        margins {
            top: Config.barHeight + 6
            left: 8
        }
        implicitWidth: panel.width
        implicitHeight: panel.height
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "shell-system-menu"

        SystemMenuPanel {
            id: panel
        }
    }
}
