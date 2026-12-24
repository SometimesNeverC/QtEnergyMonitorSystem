import QtQuick 2.15

/* ============================================================================
   TechBackground.qml —— 大屏底色
   ----------------------------------------------------------------------------
   深蓝渐变 + 顶部中央径向光晕 + 细网格 + 底部暗角，全部用 Canvas 一次画完，
   只在尺寸变化时重绘，不占 GPU（仪表盘底下还有图表要跑）。
   ========================================================================== */
Item {
    id: root

    Canvas {
        id: cv
        anchors.fill: parent

        onPaint: {
            var ctx = getContext("2d");
            ctx.setTransform(1, 0, 0, 1, 0, 0);
            ctx.clearRect(0, 0, width, height);

            /* 1) 基础竖向渐变 */
            var g = ctx.createLinearGradient(0, 0, 0, height);
            g.addColorStop(0.00, "#0A2247");
            g.addColorStop(0.45, "#04122A");
            g.addColorStop(1.00, "#02091A");
            ctx.fillStyle = g;
            ctx.fillRect(0, 0, width, height);

            /* 2) 顶部中央的蓝色光晕 */
            var rg = ctx.createRadialGradient(width * 0.5, -height * 0.10, 0,
                                              width * 0.5, -height * 0.10, height * 1.05);
            rg.addColorStop(0.0, "rgba(46,124,224,0.55)");
            rg.addColorStop(0.5, "rgba(30,86,170,0.18)");
            rg.addColorStop(1.0, "rgba(10,30,70,0.00)");
            ctx.fillStyle = rg;
            ctx.fillRect(0, 0, width, height);

            /* 3) 左右下角的补光，避免两侧发黑 */
            var lb = ctx.createRadialGradient(width * 0.02, height * 0.95, 0,
                                              width * 0.02, height * 0.95, height * 0.75);
            lb.addColorStop(0.0, "rgba(24,72,150,0.30)");
            lb.addColorStop(1.0, "rgba(24,72,150,0.00)");
            ctx.fillStyle = lb;
            ctx.fillRect(0, 0, width, height);

            var rb = ctx.createRadialGradient(width * 0.98, height * 0.95, 0,
                                              width * 0.98, height * 0.95, height * 0.75);
            rb.addColorStop(0.0, "rgba(24,72,150,0.30)");
            rb.addColorStop(1.0, "rgba(24,72,150,0.00)");
            ctx.fillStyle = rb;
            ctx.fillRect(0, 0, width, height);

            /* 4) 细网格（64px 一格，透明度很低） */
            var step = 64;
            ctx.strokeStyle = "rgba(64,140,230,0.055)";
            ctx.lineWidth = 1;
            for (var x = 0; x <= width; x += step) {
                ctx.beginPath();
                ctx.moveTo(x + 0.5, 0);
                ctx.lineTo(x + 0.5, height);
                ctx.stroke();
            }
            for (var y = 0; y <= height; y += step) {
                ctx.beginPath();
                ctx.moveTo(0, y + 0.5);
                ctx.lineTo(width, y + 0.5);
                ctx.stroke();
            }

            /* 5) 底部暗角，把视线压回中间 */
            var vg = ctx.createLinearGradient(0, height * 0.72, 0, height);
            vg.addColorStop(0.0, "rgba(2,9,26,0.00)");
            vg.addColorStop(1.0, "rgba(2,9,26,0.55)");
            ctx.fillStyle = vg;
            ctx.fillRect(0, height * 0.72, width, height * 0.28);
        }

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }
}
