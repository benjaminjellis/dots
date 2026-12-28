pragma ComponentBehavior: Bound
import QtQuick

Rectangle {
    id: desktop
    property bool stealth: false
    color: "#000000"
    property string linkType: "unknown"
    property int wifiStrength: -1
    property int wifiSample: 0
    property string vpnState: "unknown"
    property string vpnCountry: ""
    property string vpnServer: ""
    readonly property color vpnColor: vpnState === "connected" ? mint : vpnState === "disconnected" ? "#e31c18" : amber
    property int cpu: 0
    property int ram: -1
    property int swap: -1
    property real pressure: -1
    property real totalGiB: 0
    property int power: -1
    property var audioNode: null
    property var bluetoothAudio: null
    property string sourceLabel: ""
    property string duration: ""
    readonly property color amber: "#f08724"
    readonly property color mint: "#5ee39b"

    Canvas {
        anchors.fill: parent
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const c = getContext("2d")
            c.reset()
            c.strokeStyle = "#242424"
            c.lineWidth = 1
            c.beginPath()
            for (let x = 0; x < width; x += 50) {
                for (let y = 24; y < height; y += 50) {
                    c.moveTo(x - 2, y); c.lineTo(x + 2, y)
                    c.moveTo(x, y - 2); c.lineTo(x, y + 2)
                }
            }
            c.stroke()
        }
    }

    component Readout: Text {
        color: desktop.amber
        font { family: "JetBrainsMono Nerd Font"; pixelSize: 16; bold: true }
    }
    component Kanji: Text {
        color: "#f4e8dc"
        font { family: "Noto Serif CJK JP"; pixelSize: 24; weight: Font.Black }
    }
    component Plate: Rectangle {
        property alias text: caption.text
        height: 30
        width: caption.implicitWidth+22
        color: desktop.amber
        Readout { id: caption; anchors.centerIn: parent; color: "#060405" }
    }

    Item {
        visible: !desktop.stealth
        width: 1600
        height: 900
        anchors.centerIn: parent
        // Fit smaller displays and limit enlargement on desktop monitors.
        scale: Math.min(1.3, parent.width / width, parent.height / height)
        Field {
            id: field
            width: 1050; height: 900
            strength: desktop.wifiStrength
            sample: desktop.wifiSample
            vpnState: desktop.vpnState
            vpnColor: desktop.vpnColor
        }
        Plate { x: 50; y: 52; text: "特務機関 NERV  //  極秘" }
        Row {
            x: 50; y: 105
            spacing: 12
            Readout {
                anchors.baseline: linkValue.baseline
                text: desktop.linkType === "wifi" ? "無線 LAN / Wi-Fi" : "通信状態 / LINK"
            }
            Readout {
                id: linkValue
                font.pixelSize: 22
                color: {
                    if (desktop.linkType === "offline") return "#ff6654"
                    if (desktop.wifiStrength < 0 || desktop.wifiStrength >= 70) return desktop.mint
                    return desktop.wifiStrength >= 40 ? desktop.amber : "#ff6654"
                }
                text: {
                    if (desktop.wifiStrength >= 0) return desktop.wifiStrength + "%"
                    if (desktop.linkType === "ethernet") return "有線接続"
                    if (desktop.linkType === "offline") return "未接続"
                    return "計測待ち"
                }
            }
        }
        Readout {
            x: 845; y: 161
            text: "PROTON VPN // " + (desktop.vpnState === "connected" ? "接続中" : desktop.vpnState === "disconnected" ? "未接続" : "状態不明")
            color: desktop.vpnColor
        }
        Readout {
            x: 870; y: 198; width: 185
            visible: desktop.vpnState === "connected"
            text: [desktop.vpnCountry, desktop.vpnServer].filter(value => value !== "").join(" / ")
            textFormat: Text.PlainText
            font.pixelSize: 14
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 11
            elide: Text.ElideRight
            color: "#f4e8dc"
        }
        Rectangle { x: 48; y: 571; width: 410; height: 57; color: "#e31c18" }
        Kanji { x: 61; y: 563; text: "汎用人型決戦兵器"; font.pixelSize: 43; font.letterSpacing: 5; color: "#060405" }
        Kanji {
            x: 38; y: 587
            text: "絶対領域"
            font.pixelSize: 170
            font.letterSpacing: -10
            style: Text.Outline
            styleColor: desktop.color
        }
        Rectangle { x: 50; y: 825; width: 978; height: 1; color: desktop.amber }
        Readout { x: 50; y: 836; text: "初号機    ／    EVANGELION TEST TYPE–01" }
        AudioPanel {
            x: 755; y: 700; width: 273; height: 112
            node: desktop.audioNode
            bluetoothDevice: desktop.bluetoothAudio
        }

        Item {
            x: 1080; y: 52; width: 470; height: 810
            Plate { text: "神経接続  //  SYNAPSE CONNECTORS" }
            Readout { anchors.right: parent.right; y: 2; text: "CPU " + desktop.cpu + "%"; color: desktop.amber; font.pixelSize: 19 }
            Connectors { y: 46; width: 470; height: 280; count: Math.round(desktop.cpu*48/100) }
            Rectangle { y: 335; width: parent.width; height: 1; color: desktop.amber }

            Plate { y: 359; text: "TRIAD CONSENSUS  //  三層決議" }
            Readout {
                anchors.right: parent.right; y: 361
                text: "RAM " + (desktop.ram >= 0 ? desktop.ram + "%" : "—")
                color: desktop.amber; font.pixelSize: 19
            }
            Triad {
                y: 411; width: 470; height: 200
                ram: desktop.ram
                swap: desktop.swap
                pressure: desktop.pressure
                totalGiB: desktop.totalGiB
            }
            Rectangle { y: 633; width: parent.width; height: 1; color: desktop.amber; visible: desktop.power >= 0 }
            Item {
                y: 659; width: 470; height: 140
                visible: desktop.power >= 0
                Plate { text: "主電源  //  POWER" }
                Kanji { y: 33; text: desktop.sourceLabel; font.pixelSize: 27 }
                Readout { x: 125; y: 47; text: desktop.duration; font.pixelSize: 17 }
                Readout {
                    anchors.right: parent.right
                    y: 1
                    text: desktop.power + "%"
                    font.pixelSize: 61
                    color: desktop.power < 20 ? "#ff6654" : desktop.amber
                }
                Row {
                    y: 94; spacing: 4
                    Repeater {
                        model: 34
                        Rectangle {
                            required property int index
                            width: 10; height: 28
                            Behavior on color { ColorAnimation { duration: 350 } }
                            color: index < Math.round(desktop.power*34/100) ? desktop.amber : "#29160b"
                        }
                    }
                }
            }
        }
    }
}
