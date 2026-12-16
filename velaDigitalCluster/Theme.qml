pragma Singleton

import QtQuick

QtObject {
    property bool darkMode: true

    readonly property color primary: "#26DEEF"
    readonly property color secondary: "#475B72"

    readonly property color separator: "#70869F"

    readonly property color warning : "#FFBE46"

    readonly property color danger: "#FF3347"

    readonly property color background: darkMode
                                        ? "#060A12"
                                        : "#FFFFFF"

    readonly property color surface: darkMode
                                     ? "#1E1E1E"
                                     : "#F5F5F5"

    readonly property color text: darkMode
                                  ? "#F5F8FC"
                                  : "#212121"

    readonly property color border: darkMode
                                    ? "#444444"
                                    : "#DDDDDD"

    readonly property int titleSize: 24
    readonly property int bodySize: 16
    readonly property int smallSize: 12

    readonly property int spacing: 8
    readonly property int padding: 16

    function toggleTheme() {
        darkMode = !darkMode
    }
}