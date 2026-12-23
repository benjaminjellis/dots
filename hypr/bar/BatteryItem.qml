import QtQuick
import Quickshell
import Quickshell.Services.UPower

BarItem {
    id: item
    property var device
    property bool onBattery
    property bool showPercentage
    signal togglePercentage()
    readonly property int percent: Math.round((device?.percentage || 0) * 100)
    readonly property bool charging: device?.state === UPowerDeviceState.Charging
    readonly property bool full: device?.state === UPowerDeviceState.FullyCharged
    readonly property real remainingSeconds: charging ? (device?.timeToFull || 0) : onBattery ? (device?.timeToEmpty || 0) : 0
    readonly property real changeRate: device?.changeRate || 0
    readonly property var levelIcons: ["󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"]
    readonly property var chargeIcons: ["󰢜", "󰂆", "󰂇", "󰂈", "󰢝", "󰂉", "󰢞", "󰂊", "󰂋", "󰂅"]
    readonly property int iconIndex: Math.max(0, Math.min(9, Math.floor((device?.percentage || 0) * 10)))

    visible: device?.isPresent ?? false
    highlight: "#e31c18"
    foreground: charging || full ? "#5ee39b" : "#f08724"
    selected: onBattery && percent <= 30
    text: (full ? chargeIcons[9] : (charging ? chargeIcons : levelIcons)[iconIndex]) + (showPercentage ? " " + percent + "%" : "")
    onClicked: button => {
        if (button === Qt.RightButton) togglePercentage()
        else if (button === Qt.LeftButton) details.expanded = !details.expanded
    }

    BarPopup {
        id: details
        anchor.item: item
        heading: item.onBattery ? "内部電源" : "外部電源"
        detail: item.full ? "充電完了" : item.charging ? "充電中" : "放電"
        body: Column {
            spacing: 10
            Row {
                spacing: 20
                PopupLabel { text: item.percent + "%"; font { pixelSize: 28; bold: true } }
                PopupLabel {
                    anchors.verticalCenter: parent.verticalCenter
                    text: item.changeRate > 0 ? item.changeRate.toFixed(1) + " W " + (item.charging ? "充電" : "放電") : "電力計測中"
                }
            }
            PopupMeter {
                fraction: details.progress * item.percent / 100
                accent: item.selected ? "#ff6654" : item.foreground
            }
            PopupLabel {
                visible: !item.full
                text: {
                    const minutes = Math.ceil(item.remainingSeconds / 60)
                    const duration = minutes >= 60 ? Math.floor(minutes / 60) + "h " + minutes % 60 + "m" : minutes + "m"
                    return minutes > 0 ? duration + (item.charging ? " 後に充電完了" : " 残り") : "残り時間未定"
                }
            }
        }
        MouseArea { anchors.fill: parent; onClicked: details.expanded = false }
    }
}
