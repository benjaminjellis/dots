pragma ComponentBehavior: Bound
import QtQuick

// Memory instruments based on the compact Triad at https://www.ff.bio/ui/evangelion
Item {
    id: triad
    required property int ram
    required property int swap
    required property real pressure
    required property real totalGiB
    readonly property color amber: "#f08724"
    readonly property color mint: "#5ee39b"
    readonly property color ink: "#060405"
    readonly property color gold: "#f08724"
    readonly property color red: "#e31c18"
    readonly property color redInk: "#2c0402"
    readonly property int votes: Number(cortex.approves) + Number(medulla.approves) + Number(thalamus.approves)
    readonly property int present: Number(ram >= 0) + Number(swap >= 0) + Number(pressure >= 0)
    readonly property bool majority: votes > present / 2

    component Label: Text {
        color: triad.amber
        font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 }
    }

    component Chamber: Item {
        id: node
        required property string name
        required property string metric
        required property real value
        required property var outline
        property bool leftBadge: false
        property real warning: 80
        property real limit: 95
        readonly property bool approves: value >= 0 && value < limit
        readonly property bool rejected: value >= limit
        readonly property color status: value < 0 ? "#12090a" : rejected ? triad.red : value >= warning ? triad.gold : triad.mint
        readonly property color textColor: value < 0 ? "#6bf4e8dc" : rejected ? triad.redInk : value >= warning ? "#1d1200" : "#04140a"
        height: 76
        Canvas {
            anchors.fill: parent
            anchors.margins: -1
            property color chamberFill: node.status
            onChamberFillChanged: requestPaint()
            onPaint: {
                const c = getContext("2d")
                c.reset()
                c.translate(1, 1)
                c.beginPath()
                const points = node.outline
                c.moveTo(points[0].x, points[0].y)
                for (let i = 1; i < points.length; i++)
                    c.lineTo(points[i].x, points[i].y)
                c.closePath()
                c.fillStyle = chamberFill
                c.fill()
                c.lineWidth = 2
                c.strokeStyle = node.value < 0 ? "#6b3a14" : triad.amber
                c.stroke()
            }
        }
        Column {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: node === cortex ? -3 : 5
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                color: node.textColor
                font.pixelSize: 16
                text: node.name
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                color: node.textColor
                opacity: 0.8
                text: node.metric + " " + (node.value < 0 ? "—" : node.value + "%")
            }
        }
        Rectangle {
            width: 20; height: 40
            x: node.leftBadge ? -26 : node.width + 6
            color: node.rejected ? triad.red : triad.ink
            border { width: 1.5; color: node.rejected ? triad.red : triad.amber }
            Behavior on color { ColorAnimation { duration: 250 } }
            Label {
                anchors.centerIn: parent
                color: node.rejected ? triad.redInk : node.approves ? triad.mint : triad.gold
                font.family: "Noto Serif CJK JP"
                text: node.value < 0 ? "休\n止" : node.approves ? "可\n決" : "否\n決"
            }
        }
    }

    // Nine steps toward the hub, then four beats of silence between packets.
    Timer {
        id: pulse
        property int beat: 0
        interval: 140
        repeat: true
        running: triad.visible && triad.votes > 0
        onTriggered: beat = (beat + 1) % 13
    }

    // Three insulated buses converge behind the central plate.
    Repeater {
        model: [-1, 0, 1]
        Rectangle {
            id: bus
            required property int modelData
            required property int index
            readonly property int step: (pulse.beat + [7, 2, 10][index]) % 13
            readonly property var chamber: [medulla, cortex, thalamus][index]
            readonly property int chamberEdge: modelData === 0 ? 39 : 82
            readonly property int hubEdge: modelData === 0 ? 14 : 46
            x: 235; y: 111
            width: modelData === 0 ? 60 : 147
            height: 16
            transformOrigin: Item.Left
            rotation: modelData === 0 ? -90 : modelData < 0 ? 166 : 14
            color: chamber.rejected ? triad.red : "#5a2a06"
            border { color: bus.chamber.rejected ? "#ff5a3c" : triad.amber; width: 2 }

            Rectangle {
                objectName: "packet" + bus.index
                visible: bus.chamber.approves && bus.step < 9
                width: 9; height: 9
                color: triad.mint
                anchors.verticalCenter: parent.verticalCenter
                x: bus.chamberEdge - (bus.chamberEdge - bus.hubEdge) * (bus.step + 1) / 10 - width / 2
                rotation: -bus.rotation
            }
        }
    }
    Chamber {
        id: cortex
        x: 154; y: 4; width: 162
        name: "CORTEX·2"; metric: "RAM"; value: triad.ram
        outline: [Qt.point(0,0), Qt.point(162,0), Qt.point(162,47), Qt.point(133,76),
                  Qt.point(29,76), Qt.point(0,47), Qt.point(0,0)]
    }
    Chamber {
        id: medulla
        x: 26; y: 119; width: 137
        name: "MEDULLA·3"; metric: "SWAP"; value: triad.swap
        leftBadge: true
        outline: [Qt.point(0,0), Qt.point(110,0), Qt.point(137,27), Qt.point(137,76),
                  Qt.point(0,76), Qt.point(0,0)]
    }
    Chamber {
        id: thalamus
        x: 307; y: 119; width: 137
        name: "THALAMUS·1"; metric: "PSI"; value: triad.pressure
        warning: 1; limit: 10
        outline: [Qt.point(0,27), Qt.point(27,0), Qt.point(137,0), Qt.point(137,76),
                  Qt.point(0,76), Qt.point(0,27)]
    }
    Rectangle {
        x: 190; y: 105; width: 90; height: 28
        color: triad.ink
        border { color: triad.amber; width: 2 }
        Label {
            anchors.centerIn: parent
            text: "TRIAD"
            font { family: "Noto Serif CJK JP"; pixelSize: 16; letterSpacing: 2 }
        }
    }
    Label { y: 2; text: "記憶領域"; font.pixelSize: 17 }
    Label { y: 31; text: "RAM  " + (triad.totalGiB > 0 ? triad.totalGiB.toFixed(2) + " GiB" : "—") }
    Label { y: 51; text: "PSI  /  10秒平均" }
    Label {
        anchors.right: parent.right
        text: "決議"
        font { family: "Noto Serif CJK JP"; pixelSize: 25; weight: Font.Black }
    }
    Rectangle {
        anchors.right: parent.right
        y: 44; width: 81; height: 24
        id: result
        readonly property bool rejected: triad.present > 0 && !triad.majority
        color: rejected ? triad.red : triad.ink
        border { width: 1.5; color: result.rejected ? triad.red : triad.present ? triad.mint : triad.gold }
        Label {
            anchors.centerIn: parent
            color: result.rejected ? triad.redInk : triad.present ? triad.mint : triad.gold
            font.family: "Noto Serif CJK JP"
            text: !triad.present ? "計測中" : (triad.majority ? "可決 " : "否決 ") + triad.votes + "/" + triad.present
        }
    }
}
