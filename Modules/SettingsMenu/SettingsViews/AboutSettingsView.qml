pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.Components.Styled
import qs.Modules.SettingsMenu.SettingsViews.Components
import qs.Services
import qs.Settings

SettingsPage {
    id: root
    required property string name
    title: name
    description: "System information."

    Component.onCompleted: System.loadSystemInfo()

    SettingsSection {
        title: "This computer"
        Repeater {
            model: [
                { label: "Host", value: [System.systemInfo?.hostName, System.systemInfo?.hostModel].filter(Boolean).join(" — ") },
                { label: "OS", value: System.systemInfo?.os || "" },
                { label: "Kernel", value: System.systemInfo?.kernel || "" },
                { label: "CPU", value: System.systemInfo?.cpu || "" },
                { label: "Packages", value: String(System.systemInfo?.packages ?? "") }
            ]
            delegate: SectionHeader {
                required property var modelData
                title: modelData.label
                subtitle: modelData.value
            }
        }
    }
}
