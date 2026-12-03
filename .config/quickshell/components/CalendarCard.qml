import QtQuick
import qs.config
import qs.services

// Calendario mensual: navegación por mes, día actual resaltado y día seleccionado.
Rectangle {
    id: root

    width: 300
    height: col.height + 32
    radius: 20
    color: Config.panelColor
    border.width: 1
    border.color: "#22ffffff"

    readonly property int cellSpacing: 4
    readonly property real cellW: (width - 32 - 6 * cellSpacing) / 7
    readonly property int cellH: 34

    property int viewYear: 2000
    property int viewMonth: 0
    property var selected: null

    readonly property var monthNames: ["Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio", "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"]
    readonly property var weekdayNames: ["Domingo", "Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado"]
    readonly property var dayLabels: ["L", "M", "X", "J", "V", "S", "D"]

    // Día de la semana del día 1 (lunes = 0) y número de días del mes
    readonly property int firstOffset: (new Date(viewYear, viewMonth, 1).getDay() + 6) % 7
    readonly property int daysInMonth: new Date(viewYear, viewMonth + 1, 0).getDate()

    // Día seleccionado para la cabecera (por defecto, hoy)
    readonly property var shown: selected !== null ? selected : Time.now

    function sameDay(a, b) {
        return a !== null && b !== null && a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
    }

    function shiftMonth(d) {
        var m = viewMonth + d;
        viewYear += Math.floor(m / 12);
        viewMonth = ((m % 12) + 12) % 12;
    }

    function goToday() {
        var now = Time.now;
        viewYear = now.getFullYear();
        viewMonth = now.getMonth();
        selected = new Date(now.getFullYear(), now.getMonth(), now.getDate());
    }

    Component.onCompleted: goToday()

    Column {
        id: col
        x: 16
        y: 16
        width: root.width - 32
        spacing: 12

        // Cabecera: día seleccionado
        Column {
            width: parent.width
            spacing: 0

            Text {
                text: root.weekdayNames[root.shown.getDay()]
                color: Config.accentColor
                font.family: Config.fontFamily
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            Text {
                text: root.shown.getDate() + " de " + root.monthNames[root.shown.getMonth()] + " de " + root.shown.getFullYear()
                color: Config.textColor
                font.family: Config.fontFamily
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }
        }

        // Navegación por meses
        Row {
            spacing: 6

            Rectangle {
                width: 26
                height: 26
                radius: 13
                color: prevArea.containsMouse ? "#33ffffff" : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "chevron_left"
                    color: Config.textColor
                    font.family: Config.iconFont
                    font.pixelSize: 18
                }

                MouseArea {
                    id: prevArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.shiftMonth(-1)
                }
            }

            Text {
                width: 150
                horizontalAlignment: Text.AlignHCenter
                height: 26
                verticalAlignment: Text.AlignVCenter
                text: root.monthNames[root.viewMonth] + " " + root.viewYear
                color: Config.textColor
                font.family: Config.fontFamily
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }

            Rectangle {
                width: 26
                height: 26
                radius: 13
                color: nextArea.containsMouse ? "#33ffffff" : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "chevron_right"
                    color: Config.textColor
                    font.family: Config.iconFont
                    font.pixelSize: 18
                }

                MouseArea {
                    id: nextArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.shiftMonth(1)
                }
            }

            Rectangle {
                width: 48
                height: 26
                radius: 13
                color: todayArea.containsMouse ? "#33ffffff" : "#1affffff"

                Text {
                    anchors.centerIn: parent
                    text: "Hoy"
                    color: Config.textColor
                    font.family: Config.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }

                MouseArea {
                    id: todayArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.goToday()
                }
            }
        }

        // Nombres de los días
        Grid {
            columns: 7
            spacing: root.cellSpacing

            Repeater {
                model: root.dayLabels

                Text {
                    required property var modelData
                    width: root.cellW
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    color: Config.dimColor
                    font.family: Config.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
            }
        }

        // Días del mes (42 celdas: 6 semanas)
        Grid {
            columns: 7
            spacing: root.cellSpacing

            Repeater {
                model: 42

                Rectangle {
                    id: cell
                    required property int index

                    readonly property int dayNum: index - root.firstOffset + 1
                    readonly property bool valid: dayNum >= 1 && dayNum <= root.daysInMonth
                    readonly property var cellDate: valid ? new Date(root.viewYear, root.viewMonth, dayNum) : null
                    readonly property bool isSel: valid && root.sameDay(cellDate, root.selected)
                    readonly property bool isToday: valid && root.sameDay(cellDate, Time.now)

                    width: root.cellW
                    height: root.cellH
                    radius: 10
                    opacity: valid ? 1 : 0
                    color: isSel ? "#ffffff" : (dayArea.containsMouse && valid ? "#22ffffff" : "transparent")

                    Text {
                        anchors.centerIn: parent
                        text: cell.valid ? cell.dayNum : ""
                        color: cell.isSel ? "#000000" : (cell.isToday ? Config.accentColor : Config.textColor)
                        font.family: Config.fontFamily
                        font.pixelSize: 13
                        font.weight: cell.isSel || cell.isToday ? Font.Bold : Font.Normal
                    }

                    MouseArea {
                        id: dayArea
                        anchors.fill: parent
                        enabled: cell.valid
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.selected = cell.cellDate
                    }
                }
            }
        }
    }
}
