pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes

// Static drafting layer. The live instruments update independently of this canvas.
Canvas {
    id: field
    property int strength: -1
    property int sample: 0
    property color vpnColor: "#f08724"
    property string vpnState: "unknown"
    readonly property int activeRings: Math.max(0, Math.ceil(strength * 6 / 100))
    onVpnColorChanged: requestPaint()
    onPaint: {
        const c = getContext("2d")
        c.reset()
        function line(x,y,X,Y,color,w=1) {
            c.beginPath()
            c.moveTo(x,y)
            c.lineTo(X,Y)
            c.strokeStyle=color
            c.lineWidth=w
            c.stroke()
        }
        const amber="#f08724", rust="#7b4615", mint="#5ee39b"
        c.translate(572,410)
        function ring(r,color,w=1,n=8,phase=Math.PI/8) {
            c.beginPath()
            for(let i=0;i<n;i++) {
                const angle=phase+i*2*Math.PI/n
                const x=r*Math.cos(angle), y=r*Math.sin(angle)
                if (i===0) c.moveTo(x,y)
                else c.lineTo(x,y)
            }
            c.closePath()
            c.strokeStyle=color
            c.lineWidth=w
            c.stroke()
        }
        line(-522,0,455,0,rust)
        line(0,-380,0,413,rust)
        for(let i=0;i<8;i++) {
            c.rotate(Math.PI/4)
            line(80,0,390,0,"#43240e")
            line(305,-5,305,5,mint)
        }
        for(let i=0;i<180;i++) {
            c.rotate(Math.PI/90)
            line(357,0,i%5 ? 362 : 373,0,i%5 ? rust : amber, i%5 ? 1 : 2)
        }
        ring(354,rust,1,240)
        ring(381,"#43240e",1,240)
        for (const r of [328,290,250,207,163,119]) {
            ring(r,"#29160b",1)
        }
        ring(76,rust,1,4,0)
        line(59,-59,219,-219,field.vpnColor)
        line(219,-219,458,-219,field.vpnColor)
        line(-210,-210,-270,-270,amber)
        line(-270,-270,-521,-270,amber)
    }

    // Dim one ring at a time without blanking the signal reading.
    property int scanStep: -1
    onSampleChanged: {
        scanStep = activeRings > 0 ? 0 : -1
        if (scanStep >= 0) scan.restart()
    }
    Timer {
        id: scan
        interval: 150
        onTriggered: {
            if (field.scanStep + 1 < field.activeRings) {
                field.scanStep++
                restart()
            } else {
                field.scanStep = -1
            }
        }
    }

    Repeater {
        model: [119, 163, 207, 250, 290, 328]
        Item {
            id: band
            required property int index
            required property int modelData
            readonly property bool lit: index < field.activeRings
            readonly property real radius: modelData
            x: 572 - radius
            y: 410 - radius
            width: 2 * radius
            height: width
            visible: lit

            Shape {
                anchors.fill: parent
                ShapePath {
                    fillColor: "transparent"
                    strokeColor: band.index === field.scanStep ? "#7b4615" : "#f08724"
                    Behavior on strokeColor { ColorAnimation { duration: 90 } }
                    strokeWidth: band.index === field.activeRings - 1 ? 9 : 3
                    PathPolyline {
                        path: {
                            const points = []
                            for (let i = 0; i <= 8; i++) {
                                const angle = i * Math.PI / 4 + Math.PI / 8
                                points.push(Qt.point(band.radius * (1 + Math.cos(angle)),
                                                     band.radius * (1 + Math.sin(angle))))
                            }
                            return points
                        }
                    }
                }
            }
        }
    }

    Repeater {
        model: [94, 64, 34]
        Rectangle {
            required property int index
            required property int modelData
            width: modelData
            height: width
            x: 572 - width / 2
            y: 410 - height / 2
            rotation: 45
            color: "transparent"
            border.width: Math.round(width / 8)
            border.color: index === 2 ? "#f08724" : !field.activeRings ? "#43240e"
                : index === 1 ? "#b7611c" : "#7b4615"
            Behavior on border.color { ColorAnimation { duration: 350 } }
        }
    }

    Text {
        x: 572 - width / 2
        y: 410 - height / 2
        text: field.vpnState === "connected" ? "✓" : field.vpnState === "disconnected" ? "×" : "?"
        color: "#f08724"
        font { family: "JetBrainsMono Nerd Font"; pixelSize: 18; bold: true }
    }
}
