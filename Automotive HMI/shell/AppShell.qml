import QtQuick
import QtQuick.Layouts
import ".."
import "../pages"

Item {
    id: root

    property string currentPage: "home"
    property var destination: null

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
                searching: ["navigation", "media", "phone", "settings"].includes(root.currentPage)
                wifiLevel: settings.wifi ? 3 : 0
                Layout.preferredHeight: 104
                Layout.fillWidth: true
            }

            Item {
                id: pageContainer
                Layout.fillWidth: true
                Layout.fillHeight: true

                SettingsPage {
                    id: settings
                    anchors.fill: parent
                    visible: root.currentPage === "settings"
                    titleArea: statusBar.centerArea
                }

                PhonePage {
                    anchors.fill: parent
                    visible: root.currentPage === "phone"
                    tabArea: statusBar.centerArea
                }

                HomePage {
                    objectName: "homePage"
                    destination: root.destination
                    anchors.fill: parent
                    visible: root.currentPage === "home"
                    onNavigationRequested: root.currentPage = "navigation"
                    onVehicleRequested: root.currentPage = "vehicle"
                    onMediaRequested: root.currentPage = "media"
                }

                Loader {
                    anchors.fill: parent
                    active: root.currentPage === "media"
                    sourceComponent: MediaPage { tabArea: statusBar.centerArea }
                }

                Loader {
                    anchors.fill: parent
                    active: root.currentPage === "navigation"
                    sourceComponent: NavigationPage {
                        searchArea: statusBar.centerArea
                        destination: root.destination
                        onPlaceSelected: place => root.destination = place
                    }
                }

                Loader {
                    anchors.fill: parent
                    active: root.currentPage === "vehicle"
                    sourceComponent: VehiclePage {}
                }
                Loader {
                    anchors.fill: parent
                    active: root.currentPage === "climate"
                    sourceComponent: ClimatePage {}
                }
            }
            ClimateBar{
                Layout.preferredHeight: 104
                Layout.fillWidth: true
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: Math.max(0, 75 - VehicleSettings.brightness) / 140
    }
}
