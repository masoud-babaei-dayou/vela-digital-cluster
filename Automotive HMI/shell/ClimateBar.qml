import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import ".."
import "../components"

Rectangle {
    id: root

    readonly property bool narrow: width < 1120
    readonly property real unit: Math.max(0.64, width / 1760)

    color: Theme.climateBarBackground

    Rectangle {
        width: parent.width
        height: Theme.borderWidth
        color: Theme.separator
    }

    component ClimateButton: ToolButton {
        id: button
        implicitHeight: 44
        padding: 2
        hoverEnabled: true
        checkable: true
        font.pixelSize: Math.round(27 * root.unit)
        font.weight: Font.Medium
        palette.buttonText: checked ? Theme.primary : Theme.textSecondary
        icon.width: Math.round(44 * root.unit)
        icon.height: Math.round(44 * root.unit)
        icon.color: palette.buttonText
        background: Rectangle {
            radius: 8
            color: button.down ? Theme.pressedBackground
                 : button.hovered || button.visualFocus ? Theme.hoverBackground : "transparent"
        }
    }

    component SeatControls: RowLayout {
        id: seat
        // Positive levels heat the seat, negative levels cool it.
        required property bool driver
        readonly property int level: driver ? climate.driverSeatLevel : climate.passengerSeatLevel
        spacing: 0

        ClimateButton {
            checkable: false
            Layout.preferredWidth: Math.round(88 * root.unit)
            icon.source: "../assets/icons/climate/seat-warm.svg"
            icon.color: seat.level > 0 ? Theme.danger : Theme.textSecondary
            text: seat.level > 0 ? seat.level : ""
            Accessible.name: qsTr("Seat heating %1").arg(Math.max(0, seat.level))
            onClicked: climate.toggleHeating(seat.driver)
        }
        ClimateButton {
            checkable: false
            Layout.preferredWidth: Math.round(88 * root.unit)
            icon.source: "../assets/icons/climate/seat-cool.svg"
            icon.color: seat.level < 0 ? Theme.primary : Theme.textSecondary
            text: seat.level < 0 ? -seat.level : ""
            Accessible.name: qsTr("Seat cooling %1").arg(Math.max(0, -seat.level))
            onClicked: climate.toggleCooling(seat.driver)
        }
    }

    component Divider: Rectangle {
        implicitWidth: 2
        implicitHeight: 46 * root.unit
        visible: !root.narrow
        color: Theme.separator
    }

    GridLayout {
        anchors.fill: parent
        anchors.leftMargin: root.narrow ? 6 : Math.round(44 * root.unit)
        anchors.rightMargin: anchors.leftMargin
        columnSpacing: 0
        rowSpacing: 0

        RowLayout {
            Layout.row: 0
            Layout.column: 0
            Layout.alignment: Qt.AlignLeft
            spacing: root.narrow ? 4 : Math.round(26 * root.unit)

            TemperatureControl {
                Layout.preferredWidth: Math.round(220 * root.unit)
                Layout.preferredHeight: root.narrow ? 48 : 64
                objectName: "driverControl"
                temperature: climate.driverTemperature
                onDecreaseRequested: climate.driverTemperature -= 0.5
                onIncreaseRequested: climate.driverTemperature += 0.5
            }
            SeatControls { objectName: "driverSeat"; driver: true }
        }

        RowLayout {
            Layout.row: root.narrow ? 1 : 0
            Layout.column: root.narrow ? 0 : 1
            Layout.columnSpan: root.narrow ? 2 : 1
            Layout.alignment: Qt.AlignHCenter
            spacing: Math.round(38 * root.unit)

            Divider {}
            Row {
                Layout.rightMargin: Math.round(16 * root.unit)
                ClimateButton {
                    checkable: false
                    objectName: "fanButton"
                    icon.source: climate.fanSpeed ? "../assets/icons/climate/fan.svg"
                                               : "../assets/icons/climate/fan-off.svg"
                    Accessible.name: qsTr("Fan power")
                    onClicked: climate.fanSpeed = climate.fanSpeed ? 0 : 1
                }
                Repeater {
                    model: 5
                    ToolButton {
                        width: Math.round(32 * root.unit)
                        height: 44
                        Accessible.name: qsTr("Fan speed %1").arg(index + 1)
                        background: Rectangle {
                            radius: 5
                            color: parent.visualFocus || parent.down ? Theme.pressedBackground : "transparent"
                            Rectangle {
                                anchors.centerIn: parent
                                width: parent.width - 4
                                height: 11 * root.unit
                                radius: 4
                                color: index < climate.fanSpeed ? Theme.textSecondary : Theme.border
                            }
                        }
                        onClicked: climate.fanSpeed = index + 1
                    }
                }
            }

            ClimateButton {
                objectName: "syncButton"
                text: "Sync"
                checked: climate.syncEnabled
                onToggled: climate.syncEnabled = checked
            }
            ClimateButton {
                objectName: "autoButton"
                text: "Auto"
                checked: climate.autoEnabled
                onToggled: climate.autoEnabled = checked
            }
            ClimateButton {
                objectName: "acButton"
                text: "A/C"
                checked: climate.acEnabled
                onToggled: climate.acEnabled = checked
            }
            ClimateButton {
                objectName: "defrostButton"
                checked: climate.defrostEnabled
                onToggled: climate.defrostEnabled = checked
                icon.width: Math.round(50 * root.unit)
                icon.height: Math.round(50 * root.unit)
                Layout.leftMargin: Math.round(12 * root.unit)
                icon.source: "../assets/icons/climate/windshield.svg"
                Accessible.name: qsTr("Windshield defrost")
            }
            ClimateButton {
                objectName: "airButton"
                checked: climate.recirculationEnabled
                onToggled: climate.recirculationEnabled = checked
                icon.source: "../assets/icons/climate/recirculate.svg"
                Accessible.name: qsTr("Air recirculation")
            }
            Divider {}
        }

        RowLayout {
            Layout.row: 0
            Layout.column: root.narrow ? 1 : 2
            Layout.alignment: Qt.AlignRight
            spacing: root.narrow ? 4 : Math.round(26 * root.unit)

            SeatControls { objectName: "passengerSeat"; driver: false }
            TemperatureControl {
                Layout.preferredWidth: Math.round(220 * root.unit)
                Layout.preferredHeight: root.narrow ? 48 : 64
                objectName: "passengerControl"
                temperature: climate.passengerTemperature
                onDecreaseRequested: climate.passengerTemperature -= 0.5
                onIncreaseRequested: climate.passengerTemperature += 0.5
            }
        }
    }
}
