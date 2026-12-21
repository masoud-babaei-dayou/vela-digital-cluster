import QtQuick
import QtQuick.Controls.Basic
import ".."

Item {
    id: root

    property real temperature: 21.5
    readonly property bool compact: width < 180
    readonly property int textSize: compact ? 21 : 33
    signal decreaseRequested()
    signal increaseRequested()

    implicitWidth: 220
    implicitHeight: 64

    component ArrowButton: ToolButton {
        width: root.compact ? 30 : 48
        padding: 0
        icon.width: root.textSize
        icon.height: root.textSize
        height: 44
        anchors.verticalCenter: parent.verticalCenter
        hoverEnabled: true
        background: Rectangle {
            radius: 24
            color: parent.down ? Theme.pressedBackground
                 : parent.hovered || parent.visualFocus ? Theme.hoverBackground : "transparent"
        }
    }

    ArrowButton {
        anchors.left: parent.left
        icon.source: "../assets/icons/fluent/chevron_left_24_regular.svg"
        icon.color: Theme.primary
        Accessible.name: qsTr("Decrease temperature")
        onClicked: root.decreaseRequested()
    }

    Text {
        anchors.centerIn: parent
        text: root.temperature.toFixed(1) + "°C"
        font.pixelSize: root.textSize
        font.weight: Font.DemiBold
        color: Theme.text
    }

    ArrowButton {
        anchors.right: parent.right
        icon.source: "../assets/icons/fluent/chevron_right_24_regular.svg"
        icon.color: Theme.danger
        Accessible.name: qsTr("Increase temperature")
        onClicked: root.increaseRequested()
    }
}
