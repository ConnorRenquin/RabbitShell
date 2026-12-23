pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.Settings

Rectangle {
    id: root
    required property string title
    property string description: ""
    default property alias content: body.data

    Layout.fillWidth: true
    implicitHeight: layout.implicitHeight + Styles.marginMd * 2
    radius: Styles.radiusMd
    color: Colors.background

    ColumnLayout {
        id: layout
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: Styles.marginMd
        }
        spacing: Styles.marginMd

        SectionHeader {
            title: root.title
            subtitle: root.description
        }

        ColumnLayout {
            id: body
            Layout.fillWidth: true
            spacing: Styles.marginMd
        }
    }
}
