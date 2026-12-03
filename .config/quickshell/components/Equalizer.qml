import QtQuick
import qs.config

// Barras animadas tipo ecualizador. Se mueven mientras running sea true.
Item {
    id: root

    property bool running: true
    property color barColor: Config.accentColor
    property int barCount: 4
    property int barWidth: 3
    property int barSpacing: 2

    width: barCount * barWidth + (barCount - 1) * barSpacing
    height: 14

    Repeater {
        model: root.barCount

        Rectangle {
            id: bar
            required property int index

            x: index * (root.barWidth + root.barSpacing)
            y: root.height - height
            width: root.barWidth
            height: 4
            radius: 1.5
            color: root.barColor

            Behavior on height {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.InOutQuad
                }
            }

            Timer {
                interval: 140 + (bar.index % 4) * 45
                repeat: true
                running: root.running
                triggeredOnStart: true
                onTriggered: bar.height = 3 + Math.random() * (root.height - 3)
            }
        }
    }
}
