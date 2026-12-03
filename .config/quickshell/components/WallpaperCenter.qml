import QtQuick
import qs.config
import qs.services

// Selector de fondos: miniaturas, elegir uno y ajustes de rotación.
Rectangle {
    id: root

    readonly property int thumbW: 200
    readonly property int thumbH: 112

    radius: 14
    color: Config.panelColor
    clip: true

    // Cabecera
    Item {
        id: header
        x: 16
        y: 12
        width: root.width - 32
        height: 30

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: "Fondos de pantalla"
            color: Config.textColor
            font.family: Config.fontFamily
            font.pixelSize: 15
            font.weight: Font.DemiBold
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            PillButton {
                label: Wallpaper.random ? "Aleatorio: on" : "Aleatorio: off"
                active: Wallpaper.random
                onClicked: Wallpaper.toggleRandom()
            }

            PillButton {
                label: Wallpaper.intervalLabel
                active: Wallpaper.intervalMs > 0
                onClicked: Wallpaper.cycleInterval()
            }
            PillButton {
                label: Wallpaper.blurEnabled ? "Blur: on" : "Blur: off"
                active: Wallpaper.blurEnabled
                onClicked: Wallpaper.toggleBlur()
            }
            PillButton {
                label: "Siguiente"
                onClicked: Wallpaper.next()
            }

            PillButton {
                label: "×"
                onClicked: Wallpaper.centerOpen = false
            }
        }
    }

    GridView {
        id: grid
        x: 12
        y: header.y + header.height + 10
        width: root.width - 24
        height: root.height - y - 12
        clip: true
        cellWidth: root.thumbW + 16
        cellHeight: root.thumbH + 50
        model: Wallpaper.files

        delegate: Item {
            id: cell
            required property var modelData
            required property int index

            width: grid.cellWidth
            height: grid.cellHeight

            Rectangle {
                id: frame
                readonly property bool selected: Wallpaper.index === cell.index

                anchors.centerIn: parent
                width: root.thumbW
                height: root.thumbH + 26
                radius: 10
                color: Config.cardColor
                border.width: selected ? 2 : 0
                border.color: Config.accentColor

                Image {
                    x: 4
                    y: 4
                    width: frame.width - 8
                    height: root.thumbH - 8
                    source: "file://" + encodeURI(cell.modelData)
                    asynchronous: true
                    cache: true
                    smooth: true
                    fillMode: Image.PreserveAspectCrop
                    sourceSize.width: 320
                }

                Text {
                    x: 8
                    y: root.thumbH - 2
                    width: frame.width - 16
                    height: 22
                    verticalAlignment: Text.AlignVCenter
                    text: cell.modelData.split("/").pop()
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: frame.selected ? Config.accentColor : Config.dimColor
                    font.family: Config.fontFamily
                    font.pixelSize: 10
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Wallpaper.setIndex(cell.index)
                }
            }
        }
    }

    Text {
        anchors.centerIn: parent
        visible: grid.count === 0
        text: "No hay imágenes en\n" + Config.wallpaperDir
        horizontalAlignment: Text.AlignHCenter
        color: Config.dimColor
        font.family: Config.fontFamily
        font.pixelSize: 12
    }
}
