import QtQuick
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services

// Barra superior: fecha a la izquierda; centro con portada, hora y ecualizador
// (los dos últimos solo mientras hay reproducción); bandeja, fondo, campana y batería a la derecha.
Rectangle {
    id: root

    property string screenName: ""

    height: Config.barHeight
    color: Config.barColor

    readonly property bool showBatteryIcon: Config.batteryStyle !== "percent"
    readonly property bool showBatteryText: Config.batteryStyle !== "icon"
    readonly property color batteryColor: Battery.low ? Config.lowColor : Config.textColor
    readonly property color chargeColor: "#7ee787"
    readonly property color batteryEmpty: "#bfbfbf"
    readonly property color percentColor: Config.barColor

    // Icono del sistema, nombre de la app activa y espacios de trabajo
    Row {
        anchors.left: parent.left
        anchors.leftMargin: 10
        height: root.height
        spacing: 12

        Item {
            width: 24
            height: root.height

            Text {
                anchors.centerIn: parent
                text: "grid_view"
                color: SystemMenu.open && SystemMenu.screenName === root.screenName ? Config.accentColor : Config.textColor
                font.family: Config.iconFont
                font.pixelSize: 17
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: SystemMenu.toggle(root.screenName)
            }
        }

        ActiveApp {
            screenName: root.screenName
            height: root.height
        }

        Workspaces {
            screenName: root.screenName
            height: root.height
        }
    }

    // Centro: portada, hora y ecualizador
    Row {
        anchors.centerIn: parent
        height: root.height
        spacing: 10

        // Portada del reproductor (clic: pausar)
        Item {
            visible: Media.playing
            width: 22
            height: root.height

            ClippingRectangle {
                x: 0
                y: (parent.height - height) / 2
                width: 22
                height: 22
                radius: 5
                color: "#1a1a1a"

                Image {
                    anchors.fill: parent
                    visible: Media.artUrl !== ""
                    source: Media.artUrl
                    asynchronous: true
                    fillMode: Image.PreserveAspectCrop
                    sourceSize.width: 44
                    sourceSize.height: 44
                }

                Text {
                    anchors.centerIn: parent
                    visible: Media.artUrl === ""
                    text: "music_note"
                    color: Config.dimColor
                    font.family: Config.iconFont
                    font.pixelSize: 14
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Media.togglePopup()
            }
        }

        // Hora (clic: calendario)
        Item {
            width: timeText.implicitWidth
            height: root.height

            Text {
                id: timeText
                height: root.height
                verticalAlignment: Text.AlignVCenter
                text: Time.hhmm
                color: Config.textColor
                font.family: Config.fontFamily
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Time.toggleCalendar()
            }
        }

        // Ecualizador animado (solo mientras suena algo)
        Item {
            visible: Media.playing
            width: 18
            height: root.height

            Equalizer {
                x: 0
                y: (parent.height - height) / 2
                running: Media.playing
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Media.togglePopup()
            }
        }
    }

    // Zona derecha
    Row {
        anchors.right: parent.right
        anchors.rightMargin: 14
        height: root.height
        spacing: 18

        // Bandeja del sistema
        Row {
            visible: Config.trayEnabled
            height: root.height
            spacing: 8

            Repeater {
                model: Config.trayEnabled ? SystemTray.items : null

                delegate: TrayButton {
                    required property var modelData
                    trayItem: modelData
                    screenName: root.screenName
                    barWidth: root.width
                }
            }
        }
        // Red (clic: centro de control)
        Item {
            width: 22
            height: root.height

            Text {
                anchors.centerIn: parent
                text: Network.icon
                color: Network.open && Network.screenName === root.screenName ? Config.accentColor : (Network.weakSignal ? Config.lowColor : Config.textColor)
                font.family: Config.iconFont
                font.pixelSize: 18
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Network.toggle(root.screenName)
            }
        }
        // Selector de fondos
        Item {
            width: 22
            height: root.height

            Text {
                anchors.fill: parent
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: "wallpaper"
                color: Config.textColor
                font.family: Config.iconFont
                font.pixelSize: 18
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Wallpaper.toggleCenter()
            }
        }

        // Campana con contador
        Item {
            width: 22
            height: root.height

            Text {
                anchors.fill: parent
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: Notifications.dnd ? "notifications_off" : "notifications"
                color: Notifications.dnd ? Config.dimColor : Config.textColor
                font.family: Config.iconFont
                font.pixelSize: 18
            }

            Rectangle {
                visible: Notifications.count > 0 && !Notifications.dnd
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.topMargin: 4
                height: 13
                width: Math.max(13, badgeText.implicitWidth + 8)
                radius: 7
                color: Config.accentColor

                Text {
                    id: badgeText
                    anchors.centerIn: parent
                    text: Notifications.count > 9 ? "9+" : Notifications.count
                    color: "#000000"
                    font.family: Config.fontFamily
                    font.pixelSize: 9
                    font.weight: Font.Bold
                }
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: function (mouse) {
                    if (mouse.button === Qt.RightButton)
                        Notifications.toggleDnd();
                    else
                        Notifications.togglePanel();
                }
            }
        }

        // Batería
        Item {
            width: root.showBatteryIcon ? 46 : batteryText.implicitWidth
            height: root.height

            Rectangle {
                id: body
                visible: root.showBatteryIcon
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 42
                height: 16
                radius: 4
                color: root.batteryEmpty
                border.width: 1
                border.color: Battery.charging ? root.chargeColor : root.batteryColor

                Rectangle {
                    x: 2
                    y: 2
                    height: body.height - 4
                    width: Math.max(0, (body.width - 4) * Battery.percent / 100)
                    radius: 2
                    color: Battery.charging ? root.chargeColor : root.batteryColor
                }

                Text {
                    visible: root.showBatteryText
                    anchors.centerIn: parent
                    text: Battery.label
                    color: root.percentColor
                    font.family: Config.fontFamily
                    font.pixelSize: 9
                    font.weight: Font.Bold
                }
            }

            Rectangle {
                visible: root.showBatteryIcon
                anchors.left: body.right
                anchors.leftMargin: 1
                anchors.verticalCenter: body.verticalCenter
                width: 2
                height: 6
                radius: 1
                color: body.border.color
            }

            Text {
                id: batteryText
                visible: !root.showBatteryIcon
                anchors.verticalCenter: parent.verticalCenter
                text: Battery.label
                color: Battery.charging ? root.chargeColor : root.batteryColor
                font.family: Config.fontFamily
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }
        }
    }
}
