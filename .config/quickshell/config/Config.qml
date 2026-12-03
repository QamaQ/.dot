pragma Singleton
import QtQuick

QtObject {
    // ---------- Fuentes ----------
    property string fontFamily: "Segoe UI"
    property string iconFont: "Material Symbols Rounded"
    property string batteryStyle: "iconPercent"            // "icon", "percent" o "iconPercent"

    // ---------- Batería ----------
    property string batteryPath: "/sys/class/power_supply/BAT0"
    property int batteryRefreshMs: 30000
    // ---------- Avisos de batería ----------
    property bool batteryNotify: true
    property int batteryWarnLevel: 20       // aviso de batería baja
    property int batteryCriticalLevel: 10   // aviso crítico (no se oculta solo)

    // ---------- Barra ----------
    property int barHeight: 30
    property string barColor: "#0A0A0A"

    // ---------- Notificaciones ----------
    property int islandDurationMs: 4000
    property int maxHistory: 50
    property int panelWidth: 380
    property string islandColor: "#000000"
    property string panelColor: "#e6141414"
    property string cardColor: "#2a2a2a"
    // ---------- Banners de notificación ----------
    property int notifyCardWidth: 360
    property int notifyMaxVisible: 3
    property string notifyCardColor: "#e61e1e1e"

    // ---------- Fondo de pantalla ----------
    property string wallpaperDir: (Quickshell.env("HOME") || "") + "/.dotfiles/.wall"
    property string wallpaperPath: ""        // imagen fija si la carpeta está vacía
    property int wallpaperIntervalMs: 0      // 0 = no cambiar solo; 600000 = cada 10 min
    property bool wallpaperRandom: false     // true = orden aleatorio
    property int wallpaperFadeMs: 600        // duración del desvanecido
    property bool wallpaperBlur: true        // desenfoque del fondo
    property real wallpaperBlurAmount: 0.3  // intensidad: 0.0 a 1.0
    property real wallpaperBrightness: 0.0    // -1.0 a 1.0 (0 = sin cambio)
    property real wallpaperContrast: 0.2      // -1.0 a 1.0
    property real wallpaperSaturation: 0.6    // -1.0 a 1.0
    property string wallpaperTint: "#0A0A0a"  // color del tinte
    property real wallpaperTintAmount: 0.0    // 0.0 a 1.0 (0 = sin tinte)
    // ---------- Bandeja del sistema ----------
    property bool trayEnabled: true
    property int trayIconSize: 16
    property int trayMenuWidth: 240
    // ---------- Colores ----------
    property string textColor: "#EEFFFF"
    property string dimColor: "#9a9a9a"
    property string lowColor: "#ff5c5c"
    property string accentColor: "#ffb020"
}
