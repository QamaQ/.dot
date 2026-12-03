import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services

// Lanzador a pantalla completa con fondo oscurecido. Clic fuera o Escape lo cierran.
PanelWindow {
    visible: Launcher.open

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "shell-launcher"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    Rectangle {
        anchors.fill: parent
        color: "#66000000"
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Launcher.close()
    }

    LauncherPanel {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.18
    }
}
