pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs.config

// Batería vía UPower: sin sondeo, se actualiza sola cuando cambia el estado.
// Envía avisos de nivel, de cargador y de carga completa.
Item {
    id: root

    readonly property var dev: UPower.displayDevice

    readonly property bool available: dev.ready && dev.isLaptopBattery
    // percentage es una fracción (energía actual / capacidad), por eso se multiplica por 100
    readonly property int percent: available ? Math.round(dev.percentage * 100) : 0
    readonly property bool charging: available && dev.state === UPowerDeviceState.Charging
    readonly property bool full: available && dev.state === UPowerDeviceState.FullyCharged
    readonly property bool low: available && !charging && percent <= 20
    readonly property string label: available ? percent + "%" : "--"
    readonly property string glyph: iconFor()

    // ---------- Estado para los avisos ----------
    property bool ready: false          // la primera lectura no avisa de nada
    property bool lastPlugged: false
    property bool lastFull: false
    property bool warnedLow: false
    property bool warnedCritical: false

    width: 0
    height: 0

    // Nombres de iconos de Material Symbols
    function iconFor() {
        if (!available)
            return "battery_unknown";
        if (charging)
            return "battery_charging_full";
        if (percent >= 90)
            return "battery_full";
        if (percent >= 75)
            return "battery_6_bar";
        if (percent >= 60)
            return "battery_5_bar";
        if (percent >= 45)
            return "battery_4_bar";
        if (percent >= 30)
            return "battery_3_bar";
        if (percent >= 15)
            return "battery_2_bar";
        if (percent >= 5)
            return "battery_1_bar";
        return "battery_0_bar";
    }

    // Envía la notificación por el servidor propio, así respeta el silencio y el historial
    function notify(summary, body, urgency, icon) {
        if (!Config.batteryNotify)
            return;
        Quickshell.execDetached(["notify-send", "-a", "Batería", "-u", urgency, "-i", icon, summary, body]);
    }

    // Revisa el estado y lanza los avisos que correspondan
    function check() {
        if (!dev.ready || !dev.isLaptopBattery)
            return;

        var pct = Math.round(dev.percentage * 100);
        var st = dev.state;
        var isFull = st === UPowerDeviceState.FullyCharged;
        var isPlugged = st === UPowerDeviceState.Charging || isFull;

        // Primera lectura: solo guarda el estado
        if (!ready) {
            ready = true;
            lastPlugged = isPlugged;
            lastFull = isFull;
            return;
        }

        // Cargador conectado o desconectado
        if (isPlugged !== lastPlugged) {
            if (isPlugged)
                notify("Cargador conectado", "Batería al " + pct + "%", "normal", "battery-good-charging");
            else
                notify("Cargador desconectado", "Quedan " + pct + "%", "normal", "battery-good");
        }

        // Batería completa
        if (isFull && !lastFull)
            notify("Batería completa", "Ya puedes desconectar el cargador", "normal", "battery-full-charged");

        // Niveles bajos: solo mientras se descarga
        if (!isPlugged) {
            if (pct <= Config.batteryCriticalLevel && !warnedCritical) {
                warnedCritical = true;
                warnedLow = true;
                notify("Batería crítica", "Queda " + pct + "%. Conecta el cargador.", "critical", "battery-caution");
            } else if (pct <= Config.batteryWarnLevel && !warnedLow) {
                warnedLow = true;
                notify("Batería baja", "Queda " + pct + "%", "normal", "battery-low");
            }
        }

        // Los avisos se reinician al cargar o al subir por encima del umbral con margen
        if (isPlugged || pct > Config.batteryWarnLevel + 5) {
            warnedLow = false;
            warnedCritical = false;
        }

        lastPlugged = isPlugged;
        lastFull = isFull;
    }

    // Cambios de carga o de nivel
    Connections {
        target: UPower.displayDevice
        function onPercentageChanged() {
            root.check();
        }
        function onStateChanged() {
            root.check();
        }
    }

    // Primera lectura al arrancar, cuando el dispositivo ya esté listo
    Timer {
        interval: 2000
        running: true
        repeat: false
        onTriggered: root.check()
    }
}
