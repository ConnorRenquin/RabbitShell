pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import qs.Components.Plus
import qs.Components.Styled
import qs.Services
import qs.Settings
import qs.Modules.SettingsMenu.SettingsViews
import qs.Modules.SettingsMenu.SettingsViews.Components

FloatingWindowPlus {
    id: root
    color: Colors.surface
    title: "Settings"
    persistId: "settings-menu"
    implicitWidth: 1000
    implicitHeight: 720
    // Settings is a regular window, not a dismiss-on-blur popup. Native dialogs
    // must be able to take focus without destroying their owning page.
    focusGrabEnabled: false

    PersistentProperties {
        id: persisted
        reloadableId: "settings-menu-state"
        property string selectedPage: "appearance"
        property bool sideButtonsCollapsed: false
    }

    Component.onCompleted: PatchBay.openSettings.connect(toggle)

    delegate: Rectangle {
        id: base
        color: Colors.surface
        focus: true
        readonly property bool compactSidebar: persisted.sideButtonsCollapsed || width < Styles.marginLg * 26

        readonly property list<SettingsViewEntry> settingsViews: [
            SettingsViewEntry {
                pageId: "appearance"; group: "Personalization"; icon: Icons.appearance; name: "Appearance"
                view: Component {
                    GeneralView { name: "Appearance"; description: "Typography and shape throughout the shell."; category: "appearance" }
                }
            },
            SettingsViewEntry {
                pageId: "themes"; group: "Personalization"; icon: Icons.colors; name: "Themes"
                view: Component { ColorsSettingsView { name: "Themes" } }
            },
            SettingsViewEntry {
                pageId: "wallpaper"; group: "Personalization"; icon: Icons.wallpaper; name: "Wallpaper"
                view: Component { WallpaperSettingsView { name: "Wallpaper" } }
            },
            SettingsViewEntry {
                pageId: "shell"; group: "Shell"; icon: Icons.appearance; name: "Bar & Launcher"
                view: Component {
                    GeneralView { name: "Bar & Launcher"; description: "Placement, window labels, and the clock."; category: "shell" }
                }
            },
            SettingsViewEntry {
                pageId: "capture"; group: "Shell"; icon: Icons.misc; name: "Capture & Clipboard"
                view: Component {
                    GeneralView { name: "Capture & Clipboard"; description: "Clipboard history, screenshots, and annotation defaults."; category: "capture" }
                }
            },
            SettingsViewEntry {
                pageId: "behavior"; group: "Shell"; icon: Icons.misc; name: "Behavior"
                view: Component {
                    GeneralView { name: "Behavior"; description: "Keyboard navigation and shell behavior."; category: "behavior" }
                }
            },
            SettingsViewEntry {
                pageId: "audio"; group: "System"; icon: Icons.audio; name: "Audio"
                view: Component { PipewireSettingsView { name: "Audio" } }
            },
            SettingsViewEntry {
                pageId: "displays"; group: "System"; icon: Icons.display; name: "Displays"
                view: Component { DisplaySettingsView { name: "Displays" } }
            },
            SettingsViewEntry {
                pageId: "network"; group: "System"; icon: Icons.network; name: "Network"
                view: Component { NetworkSettingsView { name: "Network" } }
            },
            SettingsViewEntry {
                pageId: "bluetooth"; group: "System"; icon: Icons.bluetooth; name: "Bluetooth"
                view: Component { BluetoothSettingsView { name: "Bluetooth" } }
            },
            SettingsViewEntry {
                pageId: "power"; group: "System"; icon: Icons.misc; name: "Power & Lock"
                view: Component {
                    GeneralView { name: "Power & Lock"; description: "Idle locking and the delay before suspend."; category: "power" }
                }
            },
            SettingsViewEntry {
                pageId: "shortcuts"; group: "Help"; icon: Icons.knowledge; name: "Keyboard Shortcuts"
                view: Component { Cheatsheet { name: "Keyboard Shortcuts" } }
            },
            SettingsViewEntry {
                pageId: "about"; group: "Help"; icon: Icons.info; name: "About"
                view: Component { AboutSettingsView { name: "About" } }
            }
        ]

        readonly property int selectedIndex: {
            const index = settingsViews.findIndex(entry => entry.pageId === persisted.selectedPage);
            return Math.max(0, index);
        }

        function selectPage(index) {
            const count = settingsViews.length;
            const next = (index + count) % count;
            persisted.selectedPage = settingsViews[next].pageId;
            navigation.positionViewAtIndex(next, ListView.Contain);
        }

        Shortcut {
            sequence: "Ctrl+Tab"
            onActivated: base.selectPage(base.selectedIndex + 1)
        }
        Shortcut {
            sequence: "Ctrl+Shift+Tab"
            onActivated: base.selectPage(base.selectedIndex - 1)
        }

        RowLayout {
            anchors.fill: parent
            spacing: 0

            ColumnLayout {
                Layout.fillHeight: true
                Layout.fillWidth: false
                Layout.minimumWidth: base.compactSidebar ? Styles.marginLg * 2 : Styles.marginLg * 8
                Layout.preferredWidth: base.compactSidebar ? Styles.marginLg * 2 : Styles.marginLg * 8
                Layout.maximumWidth: Layout.preferredWidth
                Layout.margins: Styles.marginSm
                spacing: Styles.marginSm

                ListView {
                    id: navigation
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: base.settingsViews
                    spacing: Styles.marginXS
                    ScrollBar.vertical: ScrollBar {}

                    delegate: ColumnLayout {
                        id: navigationEntry
                        required property int index
                        required property SettingsViewEntry modelData
                        width: ListView.view.width
                        spacing: Styles.marginXS

                        TextStyled {
                            Layout.fillWidth: true
                            Layout.topMargin: Styles.marginSm
                            Layout.bottomMargin: Styles.marginXS
                            visible: !base.compactSidebar && (navigationEntry.index === 0 || base.settingsViews[navigationEntry.index - 1].group !== navigationEntry.modelData.group)
                            text: navigationEntry.modelData.group
                            color: Colors.onSurfaceVariant
                            font.pointSize: Styles.textSm
                        }

                        Button {
                            id: navigationButton
                            Layout.fillWidth: true
                            implicitHeight: label.implicitHeight + Styles.marginSm
                            hoverEnabled: true
                            focusPolicy: Qt.StrongFocus
                            Accessible.name: navigationEntry.modelData.name
                            ToolTip.visible: hovered && base.compactSidebar
                            ToolTip.text: navigationEntry.modelData.name
                            background: Rectangle {
                                radius: Styles.radiusSm
                                color: navigationEntry.index === base.selectedIndex ? Colors.primaryContainer
                                    : navigationButton.hovered || navigationButton.activeFocus ? Colors.background : "transparent"
                            }
                            contentItem: TextStyled {
                                id: label
                                text: navigationEntry.modelData.icon + (base.compactSidebar ? "" : "  " + navigationEntry.modelData.name)
                                color: navigationEntry.index === base.selectedIndex ? Colors.onPrimaryContainer : Colors.onSurface
                                horizontalAlignment: base.compactSidebar ? Text.AlignHCenter : Text.AlignLeft
                            }
                            onClicked: base.selectPage(navigationEntry.index)
                        }
                    }
                }

                SettingsButton {
                    Layout.fillWidth: true
                    visible: base.width >= Styles.marginLg * 26
                    text: persisted.sideButtonsCollapsed ? Icons.sidebarClosed : Icons.sidebarOpen + "  Collapse sidebar"
                    Accessible.name: persisted.sideButtonsCollapsed ? "Expand sidebar" : "Collapse sidebar"
                    onClicked: persisted.sideButtonsCollapsed = !persisted.sideButtonsCollapsed
                }
            }

            Rectangle {
                Layout.fillHeight: true
                implicitWidth: 1
                color: Colors.outlineVariant
            }

            Loader {
                objectName: "settings-page-loader"
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 0
                Layout.preferredWidth: Styles.marginLg * 20
                sourceComponent: base.settingsViews[base.selectedIndex].view
            }
        }
    }

    component SettingsViewEntry: QtObject {
        required property string pageId
        required property string group
        required property string icon
        required property string name
        required property Component view
    }

    component GeneralView: SettingsPage {
        required property string name
        property alias category: generated.category
        title: name
        GeneratedView {
            id: generated
            Layout.fillWidth: true
        }
    }
}
