import QtQuick 2.12

FocusScope {
    id: wall
    property var covers: []
    property int selectedId: -1
    property bool motionEnabled: true
    property bool motionAllowed: visible
    property bool reducedMotion: false
    property real speed: 1
    readonly property bool focused: focusSlot >= 0 && (focusWanted || focusMix > 0)
    signal coverSelected(int id)

    clip: true
    activeFocusOnTab: true
    Accessible.role: Accessible.Pane
    Accessible.name: "WAVE 封面墙"
    Accessible.description: "拖动平移，滚轮调整封面大小。方向键选择，回车聚焦，Escape 返回。"

    property real baseSize: 280
    readonly property real stride: baseSize + 12
    readonly property var coverage: waveBackend.viewBounds(Math.max(1, width), Math.max(1, height))
    readonly property real planeWidth: Math.max(width, coverage.width || width)
    readonly property real planeHeight: Math.max(height, coverage.height || height)
    readonly property real perspective: coverage.perspective || 1400
    readonly property real capacitySize: wheelActive && pendingCardSize >= 0
        ? Math.min(baseSize, pendingCardSize) : baseSize
    readonly property real capacityStride: capacitySize + 12
    readonly property int requiredPoolCount: covers && covers.length > 0
        ? Math.max(6, Math.ceil(Math.max(planeWidth / capacityStride + 4, focusSlot + 1,
            pendingFocus ? pendingFocus.slot + 1 : 0) / 2) * 2) : 0
    readonly property int requiredCopyCount: covers && covers.length > 0
        ? Math.ceil((planeHeight + capacityStride * 2) / (covers.length * capacityStride)) + 1 : 0
    property int poolCount: 0
    property int copyCount: 0
    readonly property bool autoActive: motionEnabled && motionAllowed && !reducedMotion
        && visible && covers && covers.length > 0

    // Pan is measured in row/column strides, retaining the centre phase on resize.
    property real panXUnits: 0
    property real panYUnits: 0
    property real dynamicX: 0
    property real dynamicY: 0
    property real smoothX: dynamicX
    property real smoothY: dynamicY
    Behavior on smoothX { NumberAnimation { duration: wall.reducedMotion ? 0 : 120; easing.type: Easing.OutCubic } }
    Behavior on smoothY { NumberAnimation { duration: wall.reducedMotion ? 0 : 120; easing.type: Easing.OutCubic } }

    property int focusSlot: -1
    property int focusRow: 0
    property int focusId: -1
    property var pendingFocus: null
    property bool focusWanted: false
    property real focusMix: focusWanted ? 1 : 0
    property real alignX: focusAlignX * focusMix
    property real alignY: focusAlignY * focusMix
    property real focusAlignX: 0
    property real focusAlignY: 0
    property bool sendingSelection: false
    Behavior on focusMix {
        NumberAnimation { duration: wall.reducedMotion ? 0 : 500; easing.type: Easing.InOutCubic }
    }

    property bool pointerDown: false
    property bool dragging: false
    property bool canceledPress: false
    property real pressX: 0
    property real pressY: 0
    property real lastX: 0
    property real lastY: 0
    property double lastMoveTime: 0
    property real velocityX: 0
    property real velocityY: 0
    property int pressSlot: -1
    property int pressRow: 0
    property int pressId: -1
    property int hoverSlot: -1
    property int hoverRow: 0
    property bool wheelActive: false
    property bool keyboardNavigation: false
    property bool ready: false
    property real pendingCardSize: -1
    property int previousPoolCount: 0

    // A single fixed-duration clock supplies elapsed time. Speed is integrated
    // in each column and never changes animation duration or normalized phase.
    property real clock: 0
    property real previousClock: 0
    property real hoverElapsed: 0
    NumberAnimation on clock {
        id: flowClock
        from: 0
        to: 1
        duration: 120000
        loops: Animation.Infinite
        running: wall.ready && wall.covers && wall.covers.length > 0
        paused: !wall.autoActive
    }
    onClockChanged: {
        var delta = clock - previousClock;
        previousClock = clock;
        if (delta < 0) delta += 1;
        // Stopping/restarting the clock or a delayed frame must not catch up.
        if (!ready || !autoActive || delta <= 0 || delta > 0.001) return;
        for (var i = 0; i < columns.count; ++i) {
            var column = columns.itemAt(i);
            if (column) column.advance(delta * 120);
        }
        hoverElapsed += delta * 120;
        if (hoverElapsed >= 0.1) {
            hoverElapsed = 0;
            if (hoverSlot < 0) refreshHover();
        }
    }

    property real inertiaProgress: 0
    property real inertiaLast: 0
    property real inertiaX: 0
    property real inertiaY: 0
    readonly property bool inertiaRunning: glide.running
    NumberAnimation {
        id: glide
        target: wall
        property: "inertiaProgress"
        from: 0
        to: 1
        duration: 180
        easing.type: Easing.OutCubic
        onFinished: { wall.refreshHover(); wall.armIdle(); }
    }
    onInertiaProgressChanged: {
        var amount = inertiaProgress - inertiaLast;
        inertiaLast = inertiaProgress;
        if (glide.running && amount > 0)
            applyPan(inertiaX * amount, inertiaY * amount, false);
    }

    function mod(value, count) { return ((value % count) + count) % count; }
    function wrap(value, extent) { return extent > 0 ? mod(value + extent / 2, extent) - extent / 2 : 0; }
    function clamp(value, minimum, maximum) { return Math.max(minimum, Math.min(maximum, value)); }
    function rankForSlot(slot) { return slot === 0 ? 0 : (slot % 2 ? (slot + 1) / 2 : -slot / 2); }

    function armIdle() {
        idle.stop();
        if (focusWanted && !pointerDown && !inertiaRunning && !wheelActive && visible && !waveWindow.minimized)
            idle.restart();
    }

    function clearHover() { hoverSlot = -1; hoverRow = 0; }

    function stopTransient() {
        idle.stop();
        wheelSettled.stop();
        zoomCommit.stop();
        pendingCardSize = -1;
        wheelActive = false;
        canceledPress = pointerDown;
        pointerDown = false;
        dragging = false;
        pressSlot = -1;
        pressId = -1;
        velocityX = 0;
        velocityY = 0;
        glide.stop();
        inertiaLast = inertiaProgress;
        clearHover();
    }

    function exitFocus() {
        stopTransient();
        pendingFocus = null;
        focusWanted = false;
        // Keep slot/row/id and the paused column until the blend reaches zero.
        if (focusMix <= 0) clearFocusIdentity();
    }

    function clearFocusIdentity() {
        focusSlot = -1;
        focusRow = 0;
        focusId = -1;
        focusAlignX = 0;
        focusAlignY = 0;
    }

    function hitAt(x, y) {
        // All columns share the scene transform; invert it once for this pointer sample.
        var point = scene.mapFromItem(wall, x, y);
        if (!isFinite(point.x) || !isFinite(point.y)) return null;
        var focal = focusSlot >= 0 ? columns.itemAt(focusSlot) : null;
        if (focal) {
            var focalTile = focal.tileAtLocal(point.x - focal.x, point.y - focal.y);
            if (focalTile && focalTile.coverData.id !== undefined)
                return { slot: focusSlot, row: focalTile.logicalRow, id: focalTile.coverData.id };
        }
        for (var i = 0; i < columns.count; ++i) {
            var column = columns.itemAt(i);
            if (!column || column === focal) continue;
            if (point.x < column.x || point.x >= column.x + column.width) continue;
            var tile = column.tileAtLocal(point.x - column.x, point.y - column.y);
            if (tile && tile.coverData.id !== undefined)
                return { slot: i, row: tile.logicalRow, id: tile.coverData.id };
        }
        return null;
    }

    function updateHover(x, y) {
        if (pointerDown || dragging || inertiaRunning) { clearHover(); return; }
        var hit = hitAt(x, y);
        hoverSlot = hit ? hit.slot : -1;
        hoverRow = hit ? hit.row : 0;
    }

    function refreshHover() {
        if (ready && pointer.containsMouse && !pointer.pressed && !pointerDown
                && !inertiaRunning && !wheelActive && visible)
            updateHover(pointer.mouseX, pointer.mouseY);
        else
            clearHover();
    }

    function focusTile(slot, row, id) {
        if (id < 0 || slot < 0 || slot >= columns.count) return;
        glide.stop();
        if (focusSlot === slot && covers && covers.length > 0
                && mod(focusRow, covers.length) === mod(row, covers.length) && focusId === id) {
            pendingFocus = null;
            focusWanted = true;
            sendingSelection = true;
            coverSelected(id);
            sendingSelection = false;
            armIdle();
            return;
        }
        // Finish the current expansion before assigning another logical tile;
        // changing row/slot at a nonzero mix would snap both columns' sizes.
        if (focusSlot >= 0 && focusMix > 0) {
            pendingFocus = { slot: slot, row: row, id: id };
            sendingSelection = true;
            coverSelected(id);
            sendingSelection = false;
            idle.stop();
            focusWanted = false;
            return;
        }
        var column = columns.itemAt(slot);
        if (!column) return;
        column.prepareFocus();
        focusSlot = slot;
        focusRow = row;
        focusId = id;
        focusAlignX = -column.centreX;
        focusAlignY = -(row + column.rowOffset) * stride;
        focusWanted = true;
        sendingSelection = true;
        coverSelected(id);
        sendingSelection = false;
        armIdle();
    }

    function applyPan(dx, dy, tilt) {
        panXUnits += dx / stride;
        panYUnits += dy / stride;
        if (tilt && !focused && motionEnabled && motionAllowed && !reducedMotion) {
            dynamicX = clamp(dynamicX + dy * 0.045, -14, 14);
            dynamicY = clamp(dynamicY - dx * 0.06, -30, 30);
        }
    }

    function beginPointer(x, y) {
        forceActiveFocus(Qt.MouseFocusReason);
        keyboardNavigation = false;
        idle.stop();
        glide.stop();
        canceledPress = false;
        pointerDown = true;
        dragging = false;
        pressX = lastX = x;
        pressY = lastY = y;
        lastMoveTime = Date.now();
        velocityX = velocityY = 0;
        var hit = hitAt(x, y);
        pressSlot = hit ? hit.slot : -1;
        pressRow = hit ? hit.row : 0;
        pressId = hit ? hit.id : -1;
    }

    function movePointer(x, y) {
        if (!pointerDown) { updateHover(x, y); return; }
        var dx = x - lastX, dy = y - lastY;
        var now = Date.now();
        var elapsed = Math.max(1, now - lastMoveTime);
        if (!dragging && Math.sqrt(Math.pow(x - pressX, 2) + Math.pow(y - pressY, 2)) >= 6) {
            dragging = true;
            clearHover();
            dx = x - pressX;
            dy = y - pressY;
        }
        if (dragging) {
            applyPan(dx, dy, true);
            velocityX = clamp(dx / elapsed, -2.5, 2.5);
            velocityY = clamp(dy / elapsed, -2.5, 2.5);
        }
        lastX = x;
        lastY = y;
        lastMoveTime = now;
    }

    function endPointer(x, y) {
        if (!pointerDown || canceledPress) return;
        var wasDragging = dragging;
        pointerDown = false;
        dragging = false;
        if (wasDragging && motionEnabled && motionAllowed && !reducedMotion
                && Date.now() - lastMoveTime < 100
                && Math.abs(velocityX) + Math.abs(velocityY) > 0.05) {
            inertiaX = velocityX * 70;
            inertiaY = velocityY * 70;
            inertiaLast = 0;
            inertiaProgress = 0;
            glide.restart();
        } else if (!wasDragging && pressId >= 0) {
            var hit = hitAt(x, y);
            if (hit && hit.slot === pressSlot && hit.row === pressRow && hit.id === pressId)
                focusTile(pressSlot, pressRow, pressId);
        }
        pressSlot = -1;
        pressId = -1;
        armIdle();
        updateHover(x, y);
    }

    function syncZoomCapacity() {
        if (!ready) return;
        // A wheel burst can reverse across a threshold repeatedly. Keep the
        // existing delegates until the last input has settled, then release
        // only the unused tail. The pending target is covered before commit.
        var retain = wheelActive && requiredPoolCount > 0;
        var nextCopies = retain ? Math.max(copyCount, requiredCopyCount) : requiredCopyCount;
        var nextPool = retain ? Math.max(poolCount, requiredPoolCount) : requiredPoolCount;
        if (copyCount !== nextCopies) copyCount = nextCopies;
        if (poolCount !== nextPool) poolCount = nextPool;
    }

    function syncColumnPool() {
        if (!ready) return;
        // Keep the model object stable: integer Repeater model replacement
        // regenerates all delegates in Qt 5, including their images and shaders.
        if (columnModel.count < poolCount) {
            for (var slot = columnModel.count; slot < poolCount; ++slot)
                columnModel.append({ slotIndex: slot });
        } else if (columnModel.count > poolCount) {
            columnModel.remove(poolCount, columnModel.count - poolCount);
        }
    }

    function resizeCards(delta) {
        if (!isFinite(delta)) return;
        // Input is active immediately, even at a size boundary. Commit geometry
        // once per short frame batch instead of once per wheel event.
        idle.stop();
        glide.stop();
        wheelActive = true;
        wheelSettled.restart();
        clearHover();
        var current = pendingCardSize >= 0 ? pendingCardSize : baseSize;
        var next = clamp(current + delta, 120, 360);
        if (next === current) return;
        pendingCardSize = next;
        if (!zoomCommit.running) zoomCommit.start();
    }

    function flushCardSize() {
        zoomCommit.stop();
        var size = pendingCardSize;
        pendingCardSize = -1;
        if (size < 0 || size === baseSize) return;
        if (pointerDown) {
            // A layout update must not release an active mouse press or arm idle.
            pressX = lastX = pointer.mouseX;
            pressY = lastY = pointer.mouseY;
            pressSlot = -1;
            pressId = -1;
            velocityX = velocityY = 0;
        }
        var oldStride = stride;
        var oldFocusX = focusSlot >= 0
            ? wrap((rankForSlot(focusSlot) + panXUnits) * oldStride, poolCount * oldStride) : 0;
        var oldAlignX = focusAlignX;
        var oldAlignY = focusAlignY;
        baseSize = size;
        if (focusSlot >= 0) {
            var newFocusX = wrap((rankForSlot(focusSlot) + panXUnits) * stride, poolCount * stride);
            focusAlignX = (oldFocusX + oldAlignX) * stride / oldStride - newFocusX;
            focusAlignY = oldAlignY * stride / oldStride;
        }
    }

    function chooseFromKeyboard(direction) {
        if (!covers || !covers.length) return;
        var current = -1;
        for (var i = 0; i < covers.length; ++i)
            if (covers[i].id === selectedId) { current = i; break; }
        var next = current < 0 ? (direction < 0 ? covers.length - 1 : 0)
                               : mod(current + direction, covers.length);
        exitFocus();
        coverSelected(covers[next].id);
        keyboardNavigation = true;
    }

    function focusKeyboardSelection() {
        if (!covers || !covers.length) return;
        var id = selectedId;
        if (id < 0) id = covers[0].id;
        var best = null;
        var bestSlot = -1;
        var distance = Number.MAX_VALUE;
        for (var i = 0; i < columns.count; ++i) {
            var column = columns.itemAt(i);
            if (!column) continue;
            var tile = column.nearestTile(id);
            if (!tile) continue;
            var d = Math.abs(column.centreX) + column.distanceToTile(tile);
            if (d < distance) { best = tile; bestSlot = i; distance = d; }
        }
        if (best) focusTile(bestSlot, best.logicalRow, id);
    }

    onFocusMixChanged: {
        if (!focusWanted && focusMix <= 0) {
            var next = pendingFocus;
            clearFocusIdentity();
            if (next) focusTile(next.slot, next.row, next.id);
            pendingFocus = null;
        }
        if (ready) refreshHover();
    }
    onSelectedIdChanged: {
        if (ready && !sendingSelection && selectedId !== focusId
                && (!pendingFocus || selectedId !== pendingFocus.id)) exitFocus();
    }
    onCoversChanged: {
        if (!ready) return;
        exitFocus();
        for (var i = 0; i < columns.count; ++i) {
            var column = columns.itemAt(i);
            if (column) column.resetSources();
        }
    }
    onMotionEnabledChanged: if (ready) { stopTransient(); refreshHover(); armIdle(); }
    onMotionAllowedChanged: if (ready) { stopTransient(); refreshHover(); armIdle(); }
    onReducedMotionChanged: if (ready) { stopTransient(); refreshHover(); armIdle(); }
    onVisibleChanged: if (ready) { stopTransient(); refreshHover(); if (visible) armIdle(); }
    onWidthChanged: if (ready) { stopTransient(); refreshHover(); armIdle(); }
    onHeightChanged: if (ready) { stopTransient(); refreshHover(); armIdle(); }
    onRequiredPoolCountChanged: syncZoomCapacity()
    onRequiredCopyCountChanged: syncZoomCapacity()
    onWheelActiveChanged: syncZoomCapacity()

    // All geometry and hit testing use the retained ring capacity, not the
    // transient required size, so preallocated columns cannot change the seam.
    onPoolCountChanged: {
        if (ready && previousPoolCount > 0 && poolCount > 0) {
            var rank = focusSlot >= 0 ? rankForSlot(focusSlot) : 0;
            var oldCentre = wrap(rank + panXUnits, previousPoolCount);
            // Remove completed old rings before adopting a different ring capacity.
            panXUnits = oldCentre - rank;
            if (focusSlot >= 0) {
                var newCentre = wrap(rank + panXUnits, poolCount);
                focusAlignX += (oldCentre - newCentre) * stride;
            }
        }
        previousPoolCount = poolCount;
        syncColumnPool();
        if (ready && focusSlot >= poolCount) exitFocus();
    }
    Component.onCompleted: { ready = true; previousClock = clock; syncZoomCapacity(); }
    Component.onDestruction: { idle.stop(); wheelSettled.stop(); zoomCommit.stop(); glide.stop(); flowClock.stop(); }

    Keys.onPressed: {
        if (event.key === Qt.Key_Escape) {
            exitFocus(); event.accepted = true;
        } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Down) {
            chooseFromKeyboard(1); event.accepted = true;
        } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Up) {
            chooseFromKeyboard(-1); event.accepted = true;
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            focusKeyboardSelection(); event.accepted = true;
        }
    }
    onActiveFocusChanged: if (activeFocus) keyboardNavigation = true

    Timer {
        id: idle
        interval: 5000
        repeat: false
        onTriggered: if (!wall.pointerDown && !wall.inertiaRunning && !wall.wheelActive) wall.exitFocus()
    }
    Timer {
        id: zoomCommit
        interval: 16
        repeat: false
        onTriggered: wall.flushCardSize()
    }
    Timer {
        id: wheelSettled
        interval: 170
        repeat: false
        onTriggered: { wall.flushCardSize(); wall.wheelActive = false; wall.refreshHover(); wall.armIdle(); }
    }

    ListModel { id: columnModel }

    Item {
        id: scene
        width: wall.planeWidth
        height: wall.planeHeight
        x: (wall.width - width) / 2
        y: (wall.height - height) / 2
        transform: Matrix4x4 {
            matrix: waveBackend.viewMatrix(scene.width, scene.height,
                (wall.reducedMotion ? 0 : 2 + wall.smoothX) * (1 - wall.focusMix),
                (wall.reducedMotion ? 0 : -2 + wall.smoothY) * (1 - wall.focusMix),
                (wall.reducedMotion ? 0 : wall.smoothX / 14 * wall.smoothY / 30 * 3) * (1 - wall.focusMix),
                1 + 0.035 * (1 - wall.focusMix), wall.perspective)
        }
        readonly property var wallOwner: wall
        Repeater {
            id: columns
            model: columnModel
            delegate: CoverColumn { wall: scene.wallOwner; slot: slotIndex }
        }
    }

    // Native gradients keep the ambient vignette cheap and shader-independent.
    Rectangle {
        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
        height: Math.min(160, wall.height * 0.22)
        gradient: Gradient {
            GradientStop { position: 0; color: "#b80c0b0b" }
            GradientStop { position: 1; color: "#000c0b0b" }
        }
    }
    Rectangle {
        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
        height: Math.min(220, wall.height * 0.3)
        gradient: Gradient {
            GradientStop { position: 0; color: "#000c0b0b" }
            GradientStop { position: 1; color: "#ed0c0b0b" }
        }
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        enabled: wall.covers && wall.covers.length > 0
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        preventStealing: true
        cursorShape: wall.dragging ? Qt.ClosedHandCursor
            : wall.hoverSlot >= 0 ? Qt.PointingHandCursor : Qt.OpenHandCursor
        onPressed: wall.beginPointer(mouse.x, mouse.y)
        onPositionChanged: wall.movePointer(mouse.x, mouse.y)
        onReleased: wall.endPointer(mouse.x, mouse.y)
        onCanceled: { wall.stopTransient(); wall.armIdle(); }
        onExited: wall.clearHover()
        onWheel: {
            var delta = wheel.pixelDelta.y !== 0 ? wheel.pixelDelta.y * 0.12 : wheel.angleDelta.y / 120 * 16;
            wall.resizeCards(delta);
            wheel.accepted = true;
        }
    }

    Rectangle {
        anchors.centerIn: parent
        width: Math.min(360, wall.width - 48)
        height: 106
        radius: 18
        visible: !wall.covers || wall.covers.length === 0
        color: "#b0141418"
        border.color: "#20ffffff"
        Column {
            anchors.centerIn: parent
            spacing: 9
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: "暂时没有匹配的封面"; color: "#e4ded8"; font.pixelSize: 17 }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: "换个关键词，或回到发现继续浏览"; color: "#969399"; font.pixelSize: 12 }
        }
    }

    // One stable keyboard target exposes sources without another animated wall.
    Rectangle {
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 18
        width: Math.min(420, wall.width - 80)
        height: 44
        radius: 22
        visible: wall.activeFocus && wall.keyboardNavigation && wall.covers && wall.covers.length > 0
        color: "#e51b191a"
        border.color: "#6be0d6c9"
        Text {
            anchors.centerIn: parent
            width: parent.width - 32
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: {
                var title = "";
                for (var i = 0; i < wall.covers.length; ++i)
                    if (wall.covers[i].id === wall.selectedId) { title = wall.covers[i].title; break; }
                return title.length ? title + "   ·   方向键切换 / 回车聚焦" : "方向键选择封面 / 回车聚焦";
            }
            color: "#e9e1d9"
            font.pixelSize: 12
        }
    }
}
