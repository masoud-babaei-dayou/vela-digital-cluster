import QtQuick
import QtQuick.Controls.Basic
import QtLocation
import "../components"
import "../widgets"
import ".."

Rectangle {
    id: page
    objectName: "navigationPage"
    color: Theme.background
    clip: true

    readonly property bool compact: height < 260
    readonly property int inset: compact ? 8 : 18
    required property Item searchArea
    property var destination: null
    signal placeSelected(var place)

    function showDestination() {
        view.map.center = destination ? destination.coordinate : navigation.overviewCenter
        view.map.zoomLevel = destination ? destination.zoom : navigation.overviewZoom
    }

    DestinationSearch {
        id: search
        parent: page.searchArea
        width: Math.min(560, parent.width - 16)
        anchors.verticalCenter: parent.verticalCenter
        x: Math.max(8, (page.width - width) / 2 - parent.x)
        center: view.map.center
        onChosen: place => {
            page.placeSelected(place)
            page.showDestination()
        }
    }

    MapView {
        id: view
        anchors.fill: parent
        clip: true

        map.objectName: "streetMap"
        map.color: "transparent"
        map.copyrightsVisible: false
        map.center: page.destination ? page.destination.coordinate : navigation.overviewCenter
        map.zoomLevel: page.destination ? page.destination.zoom : navigation.overviewZoom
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
        layer.enabled: Theme.darkMode && !software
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
        destination: page.destination
        onDestinationRequested: page.showDestination()
        onDestinationCleared: {
            page.placeSelected(null)
            page.showDestination()
        }
    }

    Row {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: page.inset
        spacing: page.width >= 950 ? 12 : 6
        Repeater {
            model: [
                { name: "Charging", tag: "charging_station", icon: "fluent/flash_24_regular", tint: Theme.success },
                { name: "Coffee", tag: "cafe", icon: "coffee", tint: Theme.textSecondary },
                { name: "Parking", tag: "parking", icon: "parking", tint: Theme.primary },
                { name: "Food", tag: "restaurant", icon: "food", tint: Theme.warning }
            ]
            Button {
                id: category
                required property var modelData
                objectName: "search-" + modelData.tag
                text: modelData.name
                display: page.width < 880 ? AbstractButton.IconOnly : AbstractButton.TextBesideIcon
                icon.source: "../assets/icons/" + modelData.icon + ".svg"
                icon.color: modelData.tint
                icon.width: 21
                icon.height: 21
                spacing: 8
                height: page.compact ? 36 : 44
                horizontalPadding: page.width < 880 ? 10 : 14
                font.pixelSize: 16
                font.weight: Font.Medium
                palette.buttonText: Theme.text
                ToolTip.visible: hovered && display === AbstractButton.IconOnly
                ToolTip.text: text
                background: Rectangle {
                    color: category.down || category.hovered ? Theme.pressedBackground : Theme.surface
                    radius: 12
                    border.color: category.visualFocus ? Theme.primary : Theme.border
                    border.width: 2
                }
                onClicked: search.nearby(text, modelData.tag)
            }
        }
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

    Grid {
        columns: page.height < 200 ? 3 : 1
        anchors.right: parent.right
        anchors.rightMargin: page.inset
        y: Math.max(page.compact ? 49 : 70, (page.height - height) / 2)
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
