pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.config

// Servidor de notificaciones D-Bus.
// history: centro de notificaciones (todas). toasts: banners visibles ahora.
Item {
    id: root

    property var history: []      // Notification[], más reciente primero
    property var toasts: []       // banners visibles, más reciente primero
    property bool panelOpen: false
    property bool dnd: false      // silencio: guarda pero no muestra banners
    readonly property int count: history.length

    width: 0
    height: 0

    function push(n) {
        // Las transitorias aparecen como banner pero no se guardan en el historial
        if (!n.transient) {
            var list = [n].concat(history);
            if (list.length > Config.maxHistory)
                list = list.slice(0, Config.maxHistory);
            history = list;
        }

        // Si la app cierra la notificación, también sale del historial
        try {
            n.closed.connect(function () {
                root.remove(n);
            });
        } catch (e) {}

        if (!dnd)
            showToast(n);
    }

    function showToast(n) {
        var list = [n].concat(toasts.filter(function (x) {
            return x !== n;
        }));
        if (list.length > Config.notifyMaxVisible)
            list = list.slice(0, Config.notifyMaxVisible);
        toasts = list;
    }

    // Oculta el banner; la notificación sigue en el centro
    function hideToast(n) {
        toasts = toasts.filter(function (x) {
            return x !== n;
        });
    }

    // Quita la notificación del historial y del banner
    function remove(n) {
        history = history.filter(function (x) {
            return x !== n;
        });
        hideToast(n);
    }

    function dismiss(n) {
        remove(n);
        try {
            n.dismiss();
        } catch (e) {}
    }

    // Acción principal (clic en el banner) y descarte
    function activate(n) {
        var acts = n.actions || [];
        for (var i = 0; i < acts.length; i++) {
            if (acts[i].identifier === "default") {
                try {
                    acts[i].invoke();
                } catch (e) {}
                break;
            }
        }
        if (n.resident)
            hideToast(n);
        else
            dismiss(n);
    }

    // Botón de acción de un banner
    function invokeAction(n, action) {
        try {
            action.invoke();
        } catch (e) {}
        if (n.resident)
            hideToast(n);
        else
            dismiss(n);
    }

    function togglePanel() {
        panelOpen = !panelOpen;
    }

    function toggleDnd() {
        dnd = !dnd;
        if (dnd)
            toasts = [];
    }

    function clearAll() {
        var copy = history.slice();
        for (var i = 0; i < copy.length; i++) {
            try {
                copy[i].dismiss();
            } catch (e) {}
        }
        history = [];
        toasts = [];
    }

    NotificationServer {
        id: server
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true
        // No volver a mostrar las notificaciones al recargar la configuración
        keepOnReload: false

        onNotification: function (n) {
            n.tracked = true;     // mantenerla viva para el historial
            root.push(n);
        }
    }
}
