import QtQuick
import QtQuick.Layouts
import ".."
import "../pages"

Item {
    id: root

    property string currentPage: "home"

    RowLayout{

        anchors.fill: parent
        spacing: 0

        SideBar {
            id: sideBar
            objectName: "sideBar"
            currentPage: root.currentPage
            onPageRequested: function(pageId) {
                root.currentPage = pageId
            }

            Layout.fillHeight: true
            Rectangle{
                id:rightborder
                width: Theme.borderWidth
                height: parent.height
                color: Theme.border
                anchors.right:  parent.right

            }
        }

        ColumnLayout{

            spacing: 0
            Layout.fillWidth: true
            Layout.fillHeight: true

            StatusBar{
                id: statusBar
                Layout.preferredHeight: 104
                Layout.fillWidth: true
            }

            Item {
                id: pageContainer
                Layout.fillWidth: true
                Layout.fillHeight: true

                HomePage {
                    objectName: "homePage"
                    anchors.fill: parent
                    visible: root.currentPage === "home"
                    onNavigationRequested: root.currentPage = "navigation"
                    onVehicleRequested: root.currentPage = "vehicle"
                }

                Loader {
                    anchors.fill: parent
                    active: root.currentPage === "navigation"
                    sourceComponent: NavigationPage {}
                }

                Loader {
                    anchors.fill: parent
                    active: root.currentPage === "vehicle"
                    sourceComponent: VehiclePage {}
                }
            }
            ClimateBar{
                Layout.preferredHeight: 104
                Layout.fillWidth: true
            }

        }

    }
}
