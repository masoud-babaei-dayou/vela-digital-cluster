import QtQuick
import QtQuick.Layouts
import "../widgets"

Item {
    RowLayout {
        id: columns
        anchors.fill: parent
        anchors.margins: spacing
        spacing: parent.height < 300 ? 8 : parent.width < 1300 ? 16 : 24

        NavigationWidget { Layout.preferredWidth: 46 }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 39
            uniformCellSizes: true
            spacing: columns.spacing

            MusicWidget {}
            VehicleWidget {}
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
