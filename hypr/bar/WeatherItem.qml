import QtQuick
import Quickshell
import Quickshell.Io

BarItem {
    id: weather
    text: "\udb86\udcf6"
    foreground: "#f4e8dc"
    selected: details.visible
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
        if (button === Qt.LeftButton) details.visible = !details.visible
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
                        summary: temp + "°C  " + weather.condition(code),
                        range: "Feels " + feels + "°   ↑ " + high + "°   ↓ " + low + "°",
                        forecast: "Precip " + rain + "%   Wind " + wind + " mph"
                    }
                    weather.fetchedAt = Date.now()
                } catch (error) {
                    weather.failed = true
                }
            }
        }
    }

    PopupWindow {
        id: details
        anchor.item: weather
        implicitWidth: 288
        implicitHeight: content.implicitHeight + 28
        color: "#0b0607"
        onVisibleChanged: { if (visible) weather.refresh() }

        component Line: Text {
            font.family: "Liga SFMono Nerd Font"
            font.pixelSize: 14
            color: "#f4e8dc"
        }

        Column {
            id: content
            x: 16
            y: 14
            spacing: 7
            Line {
                color: "#f4e8dc"
                text: "ロンドン  //  LONDON   " + (weather.report?.time ?? "")
            }
            Line {
                font.pixelSize: 19
                font.bold: true
                color: "#f08724"
                text: weather.report?.summary ?? (weather.failed ? "Unavailable" : "Loading…")
            }
            Line { visible: !!weather.report; text: weather.report?.range ?? "" }
            Line { visible: !!weather.report; text: weather.report?.forecast ?? "" }
            Line {
                font.pixelSize: 12
                color: weather.failed ? "#ff6654" : "#9a918a"
                text: weather.failed ? "Update failed · Reopen to retry" : "Open-Meteo"
            }
        }
        MouseArea { anchors.fill: parent; onClicked: details.visible = false }
    }
}
