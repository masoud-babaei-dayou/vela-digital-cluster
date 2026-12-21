pragma Singleton
import QtQuick

QtObject {
    // Simulated readings shared by Home and Vehicle for this drive.
    property bool lowPressure: true
    readonly property int frontLeft: 36
    readonly property int frontRight: lowPressure ? 27 : 36
    readonly property int rearLeft: 35
    readonly property int rearRight: 35
}
