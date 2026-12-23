import QtQuick
import QtQuick.Layouts
import "../widgets"

Item {
    id: home
    property var destination: null
    signal navigationRequested()
    signal vehicleRequested()
    signal mediaRequested()

    RowLayout {
        id: columns
        anchors.fill: parent
        anchors.margins: spacing
        spacing: parent.height < 300 ? 8 : parent.width < 1300 ? 16 : 24

        NavigationWidget {
            objectName: "navigationPreview"
            destination: home.destination
            Layout.preferredWidth: 46
            onOpenRequested: home.navigationRequested()
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 39
            uniformCellSizes: true
            spacing: columns.spacing

            MusicWidget {
                objectName: "musicPreview"
                onOpenRequested: home.mediaRequested()
            }
            VehicleWidget {
                objectName: "vehiclePreview"
                onOpenRequested: home.vehicleRequested()
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 15
            uniformCellSizes: true
            spacing: columns.spacing

            CalendarWidget {}
            CallWidget {}
            EnergyWidget {}
        }
    }
}
