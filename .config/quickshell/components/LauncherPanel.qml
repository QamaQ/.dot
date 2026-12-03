import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.config
import qs.services

// Panel del lanzador: buscador y lista de resultados.
Rectangle {
    id: root

    width: 560
    height: col.height + 28
    radius: 20
    color: Config.panelColor
    border.width: 1
    border.color: "#22ffffff"

    // Absorbe los clics dentro del panel para que no cierren el lanzador
    MouseArea {
        anchors.fill: parent
    }

    // Al abrir: limpiar el buscador y enfocarlo
    Connections {
        target: Launcher
        function onOpenChanged() {
            if (Launcher.open) {
                input.text = "";
                input.forceActiveFocus();
            }
        }
        function onSelectedChanged() {
            list.positionViewAtIndex(Launcher.selected, ListView.Contain);
        }
    }

    Column {
        id: col
        x: 14
        y: 14
        width: root.width - 28
        spacing: 10

        // Buscador
        Rectangle {
            width: parent.width
            height: 46
            radius: 14
            color: "#1affffff"

            Text {
                x: 16
                anchors.verticalCenter: parent.verticalCenter
                text: "search"
                color: Config.dimColor
                font.family: Config.iconFont
                font.pixelSize: 20
            }

            TextInput {
                id: input
                anchors.fill: parent
                anchors.leftMargin: 46
                anchors.rightMargin: 16
                verticalAlignment: TextInput.AlignVCenter
                color: Config.textColor
                font.family: Config.fontFamily
                font.pixelSize: 15
                focus: true
                selectByMouse: true
                onTextChanged: Launcher.query = text
                Keys.onUpPressed: Launcher.move(-1)
                Keys.onDownPressed: Launcher.move(1)
                Keys.onReturnPressed: Launcher.launch()
                Keys.onEnterPressed: Launcher.launch()
                Keys.onEscapePressed: Launcher.close()

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: input.text === ""
                    text: "Buscar aplicaciones…"
                    color: Config.dimColor
                    font.family: Config.fontFamily
                    font.pixelSize: 15
                }
            }
        }

        // Resultados
        ListView {
            id: list
            width: parent.width
            height: Math.min(contentHeight, 8 * 52)
            clip: true
            interactive: false
            spacing: 2
            model: Launcher.results

            delegate: Rectangle {
                id: item
                required property var modelData
                required property int index

                width: list.width
                height: 52
                radius: 12
                color: item.index === Launcher.selected ? "#33ffffff" : "transparent"

                IconImage {
                    x: 10
                    y: 10
                    implicitSize: 32
                    source: Quickshell.iconPath(item.modelData.icon || "", true)
                }

                Column {
                    x: 54
                    y: 9
                    width: item.width - 66
                    spacing: 1

                    Text {
                        width: parent.width
                        text: item.modelData.name
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: Config.textColor
                        font.family: Config.fontFamily
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }

                    Text {
                        width: parent.width
                        visible: text !== ""
                        text: item.modelData.genericName || item.modelData.comment || ""
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: Config.dimColor
                        font.family: Config.fontFamily
                        font.pixelSize: 10
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: Launcher.selected = item.index
                    onClicked: Launcher.launch(item.index)
                }
            }
        }

        Text {
            width: parent.width
            visible: Launcher.results.length === 0
            horizontalAlignment: Text.AlignHCenter
            text: Launcher.query === "" ? "" : "Sin resultados"
            color: Config.dimColor
            font.family: Config.fontFamily
            font.pixelSize: 12
        }
    }
}
