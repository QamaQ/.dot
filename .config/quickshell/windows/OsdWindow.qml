import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services

// Indicador de volumen o brillo, centrado abajo
PanelWindow {
    visible: Osd.visibleNow

    anchors {
        bottom: true
        left: true
        right: true
    }
    margins {
        bottom: 80
    }
    implicitHeight: pill.height
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "shell-osd"

    // Solo la píldora recibe clics; el resto de la franja deja pasar el ratón
    mask: Region {
        item: pill
    }

    OsdPill {
        id: pill
        anchors.horizontalCenter: parent.horizontalCenter
        y: 0
    }
}
