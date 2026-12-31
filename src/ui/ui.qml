import QtQuick 2.15

/* ============================================================================
   ui.qml —— 能源监测主仪表盘（需求 2.1）
   ----------------------------------------------------------------------------
   布局（对应效果图的三栏大屏）：
     ┌─────────────────────── 顶部状态栏：时间/城市 · 标题 · 状态灯 · 全局告警指示灯 ───────────────────────┐
     │ 左栏                      │ 中栏（主视觉）                      │ 右栏                      │
     │ 区域能耗概况              │ 筛选栏（区域/设备类型/能源类型）    │ 光伏站点概况              │
     │  · 实时功率 / 今日能耗    │ 能耗趋势曲线（近24h/7天/30天）      │ 报警等级分布              │
     │  · 本月能耗 / 峰值功率    │ 实时报警信息表                      │ 最新告警                  │
     │ 能源类型占比（环形图）    │                                     │                           │
     │ 设备在线情况              │                                     │                           │
     └──────────────────────────────────────────────────────────────────────────────────────────────────┘

   说明：
   1) 尺寸用“比例 + 少量固定值”，窗口缩放时三栏会一起伸缩，不会错位；
   2) 数据目前是本地模拟（下方 mock 区），接后端时把 root.xxx 换成 C++ 暴露
      的 Q_PROPERTY / 信号即可，界面结构不用动；
   3) 顶部时间每秒刷新，告警指示灯呼吸闪烁，图表入场有描线动画。
   ========================================================================== */
