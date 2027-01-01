import QtQuick 2.15

Item {
    id: bgRoot

    property real uiScale: 1.0
    property real animationSpeed: 1.0
    property string deepBlue: "#001C5E"
    property string midBlue: "#006AD9"
    property string brightCyan: "#20D8FF"
    property string accentPink: "#FF4C92"

    property bool useVideoBackground: true
    property bool playIntro: true
    property string introVideo: "assets/intro.mp4"
    property string loopVideo: "assets/loop.mp4"
    property string posterImage: "assets/poster.jpg"
    property int uiIntroTriggerMs: 1050
    property bool showBubblesOverVideo: false
    property bool showFallbackBubbles: true

    property bool videoFailed: false
    readonly property bool videoActive: useVideoBackground && loopVideo !== "" && !videoFailed
    readonly property bool animate: animationSpeed > 0.01

    signal revealUiRequested()

    function dur(ms) {
        return Math.max(250, Math.round(ms / Math.max(0.1, animationSpeed)))
    }

    clip: true

    // 1. Base azure gradient
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: bgRoot.brightCyan }
            GradientStop { position: 0.36; color: bgRoot.midBlue }
            GradientStop { position: 1.0; color: bgRoot.deepBlue }
        }
    }

    // 2. Crisp static poster frame (used if QtMultimedia is absent or video disabled/errors)
    Image {
        id: posterLayer
        anchors.fill: parent
        visible: bgRoot.posterImage !== "" && (!bgRoot.videoActive || bgRoot.videoFailed)
        source: bgRoot.posterImage !== "" ? Qt.resolvedUrl("../" + bgRoot.posterImage) : ""
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    // 3. Isolated dual-video player Loader (zero hard QtMultimedia dependency if missing)
    Loader {
        id: videoLoader
        anchors.fill: parent
        active: bgRoot.useVideoBackground && bgRoot.loopVideo !== ""
        source: (bgRoot.useVideoBackground && bgRoot.loopVideo !== "") ? "VideoLayer.qml" : ""

        onLoaded: {
            if (item) {
                item.playIntro = bgRoot.playIntro && bgRoot.introVideo !== ""
                item.introSource = (bgRoot.introVideo !== "") ? Qt.resolvedUrl("../" + bgRoot.introVideo) : ""
                item.loopSource = (bgRoot.loopVideo !== "") ? Qt.resolvedUrl("../" + bgRoot.loopVideo) : ""
                item.uiIntroTriggerMs = bgRoot.uiIntroTriggerMs
                item.startPlayback()
            }
        }

        onStatusChanged: {
            if (status === Loader.Error) {
                bgRoot.videoFailed = true
                bgRoot.revealUiRequested()
            }
        }
    }

    Connections {
        target: videoLoader.item
        ignoreUnknownSignals: true
        function onRevealUiRequested() {
            bgRoot.revealUiRequested()
        }
        function onPlaybackFailed() {
            bgRoot.videoFailed = true
            bgRoot.revealUiRequested()
        }
    }

    // 4. Optional subtle rising bubbles (on by default ONLY in poster fallback mode)
    Item {
        anchors.fill: parent
        visible: (bgRoot.videoActive && bgRoot.showBubblesOverVideo)
                 || (!bgRoot.videoActive && bgRoot.showFallbackBubbles)
        Repeater {
            model: 16
            delegate: Item {
                id: bubbleItem
                readonly property real rFrac: 0.44 + ((index * 31) % 54) / 100.0
                readonly property real bSize: (10 + ((index * 17) % 24)) * bgRoot.uiScale
                readonly property real riseMs: 7000 + ((index * 1103) % 8500)
                readonly property real swayAmt: (10 + (index % 5) * 6) * bgRoot.uiScale
                readonly property real baseX: bgRoot.width * rFrac

                width: bSize
                height: bSize
                x: baseX
                y: bgRoot.height + bSize
                opacity: bgRoot.videoActive ? 0.30 : (0.26 + ((index * 13) % 40) / 100.0)

                Rectangle {
                    anchors.fill: parent
                    radius: width * 0.5
                    color: "#20D8F9FF"
                    border.width: Math.max(1, 1.5 * bgRoot.uiScale)
                    border.color: "#B8F8FFFF"

                    Rectangle {
                        width: Math.max(2, parent.width * 0.24)
                        height: width
                        radius: width * 0.5
                        x: parent.width * 0.22
                        y: parent.height * 0.20
                        color: "#E8FFFFFF"
                    }
                }

                NumberAnimation on y {
                    running: bgRoot.animate && parent.visible
                    loops: Animation.Infinite
                    from: bgRoot.height + bubbleItem.bSize * 1.5
                    to: -bubbleItem.bSize * 2.5
                    duration: bgRoot.dur(bubbleItem.riseMs)
                }

                SequentialAnimation on x {
                    running: bgRoot.animate && parent.visible
                    loops: Animation.Infinite
                    NumberAnimation {
                        to: bubbleItem.baseX + bubbleItem.swayAmt
                        duration: bgRoot.dur(2800 + (index % 4) * 650)
                        easing.type: Easing.InOutSine
                    }
                    NumberAnimation {
                        to: bubbleItem.baseX - bubbleItem.swayAmt
                        duration: bgRoot.dur(2800 + (index % 4) * 650)
                        easing.type: Easing.InOutSine
                    }
                }
            }
        }
    }
}
