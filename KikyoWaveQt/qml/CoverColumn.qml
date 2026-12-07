import QtQuick 2.12

Item {
    id: column
    property var wall
    property int slot: 0
    readonly property int rank: slot === 0 ? 0 : (slot % 2 ? (slot + 1) / 2 : -slot / 2)
    readonly property bool focusColumn: wall.focusSlot === slot
    readonly property real direction: Math.abs(rank) % 2 ? -1 : 1
    readonly property real rate: direction * (0.105 + wall.mod(rank, 3) * 0.018)
    property real effectiveTime: 0
    property int focusOriginTurns: 0
    readonly property int sourceCount: wall.covers ? wall.covers.length : 0
    readonly property real basePeriod: Math.max(1, sourceCount) * wall.stride
    readonly property real flowRows: effectiveTime * rate
    readonly property real stagger: wall.mod(rank, 3) * 0.31
    readonly property real rawOrigin: wall.planeHeight / 2 - wall.baseSize / 2
        + (flowRows + wall.panYUnits + stagger) * wall.stride
    readonly property real baseOrigin: -wall.mod(-rawOrigin, basePeriod)
    readonly property real rowOffset: (baseOrigin - wall.planeHeight / 2 + wall.baseSize / 2) / wall.stride
    readonly property real centreX: wall.wrap((rank + wall.panXUnits) * wall.stride,
                                             wall.poolCount * wall.stride)
    readonly property real focusCentreX: wall.focusSlot >= 0
        ? wall.wrap((wall.rankForSlot(wall.focusSlot) + wall.panXUnits) * wall.stride,
                    wall.poolCount * wall.stride) : 0
    readonly property real extra: wall.baseSize * 0.8 * wall.focusMix
    readonly property real rowExtra: focusColumn ? extra : 0
    readonly property int expandedRow: sourceCount > 0 ? wall.mod(wall.focusRow, sourceCount) : -1
    readonly property real periodHeight: basePeriod + rowExtra
    readonly property real spread: focusColumn ? 0
        : (centreX < focusCentreX ? -extra / 2 : extra / 2)
    // A complete spare period covers the track's full wrap interval. Node identities
    // depend on the source and viewport, never on elapsed scrolling time.
    readonly property int copyCount: sourceCount > 0
        ? Math.ceil((wall.planeHeight + wall.stride * 2) / basePeriod) + 1 : 0
    readonly property int tileCount: sourceCount * copyCount
    property bool ready: false

    ListModel { id: tileModel }

    function syncTiles() {
        if (!ready) return;
        if (tileModel.count < tileCount) {
            for (var row = tileModel.count; row < tileCount; ++row)
                tileModel.append({ rowIndex: row });
        } else if (tileModel.count > tileCount) {
            tileModel.remove(tileCount, tileModel.count - tileCount);
        }
    }
    onTileCountChanged: syncTiles()
    Component.onCompleted: { ready = true; syncTiles(); }

    x: wall.planeWidth / 2 + centreX + wall.alignX + (wall.focusSlot >= 0 ? spread : 0) - width / 2
    width: wall.baseSize + (focusColumn ? extra : 0)
    height: wall.planeHeight
    z: focusColumn ? 1 : 0

    function advance(seconds) {
        if (wall.autoActive && !(focusColumn && (wall.focusWanted || wall.focusMix > 0))
                && !(wall.hoverSlot === slot && !wall.dragging)
                && !(wall.pointerDown && wall.pressSlot === slot && !wall.dragging))
            effectiveTime += seconds * wall.speed;
    }

    function resetSources() {
        effectiveTime = 0;
    }

    function prepareFocus() {
        // Preserve the old periodic representative throughout the height morph.
        // Re-folding rawOrigin with a changing period would displace the focal card.
        focusOriginTurns = Math.round((rawOrigin - baseOrigin) / basePeriod);
    }

    function rowTop(row) {
        return row * wall.stride + (focusColumn && row > expandedRow ? rowExtra : 0);
    }

    function rowHeight(row) {
        return wall.baseSize + (focusColumn && row === expandedRow ? rowExtra : 0);
    }

    function tileAtLocal(localX, localY) {
        if (sourceCount <= 0 || localX < 0 || localX >= width) return null;
        var y = localY - track.y;
        var cycle = Math.floor(y / periodHeight);
        if (cycle < 0 || cycle >= copyCount) return null;
        var within = y - cycle * periodHeight;
        var low = 0, high = sourceCount - 1;
        while (low <= high) {
            var row = Math.floor((low + high) / 2);
            var top = rowTop(row);
            var height = rowHeight(row);
            if (within < top) high = row - 1;
            else if (within >= top + height) low = row + 1;
            else return tiles.itemAt(cycle * sourceCount + row);
        }
        // Includes internal gaps and the final 12px gap of each repeated period.
        return null;
    }

    function distanceToTile(tile) {
        return tile ? Math.abs(track.y + tile.y + tile.height / 2 - wall.planeHeight / 2)
                    : Number.MAX_VALUE;
    }

    function nearestTile(id) {
        if (sourceCount <= 0) return null;
        var row = -1;
        for (var sourceIndex = 0; sourceIndex < sourceCount; ++sourceIndex) {
            if (wall.covers[sourceIndex].id === id) {
                row = wall.mod(sourceIndex - rank * 3, sourceCount);
                break;
            }
        }
        if (row < 0) return null;
        var localCentre = rowTop(row) + rowHeight(row) / 2;
        var cycle = Math.round((wall.planeHeight / 2 - track.y - localCentre) / periodHeight);
        cycle = wall.clamp(cycle, 0, copyCount - 1);
        return tiles.itemAt(cycle * sourceCount + row);
    }

    Item {
        id: track
        width: column.width
        height: column.copyCount * column.periodHeight
        readonly property real focusCorrection: column.focusColumn
            ? column.focusOriginTurns * column.basePeriod
                + column.rowExtra * (Math.floor(wall.focusRow / Math.max(1, column.sourceCount)) + 0.5)
            : 0
        // Automatic motion updates this one coordinate, not each card's geometry.
        y: -wall.mod(-(column.rawOrigin + wall.alignY - focusCorrection), column.periodHeight)

        Repeater {
            id: tiles
            model: tileModel
            delegate: CoverCard {
                readonly property int logicalRow: rowIndex
                readonly property int sourceRow: column.sourceCount > 0 ? rowIndex % column.sourceCount : 0
                readonly property int cycle: column.sourceCount > 0 ? Math.floor(rowIndex / column.sourceCount) : 0
                readonly property bool focusTile: column.focusColumn && sourceRow === column.expandedRow
                coverData: column.sourceCount > 0
                    ? wall.covers[wall.mod(sourceRow + column.rank * 3, column.sourceCount)] : ({})
                width: column.width
                height: column.rowHeight(sourceRow)
                y: cycle * column.periodHeight + column.rowTop(sourceRow)
                selected: coverData.id !== undefined && coverData.id === wall.selectedId
                hovered: wall.hoverSlot === column.slot && wall.hoverRow === logicalRow
                    && !wall.dragging && !wall.pointerDown
                expanded: focusTile && wall.focusMix > 0
                onActivated: wall.focusTile(column.slot, logicalRow, coverData.id)
            }
        }
    }
}
