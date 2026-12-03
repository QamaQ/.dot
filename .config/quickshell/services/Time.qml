pragma Singleton
import QtQuick
import Quickshell

// Hora y estado del calendario. now se actualiza cada minuto.
Item {
    id: root

    readonly property date now: clock.date
    readonly property string hhmm: Qt.formatTime(now, "HH:mm")
    readonly property string dateText: Qt.formatDate(now, "ddd d MMM")

    property bool calendarOpen: false

    function toggleCalendar() {
        calendarOpen = !calendarOpen;
    }

    function closeCalendar() {
        calendarOpen = false;
    }

    width: 0
    height: 0

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
