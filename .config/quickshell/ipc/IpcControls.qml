import Quickshell
import Quickshell.Io
import qs.services

// Controles desde fuera: qs ipc call notifications|wallpaper|audio|brightness|launcher ...
Scope {
    IpcHandler {
        target: "notifications"

        function toggle(): void {
            Notifications.togglePanel();
        }

        function clear(): void {
            Notifications.clearAll();
        }

        function dnd(): void {
            Notifications.toggleDnd();
        }
    }

    IpcHandler {
        target: "wallpaper"

        function next(): void {
            Wallpaper.next();
        }

        function prev(): void {
            Wallpaper.prev();
        }

        function reload(): void {
            Wallpaper.reload();
        }

        function center(): void {
            Wallpaper.toggleCenter();
        }

        function random(): void {
            Wallpaper.toggleRandom();
        }

        function blur(): void {
            Wallpaper.toggleBlur();
        }
    }

    IpcHandler {
        target: "audio"

        function up(): void {
            Audio.change(5);
            Osd.show("volume");
        }

        function down(): void {
            Audio.change(-5);
            Osd.show("volume");
        }

        function mute(): void {
            Audio.toggleMute();
            Osd.show("volume");
        }
    }

    IpcHandler {
        target: "brightness"

        function up(): void {
            Brightness.change(5);
            Osd.show("brightness");
        }

        function down(): void {
            Brightness.change(-5);
            Osd.show("brightness");
        }
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            Launcher.toggle();
        }

        function show(): void {
            Launcher.open = true;
        }

        function hide(): void {
            Launcher.close();
        }
    }
}
