import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.impl
import "../components"
import ".."

Flickable {
    id: page
    objectName: "climatePage"
    clip: true
    readonly property bool wide: width >= 1040
    readonly property bool large: width >= 1470 && height >= 700
    readonly property int gap: large ? 22 : 16
    readonly property int keyHeight: large ? 50 : 36
    readonly property int dialSize: large ? 232 : 160
    readonly property int bodySize: large ? 19 : 14
    readonly property int titleSize: large ? 22 : 17

    contentWidth: width
    contentHeight: layout.height + 2 * gap
    boundsBehavior: Flickable.StopAtBounds
    interactive: contentHeight > height
    ScrollBar.vertical: ScrollBar {}

    component Key: Button {
        id: key
        property color accent: Theme.primary
        Layout.fillWidth: true
        implicitHeight: page.keyHeight
        horizontalPadding: 5
        verticalPadding: 2
        spacing: 6
        font.pixelSize: page.bodySize
        font.weight: Font.Medium
        icon.width: page.large ? 29 : 21
        icon.height: page.large ? 29 : 21
        icon.color: checked ? accent : Theme.textSecondary
        palette.buttonText: checked ? Theme.text : Theme.textSecondary
        background: Rectangle {
            radius: page.large ? 10 : 8
            color: key.down || key.checked ? Theme.pressedBackground
                 : key.hovered ? Theme.activeBackground : Theme.sideBarBackground
            border.width: key.checked || key.visualFocus ? 2 : 1
            border.color: key.checked || key.visualFocus ? key.accent : Theme.secondary
        }
    }

    component SeatKey: Key {
        id: seat
        required property bool driver
        required property bool heating
        readonly property int level: driver ? climate.driverSeatLevel : climate.passengerSeatLevel
        checked: heating ? level > 0 : level < 0
        accent: heating ? Theme.danger : Theme.primary
        Accessible.name: (driver ? "Driver" : "Passenger") + (heating ? " seat heating" : " seat cooling")
        onClicked: heating ? climate.toggleHeating(driver) : climate.toggleCooling(driver)
        contentItem: Item {
            Row {
                anchors.centerIn: parent
                spacing: page.large ? 7 : 4
                IconImage {
                    source: seat.heating ? "../assets/icons/climate/seat-warm.svg"
                                         : "../assets/icons/climate/seat-cool.svg"
                    color: seat.accent
                    sourceSize: page.large ? Qt.size(33, 33) : Qt.size(24, 24)
                }
                Repeater {
                    model: 3
                    Rectangle {
                        required property int index
                        anchors.verticalCenter: parent.verticalCenter
                        width: page.large ? 9 : 6
                        height: page.large ? 24 : 16
                        radius: 3
                        color: seat.checked && index < Math.abs(seat.level) ? seat.accent : Theme.border
                    }
                }
            }
        }
    }

    component AirStream: Item {
        id: stream
        required property real temperature
        required property bool active
        readonly property color tint: climate.maxAcEnabled || temperature < 23 ? "#56D7FF" : "#FF9765"
        readonly property int speed: [2200, 2200, 1900, 1600, 1400, 1150, 960, 800, 670][climate.fanSpeed]
        width: 154
        height: 65
        transformOrigin: Item.Left
        visible: active && climate.fanSpeed > 0
        opacity: [0, 0.36, 0.48, 0.62, 0.7, 0.78, 0.86, 0.94, 1][climate.fanSpeed]
        IconImage {
            anchors.fill: parent
            source: "../assets/icons/climate/flow.svg"
            sourceSize: Qt.size(480, 192)
            fillMode: Image.Stretch
            color: stream.tint
        }
        IconImage {
            id: wave
            width: parent.width * 0.75
            height: parent.height
            source: "../assets/icons/climate/flow.svg"
            sourceSize: Qt.size(480, 192)
            fillMode: Image.Stretch
            color: stream.tint
            ParallelAnimation {
                running: stream.visible
                loops: Animation.Infinite
                NumberAnimation { target: wave; property: "x"; from: 0; to: 62; duration: stream.speed }
                SequentialAnimation {
                    NumberAnimation { target: wave; property: "opacity"; from: 0; to: 1; duration: stream.speed / 2 }
                    NumberAnimation { target: wave; property: "opacity"; to: 0; duration: stream.speed / 2 }
                }
            }
        }
    }

    component TemperatureTag: Rectangle {
        required property string label
        property color accent: Theme.secondary
        width: page.large ? 104 : 78
        height: page.large ? 44 : 32
        radius: 9
        color: Theme.activeBackground
        border.color: accent
        border.width: 2
        Text {
            anchors.centerIn: parent
            text: parent.label
            color: Theme.text
            font.pixelSize: page.large ? 21 : 16
            font.weight: Font.DemiBold
        }
    }

    GridLayout {
        id: layout
        x: page.gap
        y: page.gap
        width: page.width - 2 * page.gap
        height: page.wide ? Math.max(480, page.height - 2 * page.gap) : implicitHeight
        columns: page.wide ? 3 : page.width >= 630 ? 2 : 1
        rowSpacing: page.gap
        columnSpacing: page.gap

        Card {
            Layout.row: page.wide ? 0 : 1
            Layout.column: 0
            Layout.preferredWidth: 24
            Layout.preferredHeight: 480
            padding: page.large ? 20 : 14
            title: "Driver Zone"

            ColumnLayout {
                anchors.fill: parent
                spacing: 6
                TemperatureDial {
                    objectName: "driverDial"
                    driver: true
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: page.dialSize
                    Layout.preferredHeight: page.dialSize
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: page.large ? 58 : 42
                    color: Theme.activeBackground
                    border.color: Theme.secondary
                    radius: 10
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 6
                        anchors.rightMargin: 10
                        spacing: 1
                        ToolButton {
                            Accessible.name: "Fan power"
                            background: Item {}
                            icon.source: climate.fanSpeed ? "../assets/icons/climate/fan.svg"
                                                        : "../assets/icons/climate/fan-off.svg"
                            icon.color: Theme.textSecondary
                            icon.width: page.large ? 30 : 22
                            icon.height: page.large ? 30 : 22
                            onClicked: climate.fanSpeed = climate.fanSpeed ? 0 : 1
                        }
                        Repeater {
                            model: climate.maxFanSpeed
                            ToolButton {
                                required property int index
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Accessible.name: "Fan speed " + (index + 1)
                                onClicked: climate.fanSpeed = index + 1
                                background: Rectangle {
                                    anchors.centerIn: parent
                                    width: parent.width - 4
                                    height: page.large ? 10 : 7
                                    radius: 4
                                    color: index < climate.fanSpeed ? Theme.text : Theme.secondary
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    spacing: page.gap
                    SeatKey { driver: true; heating: true }
                    SeatKey { driver: true; heating: false }
                }
                RowLayout {
                    spacing: 14
                    Rectangle { Layout.fillWidth: true; height: 1; color: Theme.border }
                    Key {
                        objectName: "steeringHeating"
                        Layout.fillWidth: false
                        Layout.preferredWidth: page.large ? 98 : 76
                        Accessible.name: "Heated steering wheel"
                        icon.source: "../assets/icons/climate/steering.svg"
                        accent: Theme.danger
                        checkable: true
                        checked: climate.steeringHeating
                        onToggled: climate.steeringHeating = checked
                    }
                    Rectangle { Layout.fillWidth: true; height: 1; color: Theme.border }
                }
                RowLayout {
                    spacing: 4
                    Key {
                        Accessible.name: "Windshield defrost"
                        icon.source: "../assets/icons/climate/windshield.svg"
                        checkable: true
                        checked: climate.defrostEnabled
                        onToggled: climate.defrostEnabled = checked
                    }
                    Key {
                        Accessible.name: "Upper air"
                        icon.source: "../assets/icons/climate/upper.svg"
                        checkable: true
                        checked: climate.upperAir
                        onToggled: climate.upperAir = checked
                    }
                    Key {
                        Accessible.name: "Lower air"
                        icon.source: "../assets/icons/climate/lower.svg"
                        checkable: true
                        checked: climate.lowerAir
                        onToggled: climate.lowerAir = checked
                    }
                    Key {
                        Accessible.name: "Both vents"
                        icon.source: "../assets/icons/climate/both.svg"
                        checked: climate.upperAir && climate.lowerAir
                        onClicked: page.toggleBoth()
                    }
                }
            }
        }

        Rectangle {
            id: cabin
            Layout.row: 0
            Layout.column: page.wide ? 1 : 0
            Layout.columnSpan: page.wide ? 1 : layout.columns
            Layout.preferredWidth: 49
            Layout.preferredHeight: 480
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Theme.surface
            radius: 20
            clip: true

            Image {
                id: interior
                anchors.fill: parent
                source: "../assets/images/cabin.png"
                fillMode: Image.PreserveAspectCrop
                mipmap: true
            }

            // Vent positions use a 600 x 600 copy of the cabin's coordinate system.
            Item {
                width: 600
                height: 600
                anchors.centerIn: parent
                scale: interior.paintedWidth / 600
                AirStream { x: 33; y: 216; rotation: 42; active: climate.upperAir; temperature: climate.driverTemperature }
                AirStream { x: 184; y: 168; rotation: 63; width: 115; active: climate.upperAir; temperature: climate.driverTemperature }
                AirStream { x: 220; y: 156; rotation: 15; active: climate.upperAir; temperature: climate.passengerTemperature }
                AirStream { x: 300; y: 86; rotation: 22; width: 124; active: climate.upperAir; temperature: climate.passengerTemperature }
                AirStream { x: 59; y: 272; rotation: 34; active: climate.lowerAir; temperature: climate.driverTemperature }
                AirStream { x: 239; y: 184; rotation: 34; width: 105; active: climate.lowerAir; temperature: climate.passengerTemperature }
                AirStream { x: 120; y: 112; rotation: -44; active: climate.defrostEnabled; temperature: 26 }
                AirStream { x: 228; y: 66; rotation: -19; width: 116; active: climate.defrostEnabled; temperature: 26 }
                AirStream { x: 352; y: 313; rotation: 33; active: climate.rearEnabled; temperature: climate.rearTemperature }
                AirStream { x: 366; y: 303; rotation: -6; active: climate.rearEnabled; temperature: climate.rearTemperature }
            }

            TemperatureTag {
                x: cabin.width * 0.18
                y: page.gap
                label: climate.driverTemperature.toFixed(1) + "°C"
                accent: Theme.primary
            }
            TemperatureTag {
                anchors.right: parent.right
                anchors.rightMargin: cabin.width * 0.18
                y: page.gap
                label: climate.passengerTemperature.toFixed(1) + "°C"
                accent: Theme.danger
            }
            TemperatureTag {
                x: cabin.width * 0.64
                y: cabin.height * 0.69
                label: climate.rearEnabled ? climate.rearTemperature.toFixed(1) + "°C" : "Rear off"
                TapHandler { onTapped: rearPanel.open() }
                HoverHandler { cursorShape: Qt.PointingHandCursor }
            }

            ColumnLayout {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: page.large ? 76 : 42
                x: cabin.width * 0.2
                width: page.large ? 144 : 112
                spacing: page.large ? 10 : 6
                Key {
                    text: "Defrost"
                    icon.source: "../assets/icons/climate/windshield.svg"
                    checkable: true
                    checked: climate.defrostEnabled
                    onToggled: climate.defrostEnabled = checked
                }
                Key {
                    text: "Both"
                    icon.source: "../assets/icons/climate/both.svg"
                    checked: climate.lowerAir && climate.upperAir
                    onClicked: page.toggleBoth()
                }
                Key {
                    text: "Upper"
                    icon.source: "../assets/icons/climate/upper.svg"
                    checkable: true
                    checked: climate.upperAir
                    onToggled: climate.upperAir = checked
                }
                Key {
                    text: "Lower"
                    icon.source: "../assets/icons/climate/lower.svg"
                    checkable: true
                    checked: climate.lowerAir
                    onToggled: climate.lowerAir = checked
                }
            }
            Rectangle {
                anchors.fill: parent
                anchors.margins: -20
                radius: 40
                color: "transparent"
                border.width: 20
                border.color: Theme.background
            }
            Rectangle {
                anchors.fill: parent
                color: "transparent"
                radius: 20
                border.color: Theme.border
                border.width: 2
            }
        }

        ColumnLayout {
            Layout.row: page.wide ? 0 : layout.columns === 2 ? 1 : 2
            Layout.column: page.wide ? 2 : layout.columns - 1
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 27
            Layout.preferredHeight: 480
            spacing: page.gap

            Card {
                Layout.preferredHeight: 204
                padding: page.large ? 18 : 13
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 4
                    Text {
                        Layout.fillWidth: true
                        text: "Passenger & Cabin Environment"
                        color: Theme.text
                        font.pixelSize: page.titleSize
                        font.weight: Font.DemiBold
                        fontSizeMode: Text.HorizontalFit
                        minimumPixelSize: 12
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 6
                        TemperatureDial {
                            driver: false
                            objectName: "passengerDial"
                            Layout.preferredWidth: page.dialSize
                            Layout.preferredHeight: page.dialSize
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 14
                            SeatKey { driver: false; heating: true }
                            SeatKey { driver: false; heating: false }
                        }
                    }
                }
            }

            Card {
                Layout.preferredHeight: 141
                padding: page.large ? 18 : 12
                title: "Air Quality & Filtration"
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 2
                    RowLayout {
                        spacing: 7
                        IconImage {
                            source: "../assets/icons/climate/ionizer.svg"
                            color: Theme.success
                            sourceSize: Qt.size(20, 20)
                        }
                        Text {
                            text: "PM2.5: 12 µg/m³  •"
                            font.pixelSize: page.bodySize
                            color: Theme.textSecondary
                        }
                        Text {
                            text: "Excellent"
                            font.pixelSize: page.bodySize
                            color: Theme.success
                        }
                    }
                    RowLayout {
                        spacing: 7
                        IconImage {
                            source: "../assets/icons/climate/purifier.svg"
                            color: climate.purifierEnabled ? Theme.success : Theme.textSecondary
                            sourceSize: Qt.size(20, 20)
                        }
                        Text {
                            text: climate.purifierEnabled ? "Air Purifier Active" : "Air Purifier Off"
                            font.pixelSize: page.bodySize
                            color: Theme.textSecondary
                        }
                    }
                    RowLayout {
                        spacing: 6
                        Key {
                            Accessible.name: "Air recirculation"
                            icon.source: "../assets/icons/climate/recirculate.svg"
                            checkable: true
                            checked: climate.recirculationEnabled
                            onToggled: climate.recirculationEnabled = checked
                        }
                        Key {
                            Accessible.name: "Air purifier"
                            icon.source: "../assets/icons/climate/purifier.svg"
                            checkable: true
                            checked: climate.purifierEnabled
                            onToggled: climate.purifierEnabled = checked
                        }
                        Key {
                            text: "Ionizer"
                            icon.source: "../assets/icons/climate/ionizer.svg"
                            checkable: true
                            checked: climate.ionizerEnabled
                            onToggled: climate.ionizerEnabled = checked
                        }
                    }
                }
            }

            Card {
                Layout.preferredHeight: 103
                padding: page.large ? 18 : 12
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 6
                    RowLayout {
                        spacing: 6
                        Key {
                            text: "AUTO"
                            checkable: true
                            checked: climate.autoEnabled
                            onToggled: climate.autoEnabled = checked
                        }
                        Key {
                            text: "MAX A/C"
                            objectName: "maxAcButton"
                            checkable: true
                            checked: climate.maxAcEnabled
                            onToggled: climate.maxAcEnabled = checked
                        }
                        Key {
                            text: "SYNC"
                            checkable: true
                            checked: climate.syncEnabled
                            onToggled: climate.syncEnabled = checked
                        }
                    }
                    RowLayout {
                        spacing: 6
                        Key {
                            text: "ECO"
                            checkable: true
                            checked: climate.ecoEnabled
                            onToggled: climate.ecoEnabled = checked
                        }
                        Key {
                            text: "Rear Climate"
                            icon.source: "../assets/icons/climate/fan.svg"
                            checked: climate.rearEnabled
                            onClicked: rearPanel.open()
                        }
                    }
                }
            }
        }
    }

    function toggleBoth() {
        const enable = !(climate.upperAir && climate.lowerAir)
        climate.upperAir = enable
        climate.lowerAir = enable
    }

    Popup {
        id: rearPanel
        anchors.centerIn: Overlay.overlay
        modal: true
        width: 300
        padding: 18
        background: Rectangle {
            color: Theme.surface
            radius: 16
            border.color: Theme.border
            border.width: 2
        }
        contentItem: ColumnLayout {
            spacing: 12
            Text { text: "Rear Climate"; color: Theme.text; font.pixelSize: 20; font.weight: Font.DemiBold }
            TemperatureControl {
                Layout.fillWidth: true
                enabled: climate.rearEnabled
                opacity: enabled ? 1 : 0.45
                temperature: climate.rearTemperature
                onIncreaseRequested: climate.rearTemperature += 0.5
                onDecreaseRequested: climate.rearTemperature -= 0.5
            }
            RowLayout {
                Key {
                    text: climate.rearEnabled ? "On" : "Off"
                    checkable: true
                    checked: climate.rearEnabled
                    onToggled: climate.rearEnabled = checked
                }
                Key { text: "Done"; onClicked: rearPanel.close() }
            }
        }
    }
}
