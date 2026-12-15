pragma ComponentBehavior: Bound
import QtQuick

// Compact segmented meter and status plate inspired by ff.bio/ui/evangelion.
Rectangle {
    id: panel
    property var node: null
    property var bluetoothDevice: null
    color: "transparent"
    readonly property bool available: !!node?.audio
    readonly property bool muted: node?.audio?.muted ?? false
    readonly property int volume: Math.round((node?.audio?.volume || 0) * 100)
    readonly property int battery: bluetoothDevice?.batteryAvailable ? Math.round(bluetoothDevice.battery * 100) : -1
    readonly property color amber: "#f08724"
    readonly property color mint: "#5ee39b"
    readonly property color statusColor: !available ? "#9a918a" : muted ? "#e31c18" : mint
    readonly property string deviceName: bluetoothDevice?.name || node?.description || node?.nickname || node?.name || "出力未接続 // NO OUTPUT"

    component Label: Text {
        color: panel.amber
        textFormat: Text.PlainText
        font { family: "JetBrainsMono Nerd Font"; pixelSize: 11; bold: true }
    }

    Rectangle {
        width: 187; height: 24
        color: "#29160b"
        border.color: "#7b4615"
        Label { anchors.centerIn: parent; text: "音声回線 // AUDIO LINK"; font.pixelSize: 12 }
    }
    Rectangle {
        anchors.right: parent.right
        width: 72; height: 24
        color: panel.available && panel.muted ? panel.statusColor : "transparent"
        border { width: 1; color: panel.statusColor }
        Label {
            anchors.centerIn: parent
            text: !panel.available ? "OFFLINE" : panel.muted ? "MUTED" : "READY"
            color: panel.available && panel.muted ? "#060405" : panel.statusColor
        }
    }
    Label {
        y: 34; width: parent.width - 80
        text: panel.deviceName
        elide: Text.ElideRight
        color: "#f4e8dc"
        font.pixelSize: 15
    }
    Label {
        anchors.right: parent.right; y: 28
        text: panel.available ? panel.volume + "%" : "—"
        color: panel.available ? panel.amber : panel.statusColor
        font.pixelSize: 25
    }
    Row {
        y: 62; spacing: 3
        Repeater {
            model: 23
            Rectangle {
                required property int index
                width: (panel.width - 22 * 3) / 23; height: 23
                radius: width / 2
                readonly property bool lit: panel.available && !panel.muted && index < Math.round(Math.min(100, panel.volume) * 23 / 100)
                color: lit ? panel.amber : "#29160b"
                border { width: 1; color: lit ? "#ffcf55" : "#43240e" }
                Behavior on color { ColorAnimation { duration: 120 } }
            }
        }
    }
    Repeater {
        model: 24
        Item {
            required property int index
            x: index * panel.width / 23
            y: 56
            Rectangle { width: 1; height: parent.index % 5 === 0 ? 4 : 2; color: "#9a918a" }
            Rectangle { y: 32; width: 1; height: parent.index % 5 === 0 ? 4 : 2; color: "#9a918a" }
        }
    }
    Label {
        y: 96
        text: (panel.bluetoothDevice ? "BT" : "OUTPUT") + " / 音量"
        color: "#9a918a"
    }
    Label {
        anchors.right: parent.right; y: 96
        text: "BAT " + (panel.battery >= 0 ? panel.battery + "%" : "—")
        color: panel.battery < 0 ? "#9a918a" : panel.battery <= 20 ? "#ff6654" : panel.amber
    }
}
