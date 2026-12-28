import QtQuick

Row {
    id: stripes
    property color accent: "#f08724"
    spacing: 3
    Repeater {
        model: 3
        Slant {
            required property int index
            width: 3; height: 12
            color: stripes.accent
            opacity: 0.28 + index * 0.32
        }
    }
}
