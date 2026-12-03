import QtQuick
import Quickshell
import qs.config
import qs.services

// Menú de una app de la bandeja. Permite entrar en submenús y volver atrás.
Rectangle {
    id: root

    radius: 12
    color: Config.panelColor
    clip: true
    // Altura según el contenido: cabecera + entradas + margen inferior
    implicitHeight: column.y + column.height + 8
    border.width: 1
    border.color: "#33ffffff"

    QsMenuOpener {
        id: opener
        menu: Tray.currentMenu
    }

    // Cabecera
    Item {
        id: header
        x: 10
        y: 8
        width: root.width - 20
        height: 26

        Text {
            id: backText
            visible: Tray.stack.length > 1
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: "‹ Volver"
            color: Config.accentColor
            font.family: Config.fontFamily
            font.pixelSize: 12
            font.weight: Font.Medium

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Tray.back()
            }
        }

        Text {
            x: Tray.stack.length > 1 ? 64 : 0
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - x
            text: Tray.owner ? (Tray.owner.tooltipTitle || Tray.owner.id || "") : ""
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Config.dimColor
            font.family: Config.fontFamily
            font.pixelSize: 12
        }
    }

    // Entradas del menú
    Column {
        id: column
        x: 8
        y: header.y + header.height + 6
        width: root.width - 16
        spacing: 2

        Repeater {
            model: opener.children

            delegate: Item {
                id: entry
                required property var modelData

                width: column.width
                height: modelData.isSeparator ? 9 : 30

                // Separador
                Rectangle {
                    visible: entry.modelData.isSeparator
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 16
                    height: 1
                    color: "#33ffffff"
                }

                // Entrada normal
                Rectangle {
                    visible: !entry.modelData.isSeparator
                    anchors.fill: parent
                    radius: 8
                    color: rowArea.containsMouse && entry.modelData.enabled ? "#33ffffff" : "transparent"

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.right: arrow.left
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: entry.modelData.text || ""
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        opacity: entry.modelData.enabled ? 1 : 0.4
                        color: Config.textColor
                        font.family: Config.fontFamily
                        font.pixelSize: 12
                    }

                    Text {
                        id: arrow
                        visible: entry.modelData.hasChildren
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: "›"
                        color: Config.dimColor
                        font.family: Config.fontFamily
                        font.pixelSize: 14
                    }

                    MouseArea {
                        id: rowArea
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: entry.modelData.enabled
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (entry.modelData.hasChildren) {
                                Tray.push(entry.modelData);
                            } else {
                                entry.modelData.triggered();
                                Tray.close();
                            }
                        }
                    }
                }
            }
        }
    }
}
