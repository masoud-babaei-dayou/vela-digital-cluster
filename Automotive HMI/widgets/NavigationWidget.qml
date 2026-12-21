import QtQuick
import QtLocation
import QtPositioning
import QtQuick.Controls.impl
import "../components"
import ".."

Card {
    id: card
    signal openRequested()

    // Home shows a fixed preview. Navigation supplies its interactive camera.
    property Map camera: null
    readonly property alias vehiclePosition: route.vehiclePosition
    readonly property geoCoordinate overviewCenter: {
        if (height < 210) return QtPositioning.coordinate(50.1061, 8.678)
        if (height < 400 || width > height + 360) return QtPositioning.coordinate(50.1067, 8.678)
        return QtPositioning.coordinate(50.108, 8.678)
    }

    // Pick a zoom level that fills the card with the Frankfurt map.
    readonly property real overviewZoom: {
        const size = Math.max(width, height)
        if (size <= 300) return 15
        if (size <= 440) return 15.5
        if (size <= 620) return 16
        if (size <= 880) return 16.5
        if (size <= 1250) return 17
        if (size <= 1800) return 17.5
        if (size <= 2500) return 18
        return 19
    }

    // The 1280 px SVG covers only this part of Frankfurt at zoom 17.
    readonly property geoRectangle artworkBounds: QtPositioning.rectangle(
        QtPositioning.coordinate(50.1124035, 8.6711335),
        QtPositioning.coordinate(50.1035961, 8.6848665))
    readonly property bool showArtwork: {
        if (!camera)
            return true
        const bounds = camera.visibleRegion.boundingGeoRectangle()
        return artworkBounds.contains(bounds.topLeft) && artworkBounds.contains(bounds.bottomRight)
    }

    padding: 0
    clip: true
    color: showArtwork ? Theme.mapLand : "transparent"

    Map {
        objectName: card.camera ? "routeOverlay" : "previewMap"
        anchors.fill: parent
        clip: true
        color: "transparent"
        plugin: Plugin { name: "itemsoverlay" }
        center: card.camera ? card.camera.center : card.overviewCenter
        zoomLevel: card.camera ? card.camera.zoomLevel : card.overviewZoom
        bearing: card.camera ? card.camera.bearing : 0
        tilt: card.camera ? card.camera.tilt : 0
        anchors.bottomMargin: !card.camera && card.height < 210 ? 26 : 0

        // Local OpenStreetMap street layer in Web Mercator at zoom 17.
        MapQuickItem {
            visible: card.showArtwork
            coordinate: QtPositioning.coordinate(50.108, 8.678)
            zoomLevel: 17
            anchorPoint: Qt.point(640, 640)
            sourceItem: Image {
                source: "../assets/images/frankfurt.svg"
                width: 1280
                height: 1280
                sourceSize: card.camera ? Qt.size(2560, 2560) : Qt.size(1280, 1280)
                mipmap: true
            }
        }

        DemoRoute {
            id: route
            compact: card.height < 220 || card.width <= 400
            bearing: card.camera ? card.camera.bearing : 0
        }

        MapQuickItem {
            coordinate: QtPositioning.coordinate(50.1071, 8.6793)
            sourceItem: Text {
                text: "M A I N"
                color: "#7DABB9"
                font.pixelSize: card.width > 600 ? 16 : 12
                rotation: -22
                visible: card.showArtwork && card.height > 300
            }
        }

        MapQuickItem {
            coordinate: QtPositioning.coordinate(50.10862, 8.6781)
            sourceItem: Text {
                text: "Mainkai"
                color: "#C2D3E5"
                font.pixelSize: card.width > 600 ? 17 : 12
                rotation: -22
                visible: card.showArtwork && card.height > 300
            }
        }
    }

    // Cover the square map corners without a shader.
    Rectangle {
        anchors.fill: parent
        anchors.margins: -card.radius
        radius: 40
        color: "transparent"
        border.width: card.radius
        border.color: Theme.background
    }

    Rectangle {
        anchors.fill: parent
        radius: card.radius
        color: "transparent"
        border.width: Theme.borderWidth
        border.color: Theme.border
    }

    Rectangle {
        anchors.margins: card.width > 400 ? 18 : 8
        anchors.left: parent.left
        anchors.top: parent.top
        width: directions.width + 28
        height: directions.height + 24
        color: Theme.sideBarBackground
        border.color: Theme.border
        radius: 14

        Column {
            id: directions
            anchors.centerIn: parent
            spacing: 8
            Text {
                text: "Frankfurt am Main"
                color: Theme.textSecondary
                font.pixelSize: card.width > 400 ? 16 : 12
            }
            Row {
                visible: card.height > 215 && card.width > 300
                spacing: 8
                IconImage {
                    source: "../assets/icons/fluent/arrow_turn_right_24_filled.svg"
                    color: Theme.primary
                    sourceSize: Qt.size(24, 24)
                }
                Text {
                    text: "Untermainkai  ·  200 m"
                    color: Theme.text
                    font.pixelSize: card.width > 600 ? 22 : 16
                    font.weight: Font.DemiBold
                }
            }
        }
    }

    MouseArea {
        enabled: !card.camera
        anchors.fill: parent
        anchors.bottomMargin: 26
        cursorShape: Qt.PointingHandCursor
        onClicked: card.openRequested()
    }

    Text {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 14
        anchors.bottomMargin: 7
        text: "<a href='https://www.openstreetmap.org/copyright'>© OpenStreetMap contributors</a>"
        linkColor: card.showArtwork ? "#E2ECF8" : Theme.text
        font.pixelSize: 11
        onLinkActivated: link => Qt.openUrlExternally(link)
    }
}
