import QtQuick
import Quickshell
import qs.config
import qs.services

// Menú del sistema: acciones generales y de la ventana activa.
Rectangle {
    id: root

    width: 240
    height: col.height + 20
    radius: 16
    color: Config.panelColor
    border.width: 1
    border.color: "#22ffffff"

    readonly property var entries: [
        {
            label: "Bloquear pantalla",
            icon: "lock",
            cmd: ["loginctl", "lock-session"]
        },
        {
            label: "Suspender",
            icon: "bedtime",
            cmd: ["systemctl", "suspend"]
        },
        {
            label: "Cerrar sesión",
            icon: "logout",
            cmd: ["hyprctl", "dispatch", "exit"]
        },
        {
            sep: true
        },
        {
            label: "Reiniciar",
            icon: "restart_alt",
            cmd: ["systemctl", "reboot"]
        },
        {
            label: "Apagar",
            icon: "power_settings_new",
            cmd: ["systemctl", "poweroff"]
        },
        {
            sep: true
        },
        {
            label: "Cerrar ventana",
            icon: "close",
            cmd: ["hyprctl", "dispatch", "killactive"]
        },
        {
            label: "Pantalla completa",
            icon: "fullscreen",
            cmd: ["hyprctl", "dispatch", "fullscreen", "0"]
        },
        {
            label: "Flotante / mosaico",
            icon: "picture_in_picture",
            cmd: ["hyprctl", "dispatch", "togglefloating"]
        }
    ]

    function run(cmd) {
        SystemMenu.close();
        Quickshell.execDetached(cmd);
    }

    Column {
        id: col
        x: 10
        y: 10
        width: root.width - 20
        spacing: 2

        Repeater {
            model: root.entries

            delegate: Item {
                required property var modelData

                width: col.width
                height: modelData.sep === true ? 9 : 32

                // Separador
                Rectangle {
                    visible: modelData.sep === true
                    anchors.centerIn: parent
                    width: parent.width - 16
                    height: 1
                    color: "#22ffffff"
                }

                // Entrada
                Rectangle {
                    visible: modelData.sep !== true
                    anchors.fill: parent
                    radius: 9
                    color: rowArea.containsMouse ? "#33ffffff" : "transparent"

                    Text {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.icon || ""
                        color: Config.textColor
                        font.family: Config.iconFont
                        font.pixelSize: 18
                    }

                    Text {
                        x: 38
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.label || ""
                        color: Config.textColor
                        font.family: Config.fontFamily
                        font.pixelSize: 12
                    }

                    MouseArea {
                        id: rowArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.run(modelData.cmd)
                    }
                }
            }
        }
    }
}
