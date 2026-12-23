import QtQuick
import QtQuick.Controls.Basic
import ".."

Dial {
    id: dial
    required property bool driver
    readonly property bool large: width >= 200
    from: 16
    to: 30
    stepSize: 0.5
    snapMode: Dial.SnapAlways
    startAngle: -135
    endAngle: 135
    value: driver ? climate.driverTemperature : climate.passengerTemperature
    Accessible.name: driver ? "Driver temperature" : "Passenger temperature"
    onMoved: setTemperature(value)

    function setTemperature(degrees) {
        if (driver)
            climate.driverTemperature = degrees
        else
            climate.passengerTemperature = degrees
    }

    background: Image {
        source: "../assets/icons/climate/dial.svg"
        sourceSize: Qt.size(520, 520)
        smooth: true
    }
    Rectangle {
        anchors.centerIn: parent
        width: parent.width * 0.74
        height: width
        radius: width / 2
        border.width: 2
        border.color: dial.visualFocus ? Theme.primary : Theme.secondary
        gradient: Gradient {
            GradientStop { position: 0; color: Theme.pressedBackground }
            GradientStop { position: 1; color: Theme.activeBackground }
        }
        Text {
            anchors.centerIn: parent
            text: dial.value.toFixed(1) + "°C"
            color: Theme.text
            font.pixelSize: dial.large ? 34 : 24
            font.weight: Font.DemiBold
        }
        ToolButton {
            objectName: dial.driver ? "driverPlus" : "passengerPlus"
            background: Item {}
            Accessible.name: "Increase temperature"
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            width: 56
            height: parent.height / 3
            text: "+"
            font.pixelSize: dial.large ? 34 : 26
            palette.buttonText: Theme.textSecondary
            autoRepeat: true
            onClicked: dial.setTemperature(dial.value + 0.5)
        }
        ToolButton {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            width: 56
            height: parent.height / 3
            text: "−"
            background: Item {}
            Accessible.name: "Decrease temperature"
            font.pixelSize: dial.large ? 34 : 26
            palette.buttonText: Theme.textSecondary
            autoRepeat: true
            onClicked: dial.setTemperature(dial.value - 0.5)
        }
    }
    handle: Item {
        width: dial.width
        height: dial.height
        rotation: dial.angle
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: dial.height * 0.05
            width: dial.large ? 19 : 15
            height: width
            radius: 10
            color: "white"
        }
    }
}
