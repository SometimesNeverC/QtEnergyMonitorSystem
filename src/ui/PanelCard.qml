import QtQuick 2.15

/* ============================================================================
   PanelCard.qml —— 通用面板容器（标题栏 + 四角装饰 + 内容区）
   ----------------------------------------------------------------------------
   用法（注意：内容要锚到 parent.body，因为标题栏占掉了顶部空间）：

       PanelCard {
           width: 360; height: 300
           title: "区域能耗概况"
           headerRight: "全域 36 个区域"

           Column {
               anchors.fill: parent.body      // ★ 关键
               anchors.margins: 10
               ...
           }
       }

   设计说明：本组件没有设置 default property，所以你在外部写进去的子项会成为
   本 Item 的普通子项（叠加在最上层），因此可以用 parent.body 精确对齐内容区。
   ========================================================================== */
Item {
    id: card

    property string title: ""
    property string headerRight: ""
    property color accentColor: Theme.accent
    property int headerHeight: 34
    property bool showCorners: true

    /* 内容区：外部子项应 anchors.fill: parent.body */
    property alias body: bodyItem

    /* ---------- 背板 ---------- */
    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        opacity: 0.94
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.panelTop }
            GradientStop { position: 1.0; color: Theme.panelBottom }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: "transparent"
        border.width: 1
        border.color: Theme.border
    }

    /* ---------- 顶部高亮边（中间亮、两端淡出） ---------- */
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 1
        anchors.leftMargin: 1
        anchors.rightMargin: 1
        height: 1
        opacity: 0.75
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.00; color: "#00000000" }
            GradientStop { position: 0.25; color: "#3FA9FF" }
            GradientStop { position: 0.75; color: "#3FA9FF" }
            GradientStop { position: 1.00; color: "#00000000" }
        }
    }

    /* ---------- 四角括号装饰 ---------- */
    Canvas {
        anchors.fill: parent
        visible: card.showCorners

        onPaint: {
            var ctx = getContext("2d");
            ctx.setTransform(1, 0, 0, 1, 0, 0);
            ctx.clearRect(0, 0, width, height);
            var L = 11, o = 1.5;
            ctx.strokeStyle = "#4FB8FF";
            ctx.lineWidth = 1.8;
            ctx.lineCap = "square";
            ctx.globalAlpha = 0.9;

            // 左上
            ctx.beginPath();
            ctx.moveTo(o, o + L); ctx.lineTo(o, o); ctx.lineTo(o + L, o);
            ctx.stroke();
            // 右上
            ctx.beginPath();
            ctx.moveTo(width - o - L, o); ctx.lineTo(width - o, o); ctx.lineTo(width - o, o + L);
            ctx.stroke();
            // 左下
            ctx.beginPath();
            ctx.moveTo(o, height - o - L); ctx.lineTo(o, height - o); ctx.lineTo(o + L, height - o);
            ctx.stroke();
            // 右下
            ctx.beginPath();
            ctx.moveTo(width - o - L, height - o); ctx.lineTo(width - o, height - o); ctx.lineTo(width - o, height - o - L);
            ctx.stroke();

            ctx.globalAlpha = 1.0;
        }

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }

    /* ---------- 标题栏 ---------- */
    Item {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 1
        height: card.headerHeight

        // 左侧发光竖条
        Rectangle {
            id: titleBar
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            width: 3
            height: 13
            color: card.accentColor
        }
        // 竖条的“外发光”：放大一圈 + 低透明度，模拟光晕
        Rectangle {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            width: 3
            height: 13
            color: card.accentColor
            opacity: 0.22
            scale: 2.0
        }

        Text {
            id: titleText
            anchors.left: titleBar.right
            anchors.leftMargin: 9
            anchors.verticalCenter: parent.verticalCenter
            text: card.title
            color: Theme.textMain
            font.family: Theme.fontFamily
            font.pixelSize: 14
            font.bold: true
            font.letterSpacing: 0.8
        }

        // 标题后的三道斜线装饰（效果图里标题右边那种小斜杠）
        Canvas {
            anchors.left: titleText.right
            anchors.leftMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            width: 26
            height: 12

            onPaint: {
                var ctx = getContext("2d");
                ctx.setTransform(1, 0, 0, 1, 0, 0);
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = "#4FB8FF";
                ctx.lineWidth = 2;
                ctx.globalAlpha = 0.75;
                for (var i = 0; i < 3; ++i) {
                    var x = 2 + i * 8;
                    ctx.beginPath();
                    ctx.moveTo(x + 4, 1);
                    ctx.lineTo(x, height - 1);
                    ctx.stroke();
                }
                ctx.globalAlpha = 1.0;
            }
        }

        Text {
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: card.headerRight
            color: Theme.textSub
            font.family: Theme.fontFamily
            font.pixelSize: 12
        }

        // 标题栏底部渐隐分隔线
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            anchors.bottom: parent.bottom
            height: 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.00; color: "#2E7BC8" }
                GradientStop { position: 0.55; color: "#1B4B8F" }
                GradientStop { position: 1.00; color: "#00000000" }
            }
        }
    }

    /* ---------- 内容区 ---------- */
    Item {
        id: bodyItem
        anchors.top: header.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 1
        anchors.rightMargin: 1
        anchors.bottomMargin: 1
        clip: true
    }
}
