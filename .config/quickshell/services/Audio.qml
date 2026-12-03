pragma Singleton
import QtQuick
import Quickshell.Services.Pipewire

// Volumen y silencio de la salida de audio por defecto (PipeWire).
Item {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property bool ready: sink !== null && sink.ready && sink.audio !== null
    readonly property int percent: ready ? Math.round(sink.audio.volume * 100) : 0
    readonly property bool muted: ready && sink.audio.muted

    width: 0
    height: 0

    // Necesario para que las propiedades de audio del nodo sean válidas
    PwObjectTracker {
        objects: root.sink !== null ? [root.sink] : []
    }

    function setPercent(p) {
        if (!ready)
            return;
        sink.audio.muted = false;
        sink.audio.volume = Math.max(0, Math.min(100, p)) / 100;
    }

    function change(delta) {
        setPercent(percent + delta);
    }

    function toggleMute() {
        if (ready)
            sink.audio.muted = !sink.audio.muted;
    }
}
