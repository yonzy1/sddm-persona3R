import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import "components"

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: cfgStr(config.deepBlue, "#001C5E")

    function cfgStr(v, fallback) {
        return (v === undefined || v === null || String(v).trim() === "") ? fallback : String(v).trim()
    }
    function cfgBool(v, fallback) {
        if (v === undefined || v === null || String(v).trim() === "") return fallback
        if (typeof v === "boolean") return v
        return String(v).trim().toLowerCase() === "true"
    }
    function cfgNum(v, fallback) {
        if (v === undefined || v === null || String(v).trim() === "") return fallback
        var n = Number(v)
        return isNaN(n) ? fallback : n
    }

    readonly property real uiScale: Math.max(0.55, Math.min(2.4, Math.min(width / 1920.0, height / 1080.0)))
    readonly property string accentRed: cfgStr(config.accentRed, "#EE0A1E")
    readonly property string accentPink: cfgStr(config.accentPink, "#FF4C92")
    readonly property string brightCyan: cfgStr(config.brightCyan, "#20D8FF")
    readonly property string activeFont: cfgStr(config.fontFamily, "Noto Sans")
    readonly property string activeMono: cfgStr(config.monoFontFamily, "DejaVu Sans Mono")
    readonly property bool useIntro: cfgBool(config.useVideoBackground, true)
                                     && cfgBool(config.playIntro, true)
                                     && cfgStr(config.introVideo, "assets/intro.mp4") !== ""

    property int currentUserIndex: 0
    property int currentSessionIndex: 0
    property string errorMessage: ""
    property bool isAuthenticating: false
    property string armedPowerAction: ""
    property string contextHint: "Enter Password & Authenticate"

    // Synchronized reveal with intro.mp4 splash (starts true if intro disabled)
    // Password field stays focused from t=0 even while opacity is 0 so fast typers never wait!
    property bool uiRevealed: !useIntro

    Repeater {
        id: userDataHelper
        model: userModel
        delegate: Item {
            visible: false
            property string uName: model.name !== undefined ? String(model.name) : ""
        }
    }

    Repeater {
        id: sessionDataHelper
        model: sessionModel
        delegate: Item {
            visible: false
            property string sName: model.name !== undefined ? String(model.name) : ""
        }
    }

    function currentUserName() {
        if (userDataHelper.count > 0 && currentUserIndex >= 0 && currentUserIndex < userDataHelper.count) {
            var item = userDataHelper.itemAt(currentUserIndex)
            if (item && item.uName !== "") return item.uName
        }
        return (userModel && userModel.lastUser) ? String(userModel.lastUser) : "user"
    }

    function currentSessionName() {
        if (sessionDataHelper.count > 0 && currentSessionIndex >= 0 && currentSessionIndex < sessionDataHelper.count) {
            var item = sessionDataHelper.itemAt(currentSessionIndex)
            if (item && item.sName !== "") return item.sName
        }
        return "Default"
    }

    function cycleUser() {
        uiRevealed = true
        if (userDataHelper.count > 1) {
            currentUserIndex = (currentUserIndex + 1) % userDataHelper.count
        }
        errorMessage = ""
        passwordInput.forceActiveFocus()
    }

    function cycleSession() {
        uiRevealed = true
        if (sessionDataHelper.count > 1) {
            currentSessionIndex = (currentSessionIndex + 1) % sessionDataHelper.count
        }
        errorMessage = ""
        passwordInput.forceActiveFocus()
    }

    function triggerPower(action) {
        uiRevealed = true
        if (armedPowerAction === action) {
            armedPowerAction = ""
            armResetTimer.stop()
            if (action === "reboot" && sddm.canReboot) sddm.reboot()
            else if (action === "shutdown" && sddm.canPowerOff) sddm.powerOff()
        } else {
            armedPowerAction = action
            armResetTimer.restart()
        }
    }

    function doLogin() {
        uiRevealed = true
        if (isAuthenticating) return
        armedPowerAction = ""
        errorMessage = ""
        isAuthenticating = true
        sddm.login(currentUserName(), passwordInput.text, currentSessionIndex)
    }

    Timer {
        id: armResetTimer
        interval: 3500
        repeat: false
        onTriggered: root.armedPowerAction = ""
    }

    Timer {
        id: errorHideTimer
        interval: 4500
        repeat: false
        onTriggered: root.errorMessage = ""
    }

    // Fallback safety timer guarantees UI becomes visible even if video backend delays
    Timer {
        id: revealSafetyTimer
        interval: 1800
        running: root.useIntro && !root.uiRevealed
        repeat: false
        onTriggered: root.uiRevealed = true
    }

    Component.onCompleted: {
        if (userModel && userModel.lastIndex >= 0) currentUserIndex = userModel.lastIndex
        if (sessionModel && sessionModel.lastIndex >= 0) currentSessionIndex = sessionModel.lastIndex
        passwordInput.forceActiveFocus()
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.uiRevealed = true
            root.isAuthenticating = false
            root.errorMessage = "ACCESS DENIED // INVALID PASSWORD"
            passwordInput.text = ""
            passwordInput.forceActiveFocus()
            shakeAnim.restart()
            errorHideTimer.restart()
        }
        function onLoginSucceeded() {
            root.isAuthenticating = false
            root.errorMessage = ""
        }
        function onInformationMessage(message) {
            if (message && message !== "") {
                root.uiRevealed = true
                root.errorMessage = String(message).toUpperCase()
                errorHideTimer.restart()
            }
        }
    }

    Keys.onPressed: function(event) {
        root.uiRevealed = true
        if (event.key === Qt.Key_F1) {
            cycleUser()
            event.accepted = true
        } else if (event.key === Qt.Key_F2) {
            cycleSession()
            event.accepted = true
        } else if (event.key === Qt.Key_Escape) {
            passwordInput.text = ""
            armedPowerAction = ""
            errorMessage = ""
            passwordInput.forceActiveFocus()
            event.accepted = true
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            root.uiRevealed = true
            passwordInput.forceActiveFocus()
        }
    }

    // ---------------------------------------------------------
    // SEAMLESS VIDEO BACKGROUND (intro.mp4 -> loop.mp4)
    // ---------------------------------------------------------
    AnimatedBackground {
        id: bg
        anchors.fill: parent
        uiScale: root.uiScale
        animationSpeed: root.cfgNum(config.animationSpeed, 1.0)
        deepBlue: root.cfgStr(config.deepBlue, "#001C5E")
        midBlue: root.cfgStr(config.midBlue, "#006AD9")
        brightCyan: root.brightCyan
        accentPink: root.accentPink
        useVideoBackground: root.cfgBool(config.useVideoBackground, true)
        playIntro: root.cfgBool(config.playIntro, true)
        introVideo: root.cfgStr(config.introVideo, "assets/intro.mp4")
        loopVideo: root.cfgStr(config.loopVideo, "assets/loop.mp4")
        posterImage: root.cfgStr(config.posterImage, "assets/poster.jpg")
        uiIntroTriggerMs: Math.round(root.cfgNum(config.uiIntroTriggerMs, 1050))
        showBubblesOverVideo: root.cfgBool(config.showBubblesOverVideo, false)
        showFallbackBubbles: root.cfgBool(config.showFallbackBubbles, true)

        onRevealUiRequested: root.uiRevealed = true
    }

    // ---------------------------------------------------------
    // TOP-LEFT DATE / TIME / MOON PHASE HUD
    // ---------------------------------------------------------
    MoonClockHud {
        id: hudCard
        x: root.uiRevealed ? 46 * root.uiScale : -24 * root.uiScale
        y: 38 * root.uiScale
        opacity: root.uiRevealed ? 1.0 : 0.0
        uiScale: root.uiScale
        fontFamily: root.activeFont
        hudTitle: root.cfgStr(config.hudTitle, "SYSTEM STATUS // SDDM")
        accentCyan: root.brightCyan
        hudText: root.cfgStr(config.hudText, "#0A1426")
        showMoonPhase: root.cfgBool(config.showMoonPhase, true)

        Behavior on opacity { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
        Behavior on x { NumberAnimation { duration: 420; easing.type: Easing.OutBack; easing.overshoot: 1.15 } }
    }

    // ---------------------------------------------------------
    // RIGHT-SIDE SLANTED PERSONA 3 RELOAD MENU
    // Positioned cleanly in the open blue water (x ≈ 45.5% .. 95%)
    // ---------------------------------------------------------
    Item {
        id: menuStage
        x: root.uiRevealed ? root.width * 0.455 : root.width * 0.455 + 75 * root.uiScale
        y: root.height * 0.195
        width: 780 * root.uiScale
        height: 680 * root.uiScale
        rotation: -11
        transformOrigin: Item.Center
        opacity: root.uiRevealed ? 1.0 : 0.0

        Behavior on opacity { NumberAnimation { duration: 340; easing.type: Easing.OutCubic } }
        Behavior on x { NumberAnimation { duration: 440; easing.type: Easing.OutBack; easing.overshoot: 1.18 } }

        SequentialAnimation on x {
            id: shakeAnim
            running: false
            NumberAnimation { to: root.width * 0.455 - 18 * root.uiScale; duration: 45 }
            NumberAnimation { to: root.width * 0.455 + 18 * root.uiScale; duration: 55 }
            NumberAnimation { to: root.width * 0.455 - 12 * root.uiScale; duration: 55 }
            NumberAnimation { to: root.width * 0.455 + 10 * root.uiScale; duration: 55 }
            NumberAnimation { to: root.width * 0.455; duration: 60 }
        }

        Column {
            spacing: 10 * root.uiScale

            SlantedMenuButton {
                text: "USER"
                badgeText: root.currentUserName()
                baseOffsetX: 46 * root.uiScale
                uiScale: root.uiScale
                fontFamily: root.activeFont
                accentRed: root.accentRed
                accentPink: root.accentPink
                onClicked: {
                    root.contextHint = "Switch Active System User"
                    root.cycleUser()
                }
            }

            SlantedMenuButton {
                text: root.isAuthenticating ? "CHECKING..." : "LOGIN"
                isHero: true
                baseOffsetX: 0
                uiScale: root.uiScale
                fontFamily: root.activeFont
                accentRed: root.accentRed
                accentPink: root.accentPink
                onClicked: {
                    root.contextHint = "Authenticate Selected User"
                    root.doLogin()
                }
            }

            // Skewed crisp white Password Input Bar
            Item {
                x: 42 * root.uiScale
                width: 520 * root.uiScale
                height: 76 * root.uiScale

                Canvas {
                    id: pwBoxCanvas
                    anchors.fill: parent
                    antialiasing: true
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)
                        var sk = 20 * root.uiScale

                        // Dark hard offset shadow
                        ctx.fillStyle = "#EB0A1834"
                        ctx.beginPath()
                        ctx.moveTo(sk + 8 * root.uiScale, 10 * root.uiScale)
                        ctx.lineTo(width, 10 * root.uiScale)
                        ctx.lineTo(width - sk, height)
                        ctx.lineTo(8 * root.uiScale, height)
                        ctx.closePath()
                        ctx.fill()

                        ctx.fillStyle = root.errorMessage !== "" ? "#FFF0F2" : "#FFFFFF"
                        ctx.strokeStyle = root.errorMessage !== "" ? root.accentRed
                                        : (passwordInput.activeFocus ? "#0A1426" : "#009EFF")
                        ctx.lineWidth = Math.max(2, 3.5 * root.uiScale)
                        ctx.beginPath()
                        ctx.moveTo(sk, 2 * root.uiScale)
                        ctx.lineTo(width - 8 * root.uiScale, 2 * root.uiScale)
                        ctx.lineTo(width - sk - 8 * root.uiScale, height - 8 * root.uiScale)
                        ctx.lineTo(2 * root.uiScale, height - 8 * root.uiScale)
                        ctx.closePath()
                        ctx.fill()
                        ctx.stroke()
                    }
                    Component.onCompleted: requestPaint()
                    onWidthChanged: requestPaint()
                }

                Text {
                    id: leftBracket
                    anchors.left: parent.left
                    anchors.leftMargin: 30 * root.uiScale
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: -4 * root.uiScale
                    text: "["
                    font.family: root.activeMono
                    font.pixelSize: Math.round(30 * root.uiScale)
                    font.bold: true
                    color: "#0A1426"
                }

                TextInput {
                    id: passwordInput
                    anchors.left: leftBracket.right
                    anchors.leftMargin: 12 * root.uiScale
                    anchors.right: keyIcon.left
                    anchors.rightMargin: 12 * root.uiScale
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: -3 * root.uiScale
                    focus: true
                    echoMode: TextInput.Password
                    passwordCharacter: root.cfgStr(config.passwordMaskChar, "•")
                    maximumLength: 128
                    clip: true
                    color: "#0A1426"
                    selectionColor: "#20D8FF"
                    selectedTextColor: "#0A1426"
                    font.family: root.activeMono
                    font.pixelSize: Math.round(28 * root.uiScale)
                    font.bold: true
                    font.letterSpacing: 3 * root.uiScale

                    onTextChanged: {
                        if (text.length > 0) root.uiRevealed = true
                    }
                    onActiveFocusChanged: {
                        if (pwBoxCanvas) pwBoxCanvas.requestPaint()
                        if (activeFocus) root.contextHint = "Enter Password & Authenticate"
                    }
                    onAccepted: root.doLogin()
                    Keys.onReturnPressed: root.doLogin()
                    Keys.onEnterPressed: root.doLogin()
                    Keys.onTabPressed: function(event) {
                        root.cycleSession()
                        event.accepted = true
                    }
                    Keys.onDownPressed: function(event) {
                        root.cycleSession()
                        event.accepted = true
                    }
                    Keys.onUpPressed: function(event) {
                        root.cycleUser()
                        event.accepted = true
                    }
                }

                Text {
                    anchors.left: passwordInput.left
                    anchors.verticalCenter: passwordInput.verticalCenter
                    visible: passwordInput.text.length === 0
                    text: "PASSWORD"
                    font.family: root.activeFont
                    font.pixelSize: Math.round(22 * root.uiScale)
                    font.bold: true
                    font.italic: true
                    font.letterSpacing: 2 * root.uiScale
                    color: "#88A0B8"
                }

                Text {
                    id: keyIcon
                    anchors.right: parent.right
                    anchors.rightMargin: 34 * root.uiScale
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: -4 * root.uiScale
                    text: "]"
                    font.family: root.activeMono
                    font.pixelSize: Math.round(30 * root.uiScale)
                    font.bold: true
                    color: passwordInput.text.length > 0 ? root.accentRed : "#0A1426"
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -10
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.doLogin()
                    }
                }
            }

            // Inline error & Caps Lock warning
            Row {
                x: 54 * root.uiScale
                spacing: 12 * root.uiScale
                visible: root.errorMessage !== "" || (typeof keyboard !== "undefined" && keyboard.capsLock)

                Rectangle {
                    visible: root.errorMessage !== ""
                    height: 30 * root.uiScale
                    width: errTxt.implicitWidth + 24 * root.uiScale
                    color: root.accentRed
                    Text {
                        id: errTxt
                        anchors.centerIn: parent
                        text: root.errorMessage
                        font.family: root.activeFont
                        font.pixelSize: Math.round(14 * root.uiScale)
                        font.bold: true
                        font.italic: true
                        color: "#FFFFFF"
                    }
                }

                Rectangle {
                    visible: typeof keyboard !== "undefined" && keyboard.capsLock
                    height: 30 * root.uiScale
                    width: capsTxt.implicitWidth + 22 * root.uiScale
                    color: "#0A1B3E"
                    border.width: 2
                    border.color: root.brightCyan
                    Text {
                        id: capsTxt
                        anchors.centerIn: parent
                        text: "CAPS LOCK"
                        font.family: root.activeFont
                        font.pixelSize: Math.round(13 * root.uiScale)
                        font.bold: true
                        color: root.brightCyan
                    }
                }
            }

            Item { width: 1; height: 8 * root.uiScale }

            SlantedMenuButton {
                text: "SESSION"
                badgeText: root.currentSessionName().toUpperCase()
                baseOffsetX: 16 * root.uiScale
                uiScale: root.uiScale
                fontFamily: root.activeFont
                accentRed: root.accentRed
                accentPink: root.accentPink
                onClicked: {
                    root.contextHint = "Cycle Desktop Session"
                    root.cycleSession()
                }
            }

            SlantedMenuButton {
                text: "SUSPEND"
                baseOffsetX: 48 * root.uiScale
                uiScale: root.uiScale
                fontFamily: root.activeFont
                accentRed: root.accentRed
                accentPink: root.accentPink
                dimmed: !sddm.canSuspend
                onClicked: {
                    root.contextHint = "Suspend Machine to RAM"
                    if (sddm.canSuspend) sddm.suspend()
                }
            }

            SlantedMenuButton {
                text: root.armedPowerAction === "reboot" ? "CONFIRM REBOOT?" : "REBOOT"
                baseOffsetX: 78 * root.uiScale
                uiScale: root.uiScale
                fontFamily: root.activeFont
                accentRed: root.accentRed
                accentPink: root.accentPink
                isArmed: root.armedPowerAction === "reboot"
                dimmed: !sddm.canReboot
                onClicked: {
                    root.contextHint = root.armedPowerAction === "reboot" ? "Click Again to Reboot Now" : "Reboot System"
                    root.triggerPower("reboot")
                }
            }

            SlantedMenuButton {
                text: root.armedPowerAction === "shutdown" ? "CONFIRM POWEROFF?" : "SHUTDOWN"
                baseOffsetX: 30 * root.uiScale
                uiScale: root.uiScale
                fontFamily: root.activeFont
                accentRed: root.accentRed
                accentPink: root.accentPink
                isArmed: root.armedPowerAction === "shutdown"
                dimmed: !sddm.canPowerOff
                onClicked: {
                    root.contextHint = root.armedPowerAction === "shutdown" ? "Click Again to Shut Down" : "Power Off System"
                    root.triggerPower("shutdown")
                }
            }
        }
    }

    // ---------------------------------------------------------
    // BOTTOM-RIGHT COMMAND LEGEND
    // ---------------------------------------------------------
    LegendBar {
        id: legendBar
        anchors.right: parent.right
        anchors.rightMargin: 52 * root.uiScale
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 38 * root.uiScale
        opacity: root.uiRevealed ? 1.0 : 0.0
        uiScale: root.uiScale
        fontFamily: root.activeFont
        actionTitle: root.contextHint

        Behavior on opacity { NumberAnimation { duration: 380; easing.type: Easing.OutCubic } }
    }

    onErrorMessageChanged: {
        if (pwBoxCanvas) pwBoxCanvas.requestPaint()
    }
}
