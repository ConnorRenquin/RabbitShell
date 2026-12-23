import QtQuick
import QtQuick.Controls
import qs.Settings

TextField {
    id: root
    selectByMouse: true
    padding: Styles.marginSm
    color: Colors.onSurface
    placeholderTextColor: Colors.onSurfaceVariant
    font.family: Styles.defaultFontFamily
    font.pointSize: Styles.textMd
    background: Rectangle {
        color: Colors.surface
        radius: Styles.radiusSm
        border.width: 1
        border.color: root.activeFocus ? Colors.primary : Colors.outlineVariant
    }
}
