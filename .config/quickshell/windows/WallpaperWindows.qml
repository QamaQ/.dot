import Quickshell
import Quickshell.Wayland
import qs.components
import QtQuick

// Fondo de pantalla en cada monitor (capa inferior, bajo todo)
Variants {
    model: Quickshell.screens

    delegate: PanelWindow {
        required property var modelData
        screen: modelData

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        color: "#000000"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "shell-wallpaper"

        WallpaperView {
            anchors.fill: parent
        }
    }
}
