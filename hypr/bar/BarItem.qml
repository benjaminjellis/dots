import QtQuick

Rectangle {
    id: control
    property alias text: label.text
    property string icon: ""
    property color foreground: "#d0b892"
    property color highlight: "#f08724"
    property bool selected: false
    property real level: -1
    property real maximumTextWidth: Infinity
    property int minimumWidth: 0
    property int padding: 6
    property alias hovered: pointer.containsMouse
    signal clicked(int button)
    signal scrolled(int delta)

    implicitWidth: Math.max(minimumWidth, Math.ceil(content.implicitWidth) + 2 * padding)
    radius: 4
    color: selected ? highlight : hovered ? "#392a1e" : "transparent"
    Behavior on color { ColorAnimation { duration: 110 } }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 4
        scale: pointer.pressed ? 0.94 : 1
        Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(20, implicitWidth)
            horizontalAlignment: Text.AlignHCenter
            visible: text !== ""
            text: control.icon
            textFormat: Text.PlainText
            color: control.level >= 0 && !control.selected ? control.highlight : label.color
            font.family: "Liga SFMono Nerd Font"
            font.weight: Font.DemiBold
            font.pixelSize: label.font.pixelSize
        }

        Text {
            id: label
            width: Math.min(implicitWidth, control.maximumTextWidth)
            elide: Text.ElideMiddle
            anchors.verticalCenter: parent.verticalCenter
            visible: text !== ""
            textFormat: Text.PlainText
            color: control.selected ? "#000000" : control.foreground
            font.family: "Liga SFMono Nerd Font"
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }
    }

    Row {
        id: meter
        visible: control.level >= 0 && !control.selected
        anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
        spacing: 1
        readonly property int steps: 20
        readonly property int filled: control.level > 0 ? Math.max(1, Math.round(control.level * steps)) : 0

        Repeater {
            model: meter.visible ? meter.steps : 0
            Slant {
                required property int index
                width: 2; height: 4
                color: index < meter.filled ? control.highlight : "#414141"
                Behavior on color { ColorAnimation { duration: 95 } }
            }
        }
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: mouse => control.clicked(mouse.button)
        onWheel: wheel => control.scrolled(wheel.angleDelta.y)
    }
}
