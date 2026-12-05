import QtQuick
import Quickshell
import Quickshell.Io

BarItem {
    id: item
    property var entry
    property string currentInputMethod: ""
    readonly property string modeIcon: entry?.icon || ""

    visible: !!entry || currentInputMethod !== ""
    minimumWidth: 34
    text: {
        if (modeIcon.includes("hiragana") || modeIcon.includes("katakana")) return "あ"
        if (modeIcon.includes("alpha_") || modeIcon.includes("direct") || modeIcon.includes("keyboard")) return "A"
        return currentInputMethod === "mozc" ? "あ" : "A"
    }
    onClicked: button => {
        if (button === Qt.LeftButton) {
            if (entry) entry.activate()
            else Quickshell.execDetached(["fcitx5-remote", "-t"])
        } else if (button === Qt.RightButton && entry?.hasMenu) menu.open()
    }

    Timer {
        interval: 500
        running: !item.entry
        repeat: true
        triggeredOnStart: true
        onTriggered: queryInputMethod.running = true
    }

    Process {
        id: queryInputMethod
        command: ["fcitx5-remote", "--check", "-n"]
        stdout: StdioCollector {
            onStreamFinished: item.currentInputMethod = text.trim()
        }
    }

    QsMenuAnchor {
        id: menu
        menu: item.entry?.menu ?? null
        anchor.item: item
    }
}
