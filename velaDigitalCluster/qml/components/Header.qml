import QtQuick
import "../.."

Rectangle {
    id: header

    property real tripDistance: 42.8
    property int outsideTemperature: 21

    anchors.fill: parent
    color: Theme.background

    component HeaderText: Text {
        color: Theme.text
        font.family: "Segoe UI"
        font.pixelSize: 32
        font.weight: Font.DemiBold
    }

    Row {
        id: tripRow
        anchors.left: parent.left
        anchors.leftMargin: 44
        anchors.verticalCenter: parent.verticalCenter
        spacing: 32

        HeaderText { text: "TRIP" }
        HeaderText { text: header.tripDistance.toFixed(1) + " km" }
    }

    HeaderText {
        id: logo
        anchors.centerIn: parent
        text: "VELA"
        font.pixelSize: 36
        font.weight: Font.Bold
        font.letterSpacing: 12
    }

    Row {
        id: statusRow
        anchors.right: parent.right
        anchors.rightMargin: 44
        anchors.verticalCenter: parent.verticalCenter
        spacing: 48

        HeaderText { text: header.outsideTemperature + "°C" }

        HeaderText {
            id: clockText
            text: Qt.formatTime(new Date(), "HH:mm")

            Timer {
                interval: 1000
                running: true
                repeat: true
                onTriggered: clockText.text = Qt.formatTime(new Date(), "HH:mm")
            }
        }
    }

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 2
        color: Theme.separator
    }
}
