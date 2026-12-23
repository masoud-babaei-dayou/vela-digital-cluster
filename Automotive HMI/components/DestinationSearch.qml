import QtQuick
import QtQuick.Controls.Basic
import QtPositioning
import ".."

Rectangle {
    id: search
    objectName: "destinationSearch"
    required property geoCoordinate center
    signal chosen(var place)

    property var request: null
    property var places: []
    property string message: ""
    readonly property bool compact: width < 400

    height: compact ? 44 : 52
    radius: 13
    color: Theme.activeBackground
    border.color: field.activeFocus ? Theme.primary : Theme.border
    border.width: 2

    function submit() {
        const query = field.text.trim()
        if (!query) {
            field.forceActiveFocus()
            return
        }
        lookup("api/?q=" + encodeURIComponent(query), "")
    }

    function nearby(label, tag) {
        field.clear()
        lookup("reverse?radius=10&osm_tag=amenity:" + tag, label)
    }

    function cancel() {
        timeout.stop()
        if (request) {
            const old = request
            request = null
            old.abort()
        }
    }

    function lookup(path, category) {
        cancel()
        places = []
        message = "Searching…"
        results.open()

        const url = "https://photon.komoot.io/" + path
                  + "&lat=" + center.latitude + "&lon=" + center.longitude
                  + "&limit=5&lang=en"
        const xhr = new XMLHttpRequest()
        request = xhr
        xhr.open("GET", url)
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE || request !== xhr)
                return
            timeout.stop()
            request = null
            if (xhr.status !== 200) {
                message = "Search unavailable. Check your connection and try again."
                return
            }
            try {
                const data = JSON.parse(xhr.responseText)
                places = data.features.map(feature => placeFrom(feature, category))
                list.currentIndex = -1
                message = places.length ? "" : "No places found. Try a different search."
            } catch (error) {
                message = "Could not read the search results. Try again."
            }
        }
        timeout.start()
        xhr.send()
    }

    function placeFrom(feature, category) {
        const info = feature.properties
        const point = feature.geometry.coordinates
        const street = [info.street, info.housenumber].filter(Boolean).join(" ")
        const name = info.name || street || category || info.city || info.osm_value
        const address = [street, info.district, info.city, info.country]
                        .filter(part => part && part !== name).join(", ")
        return {
            name: name,
            address: address,
            coordinate: QtPositioning.coordinate(point[1], point[0]),
            zoom: info.type === "city" ? 12 : info.type === "country" ? 6 : 16
        }
    }

    function choose(place) {
        results.close()
        field.clear()
        field.focus = false
        chosen(place)
    }

    Component.onDestruction: cancel()
    Timer {
        id: timeout
        interval: 12000
        onTriggered: {
            search.cancel()
            search.message = "Search timed out. Please try again."
        }
    }

    Button {
        id: submitButton
        objectName: "submitSearch"
        width: search.height
        height: width
        icon.source: "../assets/icons/search.svg"
        icon.color: hovered || field.activeFocus ? Theme.primary : Theme.textSecondary
        Accessible.name: "Search"
        background: Item {}
        onClicked: search.submit()
    }

    TextField {
        id: field
        objectName: "destinationField"
        anchors.left: submitButton.right
        anchors.right: clearButton.left
        height: parent.height
        padding: 0
        placeholderText: search.compact ? "Search destination…" : "Search destination, charging, food…"
        placeholderTextColor: Theme.textSecondary
        color: Theme.text
        selectionColor: Theme.primary
        selectedTextColor: Theme.background
        font.pixelSize: search.compact ? 15 : 18
        background: Item {}
        selectByMouse: true
        maximumLength: 180
        inputMethodHints: Qt.ImhNoPredictiveText
        onTextEdited: results.close()
        onAccepted: {
            if (results.visible && list.currentIndex >= 0)
                search.choose(search.places[list.currentIndex])
            else
                search.submit()
        }
        Keys.onDownPressed: if (results.visible && list.count) list.incrementCurrentIndex()
        Keys.onUpPressed: if (results.visible && list.count) list.decrementCurrentIndex()
        Keys.onEscapePressed: results.close()
    }

    Button {
        id: clearButton
        anchors.right: parent.right
        width: visible ? search.height : 12
        height: search.height
        visible: field.length > 0
        text: "×"
        Accessible.name: "Clear search"
        font.pixelSize: 25
        palette.buttonText: Theme.textSecondary
        background: Item {}
        onClicked: {
            results.close()
            field.clear()
            field.forceActiveFocus()
        }
    }

    Popup {
        id: results
        objectName: "searchResults"
        y: search.height + 8
        width: search.width
        height: list.count ? Math.min(list.count * 62 + 12, search.Window.height - 190) : 78
        padding: 6
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent
        onClosed: search.cancel()
        background: Rectangle {
            color: Theme.sideBarBackground
            radius: 14
            border.color: Theme.border
            border.width: 2
        }
        Label {
            anchors.fill: parent
            anchors.margins: 8
            text: search.message
            color: Theme.textSecondary
            wrapMode: Text.Wrap
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: 15
        }
        ListView {
            id: list
            objectName: "placeList"
            anchors.fill: parent
            clip: true
            model: search.places
            ScrollBar.vertical: ScrollBar {}
            delegate: ItemDelegate {
                id: result
                required property var modelData
                required property int index
                objectName: "placeResult-" + index
                width: list.width
                height: 62
                padding: 10
                highlighted: ListView.isCurrentItem
                Accessible.name: modelData.name + ", " + modelData.address
                onClicked: search.choose(modelData)
                background: Rectangle {
                    radius: 9
                    color: result.highlighted || result.hovered || result.down
                           ? Theme.pressedBackground : "transparent"
                }
                contentItem: Row {
                    spacing: 12
                    Image {
                        source: "../assets/icons/place.svg"
                        sourceSize: Qt.size(22, 28)
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Column {
                        width: parent.width - 34
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 3
                        Text {
                            width: parent.width
                            text: result.modelData.name
                            textFormat: Text.PlainText
                            color: Theme.text
                            font.pixelSize: 16
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            text: result.modelData.address
                            textFormat: Text.PlainText
                            color: Theme.textSecondary
                            font.pixelSize: 13
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }
}
