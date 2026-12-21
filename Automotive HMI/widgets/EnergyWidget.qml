import QtQuick
import "../components"
import ".."

Card {
    id: card
    property int recovery: 46
    title: height < 120 ? recovery + "%" : ""
    iconSource: "../assets/icons/fluent/flash_24_regular.svg"

    Column {
        anchors.centerIn: parent
        width: parent.width
        visible: card.height >= 120
        spacing: 6

        Item {
            id: gauge
            readonly property bool compact: card.height < 200 || parent.width < 160
            width: compact ? 96 : 160
            height: compact ? 48 : 80
            anchors.horizontalCenter: parent.horizontalCenter
            Repeater {
                model: 20
                Item {
                    width: parent.width
                    height: parent.height
                    transformOrigin: Item.Bottom
                    rotation: -85.5 + index * 9
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: gauge.compact ? 5 : 9
                        height: gauge.compact ? 10 : 16
                        radius: 2
                        color: index * 5 >= card.recovery ? Theme.border
                             : index < 6 ? Theme.primary : Theme.success
                    }
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                text: card.recovery + "%"
                color: Theme.text
                font.pixelSize: card.padding + 4
            }
        }
        Text {
            width: parent.width
            text: "Regeneration"
            color: Theme.textSecondary
            font.pixelSize: card.padding
            fontSizeMode: Text.HorizontalFit
        }
    }
}
