import QtQuick 2.15
import QtMultimedia

Item {
    id: videoRoot

    property string introSource: ""
    property string loopSource: ""
    property bool playIntro: true
    property int uiIntroTriggerMs: 1050

    property bool started: false
    property bool loopPrebuffered: false
    property int prebufferPos: 0
    property bool switchingStarted: false
    property bool introDone: false
    property bool introFailed: false
    property bool loopFailed: false
    property bool uiRevealedEmitted: false

    signal revealUiRequested()
    signal playbackFailed()

    clip: true

    function emitRevealOnce() {
        if (!uiRevealedEmitted) {
            uiRevealedEmitted = true
            uiRevealWatchdog.stop()
            revealUiRequested()
        }
    }

    function finishCut() {
        if (introDone) return
        introDone = true
        cutFallbackTimer.stop()
        introVideoOutput.visible = false
        introPlayer.stop()
        introPlayer.source = ""
    }

    function startHardCut() {
        if (switchingStarted) return
        switchingStarted = true
        introWatchdog.stop()
        emitRevealOnce()

        if (!loopFailed && loopSource !== "") {
            loopPlayer.play()
        }

        if (introDone || introFailed || !playIntro || introSource === "") {
            finishCut()
        } else {
            // Keep the last frame of intro.mp4 (MAE 1.09 vs loop[0])
            // until loopPlayer actually advances a frame — zero crossfade blur
            cutFallbackTimer.start()
        }
    }

    function startPlayback() {
        if (started) return
        started = true

        if (loopSource === "") {
            loopFailed = true
            emitRevealOnce()
            playbackFailed()
            return
        }

        if (!playIntro || introSource === "") {
            introDone = true
            emitRevealOnce()
            loopPlayer.source = loopSource
            loopPlayer.play()
            return
        }

        // Pre-buffer loop.mp4 on its first keyframe silently underneath intro
        loopPlayer.source = loopSource
        loopPlayer.play()

        introPlayer.source = introSource
        introPlayer.play()
        introWatchdog.start()
        uiRevealWatchdog.start()
    }

    Rectangle {
        anchors.fill: parent
        color: "#001C5E"
    }

    VideoOutput {
        id: loopVideoOutput
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
        z: 1
        visible: !videoRoot.loopFailed
    }

    Rectangle {
        id: coldStartWhite
        anchors.fill: parent
        z: 2
        color: "#FFFFFF"
        visible: videoRoot.playIntro && !videoRoot.introDone && !videoRoot.introFailed
                 && !videoRoot.switchingStarted && introPlayer.position < 80
    }

    VideoOutput {
        id: introVideoOutput
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
        z: 3
        visible: videoRoot.playIntro && !videoRoot.introDone && !videoRoot.introFailed
        opacity: 1.0
    }

    MediaPlayer {
        id: loopPlayer
        loops: MediaPlayer.Infinite
        videoOutput: loopVideoOutput

        onPositionChanged: function(pos) {
            if (videoRoot.playIntro && !videoRoot.introDone && !videoRoot.switchingStarted
                && !videoRoot.loopPrebuffered && pos > 0) {
                videoRoot.loopPrebuffered = true
                videoRoot.prebufferPos = pos
                loopPlayer.pause()
            } else if (videoRoot.switchingStarted && !videoRoot.introDone
                       && pos > videoRoot.prebufferPos) {
                videoRoot.finishCut()
            }
        }

        onErrorOccurred: function(error, errorString) {
            if (error !== MediaPlayer.NoError) {
                videoRoot.loopFailed = true
                videoRoot.emitRevealOnce()
                videoRoot.playbackFailed()
            }
        }
    }

    MediaPlayer {
        id: introPlayer
        loops: 1
        videoOutput: introVideoOutput

        onPositionChanged: function(pos) {
            if (!videoRoot.uiRevealedEmitted && pos >= videoRoot.uiIntroTriggerMs) {
                videoRoot.emitRevealOnce()
            }
            if (!videoRoot.switchingStarted && introPlayer.duration > 1000
                && pos >= introPlayer.duration - 25) {
                videoRoot.startHardCut()
            }
        }

        onMediaStatusChanged: {
            if (introPlayer.mediaStatus === MediaPlayer.EndOfMedia) {
                videoRoot.startHardCut()
            } else if (introPlayer.mediaStatus === MediaPlayer.InvalidMedia) {
                videoRoot.introFailed = true
                videoRoot.startHardCut()
            }
        }

        onErrorOccurred: function(error, errorString) {
            if (error !== MediaPlayer.NoError) {
                videoRoot.introFailed = true
                videoRoot.startHardCut()
            }
        }
    }

    Timer {
        id: cutFallbackTimer
        interval: 180
        repeat: false
        onTriggered: videoRoot.finishCut()
    }

    Timer {
        id: uiRevealWatchdog
        interval: 2200
        repeat: false
        onTriggered: videoRoot.emitRevealOnce()
    }

    Timer {
        id: introWatchdog
        interval: 8500
        repeat: false
        onTriggered: videoRoot.startHardCut()
    }
}
