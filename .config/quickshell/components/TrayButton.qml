import QtQuick
import Quickshell.Widgets
import qs.config
import qs.services

// Icono de una app en la bandeja.
// Clic izquierdo: activar (o abrir el menú si la app solo ofrece menú).
// Central: acción secundaria. Derecho: menú (o acción secundaria si no hay menú).
// Rueda: scroll de la app (por ejemplo, volumen).
Item {
    id: root

    required property var trayItem      // SystemTrayItem
    property string screenName: ""
    property real barWidth: 0

    width: Config.trayIconSize + 6
    height: Config.barHeight

    IconImage {
        anchors.centerIn: parent
        implicitSize: Config.trayIconSize
        // Quitamos la variante de atención para tener siempre el icono base
        source: String(root.trayItem.icon).replace(/-attention(-symbolic)?$/, "")
    }

    function openMenu() {
        var cx = root.mapToItem(null, root.width / 2, 0).x;
        Tray.openMenu(root.trayItem, cx, root.barWidth, root.screenName);
    }

    function toggleMenu() {
        if (Tray.menuOpen && Tray.owner === root.trayItem)
            Tray.close();
        else
            root.openMenu();
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor

        onClicked: function (mouse) {
            console.log("tray click:", root.trayItem.id, "button:", mouse.button, "hasMenu:", root.trayItem.hasMenu, "onlyMenu:", root.trayItem.onlyMenu);
            if (mouse.button === Qt.RightButton) {
                if (root.trayItem.hasMenu)
                    root.toggleMenu();
                else
                    root.trayItem.secondaryActivate();
            } else if (mouse.button === Qt.MiddleButton) {
                root.trayItem.secondaryActivate();
            } else if (root.trayItem.onlyMenu) {
                // activate() no hace nada en estas apps: el clic izquierdo abre el menú
                root.toggleMenu();
            } else {
                Tray.close();
                root.trayItem.activate();
            }
        }

        onWheel: function (wheel) {
            if (wheel.angleDelta.y !== 0)
                root.trayItem.scroll(wheel.angleDelta.y > 0 ? 1 : -1, false);
        }
    }
}
