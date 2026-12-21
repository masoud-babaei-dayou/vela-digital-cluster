import QtQuick
import QtQuick.Controls.Basic
import "../components"
import ".."

Rectangle {
    id: panel
    objectName: "vehiclePage"
    clip: true
    property int selected: -1
    readonly property CarView car: viewport.item
    readonly property bool has3D: GraphicsInfo.api !== GraphicsInfo.Software
    readonly property bool compact: height < 350 || width < 900
    readonly property int inset: compact ? 10 : 36
    readonly property var wheels: [
        {name: "Front left",  pin: Qt.vector3d( 39, -14,  64), yaw:  66},
        {name: "Front right", pin: Qt.vector3d(-39, -14,  64), yaw: -66},
        {name: "Rear left",   pin: Qt.vector3d( 40, -14, -55), yaw:  114},
        {name: "Rear right",  pin: Qt.vector3d(-40, -14, -55), yaw: -114}
    ]
    readonly property var pressures: [Tires.frontLeft, Tires.frontRight, Tires.rearLeft, Tires.rearRight]

    gradient: Gradient {
        GradientStop { position: 0; color: Theme.background }
        GradientStop { position: 0.55; color: Theme.darkMode ? "#182A3C" : "#DFEAF4" }
        GradientStop { position: 1; color: Theme.background }
    }

    function focusWheel(index) {
        selected = index
        car.setView(wheels[index].yaw, -18)
    }
    function reset() {
        selected = -1
        car.resetView()
    }
    function positionLabels() {
        if ( !car.ready) return
        for (let i = 0; i < labels.count; i++) {
            const hub = car.mapFrom3DScene(wheels[i].pin)
            labels.itemAt(i).hub = Qt.point(hub.x, hub.y + viewport.y)
        }
    }

    Loader {
        id: viewport
        active: panel.has3D
        anchors.centerIn: parent
        width: panel.width
        height: Math.min(panel.height, panel.width / 2)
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
            center: panel.has3D ? hub : Qt.point(index < 2 ? panel.width - 72 : 72,
                                               panel.height / 2 + (index % 2 ? 22 : -22))
            compact: panel.compact
            wheelName: panel.wheels[index].name
            pressure: panel.pressures[index]
            low: Tires.lowPressure && index === 1
            selected: panel.selected === index
            onClicked: panel.focusWheel(index)
        }
    }

    Column {
        x: panel.inset
        y: panel.compact ? 5 : 22
        spacing: 4
        Text {
            visible: !panel.compact
            text: "BMW M4  /  COMPETITION"
            color: Theme.primary
            font.pixelSize: 12
            font.letterSpacing: 1.6
            font.weight: Font.DemiBold
        }
        Text {
            text: "Tire pressure  ·  psi"
            font.pixelSize: panel.compact ? 17 : 27
            font.weight: Font.DemiBold
            color: Theme.text
        }
    }

    component ActionButton: Button {
        id: action
        height: panel.compact ? 26 : 40
        horizontalPadding: panel.compact ? 10 : 17
        font.pixelSize: panel.compact ? 12 : 15
        contentItem: Text {
            text: action.text
            font: action.font
            color: action.checked ? Theme.primary : Theme.text
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            radius: panel.compact ? 7 : 11
            color: action.down || action.hovered ? Theme.pressedBackground : Theme.sideBarBackground
            border.color: action.checked || action.visualFocus ? Theme.primary : Theme.border
        }
    }

    Row {
        visible: panel.has3D
        anchors.right: parent.right
        anchors.rightMargin: panel.inset
        y: panel.compact ? 3 : 28
        spacing: 10
        ActionButton {
            objectName: "resetView"
            text: "Reset view"
            onClicked: panel.reset()
        }
        ActionButton {
            objectName: "xrayButton"
            text: "X-ray"
            checkable: true
            checked: panel.car && panel.car.xray
            onToggled: panel.car.xray = checked
        }
    }

    Row {
        anchors.left: parent.left
        anchors.leftMargin: panel.inset
        anchors.verticalCenter: simulate.verticalCenter
        spacing: 8
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 9
            height: 9
            radius: 5
            color: Tires.lowPressure ? Theme.warning : Theme.success
        }
        Text {
            text: Tires.lowPressure ? "Low pressure  ·  Front right" : "All tires normal"
            font.pixelSize: panel.compact ? 12 : 15
            color: Tires.lowPressure ? Theme.warning : Theme.success
        }
        Text {
            text: " /  Demo data"
            font.pixelSize: panel.compact ? 12 : 15
            color: Theme.textSecondary
        }
    }

    ActionButton {
        id: simulate
        objectName: "simulatePressure"
        anchors.right: parent.right
        anchors.rightMargin: panel.inset
        anchors.bottom: parent.bottom
        anchors.bottomMargin: panel.compact ? 3 : 15
        text: Tires.lowPressure ? "Clear warning" : "Simulate low pressure"
        onClicked: {
            Tires.lowPressure = !Tires.lowPressure
            panel.selected = -1
        }
    }

    Text {
        anchors.centerIn: parent
        visible: panel.has3D && (!panel.car || !panel.car.ready)
        text: (panel.car && panel.car.problem) || "Loading BMW…"
        color: Theme.text
    }
}
