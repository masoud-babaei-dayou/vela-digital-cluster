import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import ".."

Card {
    id: overview
    readonly property bool has3D: GraphicsInfo.api !== GraphicsInfo.Software
    readonly property int selected: panel.selected
    readonly property bool large: width >= 640 && height >= 600
    title: "Vehicle Status"
    iconSource: "../assets/icons/vehicle.svg"
    padding: large ? 18 : 14

    component Action: Button {
        id: action
        implicitHeight: overview.large ? 34 : 28
        horizontalPadding: 9
        font.pixelSize: overview.large ? 15 : 12
        contentItem: Text {
            text: action.text
            font: action.font
            color: action.checked ? Theme.primary : Theme.textSecondary
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
        }
        background: Rectangle {
            radius: 7
            border.color: action.checked || action.visualFocus ? Theme.primary : Theme.border
            color: action.down || action.hovered || action.checked ? Theme.pressedBackground : Theme.surface
        }
    }

    Row {
        anchors.right: parent.right
        y: overview.large ? -34 : -29
        spacing: 8
        visible: overview.has3D
        Action {
            objectName: "resetView"
            text: "Reset view"
            onClicked: panel.reset()
        }
        Action {
            objectName: "xrayButton"
            text: "X-ray"
            checkable: true
            checked: panel.car && panel.car.xray
            onToggled: panel.car.xray = checked
        }
    }

    Button {
        id: pressure
        objectName: "simulatePressure"
        width: parent.width
        height: overview.large ? 31 : 25
        padding: 0
        text: Tires.lowPressure ? "Low tire pressure  •  Front right  ·  Clear warning"
                                : "All Systems Nominal  •  Ready to Drive"
        Accessible.name: Tires.lowPressure ? "Clear warning" : "Simulate low tire pressure"
        ToolTip.visible: hovered
        ToolTip.delay: 450
        ToolTip.text: "Demo  ·  " + Accessible.name
        onClicked: Tires.lowPressure = !Tires.lowPressure
        background: Item {}
        contentItem: Text {
            text: pressure.text
            font.pixelSize: overview.large ? 18 : 14
            font.underline: pressure.hovered || pressure.visualFocus
            color: Tires.lowPressure ? Theme.warning : Theme.textSecondary
            verticalAlignment: Text.AlignVCenter
        }
    }

    Item {
        id: panel
        anchors.top: pressure.bottom
        anchors.bottom: metrics.top
        width: parent.width
        clip: true
        property int selected: -1
        readonly property CarView car: viewport.item
        readonly property bool has3D: overview.has3D
        readonly property bool compact: !overview.large
        Rectangle {
            anchors.fill: parent
            opacity: VehicleSettings.ambientLevel / 100
            gradient: Gradient {
                GradientStop { position: 0; color: "transparent" }
                GradientStop {
                    position: 0.58
                    readonly property color light: VehicleSettings.ambientColor
                    color: Qt.rgba(light.r, light.g, light.b, 0.2)
                }
                GradientStop { position: 1; color: "transparent" }
            }
        }
        readonly property var wheels: [
            {name: "Front left",  pin: Qt.vector3d( 39, -14,  64), yaw:  66},
            {name: "Front right", pin: Qt.vector3d(-39, -14,  64), yaw: -66},
            {name: "Rear left",   pin: Qt.vector3d( 40, -14, -55), yaw:  114},
            {name: "Rear right",  pin: Qt.vector3d(-40, -14, -55), yaw: -114}
        ]
        readonly property var pressures: [Tires.frontLeft, Tires.frontRight, Tires.rearLeft, Tires.rearRight]

        function focusWheel(index) {
            selected = index
            car.setView(wheels[index].yaw, -18)
        }
        function reset() {
            selected = -1
            car.resetView()
        }
        function positionLabels() {
            if (!car || !car.ready) return
            for (let i = 0; i < labels.count; i++) {
                const hub = car.mapFrom3DScene(wheels[i].pin)
                labels.itemAt(i).hub = Qt.point(hub.x, hub.y + viewport.y)
            }
        }

        Loader {
            id: viewport
            active: panel.has3D
            anchors.centerIn: parent
            anchors.verticalCenterOffset: overview.large ? -34 : -20
            width: panel.width
            height: Math.min(panel.height, panel.width / 1.6)
            onLoaded: Qt.callLater(panel.positionLabels)
            onYChanged: Qt.callLater(panel.positionLabels)
            sourceComponent: CarView {
                wheels: panel.wheels
                focusedWheel: panel.selected
                onWheelPicked: index => panel.focusWheel(index)
                onManipulated: panel.selected = -1
                onCameraMoved: Qt.callLater(panel.positionLabels)
                onWidthChanged: Qt.callLater(panel.positionLabels)
                onHeightChanged: Qt.callLater(panel.positionLabels)
                onReadyChanged: if (ready) Qt.callLater(panel.positionLabels)
            }
        }

        Image {
            anchors.fill: viewport
            visible: !panel.has3D
            source: visible ? "../assets/images/bmw-preview.png" : ""
            fillMode: Image.PreserveAspectFit
            mipmap: true
        }

        Repeater {
            id: labels
            model: panel.wheels.length
            delegate: TireLabel {
                required property int index
                property point hub: Qt.point(-100, -100)
                visible: !panel.has3D || (panel.car && panel.car.ready)
                enabled: panel.has3D
                // The static preview has no camera, so use fixed readings beside it.
                center: panel.has3D ? hub : Qt.point(index < 2 ? panel.width - 55 : 55,
                                                   panel.height / 2 + (index % 2 ? 22 : -22))
                compact: panel.compact
                wheelName: panel.wheels[index].name
                pressure: panel.pressures[index]
                low: Tires.lowPressure && index === 1
                selected: panel.selected === index
                onClicked: panel.focusWheel(index)
            }
        }

        Text {
            anchors.centerIn: parent
            visible: panel.has3D && (!panel.car || !panel.car.ready)
            text: (panel.car && panel.car.problem) || "Loading BMW…"
            color: Theme.text
        }
    }

    component Metric: Column {
        required property string name
        required property string reading
        spacing: 4
        Text { text: parent.name; color: Theme.textSecondary; font.pixelSize: overview.large ? 17 : 12 }
        Text { text: parent.reading; color: Theme.text; font.pixelSize: overview.large ? 21 : 16; font.weight: Font.DemiBold }
    }
    component Divider: Rectangle {
        Layout.fillHeight: true
        Layout.preferredWidth: 1
        color: Theme.border
    }
    RowLayout {
        id: metrics
        width: parent.width
        anchors.bottom: rule.top
        anchors.bottomMargin: overview.large ? 20 : 14
        Metric { name: "Battery Temp"; reading: "32°C" }
        Divider {}
        Metric { name: "Motor Temp"; reading: "45°C" }
        Divider {}
        Metric { name: "Brake Pad Wear"; reading: "92% Good" }
        Divider {}
        Metric { name: "Suspension"; reading: VehicleSettings.mode === "Sport" ? "Sport" : "Comfort" }
    }
    Rectangle {
        id: rule
        anchors.bottom: health.top
        anchors.bottomMargin: overview.large ? 18 : 12
        width: parent.width
        height: 1
        color: Theme.border
    }
    component Health: Row {
        required property string name
        required property string result
        spacing: 5
        Rectangle {
            width: overview.large ? 18 : 14
            height: width
            radius: 10
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.success
            Text {
                anchors.centerIn: parent
                text: "✓"
                font.pixelSize: overview.large ? 14 : 11
                font.bold: true
                color: Theme.background
            }
        }
        Text {
            text: parent.name + ": <font color='" + Theme.text + "'>" + parent.result + "</font>"
            color: Theme.textSecondary
            font.pixelSize: overview.large ? 16 : 12
        }
    }
    RowLayout {
        id: health
        width: parent.width
        anchors.bottom: parent.bottom
        Health { name: "Drivetrain"; result: "Normal" }
        Health { name: "Battery Pack"; result: "Healthy" }
        Health { name: "Braking System"; result: "OK" }
    }
}
