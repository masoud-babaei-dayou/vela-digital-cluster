import QtQuick
import QtLocation
import QtPositioning
import ".."

// One sample trip for both the Home preview and the interactive map.
MapItemGroup {
    id: root

    property bool compact: false
    property bool showPath: true
    property real bearing: 0
    readonly property geoCoordinate vehiclePosition: route.path[0]

    MapPolyline {
        visible: root.showPath
        path: route.path
        z: 1
        line.width: root.compact ? 9 : 18
        line.color: "#2055CFFF"
    }

    MapPolyline {
        visible: root.showPath
        path: route.path
        z: 2
        line.width: root.compact ? 5 : 10
        line.color: "#167CB8"
    }

    MapPolyline {
        id: route
        visible: root.showPath
        z: 3
        line.width: root.compact ? 3 : 6
        line.color: Theme.darkMode ? "#65E4FF" : "#0073DA"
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
        z: 4
        coordinate: root.vehiclePosition
        anchorPoint: Qt.point(marker.radius, marker.radius)
        sourceItem: Rectangle {
            id: marker
            width: root.compact ? 30 : 48
            height: width
            radius: root.compact ? 15 : 24
            color: "#4055CFFF"
            Image {
                anchors.centerIn: parent
                source: "../assets/icons/navigation-marker.svg"
                sourceSize: Qt.size(78, 90)
                width: root.compact ? 16 : 26
                height: root.compact ? 18 : 30
                rotation: route.path[0].azimuthTo(route.path[1]) - root.bearing
            }
        }
    }

    MapQuickItem {
        z: 4
        visible: root.showPath
        coordinate: route.path[route.path.length - 1]
        anchorPoint: Qt.point(9, 9)
        sourceItem: Rectangle {
            width: 18
            height: 18
            radius: 9
            color: "#123C65"
            border.width: 4
            border.color: "white"
        }
    }
}
