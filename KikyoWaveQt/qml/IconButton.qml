import QtQuick 2.12
import QtQuick.Window 2.12

Item {
    id: root
    property string name: "grid"
    property string tooltip: ""
    property real iconSize: 20
    property color color: "#d8dadd"
    property bool checked: false
    // Keep the hover target active for unavailable actions and explain why.
    property bool available: true
    property bool tooltipAbove: false
    property bool danger: false
    property bool tooltipShown: false
    signal clicked()
    implicitWidth: 36
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight
    activeFocusOnTab: available
    Accessible.role: Accessible.Button
    Accessible.name: tooltip
    Accessible.onPressAction: if (root.available) root.clicked()

    Rectangle {
        anchors.fill: parent
        radius: Math.min(10, height / 2)
        color: root.danger && hit.containsMouse ? "#bd4455"
             : root.checked ? "#33444b50"
             : hit.containsMouse && root.available ? "#18ffffff" : "transparent"
        border.width: root.activeFocus ? 1 : 0
        border.color: "#aebfc9"
    }
    WaveIcon {
        anchors.centerIn: parent
        name: root.name
        size: root.iconSize
        color: root.checked ? "#aee3e1" : root.color
        opacity: root.available ? 1 : 0.35
    }
    MouseArea {
        id: hit
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: root.available ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: {
            if (root.available) {
                root.forceActiveFocus(Qt.MouseFocusReason);
                root.clicked();
            }
        }
        onEntered: tooltipDelay.restart()
        onExited: { tooltipDelay.stop(); root.tooltipShown = false; }
        onPressed: root.tooltipShown = false
    }
    Keys.onPressed: {
        if (root.available && !event.isAutoRepeat &&
                (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)) {
            root.clicked();
            event.accepted = true;
        }
    }
    Timer {
        id: tooltipDelay
        interval: 650
        onTriggered: root.tooltipShown = hit.containsMouse
    }
    Rectangle {
        z: 1000
        visible: root.tooltipShown && root.tooltip.length > 0
        width: Math.min(246, tip.implicitWidth + 22)
        height: tip.implicitHeight + 16
        x: Math.max(8 - root.mapToItem(null, 0, 0).x,
                    Math.min((root.width - width) / 2,
                        (root.Window.window ? root.Window.window.width : 1440) -
                        root.mapToItem(null, 0, 0).x - width - 8))
        y: root.tooltipAbove ? -height - 9 : root.height + 9
        color: "#f02a2c30"
        radius: 7
        border.width: 1
        border.color: "#35434a50"
        Text {
            id: tip
            anchors.centerIn: parent
            width: Math.min(224, implicitWidth)
            text: root.tooltip
            color: "#e6e8eb"
            font.pixelSize: 12
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
