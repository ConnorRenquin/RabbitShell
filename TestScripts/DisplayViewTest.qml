import QtQuick
import Quickshell
import qs.Settings
import qs.Modules.SettingsMenu

ShellRoot {
    id: root

    function findPage(item, name = "settings-page-loader") {
        if (item.objectName === name)
            return item;
        for (const child of item.children ?? []) {
            const found = findPage(child, name);
            if (found)
                return found;
        }
        return null;
    }

    SettingsMenu {
        id: menu
        implicitWidth: Number(Quickshell.env("SETTINGS_TEST_WIDTH") || 1000)
    }
    Component.onCompleted: {
        Settings.init();
        menu.open();
        Qt.callLater(() => {
            const base = menu.baseLoader.item;
            base.selectPage(base.settingsViews.findIndex(entry => entry.pageId === "displays"));
        });
    }
    Timer {
        interval: 1000
        running: true
        onTriggered: {
            const base = menu.baseLoader.item;
            const loader = root.findPage(base);
            if (!loader || !loader.item || loader.width < base.width * 0.4 || loader.height <= 0) {
                console.error("FAIL: display page collapsed", loader ? loader.width : -1);
                Qt.exit(1);
                return;
            }
            if (loader.item.monitors.length !== 2 || !loader.item.selectedMonitor()) {
                console.error("FAIL: connected displays are missing");
                Qt.exit(1);
                return;
            }
            const canvas = root.findPage(loader.item, "display-layout-canvas");
            const panel = root.findPage(loader.item, "display-properties-panel");
            const bounds = loader.item.monitorBounds();
            if (!canvas || !panel || canvas.width < 100 || canvas.height < 100 || panel.width < 100 || panel.height < 100) {
                console.error("FAIL: display canvas or controls collapsed");
                Qt.exit(1);
                return;
            }
            if ((bounds.maxX - bounds.minX) * loader.item.viewScale > canvas.width) {
                console.error("FAIL: monitor layout does not fit in the initial viewport");
                Qt.exit(1);
                return;
            }
            console.log("Display page dimensions:", loader.width, loader.height);
            const directory = Quickshell.env("SETTINGS_TEST_SCREENSHOTS");
            if (directory) {
                base.grabToImage(result => {
                    result.saveToFile(directory + "/displays-settled-" + menu.implicitWidth + ".png");
                    Qt.quit();
                });
            } else {
                Qt.quit();
            }
        }
    }
}
