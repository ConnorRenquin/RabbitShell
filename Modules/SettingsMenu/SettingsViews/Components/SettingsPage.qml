pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.Settings
import qs.Components.Styled

ScrollView {
    id: root

    required property string title
    property string description: ""
    default property alias content: body.data

    clip: true
    contentWidth: availableWidth

    ColumnLayout {
        width: root.availableWidth
        spacing: Styles.marginMd

        ColumnLayout {
            Layout.fillWidth: true
            Layout.margins: Styles.marginMd
            spacing: Styles.marginSm

            SettingsViewTitle {
                title: root.title
            }

            TextStyled {
                Layout.fillWidth: true
                visible: root.description.length > 0
                text: root.description
                wrapMode: Text.WordWrap
                color: Colors.onSurfaceVariant
                font.pointSize: Styles.textSm
            }
        }

        ColumnLayout {
            id: body
            Layout.fillWidth: true
            Layout.leftMargin: Styles.marginMd
            Layout.rightMargin: Styles.marginMd
            Layout.bottomMargin: Styles.marginMd
            spacing: Styles.marginMd
        }
    }
}
