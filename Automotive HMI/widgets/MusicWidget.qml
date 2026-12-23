import QtQuick
import QtQuick.Layouts
import QtMultimedia
import Vela.Audio
import QtQuick.Controls.Basic
import "../components"
import ".."

Card {
    id: card
    title: "Now Playing"
    iconSource: "../assets/icons/fluent/music_note_2_24_filled.svg"
    accent: "#FFAC63"

    signal openRequested()
    readonly property real progress: Music.player.duration > 0 ? Music.player.position / Music.player.duration : 0
    readonly property bool playing: Music.player.playing

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: card.openRequested()
    }
    ColumnLayout {
        anchors.fill: parent
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: card.padding
            Image {
                source: Music.current.cover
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
                    text: Music.current.title.toUpperCase()
                    textFormat: Text.PlainText
                    font.weight: Font.DemiBold
                    font.pixelSize: card.padding + 5
                    color: Theme.text
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }
                Text {
                    visible: card.height > 126 && card.width >= 245
                    text: Music.current.artist
                    Layout.fillWidth: true
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    font.pixelSize: card.padding
                    color: Theme.textSecondary
                }
            }
            Waveform {
                visible: card.width > 400 && card.height >= 180
                Layout.preferredWidth: card.width > 540 ? 142 : 104
                Layout.preferredHeight: 54
                small: true
                progress: card.progress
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
                text: Music.current.radio ? "LIVE" : Music.timeText(Music.player.position)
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
                Accessible.name: "Previous"
                onClicked: Music.previous()
            }
            ToolButton {
                icon.source: card.playing ? "../assets/icons/fluent/pause_24_filled.svg"
                                          : "../assets/icons/fluent/play_24_filled.svg"
                padding: card.height > 300 ? 14 : 8
                icon.color: Theme.background
                background: Rectangle { radius: width / 2; color: Theme.text }
                Accessible.name: card.playing ? "Pause" : "Play"
                onClicked: Music.toggle()
            }
            ToolButton {
                icon.source: "../assets/icons/fluent/next_24_filled.svg"
                icon.color: Theme.text
                background: null
                Accessible.name: "Next"
                onClicked: Music.next()
            }
            Text {
                text: Music.current.radio ? "" : Music.timeText(Music.current.duration)
                font: elapsedTime.font
                color: Theme.textSecondary
                Layout.preferredWidth: 56
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
            }
        }
    }
}
