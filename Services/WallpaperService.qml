pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.Settings

Singleton {
    id: root

    readonly property string directory: Settings.get("wallpaperDirectory")?.value ?? "/home"
    readonly property bool busy: wallpaperProcess.running
    property string status: ""

    function setDirectory(path) {
        const directory = String(path);
        if (!directory.startsWith("/")) {
            status = "Enter an absolute folder path.";
            return false;
        }
        Settings.change({ name: "wallpaperDirectory", value: directory });
        status = "";
        return true;
    }

    function apply(path) {
        if (busy || !path)
            return;
        status = "Applying wallpaper…";
        wallpaperProcess.command = [
            "awww", "img", path,
            "--transition-type", Settings.get("wallpaperTransition")?.value ?? "fade",
            "--transition-duration", String(Settings.get("wallpaperTransitionDuration")?.value ?? 5)
        ];
        wallpaperProcess.running = true;
    }

    Process {
        id: wallpaperProcess
        stderr: StdioCollector {}
        onExited: (exitCode, exitStatus) => {
            root.status = exitCode === 0 ? "Wallpaper applied." : "Could not apply wallpaper: " + stderr.text.trim();
        }
    }
}
