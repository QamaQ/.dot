pragma Singleton
import QtQuick
import Quickshell.Services.Mpris

// Reproductor actual vía MPRIS.
// active: el que suena ahora. current: el que se muestra (el último que sonó si está pausado).
Item {
    id: root

    readonly property var active: pick()
    property var lastPlayed: null
    readonly property var current: active !== null ? active : resolveLast()

    readonly property bool playing: active !== null
    readonly property bool isPlaying: current !== null && current.isPlaying
    readonly property string artUrl: current ? current.trackArtUrl : ""
    readonly property string title: current ? (current.trackTitle || "Sin título") : "Nada reproduciéndose"
    readonly property string artist: current ? (current.trackArtist || "") : ""
    readonly property real position: current ? current.position : 0
    readonly property real length: current ? current.length : 0
    readonly property bool canSeek: current ? current.canSeek : false
    readonly property bool canNext: current ? current.canGoNext : false
    readonly property bool canPrevious: current ? current.canGoPrevious : false

    property bool popupOpen: false

    width: 0
    height: 0

    onActiveChanged: {
        if (active !== null)
            lastPlayed = active;
    }

    function pick() {
        var list = Mpris.players.values;
        for (var i = 0; i < list.length; i++) {
            if (list[i].isPlaying)
                return list[i];
        }
        return null;
    }

    function resolveLast() {
        var list = Mpris.players.values;
        for (var i = 0; i < list.length; i++) {
            if (list[i] === lastPlayed)
                return lastPlayed;
        }
        return list.length > 0 ? list[0] : null;
    }

    function togglePopup() {
        popupOpen = !popupOpen;
    }

    function closePopup() {
        popupOpen = false;
    }

    function togglePlay() {
        if (current)
            current.isPlaying = !current.isPlaying;
    }

    function next() {
        if (current && canNext)
            current.next();
    }

    function previous() {
        if (current && canPrevious)
            current.previous();
    }

    function seek(sec) {
        if (current && canSeek)
            current.position = sec;
    }

    // position no es reactiva: se refresca cada medio segundo mientras la tarjeta está abierta
    Timer {
        interval: 500
        running: root.popupOpen && root.current !== null
        repeat: true
        onTriggered: {
            if (root.current)
                root.current.positionChanged();
        }
    }
}
