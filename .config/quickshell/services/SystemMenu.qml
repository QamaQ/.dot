pragma Singleton
import QtQuick

// Estado del menú del sistema. screenName: monitor donde se abrió.
Item {
    id: root

    property bool open: false
    property string screenName: ""

    width: 0
    height: 0

    function toggle(screen) {
        if (open && screen === screenName) {
            open = false;
            return;
        }
        screenName = screen;
        open = true;
    }

    function close() {
        open = false;
    }
}
