pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.Settings
import "../Helpers/Paths.js" as Paths

Singleton {
    id: root

    readonly property string directory: Colors.themeDirectoryPath
    readonly property bool busy: fileProcess.running || generateProcess.running || pickerProcess.running
    property string status: ""
    property string pendingTheme: ""
    property string completedMessage: ""
    signal colorPicked(string color)

    function pickColor() {
        if (!busy)
            pickerProcess.running = true;
    }

    function themeName(input) {
        let name = input.trim();
        if (!name || name.startsWith(".") || /[\/\\\x00-\x1f\x7f]/.test(name)) {
            status = "Use a theme name without path separators or control characters.";
            return "";
        }
        if (!name.endsWith(".json"))
            name += ".json";
        return name;
    }

    function availableName(input) {
        const name = themeName(input);
        if (name && Colors.availableThemes.includes(name)) {
            status = "A theme with that name already exists.";
            return "";
        }
        return name;
    }

    function duplicate(input) {
        if (busy)
            return;
        const name = availableName(input);
        if (!name)
            return;
        pendingTheme = name;
        completedMessage = "Theme created.";
        fileProcess.command = ["cp", "--no-clobber", "--", directory + Colors.currentTheme, directory + name];
        fileProcess.running = true;
    }

    function rename(input) {
        if (busy)
            return;
        const name = availableName(input);
        if (!name)
            return;
        pendingTheme = name;
        completedMessage = "Theme renamed.";
        fileProcess.command = ["mv", "--no-clobber", "--", directory + Colors.currentTheme, directory + name];
        fileProcess.running = true;
    }

    function removeCurrent() {
        if (busy || Colors.availableThemes.length < 2)
            return;
        pendingTheme = Colors.availableThemes.find(name => name !== Colors.currentTheme);
        completedMessage = "Theme deleted.";
        fileProcess.command = ["rm", "--", directory + Colors.currentTheme];
        fileProcess.running = true;
    }

    function openDirectory() {
        Qt.openUrlExternally(Paths.toFileUrl(directory));
    }

    function generate(path) {
        if (busy || !path)
            return;
        status = "Generating a theme from the selected image…";
        generateProcess.command = [
            "matugen", "image", path,
            "-m", Settings.get("matugenDarkMode")?.value === false ? "light" : "dark",
            "--contrast", String(Settings.get("matugenContrast")?.value ?? "0"),
            "--type", Settings.get("matugenType")?.value ?? "scheme-tonal-spot",
            "-r", Settings.get("matugenResize")?.value ?? "triangle",
            "--source-color-index", String(Settings.get("matugenDominantColor")?.value ?? "1")
        ];
        generateProcess.running = true;
    }

    Process {
        id: pickerProcess
        command: ["hyprpicker", "-n", "-f", "hex"]
        stdout: StdioCollector {}
        onExited: (exitCode, exitStatus) => {
            const color = stdout.text.trim();
            if (exitCode === 0 && /^#[0-9A-Fa-f]{6}$/.test(color))
                root.colorPicked(color);
        }
    }

    Process {
        id: fileProcess
        stderr: StdioCollector {}
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0) {
                Settings.change({ name: "currentTheme", value: root.pendingTheme });
                root.status = root.completedMessage;
            } else {
                root.status = "Theme operation failed: " + stderr.text.trim();
            }
            Colors.refreshThemes();
        }
    }

    Process {
        id: generateProcess
        stderr: StdioCollector {}
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0) {
                Settings.change({ name: "currentTheme", value: "matugen.json" });
                Colors.reloadTheme();
                Colors.refreshThemes();
                root.status = "Theme generated and applied.";
            } else {
                root.status = "Theme generation failed: " + stderr.text.trim();
            }
        }
    }
}
