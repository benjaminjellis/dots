import QtQuick
import Quickshell

PopupWindow {
    id: popup
    required property string heading
    required property Item body
    property color accent: "#f08724"
    property string detail: ""
    property bool expanded: false
    readonly property bool triggerHovered: anchor.item?.hovered ?? false

    // Arm once per entry so a click can dismiss the panel under the pointer.
    onTriggerHoveredChanged: {
        if (triggerHovered && !expanded) openDelay.restart()
        else openDelay.stop()
    }
    onExpandedChanged: openDelay.stop()

    Timer {
        id: openDelay
        interval: 350
        onTriggered: popup.expanded = true
    }
    HoverHandler {
        id: panelHover
        parent: popup.contentItem
        blocking: false
    }
    Timer {
        // Allow the pointer to cross the gap between the bar and the popup.
        interval: 250
        running: popup.expanded && !popup.triggerHovered && !panelHover.hovered
        onTriggered: popup.expanded = false
    }

    property real progress: expanded ? 1 : 0
    Behavior on progress {
        NumberAnimation {
            duration: popup.expanded ? 175 : 115
            easing.type: popup.expanded ? Easing.OutCubic : Easing.InQuad
        }
    }

    anchor.edges: Edges.Bottom | Edges.Left
    anchor.gravity: Edges.Bottom | Edges.Right
    anchor.margins.bottom: -9
    visible: progress > 0
    color: "transparent"
    implicitWidth: Math.max(240, body.implicitWidth + 32, header.implicitWidth + note.implicitWidth + 80)
    implicitHeight: body.implicitHeight + 62

    Rectangle {
        anchors.fill: parent
        color: "#0c0c0c"
        border.color: "#383838"
        radius: 6
        opacity: popup.progress
        enabled: popup.expanded
        transform: Translate { y: -12 * (1 - popup.progress) }

        Rectangle {
            x: 16; height: 2
            width: (parent.width - 32) * popup.progress
            color: popup.accent
        }
        Stripes { x: 18; y: 16; accent: popup.accent }
        Text {
            id: header
            x: 42; y: 13
            text: popup.heading
            color: popup.accent
            font { family: "Liga SFMono Nerd Font"; pixelSize: 13; bold: true; letterSpacing: 1 }
        }
        Text {
            id: note
            anchors { right: parent.right; rightMargin: 16; baseline: header.baseline }
            text: popup.detail
            color: "#b4a28c"
            font { family: "Liga SFMono Nerd Font"; pixelSize: 12 }
        }
        Rectangle { x: 16; y: 39; width: parent.width - 32; height: 1; color: "#303030" }
        Item {
            x: 16; y: 48
            width: parent.width - 32
            height: popup.body.implicitHeight
            children: [popup.body]
        }
    }
}
