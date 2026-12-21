import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import "../components"
import ".."

Card {
    id: card
    title: "Now Playing"
    iconSource: "../assets/icons/fluent/music_note_2_24_filled.svg"
    accent: "#FFAC63"

    property int elapsed: 134
    readonly property int duration: 245
    readonly property real progress: elapsed / duration
    property bool playing: true

    Timer {
        interval: 1000
        running: card.visible && card.playing
        repeat: true
        onTriggered: card.elapsed = card.elapsed >= card.duration ? 0 : card.elapsed + 1
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: card.padding
            Image {
                source: "../assets/images/neon-horizon.png"
                Layout.preferredHeight: {
                    if (card.height < 110) return 24
                    if (card.height < 180) return 40
                    if (card.height < 300) return 64
                    return 108
                }
                Layout.preferredWidth: Layout.preferredHeight
                sourceSize: Qt.size(240, 240)
                mipmap: true
            }
            ColumnLayout {
                Layout.fillWidth: true
                Text {
                    text: "NEON HORIZON"
                    font.weight: Font.DemiBold
                    font.pixelSize: card.padding + 5
                    color: Theme.text
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }
                Text {
                    visible: card.height > 126 && card.width >= 245
                    text: "Aura & Rhythm"
                    font.pixelSize: card.padding
                    color: Theme.textSecondary
                }
            }
            Row {
                visible: card.width > 400 && card.height >= 180
                spacing: 3
                Repeater {
                    id: waveform
                    model: [6, 12, 19, 9, 22, 38, 17, 7, 12, 18, 30, 48, 34, 15, 11, 23, 9, 5]
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: card.width > 540 ? 5 : 3
                        height: modelData
                        radius: 3
                        color: index < waveform.count * card.progress ? Theme.primary : Theme.secondary
                    }
                }
            }
        }

        Rectangle {
            visible: card.height >= 165
            Layout.fillWidth: true
            implicitHeight: 5
            color: Theme.border
            radius: 3
            Rectangle {
                width: parent.width * card.progress
                height: parent.height
                color: Theme.primary
                radius: 3
            }
        }

        RowLayout {
            visible: card.height >= 165
            Layout.fillWidth: true
            Text {
                id: elapsedTime
                text: Qt.formatTime(new Date(0, 0, 1, 0, 0, card.elapsed), "mm:ss")
                font.pixelSize: card.height > 300 ? 18 : 14
                font.features: { "tnum": 1 }
                color: Theme.textSecondary
                Layout.preferredWidth: 56
                Layout.fillWidth: true
            }
            ToolButton {
                icon.source: "../assets/icons/fluent/previous_24_filled.svg"
                icon.color: Theme.text
                background: null
                Accessible.name: "Restart"
                onClicked: card.elapsed = 0
            }
            ToolButton {
                icon.source: card.playing ? "../assets/icons/fluent/pause_24_filled.svg"
                                          : "../assets/icons/fluent/play_24_filled.svg"
                padding: card.height > 300 ? 14 : 8
                icon.color: Theme.background
                background: Rectangle { radius: width / 2; color: Theme.text }
                Accessible.name: card.playing ? "Pause" : "Play"
                onClicked: card.playing = !card.playing
            }
            ToolButton {
                icon.source: "../assets/icons/fluent/next_24_filled.svg"
                icon.color: Theme.text
                background: null
                Accessible.name: "Forward 15 seconds"
                onClicked: card.elapsed = Math.min(card.duration, card.elapsed + 15)
            }
            Text {
                text: Qt.formatTime(new Date(0, 0, 1, 0, 0, card.duration), "mm:ss")
                font: elapsedTime.font
                color: Theme.textSecondary
                Layout.preferredWidth: 56
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
            }
        }
    }
}
