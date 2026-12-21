import QtQuick
import QtQuick.Layouts
import "../widgets"

Item {
    id: home
    signal navigationRequested()
    signal vehicleRequested()

    RowLayout {
        id: columns
        anchors.fill: parent
        anchors.margins: spacing
        spacing: parent.height < 300 ? 8 : parent.width < 1300 ? 16 : 24

        NavigationWidget {
            objectName: "navigationPreview"
            Layout.preferredWidth: 46
            onOpenRequested: home.navigationRequested()
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 39
            uniformCellSizes: true
            spacing: columns.spacing

            MusicWidget {}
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
