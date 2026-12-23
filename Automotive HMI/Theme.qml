pragma Singleton

import QtQuick

QtObject {
    property bool darkMode: true

    // Shell and cards
    readonly property color background: darkMode ? "#0B1018" : "#FFFFFF"
    readonly property color sideBarBackground: darkMode ? "#161E2A" : "#EDF2F7"
    readonly property color statusBarBackground: background
    readonly property color climateBarBackground: sideBarBackground
    readonly property color surface: darkMode ? "#19222E" : "#F5F7FA"
    readonly property color activeBackground: darkMode ? "#242E3C" : "#DCEFFC"
    readonly property color hoverBackground: darkMode ? "#1D2735" : "#E3EBF3"
    readonly property color pressedBackground: darkMode ? "#2D3C4E" : "#C5E4F8"
    readonly property color border: darkMode ? "#35404E" : "#CCD5DF"
    readonly property color separator: border

    // Preview background and night shader palette
    readonly property color mapLand: darkMode ? "#152437" : "#E7EDF2"
    readonly property color mapRoad: "#415976"
    readonly property color mapWater: "#0C2944"
    readonly property color mapPark: "#174143"

    // Text, icons and states
    readonly property color text: darkMode ? "#F5F8FC" : "#17202B"
    readonly property color textSecondary: darkMode ? "#A6B1BF" : "#526173"
    readonly property color primary: darkMode ? "#55BAF2" : "#006C9F"
    readonly property color secondary: darkMode ? "#475B72" : "#64798F"
    readonly property color success: darkMode ? "#54C88D" : "#147347"
    readonly property color warning: darkMode ? "#FFBE46" : "#885300"
    readonly property color danger: darkMode ? "#FF7373" : "#B42332"

    readonly property string fontFamily: Qt.application.font.family
    readonly property int titleSize: 24
    readonly property int bodySize: 16
    readonly property int smallSize: 12

    readonly property int cardRadius: 20
    readonly property int borderWidth: 2

    function toggleTheme() {
        darkMode = !darkMode
    }
}
