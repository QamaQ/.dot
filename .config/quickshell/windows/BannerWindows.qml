import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services

// Banners de notificación, en la esquina superior derecha, debajo de la barra
Variants {
    model: Quickshell.screens

    delegate: PanelWindow {
        required property var modelData
        screen: modelData
        visible: Notifications.toasts.length > 0

        anchors {
            top: true
            right: true
        }
        margins {
            top: Config.barHeight + 10
            right: 12
        }
        implicitWidth: stack.width
        implicitHeight: stack.height
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "shell-banners"

        // Solo los banners reciben clics
        mask: Region {
            item: stack
        }

        Column {
            id: stack
            width: Config.notifyCardWidth
            spacing: 8

            // ScriptModel mantiene cada banner vivo cuando llegan otros nuevos
            Repeater {
                model: ScriptModel {
                    values: Notifications.toasts
                    objectProp: "id"
                }

                delegate: NotificationBanner {}
            }
        }
    }
}
