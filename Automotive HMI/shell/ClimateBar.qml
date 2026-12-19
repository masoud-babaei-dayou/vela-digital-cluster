import QtQuick
import ".."
import "../components"

Rectangle {
    id: root

    property real driverTemperature: 21.5
    property real passengerTemperature: 22.0

    color: Theme.climateBarBackground

    Rectangle {
        width: parent.width
        height: Theme.borderWidth
        color: Theme.separator
    }

    TemperatureControl {
        anchors.left: parent.left
        anchors.leftMargin: 28
        anchors.verticalCenter: parent.verticalCenter
        temperature: root.driverTemperature
        onDecreaseRequested: root.driverTemperature = Math.max(16, temperature - 0.5)
        onIncreaseRequested: root.driverTemperature = Math.min(30, temperature + 0.5)
    }

    TemperatureControl {
        anchors.right: parent.right
        anchors.rightMargin: 28
        anchors.verticalCenter: parent.verticalCenter
        temperature: root.passengerTemperature
        onDecreaseRequested: root.passengerTemperature = Math.max(16, temperature - 0.5)
        onIncreaseRequested: root.passengerTemperature = Math.min(30, temperature + 0.5)
    }
}
