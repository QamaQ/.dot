import Quickshell
import QtQuick
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// Historial de notificaciones (se abre desde la campana)
PanelWindow {
    visible: Notifications.panelOpen
    // visible: true

    anchors {
        top: true
        right: true
    }
    margins {
        top: Config.barHeight + 8
        right: 8
    }
    implicitWidth: Config.panelWidth
    implicitHeight: 480
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "shell-notifications"

    NotificationCenter {
        anchors.fill: parent
    }
}
