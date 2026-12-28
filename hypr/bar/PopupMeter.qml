import QtQuick

Row {
    id: meter
    required property real fraction
    property color accent: "#f08724"
    spacing: 2
    Repeater {
        model: 32
        Slant {
            required property int index
            width: 6; height: 6
            color: index < Math.round(meter.fraction * 32) ? meter.accent : "#343434"
            Behavior on color { ColorAnimation { duration: 100 } }
        }
    }
}
