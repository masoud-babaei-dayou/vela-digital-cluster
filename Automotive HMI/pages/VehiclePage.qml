import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import "../components"
import ".."

Flickable {
    id: page
    objectName: "vehiclePage"
    clip: true
    readonly property bool has3D: overview.has3D
    readonly property int selected: overview.selected
    readonly property bool wide: width >= 1050
    readonly property bool large: width >= 1470 && height >= 680
    readonly property int gap: large ? 22 : 16
    readonly property int bodySize: large ? 18 : 14
    contentWidth: width
    contentHeight: grid.height + 2 * gap
    boundsBehavior: Flickable.StopAtBounds
    interactive: contentHeight > height
    ScrollBar.vertical: ScrollBar {}

    component Panel: Card {
        padding: page.large ? 18 : 12
        radius: page.large ? 20 : 16
    }

    component Caption: Text {
        color: Theme.textSecondary
        font.pixelSize: page.bodySize
        verticalAlignment: Text.AlignVCenter
    }

    component Reading: RowLayout {
        required property string name
        required property string value
        Layout.fillWidth: true
        Caption { text: parent.name; Layout.fillWidth: true }
        Caption { text: parent.value; color: Theme.text; font.weight: Font.DemiBold }
    }

    component Toggle: Switch {
        id: toggle
        Layout.fillWidth: true
        implicitHeight: page.large ? 36 : 25
        padding: 0
        contentItem: Caption {
            text: toggle.text
            color: Theme.text
        }
        indicator: Rectangle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: page.large ? 46 : 36
            height: page.large ? 24 : 19
            radius: 14
            color: toggle.checked ? Theme.primary : Theme.secondary
            border.color: toggle.visualFocus ? Theme.text : "transparent"
            Rectangle {
                x: toggle.visualPosition * (parent.width - width - 4) + 2
                y: 2
                width: height
                height: parent.height - 4
                radius: 10
                color: "white"
                Behavior on x { NumberAnimation { duration: 120 } }
            }
        }
    }

    component Level: Slider {
        id: slider
        Layout.fillWidth: true
        implicitHeight: page.large ? 28 : 21
        padding: 0
        from: 0
        to: 100
        stepSize: 1
        background: Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: slider.availableWidth
            height: page.large ? 7 : 5
            radius: 4
            color: Theme.border
            Rectangle {
                width: slider.visualPosition * parent.width
                height: parent.height
                radius: 4
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.primary }
                    GradientStop { position: 1; color: Theme.darkMode ? "#93DDDE" : "#209899" }
                }
            }
        }
        handle: Rectangle {
            x: slider.visualPosition * (slider.availableWidth - width)
            anchors.verticalCenter: parent.verticalCenter
            width: page.large ? 18 : 14
            height: width
            radius: 10
            color: slider.pressed ? Theme.primary : Theme.text
            border.color: slider.visualFocus ? Theme.primary : "transparent"
        }
    }

    component Choice: Button {
        id: choice
        implicitHeight: page.large ? 36 : 27
        padding: 0
        contentItem: Text {
            text: choice.text
            color: choice.highlighted || choice.hovered ? Theme.text : Theme.textSecondary
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: page.large ? 16 : 12
        }
        background: Rectangle {
            radius: 6
            color: choice.highlighted || choice.down || choice.hovered ? Theme.pressedBackground : Theme.surface
            border.color: choice.highlighted || choice.visualFocus ? Theme.primary : Theme.secondary
            border.width: choice.highlighted ? 2 : 1
        }
    }

    GridLayout {
        id: grid
        x: page.gap
        y: page.gap
        width: page.width - 2 * page.gap
        height: page.wide ? Math.max(480, page.height - 2 * page.gap) : implicitHeight
        columns: page.wide ? 3 : page.width >= 630 ? 2 : 1
        columnSpacing: page.gap
        rowSpacing: page.gap

        VehicleOverview {
            id: overview
            Layout.columnSpan: page.wide ? 1 : grid.columns
            Layout.preferredWidth: 45
            Layout.preferredHeight: 480
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 26
            Layout.preferredHeight: 480
            spacing: page.gap
            uniformCellSizes: true

            Panel {
                title: "Drive Settings"
                iconSource: "../assets/icons/settings.svg"
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 2
                    Caption { text: "Driving Mode" }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 5
                        Repeater {
                            model: ["Eco Pro", "Comfort", "Sport", "Individual"]
                            Choice {
                                required property string modelData
                                Layout.fillWidth: true
                                Layout.preferredWidth: implicitContentWidth + 10
                                text: modelData
                                highlighted: VehicleSettings.mode === modelData
                                onClicked: VehicleSettings.mode = modelData
                            }
                        }
                    }
                    Item { Layout.fillHeight: true; Layout.maximumHeight: page.large ? 14 : 8 }
                    ColumnLayout {
                        spacing: 0
                        Reading {
                            name: "Regenerative Braking"
                            value: regen.value < 34 ? "Low" : regen.value < 67 ? "Medium" : "High"
                        }
                        Level {
                            id: regen
                            Accessible.name: "Regenerative braking"
                            value: VehicleSettings.regeneration
                            onMoved: VehicleSettings.regeneration = value
                        }
                    }
                    Toggle {
                        text: "One-Pedal Driving"
                        checked: VehicleSettings.onePedal
                        onToggled: {
                            VehicleSettings.onePedal = checked
                            if (checked) VehicleSettings.creep = false
                        }
                    }
                    Toggle {
                        text: "Creep Mode"
                        checked: VehicleSettings.creep
                        onToggled: {
                            VehicleSettings.creep = checked
                            if (checked) VehicleSettings.onePedal = false
                        }
                    }
                }
            }

            Panel {
                title: "Charging & Battery"
                iconSource: "../assets/icons/fluent/flash_24_regular.svg"
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 2
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: page.large ? 24 : 16
                        Rectangle {
                            Layout.preferredWidth: page.large ? 138 : 98
                            Layout.preferredHeight: page.large ? 60 : 44
                            color: Theme.sideBarBackground
                            radius: 9
                            border.color: Theme.textSecondary
                            border.width: 2
                            Rectangle {
                                x: parent.width + 2
                                anchors.verticalCenter: parent.verticalCenter
                                width: 5
                                height: 16
                                radius: 2
                                color: Theme.textSecondary
                            }
                            Rectangle {
                                x: 5
                                y: 5
                                width: (parent.width - 10) * VehicleSettings.charge / 100
                                height: parent.height - 10
                                radius: 4
                                color: Theme.darkMode ? "#279D77" : "#167A58"
                            }
                            Row {
                                anchors.centerIn: parent
                                spacing: 6
                                Rectangle {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: page.large ? 25 : 19
                                    height: page.large ? 15 : 12
                                    radius: 3
                                    color: "transparent"
                                    border.color: "white"
                                    Rectangle { anchors.fill: parent; anchors.margins: 2; color: "white"; radius: 1 }
                                }
                                Text {
                                    text: VehicleSettings.charge + "%"
                                    font.pixelSize: page.large ? 28 : 21
                                    font.weight: Font.DemiBold
                                    color: "white"
                                }
                            }
                        }
                        ColumnLayout {
                            spacing: 1
                            Caption {
                                Layout.alignment: Qt.AlignHCenter
                                text: "Limit: " + VehicleSettings.chargeLimit + "%"
                            }
                            Level {
                                Accessible.name: "Charge limit"
                                from: 50
                                stepSize: 5
                                snapMode: Slider.SnapAlways
                                value: VehicleSettings.chargeLimit
                                onMoved: VehicleSettings.chargeLimit = value
                            }
                        }
                    }
                    Reading { name: "AC Charge Limit"; value: "32A" }
                    Toggle {
                        text: "Battery Preconditioning"
                        checked: VehicleSettings.preconditioning
                        onToggled: VehicleSettings.preconditioning = checked
                    }
                    Toggle {
                        text: "Scheduled Charging"
                        checked: VehicleSettings.scheduled
                        onToggled: VehicleSettings.scheduled = checked
                    }
                    Caption {
                        font.pixelSize: page.large ? 16 : 12
                        text: VehicleSettings.chargeLimit <= VehicleSettings.charge ? "Charge limit reached"
                            : VehicleSettings.scheduled ? "Scheduled to start at 10:00 PM"
                            : "Estimated full charge: 42 min at 150 kW"
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 26
            Layout.preferredHeight: 480
            spacing: page.gap

            Panel {
                title: "Safety & Assistance"
                iconSource: "../assets/icons/shield.svg"
                Layout.preferredHeight: 136
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 2
                    Toggle {
                        text: "Lane Keep Assist"
                        checked: VehicleSettings.laneAssist
                        onToggled: VehicleSettings.laneAssist = checked
                    }
                    Toggle {
                        text: "Collision Warning"
                        checked: VehicleSettings.collisionWarning
                        onToggled: VehicleSettings.collisionWarning = checked
                    }
                    Toggle {
                        text: "Blind Spot Monitor"
                        checked: VehicleSettings.blindSpot
                        onToggled: VehicleSettings.blindSpot = checked
                    }
                }
            }

            Panel {
                title: "Lighting & Display"
                iconSource: "../assets/icons/sun.svg"
                Layout.preferredHeight: 148
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: page.large ? 5 : 3
                        Caption { text: "Ambient Lighting"; Layout.fillWidth: true }
                        Repeater {
                            model: ["#18cbf0", "#ffdc39", "#ff644e", "#b54bf3", "#aab0b8"]
                            Button {
                                id: swatch
                                required property string modelData
                                Accessible.name: "Ambient color " + modelData
                                implicitWidth: page.large ? 24 : 19
                                implicitHeight: implicitWidth
                                highlighted: Qt.colorEqual(modelData, VehicleSettings.ambientColor)
                                onClicked: VehicleSettings.ambientColor = modelData
                                background: Rectangle {
                                    radius: 5
                                    color: "transparent"
                                    border.width: 2
                                    border.color: swatch.highlighted || swatch.visualFocus ? swatch.modelData : "transparent"
                                    Rectangle {
                                        anchors.fill: parent
                                        anchors.margins: 3
                                        color: swatch.modelData
                                        radius: 3
                                    }
                                }
                            }
                        }
                    }
                    Level {
                        Accessible.name: "Ambient lighting intensity"
                        value: VehicleSettings.ambientLevel
                        onMoved: VehicleSettings.ambientLevel = value
                    }
                    Item { Layout.fillHeight: true; Layout.maximumHeight: 14 }
                    Reading { name: "Display Brightness"; value: VehicleSettings.brightness + "%" }
                    Level {
                        Accessible.name: "Display brightness"
                        value: VehicleSettings.brightness
                        onMoved: VehicleSettings.brightness = value
                    }
                }
            }

            Panel {
                title: "Service & Maintenance"
                iconSource: "../assets/icons/service.svg"
                Layout.preferredHeight: 164
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 2
                    Reading { name: "Odometer"; value: "14,250 km" }
                    Reading { name: "Next Service"; value: "5,750 km (12 mo)" }
                    Choice {
                        text: "Run Diagnostics"
                        Layout.preferredWidth: page.large ? 154 : 120
                        onClicked: diagnostics.open()
                    }
                    Reading { name: "Software"; value: "v4.2.1 Up to date" }
                }
            }
        }
    }

    Popup {
        id: diagnostics
        anchors.centerIn: Overlay.overlay
        width: 360
        modal: true
        padding: 22
        background: Rectangle { color: Theme.surface; radius: 16; border.color: Theme.border }
        contentItem: ColumnLayout {
            spacing: 14
            Caption { text: "Vehicle diagnostics  ·  Demo"; color: Theme.text; font.bold: true }
            Reading { name: "Drivetrain"; value: "Normal" }
            Reading { name: "Battery pack"; value: "Healthy" }
            Reading { name: "Braking system"; value: "OK" }
            Caption {
                color: Tires.lowPressure ? Theme.warning : Theme.success
                text: Tires.lowPressure ? "Front right tire: " + Tires.frontRight + " psi  ·  Low pressure"
                                        : "All tire pressures normal"
            }
            Choice {
                text: "Close"
                Layout.preferredWidth: 85
                Layout.alignment: Qt.AlignRight
                onClicked: diagnostics.close()
            }
        }
    }
}
