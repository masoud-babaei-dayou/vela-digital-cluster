import QtQuick
import QtQuick.Layouts
import ".."
import "../components"

Rectangle {
    id: root

    property alias profileSource: avatar.source
    property alias online: avatar.online
    required property string currentPage
    property int batteryLevel: VehicleSettings.charge
    property int remainingRange: 465

    readonly property bool compact: height < 440
    readonly property int charge: Math.max(0, Math.min(100, batteryLevel))

    signal pageRequested(string pageId)

    function scaled(size, minimum = 0) {
        const ratio = Math.min(1, height / 1080)
        return Math.max(minimum, Math.round(size * ratio))
    }

    implicitWidth: scaled(160, 96)
    color: Theme.sideBarBackground

    ListModel {
        id: navigationModel

        ListElement { pageId: "home"; label: "Home" }
        ListElement { pageId: "navigation"; label: "Navigation" }
        ListElement { pageId: "media"; label: "Media" }
        ListElement { pageId: "vehicle"; label: "Vehicle" }
        ListElement { pageId: "climate"; label: "Climate" }
        ListElement { pageId: "phone"; label: "Phone" }
        ListElement { pageId: "settings"; label: "Settings" }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.compact ? 48 : root.scaled(200)

            UserAvatar {
                id: avatar
                anchors.centerIn: parent
                width: root.scaled(80, 40)
            }
        }

        ColumnLayout {
            objectName: "navigationMenu"
            Layout.fillWidth: true
            spacing: root.compact ? 0 : root.scaled(16)

            Repeater {
                model: navigationModel

                delegate: SideBarButton {
                    required property string pageId

                    objectName: "nav-" + pageId
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.scaled(implicitHeight, 36)

                    iconSource: "../assets/icons/" + pageId + ".svg"
                    icon.width: root.scaled(40, 24)
                    icon.height: root.scaled(40, 24)
                    active: root.currentPage === pageId
                    onClicked: root.pageRequested(pageId)
                }
            }
        }

        Item { Layout.fillHeight: true }

        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: root.scaled(112, 64)
            implicitHeight: Theme.borderWidth
            color: Theme.separator
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.scaled(128, 52)

            Column {
                anchors.centerIn: parent
                spacing: root.scaled(12)

                Item {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: root.scaled(48, 32)
                    height: width / 2

                    Rectangle {
                        id: batteryBody
                        width: parent.width - 5
                        height: parent.height
                        radius: 5
                        color: "transparent"
                        border.width: Theme.borderWidth
                        border.color: Theme.textSecondary

                        Rectangle {
                            readonly property int inset: 4
                            x: inset
                            y: inset
                            width: (batteryBody.width - 2 * inset) * root.charge / 100
                            height: batteryBody.height - 2 * inset
                            radius: 2
                            color: Theme.success
                        }
                    }

                    Rectangle {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: 3
                        height: root.scaled(10, 6)
                        radius: 1
                        color: Theme.textSecondary
                    }
                }

                Text {
                    text: root.charge + "% • " + root.remainingRange + " km"
                    font.family: Theme.fontFamily
                    font.pixelSize: root.scaled(18, 12)
                    color: Theme.textSecondary
                }
            }
        }
    }
}
