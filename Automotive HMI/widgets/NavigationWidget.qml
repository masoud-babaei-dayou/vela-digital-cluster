import QtQuick
import QtLocation
import QtPositioning
import QtQuick.Controls.impl
import "../components"
import ".."

Card {
    id: card
    padding: 0
    clip: true

    Map {
        id: map
        anchors.fill: parent
        clip: true
        color: "#152437"
        plugin: Plugin { name: "itemsoverlay" }
        center: QtPositioning.coordinate(width > height * 1.4 ? 50.1067 : 50.108, 8.678)
        zoomLevel: 17 + Math.log2(Math.max(0.1, width / 1280, height / 1280,
                                          Math.min(height / 900, width / 840)))
        anchors.bottomMargin: card.height < 210 ? 26 : 0

        // Local OpenStreetMap street layer in Web Mercator at zoom 17.
        MapQuickItem {
            coordinate: QtPositioning.coordinate(50.108, 8.678)
            zoomLevel: 17
            anchorPoint: Qt.point(640, 640)
            sourceItem: Image { source: "../assets/images/frankfurt.svg" }
        }

        MapPolyline {
            path: route.path
            z: 1
            line.width: card.width > 400 ? 18 : 9
            line.color: "#2055CFFF"
        }

        MapPolyline {
            path: route.path
            z: 2
            line.width: card.width > 400 ? 10 : 5
            line.color: "#167CB8"
        }

        MapPolyline {
            id: route
            z: 3
            line.width: card.width > 400 ? 6 : 3
            line.color: "#65E4FF"
            smooth: true
            path: [
                QtPositioning.coordinate(50.10597, 8.67725),
                QtPositioning.coordinate(50.10688, 8.67636),
                QtPositioning.coordinate(50.10738, 8.67587),
                // Quadratic turn onto Untermainkai, sampled around (50.10756, 8.67580).
                QtPositioning.coordinate(50.1074154, 8.6758614),
                QtPositioning.coordinate(50.1074496, 8.6758635),
                QtPositioning.coordinate(50.1074826, 8.6758763),
                QtPositioning.coordinate(50.1075144, 8.6758999),
                QtPositioning.coordinate(50.1075450, 8.6759343),
                QtPositioning.coordinate(50.1075744, 8.6759793),
                QtPositioning.coordinate(50.1076026, 8.6760351),
                QtPositioning.coordinate(50.1076296, 8.6761017),
                QtPositioning.coordinate(50.1076554, 8.6761790),
                QtPositioning.coordinate(50.1076800, 8.6762670),
                QtPositioning.coordinate(50.10775, 8.67654),
                QtPositioning.coordinate(50.10810, 8.67790),
                QtPositioning.coordinate(50.10878, 8.68058),
                QtPositioning.coordinate(50.10909, 8.68223),
                QtPositioning.coordinate(50.10953, 8.68625)
            ]
        }

        MapQuickItem {
            coordinate: QtPositioning.coordinate(50.1071, 8.6793)
            sourceItem: Text {
                text: "M A I N"
                color: "#7DABB9"
                font.pixelSize: card.width > 600 ? 16 : 12
                rotation: -22
                visible: card.height > 300
            }
        }

        MapQuickItem {
            coordinate: QtPositioning.coordinate(50.10862, 8.6781)
            sourceItem: Text {
                text: "Mainkai"
                color: "#C2D3E5"
                font.pixelSize: card.width > 600 ? 17 : 12
                rotation: -22
                visible: card.height > 300
            }
        }

        MapQuickItem {
            z: 4
            coordinate: route.path[0]
            anchorPoint: Qt.point(marker.width / 2, marker.height / 2)
            sourceItem: Rectangle {
                id: marker
                width: card.height < 220 ? 30 : 48
                height: width
                radius: width / 2
                color: "#4055CFFF"
                Image {
                    anchors.centerIn: parent
                    source: "../assets/icons/navigation-marker.svg"
                    sourceSize: Qt.size(78, 90)
                    width: card.height < 220 ? 16 : 26
                    height: width * 30 / 26
                    rotation: route.path[0].azimuthTo(route.path[1]) - map.bearing
                }
            }
        }
    }

    // Cover the square map corners without a shader.
    Rectangle {
        anchors.fill: parent
        anchors.margins: -card.radius
        radius: card.radius * 2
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
        color: "#ED172434"
        border.color: "#506377"
        radius: 14

        Column {
            id: directions
            anchors.centerIn: parent
            spacing: 8
            Text {
                text: "Frankfurt am Main"
                color: "#BCCAD8"
                font.pixelSize: card.width > 400 ? 16 : 12
            }
            Row {
                visible: card.height > 215 && card.width > 300
                spacing: 8
                IconImage {
                    source: "../assets/icons/fluent/arrow_turn_right_24_filled.svg"
                    color: "white"
                    sourceSize: Qt.size(24, 24)
                }
                Text {
                    text: "Untermainkai  ·  200 m"
                    color: "white"
                    font.pixelSize: card.width > 600 ? 22 : 16
                    font.weight: Font.DemiBold
                }
            }
        }
    }

    Text {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 14
        anchors.bottomMargin: 7
        text: "<a href='https://www.openstreetmap.org/copyright'>© OpenStreetMap contributors</a>"
        linkColor: "#E2ECF8"
        font.pixelSize: 11
        onLinkActivated: link => Qt.openUrlExternally(link)
    }
}
