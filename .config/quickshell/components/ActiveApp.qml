import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.config

// Icono de la app activa en el monitor enfocado
Item {
    id: root

    property string screenName: ""

    readonly property var activeWindow: Hyprland.activeToplevel
    readonly property bool onThisScreen: activeWindow !== null && activeWindow.monitor !== null && activeWindow.monitor.name === screenName

    // Clase de la ventana (por ejemplo, org.telegram.desktop)
    readonly property string cls: activeWindow && activeWindow.lastIpcObject ? String(activeWindow.lastIpcObject.class || "") : ""

    // Ruta del icono: nombre exacto, en minúsculas o icono genérico
    readonly property string iconSource: {
        if (cls === "")
            return "";
        var p = Quickshell.iconPath(cls, true);
        if (p === "")
            p = Quickshell.iconPath(cls.toLowerCase(), true);
        if (p === "")
            p = Quickshell.iconPath("application-x-executable", true);
        return p;
    }

    width: 22
    visible: onThisScreen && iconSource !== ""

    IconImage {
        anchors.centerIn: parent
        implicitSize: 20
        source: root.iconSource
    }
}
