import QtQuick
import QtQuick.Controls
import qs.Settings
import qs.Components.Styled

Button {
    id: root
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    padding: Styles.marginSm
    implicitWidth: contentItem.implicitWidth + leftPadding + rightPadding
    implicitHeight: contentItem.implicitHeight + topPadding + bottomPadding
    opacity: enabled ? 1 : 0.45

    background: Rectangle {
        radius: Styles.radiusSm
        color: root.down || root.hovered ? Colors.surfaceVariant : Colors.surface
        border.width: root.activeFocus ? 1 : 0
        border.color: Colors.primary
    }
    contentItem: TextStyled {
        text: root.text
        horizontalAlignment: Text.AlignHCenter
    }
}
