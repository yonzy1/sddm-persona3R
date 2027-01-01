import QtQuick 2.15

Item {
    id: btn
    property string text: ""
    property string badgeText: ""
    property real uiScale: 1.0
    property string fontFamily: "Noto Sans"
    property bool isHero: false
    property bool isSelected: false
    property bool isArmed: false
    property bool dimmed: false
    property string accentRed: "#EE0A1E"
    property string accentPink: "#FF4C92"
    property string cyanText: "#84F2FF"
    property real baseOffsetX: 0

    signal clicked()

    implicitWidth: isHero ? Math.max(540 * uiScale, rowContent.implicitWidth + 96 * uiScale)
                          : rowContent.implicitWidth + 52 * uiScale
    implicitHeight: isHero ? 118 * uiScale : 62 * uiScale

    readonly property bool activeVisual: btn.isHero || btn.isSelected || mouseArea.containsMouse || btn.isArmed

    x: baseOffsetX + (activeVisual && !btn.isHero ? 16 * uiScale : (mouseArea.containsMouse && btn.isHero ? 10 * uiScale : 0))
    Behavior on x {
        NumberAnimation { duration: 190; easing.type: Easing.OutBack; easing.overshoot: 1.25 }
    }

    opacity: dimmed ? 0.42 : 1.0

    // Hero crimson parallelogram / armed warning slab / crisp hover bar
    Canvas {
        id: heroSlash
        visible: btn.isHero || btn.isArmed || mouseArea.containsMouse || btn.isSelected
        x: -22 * btn.uiScale
        y: btn.isHero ? -8 * btn.uiScale : 2 * btn.uiScale
        width: btn.width + 44 * btn.uiScale
        height: btn.height + (btn.isHero ? 26 * btn.uiScale : 8 * btn.uiScale)
        antialiasing: true

        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var skew = btn.isHero ? 32 * btn.uiScale : 18 * btn.uiScale

            if (btn.isHero) {
                // Hot pink offset drop polygon
                ctx.fillStyle = btn.accentPink
                ctx.beginPath()
                ctx.moveTo(skew + 18 * btn.uiScale, 14 * btn.uiScale)
                ctx.lineTo(width - 2 * btn.uiScale, 10 * btn.uiScale)
                ctx.lineTo(width - skew - 4 * btn.uiScale, height - 2 * btn.uiScale)
                ctx.lineTo(14 * btn.uiScale, height - 2 * btn.uiScale)
                ctx.closePath()
                ctx.fill()

                // Main crimson slash
                ctx.fillStyle = btn.accentRed
                ctx.beginPath()
                ctx.moveTo(skew, 2 * btn.uiScale)
                ctx.lineTo(width - 18 * btn.uiScale, 0)
                ctx.lineTo(width - skew - 20 * btn.uiScale, height - 16 * btn.uiScale)
                ctx.lineTo(0, height - 12 * btn.uiScale)
                ctx.closePath()
                ctx.fill()
            } else if (btn.isArmed) {
                ctx.fillStyle = btn.accentPink
                ctx.beginPath()
                ctx.moveTo(skew + 8 * btn.uiScale, 6 * btn.uiScale)
                ctx.lineTo(width, 6 * btn.uiScale)
                ctx.lineTo(width - skew, height)
                ctx.lineTo(8 * btn.uiScale, height)
                ctx.closePath()
                ctx.fill()

                ctx.fillStyle = btn.accentRed
                ctx.beginPath()
                ctx.moveTo(skew, 0)
                ctx.lineTo(width - 8 * btn.uiScale, 0)
                ctx.lineTo(width - skew - 8 * btn.uiScale, height - 6 * btn.uiScale)
                ctx.lineTo(0, height - 6 * btn.uiScale)
                ctx.closePath()
                ctx.fill()
            } else {
                ctx.fillStyle = "#CC0A2250"
                ctx.beginPath()
                ctx.moveTo(skew, 0)
                ctx.lineTo(width - 8 * btn.uiScale, 0)
                ctx.lineTo(width - skew - 8 * btn.uiScale, height)
                ctx.lineTo(0, height)
                ctx.closePath()
                ctx.fill()

                ctx.fillStyle = "#20D8FF"
                ctx.beginPath()
                ctx.moveTo(skew, 0)
                ctx.lineTo(skew + 8 * btn.uiScale, 0)
                ctx.lineTo(8 * btn.uiScale, height)
                ctx.lineTo(0, height)
                ctx.closePath()
                ctx.fill()
            }
        }

        Component.onCompleted: requestPaint()
        onVisibleChanged: if (visible) requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }

    Row {
        id: rowContent
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: btn.isHero ? 36 * btn.uiScale : 16 * btn.uiScale
        spacing: 20 * btn.uiScale

        Item {
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: labelText.implicitWidth
            implicitHeight: labelText.implicitHeight

            // Subtle crisp navy shadow for razor legibility over rippling bright water
            Text {
                x: 2.5 * btn.uiScale
                y: 2.5 * btn.uiScale
                text: btn.text
                font.family: btn.fontFamily
                font.pixelSize: Math.round((btn.isHero ? 94 : 52) * btn.uiScale)
                font.bold: true
                font.italic: true
                font.letterSpacing: btn.isHero ? 2.5 * btn.uiScale : 1.0 * btn.uiScale
                color: btn.isHero ? "#66000000" : "#55041A55"
            }

            Text {
                id: labelText
                text: btn.text
                font.family: btn.fontFamily
                font.pixelSize: Math.round((btn.isHero ? 94 : 52) * btn.uiScale)
                font.bold: true
                font.italic: true
                font.letterSpacing: btn.isHero ? 2.5 * btn.uiScale : 1.0 * btn.uiScale
                color: (btn.isHero || btn.isArmed || mouseArea.containsMouse || btn.isSelected) ? "#FFFFFF" : btn.cyanText
                Behavior on color { ColorAnimation { duration: 120 } }
            }
        }

        // Optional skewed badge pill (username / session name)
        Item {
            id: badgeBox
            visible: btn.badgeText !== ""
            anchors.verticalCenter: parent.verticalCenter
            width: badgeTextItem.implicitWidth + 46 * btn.uiScale
            height: 44 * btn.uiScale
            implicitWidth: width
            implicitHeight: height

            Canvas {
                anchors.fill: parent
                antialiasing: true
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    var sk = 12 * btn.uiScale
                    ctx.fillStyle = "#D8081B3E"
                    ctx.strokeStyle = "#5CEAFF"
                    ctx.lineWidth = Math.max(1.5, 2.2 * btn.uiScale)
                    ctx.beginPath()
                    ctx.moveTo(sk, 1)
                    ctx.lineTo(width - 1, 1)
                    ctx.lineTo(width - sk, height - 1)
                    ctx.lineTo(1, height - 1)
                    ctx.closePath()
                    ctx.fill()
                    ctx.stroke()
                }
                Component.onCompleted: requestPaint()
                onWidthChanged: requestPaint()
            }

            Text {
                id: badgeTextItem
                anchors.centerIn: parent
                text: btn.badgeText
                font.family: btn.fontFamily
                font.pixelSize: Math.round(22 * btn.uiScale)
                font.bold: true
                font.italic: true
                color: "#FFFFFF"
            }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        enabled: !btn.dimmed
        cursorShape: btn.dimmed ? Qt.ArrowCursor : Qt.PointingHandCursor
        onClicked: btn.clicked()
        onContainsMouseChanged: heroSlash.requestPaint()
    }

    onIsArmedChanged: heroSlash.requestPaint()
    onIsSelectedChanged: heroSlash.requestPaint()
}
