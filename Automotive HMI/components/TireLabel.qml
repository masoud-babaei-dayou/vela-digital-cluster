import QtQuick
import QtQuick.Controls.Basic
import ".."

Button {
    id: label
    required property string wheelName
    required property int pressure
    required property bool low
    required property bool selected
    required property bool compact
    property point center

    objectName: "tire-" + wheelName
    Accessible.name: wheelName + ", " + pressure + " psi"
    ToolTip.text: wheelName
    ToolTip.visible: hovered && !down
    ToolTip.delay: 500

    // Keep the reading centered on this wheel as the camera moves.
    width: enabled ? (compact ? 54 : 70) : 106
    height: compact ? 26 : 32
    x: center.x - width / 2
    y: center.y - height / 2
    padding: 0

    background: Rectangle {
        radius: 9
        color: label.hovered || label.down ? Theme.pressedBackground : Theme.sideBarBackground
        border.color: label.low ? Theme.warning : Theme.primary
        border.width: label.selected || label.visualFocus ? 3 : 1.5
    }
    contentItem: Text {
        text: label.enabled ? label.pressure + " psi" : label.wheelName + "  " + label.pressure
        color: label.low ? Theme.warning : Theme.text
        font.pixelSize: !label.enabled || label.compact ? 12 : 16
        font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
