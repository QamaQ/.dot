pragma Singleton
import QtQuick
import Quickshell

// Lanzador de aplicaciones: búsqueda sobre las entradas .desktop instaladas.
Item {
    id: root

    property bool open: false
    property string query: ""
    property int selected: 0
    readonly property var results: search(query)

    width: 0
    height: 0

    onOpenChanged: {
        if (open) {
            query = "";
            selected = 0;
        }
    }

    onQueryChanged: selected = 0

    // Prioridad: nombre exacto > empieza por > contiene en el nombre > contiene en descripción o palabras clave
    function search(q) {
        var apps = DesktopEntries.applications.values;
        var needle = q.trim().toLowerCase();
        var scored = [];

        for (var i = 0; i < apps.length; i++) {
            var e = apps[i];
            var name = (e.name || "").toLowerCase();

            if (needle === "") {
                scored.push({
                    e: e,
                    s: 0
                });
                continue;
            }

            var extra = ((e.genericName || "") + " " + (e.keywords || []).join(" ") + " " + (e.comment || "")).toLowerCase();
            var s = -1;
            if (name === needle)
                s = 100;
            else if (name.indexOf(needle) === 0)
                s = 80;
            else if (name.indexOf(needle) >= 0)
                s = 60;
            else if (extra.indexOf(needle) >= 0)
                s = 30;

            if (s >= 0)
                scored.push({
                    e: e,
                    s: s
                });
        }

        scored.sort(function (a, b) {
            if (a.s !== b.s)
                return b.s - a.s;
            return (a.e.name || "").localeCompare(b.e.name || "");
        });

        var out = [];
        for (var j = 0; j < scored.length && j < 60; j++)
            out.push(scored[j].e);
        return out;
    }

    function move(d) {
        var n = results.length;
        if (n === 0)
            return;
        selected = (selected + d + n) % n;
    }

    function launch(i) {
        var idx = i !== undefined ? i : selected;
        var e = results[idx];
        if (!e)
            return;
        close();
        e.execute();
    }

    function toggle() {
        open = !open;
    }

    function close() {
        open = false;
    }
}
