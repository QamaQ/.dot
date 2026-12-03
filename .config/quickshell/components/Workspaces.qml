import QtQuick
import Quickshell.Hyprland
import qs.config

// Espacios de trabajo de Hyprland en este monitor.
// Píldora para el activo, puntos para el resto. Clic: cambiar. Rueda: anterior/siguiente.
Item {
    id: root

    property string screenName: ""
    readonly property int pillWidth: 22
    readonly property int dotSize: 7
    readonly property int gap: 6

    // Espacios numerados de este monitor, ordenados por número
    readonly property var list: {
        var all = Hyprland.workspaces.values;
        var out = [];
        for (var i = 0; i < all.length; i++) {
            var ws = all[i];
            if (ws.id > 0 && ws.monitor && ws.monitor.name === root.screenName)
                out.push(ws);
        }
        return out;
    }

    width: row.width

    function focusWs(id) {
        if (Hyprland.usingLua)
            Hyprland.dispatch('hl.dsp.focus({ workspace = "' + id + '" })');
        else
            Hyprland.dispatch("workspace " + id);
    }

    // Avanza o retrocede al espacio siguiente de la lista
    function step(dir) {
        var n = list.length;
        if (n === 0)
            return;
        var idx = -1;
        for (var i = 0; i < n; i++) {
            if (list[i].active) {
                idx = i;
                break;
            }
        }
        var target = idx < 0 ? 0 : (idx + dir + n) % n;
        focusWs(list[target].id);
    }

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.gap

        Repeater {
            model: root.list

            delegate: Item {
                id: cell
                required property var modelData
                readonly property bool active: modelData.active
                readonly property bool urgent: modelData.urgent

                width: active ? root.pillWidth : root.dotSize + 8
                height: root.dotSize + 8

                Behavior on width {
                    NumberAnimation {
                        duration: 180
                        easing.type: Easing.OutCubic
                    }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: cell.active ? root.pillWidth : root.dotSize
                    height: root.dotSize
                    radius: height / 2
                    color: cell.active ? "#ffffff" : cell.urgent ? Config.accentColor : (area.containsMouse ? "#aaffffff" : "#55ffffff")

                    Behavior on width {
                        NumberAnimation {
                            duration: 180
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on color {
                        ColorAnimation {
                            duration: 150
                        }
                    }
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.focusWs(cell.modelData.id)
                }
            }
        }
    }

    WheelHandler {
        onWheel: function (event) {
            root.step(event.angleDelta.y > 0 ? -1 : 1);
        }
    }
}
