pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import qs.Components
import qs.Components.Styled
import qs.Settings
import qs.Services
import qs.Modules.SettingsMenu.SettingsViews.Components

SettingsPage {
    id: root
    required property string name
    title: name
    description: "Manage color themes, generate a palette from an image, or fine-tune individual colors."
    property bool advancedExpanded: false
    property bool generationExpanded: false
    property string sourceImage: ""
    property var eyedropperTarget: null

    onAdvancedExpandedChanged: {
        if (!advancedExpanded) {
            eyedropperTarget = null;
            colorPicker.targetTextField = null;
            colorPicker.visible = false;
        }
    }

    Connections {
        target: ThemeService
        function onColorPicked(color) {
            if (root.eyedropperTarget)
                root.eyedropperTarget.text = color;
            root.eyedropperTarget = null;
        }
    }

    function isValidColor(value) {
        return /^#[0-9A-Fa-f]{6}$/.test(value);
    }

    SystemFileDialog {
        id: imageDialog
        title: "Choose an image for theme generation"
        initialPath: WallpaperService.directory
        nameFilters: ["Images (*.png *.jpg *.jpeg *.webp *.bmp *.gif *.PNG *.JPG *.JPEG *.WEBP)", "All files (*)"]
        onPathSelected: path => root.sourceImage = path
    }

    SettingsSection {
        title: "Current theme"
        description: "Changes apply throughout the shell."

        ColorPalette {
            Layout.fillWidth: true
            Layout.preferredHeight: Styles.marginLg * 2
        }

        ComboBoxStyled {
            Layout.fillWidth: true
            enabled: !ThemeService.busy
            model: Colors.availableThemes
            currentIndex: Colors.availableThemes.indexOf(Colors.currentTheme)
            onActivated: index => Settings.change({ name: "currentTheme", value: Colors.availableThemes[index] })
        }

        SettingsTextField {
            id: themeName
            Layout.fillWidth: true
            placeholderText: "Name for a duplicate or renamed theme"
            selectByMouse: true
        }

        Flow {
            Layout.fillWidth: true
            spacing: Styles.marginSm
            SettingsButton {
                text: "Duplicate"
                enabled: !ThemeService.busy && themeName.text.trim().length > 0
                onClicked: ThemeService.duplicate(themeName.text)
            }
            SettingsButton {
                text: "Rename"
                enabled: !ThemeService.busy && themeName.text.trim().length > 0
                onClicked: ThemeService.rename(themeName.text)
            }
            SettingsButton {
                text: "Delete…"
                enabled: !ThemeService.busy && Colors.availableThemes.length > 1
                onClicked: deleteDialog.open()
            }
            SettingsButton {
                text: "Open theme folder"
                onClicked: ThemeService.openDirectory()
            }
        }
    }

    SettingsSection {
        title: "Generate from an image"
        description: "Generate and apply a Matugen color theme without changing your wallpaper."

        TextStyled {
            Layout.fillWidth: true
            text: root.sourceImage || "No image selected."
            wrapMode: Text.WrapAnywhere
            font.pointSize: Styles.textSm
        }
        Flow {
            Layout.fillWidth: true
            spacing: Styles.marginSm
            SettingsButton {
                text: "Choose image…"
                enabled: !ThemeService.busy && !imageDialog.busy
                onClicked: imageDialog.open()
            }
            SettingsButton {
                text: ThemeService.busy ? "Working…" : "Generate theme"
                enabled: !ThemeService.busy && root.sourceImage.length > 0
                onClicked: ThemeService.generate(root.sourceImage)
            }
            SettingsButton {
                text: root.generationExpanded ? "Hide generation options" : "Generation options"
                onClicked: root.generationExpanded = !root.generationExpanded
            }
        }
    }

    GeneratedView {
        Layout.fillWidth: true
        visible: root.generationExpanded
        enabled: !ThemeService.busy
        category: "generation"
    }

    TextStyled {
        Layout.fillWidth: true
        visible: text.length > 0
        text: imageDialog.error || ThemeService.status
        wrapMode: Text.WordWrap
        font.pointSize: Styles.textSm
    }

    GeneratedView {
        Layout.fillWidth: true
        category: "colors"
    }

    SettingsButton {
        text: root.advancedExpanded ? "Hide advanced color editor" : "Advanced: edit individual colors"
        onClicked: root.advancedExpanded = !root.advancedExpanded
    }

    // Do not instantiate dozens of editors until requested.
    Loader {
        Layout.fillWidth: true
        active: root.advancedExpanded
        visible: active
        sourceComponent: SettingsSection {
            title: "Individual colors"
            description: "Edit a hex value or select its swatch to open the color picker."

            Repeater {
                model: Object.keys(Colors.userColors)
                delegate: ColumnLayout {
                    id: colorEntry
                    required property string modelData
                    Layout.fillWidth: true
                    spacing: Styles.marginSm

                    TextStyled {
                        text: colorEntry.modelData
                        Layout.fillWidth: true
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Styles.marginSm

                        Rectangle {
                            Layout.preferredWidth: Styles.marginLg
                            Layout.preferredHeight: Styles.marginLg
                            radius: Styles.radiusSm
                            color: root.isValidColor(colorField.text) ? colorField.text : Colors.userColors[colorEntry.modelData]
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    colorPicker.targetTextField = colorField;
                                    colorPicker.title = "Select " + colorEntry.modelData;
                                    colorPicker.initialColor = parent.color;
                                    colorPicker.visible = true;
                                }
                            }
                        }

                        SettingsTextField {
                            id: colorField
                            Layout.fillWidth: true
                            enabled: !ThemeService.busy
                            text: Colors.userColors[colorEntry.modelData] || ""
                            selectByMouse: true
                            validator: RegularExpressionValidator { regularExpression: /#[0-9A-Fa-f]{6}/ }
                            Connections {
                                target: Colors
                                function onUserColorsChanged() {
                                    colorField.text = Colors.userColors[colorEntry.modelData] || "";
                                }
                            }
                        }
                        SettingsButton {
                            text: Icons.eyeDropper
                            enabled: !ThemeService.busy
                            onClicked: {
                                root.eyedropperTarget = colorField;
                                ThemeService.pickColor();
                            }
                        }
                        SettingsButton {
                            text: "Apply"
                            enabled: !ThemeService.busy && root.isValidColor(colorField.text)
                            onClicked: {
                                const colors = Object.assign({}, Colors.userColors);
                                colors[colorEntry.modelData] = colorField.text;
                                Colors.userColors = colors;
                            }
                        }
                        SettingsButton {
                            text: "Reset"
                            onClicked: colorField.text = Colors.userColors[colorEntry.modelData]
                        }
                    }
                }
            }
        }
    }

    ColorPickerDialog {
        id: colorPicker
        parent: root
        width: Math.min(500, root.width - Styles.marginMd)
        property var targetTextField: null
        onAccepted: hexColor => {
            if (targetTextField)
                targetTextField.text = hexColor;
        }
    }

    // Controls dialogs stay over the viewport instead of scrolling with content.
    Controls.Dialog {
        id: deleteDialog
        parent: Controls.Overlay.overlay
        anchors.centerIn: parent
        modal: true
        width: Math.min(Styles.marginLg * 15, root.width - Styles.marginMd)
        title: "Delete " + Colors.currentTheme + "?"
        standardButtons: Controls.Dialog.Ok | Controls.Dialog.Cancel
        contentItem: TextStyled {
            text: "This action cannot be undone."
        }
        onAccepted: ThemeService.removeCurrent()
    }
}
