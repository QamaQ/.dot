pragma Singleton
import QtQuick
import Quickshell.Networking

// Centro de control de red (NetworkManager): Wi-Fi, redes y conexión actual.
Item {
    id: root

    property bool open: false
    property string screenName: ""
    property var pending: null          // red que espera contraseña

    readonly property var wifi: findDevice(DeviceType.Wifi)
    readonly property var wired: findDevice(DeviceType.Wired)
    readonly property bool wifiEnabled: Networking.wifiEnabled
    readonly property bool wiredConnected: wired !== null && wired.connected
    readonly property var nets: sortedNetworks()
    readonly property var connectedNet: findConnected()
    // Icono según el estado y la señal de la conexión actual
    readonly property string icon: {
        if (!wifiEnabled)
            return "wifi_off";
        if (connectedNet) {
            var s = connectedNet.signalStrength;
            return s > 0.66 ? "wifi" : (s > 0.33 ? "wifi_2_bar" : "wifi_1_bar");
        }
        if (wiredConnected)
            return "lan";
        return "signal_wifi_statusbar_not_connected";
    }

    // Señal débil: se marca en rojo
    readonly property bool weakSignal: connectedNet !== null && connectedNet.signalStrength <= 0.33

    width: 0
    height: 0

    function findDevice(t) {
        var list = Networking.devices.values;
        for (var i = 0; i < list.length; i++) {
            if (list[i].type === t)
                return list[i];
        }
        return null;
    }

    // Conectada primero, luego por señal
    function sortedNetworks() {
        if (wifi === null)
            return [];
        var list = wifi.networks.values.slice();
        list.sort(function (a, b) {
            if (a.connected !== b.connected)
                return a.connected ? -1 : 1;
            return b.signalStrength - a.signalStrength;
        });
        return list;
    }

    function findConnected() {
        if (wifi === null)
            return null;
        var list = wifi.networks.values;
        for (var i = 0; i < list.length; i++) {
            if (list[i].connected)
                return list[i];
        }
        return null;
    }

    function toggle(screen) {
        if (open && screen === screenName) {
            close();
            return;
        }
        screenName = screen;
        open = true;
    }

    function close() {
        open = false;
        pending = null;
    }

    function toggleWifi() {
        Networking.wifiEnabled = !Networking.wifiEnabled;
    }

    // Conecta o desconecta. Si la red pide contraseña, el panel la pedirá al fallar.
    function connectOrAsk(n) {
        if (n.connected) {
            n.disconnect();
            return;
        }
        pending = null;
        n.connect();
    }

    function connectWithPassword(n, psk) {
        pending = null;
        n.connectWithPsk(psk);
    }
    // Si la red necesita contraseña, la pide en su fila
    function onConnectFailed(n, reason) {
        if (reason === ConnectionFailReason.NoSecrets)
            pending = n;
    }

    // Escanea redes solo mientras el panel está abierto
    onOpenChanged: {
        if (wifi !== null)
            wifi.scannerEnabled = open;
    }
}
