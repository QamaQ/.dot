import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

// Capa invisible bajo la barra: un clic fuera de un panel lo cierra
Variants {
    model: Quickshell.screens

    delegate: PanelWindow {
        required property var modelData
        screen: modelData
        visible: Notifications.panelOpen || Wallpaper.centerOpen || Tray.menuOpen || Media.popupOpen || Time.calendarOpen || SystemMenu.open || Network.open

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        margins {
            top: Config.barHeight
        }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "shell-click-catcher"

        MouseArea {
            anchors.fill: parent
            onClicked: {
                Notifications.panelOpen = false;
                Wallpaper.centerOpen = false;
                Tray.close();
                Media.closePopup();
                Time.closeCalendar();
                SystemMenu.close();
                Network.close();
            }
        }
    }
}
