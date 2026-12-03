import QtQuick
import qs.config
import qs.services

// Píldora con icono, barra y porcentaje para volumen o brillo.
Rectangle {
    id: root

    readonly property bool isVolume: Osd.kind === "volume"
    readonly property int level: isVolume ? (Audio.muted ? 0 : Audio.percent) : Brightness.percent

    readonly property string icon: isVolume ? (Audio.muted || Audio.percent === 0 ? "volume_off" : Audio.percent < 50 ? "volume_down" : "volume_up") : (Brightness.percent < 30 ? "brightness_low" : Brightness.percent < 70 ? "brightness_medium" : "brightness_high")

    width: 260
    height: 48
    radius: 24
    color: Config.panelColor
    border.width: 1
    border.color: "#22ffffff"

    Text {
        x: 16
        anchors.verticalCenter: parent.verticalCenter
        text: root.icon
        color: Config.textColor
        font.family: Config.iconFont
        font.pixelSize: 22
    }

    // Barra de nivel
    Rectangle {
        x: 52
        y: (root.height - height) / 2
        width: root.width - 112
        height: 6
        radius: 3
        color: "#33ffffff"

        Rectangle {
            width: parent.width * Math.min(1, root.level / 100)
            height: parent.height
            radius: 3
            color: root.isVolume && Audio.muted ? Config.dimColor : "#ffffff"

            Behavior on width {
                NumberAnimation {
                    duration: 120
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    Text {
        x: root.width - 60
        width: 44
        y: (root.height - height) / 2
        horizontalAlignment: Text.AlignRight
        text: root.level + "%"
        color: Config.textColor
        font.family: Config.fontFamily
        font.pixelSize: 12
        font.weight: Font.DemiBold
    }
}
