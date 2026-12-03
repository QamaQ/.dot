import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// Tarjeta de reproducción, centrada bajo la barra
PanelWindow {
    visible: Media.popupOpen

    anchors {
        top: true
        left: true
        right: true
    }
    margins {
        top: Config.barHeight + 8
    }
    implicitHeight: card.height
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "shell-media"

    // Solo la tarjeta recibe clics
    mask: Region {
        item: card
    }

    MediaPopup {
        id: card
        anchors.horizontalCenter: parent.horizontalCenter
        y: 0
    }
}
