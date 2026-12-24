import QtQuick 2.15

/* ============================================================================
   GlyphIcon.qml —— 线性小图标
   ----------------------------------------------------------------------------
   全部用 Canvas 手绘在 24x24 的设计坐标里，再整体缩放到控件尺寸。
   好处：不依赖 QtSvg / 字体图标库，编译出来就能用，颜色可随主题走。
   用法：GlyphIcon { kind: "bolt"; color: Theme.accent; width: 18; height: 18 }
   kind 支持：bolt(闪电) calendar(日历) gauge(仪表) building(楼栋) solar(光伏板)
              gateway(网关) sensor(监测点) bell(铃铛) refresh(刷新) chevron(箭头)
   ========================================================================== */
Canvas {
    id: icon

    property string kind: "bolt"
    property color color: Theme.accent
    property real lineWidth: 1.7

    onKindChanged: requestPaint()
    onColorChanged: requestPaint()
    onLineWidthChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        var ctx = getContext("2d");
        ctx.setTransform(1, 0, 0, 1, 0, 0);
        ctx.clearRect(0, 0, width, height);

        // 统一缩放到 24x24 坐标系，居中
        var s = Math.min(width, height) / 24;
        ctx.save();
        ctx.translate((width - 24 * s) / 2, (height - 24 * s) / 2);
        ctx.scale(s, s);

        ctx.strokeStyle = color;
        ctx.fillStyle = color;
        ctx.lineWidth = lineWidth;
        ctx.lineJoin = "round";
        ctx.lineCap = "round";

        switch (kind) {

        case "bolt":                        // 闪电（实时功率）
            ctx.beginPath();
            ctx.moveTo(13.5, 2.5);
            ctx.lineTo(5.5, 13.5);
            ctx.lineTo(11.0, 13.5);
            ctx.lineTo(10.0, 21.5);
            ctx.lineTo(18.5, 10.5);
            ctx.lineTo(13.0, 10.5);
            ctx.closePath();
            ctx.fill();
            break;

        case "calendar":                    // 日历（今日能耗）
            ctx.beginPath();
            ctx.rect(3.5, 6.0, 17.0, 15.0);
            ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(3.5, 10.8); ctx.lineTo(20.5, 10.8);
            ctx.moveTo(8.0, 3.5);  ctx.lineTo(8.0, 7.6);
            ctx.moveTo(16.0, 3.5); ctx.lineTo(16.0, 7.6);
            ctx.stroke();
            ctx.beginPath();
            ctx.rect(7.2, 13.6, 2.6, 2.6);
            ctx.rect(12.0, 13.6, 2.6, 2.6);
            ctx.rect(16.8, 13.6, 2.6, 2.6);
            ctx.fill();
            break;

        case "gauge":                       // 仪表盘（峰值功率）
            ctx.beginPath();
            ctx.arc(12, 14.5, 8, Math.PI, Math.PI * 2);
            ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(12, 14.5);
            ctx.lineTo(16.6, 9.4);
            ctx.stroke();
            ctx.beginPath();
            ctx.arc(12, 14.5, 1.7, 0, Math.PI * 2);
            ctx.fill();
            break;

        case "building":                    // 楼栋（变配电站）
            ctx.beginPath();
            ctx.moveTo(3.5, 21.0);
            ctx.lineTo(3.5, 9.0);
            ctx.lineTo(12.0, 3.5);
            ctx.lineTo(20.5, 9.0);
            ctx.lineTo(20.5, 21.0);
            ctx.closePath();
            ctx.stroke();
            ctx.beginPath();
            ctx.rect(7.6, 12.4, 2.6, 2.6);
            ctx.rect(13.8, 12.4, 2.6, 2.6);
            ctx.rect(10.4, 17.0, 3.2, 4.0);
            ctx.fill();
            break;

        case "solar":                       // 光伏板
            ctx.beginPath();
            ctx.rect(2.5, 7.0, 19.0, 10.0);
            ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(9.0, 7.0);  ctx.lineTo(9.0, 17.0);
            ctx.moveTo(15.5, 7.0); ctx.lineTo(15.5, 17.0);
            ctx.moveTo(2.5, 12.0); ctx.lineTo(21.5, 12.0);
            ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(12.0, 17.0); ctx.lineTo(12.0, 20.2);
            ctx.moveTo(8.0, 20.5);  ctx.lineTo(16.0, 20.5);
            ctx.stroke();
            break;

        case "gateway":                     // 网关（盒子 + 天线）
            ctx.beginPath();
            ctx.rect(3.0, 13.5, 18.0, 6.5);
            ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(8.0, 13.5);  ctx.lineTo(8.0, 8.8);
            ctx.moveTo(16.0, 13.5); ctx.lineTo(16.0, 7.8);
            ctx.stroke();
            ctx.beginPath();
            ctx.arc(8.0, 8.0, 1.3, 0, Math.PI * 2);
            ctx.arc(16.0, 7.0, 1.3, 0, Math.PI * 2);
            ctx.fill();
            ctx.beginPath();
            ctx.rect(5.6, 16.2, 2.2, 1.6);
            ctx.rect(9.6, 16.2, 2.2, 1.6);
            ctx.fill();
            break;

        case "sensor":                      // 监测点（雷达波）
            ctx.beginPath();
            ctx.arc(12, 15.5, 2.6, 0, Math.PI * 2);
            ctx.fill();
            ctx.beginPath();
            ctx.arc(12, 15.5, 5.6, Math.PI * 1.16, Math.PI * 1.84);
            ctx.stroke();
            ctx.beginPath();
            ctx.arc(12, 15.5, 9.0, Math.PI * 1.18, Math.PI * 1.82);
            ctx.stroke();
            break;

        case "bell":                        // 铃铛（告警）
            ctx.beginPath();
            ctx.moveTo(5.8, 16.5);
            ctx.lineTo(6.4, 11.0);
            ctx.quadraticCurveTo(7.2, 5.6, 12.0, 5.6);
            ctx.quadraticCurveTo(16.8, 5.6, 17.6, 11.0);
            ctx.lineTo(18.2, 16.5);
            ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(4.2, 16.5); ctx.lineTo(19.8, 16.5);
            ctx.stroke();
            ctx.beginPath();
            ctx.arc(12, 19.0, 1.8, 0, Math.PI);
            ctx.stroke();
            break;

        case "refresh":                     // 刷新
            ctx.beginPath();
            ctx.arc(12, 12, 7.5, Math.PI * 0.35, Math.PI * 1.85);
            ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(4.0, 6.0);
            ctx.lineTo(4.0, 11.0);
            ctx.lineTo(9.0, 10.2);
            ctx.stroke();
            break;

        case "chevron":                     // 下拉箭头
            ctx.beginPath();
            ctx.moveTo(7.0, 10.0);
            ctx.lineTo(12.0, 15.0);
            ctx.lineTo(17.0, 10.0);
            ctx.stroke();
            break;

        case "trend":                       // 趋势折线
            ctx.beginPath();
            ctx.moveTo(3.0, 18.0);
            ctx.lineTo(8.5, 11.5);
            ctx.lineTo(13.0, 15.0);
            ctx.lineTo(21.0, 5.5);
            ctx.stroke();
            ctx.beginPath();
            ctx.arc(21.0, 5.5, 1.6, 0, Math.PI * 2);
            ctx.fill();
            break;
        }

        ctx.restore();
    }
}
