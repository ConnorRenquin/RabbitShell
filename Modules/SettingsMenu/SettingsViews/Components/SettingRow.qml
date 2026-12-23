pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.Settings
import qs.Components.Styled

GridLayout {
    id: root
    required property var setting

    Layout.fillWidth: true
    columns: width < Styles.marginLg * 18 ? 1 : 2
    columnSpacing: Styles.marginMd
    rowSpacing: Styles.marginSm

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Styles.marginXS

        TextStyled {
            Layout.fillWidth: true
            text: root.setting.label
            wrapMode: Text.WordWrap
        }
        TextStyled {
            Layout.fillWidth: true
            visible: text.length > 0
            text: [root.setting.description, root.setting.unit].filter(Boolean).join(" · ")
            color: Colors.onSurfaceVariant
            font.pointSize: Styles.textSm
            wrapMode: Text.WordWrap
        }
    }

    Loader {
        Layout.fillWidth: root.columns === 1
        Layout.preferredWidth: Styles.marginLg * 7
        Layout.preferredHeight: item ? item.implicitHeight : 0
        sourceComponent: root.setting.options ? choiceEditor
            : root.setting.type === "boolean" ? booleanEditor
            : root.setting.type === "number" ? numberEditor : textEditor
    }

    Component {
        id: choiceEditor
        ComboBoxStyled {
            Accessible.name: root.setting.label
            model: root.setting.options
            currentIndex: root.setting.options.indexOf(root.setting.value)
            onActivated: index => Settings.change({ name: root.setting.name, value: root.setting.options[index] })
        }
    }
    Component {
        id: booleanEditor
        SwitchStyled {
            Accessible.name: root.setting.label
            checked: root.setting.value
            onToggled: Settings.change({ name: root.setting.name, value: checked })
        }
    }
    Component {
        id: numberEditor
        SettingsTextField {
            Accessible.name: root.setting.label
            text: String(root.setting.value)
            selectByMouse: true
            validator: DoubleValidator {
                bottom: root.setting.minimum
                top: root.setting.maximum
                locale: "C"
            }
            onEditingFinished: {
                const value = Number(text);
                if (text.trim() && acceptableInput && isFinite(value))
                    Settings.change({ name: root.setting.name, value: value });
                else
                    text = String(root.setting.value);
            }
        }
    }
    Component {
        id: textEditor
        SettingsTextField {
            Accessible.name: root.setting.label
            text: String(root.setting.value)
            selectByMouse: true
            onEditingFinished: Settings.change({ name: root.setting.name, value: text })
        }
    }
}
