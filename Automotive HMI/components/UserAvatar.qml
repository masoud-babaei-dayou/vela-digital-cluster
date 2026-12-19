import QtQuick
import ".."

Image {
    id: avatar

    property bool online: true

    source: "../assets/images/avatar.svg"
    width: 80
    height: width
    mipmap: true

    Accessible.role: Accessible.Graphic
    Accessible.name: online ? qsTr("Profile, online") : qsTr("Profile, offline")

    Rectangle {
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        width: 22
        height: width
        radius: width / 2
        transformOrigin: Item.BottomRight
        scale: avatar.width / 80
        color: avatar.online ? Theme.success : Theme.textSecondary
        border.color: Theme.sideBarBackground
        border.width: 3
    }
}
