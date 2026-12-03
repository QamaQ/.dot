pragma Singleton
import QtQuick
import Quickshell.Io
import qs.config

// Lista las imágenes, recuerda la elegida y controla la rotación.
Item {
    id: root

    property var files: []            // rutas absolutas de las imágenes
    property int index: -1            // posición actual dentro de files
    property bool centerOpen: false   // selector visible
    property bool random: Config.wallpaperRandom
    property int intervalMs: Config.wallpaperIntervalMs
    readonly property var intervals: [0, 600000, 1800000, 3600000]
    readonly property string intervalLabel: intervalMs > 0 ? "Auto: " + Math.round(intervalMs / 60000) + " min" : "Auto: off"
    property bool blurEnabled: Config.wallpaperBlur
    readonly property string current: resolveCurrent()
    readonly property string url: current !== "" ? "file://" + encodeURI(current) : ""

    property string savedPath: ""     // última imagen elegida (guardada en disco)
    property bool stateLoaded: false  // true cuando ya se leyó el estado guardado

    width: 0
    height: 0

    function resolveCurrent() {
        if (files.length > 0 && index >= 0 && index < files.length)
            return files[index];
        return Config.wallpaperPath;
    }

    function randomIndex() {
        return Math.floor(Math.random() * files.length);
    }

    // Elige el índice inicial: la imagen guardada, o la primera / una aleatoria
    function pickIndex() {
        if (files.length === 0) {
            index = -1;
            return;
        }
        var idx = savedPath !== "" ? files.indexOf(savedPath) : -1;
        if (idx < 0)
            idx = random ? randomIndex() : 0;
        index = idx;
    }

    function applyList(txt) {
        files = txt.split("\n").filter(function (l) {
            return l.length > 0;
        });
        if (stateLoaded)
            pickIndex();
    }

    function setIndex(i) {
        if (i >= 0 && i < files.length)
            index = i;
    }

    function next() {
        if (files.length === 0)
            return;
        index = random ? randomIndex() : (index + 1) % files.length;
    }

    function prev() {
        if (files.length === 0)
            return;
        index = (index - 1 + files.length) % files.length;
    }

    function toggleRandom() {
        random = !random;
    }
    function toggleBlur() {
        blurEnabled = !blurEnabled;
    }

    function cycleInterval() {
        var k = intervals.indexOf(intervalMs);
        intervalMs = intervals[(k + 1) % intervals.length];
    }

    function toggleCenter() {
        centerOpen = !centerOpen;
    }

    function reload() {
        scan.running = true;
    }

    // Guarda la imagen elegida para recordarla al reiniciar
    function save() {
        if (index < 0 || index >= files.length)
            return;
        savedPath = files[index];
        saver.command = ["sh", "-c", "mkdir -p \"$HOME/.local/state/quickshell\" && printf '%s' \"$1\" > \"$HOME/.local/state/quickshell/wallpaper\"", "sh", savedPath];
        saver.running = true;
    }

    onIndexChanged: save()

    Process {
        id: scan
        running: true
        command: ["sh", "-c", "find \"" + Config.wallpaperDir + "\" -maxdepth 1 -type f" + " \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \\)" + " 2>/dev/null | sort"]
        stdout: StdioCollector {
            id: scanOut
            onStreamFinished: root.applyList(scanOut.text)
        }
    }

    Process {
        id: loader
        running: true
        command: ["sh", "-c", "cat \"$HOME/.local/state/quickshell/wallpaper\" 2>/dev/null"]
        stdout: StdioCollector {
            id: stateOut
            onStreamFinished: {
                root.savedPath = stateOut.text.trim();
                root.stateLoaded = true;
                root.pickIndex();
            }
        }
    }

    Process {
        id: saver
    }

    // Rotación automática (desactivada si intervalMs es 0)
    Timer {
        interval: root.intervalMs
        running: root.intervalMs > 0
        repeat: true
        onTriggered: root.next()
    }
}
