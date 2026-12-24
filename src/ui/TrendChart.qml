import QtQuick 2.15

/* ============================================================================
   TrendChart.qml —— 能耗趋势曲线（Canvas 手绘）
   ----------------------------------------------------------------------------
   为什么不用 QtCharts：QtCharts 是独立模块（部分 Qt 安装包没勾选），而且默认
   皮肤偏白，改深色大屏样式要覆盖一堆主题属性。趋势线本身只是“网格 + 折线 +
   渐变面积 + 悬浮十字线”，用 Canvas 画完全够用，还零额外依赖。

   用法：
       TrendChart {
           anchors.fill: parent
           labels: ["00:00", "01:00", ...]
           series: [ { name: "实际用电", color: "#35C8FF", data: [ ... ] } ]
           progress: 1
       }
   ========================================================================== */
Item {
    id: chart

    property var labels: []
    property var series: []
    property real progress: 0            // 0→1 的绘制进度，用来做入场动画
    property string valueUnit: "kW·h"
    property int hoverIndex: -1
    property bool showArea: true

    readonly property int padLeft: 44
    readonly property int padRight: 14
    readonly property int padTop: 14
    readonly property int padBottom: 24

    /* ---------------- 坐标换算 ---------------- */
    function plotW() { return Math.max(1, width - padLeft - padRight) }
    function plotH() { return Math.max(1, height - padTop - padBottom) }
    function px(i, n) { return padLeft + (n <= 1 ? 0 : plotW() * i / (n - 1)) }
    function py(v, mx) { return padTop + plotH() * (1 - v / mx) }
    function gridBaseY() { return padTop + plotH() }

    /* 把最大值向上取整成“好看”的刻度上限（1/2/2.5/5/10 × 10^n） */
    function niceMax() {
        var m = 0;
        for (var s = 0; s < series.length; ++s) {
            var d = series[s].data || [];
            for (var i = 0; i < d.length; ++i) {
                if (d[i] > m) m = d[i];
            }
        }
        if (m <= 0) return 100;
        var mag = Math.pow(10, Math.floor(Math.log(m) / Math.LN10));
        var norm = m / mag, k;
        if (norm <= 1.0)      k = 1.0;
        else if (norm <= 2.0) k = 2.0;
        else if (norm <= 2.5) k = 2.5;
        else if (norm <= 5.0) k = 5.0;
        else                  k = 10.0;
        return k * mag;
    }

    function fmt(v) {
        if (v >= 10000) return (v / 10000).toFixed(1) + "万";
        if (Math.abs(v - Math.round(v)) < 0.05) return String(Math.round(v));
        return v.toFixed(1);
    }

    /* ---------------- 绘制 ---------------- */
    Canvas {
        id: cv
        anchors.fill: parent

        property real pr: chart.progress
        property int hi: chart.hoverIndex

        onPrChanged: requestPaint()
        onHiChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            var ctx = getContext("2d");
            ctx.setTransform(1, 0, 0, 1, 0, 0);
            ctx.clearRect(0, 0, width, height);

            var n = chart.labels.length;
            if (n < 2 || chart.series.length === 0)
                return;

            var mx = chart.niceMax();
            var pw = chart.plotW();
            var ph = chart.plotH();
            var baseY = chart.gridBaseY();
            var prog = chart.progress;          // 绘制进度 0→1

            /* 把点序列连成平滑曲线（中点二次贝塞尔） */
            function smoothPath(c, pts) {
                c.moveTo(pts[0].x, pts[0].y);
                for (var i = 1; i < pts.length - 1; ++i) {
                    var xc = (pts[i].x + pts[i + 1].x) / 2;
                    var yc = (pts[i].y + pts[i + 1].y) / 2;
                    c.quadraticCurveTo(pts[i].x, pts[i].y, xc, yc);
                }
                var last = pts[pts.length - 1];
                c.lineTo(last.x, last.y);
            }

            /* --- 1. 网格 + Y 轴刻度 --- */
            var ticks = 4;
            ctx.font = "10px 'Microsoft YaHei'";
            ctx.textBaseline = "middle";
            ctx.textAlign = "right";

            for (var t = 0; t <= ticks; ++t) {
                var y = Math.round(chart.padTop + ph * (1 - t / ticks)) + 0.5;
                ctx.beginPath();
                ctx.strokeStyle = (t === 0) ? "rgba(48,110,190,0.75)" : "rgba(26,74,140,0.45)";
                ctx.lineWidth = 1;
                ctx.moveTo(chart.padLeft, y);
                ctx.lineTo(chart.padLeft + pw, y);
                ctx.stroke();

                ctx.fillStyle = "#5E86B4";
                ctx.fillText(chart.fmt(mx * t / ticks), chart.padLeft - 8, y);
            }

            /* --- 2. X 轴标签（按密度抽稀，避免挤在一起） --- */
            ctx.textAlign = "center";
            ctx.textBaseline = "top";
            var stepX = Math.max(1, Math.ceil(n / 8));
            for (var i = 0; i < n; i += stepX) {
                ctx.fillStyle = "#5E86B4";
                ctx.fillText(chart.labels[i], chart.px(i, n), baseY + 7);
            }

            /* --- 3. 各条曲线 --- */
            for (var s = 0; s < chart.series.length; ++s) {
                var sd = chart.series[s];
                var col = sd.color;
                var data = sd.data;
                if (!data || data.length < 2)
                    continue;

                // 进度动画：先画前 count 个点
                var count = Math.max(2, Math.round((n - 1) * prog) + 1);
                if (count > n) count = n;

                var pts = [];
                for (var j = 0; j < count; ++j)
                    pts.push({ x: chart.px(j, n), y: chart.py(data[j], mx) });

                // 3.1 面积（只给第一条曲线铺渐变，多了会糊）
                if (chart.showArea && s === 0) {
                    ctx.beginPath();
                    ctx.moveTo(pts[0].x, baseY);
                    ctx.lineTo(pts[0].x, pts[0].y);
                    smoothPath(ctx, pts);
                    ctx.lineTo(pts[pts.length - 1].x, baseY);
                    ctx.closePath();
                    var ag = ctx.createLinearGradient(0, chart.padTop, 0, baseY);
                    ag.addColorStop(0, "rgba(53,200,255,0.35)");
                    ag.addColorStop(1, "rgba(53,200,255,0.02)");
                    ctx.fillStyle = ag;
                    ctx.fill();
                }

                // 3.2 外发光（粗而淡）+ 主线条
                ctx.beginPath();
                smoothPath(ctx, pts);
                ctx.strokeStyle = "rgba(53,200,255,0.16)";
                ctx.lineWidth = 7;
                ctx.lineJoin = "round";
                ctx.stroke();

                ctx.beginPath();
                smoothPath(ctx, pts);
                ctx.strokeStyle = col;
                ctx.lineWidth = 2;
                ctx.lineJoin = "round";
                ctx.stroke();

                // 3.3 数据点（点数少的时候才画，24 个点以上就不画了）
                if (n <= 16) {
                    for (var p = 0; p < pts.length; ++p) {
                        ctx.beginPath();
                        ctx.arc(pts[p].x, pts[p].y, 2.4, 0, Math.PI * 2);
                        ctx.fillStyle = "#06152F";
                        ctx.fill();
                        ctx.beginPath();
                        ctx.arc(pts[p].x, pts[p].y, 2.4, 0, Math.PI * 2);
                        ctx.strokeStyle = col;
                        ctx.lineWidth = 1.4;
                        ctx.stroke();
                    }
                }
            }

            /* --- 4. 悬浮十字线 --- */
            if (chart.hoverIndex >= 0 && chart.hoverIndex < n) {
                var hx = chart.px(chart.hoverIndex, n);
                ctx.beginPath();
                ctx.strokeStyle = "rgba(127,214,255,0.55)";
                ctx.lineWidth = 1;
                ctx.moveTo(hx, chart.padTop);
                ctx.lineTo(hx, baseY);
                ctx.stroke();

                for (var k = 0; k < chart.series.length; ++k) {
                    var d2 = chart.series[k].data;
                    if (!d2 || chart.hoverIndex >= d2.length) continue;
                    var hy = chart.py(d2[chart.hoverIndex], mx);
                    ctx.beginPath();
                    ctx.arc(hx, hy, 4.5, 0, Math.PI * 2);
                    ctx.fillStyle = "#031027";
                    ctx.fill();
                    ctx.beginPath();
                    ctx.arc(hx, hy, 4.5, 0, Math.PI * 2);
                    ctx.strokeStyle = chart.series[k].color;
                    ctx.lineWidth = 2;
                    ctx.stroke();
                }
            }
        }
    }

    /* ---------------- 鼠标悬浮 ---------------- */
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true

        onPositionChanged: {
            var n = chart.labels.length;
            if (n < 2) return;
            var ratio = (mouse.x - chart.padLeft) / chart.plotW();
            var idx = Math.round(ratio * (n - 1));
            chart.hoverIndex = Math.max(0, Math.min(n - 1, idx));
        }

        onExited: chart.hoverIndex = -1
    }

    /* ---------------- 悬浮提示框 ---------------- */
    Rectangle {
        id: tip
        visible: chart.hoverIndex >= 0
        z: 10
        y: 4
        width: tipColumn.implicitWidth + 18
        height: tipColumn.implicitHeight + 14
        x: {
            if (chart.hoverIndex < 0) return 0;
            var n = chart.labels.length;
            var cx = chart.px(chart.hoverIndex, n) + 12;
            return Math.min(chart.width - width - 4, Math.max(4, cx));
        }
        radius: 3
        color: "#0B2A57"
        border.width: 1
        border.color: "#2F79C8"
        opacity: 0.96

        Column {
            id: tipColumn
            anchors.centerIn: parent
            spacing: 3

            Text {
                text: chart.hoverIndex >= 0 && chart.labels.length > chart.hoverIndex
                      ? chart.labels[chart.hoverIndex] : ""
                color: Theme.textSub
                font.family: Theme.fontFamily
                font.pixelSize: 10
            }

            Repeater {
                model: chart.series

                Row {
                    spacing: 5

                    Rectangle {
                        width: 6; height: 6; radius: 3
                        color: modelData.color
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: modelData.name + " " +
                              (chart.hoverIndex >= 0 && modelData.data
                               && chart.hoverIndex < modelData.data.length
                               ? Number(modelData.data[chart.hoverIndex]).toFixed(1) : "--")
                        color: Theme.textMain
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                    }
                }
            }
        }
    }
}
