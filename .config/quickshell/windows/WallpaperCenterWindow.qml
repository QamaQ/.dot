import Quickshell
import QtQuick
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// Selector de fondos, centrado bajo la barra
PanelWindow {
    visible: Wallpaper.centerOpen

    anchors {
        top: true
        left: true
        right: true
    }
    margins {
        top: Config.barHeight + 8
    }
    implicitHeight: 520
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "shell-wallpaper-center"

    // Solo el panel recibe clics
    mask: Region {
        item: wallpaperCenter
    }

    WallpaperCenter {
        id: wallpaperCenter
        width: 720
        height: 520
        anchors.horizontalCenter: parent.horizontalCenter
        y: 0
    }
}
