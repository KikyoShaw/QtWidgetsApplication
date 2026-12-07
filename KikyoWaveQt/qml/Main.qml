import QtQuick 2.12
import QtQuick.Window 2.12

Rectangle {
    id: root
    width: 1440
    height: 936
    color: "#15161a"
    clip: true
    focus: true
    readonly property bool surfaceVisible: visible && waveWindow.visible
        && waveWindow.visibility !== Window.Minimized && waveWindow.visibility !== Window.Hidden

    gradient: Gradient {
        GradientStop {
            position: 0
            color: "#080809"
        }
        GradientStop {
            position: 0.54
            color: waveBackend.scene === "midnight" ? "#17202d" : waveBackend.scene === "forest" ? "#1b2823" : "#292421"
        }
        GradientStop {
            position: 1
            color: waveBackend.scene === "midnight" ? "#29344b" : waveBackend.scene === "forest" ? "#30473e" : "#59443e"
        }
    }

    TopBar {
        id: topBar
        width: parent.width
        anchors.top: parent.top
    }

    Item {
        id: wallViewport
        anchors { top: topBar.bottom; left: parent.left; right: parent.right; bottom: parent.bottom }
        clip: true
        CoverWall {
            id: coverWall
            anchors.fill: parent
            covers: waveBackend.visibleCovers
            selectedId: waveBackend.selectedId
            motionEnabled: waveBackend.motionEnabled
            motionAllowed: root.surfaceVisible && !waveWindow.minimized && visible
            reducedMotion: waveWindow.reducedMotion
            speed: waveBackend.speed
            onCoverSelected: waveBackend.selectedId = id
        }
    }

    Rectangle {
        x: 22; y: topBar.height + (root.height - topBar.height - height) / 2
        width: 62; height: 130; radius: 31
        color: "#d51b1d22"
        border.width: 1; border.color: "#1affffff"
        z: 9
        Column {
            x: 7; y: 7; spacing: 3
            Repeater {
                model: ["发现", "收藏"]
                delegate: Rectangle {
                    id: navigation
                    width: 48; height: 56; radius: 24
                    property bool chosen: waveBackend.favoritesOnly === (index === 1)
                    color: chosen ? "#293e4447" : navHit.containsMouse ? "#13ffffff" : "transparent"
                    border.width: activeFocus ? 1 : 0; border.color: "#8caeaf"
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData
                    Accessible.onPressAction: navigation.choose()
                    function choose() { coverWall.exitFocus(); waveBackend.favoritesOnly = index === 1; }
                    WaveIcon { anchors.centerIn: parent; size: 22; name: index === 0 ? "grid" : "heart"; color: navigation.chosen ? "#d4e5e1" : "#8f939e" }
                    MouseArea {
                        id: navHit
                        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: { navigation.forceActiveFocus(); navigation.choose(); }
                    }
                    Keys.onPressed: {
                        if (!event.isAutoRepeat && (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)) {
                            navigation.choose(); event.accepted = true;
                        }
                    }
                }
            }
        }
    }

    IconButton {
        x: 22; y: topBar.height + 18
        z: 9
        name: "arrow-left"; tooltip: "返回封面墙 · Esc"
        visible: coverWall.focused
        onClicked: coverWall.exitFocus()
    }

    Text {
        anchors.right: parent.right; anchors.rightMargin: 31
        y: topBar.height + 24
        z: 8
        text: coverWall.focused ? "聚焦封面  /  Esc 返回"
             : waveWindow.reducedMotion ? "静态漫游  /  系统减少动态效果"
             : !waveBackend.motionEnabled ? "流动已暂停  /  点击封面探索" : "随心漫游  /  点击封面探索"
        color: "#8d8c91"
        font.pixelSize: 11
        visible: waveBackend.visibleCovers.length > 0
    }

    Item {
        anchors.centerIn: wallViewport
        width: 330; height: 156
        visible: waveBackend.visibleCovers.length === 0
        z: 9
        WaveIcon { anchors.horizontalCenter: parent.horizontalCenter; size: 31; name: waveBackend.favoritesOnly ? "heart" : "search"; color: "#92949e" }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter; y: 50
            text: waveBackend.query.length > 0 ? "没有找到这个氛围" : waveBackend.favoritesOnly ? "收藏你喜欢的封面" : "暂时没有封面"
            color: "#e0dedd"; font.pixelSize: 18
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter; y: 80
            text: waveBackend.favoritesOnly ? "点亮播放器中的爱心，在这里相遇。" : "换个关键词，继续寻找喜欢的音乐。"
            color: "#919099"; font.pixelSize: 12
        }
        Rectangle {
            id: resetButton
            anchors.horizontalCenter: parent.horizontalCenter; y: 116
            width: 112; height: 34; radius: 17
            color: resetHit.containsMouse ? "#465052" : "#333b3e"
            border.width: activeFocus ? 1 : 0; border.color: "#91b0ac"
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: "返回全部封面"
            Accessible.onPressAction: waveBackend.clearFilter()
            Text { anchors.centerIn: parent; text: "返回全部封面"; color: "#d1dfdb"; font.pixelSize: 12 }
            MouseArea { id: resetHit; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: waveBackend.clearFilter() }
            Keys.onPressed: {
                if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    waveBackend.clearFilter(); event.accepted = true;
                }
            }
        }
    }

    PlayerBar {
        id: playerBar
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.height < 720 ? 21 : 31
        width: Math.min(root.width - 60, root.width * 0.70)
        wallSource: coverWall
    }

    // Reject the press after closing popups: the same click still reaches the wall.
    MouseArea {
        anchors.fill: parent
        z: 1000
        enabled: topBar.popupOpen || playerBar.popupOpen
        onPressed: {
            mouse.accepted = false;
            var top = root.mapToItem(topBar, mouse.x, mouse.y);
            var player = root.mapToItem(playerBar, mouse.x, mouse.y);
            topBar.dismissOutside(top.x, top.y);
            playerBar.dismissOutside(player.x, player.y);
        }
    }

    Repeater {
        model: [1, 2, 4, 8, 5, 6, 9, 10]
        delegate: MouseArea {
            readonly property bool leftEdge: (modelData & 1) !== 0
            readonly property bool rightEdge: (modelData & 2) !== 0
            readonly property bool topEdge: (modelData & 4) !== 0
            readonly property bool bottomEdge: (modelData & 8) !== 0
            readonly property bool corner: (leftEdge || rightEdge) && (topEdge || bottomEdge)
            width: leftEdge || rightEdge ? 6 : root.width - 12
            height: topEdge || bottomEdge ? 6 : root.height - 12
            x: leftEdge ? 0 : rightEdge ? root.width - width : 6
            y: topEdge ? 0 : bottomEdge ? root.height - height : 6
            z: 2000
            enabled: !waveWindow.maximized
            cursorShape: corner ? ((leftEdge && topEdge) || (rightEdge && bottomEdge) ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor)
                                : leftEdge || rightEdge ? Qt.SizeHorCursor : Qt.SizeVerCursor
            onPressed: waveWindow.beginResize(modelData)
            onPositionChanged: if (pressed) waveWindow.updateResize()
            onReleased: waveWindow.endResize()
            onCanceled: waveWindow.endResize()
        }
    }

    Keys.onEscapePressed: {
        topBar.closePopups();
        playerBar.closePopups();
        coverWall.exitFocus();
        event.accepted = true;
    }
}
