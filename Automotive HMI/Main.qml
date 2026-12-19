import QtQuick
import "shell"
Window {
    id: window

    width: 1280
    height: 720
    minimumWidth: 640
    minimumHeight: 360
    visible: true
    title: "Vela"
    color: Theme.background

    AppShell {
        id: dashboard

        objectName: "dashboard"
        anchors.fill: parent
    }
}
