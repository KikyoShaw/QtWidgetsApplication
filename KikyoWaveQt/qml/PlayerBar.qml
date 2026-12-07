import QtQuick 2.12
import QtQuick.Window 2.12
import QtGraphicalEffects 1.12

Item {
    id: root
    property Item wallSource: null
    property bool popupOpen: false
    readonly property bool compact: width < 820
    readonly property var cover: waveBackend.currentCover
    readonly property bool hasCover: waveBackend.selectedId >= 0 && cover && cover.id !== undefined
    readonly property bool currentFavorite: {
        var ids = waveBackend.favoriteIds;
        for (var i = 0; i < ids.length; ++i)
            if (ids[i] === waveBackend.selectedId) return true;
        return false;
    }
    readonly property bool renderGlass: visible && waveWindow.visible && !waveWindow.minimized
        && waveWindow.visibility !== Window.Hidden && wallSource !== null
    readonly property string audioHint: "尚未接入音频，播放、进度与音量暂不可用"
    height: 112
    z: 15

    function closePopups() { popupOpen = false; }
    function dismissOutside(px, py) {
        var p = root.mapToItem(coverMenu, px, py);
        var b = root.mapToItem(listButton, px, py);
        if (!(p.x >= 0 && p.y >= 0 && p.x < coverMenu.width && p.y < coverMenu.height)
                && !(b.x >= 0 && b.y >= 0 && b.x < listButton.width && b.y < listButton.height)) popupOpen = false;
    }
    Keys.onEscapePressed: { root.popupOpen = false; event.accepted = true; }

    Rectangle { anchors.fill: parent; radius: 23; color: "#e415171c" }
    ShaderEffectSource {
        id: sampler
        sourceItem: root.renderGlass ? root.wallSource : null
        sourceRect: {
            // Read geometry explicitly so mapping is refreshed after a resize.
            var px = root.x, py = root.y;
            var w = root.width, h = root.height;
            if (!root.wallSource) return Qt.rect(0, 0, w, h);
            var sourceWidth = root.wallSource.width, sourceHeight = root.wallSource.height;
            var p = root.mapToItem(root.wallSource, 0, 0);
            return Qt.rect(p.x, p.y, w, h);
        }
        textureSize: Qt.size(Math.max(1, Math.ceil(root.width)), Math.max(1, Math.ceil(root.height)))
        hideSource: false
        live: root.renderGlass
        recursive: false
        visible: false
    }
    FastBlur {
        id: glass
        anchors.fill: parent
        source: sampler
        radius: 28
        transparentBorder: true
        cached: false
        visible: false
    }
    Rectangle { id: glassMask; anchors.fill: parent; radius: 23; color: "white"; visible: false }
    OpacityMask {
        anchors.fill: parent
        source: glass
        maskSource: glassMask
        cached: false
        visible: root.renderGlass
        opacity: 0.6
    }
    Rectangle {
        anchors.fill: parent
        radius: 23
        gradient: Gradient {
            GradientStop { position: 0; color: "#b32b2c31" }
            GradientStop { position: 1; color: "#dc171a20" }
        }
        border.width: 1
        border.color: "#25ffffff"
    }
    // The glass bar owns its hit area, so a click never selects a cover behind it.
    MouseArea { anchors.fill: parent; onClicked: root.closePopups() }

    RoundedImage {
        x: 19; y: 19
        width: 53; height: 53; radius: 11
        source: root.hasCover ? root.cover.source : ""
    }
    Item {
        id: trackText
        x: 87; y: 21
        width: root.compact ? 131 : Math.min(228, root.width * 0.23)
        height: 48
        Text {
            width: parent.width
            text: root.hasCover ? String(root.cover.title || "未命名封面") : "没有匹配的封面"
            color: "#eeedf0"; font.pixelSize: 14; font.bold: true
            elide: Text.ElideRight
        }
        Text {
            y: 25; width: parent.width
            text: root.hasCover ? String(root.cover.subtitle || "") : "试试其他关键词或返回发现"
            color: "#92949f"; font.pixelSize: 11
            elide: Text.ElideRight
        }
    }
    IconButton {
        x: trackText.x + trackText.width + 5; y: 26
        name: "heart"; iconSize: 20
        tooltip: root.currentFavorite ? "取消收藏当前封面" : "收藏当前封面"
        checked: root.currentFavorite; available: root.hasCover; tooltipAbove: true
        onClicked: waveBackend.toggleFavorite(waveBackend.selectedId)
    }

    Row {
        id: transport
        anchors.horizontalCenter: parent.horizontalCenter
        y: 17; spacing: 11
        IconButton {
            anchors.verticalCenter: parent.verticalCenter
            name: "skip-back"; iconSize: 20; tooltip: "上一张封面"; tooltipAbove: true
            available: waveBackend.visibleCovers.length > 1
            onClicked: waveBackend.stepSelection(-1)
        }
        IconButton {
            width: 44; height: 44
            name: "play"; iconSize: 23; color: "#f2f2ef"
            available: false; tooltip: root.audioHint; tooltipAbove: true
            Rectangle { anchors.fill: parent; radius: 22; color: "#14ffffff"; z: -1 }
        }
        IconButton {
            anchors.verticalCenter: parent.verticalCenter
            name: "skip-forward"; iconSize: 20; tooltip: "下一张封面"; tooltipAbove: true
            available: waveBackend.visibleCovers.length > 1
            onClicked: waveBackend.stepSelection(1)
        }
    }

    Row {
        anchors.right: parent.right; anchors.rightMargin: 17; y: 27
        spacing: 7
        IconButton { name: "volume"; iconSize: 19; available: false; tooltip: root.audioHint; tooltipAbove: true }
        Item {
            visible: !root.compact
            width: visible ? 45 : 0; height: 36
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 3; radius: 2; color: "#3a3d47" }
        }
        IconButton {
            id: listButton
            name: "list"; iconSize: 20; tooltip: "当前封面列表"; tooltipAbove: true
            checked: root.popupOpen
            onClicked: { root.popupOpen = !root.popupOpen; if (root.popupOpen) coverList.forceActiveFocus(); }
        }
    }

    Item {
        x: 88; y: 79; width: parent.width - 112; height: 23
        Rectangle { width: parent.width; height: 2; radius: 1; color: "#3c3f47"; opacity: 0.65 }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter; y: 9
            text: "封面漫游  ·  尚未接入音频"; font.pixelSize: 10; color: "#737783"
        }
        MouseArea {
            anchors.fill: parent; hoverEnabled: true
            onEntered: seekHint.restart()
            onExited: { seekHint.stop(); seekTooltip.visible = false; }
        }
        Timer { id: seekHint; interval: 650; onTriggered: seekTooltip.visible = true }
        Rectangle {
            id: seekTooltip
            visible: false; z: 100
            width: 266; height: 31; radius: 7
            anchors.horizontalCenter: parent.horizontalCenter; y: -38
            color: "#fa2a2c30"; border.width: 1; border.color: "#454950"
            Text { anchors.centerIn: parent; text: root.audioHint; color: "#dbdee3"; font.pixelSize: 11 }
        }
    }

    Rectangle {
        id: coverMenu
        anchors.right: parent.right
        y: -height - 14
        width: Math.min(344, root.width)
        height: Math.min(365, 67 + waveBackend.visibleCovers.length * 54)
        radius: 15; color: "#fa25272d"
        border.width: 1; border.color: "#42454e"
        visible: root.popupOpen
        z: 100
        MouseArea { anchors.fill: parent }
        Text { x: 19; y: 17; text: "当前封面"; color: "#e4e6e9"; font.pixelSize: 14; font.bold: true }
        Text { anchors.right: parent.right; anchors.rightMargin: 19; y: 19; text: waveBackend.visibleCovers.length + " 张"; color: "#8f95a0"; font.pixelSize: 11 }
        ListView {
            id: coverList
            x: 9; y: 48; width: parent.width - 18; height: parent.height - 58
            clip: true
            model: waveBackend.visibleCovers
            boundsBehavior: Flickable.StopAtBounds
            keyNavigationEnabled: true
            delegate: Rectangle {
                id: coverChoice
                property var coverData: modelData
                width: coverList.width; height: 54; radius: 9
                color: waveBackend.selectedId === modelData.id ? "#254d686b"
                     : coverHit.containsMouse || (ListView.isCurrentItem && coverList.activeFocus) ? "#14ffffff" : "transparent"
                RoundedImage { x: 7; y: 7; width: 40; height: 40; radius: 6; source: modelData.source }
                Text { x: 58; y: 9; width: parent.width - 96; text: modelData.title; color: "#e2e3e8"; font.pixelSize: 12; elide: Text.ElideRight }
                Text { x: 58; y: 29; width: parent.width - 96; text: modelData.subtitle; color: "#9096a1"; font.pixelSize: 10; elide: Text.ElideRight }
                WaveIcon { anchors.right: parent.right; anchors.rightMargin: 9; anchors.verticalCenter: parent.verticalCenter; size: 16; name: "check"; color: "#b0d8d1"; visible: waveBackend.selectedId === modelData.id }
                MouseArea {
                    id: coverHit
                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: { waveBackend.selectedId = modelData.id; root.popupOpen = false; }
                }
            }
            Keys.onPressed: {
                if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) && currentItem) {
                    waveBackend.selectedId = currentItem.coverData.id; root.popupOpen = false; event.accepted = true;
                } else if (event.key === Qt.Key_Escape) {
                    root.popupOpen = false; event.accepted = true;
                }
            }
        }
        Text {
            visible: waveBackend.visibleCovers.length === 0
            anchors.centerIn: parent
            text: "暂无匹配封面"; font.pixelSize: 12; color: "#9298a3"
        }
    }
}
