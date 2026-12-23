#!/usr/bin/env python3
"""Exercise settings in a disposable config, never the running desktop."""

import os
from pathlib import Path
import json
import shutil
import subprocess
import sys
import tempfile


PROJECT = Path(__file__).resolve().parents[1]
QUICKSHELL = shutil.which("quickshell")
ENV = dict(os.environ, QT_QPA_PLATFORM="offscreen", QT_QUICK_BACKEND="software")
ENV.pop("WAYLAND_DISPLAY", None)
ENV.pop("DISPLAY", None)


def run(config, env):
    try:
        result = subprocess.run(
            [QUICKSHELL, "-p", str(config), "--no-color"],
            env=env,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=30,
        )
    except subprocess.TimeoutExpired as error:
        print(error.stdout.decode() if isinstance(error.stdout, bytes) else error.stdout)
        raise SystemExit("Settings test timed out.") from error
    print(result.stdout, end="")
    if result.returncode:
        raise SystemExit(result.returncode)
    return result.stdout


temporary_parent = "/tmp/opencode" if Path("/tmp/opencode").is_dir() else None
with tempfile.TemporaryDirectory(prefix="settings-test-", dir=temporary_parent) as directory:
    root = Path(directory)
    config_home = root / "config"
    (config_home / "hypr").mkdir(parents=True)
    monitor_source = 'hl.monitor({ output = "disconnected", mode = "1280x720@60", position = "0x0", scale = 1 })\n'
    (config_home / "hypr/monitors.lua").write_text(monitor_source)
    test_env = dict(ENV, XDG_CONFIG_HOME=str(config_home))
    for folder in ("Helpers", "Settings", "Components", "Modules", "Services", "docs"):
        shutil.copytree(
            PROJECT / folder,
            root / folder,
            ignore=shutil.ignore_patterns(".data", "__pycache__"),
        )

    logic = (PROJECT / "TestScripts/SettingsLogicTest.qml").read_text()
    (root / "shell.qml").write_text(logic.replace('"../', '"./'))
    run(root, test_env)

    # All command-based system integrations are stubbed for the UI smoke test.
    # Do not register a real Bluetooth agent or apply real monitor settings.
    mock_bin = root / "bin"
    mock_bin.mkdir()
    for name in ("hyprctl", "bluetoothctl", "fastfetch", "awww", "matugen", "hyprpicker"):
        command = mock_bin / name
        command.write_text("#!/bin/sh\nprintf '[]\\n'\n")
        command.chmod(0o755)
    (mock_bin / "hyprctl").write_text(
        '#!/bin/sh\nif [ "$1" = "monitors" ]; then cat -- "$SETTINGS_TEST_MONITORS"; else printf "[]\\n"; fi\n'
    )
    (mock_bin / "matugen").write_text(
        '#!/bin/sh\nprintf "%s\\n" "$@" > "$SETTINGS_TEST_ARGS"\n'
        'cp -- "$SETTINGS_TEST_THEME_DIR/default.json" "$SETTINGS_TEST_THEME_DIR/matugen.json"\n'
    )
    picker_command = mock_bin / "quickshell"
    picker_command.write_text(f"#!{sys.executable}\n" + """
import json, os, sys
from pathlib import Path
from urllib.parse import quote
assert sys.argv[1] == "-p"
helper_path = Path(sys.argv[2])
assert helper_path.is_absolute() and helper_path.is_file(), f"Invalid picker entry point: {sys.argv[2]!r}"
assert helper_path.name == "shell.qml" and helper_path.parent.name == "PortalPicker"
assert os.environ["QT_QPA_PLATFORMTHEME"] == "xdgdesktopportal"
options = json.loads(os.environ["RABBIT_SHELL_PICKER_OPTIONS"])
with open(os.environ["SETTINGS_TEST_PICKER_ARGS"], "a") as log:
    log.write(json.dumps(options) + "\\n")
path = "" if options["title"] == "Cancel test" else (
    "/pictures/chosen folder" if options["directory"] else "/pictures/chosen file.png"
)
print('DEBUG qml: RABBIT_PICKER_RESULT:' + json.dumps({"url": "file://" + quote(path) if path else ""}),
      file=sys.stderr if options["directory"] else sys.stdout)
""")
    picker_command.chmod(0o755)

    data = root / "Settings/.data"
    data.mkdir(parents=True)
    (data / "settings.json").write_text("{}")
    colors = data / "colors"
    colors.mkdir()
    (colors / "default.json").write_text('{"primary":"#A7C080","surface":"#2D353B","background":"#232A2E"}')
    service_data = root / "Services/.data"
    service_data.mkdir()
    (service_data / "application-usage.json").write_text("{}")
    # PanelWindow has no offscreen backend. Idle behavior is not under test.
    (root / "Services/IdleInhibitorSingleton.qml").write_text(
        "pragma Singleton\nimport Quickshell\nSingleton {}\n"
    )
    (root / "shell.qml").write_text("""
import QtQuick
import Quickshell
import qs.Settings
import qs.Modules.SettingsMenu

ShellRoot {
    id: root
    property int step: 0
    function findPage(item) {
        if (item.objectName === "settings-page-loader")
            return item;
        for (const child of item.children ?? []) {
            const found = findPage(child);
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
    }
    Timer {
        interval: 150
        running: true
        repeat: true
        onTriggered: {
            const base = menu.baseLoader.item;
            if (!base)
                return;
            const count = base.settingsViews.length;
            if (root.step > 0) {
                const current = root.findPage(base);
                if (!current || !current.item || current.width <= 0 || current.height <= 0 || current.item.width <= 0) {
                    console.error("FAIL: settings page has no usable content area:", base.settingsViews[root.step - 1].pageId);
                    Qt.exit(1);
                    return;
                }
            }
            if (root.step >= count) {
                if (base.width !== menu.implicitWidth) {
                    console.error("FAIL: test window did not use the requested width");
                    Qt.exit(1);
                    return;
                }
                console.log("PASS: all settings pages at width", menu.implicitWidth);
                Qt.quit();
                return;
            }
            base.selectPage(root.step % count);
            const loader = root.findPage(base);
            if (loader && loader.item) {
                if ("advancedExpanded" in loader.item) {
                    loader.item.advancedExpanded = true;
                    loader.item.generationExpanded = true;
                }
                const screenshotDirectory = Quickshell.env("SETTINGS_TEST_SCREENSHOTS");
                const pageId = base.settingsViews[root.step % count].pageId;
                if (screenshotDirectory && ["appearance", "themes", "wallpaper", "power", "displays"].includes(pageId)) {
                    const suffix = menu.implicitWidth > 520 ? "-wide" : "-narrow";
                    Qt.callLater(() => base.grabToImage(result => result.saveToFile(screenshotDirectory + "/" + pageId + suffix + ".png")));
                }
            }
            root.step++;
        }
    }
}
""")
    test_env.update(
        PATH=str(mock_bin) + os.pathsep + ENV["PATH"],
        SETTINGS_TEST_ARGS=str(root / "generation-args"),
        SETTINGS_TEST_THEME_DIR=str(colors),
        SETTINGS_TEST_PICKER_ARGS=str(root / "picker-args"),
        SETTINGS_TEST_MONITORS=str(PROJECT / "TestScripts/fixtures/monitors.json"),
    )
    screenshots = test_env.get("SETTINGS_TEST_SCREENSHOTS")
    if screenshots:
        Path(screenshots).mkdir(parents=True, exist_ok=True)
    for width in ("1000", "520"):
        output = run(root, dict(test_env, SETTINGS_TEST_WIDTH=width))
        if any(marker in output for marker in (
            "TypeError:", "ReferenceError:", "Failed to load", "Binding loop",
            "Cannot assign", "Unable to assign", "Detected anchors on an item",
        )):
            raise SystemExit("UI smoke test reported QML errors.")

    (root / "shell.qml").write_text((PROJECT / "TestScripts/DisplayViewTest.qml").read_text())
    for width in ("1000", "520"):
        run(root, dict(test_env, SETTINGS_TEST_WIDTH=width))

    (data / "settings.json").write_text(json.dumps({
        "wallpaperDirectory": "/pictures space",
        "clipboardLimit": 222,
        "lazySentinel": "saved",
    }))
    (root / "shell.qml").write_text((PROJECT / "TestScripts/SettingsServicesTest.qml").read_text())
    run(root, test_env)
    assert (root / "generation-args").read_text().splitlines()[:3] == [
        "image", "/pictures/a space; $(not-a-command).png", "-m"
    ], "Image paths must be one literal argument"
    assert (config_home / "hypr/monitors.lua.bak").read_text() == monitor_source
    requests = [json.loads(line) for line in (root / "picker-args").read_text().splitlines()]
    assert len(requests) == 3
    assert requests[0]["currentFolder"] == 'file:///pictures/a%20%22quoted%22%20folder'
    assert requests[0]["nameFilters"] == ["Images (*.png *.jpg)"]
    assert requests[0]["directory"] is False
    assert requests[2]["directory"] is True
    print("PASS: literal process arguments, portal requests, and monitor backup verified on disk")
