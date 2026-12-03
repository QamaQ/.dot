import QtQuick
import qs.config

// Botón circular de control: anterior, reproducir/pausar, siguiente.
Rectangle {
    id: root

    property string icon: ""
    property int size: 36
    property bool primary: false
    signal clicked

    width: size
    height: size
    radius: size / 2
    color: primary ? "#ffffff" : (area.containsMouse ? "#33ffffff" : "transparent")
    opacity: enabled ? 1 : 0.35

    Text {
        anchors.centerIn: parent
        text: root.icon
        color: root.primary ? "#000000" : "#ffffff"
        font.family: Config.iconFont
        font.pixelSize: root.primary ? 26 : 20
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
