import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import QtQuick.Dialogs
import QtMultimedia
import Vela.Audio
import "../components"
import ".."

Flickable {
    id: page
    objectName: "mediaPage"
    required property Item tabArea
    property string tab: "Now Playing"
    readonly property bool wide: width >= 1030
    readonly property bool large: width >= 1460 && height >= 670
    readonly property int gap: large ? 22 : 16
    readonly property int body: large ? 20 : 15
    readonly property int heading: large ? 24 : 18
    readonly property var song: Music.current
    readonly property var library: Music.tracks.filter(t => !t.radio).map(t => t.id)
    readonly property var stations: Music.tracks.filter(t => t.radio).map(t => t.id)
    readonly property var favorites: Music.tracks.filter(t => t.favorite).map(t => t.id)
    readonly property var mixes: [
        {name: "Chilled Synth", ids: [2, 0, 3]},
        {name: "Road Trip Hits", ids: [4, 3, 1, 0]},
        {name: "Late Night Beats", ids: [1, 0, 2]},
        {name: "Discover Weekly", ids: [3, 4, 2, 1, 0]}
    ]
    property var selectedTracks: []
    property string selectedName: ""
    property var draft: []
    property bool atmos: false
    clip: true
    contentWidth: width
    contentHeight: Math.max(height, tab === "Now Playing" && !wide ? 940 : 490)
    boundsBehavior: Flickable.StopAtBounds
    interactive: contentHeight > height
    ScrollBar.vertical: ScrollBar {}

    function openMix(mix) {
        selectedName = mix.name
        selectedTracks = mix.ids
        tab = "Tracks"
    }
    onTabChanged: contentY = 0

    FileDialog {
        id: files
        title: "Add music"
        fileMode: FileDialog.OpenFiles
        nameFilters: ["Music (*.mp3 *.flac *.wav *.m4a *.aac *.ogg *.opus *.wma)", "All files (*)"]
        onAccepted: {
            Music.addFiles(selectedFiles)
            page.tab = "Now Playing"
        }
    }

    RowLayout {
        parent: page.tabArea
        anchors.fill: parent
        anchors.leftMargin: 8
        spacing: page.tabArea.width < 520 ? 2 : 12
        Repeater {
            model: ["Now Playing", "Library", "Playlists", "Radio", "Podcasts"]
            Button {
                required property string modelData
                readonly property bool active: page.tab === modelData
                    || (page.tab === "Tracks" && modelData === "Playlists")
                objectName: "tab-" + modelData
                text: modelData
                horizontalPadding: page.tabArea.width < 520 ? 2 : 9
                font.pixelSize: page.tabArea.width < 420 ? 11 : page.large ? 20 : 15
                font.weight: active ? Font.DemiBold : Font.Medium
                palette.buttonText: active || hovered ? Theme.text : Theme.textSecondary
                background: Rectangle {
                    radius: 8
                    color: parent.hovered ? Theme.activeBackground : "transparent"
                }
                onClicked: page.tab = modelData
            }
        }
        Item { Layout.fillWidth: true }
    }

    component LabelText: Text {
        color: Theme.text
        font.pixelSize: page.body
        textFormat: Text.PlainText
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }

    component Action: Button {
        id: action
        font.pixelSize: page.body
        horizontalPadding: 10
        implicitHeight: page.large ? 45 : 34
        palette.buttonText: highlighted ? Theme.primary : Theme.textSecondary
        icon.color: palette.buttonText
        icon.width: 19
        icon.height: 19
        background: Rectangle {
            radius: 8
            color: action.down || action.highlighted || action.hovered ? Theme.activeBackground : "transparent"
            border.color: action.highlighted || action.visualFocus ? Theme.primary : Theme.secondary
        }
    }

    component Cover: Rectangle {
        required property string artwork
        color: Theme.surface
        radius: width > 100 ? 15 : 7
        clip: true
        Image {
            anchors.fill: parent
            source: parent.artwork
            sourceSize: Qt.size(480, 480)
            fillMode: Image.PreserveAspectCrop
            mipmap: true
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: -parent.radius
            radius: parent.radius * 2
            border.width: parent.radius
            border.color: Theme.surface
            color: "transparent"
        }
    }

    component MediaKey: ToolButton {
        id: key
        property color tint: Theme.text
        property bool filled: false
        property int size: page.large ? 54 : 42
        implicitWidth: size
        implicitHeight: size
        icon.width: page.large ? 32 : 25
        icon.height: page.large ? 32 : 25
        icon.color: tint
        padding: 4
        background: Rectangle {
            color: key.down || key.hovered ? Theme.pressedBackground
                   : key.filled ? Theme.activeBackground : "transparent"
            radius: 10
            border.color: key.visualFocus ? Theme.primary : "transparent"
        }
    }

    component Bar: Slider {
        id: bar
        Layout.fillWidth: true
        implicitHeight: page.large ? 30 : 23
        padding: 0
        background: Rectangle {
            width: bar.availableWidth
            height: page.large ? 8 : 6
            anchors.verticalCenter: parent.verticalCenter
            radius: 5
            color: Theme.border
            Rectangle {
                height: parent.height
                width: bar.visualPosition * parent.width
                radius: 5
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.primary }
                    GradientStop { position: 1; color: Theme.darkMode ? "#97E1DB" : "#148A91" }
                }
            }
        }
        handle: Rectangle {
            width: page.large ? 21 : 16
            height: width
            radius: 12
            color: Theme.text
            x: bar.visualPosition * (bar.availableWidth - width)
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    component Tracks: ListView {
        id: tracks
        property bool queue: false
        property bool selecting: false
        property bool compact: false
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar {}
        delegate: ItemDelegate {
            id: row
            required property int modelData
            readonly property var track: Music.tracks[modelData]
            width: tracks.width
            height: tracks.compact ? Math.floor(tracks.height / 4) : page.large ? 82 : 60
            padding: 2
            objectName: "track-" + modelData
            Accessible.name: track.title + ", " + track.artist
            onClicked: {
                if (tracks.selecting) {
                    if (page.draft.includes(modelData))
                        page.draft = page.draft.filter(id => id !== modelData)
                    else
                        page.draft = page.draft.concat([modelData])
                    return
                }
                if (tracks.queue)
                    Music.choose(modelData)
                else
                    Music.playList(tracks.model, modelData)
                page.tab = "Now Playing"
            }
            background: Rectangle {
                radius: 8
                color: row.hovered || row.down ? Theme.activeBackground : "transparent"
            }
            contentItem: RowLayout {
                spacing: page.large ? 16 : 12
                Cover {
                    artwork: row.track.cover
                    Layout.preferredHeight: Math.min(row.height - 10, page.large ? 68 : 48)
                    Layout.preferredWidth: Layout.preferredHeight
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    LabelText {
                        text: row.track.title
                        font.weight: Font.DemiBold
                        Layout.fillWidth: true
                    }
                    LabelText {
                        text: row.track.artist
                        font.pixelSize: page.body - 1
                        color: Theme.textSecondary
                        Layout.fillWidth: true
                    }
                }
                LabelText {
                    color: Theme.textSecondary
                    text: row.track.radio ? "LIVE" : row.track.duration ? Music.timeText(row.track.duration) : "–:–"
                }
                MediaKey {
                    visible: !tracks.compact && !tracks.selecting
                    Accessible.name: "Favorite"
                    icon.source: "../assets/icons/heart.svg"
                    tint: row.track.favorite ? Theme.danger : Theme.textSecondary
                    onClicked: Music.toggleFavorite(row.modelData)
                }
                LabelText {
                    visible: tracks.selecting
                    text: page.draft.includes(row.modelData) ? "✓" : "+"
                    color: Theme.primary
                    font.pixelSize: 24
                }
            }
        }
    }

    GridLayout {
        x: page.gap
        y: page.gap
        width: page.width - 2 * page.gap
        height: page.contentHeight - 2 * page.gap
        visible: page.tab === "Now Playing"
        columns: page.wide ? 2 : 1
        columnSpacing: page.gap
        rowSpacing: page.gap

        Card {
            id: deck
            Layout.preferredWidth: 57
            Layout.preferredHeight: 460
            padding: page.large ? 23 : 16
            iconSource: "../assets/icons/fluent/music_note_2_24_filled.svg"
            title: "Now Playing"
            accent: "#FFAC63"

            Button {
                x: page.large ? 195 : 159
                y: page.large ? -35 : -30
                height: page.large ? 31 : 25
                horizontalPadding: 10
                font.pixelSize: page.body - 1
                text: page.song.radio ? "Radio" : page.song.url.toString().startsWith("qrc:") ? "Vela mix" : "Local"
                palette.buttonText: Theme.textSecondary
                background: Rectangle { radius: 7; color: Theme.pressedBackground }
                onClicked: sources.open()
                Menu {
                    id: sources
                    y: parent.height + 4
                    MenuItem { text: "Local library"; onTriggered: page.tab = "Library" }
                    MenuItem { text: "Internet radio"; onTriggered: page.tab = "Radio" }
                    MenuItem { text: "Spotify  ·  Preview only"; enabled: false }
                }
            }
            Action {
                anchors.right: parent.right
                y: page.large ? -40 : -35
                text: "+ Add music"
                onClicked: files.open()
            }
            ColumnLayout {
                anchors.fill: parent
                anchors.topMargin: page.large ? 20 : 12
                spacing: page.large ? 20 : 10

                RowLayout {
                    Layout.fillHeight: true
                    spacing: page.large ? 32 : 22
                    Cover {
                        artwork: page.song.cover
                        Layout.preferredWidth: Math.min(deck.width * 0.35, deck.height * 0.43)
                        Layout.preferredHeight: Layout.preferredWidth
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        LabelText {
                            text: page.song.title.toUpperCase()
                            Layout.fillWidth: true
                            font.pixelSize: page.large ? 38 : 27
                            font.weight: Font.DemiBold
                        }
                        LabelText {
                            text: page.song.artist + (page.song.album ? "  —  " + page.song.album : "")
                            color: Theme.textSecondary
                            Layout.fillWidth: true
                            font.pixelSize: page.body + 1
                        }
                        Item { Layout.preferredHeight: page.large ? 26 : 14 }
                        Waveform {
                            Layout.fillWidth: true
                            Layout.preferredHeight: page.large ? 122 : 76
                            progress: seek.position
                        }
                        LabelText {
                            visible: Music.error !== ""
                            text: Music.error
                            color: Theme.warning
                            Layout.fillWidth: true
                            font.pixelSize: 13
                            wrapMode: Text.Wrap
                        }
                    }
                }

                ColumnLayout {
                    spacing: 0
                    Bar {
                        id: seek
                        objectName: "mediaSeek"
                        Accessible.name: "Playback position"
                        enabled: Music.player.seekable && !page.song.radio
                        to: Math.max(1, Music.player.duration)
                        value: Music.player.position
                        onMoved: Music.player.position = Math.round(value)
                    }
                    RowLayout {
                        LabelText {
                            Layout.fillWidth: true
                            text: page.song.radio ? "LIVE" : Music.timeText(seek.value)
                            color: Theme.textSecondary
                        }
                        LabelText {
                            text: page.song.radio ? "SomaFM" : Music.timeText(page.song.duration)
                            color: Theme.textSecondary
                        }
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: page.large ? 88 : 64
                    Row {
                        anchors.centerIn: parent
                        spacing: page.large ? 38 : 22
                        MediaKey {
                            anchors.verticalCenter: parent.verticalCenter
                            Accessible.name: "Shuffle"
                            icon.source: "../assets/icons/shuffle.svg"
                            filled: Music.shuffle
                            tint: filled ? Theme.primary : Theme.textSecondary
                            onClicked: Music.shuffle = !Music.shuffle
                        }
                        MediaKey {
                            anchors.verticalCenter: parent.verticalCenter
                            Accessible.name: "Previous"
                            icon.source: "../assets/icons/fluent/previous_24_filled.svg"
                            onClicked: Music.previous()
                        }
                        MediaKey {
                            objectName: "mediaPlay"
                            size: page.large ? 82 : 60
                            Accessible.name: Music.player.playing ? "Pause" : "Play"
                            icon.source: Music.player.playing ? "../assets/icons/fluent/pause_24_filled.svg"
                                                              : "../assets/icons/fluent/play_24_filled.svg"
                            tint: Theme.background
                            background: Rectangle { radius: width / 2; color: parent.down ? Theme.primary : Theme.text }
                            onClicked: Music.toggle()
                        }
                        MediaKey {
                            objectName: "mediaNext"
                            anchors.verticalCenter: parent.verticalCenter
                            Accessible.name: "Next"
                            icon.source: "../assets/icons/fluent/next_24_filled.svg"
                            onClicked: Music.next()
                        }
                        MediaKey {
                            anchors.verticalCenter: parent.verticalCenter
                            Accessible.name: "Repeat track"
                            icon.source: "../assets/icons/repeat.svg"
                            filled: Music.repeat
                            tint: filled ? Theme.primary : Theme.textSecondary
                            enabled: !page.song.radio
                            opacity: enabled ? 1 : 0.4
                            onClicked: Music.repeat = !Music.repeat
                        }
                    }
                    MediaKey {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        Accessible.name: "Favorite"
                        icon.source: "../assets/icons/heart.svg"
                        tint: page.song.favorite ? Theme.danger : Theme.textSecondary
                        onClicked: Music.toggleFavorite(page.song.id)
                    }
                }

                RowLayout {
                    spacing: 8
                    MediaKey {
                        Accessible.name: "Mute"
                        icon.source: "../assets/icons/fluent/speaker_2_24_regular.svg"
                        tint: Music.audio.muted ? Theme.danger : Theme.textSecondary
                        onClicked: Music.audio.muted = !Music.audio.muted
                    }
                    Bar {
                        Accessible.name: "Volume"
                        Layout.preferredWidth: page.large ? 172 : 115
                        Layout.fillWidth: false
                        value: Music.audio.muted ? 0 : Music.audio.volume
                        onMoved: {
                            Music.audio.muted = false
                            Music.audio.volume = value
                        }
                    }
                    LabelText { text: Music.audio.muted ? "Muted" : Math.round(Music.audio.volume * 100) + "%"; color: Theme.textSecondary }
                    Item { Layout.fillWidth: true }
                    Action {
                        text: "Dolby Atmos"
                        highlighted: page.atmos
                        onClicked: { page.atmos = !page.atmos; soundPanel.open() }
                    }
                    Action {
                        icon.source: "../assets/icons/equalizer.svg"
                        text: "Equalizer"
                        onClicked: soundPanel.open()
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 42
            Layout.preferredHeight: 440
            spacing: page.gap
            Card {
                title: "Up Next"
                padding: page.large ? 21 : 15
                Layout.preferredHeight: 282
                Button {
                    anchors.right: parent.right
                    y: page.large ? -40 : -33
                    text: "View Queue"
                    font.pixelSize: page.body
                    palette.buttonText: Theme.primary
                    background: Item {}
                    onClicked: page.tab = "Queue"
                }
                Tracks {
                    anchors.fill: parent
                    compact: true
                    queue: true
                    model: Music.upcoming
                }
                LabelText {
                    anchors.centerIn: parent
                    visible: Music.upcoming.length === 0
                    text: "End of queue"
                    color: Theme.textSecondary
                }
            }
            Card {
                title: "Favorites & Playlists"
                padding: page.large ? 21 : 15
                Layout.preferredHeight: 162
                GridLayout {
                    anchors.fill: parent
                    columns: 2
                    columnSpacing: page.gap
                    rowSpacing: 4
                    uniformCellWidths: true
                    Repeater {
                        model: page.mixes
                        ItemDelegate {
                            id: mix
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            padding: 0
                            background: Rectangle { radius: 8; color: mix.hovered ? Theme.activeBackground : "transparent" }
                            contentItem: RowLayout {
                                spacing: 10
                                Cover {
                                    artwork: Music.tracks[mix.modelData.ids[0]].cover
                                    Layout.preferredWidth: page.large ? 62 : 42
                                    Layout.preferredHeight: Layout.preferredWidth
                                }
                                LabelText {
                                    text: mix.modelData.name
                                    font.weight: Font.Medium
                                    Layout.fillWidth: true
                                }
                            }
                            onClicked: page.openMix(modelData)
                        }
                    }
                }
            }
        }
    }

    Card {
        x: page.gap
        y: page.gap
        width: page.width - 2 * page.gap
        height: page.contentHeight - 2 * page.gap
        visible: page.tab !== "Now Playing"
        padding: page.gap
        title: page.tab === "Tracks" ? page.selectedName : page.tab
        Row {
            anchors.right: parent.right
            y: page.large ? -41 : -36
            spacing: 10
            Action {
                visible: page.tab === "Library"
                text: "+ Add music"
                onClicked: files.open()
            }
            Action {
                visible: page.tab === "Playlists"
                text: "+ New playlist"
                onClicked: { page.draft = []; mixName.clear(); editor.open() }
            }
            Action {
                visible: page.tab === "Tracks" || page.tab === "Queue"
                text: "Back"
                onClicked: page.tab = page.tab === "Tracks" ? "Playlists" : "Now Playing"
            }
        }
        Tracks {
            id: browser
            anchors.fill: parent
            anchors.topMargin: 12
            queue: page.tab === "Queue"
            model: {
                switch (page.tab) {
                case "Library": return page.library
                case "Radio": return page.stations
                case "Queue": return Music.upcoming
                case "Tracks": return page.selectedName === "Favorites" ? page.favorites : page.selectedTracks
                default: return []
                }
            }
        }
        LabelText {
            anchors.centerIn: parent
            visible: !browser.count && (page.tab === "Queue" || page.tab === "Tracks")
            color: Theme.textSecondary
            text: page.tab === "Queue" ? "End of queue" : "Tap the heart on a track to add it here."
        }
        ListView {
            anchors.fill: parent
            anchors.topMargin: 12
            clip: true
            visible: page.tab === "Playlists"
            model: [{name: "Favorites", ids: page.favorites}].concat(Music.playlists, page.mixes)
            ScrollBar.vertical: ScrollBar {}
            delegate: ItemDelegate {
                id: collection
                required property var modelData
                width: ListView.view.width
                height: page.large ? 84 : 63
                background: Rectangle { radius: 9; color: collection.hovered ? Theme.pressedBackground : "transparent" }
                contentItem: RowLayout {
                    spacing: 14
                    Cover {
                        artwork: Music.tracks[collection.modelData.ids[0] || 0].cover
                        Layout.preferredWidth: page.large ? 64 : 44
                        Layout.preferredHeight: Layout.preferredWidth
                    }
                    LabelText { text: collection.modelData.name; Layout.fillWidth: true }
                    LabelText { text: collection.modelData.ids.length + " tracks"; color: Theme.textSecondary }
                }
                onClicked: page.openMix(modelData)
            }
        }
        ColumnLayout {
            anchors.fill: parent
            visible: page.tab === "Podcasts"
            spacing: page.gap
            LabelText { text: "Featured episodes  ·  Preview"; color: Theme.textSecondary }
            Repeater {
                model: ["Designing the cabin of tomorrow", "A long weekend on the coast", "How sound shapes a drive"]
                RowLayout {
                    required property string modelData
                    required property int index
                    spacing: 16
                    Cover {
                        artwork: Music.tracks[index + 1].cover
                        Layout.preferredWidth: page.large ? 94 : 74
                        Layout.preferredHeight: Layout.preferredWidth
                    }
                    ColumnLayout {
                        LabelText { text: parent.parent.modelData; font.weight: Font.DemiBold; Layout.fillWidth: true }
                        LabelText { text: "Vela Radio   •   Episode " + (parent.parent.index + 1); color: Theme.textSecondary }
                    }
                }
            }
            Item { Layout.fillHeight: true }
        }
    }

    Popup {
        id: editor
        anchors.centerIn: Overlay.overlay
        width: Math.min(530, page.width - 32)
        height: Math.min(500, page.Window.height - 36)
        padding: 18
        modal: true
        background: Rectangle { radius: 16; color: Theme.surface; border.color: Theme.border }
        contentItem: ColumnLayout {
            spacing: 10
            LabelText { text: "New playlist"; font.pixelSize: page.heading; font.weight: Font.DemiBold }
            TextField {
                id: mixName
                Layout.fillWidth: true
                placeholderText: "Playlist name"
                color: Theme.text
                placeholderTextColor: Theme.textSecondary
                font.pixelSize: 16
                padding: 10
                maximumLength: 50
                background: Rectangle { radius: 9; color: Theme.activeBackground; border.color: Theme.secondary }
            }
            Tracks {
                Layout.fillWidth: true
                Layout.fillHeight: true
                selecting: true
                model: page.library
            }
            RowLayout {
                LabelText { text: page.draft.length + " selected"; Layout.fillWidth: true }
                Action { text: "Cancel"; onClicked: editor.close() }
                Action {
                    text: "Save"
                    highlighted: true
                    enabled: mixName.text.trim().length > 0 && mixName.text.trim() !== "Favorites" && page.draft.length > 0
                    opacity: enabled ? 1 : 0.5
                    onClicked: {
                        const mix = {name: mixName.text.trim(), ids: page.draft}
                        Music.createPlaylist(mix.name, mix.ids)
                        editor.close()
                        page.openMix(mix)
                    }
                }
            }
        }
    }

    Popup {
        id: soundPanel
        anchors.centerIn: Overlay.overlay
        width: 410
        modal: true
        padding: 18
        background: Rectangle { radius: 16; color: Theme.surface; border.color: Theme.border }
        contentItem: ColumnLayout {
            spacing: 12
            LabelText { text: "Sound settings  ·  Demo"; font.pixelSize: 20; font.weight: Font.DemiBold }
            LabelText { text: "Preview only. Audio output is unchanged."; color: Theme.textSecondary; font.pixelSize: 14 }
            Repeater {
                model: ["Bass", "Mid", "Treble"]
                RowLayout {
                    required property string modelData
                    LabelText { text: parent.modelData; Layout.preferredWidth: 70 }
                    Bar { id: band; from: -6; to: 6; stepSize: 1; value: 0; Accessible.name: parent.modelData }
                    LabelText { text: band.value + " dB"; Layout.preferredWidth: 60 }
                }
            }
            RowLayout {
                Action {
                    text: "Dolby Atmos"
                    highlighted: page.atmos
                    onClicked: page.atmos = !page.atmos
                }
                Item { Layout.fillWidth: true }
                Action { text: "Done"; onClicked: soundPanel.close() }
            }
        }
    }
}
