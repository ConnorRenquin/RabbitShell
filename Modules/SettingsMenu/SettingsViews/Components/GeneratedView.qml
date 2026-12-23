pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.Settings

ColumnLayout {
    id: root
    property string category: "behavior"
    property list<string> excludedNames: []
    readonly property var entries: Settings.getCategory(category).filter(entry => !excludedNames.includes(entry.name))
    readonly property var sections: [...new Set(entries.map(entry => entry.section))]
    spacing: Styles.marginMd

    Repeater {
        model: root.sections
        delegate: SettingsSection {
            id: section
            required property string modelData
            title: modelData

            Repeater {
                model: root.entries.filter(entry => entry.section === section.modelData)
                delegate: SettingRow {
                    required property var modelData
                    setting: modelData
                }
            }
        }
    }
}
