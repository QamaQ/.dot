import QtQuick
import qs.config
import qs.services

// Panel con el historial, silencio y controles.
Rectangle {
    id: root

    radius: 14
    color: Config.panelColor
    clip: true

    // Cabecera
    Item {
        id: header
        x: 14
        y: 12
        width: root.width - 28
        height: 28

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: "Notificaciones"
            color: Config.textColor
            font.family: Config.fontFamily
            font.pixelSize: 15
            font.bold: true
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Rectangle {
                width: dndLabel.implicitWidth + 18
                height: 24
                radius: 12
                color: Notifications.dnd ? Config.accentColor : (dndArea.containsMouse ? "#3a3a3a" : "#2a2a2a")

                Text {
                    id: dndLabel
                    anchors.centerIn: parent
                    text: Notifications.dnd ? "Silencio ON" : "Silencio"
                    color: Notifications.dnd ? "#000000" : Config.textColor
                    font.family: Config.fontFamily
                    font.pixelSize: 11
                }

                MouseArea {
                    id: dndArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: Notifications.toggleDnd()
                }
            }

            Rectangle {
                visible: Notifications.count > 0
                width: clearLabel.implicitWidth + 18
                height: 24
                radius: 12
                color: clearArea.containsMouse ? "#3a3a3a" : "#2a2a2a"

                Text {
                    id: clearLabel
                    anchors.centerIn: parent
                    text: "Limpiar"
                    color: Config.textColor
                    font.family: Config.fontFamily
                    font.pixelSize: 11
                }

                MouseArea {
                    id: clearArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: Notifications.clearAll()
                }
            }

            Rectangle {
                width: 24
                height: 24
                radius: 12
                color: closeArea.containsMouse ? "#3a3a3a" : "#2a2a2a"

                Text {
                    anchors.centerIn: parent
                    text: "×"
                    color: Config.textColor
                    font.family: Config.fontFamily
                    font.pixelSize: 14
                }

                MouseArea {
                    id: closeArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: Notifications.togglePanel()
                }
            }
        }
    }

    ListView {
        id: list
        x: 10
        y: header.y + header.height + 10
        width: root.width - 20
        height: root.height - y - 10
        clip: true
        spacing: 8
        model: Notifications.history

        delegate: Rectangle {
            id: card
            required property var modelData

            width: list.width
            height: cardBody.height + 20
            radius: 10
            color: Config.cardColor

            // Clic en la tarjeta: ejecuta la acción principal y la descarta
            MouseArea {
                anchors.fill: parent
                onClicked: Notifications.activate(card.modelData)
            }

            Column {
                id: cardBody
                x: 10
                y: 10
                width: parent.width - 44
                spacing: 3

                Text {
                    width: parent.width
                    text: card.modelData.appName
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Config.dimColor
                    font.family: Config.fontFamily
                    font.pixelSize: 10
                }

                Text {
                    width: parent.width
                    text: card.modelData.summary
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    color: Config.textColor
                    font.family: Config.fontFamily
                    font.pixelSize: 13
                    font.bold: true
                }

                Text {
                    width: parent.width
                    visible: text !== ""
                    text: card.modelData.body
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    color: Config.dimColor
                    font.family: Config.fontFamily
                    font.pixelSize: 11
                }

                // Botones de acción (la acción "default" se activa al hacer clic en la tarjeta)
                Row {
                    id: actionRow
                    spacing: 6
                    visible: actionRep.count > 0

                    Repeater {
                        id: actionRep
                        model: card.modelData.actions

                        delegate: Rectangle {
                            id: actBtn
                            required property var modelData

                            visible: modelData.identifier !== "default"
                            width: actLabel.implicitWidth + 16
                            height: 22
                            radius: 11
                            color: actArea.containsMouse ? "#4a4a4a" : "#3a3a3a"

                            Text {
                                id: actLabel
                                anchors.centerIn: parent
                                text: actBtn.modelData.text
                                textFormat: Text.PlainText
                                color: Config.textColor
                                font.family: Config.fontFamily
                                font.pixelSize: 11
                            }

                            MouseArea {
                                id: actArea
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    try {
                                        actBtn.modelData.invoke();
                                    } catch (e) {}
                                    Notifications.dismiss(card.modelData);
                                }
                            }
                        }
                    }
                }
            }

            // Botón para descartar esta notificación
            Text {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.topMargin: 6
                anchors.rightMargin: 8
                width: 20
                height: 20
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: "×"
                color: Config.dimColor
                font.family: Config.fontFamily
                font.pixelSize: 16

                MouseArea {
                    anchors.fill: parent
                    onClicked: Notifications.dismiss(card.modelData)
                }
            }
        }

        Text {
            anchors.centerIn: parent
            visible: list.count === 0
            text: Notifications.dnd ? "Silencio activo. Las nuevas aparecerán aquí." : "Sin notificaciones"
            color: Config.dimColor
            font.family: Config.fontFamily
            font.pixelSize: 12
        }
    }
}
