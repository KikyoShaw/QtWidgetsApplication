import QtQuick 2.12

Item {
    id: card
    property var coverData: ({})
    property bool selected: false
    property bool hovered: false
    property bool expanded: false
    signal activated()

    Accessible.role: Accessible.Button
    Accessible.name: (coverData.title || "封面") + (selected ? "，已选择" : "")
    Accessible.description: "选择并聚焦封面；这是视觉音乐墙，无音频播放"
    Accessible.onPressAction: card.activated()

    RoundedImage {
        anchors.fill: parent
        source: card.coverData.source || ""
        radius: 8
    }

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: "transparent"
        border.width: card.selected ? 2 : 1
        border.color: card.selected ? "#e6ddd3" : card.hovered ? "#a0ffffff" : "#16ffffff"
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: Math.min(parent.height, 100)
        radius: 8
        visible: card.hovered || card.expanded
        gradient: Gradient {
            GradientStop { position: 0; color: "#00000000" }
            GradientStop { position: 0.55; color: "#9009090a" }
            GradientStop { position: 1; color: "#ec09090a" }
        }
        Text {
            id: title
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: subtitle.top
            anchors.leftMargin: 13
            anchors.rightMargin: 13
            anchors.bottomMargin: 4
            text: card.coverData.title || ""
            color: "#f5f0eb"
            font.pixelSize: card.expanded ? 17 : 14
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
        Text {
            id: subtitle
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 13
            text: card.coverData.subtitle || ""
            color: "#bfc0c4"
            font.pixelSize: 11
            elide: Text.ElideRight
        }
    }

    Rectangle {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 10
        width: 24
        height: 24
        radius: 12
        visible: card.selected
        color: "#d8e5ddd4"
        WaveIcon {
            anchors.centerIn: parent
            name: "check"
            size: 15
            color: "#29221e"
        }
    }
}
