pragma Singleton
import QtQuick
import qs.config

// Estado del menú de la bandeja: qué app lo abrió, dónde aparece y la pila de submenús.
Item {
    id: root

    property bool menuOpen: false
    property string menuScreen: ""      // nombre del monitor donde se abre
    property int menuX: 0               // posición horizontal del menú
    property var owner: null            // SystemTrayItem que abrió el menú
    property var stack: []              // pila de menús: el primero es el raíz
    readonly property var currentMenu: stack.length > 0 ? stack[stack.length - 1] : null

    width: 0
    height: 0

    // centerX: posición del icono en la pantalla; barWidth: ancho de la barra
    function openMenu(item, centerX, barWidth, screenName) {
        owner = item;
        stack = [item.menu];
        menuScreen = screenName;
        var w = Config.trayMenuWidth;
        menuX = Math.max(8, Math.min(barWidth - w - 8, centerX - w / 2));
        menuOpen = true;
    }

    function push(handle) {
        stack = stack.concat([handle]);
    }

    function back() {
        if (stack.length > 1)
            stack = stack.slice(0, -1);
        else
            close();
    }

    function close() {
        menuOpen = false;
        stack = [];
        owner = null;
    }
}
