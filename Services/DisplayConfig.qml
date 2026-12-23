pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../Helpers/MonitorConfig.js" as MonitorConfig

Singleton {
    id: root
    readonly property string path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/hypr/monitors.lua"
    property string sourceText: ""
    property string pendingText: ""
    property string status: ""
    property bool loaded: false
    property bool saving: false
    property bool previewActive: false
    property int remainingTime: 15
    signal configLoaded()

    function applySaved(monitors) {
        if (loaded)
            MonitorConfig.applySaved(sourceText, monitors);
    }

    function reload() {
        if (!saving)
            configFile.reload();
    }

    function preview(monitors) {
        if (saving)
            return;
        remainingTime = 15;
        previewActive = true;
        HyprctlMonitors.applyAllMonitors(monitors);
        rollbackTimer.restart();
    }

    function revert() {
        rollbackTimer.stop();
        previewActive = false;
        Quickshell.execDetached(["hyprctl", "reload"]);
        status = "Restored the saved display configuration.";
        HyprctlMonitors.loadMonitors();
    }

    function save(monitors) {
        if (saving)
            return;
        pendingText = MonitorConfig.generate(sourceText, monitors);
        saving = true;
        previewActive = false;
        rollbackTimer.stop();
        prepareSave.running = true;
    }

    Timer {
        id: rollbackTimer
        interval: 1000
        repeat: true
        onTriggered: {
            root.remainingTime--;
            if (root.remainingTime <= 0)
                root.revert();
        }
    }

    FileView {
        id: configFile
        path: root.path
        blockLoading: false
        atomicWrites: true
        onLoaded: {
            root.sourceText = text();
            root.loaded = true;
            root.status = "Loaded " + root.path;
            root.configLoaded();
        }
        onLoadFailed: {
            root.loaded = false;
            root.sourceText = "";
            root.status = "No saved display configuration; using live displays.";
        }
        onSaved: {
            root.sourceText = root.pendingText;
            root.loaded = true;
            root.saving = false;
            root.status = "Saved " + root.path + " (previous version backed up as .bak)";
        }
        onSaveFailed: {
            root.saving = false;
            root.revert();
            root.status = "Could not save the display configuration. Changes were reverted.";
        }
    }

    Process {
        id: prepareSave
        // Paths are positional arguments, never interpolated into shell code.
        command: ["sh", "-c", 'set -eu\nmkdir -p -- "$(dirname -- "$1")"\nif [ -f "$1" ]; then cp -- "$1" "$1.bak"; fi', "display-config", root.path]
        stderr: StdioCollector {}
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0) {
                configFile.setText(root.pendingText);
            } else {
                root.saving = false;
                root.revert();
                root.status = "Could not back up the display configuration: " + stderr.text.trim();
            }
        }
    }
}
