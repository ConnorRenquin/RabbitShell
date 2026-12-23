import QtQuick
import Quickshell
import "../Helpers/Paths.js" as Paths
import "../Helpers/MonitorConfig.js" as MonitorConfig
import "../Settings/SettingsCatalog.js" as Catalog

ShellRoot {
    function check(condition, message) {
        if (!condition)
            throw new Error(message);
    }

    Component.onCompleted: {
        try {
            const paths = [
                "/home/test/Wallpapers/a b.png",
                "/home/test/日本語/100% #1?.png",
                "/home/test/it's \"quoted\".jpg",
                "/home/test/file://literal.png"
            ];
            for (const path of paths)
                check(Paths.toLocalPath(Paths.toFileUrl(path)) === path, "Path round trip: " + path);
            check(Paths.toLocalPath("https://example.com/image.png") === "", "Reject non-file URLs");
            check(Paths.toLocalPath("file://remote/share/file.png") === "", "Reject remote file URLs");
            check(Paths.toLocalPath("file:///bad%path") === "", "Reject malformed encoding");
            check(Paths.toLocalPath("file://localhost/home/test/a%20b") === "/home/test/a b", "Localhost file URL");
            check(Paths.toFileUrl("relative/path") === "", "Reject relative paths");

            check(Catalog.metadata.lockTimeout.category === "power", "Power category");
            check(Catalog.metadata.screenCaptureDelay.category === "capture", "Capture category");
            check(Catalog.metadata.soundEffectsVolume.category === "audio", "Audio category");
            check(Catalog.metadata.barPosition.category === "shell", "Bar category");
            check(Catalog.definitions.some(setting => setting.name === "wallpaperDirectory"), "Wallpaper registered independently of page");

            const disconnected = 'hl.monitor({ output = "disconnected", mode = "1280x720@60", position = "0x0", scale = 1 })';
            const fallback = 'hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })';
            const source = '-- Keep this comment\n' + disconnected + '\n\n'
                + 'hl.monitor({ output = "DP-1", mode = "1920x1080@59.94", position = "-1920x0", scale = 1.25, transform = 0 })\n'
                + fallback + '\n-- Keep custom Lua\nlocal untouched = true\n';
            const monitor = { name: "DP-1", width: 1, height: 1, refreshRate: 1, x: 0, y: 0, scale: 1, transform: 0, disabled: false };
            MonitorConfig.applySaved(source, [monitor]);
            check(monitor.width === 1920 && monitor.refreshRate === 59.94, "Load fractional refresh rate");
            check(monitor.x === -1920 && monitor.scale === 1.25, "Load position and scale");
            monitor.x = 100;
            const changed = MonitorConfig.generate(source, [monitor]);
            check(changed.includes(disconnected), "Preserve disconnected monitor");
            check(changed.includes(fallback), "Preserve fallback monitor");
            check(changed.includes("local untouched = true"), "Preserve custom Lua");
            check(changed.includes('position  = "100x0"'), "Update matching monitor");
            check(MonitorConfig.blocks(changed).length === 3, "Do not duplicate monitors");
            check(MonitorConfig.generate(changed, [monitor]) === changed, "Idempotent display save");
            const extra = Object.assign({}, monitor, { name: "DP-2" });
            const added = MonitorConfig.generate(source, [monitor, extra]);
            check(MonitorConfig.blocks(added).length === 4, "Add newly connected monitor");
            const first = MonitorConfig.generate("", [monitor]);
            check(MonitorConfig.blocks(first).some(entry => entry.name === ""), "New config includes fallback");
            MonitorConfig.applySaved('hl.monitor({ output = "DP-1", mode = "disable" })', [monitor]);
            check(monitor.disabled, "Load disabled display");

            console.log("PASS: settings metadata, file URL handling, and display config preservation");
            Qt.callLater(Qt.quit);
        } catch (error) {
            console.error("FAIL:", error.message);
            Qt.callLater(() => Qt.exit(1));
        }
    }
}
