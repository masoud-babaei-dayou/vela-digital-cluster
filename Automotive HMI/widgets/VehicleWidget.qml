import QtQuick
import "../components"
import ".."

Card {
    id: card
    signal openRequested()
    title: "Vehicle Status"
    iconSource: "../assets/icons/vehicle.svg"
    accent: Tires.lowPressure ? Theme.warning : Theme.primary

    TapHandler { onTapped: card.openRequested() }
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    Image {
        anchors.fill: parent
        anchors.bottomMargin: details.visible ? details.height : 0
        anchors.leftMargin: front.visible ? front.width + 6 : 0
        anchors.rightMargin: anchors.leftMargin
        source: "../assets/images/bmw-preview.png"
        sourceSize.width: 820
        fillMode: Image.PreserveAspectFit
        mipmap: true
    }

    Column {
        id: front
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        visible: card.width >= 355 && card.height >= 195
        spacing: 2
        Text {
            objectName: "homeFrontPressure"
            text: Tires.frontRight + " psi"
            color: Tires.lowPressure ? Theme.warning : Theme.text
            font.weight: Font.DemiBold
            font.pixelSize: card.padding
        }
        Text { text: Tires.lowPressure ? "Front right" : "Front"; color: Theme.textSecondary; font.pixelSize: 12 }
    }

    Column {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        visible: card.width >= 355 && card.height >= 195
        spacing: 2
        Text { text: Tires.rearRight + " psi"; color: Theme.text; font.weight: Font.DemiBold; font.pixelSize: card.padding }
        Text { text: "Rear"; color: Theme.textSecondary; font.pixelSize: 12 }
    }

    Row {
        id: details
        visible: card.height >= 180
        anchors.bottom: parent.bottom
        width: parent.width
        Text {
            width: parent.width / 2
            text: VehicleSettings.mode
            font.pixelSize: card.padding
            color: Theme.text
        }
        Text {
            width: parent.width / 2
            horizontalAlignment: Text.AlignRight
            text: VehicleSettings.charge + "% battery"
            font.pixelSize: card.padding
            color: Theme.text
        }
    }
}
