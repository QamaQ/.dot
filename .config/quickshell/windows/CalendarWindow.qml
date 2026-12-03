import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// Calendario centrado bajo la barra. Al abrirlo vuelve a mostrar el mes actual.
PanelWindow {
    id: win
    visible: Time.calendarOpen

    anchors {
        top: true
        left: true
        right: true
    }
    margins {
        top: Config.barHeight + 8
    }
    implicitHeight: cal.height
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "shell-calendar"

    onVisibleChanged: {
        if (visible)
            cal.goToday();
    }

    // Solo el calendario recibe clics
    mask: Region {
        item: cal
    }

    CalendarCard {
        id: cal
        anchors.horizontalCenter: parent.horizontalCenter
        y: 0
    }
}
