pragma Singleton
import QtQuick

// Indicador en pantalla: se muestra un momento al cambiar volumen o brillo.
Item {
    id: root

    property string kind: "volume"     // "volume" o "brightness"
    property bool visibleNow: false

    width: 0
    height: 0

    function show(k) {
        kind = k;
        visibleNow = true;
        hideTimer.restart();
    }

    Timer {
        id: hideTimer
        interval: 1600
        onTriggered: root.visibleNow = false
    }
}
