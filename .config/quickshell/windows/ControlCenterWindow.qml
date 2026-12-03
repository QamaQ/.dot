import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// Centro de control de red, en la esquina superior derecha bajo la barra
PanelWindow {
    visible: Network.open

    anchors {
        top: true
        right: true
    }
    margins {
        top: Config.barHeight + 8
        right: 8
    }
    implicitWidth: panel.width
    implicitHeight: panel.height
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "shell-network"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    // Solo el panel recibe clics
    mask: Region {
        item: panel
    }

    ControlCenterPanel {
        id: panel
        y: 0
    }
}
