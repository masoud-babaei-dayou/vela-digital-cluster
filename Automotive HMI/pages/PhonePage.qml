import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import QtQuick.Controls.impl
import "../components"
import ".."

Item {
    id: page
    objectName: "phonePage"
    required property Item tabArea
    readonly property bool large: width >= 1400 && height >= 650
    readonly property bool compact: width < 750
    readonly property int gap: large ? 24 : compact ? 8 : 16
    readonly property int body: large ? 21 : compact ? 14 : 17
    property string tab: "Recents"
    property string digits: ""
    property var caller: null
    property int seconds: 0
    property var favorites: [0, 1, 3]
    readonly property var contacts: [
        {name:"Sarah Chen", number:"4155550102", tint:"#38688d"},
        {name:"James Miller", number:"4155550117", tint:"#60548e"},
        {name:"Olivia Davis", number:"4155550129", tint:"#287368"},
        {name:"Ethan Brooks", number:"4155550148", tint:"#965445"},
        {name:"Maya Patel", number:"4155550164", tint:"#8c4969"},
        {name:"Daniel Kim", number:"4155550181", tint:"#465d95"}
    ]
    property var history: [
        {person:contacts[0], kind:"Incoming", time:"10:32 AM"},
        {person:contacts[1], kind:"Missed", time:"9:48 AM"},
        {person:contacts[2], kind:"Outgoing", time:"8:15 AM"},
        {person:contacts[3], kind:"Incoming", time:"Yesterday"},
        {person:contacts[4], kind:"Outgoing", time:"Yesterday"},
        {person:contacts[5], kind:"Missed", time:"Monday"}
    ]
    function formatted(n) {
        return n.length === 10 && /^\d+$/.test(n)
            ? "(" + n.slice(0,3) + ") " + n.slice(3,6) + "-" + n.slice(6) : n
    }
    function startCall(person) {
        if (caller) return
        seconds = 0
        caller = person
        history = [{person, kind:"Outgoing", time:Qt.formatTime(new Date(), "h:mm AP")}].concat(history)
        digits = ""
    }
    Timer {
        running: !!page.caller
        repeat: true
        interval: 1000
        onTriggered: page.seconds++
    }

    component Caption: Text {
        font.pixelSize: page.body
        color: Theme.text
        elide: Text.ElideRight
        textFormat: Text.PlainText
    }
    component Tile: Button {
        id: control
        padding: 0
        background: Rectangle {
            radius: 12
            color: control.down ? Theme.pressedBackground : control.hovered ? Theme.activeBackground : "transparent"
            border.color: control.visualFocus ? Theme.primary : "transparent"
        }
    }
    RowLayout {
        parent: page.tabArea
        visible: page.visible
        anchors.fill: parent
        spacing: page.compact ? 0 : 12
        Repeater {
            model: ["Recents", "Contacts", "Favorites"]
            Tile {
                required property string modelData
                objectName: "phone-" + modelData
                text: modelData
                horizontalPadding: page.compact ? 5 : 12
                implicitHeight: 46
                font.pixelSize: page.body
                font.weight: page.tab === text ? Font.DemiBold : Font.Medium
                palette.buttonText: page.tab === text ? Theme.text : Theme.textSecondary
                onClicked: page.tab = text
            }
        }
        Item { Layout.fillWidth: true }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: page.gap
        anchors.topMargin: 0
        spacing: page.gap
        Card {
            Layout.preferredWidth: 56
            padding: page.gap
            title: page.height < 230 ? "" : page.tab === "Recents" ? "Recent Calls" : page.tab
            iconSource: title ? "../assets/icons/phone.svg" : ""
            ColumnLayout {
                anchors.fill: parent
                spacing: page.gap / 2
                TextField {
                    id: search
                    objectName: "phoneSearch"
                    Layout.fillWidth: true
                    Layout.preferredHeight: page.large ? 58 : 42
                    placeholderText: "Search contacts or numbers"
                    placeholderTextColor: Theme.textSecondary
                    font.pixelSize: page.body
                    color: Theme.text
                    leftPadding: 40
                    rightPadding: 36
                    background: Rectangle {
                        radius: 10
                        color: Theme.activeBackground
                        border.color: search.activeFocus ? Theme.primary : Theme.border
                    }
                    IconImage {
                        x: 11
                        anchors.verticalCenter: parent.verticalCenter
                        source: "../assets/icons/search.svg"
                        sourceSize: Qt.size(21,21)
                        color: Theme.textSecondary
                    }
                    Tile {
                        anchors.right: parent.right
                        width: 36
                        height: parent.height
                        visible: search.text.length > 0
                        text: "×"
                        font.pixelSize: 24
                        palette.buttonText: Theme.text
                        Accessible.name: "Clear search"
                        onClicked: search.clear()
                    }
                }
                ListView {
                    id: list
                    objectName: "phoneList"
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    ScrollBar.vertical: ScrollBar {}
                    model: {
                        const query = search.text.trim().toLowerCase()
                        const entries = page.tab === "Recents" ? page.history : page.contacts
                            .filter((p,i) => page.tab === "Contacts" || page.favorites.includes(i))
                            .sort((a,b) => a.name.localeCompare(b.name)).map(person => ({person}))
                        return entries.filter(e => e.person.name.toLowerCase().includes(query)
                            || e.person.number.includes(query.replace(/[ ()-]/g,"")))
                    }
                    onModelChanged: positionViewAtBeginning()
                    Caption {
                        anchors.centerIn: parent
                        visible: !list.count
                        color: Theme.textSecondary
                        text: search.text ? "No matches" : "No favorites yet"
                    }
                    delegate: RowLayout {
                        required property var modelData
                        required property int index
                        readonly property var person: modelData.person
                        readonly property int contactId: page.contacts.findIndex(p => p.number === person.number)
                        readonly property bool missed: modelData.kind === "Missed"
                        id: entry
                        width: list.width - 6
                        height: Math.max(64, Math.min(120, list.height / 5))
                        spacing: 0
                        Tile {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            objectName: "phoneRow-" + entry.index
                            enabled: !page.caller
                            Accessible.name: "Call " + entry.person.name
                            onClicked: page.startCall(entry.person)
                            contentItem: RowLayout {
                                spacing: page.gap
                                Rectangle {
                                    visible: !page.compact
                                    implicitWidth: page.large ? 64 : 46
                                    implicitHeight: implicitWidth
                                    radius: width / 2
                                    color: entry.person.tint
                                    Caption {
                                        anchors.centerIn: parent
                                        text: entry.person.name.split(" ").map(s => s[0]).join("")
                                        font.weight: Font.DemiBold
                                        color: "white"
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 3
                                    Caption {
                                        Layout.fillWidth: true
                                        text: entry.person.name || page.formatted(entry.person.number)
                                        color: entry.missed ? Theme.danger : Theme.text
                                        font.weight: Font.DemiBold
                                    }
                                    Caption {
                                        Layout.fillWidth: true
                                        font.pixelSize: page.body - 2
                                        color: entry.missed ? Theme.danger : Theme.textSecondary
                                        text: entry.modelData.kind
                                            ? (entry.modelData.kind === "Outgoing" ? "↗  " : "↙  ") + entry.modelData.kind
                                            : page.formatted(entry.person.number)
                                    }
                                }
                                Caption {
                                    visible: !page.compact
                                    text: entry.modelData.time || ""
                                    font.pixelSize: page.body - 2
                                    color: Theme.textSecondary
                                }
                                IconImage {
                                    source: "../assets/icons/fluent/call_24_regular.svg"
                                    color: page.caller ? Theme.secondary : Theme.primary
                                    sourceSize: Qt.size(24,24)
                                }
                            }
                            Rectangle {
                                anchors.bottom: parent.bottom
                                height: 1
                                width: parent.width
                                color: Theme.separator
                            }
                        }
                        Tile {
                            visible: page.tab !== "Recents"
                            objectName: "favorite-" + entry.index
                            Layout.preferredWidth: 44
                            Layout.fillHeight: true
                            readonly property bool favorite: page.favorites.includes(entry.contactId)
                            text: favorite ? "★" : "☆"
                            font.pixelSize: 26
                            palette.buttonText: favorite ? Theme.warning : Theme.textSecondary
                            Accessible.name: favorite ? "Remove favorite" : "Add favorite"
                            onClicked: page.favorites = favorite
                                ? page.favorites.filter(i => i !== entry.contactId)
                                : page.favorites.concat(entry.contactId)
                        }
                    }
                }
            }
        }

        Card {
            Layout.preferredWidth: 44
            padding: page.gap
            title: page.height < 230 ? "" : page.caller ? "In Call" : "Keypad"
            Flickable {
                anchors.fill: parent
                contentWidth: width
                clip: true
                contentHeight: Math.max(height, page.caller ? 120 : 332)
                boundsBehavior: Flickable.StopAtBounds
                interactive: height < contentHeight
                ColumnLayout {
                    width: parent.width
                    height: parent.height
                    spacing: page.gap / 2
                    RowLayout {
                        Layout.fillHeight: true
                        Layout.fillWidth: true
                        Caption {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            font.pixelSize: page.large ? 36 : 24
                            fontSizeMode: Text.HorizontalFit
                            minimumPixelSize: 12
                            text: page.caller ? page.caller.name || page.formatted(page.caller.number)
                                              : page.formatted(page.digits) || "Enter number"
                            color: page.digits || page.caller ? Theme.text : Theme.textSecondary
                        }
                        Tile {
                            visible: !!page.digits
                            implicitWidth: 46
                            implicitHeight: 44
                            text: "⌫"
                            palette.buttonText: Theme.textSecondary
                            font.pixelSize: 24
                            Accessible.name: "Delete digit"
                            onClicked: page.digits = page.digits.slice(0,-1)
                            onPressAndHold: page.digits = ""
                        }
                    }
                    Caption {
                        visible: !!page.caller
                        Layout.alignment: Qt.AlignHCenter
                        Layout.fillHeight: true
                        color: Theme.success
                        text: Math.floor(page.seconds / 60).toString().padStart(2,"0") + ":" +
                              (page.seconds % 60).toString().padStart(2,"0")
                    }
                    GridLayout {
                        visible: !page.caller
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.preferredHeight: 260
                        columns: 3
                        rowSpacing: page.gap / 2
                        columnSpacing: page.gap / 2
                        Repeater {
                            model: ["1","2","3","4","5","6","7","8","9","*","0","#"]
                            Tile {
                                id: key
                                required property string modelData
                                required property int index
                                objectName: "digit-" + modelData
                                Accessible.name: modelData
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.preferredWidth: 1
                                Layout.preferredHeight: 48
                                background: Rectangle {
                                    radius: 12
                                    color: key.down || key.hovered ? Theme.pressedBackground : Theme.activeBackground
                                    border.color: key.visualFocus ? Theme.primary : Theme.border
                                }
                                Column {
                                    anchors.centerIn: parent
                                    Caption {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        font.pixelSize: page.large ? 35 : 24
                                        text: key.modelData
                                    }
                                    Caption {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        font.pixelSize: page.large ? 14 : 10
                                        font.letterSpacing: 2
                                        color: Theme.textSecondary
                                        text: ["","ABC","DEF","GHI","JKL","MNO","PQRS","TUV","WXYZ","","+",""][key.index]
                                    }
                                }
                                onClicked: if (page.digits.length < 20) page.digits += modelData
                                onPressAndHold: if (modelData === "0" && !page.digits) page.digits = "+"
                            }
                        }
                    }
                    Tile {
                        id: call
                        objectName: "phoneCall"
                        Layout.fillWidth: true
                        Layout.preferredHeight: page.large ? 76 : 54
                        enabled: !!page.caller || /[0-9]/.test(page.digits)
                        text: page.caller ? "End Call" : "Call"
                        font.pixelSize: page.body + 2
                        font.weight: Font.DemiBold
                        palette.buttonText: Theme.background
                        palette.disabled.buttonText: Theme.background
                        icon.color: Theme.background
                        icon.source: "../assets/icons/fluent/" + (page.caller ? "call_end" : "call") + "_24_filled.svg"
                        background: Rectangle {
                            radius: 14
                            color: page.caller ? Theme.danger : Theme.success
                            opacity: !call.enabled ? 0.55 : call.down ? 0.7 : 1
                        }
                        onClicked: {
                            if (page.caller) page.caller = null
                            else page.startCall(page.contacts.find(p => p.number === page.digits)
                                || {name:"", number:page.digits, tint:Theme.secondary})
                        }
                    }
                }
            }
        }
    }
}
