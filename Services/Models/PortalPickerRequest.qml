import QtQuick
import Quickshell
import Quickshell.Io
import "../../Helpers/Paths.js" as Paths

QtObject {
    id: root
    property string title: ""
    property string initialPath: ""
    property list<string> nameFilters: []
    property bool directory: false
    readonly property string helperPath: Quickshell.shellPath("Helpers/PortalPicker/shell.qml")
    readonly property bool busy: worker.running
    property string error: ""

    signal pathSelected(string path)
    signal cancelled()
    signal failed(string message)

    function open() {
        if (busy)
            return;
        if (!helperPath || !helperPath.startsWith("/")) {
            reportError("Could not resolve the system file picker helper path.");
            return;
        }
        error = "";
        worker.environment = {
            QT_QPA_PLATFORMTHEME: "xdgdesktopportal",
            RABBIT_SHELL_PICKER_OPTIONS: JSON.stringify({
                title: root.title,
                currentFolder: Paths.toFileUrl(root.initialPath),
                nameFilters: Array.from(root.nameFilters),
                directory: root.directory
            })
        };
        worker.running = true;
    }

    function reportError(message) {
        error = message;
        console.warn(message);
        failed(message);
    }

    property Process worker: Process {
        command: ["quickshell", "-p", root.helperPath, "--no-color", "--log-rules", "qml.debug=true"]
        stdout: StdioCollector {}
        stderr: StdioCollector {}
        onExited: (exitCode, exitStatus) => {
            const output = stdout.text + "\n" + stderr.text;
            const marker = "RABBIT_PICKER_RESULT:";
            const line = output.split("\n").find(line => /^\s*(?:DEBUG qml:\s*)?RABBIT_PICKER_RESULT:/.test(line));
            if (exitCode !== 0 || !line) {
                console.warn("System picker helper failed:", output.trim());
                root.reportError("Could not open the system file picker. Check the desktop portal and Qt xdgdesktopportal integration.");
                return;
            }
            try {
                const result = JSON.parse(line.slice(line.indexOf(marker) + marker.length).trim());
                if (typeof result.url !== "string")
                    throw new Error("Invalid picker response");
                if (result.url) {
                    const path = Paths.toLocalPath(result.url);
                    if (!path)
                        throw new Error("Invalid local file URL");
                    root.pathSelected(path);
                } else {
                    root.cancelled();
                }
            } catch (error) {
                root.reportError("The system file picker returned an invalid response.");
            }
        }
    }
}
