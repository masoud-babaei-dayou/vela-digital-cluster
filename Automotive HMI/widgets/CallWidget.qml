import QtQuick
import QtQuick.Controls.Basic
import "../components"
import ".."

Card {
    id: card
    property string callStatus: "Incoming call"
    readonly property bool inCall: callStatus === "In call"
    readonly property int buttonSize: {
        if (height < 50 || details.width < 64) return 24
        if (height < 100 || details.width < 88) return 32
        if (height < 135 || details.width < 116) return 40
        return 48
    }

    iconSource: height >= 190 ? "../assets/icons/fluent/call_24_regular.svg" : ""
    accent: Theme.success

    Column {
        id: details
        anchors.centerIn: parent
        width: parent.width
        spacing: card.height >= 190 ? 10 : 4
        Text {
            visible: card.height >= 120
            text: card.callStatus
            width: parent.width
            fontSizeMode: Text.HorizontalFit
            font.pixelSize: Math.min(card.padding, 18)
            color: Theme.textSecondary
        }
        Text {
            visible: card.height >= 85
            text: "Sarah Chen"
            font.pixelSize: card.padding + 2
            font.weight: Font.DemiBold
            width: parent.width
            fontSizeMode: Text.HorizontalFit
            color: Theme.text
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: details.width < 116 ? 8 : 20

            CallButton {
                visible: !card.inCall
                icon.source: "../assets/icons/fluent/call_24_filled.svg"
                Accessible.name: card.callStatus === "Incoming call" ? "Answer" : "Call back"
                onClicked: card.callStatus = "In call"
            }
            CallButton {
                visible: card.inCall || card.callStatus === "Incoming call"
                buttonColor: Theme.danger
                icon.source: "../assets/icons/fluent/call_end_24_filled.svg"
                Accessible.name: card.inCall ? "Hang up" : "Decline"
                onClicked: card.callStatus = card.inCall ? "Call ended" : "Declined"
            }
        }
    }

    component CallButton: ToolButton {
        id: button
        property color buttonColor: Theme.success
        readonly property int iconSize: width < 40 ? 16 : 24
        width: card.buttonSize
        height: width
        padding: 0
        icon.width: iconSize
        icon.height: iconSize
        icon.color: Theme.background
        background: Rectangle {
            radius: width / 2
            color: button.down ? Qt.darker(button.buttonColor, 1.25) : button.buttonColor
        }
    }
}
