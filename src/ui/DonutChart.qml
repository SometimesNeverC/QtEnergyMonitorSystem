import QtQuick 2.15

/* ============================================================================
   DonutChart.qml —— 环形占比图（能源类型占比 / 报警类型占比）
   ----------------------------------------------------------------------------
   Canvas 画圆弧（lineWidth 决定环的粗细），中心显示总量，
   左右两侧由外部自己排版图例。
   ========================================================================== */
Item {
    id: donut

    property var values: []              // 各分项数值
    property var colors: []              // 各分项颜色
    property real thickness: 13          // 环的粗细
    property real progress: 0            // 0→1 动画
    property string centerValue: ""
    property string centerUnit: ""
    property string centerLabel: ""

    implicitWidth: 140
    implicitHeight: 140

    Canvas {
        id: cv
        anchors.fill: parent

        property var vals: donut.values
        property var cols: donut.colors
        property real pr: donut.progress

        onValsChanged: requestPaint()
        onPrChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            var ctx = getContext("2d");
            ctx.setTransform(1, 0, 0, 1, 0, 0);
            ctx.clearRect(0, 0, width, height);

            var total = 0;
            for (var i = 0; i < vals.length; ++i) total += vals[i];
            if (total <= 0) return;

            var cx = width / 2, cy = height / 2;
            var r = Math.min(width, height) / 2 - donut.thickness / 2 - 2;
            var prog = donut.progress;          // 0→1 的绘制进度

            // 底环
            ctx.beginPath();
            ctx.arc(cx, cy, r, 0, Math.PI * 2);
            ctx.strokeStyle = "rgba(22,58,105,0.85)";
            ctx.lineWidth = donut.thickness;
            ctx.stroke();

            // 分项圆弧，从 12 点方向顺时针
            var start = -Math.PI / 2;
            var gap = 0.035;                    // 段与段之间留一点缝
            for (var k = 0; k < vals.length; ++k) {
                var sweep = (vals[k] / total) * Math.PI * 2 * prog;
                if (sweep <= 0) continue;

                ctx.beginPath();
                ctx.arc(cx, cy, r, start + gap / 2, start + Math.max(gap, sweep) - gap / 2);
                ctx.strokeStyle = cols[k];
                ctx.lineWidth = donut.thickness;
                ctx.lineCap = "butt";
                ctx.stroke();

                // 亮度微调：外圈加一条更亮的细弧，视觉上更像“发光环”
                ctx.beginPath();
                ctx.arc(cx, cy, r + donut.thickness / 2 - 1, start + gap / 2, start + Math.max(gap, sweep) - gap / 2);
                ctx.strokeStyle = cols[k];
                ctx.globalAlpha = 0.45;
                ctx.lineWidth = 1.5;
                ctx.stroke();
                ctx.globalAlpha = 1.0;

                start += sweep;
            }
        }
    }

    /* 中心文字 */
    Column {
        anchors.centerIn: parent
        spacing: 0

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: donut.centerValue
            color: "#7FE3FF"
            font.family: Theme.fontNum
            font.pixelSize: 20
            font.bold: true
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: donut.centerUnit
            color: Theme.textSub
            font.family: Theme.fontFamily
            font.pixelSize: 10
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: donut.centerLabel
            color: Theme.textDim
            font.family: Theme.fontFamily
            font.pixelSize: 10
            topPadding: 2
        }
    }
}
