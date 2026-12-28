// @ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Wayland

ShellRoot {
    id: root

    // Helium exposes all tabs as Chromium, so match the Spotify app window too.
    readonly property MprisPlayer spotify: Mpris.players.values.find(player =>
        player.identity.toLowerCase() === "spotify"
        || player.dbusName.startsWith("org.mpris.MediaPlayer2.spotify")
        || (/chromium|helium|chrome/i.test(player.dbusName) && player.trackTitle
            && ToplevelManager.toplevels.values.some(window =>
                window.appId.startsWith("chrome-open.spotify.com__")
                && window.title.startsWith(player.trackTitle + " • ")))) ?? null

    Connections {
        target: Quickshell
        function onReloadCompleted() { Quickshell.inhibitReloadPopup() }
    }

    readonly property color amber: "#f08724"
    readonly property color ivory: "#d0b892"
    component Divider: Item {
        width: 9
        height: parent.height
        Rectangle {
            anchors.centerIn: parent
            width: 1; height: 14; rotation: 18
            color: "#565656"
        }
    }

    property var vpn: ({})
    property string linkType: "unknown"
    property int wifiStrength: -1
    property int wifiSample: 0
    property string network: ""
    property string networkDetails: "未接続"
    property string brightness: ""
    property int pendingBrightnessStep: 0
    property string overlayLabel: ""
    property int overlayPercent: 0
    property string overlayScreen: ""
    readonly property bool showBrightness: Quickshell.env("DOTS_BAR_BRIGHTNESS") === "1"
    property bool keepAwake: false
    FileView {
        id: hostnameFile
        path: "/etc/hostname"
        blockLoading: true
    }
    readonly property bool isThopter: hostnameFile.text().trim() === "thopter"
    property bool stealth: isThopter
    property bool showBatteryPercent: true
    readonly property var inputMethod: SystemTray.items.values.find(item => item.id.toLowerCase() === "fcitx") || null
    readonly property var battery: UPower.displayDevice
    readonly property var audio: Pipewire.defaultAudioSink?.audio
    readonly property var bluetoothAudio: {
        const sink = Pipewire.defaultAudioSink
        if (!sink) return null
        const address = String(sink.properties["api.bluez5.address"] || "").toLowerCase().replace(/:/g, "_")
        const name = sink.name.toLowerCase()
        return Bluetooth.devices.values.find(device => {
            const key = device.address.toLowerCase().replace(/:/g, "_")
            return device.connected && key !== "" && (key === address || name.includes(key))
        }) || null
    }
    readonly property var audioOutputs: Pipewire.nodes.values.filter(node => node.isSink && !node.isStream)
    readonly property var bluetoothAdapter: Bluetooth.defaultAdapter
    readonly property var connectedDevices: Bluetooth.devices.values.filter(device => device.connected)
    readonly property bool bluetoothConnected: connectedDevices.length > 0
    readonly property var workspaces: {
        const ids = new Set([1, 2, 3, 4, 5])
        for (const workspace of Hyprland.workspaces.values)
            if (workspace.id > 0) ids.add(workspace.id)
        return Array.from(ids).sort((a, b) => a - b)
    }
    readonly property var workspaceIcons: ["", "一", "二", "三", "四", "五", "六", "七", "八", "九", "十"]
    readonly property string today: Qt.formatDate(clock.date, "M月d日") + "（" + "日月火水木金土"[clock.date.getDay()] + "）"
    Telemetry { id: stats }

    function refreshStatus() {
        vpnStatus.running = true
        networkStatus.running = true
    }

    function applyBrightnessStep() {
        if (setBacklight.running || !pendingBrightnessStep) return
        const step = pendingBrightnessStep
        pendingBrightnessStep = 0
        setBacklight.command = ["brightnessctl", "-c", "backlight", "-m", "set", Math.abs(step) + (step > 0 ? "%+" : "%-")]
        setBacklight.running = true
    }

    function changeBrightness(step) {
        pendingBrightnessStep += step
        applyBrightnessStep()
    }

    function showOverlay(label, percent) {
        overlayLabel = label
        overlayPercent = percent
        overlayScreen = Hyprland.focusedMonitor?.name || Quickshell.screens[0]?.name || ""
        overlayTimeout.restart()
    }

    function showVolume() {
        if (!audio) return
        showOverlay(audio.muted ? " //  MUTE" : "//  VOLUME", audio.muted ? 0 : Math.round(audio.volume * 100))
    }

    IpcHandler {
        target: "barBrightness"
        function step(amount: int): void {
            if (root.showBrightness) root.changeBrightness(Math.max(-100, Math.min(100, amount)))
        }
    }

    Connections {
        target: root.audio || null
        function onVolumesChanged() { root.showVolume() }
        function onMutedChanged() { root.showVolume() }
    }

    Timer { id: overlayTimeout; interval: 1400 }

    SystemClock { id: clock; precision: SystemClock.Minutes }
    PwObjectTracker { objects: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : [] }

    Timer { interval: 5000; repeat: true; running: true; triggeredOnStart: true; onTriggered: root.refreshStatus() }
    Timer {
        interval: 1000
        repeat: true
        running: root.showBrightness
        triggeredOnStart: true
        onTriggered: { if (!setBacklight.running) backlightStatus.running = true }
    }
    Process {
        id: vpnStatus
        command: ["python3", Quickshell.env("HOME") + "/.config/hypr/bar/protonvpn-status.py"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.vpn = JSON.parse(text) }
                catch (error) { root.vpn = {} }
            }
        }
    }
    Process {
        id: networkStatus
        command: ["sh", "-c", "nmcli -t -f IN-USE,SIGNAL,SSID device wifi list --rescan no; nmcli -m multiline -f GENERAL.DEVICE,GENERAL.TYPE,GENERAL.STATE,IP4.ADDRESS,IP6.ADDRESS device show"]
        environment: ({ LC_ALL: "C" })
        stdout: StdioCollector {
            onStreamFinished: {
                const wifi = text.match(/^\*:(\d+):(.*)$/m)
                const connected = text.split(/^GENERAL\.DEVICE:[ \t]*/m).slice(1)
                    .filter(device => /^GENERAL\.STATE:[ \t]*100\b/m.test(device))
                const wireless = connected.find(device => /^GENERAL\.TYPE:[ \t]*wifi$/m.test(device))
                const wired = connected.find(device => /^GENERAL\.TYPE:[ \t]*ethernet$/m.test(device))
                const device = wireless || wired
                const name = device?.split("\n")[0]?.trim()
                const ssid = wifi?.[2].replace(/\\([:\\])/g, "$1")
                const address = device?.match(/^IP4\.ADDRESS\[\d+\]:[ \t]*([^/\s]+)/m)?.[1]
                    || device?.match(/^IP6\.ADDRESS\[\d+\]:[ \t]*([^/\s]+)/m)?.[1]
                root.linkType = wireless ? "wifi" : wired ? "ethernet" : text.trim() ? "offline" : "unknown"
                root.wifiStrength = wireless && wifi ? Math.min(100, Number(wifi[1])) : -1
                if (root.wifiStrength >= 0) root.wifiSample++
                root.network = wireless ? (wifi ? " (" + wifi[1] + "%)" : "") : wired ? " " + name : ""
                root.networkDetails = device ? (wireless ? ssid || name : name) + "\n" + (address || "No local IP") : "未接続"
            }
        }
    }
    Process {
        id: backlightStatus
        command: ["brightnessctl", "-c", "backlight", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!setBacklight.running) root.brightness = text.trim().split(",")[3] || ""
            }
        }
    }
    Process {
        id: setBacklight
        stdout: StdioCollector {
            onStreamFinished: {
                const percent = text.trim().split(",")[3]
                if (/^\d+%$/.test(percent || "")) {
                    root.brightness = percent
                    root.showOverlay("//  brightness", parseInt(percent, 10))
                }
            }
        }
        onRunningChanged: { if (!running) root.applyBrightnessStep() }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: bar
            required property var modelData
            screen: modelData
            anchors { top: true; left: true; right: true }
            margins.top: 6
            implicitHeight: 38
            exclusiveZone: 34
            WlrLayershell.namespace: "quickshell-bar"
            color: "transparent"

            PanelWindow {
                screen: bar.screen
                anchors { left: true; right: true; top: true; bottom: true }
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.namespace: "geofront"
                WlrLayershell.layer: WlrLayer.Bottom
                mask: Region {}
                color: "#000000"
                Geofront {
                    stealth: root.stealth
                    anchors.fill: parent
                    linkType: root.linkType
                    wifiStrength: root.wifiStrength
                    wifiSample: root.wifiSample
                    vpnState: root.vpn.class || "unknown"
                    vpnCountry: root.vpn.country || ""
                    vpnServer: root.vpn.server || ""
                    cpu: stats.cpu
                    ram: stats.ram
                    swap: stats.swap
                    pressure: stats.pressure
                    totalGiB: stats.totalGiB
                    audioNode: Pipewire.defaultAudioSink
                    bluetoothAudio: root.bluetoothAudio
                    power: (root.battery?.isPresent ?? false) ? batteryButton.percent : -1
                    sourceLabel: UPower.onBattery ? "内部電源" : "外部電源"
                    duration: {
                        const minutes = Math.ceil(batteryButton.remainingSeconds / 60)
                        if (!minutes) return batteryButton.full ? "充電完了" : ""
                        return (UPower.onBattery ? "残り " : "充電 ") + Math.floor(minutes/60) + ":" + String(minutes%60).padStart(2,"0")
                    }
                }
            }

            PanelWindow {
                screen: bar.screen
                visible: overlayTimeout.running && root.overlayScreen === bar.modelData.name
                anchors.bottom: true
                margins.bottom: 80
                implicitWidth: 320
                implicitHeight: 82
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.namespace: "quickshell-eva-osd"
                WlrLayershell.layer: WlrLayer.Overlay
                mask: Region {}
                color: "#080808"
                Rectangle { anchors.fill: parent; color: "transparent"; border.color: "#f08724" }
                Text {
                    x: 16; y: 10
                    text: root.overlayLabel + "   " + root.overlayPercent + "%"
                    font { family: "JetBrainsMono Nerd Font"; pixelSize: 18; bold: true }
                    color: "#f08724"
                }
                Row {
                    x: 17; y: 44; spacing: 3
                    Repeater {
                        model: 24
                        Rectangle {
                            required property int index
                            width: 9; height: 21
                            color: index < Math.round(root.overlayPercent*24/100) ? root.amber : "#292929"
                        }
                    }
                }
            }

            IdleInhibitor { window: bar; enabled: root.keepAwake }

            // Keep the shadow inside the layer without reserving extra desktop space.
            Repeater {
                model: [leftItems, music, calendar, rightItems]
                Item {
                    required property var modelData
                    visible: modelData.visible
                    readonly property int inset: modelData === music ? 0 : modelData === rightItems ? 10 : 15
                    x: modelData.x - inset
                    width: modelData.width + 2 * inset
                    height: 34
                    Repeater {
                        model: 4
                        Rectangle {
                            required property int index
                            x: -index
                            y: 1
                            width: parent.width + 2 * index
                            height: parent.height + index
                            radius: height / 2
                            color: "#18000000"
                        }
                    }
                }
            }

            Repeater {
                model: [leftItems, calendar, rightItems]
                Rectangle {
                    id: capsule
                    required property var modelData
                    readonly property int inset: modelData === rightItems ? 10 : 15
                    x: modelData.x - inset
                    width: modelData.width + 2 * inset
                    height: 34
                    radius: height / 2
                    gradient: Gradient {
                        GradientStop { position: 0; color: "#d8211e1b" }
                        GradientStop { position: 0.52; color: "#cf100f0e" }
                        GradientStop { position: 1; color: "#ed070707" }
                    }
                    readonly property bool isClock: modelData === calendar
                    border.color: isClock ? "#41494a" : "#544b41"
                    Rectangle {
                        anchors { top: parent.top; topMargin: 1; horizontalCenter: parent.horizontalCenter }
                        width: parent.width - parent.height
                        height: 1
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: "transparent" }
                            GradientStop { position: 0.5; color: capsule.isClock ? "#44dcecea" : "#55ffe2b6" }
                            GradientStop { position: 1; color: "transparent" }
                        }
                    }
                }
            }

            Row {
                id: calendar
                anchors.verticalCenterOffset: -2
                readonly property real minX: music.visible ? music.x + music.width + 26 : leftItems.x + leftItems.width + 40
                readonly property real available: rightItems.x - minX - 36
                readonly property bool spacious: bar.width > 1150 && available > 275
                x: Math.round(Math.max(minX,
                    Math.min((bar.width - width) / 2, rightItems.x - width - 36)))
                anchors.verticalCenter: parent.verticalCenter
                spacing: 12
                Text {
                    visible: calendar.spacious
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.today
                    font { family: "Liga SFMono Nerd Font"; pixelSize: 13; weight: Font.DemiBold }
                    color: "#a2aba9"
                }
                Item {
                    width: 86; height: 24
                    Slant {
                        anchors.fill: parent
                        radius: 3
                        border.color: "#394143"
                        gradient: Gradient {
                            GradientStop { position: 0; color: "#090e10" }
                            GradientStop { position: 1; color: "#222a2c" }
                        }
                        Repeater {
                            model: [6, 79]
                            Rectangle {
                                required property int modelData
                                x: modelData
                                anchors.verticalCenter: parent.verticalCenter
                                width: 1; height: 8
                                color: "#758785"
                            }
                        }
                    }
                    Text {
                        anchors.centerIn: parent
                        text: Qt.formatTime(clock.date, "HH:mm")
                        font { family: "Liga SFMono Nerd Font"; pixelSize: 16; weight: Font.DemiBold; letterSpacing: 1 }
                        color: "#c1cfcd"
                    }
                }
            }

            Row {
                id: leftItems
                anchors { left: parent.left; leftMargin: 25; top: parent.top; bottom: parent.bottom; topMargin: 5; bottomMargin: 9 }

                BarItem {
                    height: parent.height
                    icon: ""
                    text: ""
                    foreground: root.amber
                    selected: root.stealth
                    onClicked: root.stealth = !root.stealth
                }
                Divider {}
                Item { width: 5; height: 1 }
                Item {
                    id: rail
                    readonly property int step: bar.width < 1150 ? 27 : 37
                    readonly property int active: root.workspaces.indexOf(Hyprland.monitorFor(bar.screen)?.activeWorkspace?.id ?? -1)
                    width: step * root.workspaces.length
                    height: parent.height
                    Slant { anchors.fill: parent; color: "#191919" }
                    Slant {
                        visible: rail.active >= 0
                        readonly property real targetX: rail.step * Math.max(0, rail.active)
                        property real position: targetX
                        Behavior on position { NumberAnimation { duration: 210; easing.type: Easing.OutCubic } }
                        readonly property real stretch: Math.min(rail.step * 0.45, Math.abs(targetX - position) * 0.65)
                        width: rail.step + stretch
                        height: parent.height
                        x: position - (targetX < position ? stretch : 0)
                        radius: 2
                        gradient: Gradient {
                            GradientStop { position: 0; color: "#ffb362" }
                            GradientStop { position: 1; color: root.amber }
                        }
                    }
                    Repeater {
                        model: root.workspaces
                        BarItem {
                            required property int index
                            required property int modelData
                            x: index * rail.step
                            width: rail.step
                            height: rail.height
                            text: root.workspaceIcons[modelData] || String(modelData)
                            color: "transparent"
                            foreground: index === rail.active ? "#000000" : hovered ? root.amber
                                : Hyprland.workspaces.values.some(w => w.id === modelData && w.toplevels.values.length > 0)
                                    ? root.ivory : "#898989"
                            onClicked: Hyprland.dispatch('hl.dsp.focus({ workspace = "' + modelData + '" })')
                            onScrolled: delta => {
                                if (delta) Hyprland.dispatch('hl.dsp.focus({ workspace = "' + (delta > 0 ? "e+1" : "e-1") + '" })')
                            }
                        }
                    }
                }
            }

            BarItem {
                id: music
                x: leftItems.x + leftItems.width + 26
                readonly property real room: rightItems.x - x - 148
                visible: root.spotify !== null && room >= 42
                height: 34
                padding: 11
                radius: height / 2
                property real glow: hovered ? 1 : 0
                Behavior on glow { NumberAnimation { duration: 190; easing.type: Easing.OutCubic } }
                gradient: Gradient {
                    GradientStop { position: 0; color: Qt.tint("#112c24", Qt.rgba(0.17, 1, 0.62, 0.10 * music.glow)) }
                    GradientStop { position: 0.55; color: Qt.tint("#0a1d18", Qt.rgba(0, 0.9, 0.48, 0.06 * music.glow)) }
                    GradientStop { position: 1; color: "#041610" }
                }
                border.color: Qt.rgba(0.33, 1, 0.69, 0.22 + 0.18 * glow)
                foreground: hovered ? "#abd4bd" : root.spotify?.isPlaying ? "#82bd9d" : "#79988a"
                Behavior on foreground { ColorAnimation { duration: 150 } }

                Rectangle {
                    anchors { top: parent.top; topMargin: 1; horizontalCenter: parent.horizontalCenter }
                    height: 1
                    width: (parent.width - 12) * (0.44 + 0.48 * music.glow)
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: "transparent" }
                        GradientStop { position: 0.5; color: "#667bbf99" }
                        GradientStop { position: 1; color: "transparent" }
                    }
                }

                icon: ""
                maximumTextWidth: Math.max(0, Math.min(220, room - 46))
                text: room >= 125 && root.spotify
                    ? [root.spotify.trackTitle, root.spotify.trackArtist].filter(Boolean).join(" • ") : ""
                onClicked: button => {
                    if (button === Qt.LeftButton && root.spotify?.canTogglePlaying) root.spotify.togglePlaying()
                    if (button === Qt.RightButton && root.spotify?.canGoNext) root.spotify.next()
                    if (button === Qt.MiddleButton && root.spotify?.canGoPrevious) root.spotify.previous()
                }

                BarPopup {
                    id: nowPlaying
                    anchor.item: music
                    heading: "  SPOTIFY"
                    accent: "#82bd9d"
                    detail: root.spotify?.isPlaying ? "PLAYING" : "PAUSED"
                    body: Row {
                        spacing: 14
                        Rectangle {
                            width: 88; height: 88
                            radius: 4
                            color: "#112c24"
                            PopupLabel {
                                anchors.centerIn: parent
                                text: ""
                                font.pixelSize: 36
                                color: nowPlaying.accent
                            }
                            Image {
                                anchors.fill: parent
                                asynchronous: true
                                sourceSize: Qt.size(176, 176)
                                source: nowPlaying.visible ? (root.spotify?.trackArtUrl ?? "") : ""
                            }
                        }
                        Column {
                            width: 240
                            spacing: 4
                            PopupLabel {
                                width: parent.width
                                text: root.spotify?.trackTitle ?? ""
                                wrapMode: Text.Wrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                                color: "#deded8"
                            }
                            PopupLabel {
                                width: parent.width
                                text: root.spotify?.trackArtist ?? ""
                                elide: Text.ElideRight
                                color: nowPlaying.accent
                            }
                            PopupLabel {
                                width: parent.width
                                text: root.spotify?.trackAlbum ?? ""
                                visible: text !== ""
                                elide: Text.ElideRight
                                font.pixelSize: 12
                                color: "#989e99"
                            }
                            Row {
                                BarItem {
                                    height: 26; icon: ""
                                    foreground: nowPlaying.accent
                                    onClicked: if (root.spotify?.canGoPrevious) root.spotify.previous()
                                }
                                BarItem {
                                    height: 26; icon: root.spotify?.isPlaying ? "" : ""
                                    foreground: nowPlaying.accent
                                    onClicked: if (root.spotify?.canTogglePlaying) root.spotify.togglePlaying()
                                }
                                BarItem {
                                    height: 26; icon: ""
                                    foreground: nowPlaying.accent
                                    onClicked: if (root.spotify?.canGoNext) root.spotify.next()
                                }
                            }
                        }
                    }
                }
            }

            Row {
                id: rightItems
                anchors { right: parent.right; rightMargin: 20; top: parent.top; bottom: parent.bottom; topMargin: 4; bottomMargin: 8 }
                spacing: 4

                Rectangle {
                    height: parent.height
                    width: tray.implicitWidth + 10
                    visible: tray.implicitWidth > 0
                    radius: 4
                    color: "#1c1c1c"

                    Row {
                        id: tray
                        anchors.centerIn: parent
                        spacing: 4
                        Repeater {
                            model: SystemTray.items.values.filter(item => item.id !== "blueman" && item !== root.inputMethod)
                            Item {
                                id: trayIcon
                                required property var modelData
                                width: 16
                                height: 16
                                Image { anchors.fill: parent; source: trayIcon.modelData.icon }
                                QsMenuAnchor {
                                    id: menu
                                    menu: trayIcon.modelData.menu
                                    anchor.item: parent
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                                    onClicked: mouse => {
                                        const entry = trayIcon.modelData
                                        if ((mouse.button === Qt.RightButton || entry.onlyMenu) && entry.hasMenu) menu.open()
                                        else if (mouse.button === Qt.MiddleButton) entry.secondaryActivate()
                                        else if (mouse.button === Qt.LeftButton) entry.activate()
                                    }
                                }
                            }
                        }
                    }
                }
                InputMethodItem {
                    height: parent.height
                    foreground: root.ivory
                    entry: root.inputMethod
                }
                BarItem {
                    height: parent.height
                    visible: !!root.vpn.text
                    text: root.vpn.text || ""
                    foreground: root.vpn.class === "connected" ? "#5ee39b" : "#ff6654"
                    selected: root.vpn.class === "unknown"
                }
                BarItem {
                    id: networkButton
                    foreground: root.ivory
                    height: parent.height
                    text: root.network || "󰖪"
                    selected: !root.network
                    onClicked: button => {
                        if (button === Qt.LeftButton) Quickshell.execDetached(["ghostty", "-e", "nmtui"])
                    }

                    BarPopup {
                        anchor.item: networkButton
                        heading: "NETWORK"
                        detail: root.linkType.toUpperCase()
                        body: PopupLabel {
                            text: root.networkDetails
                            lineHeight: 1.4
                        }
                    }
                }
                BarItem {
                    id: bluetoothButton
                    height: parent.height
                    visible: !!root.bluetoothAdapter
                    foreground: root.bluetoothConnected ? "#5ee39b" : root.ivory
                    text: !root.bluetoothAdapter?.enabled ? "󰂲" : root.bluetoothConnected ? "󰂱" : "󰂯"
                    onClicked: button => {
                        if (button === Qt.LeftButton) {
                            bluetoothInfo.expanded = false
                            Quickshell.execDetached(["ghostty", "-e", "bluetui"])
                        } else if (button === Qt.RightButton && root.bluetoothAdapter) {
                            root.bluetoothAdapter.enabled = !root.bluetoothAdapter.enabled
                        }
                    }
                    BarPopup {
                        id: bluetoothInfo
                        anchor.item: bluetoothButton
                        heading: "BLUETOOTH"
                        detail: root.bluetoothAdapter?.enabled ? "ON" : "OFF"
                        body: Column {
                            spacing: 8
                            PopupLabel {
                                visible: !root.bluetoothConnected
                                text: root.bluetoothAdapter?.enabled ? "No connected devices" : "Bluetooth is off"
                            }
                            Repeater {
                                model: root.connectedDevices
                                PopupLabel {
                                    required property var modelData
                                    text: (modelData.name || modelData.deviceName || modelData.address)
                                        + (modelData.batteryAvailable ? "  " + Math.round(modelData.battery * 100) + "%" : "")
                                }
                            }
                            PopupLabel {
                                text: "Click: bluetui   Right-click: power"
                                font.pixelSize: 12
                                color: "#b4a28c"
                            }
                        }
                    }
                }
                Divider {}
                BarItem {
                    foreground: root.ivory
                    level: root.audio?.volume ?? 0
                    id: volumeButton
                    height: parent.height
                    visible: !!root.audio
                    icon: root.audio?.muted ? "󰝟" : ""
                    text: root.audio?.muted ? "" : Math.round((root.audio?.volume || 0) * 100) + "%"
                    selected: root.audio?.muted ?? false
                    onClicked: button => {
                        if (button === Qt.LeftButton && root.audio) root.audio.muted = !root.audio.muted
                        else if (button === Qt.RightButton) audioPicker.expanded = !audioPicker.expanded
                    }
                    onScrolled: delta => {
                        if (!root.audio || !delta) return
                        if (root.audio.muted && delta > 0) {
                            root.audio.volume = 0.05
                            root.audio.muted = false
                        } else {
                            root.audio.volume = Math.min(1, Math.max(0, root.audio.volume + Math.sign(delta) * 0.05))
                        }
                    }

                    BarPopup {
                        id: audioPicker
                        anchor.item: volumeButton
                        heading: "AUDIO"
                        detail: "OUTPUT"
                        body: Column {
                            spacing: 4

                            Repeater {
                                model: root.audioOutputs
                                BarItem {
                                    required property var modelData
                                    height: 30
                                    width: 284
                                    maximumTextWidth: width - 2 * padding
                                    selected: modelData === Pipewire.defaultAudioSink
                                    text: modelData.description || modelData.nickname || modelData.name
                                    onClicked: button => {
                                        if (button !== Qt.LeftButton) return
                                        Pipewire.preferredDefaultAudioSink = modelData
                                        audioPicker.expanded = false
                                    }
                                }
                            }
                        }
                    }
                }
                BarItem {
                    height: parent.height
                    foreground: root.ivory
                    level: percent / 100
                    visible: root.showBrightness && !!root.brightness
                    readonly property int percent: parseInt(root.brightness, 10) || 0
                    icon: percent < 33 ? "󰃞" : percent < 67 ? "󰃟" : "󰃠"
                    text: root.brightness
                    onScrolled: delta => root.changeBrightness(Math.sign(delta) * 5)
                }
                BarItem {
                    height: parent.height
                    foreground: root.ivory
                    text: root.keepAwake ? "" : ""
                    selected: root.keepAwake
                    onClicked: root.keepAwake = !root.keepAwake
                }
                Divider {}
                BatteryItem {
                    id: batteryButton
                    height: parent.height
                    device: root.battery
                    onBattery: UPower.onBattery
                    showPercentage: root.showBatteryPercent
                    onTogglePercentage: root.showBatteryPercent = !root.showBatteryPercent
                }
                WeatherItem { height: parent.height }
                BarItem {
                    height: parent.height
                    foreground: root.ivory
                    icon: "󰂚"
                    onClicked: button => {
                        if (button === Qt.LeftButton)
                            Quickshell.execDetached(["swaync-client", "--toggle-panel"])
                    }
                }
            }
        }
    }
}
