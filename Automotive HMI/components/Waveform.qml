import QtQuick
import QtMultimedia
import Vela.Audio
import ".."

Item {
    id: wave
    property bool small: false
    property real progress: 0
    readonly property var peaks: small
        ? [10, 22, 40, 16, 33, 74, 35, 16, 25, 38, 56, 94, 64, 30, 21, 43, 18, 8]
        : [6, 8, 6, 12, 17, 31, 48, 66, 36, 17, 9, 12, 18, 33, 64, 99, 72, 46, 27, 15, 25, 11, 9, 18, 10, 13, 30, 61, 44, 93, 71, 48, 25, 12, 8, 21, 43, 51, 28, 11, 15, 29, 54, 38, 20, 12, 9, 7, 5, 4]
    readonly property real step: width / peaks.length
    Repeater {
        model: wave.peaks
        Rectangle {
            required property int index
            required property int modelData
            anchors.verticalCenter: parent.verticalCenter
            x: index * wave.step
            width: Math.max(2, wave.step * 0.52)
            radius: 4
            readonly property real pulse: Music.player.playing ? 0.56 + Music.level * 0.95 : 0.88
            height: Math.max(3, wave.height * modelData / 100 * Math.min(1, pulse))
            color: index < wave.progress * wave.peaks.length || Music.current.radio
                   ? Theme.primary : Theme.secondary
            Behavior on height { NumberAnimation { duration: 90 } }
        }
    }
}
