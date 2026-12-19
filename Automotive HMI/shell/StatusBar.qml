import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.impl
import ".."

RowLayout {
    id: root

    property int wifiLevel: 3     // 0..3
    property int signalLevel: 5   // 0..5
    property int outsideTemperature: 22
    RowLayout {
        Layout.leftMargin: 28
        spacing: 20

        Text {
            id: time
            font.pixelSize: 26
            font.weight: Font.DemiBold
            color: Theme.text
        }

        Rectangle {
            Layout.preferredWidth: 2
            Layout.preferredHeight: 28
            Layout.alignment: Qt.AlignVCenter
            color: Theme.separator
        }

        Text {
            text: root.outsideTemperature+ "°C"
            font.pixelSize: 26
            font.weight: Font.Medium
            color: Theme.textSecondary
        }
    }

    Item {
        id: dynamicArea
        Layout.fillWidth: true
    }

    RowLayout {
        Layout.rightMargin: 28
        spacing: 20

        IconImage {
            Layout.preferredWidth: 40
            Layout.preferredHeight: 40
            sourceSize: Qt.size(80, 80)
            source: root.wifiLevel ? "../assets/icons/fluent/wifi-3.svg" : ""
            color: Theme.secondary
            Accessible.role: Accessible.Graphic
            Accessible.name: qsTr("Wi-Fi %1 of 3").arg(root.wifiLevel)

            IconImage {
                anchors.fill: parent
                sourceSize: parent.sourceSize
                source: "../assets/icons/fluent/wifi-" + root.wifiLevel + ".svg"
                color: Theme.text
            }
        }

        IconImage {
            Layout.preferredWidth: 40
            Layout.preferredHeight: 40
            sourceSize: Qt.size(80, 80)
            source: root.signalLevel ? "../assets/icons/fluent/signal-5.svg" : ""
            color: Theme.secondary
            Accessible.role: Accessible.Graphic
            Accessible.name: qsTr("5G %1 of 5").arg(root.signalLevel)

            Text {
                x: 4
                y: 1
                visible: root.signalLevel > 0
                text: "5G"
                color: Theme.text
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }

            IconImage {
                anchors.fill: parent
                sourceSize: parent.sourceSize
                source: "../assets/icons/fluent/signal-" + root.signalLevel + ".svg"
                color: Theme.text
            }
        }

    }
    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true

        onTriggered: {
            time.text = Qt.formatTime(
                        new Date(), "hh:mm AP"
                        )
        }
    }
}
