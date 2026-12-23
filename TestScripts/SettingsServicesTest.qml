import QtQuick
import Quickshell
import qs.Settings
import qs.Services
import qs.Components

ShellRoot {
    id: root
    property int step: 0
    property int ticks: 0
    readonly property string duplicated: 'A "quoted" theme.json'
    readonly property string renamed: "Renamed 'theme'.json"
    property string selectedPath: ""
    property int selections: 0
    property bool pickerCancelled: false

    SystemFileDialog {
        id: fileDialog
        title: "Image picker test"
        initialPath: '/pictures/a "quoted" folder'
        nameFilters: ["Images (*.png *.jpg)"]
        onPathSelected: path => {
            root.selectedPath = path;
            root.selections++;
        }
        onCancelled: root.pickerCancelled = true
    }
    SystemFolderDialog {
        id: folderDialog
        title: "Folder picker test"
        initialPath: "/pictures"
        onPathSelected: path => {
            root.selectedPath = path;
            root.selections++;
        }
    }

    function check(condition, message) {
        if (!condition)
            throw new Error(message);
    }

    Component.onCompleted: Settings.init()

    Timer {
        interval: 50
        repeat: true
        running: true
        onTriggered: {
            try {
                root.ticks++;
                root.check(root.ticks < 200, "Timed out at service test step " + root.step);
                if (!Settings.isReady || !Colors.availableThemes.length || ThemeService.busy || DisplayConfig.saving || !DisplayConfig.loaded)
                    return;
                if (root.step === 0) {
                    root.check(Settings.get("wallpaperDirectory").value === "/pictures space", "Restore wallpaper preference before opening its page");
                    root.check(Settings.toSaveData().lazySentinel === "saved", "Preserve values belonging to unloaded modules");
                    root.check(Settings.register({ name: "lazySentinel", value: "default" }).value === "saved", "Restore late-registered setting");
                    Settings.change({ name: "clipboardLimit", value: 500 });
                    root.check(!Object.prototype.hasOwnProperty.call(Settings.toSaveData(), "clipboardLimit"), "Remove default-valued overrides");
                    root.check(Settings.getCategory("power").length === 3, "Power settings are discoverable");
                    ThemeService.duplicate("../outside");
                    root.check(!ThemeService.busy, "Reject theme path traversal");
                    ThemeService.duplicate(root.duplicated);
                } else if (root.step === 1) {
                    if (!Colors.availableThemes.includes(root.duplicated))
                        return;
                    root.check(Colors.currentTheme === root.duplicated, "Apply duplicated theme only after copy");
                    ThemeService.rename(root.renamed);
                } else if (root.step === 2) {
                    if (!Colors.availableThemes.includes(root.renamed) || Colors.availableThemes.includes(root.duplicated))
                        return;
                    root.check(Colors.currentTheme === root.renamed, "Apply renamed theme after move");
                    ThemeService.removeCurrent();
                } else if (root.step === 3) {
                    if (Colors.availableThemes.includes(root.renamed))
                        return;
                    root.check(Colors.currentTheme === "default.json", "Select remaining theme after deletion");
                    ThemeService.generate("/pictures/a space; $(not-a-command).png");
                } else if (root.step === 4) {
                    if (!Colors.availableThemes.includes("matugen.json"))
                        return;
                    root.check(Colors.currentTheme === "matugen.json", "Apply generated theme");
                    DisplayConfig.save([{ name: "DP-test", width: 1920, height: 1080, refreshRate: 59.94, x: -1920, y: 0, scale: 1.25, transform: 0, disabled: false }]);
                } else if (root.step === 5) {
                    root.check(DisplayConfig.sourceText.includes('output    = "DP-test"'), "Save connected monitor");
                    root.check(DisplayConfig.sourceText.includes('output = "disconnected"'), "Preserve disconnected monitor");
                    DisplayConfig.preview([]);
                    DisplayConfig.remainingTime = 1;
                } else if (root.step === 6) {
                    if (DisplayConfig.previewActive)
                        return;
                    fileDialog.open();
                } else if (root.step === 7) {
                    root.check(!fileDialog.error, fileDialog.error);
                    if (fileDialog.busy || root.selections === 0)
                        return;
                    root.check(root.selectedPath === "/pictures/chosen file.png", "Return selected portal file");
                    fileDialog.title = "Cancel test";
                    fileDialog.open();
                } else if (root.step === 8) {
                    if (fileDialog.busy || !root.pickerCancelled)
                        return;
                    root.check(root.selections === 1, "Cancellation does not select a path");
                    root.check(root.selectedPath === "/pictures/chosen file.png", "Cancellation preserves previous selection");
                    folderDialog.open();
                } else {
                    root.check(!folderDialog.error, folderDialog.error);
                    if (folderDialog.busy || root.selections < 2)
                        return;
                    root.check(root.selectedPath === "/pictures/chosen folder", "Return selected portal folder");
                    console.log("PASS: persistence, themes, display saving/rollback, and portal selection/cancellation");
                    Qt.quit();
                }
                root.step++;
            } catch (error) {
                console.error("FAIL:", error.message);
                Qt.exit(1);
            }
        }
    }
}
