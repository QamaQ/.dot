import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services

// Tarjeta de reproducción: portada difuminada de fondo, barras animadas, progreso y controles.
Rectangle {
    id: root

    width: 340
    height: 200
    radius: 22
    clip: true
    color: "#14141a"
    border.width: 1
    border.color: "#22ffffff"

    readonly property real progress: Media.length > 0 ? Math.min(1, Media.position / Media.length) : 0

    // Formato m:ss
    function fmt(sec) {
        if (!(sec > 0))
            return "0:00";
        var s = Math.floor(sec);
        var m = Math.floor(s / 60);
        var r = s % 60;
        return m + ":" + (r < 10 ? "0" : "") + r;
    }

    // Fondo: portada difuminada
    Image {
        anchors.fill: parent
        visible: Media.artUrl !== ""
        source: Media.artUrl
        asynchronous: true
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: 160
        sourceSize.height: 160
        layer.enabled: true
        layer.effect: MultiEffect {
            blurEnabled: true
            blur: 1.0
            blurMax: 64
            autoPaddingEnabled: false
        }
    }

    // Oscurecer para que el texto se lea
    Rectangle {
        anchors.fill: parent
        color: "#b3000000"
    }

    // Barras animadas de fondo
    Equalizer {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 6
        height: 90
        barCount: 28
        barWidth: 5
        barSpacing: 3
        barColor: "#ffffff"
        running: Media.isPlaying
        opacity: 0.18
    }

    // Portada
    ClippingRectangle {
        x: 16
        y: 16
        width: 96
        height: 96
        radius: 16
        color: "#2a2a2a"

        Image {
            anchors.fill: parent
            visible: Media.artUrl !== ""
            source: Media.artUrl
            asynchronous: true
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: 192
            sourceSize.height: 192
        }

        Text {
            anchors.centerIn: parent
            visible: Media.artUrl === ""
            text: "music_note"
            color: Config.dimColor
            font.family: Config.iconFont
            font.pixelSize: 36
        }
    }

    // Título y artista
    Column {
        x: 128
        y: 22
        width: root.width - x - 16
        spacing: 3

        Text {
            width: parent.width
            text: Media.title
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Config.textColor
            font.family: Config.fontFamily
            font.pixelSize: 16
            font.weight: Font.DemiBold
        }

        Text {
            width: parent.width
            text: Media.artist
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Config.dimColor
            font.family: Config.fontFamily
            font.pixelSize: 12
        }
    }

    // Barra de progreso (clic para saltar, si el reproductor lo permite)
    Item {
        id: track
        x: 16
        y: 126
        width: root.width - 32
        height: 4

        Rectangle {
            anchors.fill: parent
            radius: 2
            color: "#33ffffff"
        }

        Rectangle {
            width: parent.width * root.progress
            height: parent.height
            radius: 2
            color: "#ffffff"
        }

        MouseArea {
            anchors.fill: parent
            anchors.topMargin: -8
            anchors.bottomMargin: -8
            enabled: Media.canSeek && Media.length > 0
            cursorShape: Qt.PointingHandCursor
            onClicked: function (mouse) {
                Media.seek(mouse.x / track.width * Media.length);
            }
        }
    }

    // Tiempos
    Text {
        x: 16
        y: 136
        text: root.fmt(Media.position)
        color: "#bfbfbf"
        font.family: Config.fontFamily
        font.pixelSize: 10
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 16
        y: 136
        text: "-" + root.fmt(Media.length - Media.position)
        color: "#bfbfbf"
        font.family: Config.fontFamily
        font.pixelSize: 10
    }

    // Controles
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 152
        spacing: 26

        MediaButton {
            icon: "skip_previous"
            size: 34
            enabled: Media.canPrevious
            onClicked: Media.previous()
        }

        MediaButton {
            icon: Media.isPlaying ? "pause" : "play_arrow"
            size: 46
            primary: true
            onClicked: Media.togglePlay()
        }

        MediaButton {
            icon: "skip_next"
            size: 34
            enabled: Media.canNext
            onClicked: Media.next()
        }
    }
}
