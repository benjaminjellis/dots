import QtQuick
import Quickshell.Io

QtObject {
    id: stats
    property int cpu: 0
    property int ram: -1
    property int swap: -1
    property real pressure: -1
    property real totalGiB: 0
    property FileView processor: FileView {
        path: "/proc/stat"
        property real lastTotal: 0
        property real lastIdle: 0
        onLoaded: {
            // Guest time is already included in the first two fields.
            const ticks = text().split("\n",1)[0].split(/\s+/).slice(1,9).map(Number)
            if (ticks.length !== 8) return
            const total = ticks.reduce((a,b) => a+b,0)
            const idle = ticks[3]+ticks[4]
            if (total > lastTotal)
                stats.cpu = Math.round(100 * (1-(idle-lastIdle)/(total-lastTotal)))
            lastIdle = idle
            lastTotal = total
        }
    }
    property FileView memory: FileView {
        path: "/proc/meminfo"
        onLoaded: {
            const data = text()
            const total = Number(data.match(/MemTotal:\s+(\d+)/)?.[1])
            const available = Number(data.match(/MemAvailable:\s+(\d+)/)?.[1])
            const swapTotal = Number(data.match(/SwapTotal:\s+(\d+)/)?.[1])
            const swapFree = Number(data.match(/SwapFree:\s+(\d+)/)?.[1])
            stats.totalGiB = total / 1048576
            stats.ram = total && available >= 0 ? Math.round(100 * (1 - available/total)) : -1
            stats.swap = swapTotal && swapFree >= 0 ? Math.round(100 * (1 - swapFree/swapTotal)) : -1
        }
    }
    property FileView stalls: FileView {
        path: "/proc/pressure/memory"
        printErrors: false
        onLoaded: {
            // Percent of time with at least one task waiting on memory.
            const sample = text().match(/^some avg10=([\d.]+)/m)
            stats.pressure = sample ? Number(sample[1]) : -1
        }
    }
    property Timer refresh: Timer {
        running: true
        repeat: true
        interval: 2500
        onTriggered: {
            stats.processor.reload()
            stats.memory.reload()
            stats.stalls.reload()
        }
    }
}
