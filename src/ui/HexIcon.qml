import QtQuick 2.15

/* ============================================================================
   HexIcon.qml —— 效果图里的“六边形发光图标”
   ----------------------------------------------------------------------------
   外圈六边形：半透明填充 + 亮边；内部再放一个 GlyphIcon 线性图标。
   ========================================================================== */
Item {
    id: hex

    property string kind: "bolt"
    property color color: Theme.accent
    property real boxSize: 40

    implicitWidth: boxSize
    implicitHeight: boxSize

    Canvas {
        id: frame
        anchors.fill: parent

        property color c: hex.color

        onPaint: {
            var ctx = getContext("2d");
            ctx.setTransform(1, 0, 0, 1, 0, 0);
            ctx.clearRect(0, 0, width, height);

            var cx = width / 2, cy = height / 2;
            var r = Math.min(width, height) / 2 - 1.5;

            // 尖顶六边形：角度从 -90° 开始，每 60° 一个顶点
            var pts = [];
            for (var i = 0; i < 6; ++i) {
                var a = (-90 + i * 60) * Math.PI / 180;
                pts.push({ x: cx + r * Math.cos(a), y: cy + r * Math.sin(a) });
            }

            function path() {
                ctx.beginPath();
                ctx.moveTo(pts[0].x, pts[0].y);
                for (var k = 1; k < 6; ++k) ctx.lineTo(pts[k].x, pts[k].y);
                ctx.closePath();
            }

            // 填充：中心偏亮的径向渐变
            var g = ctx.createRadialGradient(cx, cy, 0, cx, cy, r);
            g.addColorStop(0, "rgba(53,200,255,0.22)");
            g.addColorStop(1, "rgba(53,200,255,0.05)");
            path();
            ctx.fillStyle = g;
            ctx.fill();

            // 描边
            path();
            ctx.strokeStyle = c;
            ctx.globalAlpha = 0.85;
            ctx.lineWidth = 1.2;
            ctx.stroke();
            ctx.globalAlpha = 1.0;
        }

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }

    GlyphIcon {
        anchors.centerIn: parent
        width: Math.round(hex.boxSize * 0.48)
        height: width
        kind: hex.kind
        color: hex.color
        lineWidth: 1.6
    }
}
