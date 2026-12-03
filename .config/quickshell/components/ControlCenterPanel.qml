import QtQuick
// import Quickshell.Networking
import qs.config
import qs.services

// Centro de control de red: Wi-Fi on/off, conexión actual y redes disponibles.
Rectangle {
    id: root

    width: 320
    height: col.height + 32
    radius: 20
    color: Config.panelColor
    border.width: 1
    border.color: "#22ffffff"

    readonly property string statusText: {
        if (!Network.wifiEnabled)
            return "Desactivado";
        if (Network.connectedNet)
            return Network.connectedNet.name;
        if (Network.wiredConnected)
            return "Ethernet conectado";
        return "No conectado";
    }

    Column {
        id: col
        x: 16
        y: 16
        width: root.width - 32
        spacing: 12

        // Cabecera: icono, estado e interruptor de Wi-Fi
        Item {
            width: parent.width
            height: 40

            Rectangle {
                width: 40
                height: 40
                radius: 20
                color: Network.wifiEnabled ? Config.accentColor : "#2a2a2a"

                Text {
                    anchors.centerIn: parent
                    text: Network.wifiEnabled ? "wifi" : "wifi_off"
                    color: Network.wifiEnabled ? "#000000" : Config.textColor
                    font.family: Config.iconFont
                    font.pixelSize: 20
                }
            }

            Column {
                x: 52
                y: 4
                width: parent.width - 52 - 56
                spacing: 1

                Text {
                    text: "Wi-Fi"
                    color: Config.textColor
                    font.family: Config.fontFamily
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                Text {
                    width: parent.width
                    text: root.statusText
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Config.dimColor
                    font.family: Config.fontFamily
                    font.pixelSize: 11
                }
            }

            Rectangle {
                x: parent.width - 46
                y: 8
                width: 46
                height: 24
                radius: 12
                color: Network.wifiEnabled ? Config.accentColor : "#3a3a3a"

                Rectangle {
                    x: Network.wifiEnabled ? 24 : 2
                    y: 2
                    width: 20
                    height: 20
                    radius: 10
                    color: "#ffffff"

                    Behavior on x {
                        NumberAnimation {
                            duration: 150
                            easing.type: Easing.OutCubic
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Network.toggleWifi()
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 1
            color: "#22ffffff"
        }

        Text {
            text: "Redes disponibles"
            color: Config.dimColor
            font.family: Config.fontFamily
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }

        // Lista de redes
        ListView {
            id: list
            width: parent.width
            height: Math.min(contentHeight, 300)
            clip: true
            spacing: 4
            interactive: contentHeight > height
            model: Network.wifiEnabled ? Network.nets : []

            delegate: Rectangle {
                id: row
                required property var modelData

                readonly property bool isPending: Network.pending === modelData
                readonly property real strength: modelData.signalStrength

                width: list.width
                height: isPending ? 84 : 42
                radius: 12
                color: rowArea.containsMouse && !isPending ? "#2a2a2a" : "transparent"

                // Si la red pide contraseña, se pide en la fila
                // Connections {
                //     target: row.modelData
                //     function onConnectionFailed(reason) {
                //         if (reason === ConnectionFailReason.NoSecrets)
                //             Network.pending = row.modelData;
                //     }
                // }
                Connections {
                    target: row.modelData
                    function onConnectionFailed(reason) {
                        Network.onConnectFailed(row.modelData, reason);
                    }
                }
                Text {
                    x: 12
                    y: 11
                    text: row.strength > 0.66 ? "wifi" : (row.strength > 0.33 ? "wifi_2_bar" : "wifi_1_bar")
                    color: row.modelData.connected ? Config.accentColor : Config.textColor
                    font.family: Config.iconFont
                    font.pixelSize: 20
                }

                Text {
                    x: 44
                    y: 8
                    width: row.width - 44 - 90
                    text: row.modelData.name
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Config.textColor
                    font.family: Config.fontFamily
                    font.pixelSize: 13
                    font.weight: row.modelData.connected ? Font.DemiBold : Font.Normal
                }

                Text {
                    x: 44
                    y: 25
                    text: row.modelData.stateChanging ? "Conectando…" : (row.modelData.connected ? "Conectado" : "")
                    color: Config.dimColor
                    font.family: Config.fontFamily
                    font.pixelSize: 10
                }

                Text {
                    x: row.width - 90
                    y: 13
                    width: 78
                    horizontalAlignment: Text.AlignRight
                    text: row.modelData.connected ? "Desconectar" : "Conectar"
                    color: Config.accentColor
                    font.family: Config.fontFamily
                    font.pixelSize: 11
                }

                MouseArea {
                    id: rowArea
                    x: 0
                    y: 0
                    width: row.width
                    height: 42
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Network.connectOrAsk(row.modelData)
                }

                // Campo de contraseña
                Rectangle {
                    visible: row.isPending
                    x: 44
                    y: 46
                    width: row.width - 56
                    height: 30
                    radius: 8
                    color: "#2a2a2a"

                    TextInput {
                        id: pwd
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        color: Config.textColor
                        font.family: Config.fontFamily
                        font.pixelSize: 12
                        focus: row.isPending
                        onAccepted: Network.connectWithPassword(row.modelData, text)
                        Keys.onEscapePressed: Network.pending = null

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: pwd.text === ""
                            text: "Contraseña (Intro para conectar)"
                            color: Config.dimColor
                            font.family: Config.fontFamily
                            font.pixelSize: 11
                        }
                    }
                }
            }
        }

        Text {
            width: parent.width
            visible: list.count === 0
            horizontalAlignment: Text.AlignHCenter
            text: Network.wifiEnabled ? "Buscando redes…" : "Wi-Fi desactivado"
            color: Config.dimColor
            font.family: Config.fontFamily
            font.pixelSize: 12
        }
    }
}
