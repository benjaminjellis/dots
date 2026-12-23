import QtQuick

Row {
    spacing: 3
    Repeater {
        model: 3
        Slant {
            required property int index
            width: 3; height: 12
            color: "#f08724"
            opacity: 0.28 + index * 0.32
        }
    }
}
