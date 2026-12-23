import QtQuick
import QtQuick.Dialogs
import Quickshell

// Run separately with QT_QPA_PLATFORMTHEME=xdgdesktopportal. Qt chooses its
// platform integration at startup, so it cannot be switched by a dialog inside
// the already-running shell. The portal chooses KDE/GTK using desktop policy.
ShellRoot {
    id: root
    readonly property var options: JSON.parse(Quickshell.env("RABBIT_SHELL_PICKER_OPTIONS") || "{}")
    property bool finished: false

    function finish(url) {
        if (finished)
            return;
        finished = true;
        console.log("RABBIT_PICKER_RESULT:" + JSON.stringify({ url: url ? String(url) : "" }));
        Qt.callLater(Qt.quit);
    }

    FolderDialog {
        id: folderPicker
        title: root.options.title || "Select a folder"
        currentFolder: root.options.currentFolder || ""
        onAccepted: root.finish(selectedFolder)
        onRejected: root.finish("")
    }

    FileDialog {
        id: filePicker
        title: root.options.title || "Select a file"
        currentFolder: root.options.currentFolder || ""
        nameFilters: root.options.nameFilters || []
        fileMode: FileDialog.OpenFile
        onAccepted: root.finish(selectedFile)
        onRejected: root.finish("")
    }

    Component.onCompleted: Qt.callLater(() => {
        if (root.options.directory)
            folderPicker.open();
        else
            filePicker.open();
    })
}
