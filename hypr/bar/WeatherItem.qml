import QtQuick
import Quickshell
import Quickshell.Io

BarItem {
    id: weather
    text: "\udb86\udcf6"
    foreground: "#d0b892"
    selected: details.expanded
    property var report: null
    property double fetchedAt: 0
    property bool failed: false

    function condition(code) {
        if (code <= 3) return ["Clear", "Mostly clear", "Partly cloudy", "Overcast"][code]
        if (code <= 48) return "Fog"
        if (code <= 55) return "Drizzle"
        if (code <= 57) return "Freezing drizzle"
        if (code <= 65) return "Rain"
        if (code <= 67) return "Freezing rain"
        if (code <= 77) return "Snow"
        if (code <= 82) return "Showers"
        if (code <= 86) return "Snow showers"
        return "Thunderstorms"
    }

    function refresh() {
        if (request.running || Date.now() - fetchedAt < 600000) return
        failed = false
        request.running = true
    }

    onClicked: button => {
        if (button === Qt.LeftButton) details.expanded = !details.expanded
    }

    Process {
        id: request
        command: ["curl", "-fsS", "--max-time", "10",
            "https://api.open-meteo.com/v1/forecast?latitude=51.507&longitude=-0.128"
            + "&current=temperature_2m,apparent_temperature,weather_code,wind_speed_10m"
            + "&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max"
            + "&timezone=Europe%2FLondon&forecast_days=1"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const { current: now, daily: day } = JSON.parse(text)
                    const values = [now.temperature_2m, now.apparent_temperature, now.weather_code,
                        now.wind_speed_10m, day.temperature_2m_max[0], day.temperature_2m_min[0],
                        day.precipitation_probability_max[0]]
                    if (!values.every(Number.isFinite)) throw new Error("Incomplete weather data")
                    const [temp, feels, code, , high, low, rain] = values.map(Math.round)
                    const wind = Math.round(now.wind_speed_10m / 1.609344)
                    weather.report = {
                        time: now.time.slice(11, 16),
                        temp, feels, high, low, rain, wind,
                        condition: weather.condition(code)
                    }
                    weather.fetchedAt = Date.now()
                } catch (error) {
                    weather.failed = true
                }
            }
        }
    }

    BarPopup {
        id: details
        anchor.item: weather
        heading: "ロンドン  /  LONDON"
        detail: weather.report?.time ?? ""
        onExpandedChanged: { if (expanded) weather.refresh() }

        body: Column {
            spacing: 10
            Row {
                visible: !!weather.report
                spacing: 16
                PopupLabel {
                    font { pixelSize: 34; bold: true }
                    text: (weather.report?.temp ?? 0) + "°C"
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3
                    PopupLabel { text: weather.report?.condition ?? ""; color: "#f08724" }
                    PopupLabel { text: "Feels like " + (weather.report?.feels ?? 0) + "°"; font.pixelSize: 12 }
                }
            }
            PopupLabel {
                visible: !weather.report
                text: weather.failed ? "Weather unavailable" : "Loading…"
            }
            PopupLabel {
                visible: !!weather.report
                text: "↑ " + weather.report?.high + "°   ↓ " + weather.report?.low + "°    Wind " + weather.report?.wind + " mph"
            }
            PopupMeter {
                visible: !!weather.report
                fraction: details.progress * (weather.report?.rain ?? 0) / 100
            }
            Row {
                visible: !!weather.report
                spacing: 20
                PopupLabel { text: "Precip " + weather.report?.rain + "%"; font.pixelSize: 12 }
                PopupLabel { text: "Open-Meteo"; font.pixelSize: 12; color: "#a79784" }
            }
            PopupLabel {
                visible: weather.failed
                font.pixelSize: 12
                color: "#ff6654"
                text: "Update failed · Reopen to retry"
            }
        }
        MouseArea { anchors.fill: parent; onClicked: details.expanded = false }
    }
}
