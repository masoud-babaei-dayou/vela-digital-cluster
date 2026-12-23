import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import ".."
import "../components"

Rectangle {
    id: root

    readonly property bool narrow: width < 1120
    readonly property bool wide: width >= 1680
    readonly property int temperatureWidth: wide ? 220 : 140
    readonly property int seatButtonWidth: wide ? 88 : 56
    readonly property int seatSpacing: narrow ? 4 : (wide ? 26 : 16)

    color: Theme.climateBarBackground

    Rectangle {
        width: parent.width
        height: Theme.borderWidth
        color: Theme.separator
    }

    component ClimateButton: ToolButton {
        id: button
        property int iconSize: root.wide ? 44 : 28
        implicitHeight: 44
        padding: 2
        hoverEnabled: true
        checkable: true
        font.pixelSize: root.wide ? 27 : 17
        font.weight: Font.Medium
        palette.buttonText: checked ? Theme.primary : Theme.textSecondary
        icon.width: iconSize
        icon.height: iconSize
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
            Layout.preferredWidth: root.seatButtonWidth
            icon.source: "../assets/icons/climate/seat-warm.svg"
            icon.color: seat.level > 0 ? Theme.danger : Theme.textSecondary
            text: seat.level > 0 ? seat.level : ""
            Accessible.name: qsTr("Seat heating %1").arg(Math.max(0, seat.level))
            onClicked: climate.toggleHeating(seat.driver)
        }
        ClimateButton {
            checkable: false
            Layout.preferredWidth: root.seatButtonWidth
            icon.source: "../assets/icons/climate/seat-cool.svg"
            icon.color: seat.level < 0 ? Theme.primary : Theme.textSecondary
            text: seat.level < 0 ? -seat.level : ""
            Accessible.name: qsTr("Seat cooling %1").arg(Math.max(0, -seat.level))
            onClicked: climate.toggleCooling(seat.driver)
        }
    }

    component Divider: Rectangle {
        implicitWidth: 2
        implicitHeight: root.wide ? 46 : 30
        visible: !root.narrow
        color: Theme.separator
    }

    GridLayout {
        anchors.fill: parent
        anchors.leftMargin: root.narrow ? 6 : (root.wide ? 44 : 28)
        anchors.rightMargin: anchors.leftMargin
        columnSpacing: 0
        rowSpacing: 0

        RowLayout {
            Layout.row: 0
            Layout.column: 0
            Layout.alignment: Qt.AlignLeft
            spacing: root.seatSpacing

            TemperatureControl {
                Layout.preferredWidth: root.temperatureWidth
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
            spacing: root.wide ? 38 : 24

            Divider {}
            Row {
                Layout.rightMargin: root.wide ? 16 : 10
                ClimateButton {
                    checkable: false
                    objectName: "fanButton"
                    icon.source: climate.fanSpeed ? "../assets/icons/climate/fan.svg"
                                               : "../assets/icons/climate/fan-off.svg"
                    Accessible.name: qsTr("Fan power")
                    onClicked: climate.fanSpeed = climate.fanSpeed ? 0 : 1
                }
                Repeater {
                    model: climate.maxFanSpeed
                    ToolButton {
                        width: root.wide ? 22 : 14
                        height: 44
                        Accessible.name: qsTr("Fan speed %1").arg(index + 1)
                        background: Rectangle {
                            radius: 5
                            color: parent.visualFocus || parent.down ? Theme.pressedBackground : "transparent"
                            Rectangle {
                                anchors.centerIn: parent
                                width: parent.width - 4
                                height: root.wide ? 11 : 7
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
                iconSize: root.wide ? 50 : 32
                Layout.leftMargin: root.wide ? 12 : 8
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
            spacing: root.seatSpacing

            SeatControls { objectName: "passengerSeat"; driver: false }
            TemperatureControl {
                Layout.preferredWidth: root.temperatureWidth
                Layout.preferredHeight: root.narrow ? 48 : 64
                objectName: "passengerControl"
                temperature: climate.passengerTemperature
                onDecreaseRequested: climate.passengerTemperature -= 0.5
                onIncreaseRequested: climate.passengerTemperature += 0.5
            }
        }
    }
}
