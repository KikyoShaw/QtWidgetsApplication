import QtQuick 2.12

Item {
    id: root
    property url source
    property real radius: 8
    property real imagePosition: 0.5
    // Rounded clipping is already performed by the shader on the normal path.

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: "#26282c"
        visible: image.status !== Image.Ready
        WaveIcon {
            anchors.centerIn: parent
            size: Math.min(24, parent.width / 3)
            color: "#6c7078"
            name: "grid"
        }
    }

    // Decode dimensions stay stable while a cover changes size in the wall.
    Image {
        id: image
        anchors.fill: parent
        source: root.source
        sourceSize: Qt.size(512, 512)
        fillMode: Image.Stretch
        asynchronous: true
        cache: true
        visible: false
    }

    ShaderEffect {
        id: rounded
        anchors.fill: parent
        visible: image.status === Image.Ready && status !== ShaderEffect.Error
        property variant source: image
        property vector2d panelSize: Qt.vector2d(Math.max(1, width), Math.max(1, height))
        property real cornerRadius: Math.max(0, Math.min(root.radius, Math.min(width, height) / 2))
        property real sourceRatio: image.implicitHeight > 0 ? image.implicitWidth / image.implicitHeight : 1
        property real position: Math.max(0, Math.min(1, root.imagePosition))
        fragmentShader: "
            varying highp vec2 qt_TexCoord0;
            uniform sampler2D source;
            uniform lowp float qt_Opacity;
            uniform highp vec2 panelSize;
            uniform highp float cornerRadius;
            uniform highp float sourceRatio;
            uniform highp float position;
            void main() {
                highp vec2 uv = qt_TexCoord0;
                highp float ratio = panelSize.x / panelSize.y;
                if (sourceRatio > ratio) {
                    uv.x = (uv.x - 0.5) * ratio / sourceRatio + 0.5;
                } else {
                    highp float crop = sourceRatio / ratio;
                    uv.y = uv.y * crop + (1.0 - crop) * position;
                }
                highp vec2 q = abs((qt_TexCoord0 - 0.5) * panelSize)
                    - panelSize * 0.5 + vec2(cornerRadius);
                highp float distance = length(max(q, vec2(0.0)))
                    + min(max(q.x, q.y), 0.0) - cornerRadius;
                lowp float mask = 1.0 - smoothstep(-0.8, 0.8, distance);
                gl_FragColor = texture2D(source, uv) * mask * qt_Opacity;
            }"
    }

    // A bounded image remains available if the GPU rejects the rounded shader.
    Image {
        anchors.fill: parent
        visible: rounded.status === ShaderEffect.Error
        clip: visible
        source: visible ? root.source : ""
        sourceSize: Qt.size(512, 512)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
    }
}
