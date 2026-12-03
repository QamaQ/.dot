import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components

// Barra superior en cada monitor
Variants {
    model: Quickshell.screens

    delegate: PanelWindow {
        required property var modelData
        screen: modelData

        anchors {
            top: true
            left: true
            right: true
        }
        implicitHeight: bar.height
        color: "transparent"
        exclusionMode: ExclusionMode.Auto
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "shell-bar"

        Bar {
            id: bar
            screenName: modelData.name
            anchors.left: parent.left
            anchors.right: parent.right
            y: 0
        }
    }
}
