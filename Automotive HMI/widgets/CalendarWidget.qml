import QtQuick
import "../components"
import ".."

Card {
    id: card
    title: height < 85 ? "11:30" : "Calendar"
    iconSource: "../assets/icons/fluent/calendar_ltr_24_regular.svg"

    Column {
        anchors.bottom: parent.bottom
        width: parent.width
        spacing: 4
        visible: card.height >= 85
        Text {
            text: "Next destination"
            visible: card.height >= 140 && card.width >= 150
            font.pixelSize: card.padding
            color: Theme.textSecondary
        }
        Text {
            text: "Design Studio"
            font.pixelSize: card.padding + 2
            font.weight: Font.DemiBold
            width: parent.width
            fontSizeMode: Text.HorizontalFit
            color: Theme.text
        }
        Text {
            text: "11:30 AM"
            font.pixelSize: card.padding
            color: Theme.textSecondary
        }
    }
}
