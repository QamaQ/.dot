import Quickshell
import qs.windows
import qs.ipc

// Punto de entrada: solo declara las ventanas y los controles IPC.
ShellRoot {
    WallpaperWindows {}
    BarWindows {}
    BannerWindows {}
    ClickCatcherWindows {}
    NotificationsWindow {}
    WallpaperCenterWindow {}
    TrayMenuWindows {}
    MediaWindow {}
    CalendarWindow {}
    SystemMenuWindow {}
    OsdWindow {}
    ControlCenterWindow {}
    LauncherWindow {}
    IpcControls {}
}
