import QtQuick
import QtQuick3D
import QtQuick3D.AssetUtils
import QtQuick3D.Helpers

import ".."
View3D {
    id: view
    objectName: "carView"
    property bool xray: true
    required property var wheels
    readonly property bool ready: asset.status === RuntimeLoader.Success
    readonly property string problem: asset.status === RuntimeLoader.Error ? asset.errorString : ""
    property real yaw: 57
    property real pitch: -26
    property real zoom: 1
    property int focusedWheel: -1

    Repeater3D {
        model: view.wheels.length
        delegate: Model {
            id: ring
            required property int index
            position: view.wheels[index].pin
            visible: view.xray
            eulerRotation.z: 90
            geometry: TorusGeometry {
                radius: 15.6
                tubeRadius: 0.52
                rings: 72
                segments: 12
            }
            materials: PrincipledMaterial {
                lighting: PrincipledMaterial.NoLighting
                baseColor: Tires.lowPressure && ring.index === 1 ? "#FFB643" : "#54C9FF"
            }
        }
    }
    signal manipulated()
    signal wheelPicked(int index)
    signal cameraMoved()
    property real shellOpacity: xray ? 0.36 : 1
    Behavior on shellOpacity { NumberAnimation { duration: 350 } }

    // The M4 asset separates its 27 body meshes from the three wheel meshes.
    function prepare(node) {
        if (node.children.length === 27) {
            // Painted panels, body, windows and livery in BMW.glb mesh order.
            const exterior = [2, 3, 19, 21, 24]
            for (const index of exterior)
                node.children[index].opacity = Qt.binding(() => view.shellOpacity)
            return
        }
        if (node.children.length === 3) {
            for (const wheelPart of node.children) wheelPart.pickable = true
            return
        }
        for (const child of node.children) prepare(child)
    }
    onReadyChanged: if (ready) Qt.callLater(() => prepare(asset))

    function setView(angle: real, elevation: real) {
        motion.stop()
        turn.to = angle
        tilt.to = elevation
        motion.start()
    }
    function resetView() { setView(57, -26) }

    ParallelAnimation {
        id: motion
        RotationAnimation { direction: RotationAnimation.Shortest; id: turn; target: view; property: "yaw"; duration: 540; easing.type: Easing.InOutCubic }
        NumberAnimation { id: tilt; target: view; property: "pitch"; duration: 540; easing.type: Easing.InOutCubic }
        NumberAnimation { target: view; property: "zoom"; to: view.focusedWheel < 0 ? 1 : 1.18; duration: 360; easing.type: Easing.InOutQuad }
    }

    environment: SceneEnvironment {
        backgroundMode: SceneEnvironment.Transparent
        antialiasingMode: SceneEnvironment.MSAA
        antialiasingQuality: SceneEnvironment.High
        lightProbe: Texture { source: "../assets/models/studio.hdr" }
        probeExposure: 0.82
        tonemapMode: SceneEnvironment.TonemapModeAces
    }

    camera: lens
    Node {
        eulerRotation.y: view.yaw
        Node {
            eulerRotation.x: view.pitch
            PerspectiveCamera {
                id: lens
                onSceneTransformChanged: view.cameraMoved()
                fieldOfView: 30
                clipNear: 1
                clipFar: 1000
                z: 310 / view.zoom
            }
        }
    }
    DirectionalLight {
        eulerRotation: Qt.vector3d(-44, -30, 0)
        brightness: 0.62
        color: "#fffaf5"
    }
    DirectionalLight {
        eulerRotation: Qt.vector3d(-21, 136, 0)
        brightness: 0.54
        color: "#b1d6ff"
    }

    // The wheel positions and shadow use the same scale as the supplied M4.
    Node {
        scale: Qt.vector3d(10.1, 10.1, 10.1)
        RuntimeLoader {
            id: asset
            position: Qt.vector3d(0.674, -2.94, 0.652)
            source: Qt.resolvedUrl("../assets/models/BMW.glb")
        }
    }

    Model {
        visible: view.ready
        source: "#Rectangle"
        y: -29.75
        eulerRotation.x: -90
        scale: Qt.vector3d(1.48, 2.9, 1)
        materials: PrincipledMaterial {
            lighting: PrincipledMaterial.NoLighting
            alphaMode: PrincipledMaterial.Blend
            baseColorMap: Texture { source: "../assets/models/shadow.png" }
        }
    }

    MouseArea {
        anchors.fill: parent
        property point previous
        property bool dragged
        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        onPressed: mouse => {
            motion.stop()
            dragged = false
            previous = Qt.point(mouse.x, mouse.y)
        }
        onPositionChanged: mouse => {
            if (!pressed) return
            dragged = true
            view.manipulated()
            view.yaw -= (mouse.x - previous.x) * 0.4
            view.pitch = Math.max(-82, Math.min(-1, view.pitch - (mouse.y - previous.y) * 0.32))
            previous = Qt.point(mouse.x, mouse.y)
        }
        onWheel: wheel => {
            motion.stop()
            view.zoom = Math.max(0.7, Math.min(1.2, view.zoom + (wheel.angleDelta.y > 0 ? 0.1 : -0.1)))
        }
        onClicked: mouse => {
            if (dragged) return
            const hit = view.pick(mouse.x, mouse.y)
            if (!hit.objectHit) return
            const point = hit.scenePosition
            if (point.z > 0) view.wheelPicked(point.x > 0 ? 0 : 1)
            else view.wheelPicked(point.x > 0 ? 2 : 3)
        }
        onDoubleClicked: { view.manipulated(); view.resetView() }
    }
}

