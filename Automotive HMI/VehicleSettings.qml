pragma Singleton
import QtQuick

// Demo settings stay in memory when the driver switches pages.
QtObject {
    property string mode: "Comfort"
    property int regeneration: 78
    property bool onePedal: true
    property bool creep: false

    readonly property int charge: 88
    property int chargeLimit: 80
    property bool preconditioning: true
    property bool scheduled: false

    property bool laneAssist: true
    property bool collisionWarning: true
    property bool blindSpot: true
    property color ambientColor: "#18CBF0"
    property int ambientLevel: 60
    property int brightness: 75
}
