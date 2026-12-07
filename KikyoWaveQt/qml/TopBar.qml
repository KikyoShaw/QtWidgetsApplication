import QtQuick 2.12

FocusScope {
    id: root
    property bool compact: width < 1100
    property bool sceneOpen: false
    property bool settingsOpen: false
    readonly property bool popupOpen: sceneOpen || settingsOpen
    readonly property string sceneLabel: waveBackend.scene === "midnight" ? "午夜蓝" : waveBackend.scene === "forest" ? "深林" : "日落余晖"
    height: compact ? 138 : 100
    z: 20

    function closePopups() { sceneOpen = false; settingsOpen = false; }
    function inside(item, px, py) {
        var p = root.mapToItem(item, px, py);
        return p.x >= 0 && p.y >= 0 && p.x < item.width && p.y < item.height;
    }
    function dismissOutside(px, py) {
        if (sceneOpen && !inside(sceneMenu, px, py) && !inside(sceneButton, px, py)) sceneOpen = false;
        if (settingsOpen && !inside(settingsMenu, px, py) && !inside(settingsButton, px, py)) settingsOpen = false;
    }
    function chooseMode(index) {
        if (index === 1 && waveBackend.mode === 1) waveBackend.reshuffle();
        else waveBackend.mode = index;
    }
    Keys.onEscapePressed: { root.closePopups(); event.accepted = true; }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: "#fc080809" }
            GradientStop { position: 1; color: "#ed080809" }
        }
    }
    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: "#10ffffff" }
    MouseArea {
        anchors.fill: parent
        onPressed: { root.closePopups(); waveWindow.beginWindowDrag(); }
        onPositionChanged: if (pressed) waveWindow.updateWindowDrag()
        onReleased: waveWindow.endWindowDrag()
        onCanceled: waveWindow.endWindowDrag()
        onDoubleClicked: waveWindow.toggleMaximize()
    }

    Item {
        x: 30; y: 20; width: 135; height: 57
        Text {
            text: "KIKYO"
            color: "#dce0e5"
            font.family: "Segoe UI"
            font.pixelSize: 26
            font.bold: true
            font.letterSpacing: 4.5
            style: Text.Raised
            styleColor: "#545a64"
        }
        Text {
            y: 34; x: 1
            text: "WAVE"
            color: "#bfc2c7"
            font.family: "Segoe UI"
            font.pixelSize: 24
            font.bold: true
            font.italic: true
            font.letterSpacing: 4
        }
    }

    Rectangle {
        id: searchBox
        x: 188; y: 31
        width: root.compact ? Math.min(300, root.width - tools.width - 230) : Math.max(176, Math.min(240, root.width * 0.17))
        height: 37; radius: 19
        color: input.activeFocus ? "#303137" : "#26272c"
        border.width: 1
        border.color: input.activeFocus ? "#74898d" : "#1cffffff"
        MouseArea { anchors.fill: parent; onPressed: input.forceActiveFocus(Qt.MouseFocusReason) }
        WaveIcon { x: 13; anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 17; color: "#969ba5" }
        Text {
            x: 39; anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 51
            elide: Text.ElideRight
            text: "搜索封面、编号或氛围"
            visible: input.text.length === 0
            color: "#737780"; font.pixelSize: 12
        }
        TextInput {
            id: input
            anchors { left: parent.left; leftMargin: 39; right: clearSearch.left; rightMargin: 3; verticalCenter: parent.verticalCenter }
            text: waveBackend.query
            color: "#e7e9ec"
            font.pixelSize: 13
            maximumLength: 128
            selectByMouse: true
            selectionColor: "#526f73"
            clip: true
            activeFocusOnTab: true
            Accessible.name: "搜索封面、歌手或氛围"
            onTextEdited: waveBackend.query = text
            Keys.onEscapePressed: {
                root.closePopups();
                if (text.length > 0) waveBackend.query = "";
                event.accepted = true;
            }
        }
        IconButton {
            id: clearSearch
            anchors.right: parent.right; anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            width: 29; height: 29; iconSize: 13; name: "x"
            visible: input.text.length > 0
            tooltip: "清空搜索"
            onClicked: { waveBackend.query = ""; input.forceActiveFocus(); }
        }
    }

    Row {
        id: discoveryControls
        x: root.compact ? (root.width - width) / 2 : Math.max(searchBox.x + searchBox.width + 28, (root.width - width) / 2)
        y: root.compact ? 91 : 32
        spacing: 19
        Row {
            spacing: 3
            Repeater {
                model: ["默认", "尝新", "熟悉"]
                delegate: Rectangle {
                    id: modeButton
                    width: 61; height: 35; radius: 18
                    property bool chosen: waveBackend.mode === index
                    color: chosen ? "#e1e2df" : modeHit.containsMouse ? "#19ffffff" : "transparent"
                    border.width: activeFocus ? 1 : 0
                    border.color: "#aee3e1"
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData
                    Accessible.onPressAction: root.chooseMode(index)
                    Text { anchors.centerIn: parent; text: modelData; color: modeButton.chosen ? "#242529" : "#aaadb5"; font.pixelSize: 13; font.bold: modeButton.chosen }
                    MouseArea {
                        id: modeHit
                        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: { modeButton.forceActiveFocus(Qt.MouseFocusReason); root.chooseMode(index); }
                    }
                    Keys.onPressed: {
                        if (!event.isAutoRepeat && (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)) {
                            root.chooseMode(index); event.accepted = true;
                        }
                    }
                }
            }
        }
        Rectangle {
            id: sceneButton
            width: 111; height: 35; radius: 18
            color: sceneHit.containsMouse || root.sceneOpen ? "#242f3438" : "transparent"
            border.width: activeFocus ? 1 : 0; border.color: "#80999c"
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: "切换氛围：" + root.sceneLabel
            Accessible.onPressAction: { root.settingsOpen = false; root.sceneOpen = !root.sceneOpen; }
            WaveIcon { x: 10; anchors.verticalCenter: parent.verticalCenter; name: waveBackend.scene === "midnight" ? "moon" : "sun"; size: 16; color: "#b5a89b" }
            Text { x: 33; anchors.verticalCenter: parent.verticalCenter; text: root.sceneLabel; color: "#b9b9bf"; font.pixelSize: 12 }
            WaveIcon { x: 91; anchors.verticalCenter: parent.verticalCenter; name: "chevron-down"; size: 11; color: "#8a8c95" }
            MouseArea {
                id: sceneHit
                anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: { sceneButton.forceActiveFocus(); root.settingsOpen = false; root.sceneOpen = !root.sceneOpen; }
            }
            Keys.onPressed: {
                if (!event.isAutoRepeat && (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)) {
                    root.settingsOpen = false; root.sceneOpen = !root.sceneOpen; event.accepted = true;
                }
            }
        }
    }

    Row {
        id: tools
        x: root.width - width - 16; y: 31
        spacing: 5
        IconButton {
            width: 35; height: 35
            name: "user"; tooltip: "本地封面漫游 · 未登录账号"; available: false
            RoundedImage { anchors.fill: parent; anchors.margins: 3; radius: 15; source: "qrc:/covers/12.jpg" }
        }
        IconButton {
            id: settingsButton
            name: "sliders"; tooltip: "墙面动效设置"; checked: root.settingsOpen; iconSize: 19
            onClicked: { root.sceneOpen = false; root.settingsOpen = !root.settingsOpen; }
        }
        IconButton {
            name: waveBackend.motionEnabled ? "pause" : "play"
            tooltip: waveWindow.reducedMotion ? "系统已启用减少动态效果" : waveBackend.motionEnabled ? "暂停墙面流动" : "继续墙面流动"
            checked: waveBackend.motionEnabled && !waveWindow.reducedMotion
            available: !waveWindow.reducedMotion
            iconSize: 17
            onClicked: waveBackend.motionEnabled = !waveBackend.motionEnabled
        }
        Item { width: 13; height: 36; Rectangle { width: 1; height: 17; color: "#28ffffff"; anchors.centerIn: parent } }
        IconButton { name: "minus"; tooltip: "最小化"; iconSize: 16; onClicked: waveWindow.minimizeWindow() }
        IconButton { name: waveWindow.maximized ? "restore" : "maximize"; tooltip: waveWindow.maximized ? "还原窗口" : "最大化"; iconSize: 15; onClicked: waveWindow.toggleMaximize() }
        IconButton { name: "x"; tooltip: "关闭"; iconSize: 17; danger: true; onClicked: waveWindow.closeWindow() }
    }

    Rectangle {
        id: sceneMenu
        x: discoveryControls.x + sceneButton.x
        y: discoveryControls.y + 43
        width: 180; height: 144; radius: 13
        visible: root.sceneOpen
        color: "#fb26282d"; border.width: 1; border.color: "#394046"
        z: 100
        MouseArea { anchors.fill: parent }
        Column {
            x: 8; y: 9; spacing: 3
            Repeater {
                model: [{ key: "dusk", title: "日落余晖", tint: "#aa735b" },
                        { key: "midnight", title: "午夜蓝", tint: "#576e9a" },
                        { key: "forest", title: "深林", tint: "#608471" }]
                delegate: Rectangle {
                    id: sceneChoice
                    width: 164; height: 40; radius: 8
                    color: sceneChoiceHit.containsMouse || waveBackend.scene === modelData.key ? "#18ffffff" : "transparent"
                    activeFocusOnTab: root.sceneOpen
                    Rectangle { x: 11; anchors.verticalCenter: parent.verticalCenter; width: 13; height: 13; radius: 7; color: modelData.tint }
                    Text { x: 35; anchors.verticalCenter: parent.verticalCenter; text: modelData.title; color: "#dcdee4"; font.pixelSize: 13 }
                    WaveIcon { x: 137; anchors.verticalCenter: parent.verticalCenter; size: 15; name: "check"; color: "#add7ce"; visible: waveBackend.scene === modelData.key }
                    function selectScene() { waveBackend.scene = modelData.key; root.sceneOpen = false; }
                    MouseArea { id: sceneChoiceHit; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: sceneChoice.selectScene() }
                    Keys.onPressed: {
                        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                            sceneChoice.selectScene(); event.accepted = true;
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        id: settingsMenu
        x: Math.min(root.width - width - 18, tools.x + settingsButton.x - 115)
        y: 79; width: 268; height: 194; radius: 14
        visible: root.settingsOpen
        color: "#fb26282d"; border.width: 1; border.color: "#394046"
        z: 101
        MouseArea { anchors.fill: parent }
        Text { x: 20; y: 17; text: "墙面动效"; color: "#e4e6e9"; font.pixelSize: 14; font.bold: true }
        Text { x: 20; y: 49; text: "流动速度"; color: "#adafb8"; font.pixelSize: 12 }
        Text { anchors.right: parent.right; anchors.rightMargin: 20; y: 49; text: waveBackend.speed.toFixed(1) + " ×"; color: "#cbdad9"; font.pixelSize: 12 }
        Item {
            id: speedSlider
            x: 20; y: 76; width: parent.width - 40; height: 27
            activeFocusOnTab: root.settingsOpen && !waveWindow.reducedMotion
            opacity: waveWindow.reducedMotion ? 0.4 : 1
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 3; radius: 2; color: "#484c54" }
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: (waveBackend.speed - 0.2) / 2.8 * parent.width; height: 3; radius: 2; color: "#aac8c4" }
            Rectangle {
                x: (waveBackend.speed - 0.2) / 2.8 * (parent.width - width)
                anchors.verticalCenter: parent.verticalCenter
                width: 13; height: 13; radius: 7; color: "#dfebe8"
                border.width: speedSlider.activeFocus ? 2 : 0; border.color: "#7faaa7"
            }
            function setFromX(px) { waveBackend.speed = Math.round((0.2 + Math.max(0, Math.min(1, px / width)) * 2.8) * 10) / 10; }
            MouseArea {
                anchors.fill: parent
                enabled: !waveWindow.reducedMotion
                cursorShape: Qt.PointingHandCursor
                onPressed: { speedSlider.forceActiveFocus(); speedSlider.setFromX(mouse.x); }
                onPositionChanged: if (pressed) speedSlider.setFromX(mouse.x)
            }
            Keys.onPressed: {
                if (event.key === Qt.Key_Left || event.key === Qt.Key_Right) {
                    waveBackend.speed = Math.max(0.2, Math.min(3, Math.round((waveBackend.speed + (event.key === Qt.Key_Left ? -0.1 : 0.1)) * 10) / 10));
                    event.accepted = true;
                }
            }
        }
        Text { x: 20; y: 111; text: "舒缓"; color: "#757b86"; font.pixelSize: 10 }
        Text { anchors.right: parent.right; anchors.rightMargin: 20; y: 111; text: "轻快"; color: "#757b86"; font.pixelSize: 10 }
        Text {
            x: 20; y: 145; width: parent.width - 40
            text: waveWindow.reducedMotion ? "已遵循系统的减少动态效果设置。" : "仅调整封面墙流动，不影响音乐。"
            color: "#8b909a"; font.pixelSize: 11; wrapMode: Text.Wrap
        }
    }
}
