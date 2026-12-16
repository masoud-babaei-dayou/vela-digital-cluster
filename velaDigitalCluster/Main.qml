import QtQuick
import QtQuick.Layouts
import "qml"

Window {
    id: window

    width: 1280
    height: 720
    minimumWidth: 640
    minimumHeight: 360
    visible: true
    title: "VELA"
    color: Theme.background

    Item {
        id: dashboard

        width: 1600
        height: 900

        anchors.centerIn: parent

        scale: Math.min(window.width / width,
                        window.height / height)

        transformOrigin: Item.Center

        ClusterPage{
            anchors.fill: parent
        }

    }
}