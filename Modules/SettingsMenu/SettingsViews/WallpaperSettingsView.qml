pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import qs.Settings
import qs.Services
import qs.Components
import qs.Components.Styled
import qs.Modules.SettingsMenu.SettingsViews.Components
import "../../../Helpers/Paths.js" as Paths

SettingsPage {
    id: root
    required property string name
    title: name
    description: "Choose your wallpaper and how it changes. Image-based theme generation lives in Themes."

    SystemFolderDialog {
        id: folderDialog
        title: "Select wallpaper folder"
        initialPath: WallpaperService.directory
        onPathSelected: path => WallpaperService.setDirectory(path)
    }

    FolderListModel {
        id: folderModel
        folder: Paths.toFileUrl(WallpaperService.directory)
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.bmp", "*.gif", "*.webp", "*.JPG", "*.JPEG", "*.PNG", "*.WEBP"]
        showDirs: false
    }

    SettingsSection {
        title: "Wallpaper folder"
        description: "Browse with your system file picker, or enter an absolute path."

        SettingsTextField {
            id: directoryField
            Layout.fillWidth: true
            text: WallpaperService.directory
            selectByMouse: true
            placeholderText: "/path/to/wallpapers"
            onAccepted: WallpaperService.setDirectory(text)
        }

        RowLayout {
            Layout.fillWidth: true
            SettingsButton {
                text: "Browse…"
                enabled: !folderDialog.busy
                onClicked: folderDialog.open()
            }
            SettingsButton {
                text: "Apply path"
                enabled: directoryField.text.trim().length > 0
                onClicked: WallpaperService.setDirectory(directoryField.text)
            }
        }
    }

    GeneratedView {
        Layout.fillWidth: true
        // The directory has a purpose-built editor above.
        category: "wallpaper"
        excludedNames: ["wallpaperDirectory"]
    }

    TextStyled {
        Layout.fillWidth: true
        visible: text.length > 0
        text: folderDialog.error || WallpaperService.status
        wrapMode: Text.WordWrap
        font.pointSize: Styles.textSm
    }

    SettingsSection {
        title: "Available wallpapers"
        description: "Select an image to apply it."

        TextStyled {
            Layout.fillWidth: true
            visible: folderModel.count === 0
            text: "No images found. Choose a folder containing wallpapers."
            wrapMode: Text.WordWrap
            color: Colors.onSurfaceVariant
        }

        GridLayout {
            id: grid
            Layout.fillWidth: true
            columns: Math.max(1, Math.floor(width / (Styles.marginLg * 10)))
            columnSpacing: Styles.marginSm
            rowSpacing: Styles.marginSm

            Repeater {
                model: folderModel
                delegate: Rectangle {
                    id: wallpaperItem
                    required property string fileName
                    required property url fileUrl
                    Layout.fillWidth: true
                    Layout.preferredHeight: Styles.marginLg * 7
                    Layout.preferredWidth: Styles.marginLg * 10
                    radius: Styles.radiusSm
                    color: Colors.surface
                    clip: true

                    Image {
                        anchors.fill: parent
                        source: wallpaperItem.fileUrl
                        sourceSize.width: Math.ceil(wallpaperItem.width * 2)
                        sourceSize.height: Math.ceil(wallpaperItem.height * 2)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        LoadingIndicator {
                            anchors.centerIn: parent
                            visible: parent.status === Image.Loading
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: !WallpaperService.busy
                        cursorShape: Qt.PointingHandCursor
                        onClicked: WallpaperService.apply(Paths.toLocalPath(wallpaperItem.fileUrl))
                    }
                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: caption.implicitHeight + Styles.marginSm * 2
                        color: Colors.background
                        TextStyled {
                            id: caption
                            anchors.fill: parent
                            anchors.margins: Styles.marginSm
                            text: wallpaperItem.fileName
                            font.pointSize: Styles.textSm
                        }
                    }
                }
            }
        }
    }
}
