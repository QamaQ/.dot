import QtQuick
import qs.services
import qs.components

// Fondo a pantalla completa: alterna entre dos capas para hacer el desvanecido.
Item {
    id: root

    property int front: 0       // 0 = capa A visible, 1 = capa B visible

    Rectangle {
        anchors.fill: parent
        color: "#000000"
    }

    WallpaperLayer {
        id: layerA
        anchors.fill: parent
        shown: root.front === 0
    }

    WallpaperLayer {
        id: layerB
        anchors.fill: parent
        shown: root.front === 1
    }

    // Carga la nueva imagen en la capa oculta y la muestra
    function show(u) {
        if (u === "")
            return;
        var back = front === 0 ? layerB : layerA;
        back.source = u;
        front = front === 0 ? 1 : 0;
    }

    Connections {
        target: Wallpaper
        function onUrlChanged() {
            root.show(Wallpaper.url);
        }
    }

    Component.onCompleted: show(Wallpaper.url)
}
