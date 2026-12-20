import QtQuick
import QtQuick.Controls.Basic
import ".."

Item {
    id: root

    property real temperature: 21.5
    signal decreaseRequested()
    signal increaseRequested()

    implicitWidth: 220
    implicitHeight: 64

    component ArrowButton: ToolButton {
        width: parent.width * 0.22
        padding: 0
        icon.width: Math.round(parent.width * 0.15)
        icon.height: Math.round(parent.width * 0.15)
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
        font.pixelSize: Math.round(root.width * 0.15)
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