Item {
    id: root

    /* 设计基准尺寸（实际由 QQuickWidget 的 SizeRootObjectToView 拉伸到窗口） */
    implicitWidth: 1600
    implicitHeight: 900

    /* ======================================================================
       一、模拟数据区（接后端时替换这里）
       ====================================================================== */

    /* 区域能耗关键指标 */
    property QtObject qmlUi: null
    property string kpiPower: "533.42"       // 实时功率 kW
    property string kpiToday: "7126.9"       // 今日能耗 kW·h
    property string kpiMonth: "187.43"       // 本月能耗 万kW·h
    property string kpiPeak: "742.18"        // 峰值功率 kW

    /* 光伏站点关键指标 */
    property string pvPower: "234.72"
    property string pvToday: "2336.3"
    property string pvCount: "62"
    property string pvCapacity: "1824"

    /* 能源类型占比 */
    property var energyMix: [
        { name: "电",   value: 58.3, color: "#35C8FF" },
        { name: "水",   value: 21.4, color: "#2C7BFF" },
        { name: "天然气", value: 12.6, color: "#7C5CFF" },
        { name: "蒸汽", value: 7.7,  color: "#2BE08A" }
    ]

    /* 报警等级分布 */
    property var alarmLevels: [
        { label: "紧急", value: 3,  color: "#FF4B4B" },
        { label: "严重", value: 22, color: "#FFB020" },
        { label: "警告", value: 46, color: "#FFE066" },
        { label: "提示", value: 15, color: "#4EA8FF" }
    ]

    /* 实时报警列表（表格用） */
    property var alarmRows: [
        { name: "综合楼配电室",       type: "变配电", device: "1#变压器",       event: "三相电压不平衡", time: "14:31:57", level: "严重" },
        { name: "净化楼屋面分布式光伏", type: "光伏",   device: "化学楼-2光伏1组", event: "仪表通信恢复",   time: "14:14:11", level: "警告" },
        { name: "净化楼屋面分布式光伏", type: "光伏",   device: "化学楼-2光伏4组", event: "仪表通信中断",   time: "14:05:12", level: "严重" },
        { name: "空压站",             type: "动力",   device: "2#空压机",       event: "电流越上限",     time: "13:52:40", level: "紧急" },
        { name: "办公楼配电箱",       type: "照明",   device: "3F照明回路",     event: "负荷突降",       time: "13:21:55", level: "提示" },
        { name: "一号厂区总表",       type: "变配电", device: "总进线柜",       event: "功率因数偏低",   time: "12:58:03", level: "警告" },
        { name: "二号厂区配电室",     type: "变配电", device: "2#变压器",       event: "油温越上限",     time: "12:40:26", level: "严重" },
        { name: "食堂燃气表",         type: "燃气",   device: "灶具支路",       event: "流量异常",       time: "11:33:19", level: "提示" },
        { name: "一号厂区光伏电站",   type: "光伏",   device: "1#逆变器",       event: "直流侧绝缘告警", time: "11:12:08", level: "警告" },
        { name: "综合办公楼水表",     type: "用水",   device: "总进水表",       event: "夜间流量偏高",   time: "10:47:33", level: "提示" },
        { name: "空压站",             type: "动力",   device: "1#空压机",       event: "运行超时停机",   time: "10:15:52", level: "警告" },
        { name: "二号厂区总表",       type: "变配电", device: "低压出线柜",     event: "三相电流不平衡", time: "09:58:14", level: "严重" }
    ]

    /* 最新告警（右栏列表用） */
    property var latestAlarms: [
        { text: "综合楼配电室 1#变压器 三相电压不平衡", time: "14:31", level: "严重" },
        { text: "空压站 2#空压机 电流越上限",           time: "13:52", level: "紧急" },
        { text: "净化楼光伏4组 仪表通信中断",           time: "14:05", level: "警告" },
        { text: "办公楼 3F照明回路 负荷突降",           time: "13:21", level: "提示" }
    ]

    /* 趋势曲线的标签与序列 */
    property var trendLabels: []
    property var trendSeries: []
    property int trendRange: 0               // 0=近24小时 1=近7天 2=近30天
    property real trendProgress: 0
    property real donutProgress: 0
    property real barProgress: 0

    /* 生成趋势数据：mode 0/1/2 */
    function buildTrend(mode) {
        var n = (mode === 0) ? 24 : (mode === 1 ? 7 : 30);
        var labels = [], actual = [], base = [];
        for (var i = 0; i < n; ++i) {
            if (mode === 0)
                labels.push((i < 10 ? "0" : "") + i + ":00");
            else if (mode === 1)
                labels.push("周" + "一二三四五六日".charAt(i));
            else
                labels.push(((i % 30) + 1) + "日");

            var amp = (mode === 0) ? 520 : (mode === 1 ? 11800 : 4200);
            var v = amp + amp * 0.42 * Math.sin(i / (mode === 0 ? 2.6 : 2.0))
                        + (Math.random() - 0.5) * amp * 0.16;
            base.push(Math.round(v * 0.94 * 10) / 10);
            actual.push(Math.round(v * 10) / 10);
        }
        root.trendLabels = labels;
        root.trendSeries = [
            { name: "实际能耗", color: "#35C8FF", data: actual },
            { name: "基准能耗", color: "#7C5CFF", data: base }
        ];
    }

    function playChartAnimation() {
        trendAnim.restart();
        donutAnim.restart();
        barAnim.restart();
    }

    Component.onCompleted: {
        buildTrend(0);
        playChartAnimation();
    }

    NumberAnimation { id: trendAnim; target: root; property: "trendProgress"; from: 0; to: 1; duration: 1100; easing.type: Easing.OutCubic }
    NumberAnimation { id: donutAnim; target: root; property: "donutProgress"; from: 0; to: 1; duration: 900;  easing.type: Easing.OutCubic }
    NumberAnimation { id: barAnim;   target: root; property: "barProgress";   from: 0; to: 1; duration: 800;  easing.type: Easing.OutCubic }

    /* ======================================================================
       二、背景 + 顶栏
       ====================================================================== */
    TechBackground {
        anchors.fill: parent
    }

    HeaderBar {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: Theme.headerHeight
        cityName: "成都市"
        alarmCount: root.alarmLevels[0].value + root.alarmLevels[1].value
        systemOnline: true
    }

    /* ======================================================================
       三、主体三栏
       ====================================================================== */
    Row {
        id: bodyRow
        anchors.top: header.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Theme.margin
        spacing: Theme.gap

        /* ------------------------------------------------------------------
           左栏
           ------------------------------------------------------------------ */
        Column {
            id: leftCol
            width: Math.round(root.width * 0.225)
            height: bodyRow.height
            spacing: Theme.gap

            /* ---------- 区域能耗概况 ---------- */
            PanelCard {
                id: cardRegion
                width: leftCol.width
                height: Math.round(leftCol.height * 0.375)
                title: "区域能耗概况"
                headerRight: "全域 36 个区域"

                Column {
                    anchors.fill: parent.body
                    anchors.margins: 10
                    spacing: 8

                    /* 顶部：站点总数 */
                    Item {
                        width: parent.width
                        height: 40

                        Row {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 10

                            HexIcon {
                                width: 36; height: 36
                                anchors.verticalCenter: parent.verticalCenter
                                kind: "building"
                                color: Theme.accent
                            }

                            Column {
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 0

                                Text {
                                    text: "变配电站"
                                    color: Theme.textSub
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                }

                                Row {
                                    spacing: 3

                                    Text {
                                        id: stationNum
                                        text: "36"
                                        color: "#7FE3FF"
                                        font.family: Theme.fontNum
                                        font.pixelSize: 22
                                        font.bold: true
                                    }

                                    Text {
                                        text: "个"
                                        color: Theme.textSub
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 11
                                        anchors.bottom: stationNum.bottom
                                        anchors.bottomMargin: 3
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: "在线 35 · 离线 1"
                            color: Theme.textDim
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                        }
                    }

                    /* 2×2 指标块 */
                    Grid {
                        width: parent.width
                        columns: 2
                        spacing: 8

                        StatTile {
                            width: (parent.width - 8) / 2
                            height: 54
                            icon: "bolt"
                            label: "实时功率"
                            value: qmlUi?qmlUi.totalEnergy:root.kpiPower
                            unit: "kW"
                            highlight: true
                            accentColor: "#35C8FF"
                        }

                        StatTile {
                            width: (parent.width - 8) / 2
                            height: 54
                            icon: "calendar"
                            label: "今日能耗"
                            value: qmlUi?qmlUi.activePower : root.kpiToday
                            unit: "kW·h"
                            accentColor: "#35C8FF"
                        }

                        StatTile {
                            width: (parent.width - 8) / 2
                            height: 54
                            icon: "trend"
                            label: "本月能耗"
                            value: root.kpiMonth
                            unit: "万kW·h"
                            accentColor: "#2C7BFF"
                        }

                        StatTile {
                            width: (parent.width - 8) / 2
                            height: 54
                            icon: "gauge"
                            label: "峰值功率"
                            value: root.kpiPeak
                            unit: "kW"
                            accentColor: "#7C5CFF"
                        }
                    }

                    /* 底部：变压器 / 装机容量 */
                    Row {
                        id: footRow
                        width: parent.width
                        height: 34

                        Item {
                            width: (footRow.width - 1) / 2
                            height: footRow.height

                            Column {
                                anchors.centerIn: parent
                                spacing: 1

                                Text {
                                    text: "变压器"
                                    color: Theme.textSub
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                }
                                Text {
                                    text: "78 台"
                                    color: Theme.textMain
                                    font.family: Theme.fontNum
                                    font.pixelSize: 13
                                    font.bold: true
                                }
                            }
                        }

                        Rectangle {
                            width: 1; height: 24
                            color: "#1B4373"
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Item {
                            width: (footRow.width - 1) / 2
                            height: footRow.height

                            Column {
                                anchors.centerIn: parent
                                spacing: 1

                                Text {
                                    text: "总装机容量"
                                    color: Theme.textSub
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                }
                                Text {
                                    text: "8093 kVA"
                                    color: Theme.textMain
                                    font.family: Theme.fontNum
                                    font.pixelSize: 13
                                    font.bold: true
                                }
                            }
                        }
                    }
                }
            }

            /* ---------- 能源类型占比 ---------- */
            PanelCard {
                id: cardMix
                width: leftCol.width
                height: Math.round(leftCol.height * 0.30)
                title: "能源类型占比"
                headerRight: "折算标准煤"

                Row {
                    anchors.fill: parent.body
                    anchors.margins: 8
                    spacing: 6

                    DonutChart {
                        width: Math.min(parent.height, 150)
                        height: width
                        anchors.verticalCenter: parent.verticalCenter
                        values: [58.3, 21.4, 12.6, 7.7]
                        colors: ["#35C8FF", "#2C7BFF", "#7C5CFF", "#2BE08A"]
                        progress: root.donutProgress
                        centerValue: "8.42"
                        centerUnit: "万吨标准煤"
                        centerLabel: "本月累计"
                    }

                    Column {
                        width: parent.width - parent.height - 10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        Repeater {
                            model: root.energyMix

                            Item {
                                width: parent.width
                                height: 20

                                Rectangle {
                                    id: dot
                                    width: 8; height: 8
                                    radius: 2
                                    y: (parent.height - height) / 2
                                    color: modelData.color
                                }

                                Text {
                                    anchors.left: dot.right
                                    anchors.leftMargin: 7
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.name
                                    color: Theme.textNormal
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                }

                                Text {
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.value.toFixed(1) + "%"
                                    color: modelData.color
                                    font.family: Theme.fontNum
                                    font.pixelSize: 12
                                    font.bold: true
                                }

                                /* 细进度条 */
                                Rectangle {
                                    anchors.left: dot.right
                                    anchors.right: parent.right
                                    anchors.top: parent.bottom
                                    height: 2
                                    color: "#12335E"

                                    Rectangle {
                                        width: parent.width * (modelData.value / 100) * root.donutProgress
                                        height: parent.height
                                        color: modelData.color
                                        opacity: 0.75
                                    }
                                }
                            }
                        }
                    }
                }
            }

            /* ---------- 设备在线情况 ---------- */
            PanelCard {
                width: leftCol.width
                height: leftCol.height - cardRegion.height - cardMix.height - 2 * Theme.gap
                title: "设备在线情况"
                headerRight: "采集正常"

                Item {
                    anchors.fill: parent.body
                    anchors.margins: 10

                    /* 上部：三类设备数量 */
                    Column {
                        id: devStats
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        spacing: 8

                        Repeater {
                            model: [
                                { icon: "gateway", name: "网关数量",   value: "62",  extra: "离线 4",   color: "#35C8FF" },
                                { icon: "sensor",  name: "监测点数量", value: "971", extra: "异常 12",  color: "#2C7BFF" },
                                { icon: "bolt",    name: "电表数量",   value: "412", extra: "离线 3",   color: "#7C5CFF" }
                            ]

                            Item {
                                width: devStats.width
                                height: 34

                                Row {
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 8

                                    HexIcon {
                                        width: 26; height: 26
                                        anchors.verticalCenter: parent.verticalCenter
                                        kind: modelData.icon
                                        color: modelData.color
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: modelData.name
                                        color: Theme.textSub
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 11
                                    }
                                }

                                Row {
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 5

                                    Text {
                                        text: modelData.value
                                        color: Theme.textMain
                                        font.family: Theme.fontNum
                                        font.pixelSize: 15
                                        font.bold: true
                                    }
                                    Text {
                                        text: "个 · " + modelData.extra
                                        color: Theme.textDim
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 10
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 1
                                    }
                                }
                            }
                        }
                    }

                    /* 底部：采集在线率（贴底，拉伸出层次） */
                    Item {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 44

                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            height: 1
                            color: "#1B4373"
                        }

                        Text {
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.topMargin: 8
                            text: "采集在线率"
                            color: Theme.textSub
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                        }

                        Text {
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.topMargin: 7
                            text: "98.6%"
                            color: Theme.ok
                            font.family: Theme.fontNum
                            font.pixelSize: 12
                            font.bold: true
                        }

                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 8
                            height: 6
                            radius: 3
                            color: "#0D2751"

                            Rectangle {
                                width: parent.width * 0.986 * root.barProgress
                                height: parent.height
                                radius: 3
                                gradient: Gradient {
                                    orientation: Gradient.Horizontal
                                    GradientStop { position: 0.0; color: "#1FA97A" }
                                    GradientStop { position: 1.0; color: "#2BE08A" }
                                }
                            }
                        }
                    }
                }
            }
        }

        /* ------------------------------------------------------------------
           中栏：筛选 + 趋势曲线 + 报警表
           ------------------------------------------------------------------ */
        Column {
            id: centerCol
            width: bodyRow.width - leftCol.width - rightCol.width - 2 * Theme.gap
            height: bodyRow.height
            spacing: Theme.gap

            FilterBar {
                id: filterBar
                width: centerCol.width
                height: 46
                // 下拉菜单会向下展开，必须压住下面两张卡片，否则菜单被遮住
                z: 50
                onFilterChanged: { root.buildTrend(root.trendRange); root.playChartAnimation(); }
                onRefreshRequested: { root.buildTrend(root.trendRange); root.playChartAnimation(); }
            }

            /* ---------- 能耗趋势曲线 ---------- */
            PanelCard {
                id: cardTrend
                width: centerCol.width
                height: Math.round(centerCol.height * 0.42)
                title: "能耗趋势曲线"
                headerRight: filterBar.energyType + " · " + filterBar.region

                Item {
                    anchors.fill: parent.body
                    anchors.margins: 10

                    /* 上半行：图例 + 时间范围切换 */
                    Item {
                        id: trendTop
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: 24

                        Row {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 16

                            Repeater {
                                model: root.trendSeries

                                Row {
                                    spacing: 6
                                    anchors.verticalCenter: parent.verticalCenter

                                    Rectangle {
                                        width: 14; height: 3
                                        radius: 1.5
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: modelData.color
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: modelData.name
                                        color: Theme.textSub
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 11
                                    }
                                }
                            }
                        }

                        SegTabs {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            currentIndex: root.trendRange
                            onSelected: {
                                root.trendRange = index;
                                root.buildTrend(index);
                                root.playChartAnimation();
                            }
                        }
                    }

                    TrendChart {
                        anchors.top: trendTop.bottom
                        anchors.topMargin: 4
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        labels: root.trendLabels
                        series: root.trendSeries
                        progress: root.trendProgress
                    }
                }
            }

            /* ---------- 实时报警信息 ---------- */
            PanelCard {
                width: centerCol.width
                height: centerCol.height - cardTrend.height - filterBar.height - 2 * Theme.gap
                title: "实时报警信息"
                headerRight: "共 " + root.alarmRows.length + " 条 · 每 30s 刷新"

                AlarmTable {
                    anchors.fill: parent.body
                    anchors.margins: 8
                    rows: root.alarmRows
                }
            }
        }

        /* ------------------------------------------------------------------
           右栏
           ------------------------------------------------------------------ */
        Column {
            id: rightCol
            width: Math.round(root.width * 0.225)
            height: bodyRow.height
            spacing: Theme.gap

            /* ---------- 光伏站点概况 ---------- */
            PanelCard {
                id: cardPv
                width: rightCol.width
                height: Math.round(rightCol.height * 0.375)
                title: "光伏站点概况"
                headerRight: "接入 14 个站点"
                accentColor: "#2BE08A"

                Column {
                    anchors.fill: parent.body
                    anchors.margins: 10
                    spacing: 8

                    Item {
                        width: parent.width
                        height: 40

                        Row {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 10

                            HexIcon {
                                width: 36; height: 36
                                anchors.verticalCenter: parent.verticalCenter
                                kind: "solar"
                                color: "#2BE08A"
                            }

                            Column {
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 0

                                Text {
                                    text: "光伏站点"
                                    color: Theme.textSub
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                }

                                Row {
                                    spacing: 3

                                    Text {
                                        id: pvNum
                                        text: "14"
                                        color: "#8BF3C4"
                                        font.family: Theme.fontNum
                                        font.pixelSize: 22
                                        font.bold: true
                                    }

                                    Text {
                                        text: "个"
                                        color: Theme.textSub
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 11
                                        anchors.bottom: pvNum.bottom
                                        anchors.bottomMargin: 3
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: "发电中 13 · 待机 1"
                            color: Theme.textDim
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                        }
                    }

                    Grid {
                        width: parent.width
                        columns: 2
                        spacing: 8

                        StatTile {
                            width: (parent.width - 8) / 2
                            height: 54
                            icon: "gateway"
                            label: "逆变器数量"
                            value: root.pvCount
                            unit: "台"
                            accentColor: "#2BE08A"
                        }

                        StatTile {
                            width: (parent.width - 8) / 2
                            height: 54
                            icon: "solar"
                            label: "总装机容量"
                            value: root.pvCapacity
                            unit: "kW"
                            accentColor: "#2BE08A"
                        }

                        StatTile {
                            width: (parent.width - 8) / 2
                            height: 54
                            icon: "bolt"
                            label: "当前发电功率"
                            value: root.pvPower
                            unit: "kW"
                            highlight: true
                            accentColor: "#2BE08A"
                        }

                        StatTile {
                            width: (parent.width - 8) / 2
                            height: 54
                            icon: "calendar"
                            label: "当日发电量"
                            value: root.pvToday
                            unit: "kW·h"
                            accentColor: "#2BE08A"
                        }
                    }

                    Row {
                        id: pvFoot
                        width: parent.width
                        height: 34

                        Item {
                            width: (pvFoot.width - 1) / 2
                            height: pvFoot.height

                            Column {
                                anchors.centerIn: parent
                                spacing: 1

                                Text {
                                    text: "等效利用小时"
                                    color: Theme.textSub
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                }
                                Text {
                                    text: "3.42 h"
                                    color: Theme.textMain
                                    font.family: Theme.fontNum
                                    font.pixelSize: 13
                                    font.bold: true
                                }
                            }
                        }

                        Rectangle {
                            width: 1; height: 24
                            color: "#1B4373"
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Item {
                            width: (pvFoot.width - 1) / 2
                            height: pvFoot.height

                            Column {
                                anchors.centerIn: parent
                                spacing: 1

                                Text {
                                    text: "今日减排 CO₂"
                                    color: Theme.textSub
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                }
                                Text {
                                    text: "2.33 t"
                                    color: Theme.textMain
                                    font.family: Theme.fontNum
                                    font.pixelSize: 13
                                    font.bold: true
                                }
                            }
                        }
                    }
                }
            }

            /* ---------- 报警等级分布 ---------- */
            PanelCard {
                id: cardLevel
                width: rightCol.width
                height: Math.round(rightCol.height * 0.30)
                title: "报警等级分布"
                headerRight: "本月 86 条"

                BarList {
                    anchors.fill: parent.body
                    anchors.margins: 10
                    anchors.topMargin: 14
                    items: root.alarmLevels
                    prog: root.barProgress
                }
            }

            /* ---------- 最新告警 ---------- */
            PanelCard {
                width: rightCol.width
                height: rightCol.height - cardPv.height - cardLevel.height - 2 * Theme.gap
                title: "最新告警"
                headerRight: "实时"
                accentColor: "#FF4B4B"

                ListView {
                    anchors.fill: parent.body
                    anchors.margins: 8
                    clip: true
                    model: root.latestAlarms
                    boundsBehavior: Flickable.StopAtBounds
                    spacing: 2

                    delegate: Rectangle {
                        width: ListView.view.width
                        height: 40
                        radius: 2
                        color: itemHit.containsMouse ? "#1A2B54" : "#0A1F43"
                        opacity: itemHit.containsMouse ? 1.0 : 0.7

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 6

                            Rectangle {
                                width: 5; height: 5
                                radius: 2.5
                                anchors.verticalCenter: parent.verticalCenter
                                color: (modelData.level === "紧急") ? Theme.danger
                                     : (modelData.level === "严重") ? Theme.warn
                                     : (modelData.level === "警告") ? Theme.caution : Theme.info
                            }

                            Text {
                                width: parent.width - 70
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                text: modelData.text
                                color: Theme.textNormal
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.time
                                color: Theme.textDim
                                font.family: Theme.fontNum
                                font.pixelSize: 10
                            }
                        }

                        MouseArea {
                            id: itemHit
                            anchors.fill: parent
                            hoverEnabled: true
                        }
                    }
                }
            }
        }
    }
}
