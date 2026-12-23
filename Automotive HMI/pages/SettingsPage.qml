import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import QtQuick.Controls.impl
import QtMultimedia
import Vela.Audio
import "../components"
import ".."

Item {
    id: page
    objectName: "settingsPage"
    required property Item titleArea
    property int section: 2
    property int appearance: 1
    property int sizeChoice: 1
    property bool wifi: true
    readonly property bool small: width < 820
    readonly property int gap: small ? 8 : width > 1400 ? 24 : 16
    readonly property int body: (small ? 13 : width > 1400 ? 22 : 17) + 2 * (sizeChoice - 1)
    readonly property var names: ["Profile","Connectivity","Display","Sound","Language & Units","Privacy","System"]
    readonly property var icons: ["profile","fluent/wifi-3","display","fluent/speaker_2_24_regular","globe","shield","equalizer"]
    function applyMode() {
        const hour = new Date().getHours()
        Theme.darkMode = appearance === 1 || (appearance === 2 && (hour < 7 || hour >= 19))
    }
    onAppearanceChanged: applyMode()
    Timer {
        interval: 60000
        running: page.appearance === 2
        repeat: true
        onTriggered: page.applyMode()
    }

    component LabelText: Text {
        color: Theme.text
        font.pixelSize: page.body
        font.weight: Font.Medium
        elide: Text.ElideRight
    }
    component SymbolIcon: IconImage {
        required property string glyph
        source: "../assets/icons/" + glyph + ".svg"
        color: Theme.primary
        sourceSize: Qt.size(64,64)
        Layout.preferredWidth: page.body + 8
        Layout.preferredHeight: page.body + 8
    }
    LabelText {
        parent: page.titleArea
        visible: page.visible
        anchors.verticalCenter: parent.verticalCenter
        x: 28
        text: "Settings"
        font.weight: Font.DemiBold
        Rectangle { x: -18; width: 2; height: parent.height; color: Theme.separator }
    }

    component Setting: RowLayout {
        id: line
        required property string label
        property string glyph
        width: parent.width
        height: Math.max(50, Math.min(88, panel.height * 0.118))
        spacing: page.gap
        SymbolIcon { visible: !!line.glyph && !page.small; glyph: line.glyph || "sun" }
        LabelText {
            text: line.label
            Layout.fillWidth: true
            minimumPixelSize: 10
            fontSizeMode: Text.HorizontalFit
            Rectangle {
                x: -parent.x
                y: -parent.y
                width: line.width
                height: 1
                color: Theme.separator
            }
        }
    }
    component Toggle: Switch {
        id: toggle
        Accessible.name: parent.label
        padding: 6
        indicator: Rectangle {
            implicitWidth: page.body * 2.7
            implicitHeight: page.body * 1.45
            x: toggle.leftPadding
            y: (toggle.height - height)/2
            radius: height/2
            color: toggle.checked ? Theme.primary : Theme.secondary
            Rectangle {
                x: toggle.checked ? parent.width - width - 2 : 2
                y: 2
                width: parent.height - 4
                height: width
                radius: height/2
                color: "white"
            }
        }
    }
    component Level: Slider {
        id: level
        Accessible.name: parent.label
        Layout.preferredWidth: parent.width * 0.55
        Layout.minimumWidth: 40
        to: 100
        stepSize: 1
        background: Rectangle {
            x: level.leftPadding
            y: (level.height - height)/2
            width: level.availableWidth
            height: 7
            radius: 4
            color: Theme.border
            Rectangle {
                width: level.visualPosition * parent.width
                height: parent.height
                radius: 4
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.primary }
                    GradientStop { position: 1; color: "#70d9ee" }
                }
            }
        }
        handle: Rectangle {
            x: level.leftPadding + level.visualPosition * (level.availableWidth - width)
            y: (level.height - height)/2
            implicitWidth: page.body + 2
            implicitHeight: implicitWidth
            radius: width/2
            color: "white"
            border.color: Theme.border
        }
    }
    component Choice: Button {
        required property var options
        property int selection: 0
        text: options[selection] + "   ›"
        Accessible.name: parent.label + " " + text
        font.pixelSize: page.body
        palette.buttonText: Theme.text
        background: Rectangle { radius: 8; color: parent.hovered ? Theme.activeBackground : "transparent" }
        onClicked: selection = (selection + 1) % options.length
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: page.gap
        anchors.topMargin: 0
        spacing: page.gap
        Card {
            padding: 2
            Layout.fillWidth: false
            Layout.preferredWidth: page.small ? 62 : Math.max(218, page.width * 0.232)
            Flickable {
                id: categoryScroll
                anchors.fill: parent
                clip: true
                contentWidth: width
                contentHeight: menu.height
                boundsBehavior: Flickable.StopAtBounds
                Column {
                    id: menu
                    width: parent.width
                    Repeater {
                        model: page.names
                        Button {
                            id: category
                            required property int index
                            required property string modelData
                            readonly property bool active: page.section === index
                            objectName: "settings-" + index
                            Accessible.name: modelData
                            width: menu.width
                            height: Math.max(46, categoryScroll.height / 7.6)
                            padding: page.gap
                            onClicked: page.section = index
                            contentItem: RowLayout {
                                spacing: page.gap
                                SymbolIcon { glyph: page.icons[category.index]; Layout.alignment: Qt.AlignCenter }
                                LabelText {
                                    visible: !page.small
                                    Layout.fillWidth: true
                                    text: category.modelData
                                    fontSizeMode: Text.HorizontalFit
                                    minimumPixelSize: 12
                                }
                            }
                            background: Rectangle {
                                radius: 9
                                color: category.active ? Qt.alpha(Theme.primary,0.16)
                                                       : category.hovered ? Theme.hoverBackground : "transparent"
                                Rectangle { width: 5; height: parent.height; color: Theme.primary; visible: category.active }
                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: parent.width - page.gap * 2
                                    height: 1
                                    color: Theme.separator
                                }
                            }
                        }
                    }
                }
            }
        }
        Card {
            padding: page.gap
            title: page.section === 2 ? "Display & Appearance" : page.names[page.section]
            iconSource: "../assets/icons/" + page.icons[page.section] + ".svg"
            Flickable {
                id: panel
                anchors.fill: parent
                contentWidth: width
                contentHeight: controls.height
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}
                Connections {
                    target: page
                    function onSectionChanged() { panel.contentY = 0 }
                }
                Column {
                    id: controls
                    width: panel.width
                    topPadding: page.gap
                    RowLayout {
                        visible: page.section === 2
                        width: parent.width
                        height: Math.max(122, panel.height * 0.49)
                        spacing: page.gap
                        Repeater {
                            model: ["Light", "Dark", "Auto"]
                            Button {
                                id: tile
                                required property int index
                                required property string modelData
                                readonly property bool selected: page.appearance === index
                                objectName: "theme-" + modelData
                                Accessible.name: modelData
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.preferredWidth: 1
                                padding: 0
                                onClicked: page.appearance = index
                                background: Item {}
                                contentItem: ColumnLayout {
                                    spacing: 6
                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        radius: 13
                                        color: tile.selected ? Theme.primary : Theme.secondary
                                        Canvas {
                                            anchors.fill: parent
                                            anchors.margins: tile.selected ? 3 : 1
                                            readonly property url day: "../assets/images/day-lake.png"
                                            readonly property url night: "../assets/images/night-lake.png"
                                            Component.onCompleted: {
                                                if (tile.index !== 1) loadImage(day)
                                                if (tile.index !== 0) loadImage(night)
                                            }
                                            onImageLoaded: requestPaint()
                                            onPaint: {
                                                const c = getContext("2d")
                                                c.reset()
                                                c.roundedRect(0,0,width,height,11,11)
                                                c.clip()
                                                if (isImageLoaded(day)) c.drawImage(day,0,0,width,height)
                                                if (tile.index === 2) {
                                                    c.beginPath()
                                                    c.moveTo(width*.60,0)
                                                    c.lineTo(width*.40,height)
                                                    c.strokeStyle = "white"
                                                    c.lineWidth = 3
                                                    c.stroke()
                                                    c.lineTo(width,height)
                                                    c.lineTo(width,0)
                                                    c.closePath()
                                                    c.clip()
                                                }
                                                if (isImageLoaded(night)) c.drawImage(night,0,0,width,height)
                                            }
                                        }
                                        Rectangle {
                                            visible: tile.selected
                                            anchors.right: parent.right
                                            anchors.margins: 9
                                            y: 9
                                            width: page.body + 8
                                            height: width
                                            radius: width/2
                                            color: "#55e6ff"
                                            LabelText { anchors.centerIn: parent; text: "✓"; color: "#071522" }
                                        }
                                    }
                                    LabelText { Layout.alignment: Qt.AlignHCenter; text: tile.modelData; Layout.bottomMargin: page.gap }
                                }
                            }
                        }
                    }
                    Setting {
                        visible: page.section === 2
                        label: "Brightness"
                        glyph: "sun"
                        Level { value: VehicleSettings.brightness; onMoved: VehicleSettings.brightness = value }
                        LabelText { text: VehicleSettings.brightness + "%" }
                    }
                    Setting {
                        visible: page.section === 2
                        label: "Auto brightness"
                        glyph: "sun"
                        Toggle { checked: true }
                    }
                    Setting {
                        visible: page.section === 2
                        label: "Text size"
                        glyph: "display"
                        Row {
                            spacing: 3
                            Repeater {
                                model: ["Small","Medium","Large"]
                                Button {
                                    required property int index
                                    required property string modelData
                                    width: Math.min(panel.width * 0.18, page.body * 6)
                                    height: 38
                                    text: modelData
                                    font.pixelSize: page.body - 2
                                    palette.buttonText: Theme.text
                                    background: Rectangle {
                                        radius: 8
                                        color: page.sizeChoice === parent.index ? Theme.activeBackground : "transparent"
                                        border.color: page.sizeChoice === parent.index ? Theme.primary : Theme.border
                                    }
                                    onClicked: page.sizeChoice = index
                                }
                            }
                        }
                    }
                    Setting {
                        visible: page.section === 2
                        label: "Screen timeout"
                        glyph: "clock"
                        Choice { options: ["5 min","10 min","30 min","Never"] }
                    }
                    UserAvatar { visible: page.section === 0; anchors.horizontalCenter: parent.horizontalCenter }
                    Setting {
                        visible: page.section === 0
                        label: "Driver"
                        Choice { options: ["Alex Morgan","Guest"] }
                    }
                    Setting { visible: page.section === 1; label: "Bluetooth"; Toggle { checked: true } }
                    Setting {
                        visible: page.section === 1
                        label: "Wi-Fi"
                        Toggle { checked: page.wifi; onToggled: page.wifi = checked }
                    }
                    Setting {
                        visible: page.section === 3
                        label: "Music"
                        Level { value: Music.audio.volume * 100; onMoved: Music.audio.volume = value / 100 }
                        LabelText { text: Math.round(Music.audio.volume * 100) + "%" }
                    }
                    Setting {
                        visible: page.section === 3
                        label: "Mute"
                        Toggle { checked: Music.audio.muted; onToggled: Music.audio.muted = checked }
                    }
                    Setting { visible: page.section === 4; label: "Language"; LabelText { text: "English" } }
                    Setting { visible: page.section === 4; label: "Distance"; Choice { options: ["Kilometers","Miles"] } }
                    Setting { visible: page.section === 4; label: "Temperature"; Choice { options: ["Celsius","Fahrenheit"] } }
                    Setting { visible: page.section === 5; label: "Share diagnostics"; Toggle {} }
                    Setting { visible: page.section === 5; label: "Location access"; Toggle { checked: true } }
                    Setting { visible: page.section === 6; label: "Software version"; LabelText { text: "4.2.1" } }
                    Setting { visible: page.section === 6; label: "System"; LabelText { text: "Vela" } }
                }
            }
        }
    }
}
