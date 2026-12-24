import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: panel

    visible: true
    implicitWidth: 440
    implicitHeight: 900
    color: "transparent"

    anchors {
        top: true
        left: true
        bottom: true
    }
    margins {
        top: 6
        left: 10
        bottom: 12
    }

    // Must match a regular layer surface (Wofi-like): no reserved space and no
    // window-manager interaction, so opening it never shifts other windows.
    exclusiveZone: 0
    exclusionMode: ExclusionMode.Ignore
    aboveWindows: true

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "graphite-dashboard"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    property string systemLine: "Reading system state…"
    property string clockText: "--:--"
    property string dateText: ""
    property int tabIndex: 0
    property var customBinds: []
    property var pendingRecord: null
    property var tuningDraft: ({})
    property bool capturing: false
    property string captureDisplay: "ESC"
    property bool pickerOpen: false
    property bool gameModeActive: false

    onTuningDraftChanged: updateDraftPreview()

    function updateDraftPreview() {
        // Kept explicit so slider bindings cannot loop through nested objects.
    }

    function draft() {
        return tuningDraft
    }

    function setDraft(key, value) {
        var copy = Object.assign({}, tuningDraft)
        copy[key] = value
        tuningDraft = copy
    }

    function launch(command) {
        Quickshell.execDetached(["bash", "-lc", command])
        Qt.quit()
    }

    function selectTab(index) {
        capturing = false
        pendingRecord = null
        if (index === 1)
            tuningDraft = Object.assign({}, backend.settings)
        tabIndex = index
        if (index === 0) refreshGameState()
    }

    function refreshGameState() {
        gameStateProbe.running = true
    }

    function setGameMode(enabled) {
        gameModeWriter.command = ["/home/curtiq/.local/bin/graphite-game-mode", enabled ? "on" : "off"]
        gameModeWriter.running = true
    }

    function setupNew() {
        capturing = false
        pendingRecord = { oldKeys: "", keys: "", command: "", label: "custom" }
        captureDisplay = "Нажмите комбинацию…"
        commandField.text = ""
        labelField.text = ""
    }

    function setupEdit(record) {
        capturing = false
        pendingRecord = null
        pendingRecord = {
            oldKeys: record.keys,
            keys: record.keys,
            command: record.command,
            label: record.label
        }
        captureDisplay = record.keys
        commandField.text = record.command
        labelField.text = record.label || ""
        if (record.oldKeys === "") {
            pendingRecord.oldKeys = record.keys
        }
    }

    function startCapture() {
        capturing = true
        captureDisplay = "Нажмите комбинацию…"
        captureFocus.focus = true
        captureFocus.forceActiveFocus()
    }

    function normalizeKey(key) {
        var map = {
            "Return": "Return", "Enter": "Return", "Escape": "Escape",
            "Tab": "Tab", "Backspace": "BackSpace", "Backtab": "Tab",
            "Del": "Delete", "Delete": "Delete", "Insert": "Insert",
            "Home": "Home", "End": "End", "PgUp": "Page_Up", "PgDown": "Page_Down",
            "Up": "Up", "Down": "Down", "Left": "Left", "Right": "Right",
            "Space": "Space", "Print": "Print"
        }
        if (map[key]) return map[key]
        if (key.length === 1) {
            if (/^[a-z]$/.test(key)) return key.toUpperCase()
            return key
        }
        if (key.indexOf("F") === 0 && /^F([1-9]|1[0-2])$/.test(key)) return key
        if (key === "Control") return "CTRL"
        if (key === "Shift") return "SHIFT"
        if (key === "Alt") return "ALT"
        if (key === "Meta" || key === "Super_L" || key === "Super_R") return "SUPER"
        return key
    }

    function captureKeys(event) {
        if (!capturing) return
        var key = normalizeKey(String(event.key || ""))
        if (key === "CTRL" || key === "SHIFT" || key === "ALT" || key === "SUPER" || key === "") return

        var mods = []
        if (event.modifiers & Qt.ControlModifier) mods.push("CTRL")
        if (event.modifiers & Qt.AltModifier) mods.push("ALT")
        if (event.modifiers & Qt.ShiftModifier) mods.push("SHIFT")
        if (event.modifiers & Qt.MetaModifier) mods.push("SUPER")

        captureDisplay = mods.concat([key]).join(" + ")
        capturing = false
        if (pendingRecord) {
            pendingRecord.keys = captureDisplay
        }
    }

    function recordExists(keys) {
        for (var i = 0; i < customBinds.length; i++) {
            if (String(customBinds[i].keys).toLowerCase() === String(keys).toLowerCase()) return true
        }
        return false
    }

    function saveRecord(record) {
        if (!record.keys || !record.command) {
            backend.statusText = "Нужны клавиши и команда"
            return
        }
        backend.replaceBind(record.oldKeys || "", record.keys, record.command, record.label || record.command)
    }

    function deleteRecord(record) {
        backend.replaceBind(record.keys, "", "", "")
    }

    ConfigBackend {
        id: backend
        onBindsLoaded: rows => {
            panel.customBinds = rows
            panel.debugLog("binds loaded: " + JSON.stringify(rows))
        }
        onSettingsSaved: {
            if (tabIndex === 1)
                tuningDraft = Object.assign({}, backend.settings)
            panel.debugLog("settings saved")
        }
        onSettingsLoaded: {
            if (panel.tabIndex === 1)
                panel.tuningDraft = Object.assign({}, backend.settings)
        }
        Component.onCompleted: {
            loadSettings()
            loadBinds()
            tuningDraft = Object.assign({}, settings)
        }
    }

    function debugLog(message) {
        // No-op by default; logging can be enabled here while diagnosing locally.
        if (false)
            console.log(message)
    }

    function shQuote(value) {
        return "'" + String(value).replace(/'/g, "'\\''") + "'"
    }

    Process {
        id: debugWriter
        running: false
    }

    IpcHandler {
        target: "graphite"
        function setTab(index: int): void {
            panel.selectTab(index)
        }
        function openEditor(): void {
            panel.setupNew()
        }
    }

    Process {
        id: systemProbe
        command: ["bash", "-lc", "printf 'RTX 3060  ·  Wayland  ·  %s Hz\\n%s\\n' \"$(hyprctl monitors -j | python3 -c 'import json,sys; print(round(json.load(sys.stdin)[0][\"refreshRate\"]))')\" \"$(uptime -p)\""]
        running: true
        stdout: SplitParser {
            onRead: data => {
                const line = data.trim()
                panel.systemLine = panel.systemLine === "Reading system state…" || panel.systemLine === ""
                    ? line : panel.systemLine + "\n" + line
            }
        }
    }

    Process {
        id: gameStateProbe
        command: ["/home/curtiq/.local/bin/graphite-game-mode", "status"]
        running: true
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: panel.gameModeActive = text.trim().indexOf("gaming") === 0
        }
    }

    Process {
        id: gameModeWriter
        running: false
        onExited: {
            panel.refreshGameState()
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            const now = new Date()
            panel.clockText = Qt.formatTime(now, "HH:mm")
            panel.dateText = Qt.formatDate(now, "dddd, dd MMMM")
        }
    }

    Item {
        id: captureFocus
        anchors.fill: parent
        focus: false

        Keys.onPressed: event => {
            panel.captureKeys(event)
            event.accepted = true
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 22
        color: "#e6101317"
        border.width: 1
        border.color: "#26c9d2dc"

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 21
            color: "transparent"
            border.width: 1
            border.color: "#0fd5dde6"
        }

        Column {
            anchors.fill: parent
            anchors.margins: 22
            spacing: 0

            // Header
            Row {
                width: parent.width
                spacing: 10

                Column {
                    width: parent.width - 42
                    spacing: 2

                    Text {
                        text: "GRAPHITE / DECK"
                        color: "#8c96a3"
                        font.family: "Inter"
                        font.pixelSize: 10
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.7
                    }

                    Text {
                        text: "Command center"
                        color: "#e6eaef"
                        font.family: "Inter Display"
                        font.pixelSize: 22
                        font.weight: Font.DemiBold
                    }
                }

                Rectangle {
                    width: 32
                    height: 32
                    radius: 10
                    color: closeMouse.containsMouse ? "#25c9d2dc" : "#101317"
                    border.width: 1
                    border.color: "#1fc9d2dc"

                    Text {
                        anchors.centerIn: parent
                        text: "×"
                        color: "#c9d2dc"
                        font.pixelSize: 21
                    }

                    MouseArea {
                        id: closeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: Qt.quit()
                    }
                }
            }

            Item { width: 1; height: 16 }

            // Tabs
            Row {
                width: parent.width
                spacing: 6

                Repeater {
                    model: [
                        { label: "OVERVIEW", icon: "◫" },
                        { label: "CONFIG", icon: "⚙" },
                        { label: "BINDS", icon: "⌘" }
                    ]

                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        width: (parent.width - 12) / 3
                        height: 34
                        radius: 11
                        color: panel.tabIndex === index ? "#d5dde6" : (tabMouse.containsMouse ? "#18c9d2dc" : "#0b20252b")
                        border.width: panel.tabIndex === index ? 0 : 1
                        border.color: "#18c9d2dc"

                        Text {
                            anchors.centerIn: parent
                            text: modelData.icon + "  " + modelData.label
                            color: panel.tabIndex === index ? "#101317" : "#a7b0bc"
                            font.family: "Inter"
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                            font.letterSpacing: 0.6
                        }

                        MouseArea {
                            id: tabMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: panel.selectTab(index)
                        }
                    }
                }
            }

            Item { width: 1; height: 18 }

            // Scrollable content area
            Flickable {
                id: pageFlick
                width: parent.width
                height: parent.height - 34 - 18 - 16 - 24
                contentWidth: width
                contentHeight: pageContent.height
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                    width: 4
                    contentItem: Rectangle { radius: 2; color: "#35c9d2dc" }
                    background: Item {}
                }

                Column {
                    id: pageContent
                    width: pageFlick.width - 8
                    spacing: 0

                    // ───────────────────────── OVERVIEW ─────────────────────────
                    Column {
                        width: parent.width
                        visible: panel.tabIndex === 0
                        spacing: 0

                        Text {
                            text: panel.clockText
                            color: "#f2f5f8"
                            font.family: "Inter Display"
                            font.pixelSize: 52
                            font.weight: Font.Light
                        }

                        Text {
                            y: -6
                            text: panel.dateText
                            color: "#8c96a3"
                            font.family: "Inter"
                            font.pixelSize: 12
                        }

                        Item { width: 1; height: 20 }

                        Rectangle {
                            width: parent.width
                            height: 46
                            radius: 13
                            color: gameModeMouse.containsMouse ? "#18c9d2dc" : "#0b20252b"
                            border.width: 1
                            border.color: panel.gameModeActive ? "#65d5dde6" : "#1ac9d2dc"

                            Row {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 10

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "◈"
                                    color: panel.gameModeActive ? "#f2f5f8" : "#a7b0bc"
                                    font.pixelSize: 17
                                }

                                Column {
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 1
                                    Text {
                                        text: panel.gameModeActive ? "Игровой режим: ON" : "Игровой режим"
                                        color: "#e6eaef"
                                        font.family: "Inter"
                                        font.pixelSize: 11
                                        font.weight: Font.DemiBold
                                    }
                                    Text {
                                        text: "Performance profile · effects"
                                        color: "#6c7683"
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 8
                                    }
                                }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: panel.gameModeActive ? "ВЫКЛ" : "ВКЛ"
                                    color: panel.gameModeActive ? "#d5dde6" : "#8c96a3"
                                    font.family: "Inter"
                                    font.pixelSize: 9
                                    font.weight: Font.DemiBold
                                    font.letterSpacing: 0.7
                                }
                            }

                            MouseArea {
                                id: gameModeMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: panel.setGameMode(!panel.gameModeActive)
                            }
                        }

                        Item { width: 1; height: 12 }

                        Text {
                            text: "QUICK ACTIONS"
                            color: "#8c96a3"
                            font.family: "Inter"
                            font.pixelSize: 9
                            font.weight: Font.DemiBold
                            font.letterSpacing: 1.4
                        }

                        Item { width: 1; height: 9 }

                        Grid {
                            columns: 2
                            columnSpacing: 9
                            rowSpacing: 9

                            Repeater {
                                model: [
                                    { label: "Terminal", hint: "Kitty", icon: "⌁", command: "kitty" },
                                    { label: "Files", hint: "Dolphin", icon: "▱", command: "dolphin" },
                                    { label: "Browser", hint: "Chromium", icon: "◌", command: "chromium" },
                                    { label: "Audio", hint: "Mixer", icon: "◒", command: "pavucontrol" }
                                ]

                                delegate: Rectangle {
                                    required property var modelData
                                    width: (pageFlick.width - 17) / 2
                                    height: 64
                                    radius: 14
                                    color: actionMouse.containsMouse ? "#1ac9d2dc" : "#0d20252b"
                                    border.width: 1
                                    border.color: actionMouse.containsMouse ? "#45d5dde6" : "#1ac9d2dc"

                                    Row {
                                        anchors.fill: parent
                                        anchors.margins: 12
                                        spacing: 10

                                        Text {
                                            width: 22
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: modelData.icon
                                            color: "#d5dde6"
                                            font.pixelSize: 20
                                        }

                                        Column {
                                            anchors.verticalCenter: parent.verticalCenter
                                            spacing: 2

                                            Text {
                                                text: modelData.label
                                                color: "#e6eaef"
                                                font.family: "Inter"
                                                font.pixelSize: 12
                                                font.weight: Font.DemiBold
                                            }

                                            Text {
                                                text: modelData.hint
                                                color: "#8c96a3"
                                                font.family: "Inter"
                                                font.pixelSize: 10
                                            }
                                        }
                                    }

                                    MouseArea {
                                        id: actionMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: panel.launch(modelData.command)
                                    }
                                }
                            }
                        }

                        Item { width: 1; height: 20 }

                        Rectangle { width: parent.width; height: 1; color: "#1ac9d2dc" }

                        Item { width: 1; height: 14 }

                        Text {
                            text: "SESSION"
                            color: "#8c96a3"
                            font.family: "Inter"
                            font.pixelSize: 9
                            font.weight: Font.DemiBold
                            font.letterSpacing: 1.4
                        }

                        Item { width: 1; height: 6 }

                        Text {
                            width: parent.width
                            text: panel.systemLine
                            color: "#c9d2dc"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 10
                            lineHeight: 1.25
                            wrapMode: Text.Wrap
                        }

                        Item { width: 1; height: 14 }

                        Text {
                            text: "HYPRLAND + QUICKSHELL"
                            color: "#6c7683"
                            font.family: "Inter"
                            font.pixelSize: 8
                            font.weight: Font.DemiBold
                            font.letterSpacing: 1.2
                        }

                        Item { width: 1; height: 8 }

                        Rectangle { width: 68; height: 2; radius: 1; color: "#5cd5dde6" }

                        Item { width: 1; height: 8 }

                        Text {
                            text: "Super + D  ·  toggle deck"
                            color: "#6c7683"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 9
                        }
                    }

                    // ───────────────────────── CONFIG ───────────────────────────
                    Column {
                        width: parent.width
                        visible: panel.tabIndex === 1
                        spacing: 0

                        Text {
                            text: "ВИЗУАЛЬНЫЕ НАСТРОЙКИ"
                            color: "#8c96a3"
                            font.family: "Inter"
                            font.pixelSize: 9
                            font.weight: Font.DemiBold
                            font.letterSpacing: 1.4
                        }

                        Item { width: 1; height: 12 }

                        Repeater {
                            model: [
                                { key: "rounding", title: "Скругление окон", hint: "Hyprland · decoration.rounding", min: 0, max: 24, step: 1, unit: "px" },
                                { key: "gaps_in", title: "Отступы внутри", hint: "general.gaps_in", min: 0, max: 16, step: 1, unit: "px" },
                                { key: "gaps_out", title: "Отступы снаружи", hint: "general.gaps_out", min: 0, max: 24, step: 1, unit: "px" },
                                { key: "blur_size", title: "Сила размытия", hint: "decoration.blur.size", min: 2, max: 12, step: 1, unit: "" },
                                { key: "blur_passes", title: "Проходы blur", hint: "decoration.blur.passes", min: 1, max: 4, step: 1, unit: "" },
                                { key: "animation_speed", title: "Скорость анимаций", hint: "windows · workspaces", min: 1, max: 10, step: 1, unit: "" },
                                { key: "inactive_opacity", title: "Прозрачность неактивных", hint: "decoration.inactive_opacity", min: 0.7, max: 1.0, step: 0.01, unit: "" }
                            ]

                            delegate: Rectangle {
                                required property var modelData
                                width: pageContent.width
                                height: 60
                                radius: 13
                                color: "#0b20252b"
                                border.width: 1
                                border.color: "#15c9d2dc"

                                Column {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 1

                                    Text {
                                        text: modelData.title
                                        color: "#e6eaef"
                                        font.family: "Inter"
                                        font.pixelSize: 12
                                        font.weight: Font.DemiBold
                                    }

                                    Text {
                                        text: modelData.hint
                                        color: "#6c7683"
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 9
                                    }
                                }

                                Text {
                                    anchors.right: parent.right
                                    anchors.rightMargin: 12
                                    anchors.top: parent.top
                                    anchors.topMargin: 9
                                    text: {
                                        const v = panel.tuningDraft[modelData.key]
                                        if (v === undefined) return "—"
                                        return (modelData.step < 1 ? Number(v).toFixed(2) : Math.round(v)) + modelData.unit
                                    }
                                    color: "#d5dde6"
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                }

                                Slider {
                                    id: tuneSlider
                                    anchors.left: parent.left
                                    anchors.leftMargin: 8
                                    anchors.right: parent.right
                                    anchors.rightMargin: 8
                                    anchors.bottom: parent.bottom
                                    anchors.bottomMargin: 6
                                    from: modelData.min
                                    to: modelData.max
                                    stepSize: modelData.step
                                    snapMode: Slider.SnapAlways
                                    value: panel.tuningDraft[modelData.key] !== undefined ? panel.tuningDraft[modelData.key] : modelData.min
                                    onMoved: panel.setDraft(modelData.key, value)

                                    background: Rectangle {
                                        x: tuneSlider.leftPadding
                                        y: tuneSlider.topPadding + tuneSlider.availableHeight / 2 - height / 2
                                        width: tuneSlider.availableWidth
                                        height: 3
                                        radius: 2
                                        color: "#2230383f"

                                        Rectangle {
                                            width: tuneSlider.visualPosition * parent.width
                                            height: parent.height
                                            radius: 2
                                            color: "#c9d2dc"
                                        }
                                    }

                                    handle: Rectangle {
                                        x: tuneSlider.leftPadding + tuneSlider.visualPosition * (tuneSlider.availableWidth - width)
                                        y: tuneSlider.topPadding + tuneSlider.availableHeight / 2 - height / 2
                                        width: 12
                                        height: 12
                                        radius: 6
                                        color: "#f2f5f8"
                                        border.width: 1
                                        border.color: "#6c7683"
                                    }
                                }
                            }
                        }

                        Item { width: 1; height: 4 }

                        Row {
                            width: pageContent.width
                            spacing: 9

                            Rectangle {
                                width: (parent.width - 9) / 2
                                height: 42
                                radius: 12
                                color: blurToggle.containsMouse ? "#18c9d2dc" : "#0b20252b"
                                border.width: 1
                                border.color: "#18c9d2dc"

                                Text {
                                    anchors.centerIn: parent
                                    text: "BLUR  " + (panel.tuningDraft.blur ? "ON" : "OFF")
                                    color: panel.tuningDraft.blur ? "#d5dde6" : "#6c7683"
                                    font.family: "Inter"
                                    font.pixelSize: 10
                                    font.weight: Font.DemiBold
                                    font.letterSpacing: 0.7
                                }

                                MouseArea { id: blurToggle; anchors.fill: parent; hoverEnabled: true; onClicked: panel.setDraft("blur", !panel.tuningDraft.blur) }
                            }

                            Rectangle {
                                width: (parent.width - 9) / 2
                                height: 42
                                radius: 12
                                color: shadowToggle.containsMouse ? "#18c9d2dc" : "#0b20252b"
                                border.width: 1
                                border.color: "#18c9d2dc"

                                Text {
                                    anchors.centerIn: parent
                                    text: "SHADOW  " + (panel.tuningDraft.shadow ? "ON" : "OFF")
                                    color: panel.tuningDraft.shadow ? "#d5dde6" : "#6c7683"
                                    font.family: "Inter"
                                    font.pixelSize: 10
                                    font.weight: Font.DemiBold
                                    font.letterSpacing: 0.7
                                }

                                MouseArea { id: shadowToggle; anchors.fill: parent; hoverEnabled: true; onClicked: panel.setDraft("shadow", !panel.tuningDraft.shadow) }
                            }
                        }

                        Item { width: 1; height: 10 }

                        Rectangle {
                            width: pageContent.width
                            height: 42
                            radius: 12
                            color: applyMouse.containsMouse ? "#d5dde6" : "#b8c9d2dc"
                            border.width: 1
                            border.color: "#35d5dde6"

                            Text {
                                anchors.centerIn: parent
                                text: "ПРИМЕНИТЬ И СОХРАНИТЬ"
                                color: "#101317"
                                font.family: "Inter"
                                font.pixelSize: 10
                                font.weight: Font.Bold
                                font.letterSpacing: 0.8
                            }

                            MouseArea {
                                id: applyMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: backend.saveSettings(Object.assign({}, panel.tuningDraft))
                            }
                        }

                        Item { width: 1; height: 8 }

                        Text {
                            width: pageContent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: backend.statusText
                            color: "#6c7683"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 9
                        }
                    }

                    // ───────────────────────── BINDS ────────────────────────────
                    Column {
                        width: parent.width
                        visible: panel.tabIndex === 2
                        spacing: 0

                        Text {
                            text: "ПОЛЬЗОВАТЕЛЬСКИЕ БИНДЫ"
                            color: "#8c96a3"
                            font.family: "Inter"
                            font.pixelSize: 9
                            font.weight: Font.DemiBold
                            font.letterSpacing: 1.4
                        }

                        Item { width: 1; height: 6 }

                        Text {
                            width: parent.width
                            text: "Базовые бинды остаются в keybinds.lua. Новые и изменённые сохраняются в custom-binds.lua."
                            color: "#6c7683"
                            font.family: "Inter"
                            font.pixelSize: 10
                            wrapMode: Text.Wrap
                            lineHeight: 1.25
                        }

                        Item { width: 1; height: 12 }

                        Repeater {
                            model: panel.customBinds

                            delegate: Rectangle {
                                required property var modelData
                                width: pageContent.width
                                height: 64
                                radius: 13
                                color: "#0b20252b"
                                border.width: 1
                                border.color: "#15c9d2dc"

                                Column {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 12
                                    anchors.right: editMouse.left
                                    anchors.rightMargin: 8
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 2

                                    Text {
                                        text: modelData.keys
                                        color: "#d5dde6"
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 11
                                        font.weight: Font.DemiBold
                                    }

                                    Text {
                                        width: parent.width
                                        text: modelData.command
                                        color: "#8c96a3"
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 9
                                        elide: Text.ElideRight
                                    }
                                }

                                Rectangle {
                                    anchors.right: delMouse.left
                                    anchors.rightMargin: 6
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 42
                                    height: 28
                                    radius: 9
                                    color: editMouse.containsMouse ? "#18c9d2dc" : "transparent"
                                    border.width: 1
                                    border.color: "#18c9d2dc"

                                    Text { anchors.centerIn: parent; text: "EDIT"; color: "#a7b0bc"; font.family: "Inter"; font.pixelSize: 8; font.weight: Font.DemiBold }
                                    MouseArea {
                                        id: editMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: {
                                            panel.pendingRecord = null
                                            panel.captureDisplay = "Нажмите комбинацию…"
                                            panel.setupEdit(modelData)
                                        }
                                    }
                                }

                                Rectangle {
                                    anchors.right: parent.right
                                    anchors.rightMargin: 8
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 28
                                    height: 28
                                    radius: 9
                                    color: delMouse.containsMouse ? "#25c9d2dc" : "transparent"

                                    Text { anchors.centerIn: parent; text: "×"; color: "#8c96a3"; font.pixelSize: 16 }
                                    MouseArea { id: delMouse; anchors.fill: parent; hoverEnabled: true; onClicked: panel.deleteRecord(modelData) }
                                }
                            }
                        }

                        Rectangle {
                            width: pageContent.width
                            height: 38
                            radius: 11
                            color: newMouse.containsMouse ? "#18c9d2dc" : "#0b20252b"
                            border.width: 1
                            border.color: "#2ad5dde6"

                            Text {
                                anchors.centerIn: parent
                                text: "＋  НОВЫЙ БИНД"
                                color: "#c9d2dc"
                                font.family: "Inter"
                                font.pixelSize: 10
                                font.weight: Font.DemiBold
                                font.letterSpacing: 0.7
                            }

                            MouseArea {
                                id: newMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: panel.setupNew()
                            }
                        }

                        Item { width: 1; height: 12 }

                        Rectangle {
                            width: pageContent.width
                            height: 1
                            color: "#1ac9d2dc"
                        }

                        Item { width: 1; height: 12 }

                        Text {
                            text: "ПОЛЕЗНЫЕ СОЧЕТАНИЯ"
                            color: "#8c96a3"
                            font.family: "Inter"
                            font.pixelSize: 9
                            font.weight: Font.DemiBold
                            font.letterSpacing: 1.4
                        }

                        Item { width: 1; height: 8 }

                        Repeater {
                            model: [
                                { keys: "Super + Return", action: "Kitty" },
                                { keys: "Super + Space", action: "Rofi" },
                                { keys: "Super + D", action: "Graphite Deck" },
                                { keys: "Super + B", action: "Chromium" },
                                { keys: "Super + E", action: "Dolphin" },
                                { keys: "Super + 1…0", action: "Workspaces 1–10" }
                            ]

                            delegate: Row {
                                required property var modelData
                                width: pageContent.width
                                height: 24

                                Text {
                                    width: 118
                                    text: modelData.keys
                                    color: "#8c96a3"
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 10
                                }

                                Text {
                                    text: modelData.action
                                    color: "#c9d2dc"
                                    font.family: "Inter"
                                    font.pixelSize: 10
                                }
                            }
                        }

                        Item { width: 1; height: 8 }

                        Text {
                            width: pageContent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: backend.statusText
                            color: "#6c7683"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 10
                        }
                    }
                }
            }

        }
    }

    // ─────────────────────────── BIND EDITOR MODAL ───────────────────────────
    Rectangle {
        id: editorOverlay
        visible: panel.pendingRecord !== null
        width: parent.width - 4
        height: 350
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        anchors.horizontalCenter: parent.horizontalCenter
        radius: 18
        color: "#ec0b0d10"
        border.width: 1
        border.color: "#45d5dde6"
        z: 100

        Column {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 7

            Text {
                text: panel.pendingRecord && panel.pendingRecord.oldKeys ? "EDIT BIND" : "NEW BIND"
                color: "#8c96a3"
                font.family: "Inter"
                font.pixelSize: 10
                font.weight: Font.DemiBold
                font.letterSpacing: 1.5
            }

            Text {
                text: "Клавиши"
                color: "#6c7683"
                font.family: "Inter"
                font.pixelSize: 10
            }

            Rectangle {
                width: parent.width
                height: 44
                radius: 12
                color: panel.capturing ? "#18c9d2dc" : "#0b20252b"
                border.width: 1
                border.color: panel.capturing ? "#65d5dde6" : "#25c9d2dc"

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: panel.captureDisplay
                    color: panel.capturing ? "#f2f5f8" : "#d5dde6"
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: panel.startCapture()
                }
            }

            Text {
                text: "Команда"
                color: "#6c7683"
                font.family: "Inter"
                font.pixelSize: 10
            }

            TextField {
                id: commandField
                width: parent.width
                height: 40
                color: "#e6eaef"
                selectionColor: "#4b66707b"
                selectedTextColor: "#101317"
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 11
                placeholderText: "например, chromium"
                placeholderTextColor: "#5f6976"
                background: Rectangle {
                    radius: 12
                    color: "#0b20252b"
                    border.width: 1
                    border.color: commandField.activeFocus ? "#55d5dde6" : "#1fc9d2dc"
                }
                Component.onCompleted: {
                    // Text changes are copied into pendingRecord before saving.
                }
            }

            Text {
                text: "Название"
                color: "#6c7683"
                font.family: "Inter"
                font.pixelSize: 10
            }

            TextField {
                id: labelField
                width: parent.width
                height: 40
                color: "#e6eaef"
                selectionColor: "#4b66707b"
                selectedTextColor: "#101317"
                font.family: "Inter"
                font.pixelSize: 11
                placeholderText: "необязательно"
                placeholderTextColor: "#5f6976"
                background: Rectangle {
                    radius: 12
                    color: "#0b20252b"
                    border.width: 1
                    border.color: labelField.activeFocus ? "#55d5dde6" : "#1fc9d2dc"
                }
                Component.onCompleted: {
                    // Text changes are copied into pendingRecord before saving.
                }
            }

            Item { width: 1; height: 4 }

            Row {
                width: parent.width
                spacing: 9

                Rectangle {
                    width: (parent.width - 9) / 2
                    height: 40
                    radius: 12
                    color: "#0b20252b"
                    border.width: 1
                    border.color: "#1fc9d2dc"

                    Text { anchors.centerIn: parent; text: "ОТМЕНА"; color: "#8c96a3"; font.family: "Inter"; font.pixelSize: 10; font.weight: Font.DemiBold; font.letterSpacing: 0.7 }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            panel.capturing = false
                            panel.pendingRecord = null
                        }
                    }
                }

                Rectangle {
                    width: (parent.width - 9) / 2
                    height: 40
                    radius: 12
                    color: "#d5dde6"

                    Text { anchors.centerIn: parent; text: "СОХРАНИТЬ"; color: "#101317"; font.family: "Inter"; font.pixelSize: 10; font.weight: Font.Bold; font.letterSpacing: 0.7 }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (panel.pendingRecord) {
                                var r = panel.pendingRecord
                                r.command = commandField.text.trim()
                                r.label = labelField.text.trim() || r.command
                                panel.saveRecord(r)
                                panel.capturing = false
                                panel.pendingRecord = null
                            }
                        }
                    }
                }
            }
        }
    }
}
