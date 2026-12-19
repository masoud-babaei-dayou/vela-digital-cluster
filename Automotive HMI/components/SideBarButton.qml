import QtQuick
import QtQuick.Controls.Basic
import ".."

Button {
    id: root

    required property url iconSource
    required property string label
    property bool active: false

    implicitWidth: 160
    implicitHeight: 88
    padding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    checkable: false

    Accessible.name: label
    Accessible.selected: active
    ToolTip.text: label
    ToolTip.delay: 600
    ToolTip.visible: enabled && hovered && !down && label.length > 0

    text: label.slice(0, 1).toUpperCase()
    display: iconSource.toString() ? AbstractButton.IconOnly : AbstractButton.TextOnly
    font.family: Theme.fontFamily
    font.pixelSize: Theme.titleSize
    palette.buttonText: root.icon.color
    icon.source: iconSource
    icon.width: 40
    icon.height: 40
    icon.color: {
        if (!enabled) return Theme.textSecondary
        if (down || active) return Theme.primary
        return hovered ? Theme.text : Theme.textSecondary
    }
    contentItem.opacity: enabled ? 1 : 0.4

    background: Rectangle {
        color: {
            if (!root.enabled) return "transparent"
            if (root.down) return Theme.pressedBackground
            if (root.active) return Theme.activeBackground
            return root.hovered ? Theme.hoverBackground : "transparent"
        }
        border.width: root.visualFocus ? Theme.borderWidth : 0
        border.color: Theme.primary

        Rectangle {
            visible: root.active
            width: 6
            height: parent.height
            color: Theme.primary
        }
    }
}
