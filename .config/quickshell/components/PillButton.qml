import QtQuick
import qs.config

// Botón pequeño con texto, reutilizable.
Rectangle {
    id: root

    property string label: ""
    property bool active: false
    signal clicked

    width: pillText.implicitWidth + 18
    height: 26
    radius: 13
    color: active ? Config.accentColor : (area.containsMouse ? "#3a3a3a" : "#2a2a2a")

    Text {
        id: pillText
        anchors.centerIn: parent
        text: root.label
        color: root.active ? "#000000" : Config.textColor
        font.family: Config.fontFamily
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
