import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.config
import qs.services

// Banner moderno: tarjeta con barra de tiempo, deslizable a la derecha.
// Clic: acción principal. Arrastrar a la derecha: descartar. Botón ×: ocultar.
Item {
    id: root

    required property var modelData
    readonly property var n: modelData

    property bool entered: false
    property bool closing: false
    property real lifeProgress: 1
    property var afterClose: null

    readonly property bool hovered: hoverHandler.hovered

    readonly property int padding: 14
    readonly property int tileSize: 40
    readonly property int textX: padding + tileSize + 12
    readonly property int textWidth: width - textX - padding - 22
    readonly property bool critical: n.urgency === NotificationUrgency.Critical
    readonly property color accent: critical ? Config.lowColor : Config.accentColor

    // Críticas: no se ocultan solas. Resto: tiempo de la app (2–10 s) o el de Config
    readonly property int durationMs: {
        if (critical)
            return 0;
        var ms = n.expireTimeout > 0 ? n.expireTimeout * 1000 : Config.islandDurationMs;
        return Math.min(Math.max(ms, 2000), 10000);
    }

    // Imagen de la notificación o icono de la app; "" si no hay ninguno
    readonly property string iconSource: {
        var img = String(n.image || "");
        if (img.indexOf("file:") === 0 || img.indexOf("image:") === 0)
            return img;
        if (img.indexOf("/") === 0)
            return "file://" + img;
        if (n.appIcon)
            return Quickshell.iconPath(n.appIcon, true);
        return "";
    }

    // Acciones que no son la principal (la principal se activa al hacer clic en la tarjeta)
    readonly property var extraActions: {
        var out = [];
        var acts = n.actions || [];
        for (var i = 0; i < acts.length; i++) {
            if (acts[i].identifier !== "default")
                out.push(acts[i]);
        }
        return out;
    }

    width: Config.notifyCardWidth
    height: card.height

    // Entrada suave desde la derecha; salida al cerrar
    transformOrigin: Item.Right
    scale: entered && !closing ? 1 : 0.92
    opacity: entered && !closing ? 1 : 0
    Behavior on scale {
        NumberAnimation {
            duration: 240
            easing.type: Easing.OutBack
        }
    }
    Behavior on opacity {
        NumberAnimation {
            duration: 180
        }
    }

    HoverHandler {
        id: hoverHandler
    }

    // Cierra con animación y luego ejecuta fn (o solo oculta el banner)
    function closeWith(fn) {
        if (closing)
            return;
        closing = true;
        afterClose = fn;
        slideOut.start();
    }

    function finish() {
        if (afterClose)
            afterClose();
        else
            Notifications.hideToast(root.n);
    }

    function swipeOut() {
        closeWith(null);
    }

    Component.onCompleted: entered = true

    // Barra de tiempo: se pausa mientras el ratón está encima
    NumberAnimation {
        id: life
        target: root
        property: "lifeProgress"
        from: 1
        to: 0
        duration: root.durationMs
        running: root.entered && !root.closing && root.durationMs > 0
        // paused: root.hovered
        paused: root.hovered && life.running
        onFinished: root.closeWith(null)
    }

    NumberAnimation {
        id: slideOut
        target: card
        property: "x"
        to: root.width
        duration: 180
        easing.type: Easing.InCubic
        onFinished: root.finish()
    }

    NumberAnimation {
        id: snapBack
        target: card
        property: "x"
        to: 0
        duration: 160
        easing.type: Easing.OutCubic
    }

    Rectangle {
        id: card
        width: root.width
        height: Math.max(root.tileSize, body.height) + 2 * root.padding
        radius: 18
        color: Config.notifyCardColor
        border.width: 1
        border.color: root.critical ? "#66ff5c5c" : "#26ffffff"

        // Toda la tarjeta: clic = acción principal, arrastrar = descartar
        MouseArea {
            id: area
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            drag.target: card
            drag.axis: Drag.XAxis
            drag.minimumX: 0
            drag.maximumX: root.width
            onClicked: root.closeWith(function () {
                Notifications.activate(root.n);
            })
            onReleased: {
                if (card.x > root.width * 0.35)
                    root.swipeOut();
                else if (card.x > 0)
                    snapBack.start();
            }
        }

        // Icono en cuadro redondeado
        Rectangle {
            id: tile
            x: root.padding
            y: root.padding
            width: root.tileSize
            height: root.tileSize
            radius: 12
            color: "#2a2a2a"

            IconImage {
                anchors.centerIn: parent
                visible: root.iconSource !== ""
                implicitSize: 28
                source: root.iconSource
            }

            // Campana de respaldo si no hay imagen ni icono
            Text {
                visible: root.iconSource === ""
                anchors.centerIn: parent
                text: "notifications_active"
                color: root.accent
                font.family: Config.iconFont
                font.pixelSize: 22
            }
        }

        Column {
            id: body
            x: root.textX
            y: root.padding
            width: root.textWidth
            spacing: 2

            Text {
                width: parent.width
                visible: text !== ""
                text: root.n.appName
                textFormat: Text.PlainText
                elide: Text.ElideRight
                maximumLineCount: 1
                color: Config.dimColor
                font.family: Config.fontFamily
                font.pixelSize: 9
            }

            Text {
                width: parent.width
                text: root.n.summary
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                elide: Text.ElideRight
                maximumLineCount: 2
                color: Config.textColor
                font.family: Config.fontFamily
                font.pixelSize: 13
                font.bold: true
            }

            Text {
                width: parent.width
                visible: text !== ""
                text: root.n.body
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                elide: Text.ElideRight
                maximumLineCount: 3
                color: Config.dimColor
                font.family: Config.fontFamily
                font.pixelSize: 11
            }

            // Botones de acción de la app
            Item {
                visible: root.extraActions.length > 0
                width: parent.width
                height: visible ? 30 : 0

                Row {
                    y: 6
                    spacing: 6

                    Repeater {
                        model: root.extraActions

                        delegate: Rectangle {
                            id: actBtn
                            required property var modelData

                            height: 24
                            width: actText.implicitWidth + 18
                            radius: 12
                            color: actArea.containsMouse ? "#4a4a4a" : "#3a3a3a"

                            Text {
                                id: actText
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
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    var act = actBtn.modelData;
                                    root.closeWith(function () {
                                        Notifications.invokeAction(root.n, act);
                                    });
                                }
                            }
                        }
                    }
                }
            }
        }

        // Botón de cerrar: aparece al pasar el ratón
        Rectangle {
            x: card.width - 30
            y: 8
            width: 22
            height: 22
            radius: 11
            color: closeArea.containsMouse ? "#40ffffff" : "#1affffff"
            opacity: root.hovered ? 1 : 0
            Behavior on opacity {
                NumberAnimation {
                    duration: 150
                }
            }

            Text {
                anchors.centerIn: parent
                text: "close"
                color: Config.textColor
                font.family: Config.iconFont
                font.pixelSize: 14
            }

            MouseArea {
                id: closeArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.closeWith(null)
            }
        }

        // Barra de tiempo en la parte inferior
        Rectangle {
            visible: root.durationMs > 0
            x: root.padding
            y: card.height - 5
            height: 2
            width: (card.width - 2 * root.padding) * root.lifeProgress
            radius: 1
            color: root.accent
            opacity: 0.85
        }
    }
}
