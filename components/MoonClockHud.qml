import QtQuick 2.15
import QtQuick.Layouts 1.15

Item {
    id: hudRoot
    property real uiScale: 1.0
    property string fontFamily: "Noto Sans"
    property string hudTitle: "SYSTEM STATUS // SDDM"
    property string accentCyan: "#00D8FF"
    property string hudText: "#0A1426"
    property bool showMoonPhase: true

    property date now: new Date()

    implicitWidth: card.width + 10 * uiScale
    implicitHeight: card.height + 10 * uiScale

    readonly property var weekDays: ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]

    function pad2(n) {
        return n < 10 ? "0" + n : String(n)
    }

    function formattedDateTime() {
        var mm = pad2(now.getMonth() + 1)
        var dd = pad2(now.getDate())
        var wd = weekDays[now.getDay()]
        var hh = pad2(now.getHours())
        var mi = pad2(now.getMinutes())
        return mm + "/" + dd + " " + wd + " - " + hh + ":" + mi
    }

    function moonPhaseFraction(d) {
        var synodic = 29.530588853
        var knownNew = Date.UTC(2000, 0, 6, 18, 14, 0)
        var days = (d.getTime() - knownNew) / 86400000.0
        var phase = (days % synodic) / synodic
        if (phase < 0) phase += 1.0
        return phase
    }

    function moonPhaseLabel(f) {
        if (f < 0.04 || f > 0.96) return "NEW MOON"
        if (f < 0.22) return "WAXING CRESCENT"
        if (f < 0.28) return "FIRST QUARTER"
        if (f < 0.46) return "WAXING GIBBOUS"
        if (f < 0.54) return "FULL MOON"
        if (f < 0.72) return "WANING GIBBOUS"
        if (f < 0.78) return "LAST QUARTER"
        return "WANING CRESCENT"
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            hudRoot.now = new Date()
            moonCanvas.requestPaint()
        }
    }

    // Hard offset electric cyan shadow
    Rectangle {
        x: 9 * hudRoot.uiScale
        y: 9 * hudRoot.uiScale
        width: card.width
        height: card.height
        color: hudRoot.accentCyan
    }

    // Crisp white HUD card
    Rectangle {
        id: card
        width: contentRow.implicitWidth + 46 * hudRoot.uiScale
        height: Math.max(104 * hudRoot.uiScale, contentRow.implicitHeight + 28 * hudRoot.uiScale)
        color: "#FFFFFF"
        border.width: Math.max(2, Math.round(3 * hudRoot.uiScale))
        border.color: hudRoot.hudText

        RowLayout {
            id: contentRow
            anchors.centerIn: parent
            spacing: 26 * hudRoot.uiScale

            ColumnLayout {
                spacing: 4 * hudRoot.uiScale

                Text {
                    text: hudRoot.formattedDateTime()
                    font.family: hudRoot.fontFamily
                    font.pixelSize: Math.round(34 * hudRoot.uiScale)
                    font.bold: true
                    font.italic: true
                    color: hudRoot.hudText
                }

                Text {
                    text: hudRoot.hudTitle + (hudRoot.showMoonPhase ? ("  ·  " + hudRoot.moonPhaseLabel(hudRoot.moonPhaseFraction(hudRoot.now))) : "")
                    font.family: hudRoot.fontFamily
                    font.pixelSize: Math.round(12.5 * hudRoot.uiScale)
                    font.bold: true
                    font.letterSpacing: 1.0 * hudRoot.uiScale
                    color: "#005CC6"
                }
            }

            Canvas {
                id: moonCanvas
                visible: hudRoot.showMoonPhase
                Layout.preferredWidth: 50 * hudRoot.uiScale
                Layout.preferredHeight: 50 * hudRoot.uiScale
                antialiasing: true

                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    var cx = width / 2, cy = height / 2
                    var r = width * 0.44
                    var p = hudRoot.moonPhaseFraction(hudRoot.now)
                    var waxing = p <= 0.5
                    var k = Math.cos(p * Math.PI * 2)

                    ctx.fillStyle = "#0B1630"
                    ctx.beginPath()
                    ctx.arc(cx, cy, r - 1, 0, Math.PI * 2)
                    ctx.fill()

                    ctx.save()
                    ctx.beginPath()
                    ctx.arc(cx, cy, r - 1.2, 0, Math.PI * 2)
                    ctx.clip()
                    ctx.fillStyle = "#E4F8FF"
                    if (waxing) ctx.fillRect(cx, cy - r, r, r * 2)
                    else ctx.fillRect(cx - r, cy - r, r, r * 2)

                    var litEllipse = (p > 0.25 && p < 0.75)
                    var rx = Math.max(0.5, Math.abs(k) * r)
                    ctx.fillStyle = litEllipse ? "#E4F8FF" : "#0B1630"
                    ctx.beginPath()
                    ctx.ellipse(cx - rx, cy - r, rx * 2, r * 2)
                    ctx.fill()
                    ctx.restore()

                    ctx.strokeStyle = "#009EFF"
                    ctx.lineWidth = Math.max(1.5, 2.2 * hudRoot.uiScale)
                    ctx.beginPath()
                    ctx.arc(cx, cy, r, 0, Math.PI * 2)
                    ctx.stroke()
                }

                Component.onCompleted: requestPaint()
                onWidthChanged: requestPaint()
            }
        }
    }
}
