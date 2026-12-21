import QtQuick
import QtQuick.Controls.Basic
import QtLocation
import "../widgets"
import ".."

Rectangle {
    id: page
    objectName: "navigationPage"
    color: Theme.background
    clip: true

    readonly property bool compact: height < 260
    readonly property int inset: compact ? 8 : 18

    MapView {
        id: view
        anchors.fill: parent
        clip: true

        map.objectName: "streetMap"
        map.color: "transparent"
        map.copyrightsVisible: false
        map.center: navigation.overviewCenter
        map.zoomLevel: navigation.overviewZoom
        map.plugin: Plugin {
            name: "osm"
            PluginParameter { name: "osm.useragent"; value: "Vela-Automotive-HMI/1.0" }
            PluginParameter { name: "osm.mapping.providersrepository.disabled"; value: true }
            PluginParameter { name: "osm.mapping.prefetching_style"; value: "NoPrefetching" }
            PluginParameter { name: "osm.mapping.custom.host"; value: "https://tile.openstreetmap.org/" }
        }

        // The software renderer has no shader support. Dim only the street layer.
        readonly property bool software: GraphicsInfo.api === GraphicsInfo.Software
        opacity: Theme.darkMode && software ? 0.26 : 1
        layer.enabled: !navigation.showArtwork && Theme.darkMode && !software
        layer.effect: ShaderEffect {
            property color land: Theme.mapLand
            property color road: Theme.mapRoad
            property color water: Theme.mapWater
            property color park: Theme.mapPark
            property color label: Theme.textSecondary
            fragmentShader: "qrc:/shaders/night-map.frag.qsb"
        }

        Component.onCompleted: {
            // Qt appends the custom tile server to the list of map types.
            const types = map.supportedMapTypes
            if (types.length > 0)
                map.activeMapType = types[types.length - 1]
        }
    }

    NavigationWidget {
        id: navigation
        objectName: "navigationWidget"
        anchors.fill: parent
        camera: view.map
    }

    component MapButton: Button {
        id: control
        implicitWidth: page.compact ? 38 : 52
        implicitHeight: implicitWidth
        padding: 0
        font.pixelSize: 26
        palette.buttonText: Theme.text
        background: Rectangle {
            radius: 12
            color: control.down ? Theme.pressedBackground : Theme.sideBarBackground
            border.color: control.hovered || control.visualFocus ? Theme.primary : Theme.border
        }
    }

    Column {
        anchors.right: parent.right
        anchors.rightMargin: page.inset
        anchors.verticalCenter: parent.verticalCenter
        spacing: page.compact ? 4 : 10

        MapButton {
            objectName: "zoomIn"
            text: "+"
            Accessible.name: qsTr("Zoom in")
            enabled: view.map.zoomLevel < view.map.maximumZoomLevel
            onClicked: view.map.zoomLevel += 1
        }
        MapButton {
            objectName: "zoomOut"
            text: "−"
            Accessible.name: qsTr("Zoom out")
            enabled: view.map.zoomLevel > view.map.minimumZoomLevel
            onClicked: view.map.zoomLevel -= 1
        }
        MapButton {
            objectName: "recenter"
            icon.source: "../assets/icons/fluent/location_arrow_24_filled.svg"
            icon.color: Theme.primary
            Accessible.name: qsTr("Center on vehicle")
            onClicked: {
                view.map.bearing = 0
                view.map.tilt = 0
                view.map.zoomLevel = page.width < 1100 && page.height < 660 ? 17 : 18
                view.map.center = navigation.vehiclePosition
            }
        }
    }
}
