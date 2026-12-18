import QtQuick

Rectangle {
    id: item
    property alias text: label.text
    property string icon: ""
    property color foreground: "#f4e8dc"
    property color highlight: "#f08724"
    property bool selected: false
    property int minimumWidth: 0
    property int padding: 6
    property alias hovered: pointer.containsMouse
    signal clicked(int button)
    signal scrolled(int delta)

    implicitWidth: Math.max(minimumWidth, Math.ceil(content.implicitWidth) + 2 * padding)
    color: selected ? highlight : hovered ? "#43240e" : "transparent"
    Behavior on color { ColorAnimation { duration: 110 } }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 4

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(20, implicitWidth)
            horizontalAlignment: Text.AlignHCenter
            visible: text !== ""
            text: item.icon
            textFormat: Text.PlainText
            color: label.color
            font.family: "Liga SFMono Nerd Font"
            font.weight: Font.DemiBold
            font.pixelSize: label.font.pixelSize
        }

        Text {
            id: label
            anchors.verticalCenter: parent.verticalCenter
            visible: text !== ""
            textFormat: Text.PlainText
            color: item.selected ? "#060405" : item.foreground
            font.family: "Liga SFMono Nerd Font"
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: mouse => item.clicked(mouse.button)
        onWheel: wheel => item.scrolled(wheel.angleDelta.y)
    }
}
