pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Brillo de la pantalla vía brightnessctl.
Item {
    id: root

    property bool available: false
    property int percent: 0

    width: 0
    height: 0

    function refresh() {
        reader.running = true;
    }

    // Cambia el brillo: el valor se actualiza al instante y luego se sincroniza con el real
    function change(delta) {
        percent = Math.max(0, Math.min(100, percent + delta));
        var step = Math.abs(delta) + "%" + (delta > 0 ? "+" : "-");
        Quickshell.execDetached(["brightnessctl", "-e4", "-n2", "set", step]);
        refreshTimer.interval = 100;
        refreshTimer.restart();
    }

    function parse(txt) {
        // brightnessctl -m: device,class,current,percent,max (una línea por dispositivo)
        var line = txt.trim().split("\n")[0] || "";
        var parts = line.split(",");
        if (parts.length < 4) {
            available = false;
            return;
        }
        available = true;
        percent = parseInt(parts[3], 10) || 0;
    }

    Process {
        id: reader
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            id: out
            onStreamFinished: root.parse(out.text)
        }
    }

    // Lee el valor real tras cambiarlo y cada pocos segundos (teclas del portátil)
    Timer {
        id: refreshTimer
        interval: 150
        onTriggered: root.refresh()
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
