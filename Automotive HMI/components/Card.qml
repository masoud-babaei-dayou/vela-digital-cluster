import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.impl
import ".."

Rectangle {
    id: card

    property string title
    property url iconSource
    property color accent: Theme.primary
    property int padding: width < 140 || height < 110 ? 8 : height < 240 ? 14 : 22
    default property alias content: body.data

    Layout.fillWidth: true
    Layout.fillHeight: true
    color: Theme.surface
    border.color: Theme.border
    border.width: Theme.borderWidth
    radius: Math.min(Theme.cardRadius, height / 4)

    RowLayout {
        id: header
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: card.padding
        spacing: 8
        visible: card.title !== "" || card.iconSource.toString() !== ""

        IconImage {
            source: card.iconSource
            color: card.accent
            visible: card.iconSource.toString() !== ""
            sourceSize: Qt.size(32, 32)
            Layout.preferredWidth: card.padding + 6
            Layout.preferredHeight: card.padding + 6
        }

        Text {
            text: card.title
            color: Theme.text
            font.pixelSize: Math.min(24, card.padding + 4)
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            Layout.fillWidth: true
        }
    }

    Item {
        id: body
        anchors.fill: parent
        anchors.margins: card.padding
        anchors.topMargin: card.padding + (header.visible ? header.height + 6 : 0)
    }
}
