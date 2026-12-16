import QtQuick
import QtQuick.Layouts
import "components"
import "pages"
ColumnLayout {
    anchors.fill: parent
    spacing: 0

    Item {
        id: header
        Layout.fillWidth: true
        Layout.preferredHeight: 76
        Header{

        }
    }

    Item {
        id: body
        Layout.fillWidth: true
        Layout.fillHeight: true
        DrivingPage{
            anchors.fill: parent
        }
    }

    Item {
        id: footer
        Layout.fillWidth: true
        Layout.preferredHeight: 156
        Footer{
            anchors.fill: parent
        }
    }
}
