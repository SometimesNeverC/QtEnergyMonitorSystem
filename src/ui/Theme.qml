pragma Singleton
import QtQuick 2.15

/* ============================================================================
   Theme.qml —— 全局主题（QML 单例）
   ----------------------------------------------------------------------------
   为什么用单例：整个仪表盘几十处要用同一套颜色/字体，写成单例后任意 qml 文件
   直接 Theme.accent 即可，无需层层传参。注意 qmldir 里必须有
   “singleton Theme 1.0 Theme.qml” 这一行，否则 import 不到。
   ========================================================================== */
QtObject {

    /* ---------------- 字体 ---------------- */
    readonly property string fontFamily: "Microsoft YaHei"   // 中文主力字体
    readonly property string fontNum:    "Microsoft YaHei"   // 数字用同一字体，保证基线下沉一致

    /* ---------------- 背景色 ---------------- */
    readonly property color bgTop:        "#071A38"
    readonly property color bgMid:        "#04122A"
    readonly property color bgBottom:     "#02091A"

    /* ---------------- 面板 ---------------- */
    readonly property color panelTop:     "#0B2451"
    readonly property color panelBottom:  "#05122C"
    readonly property color panelSolid:   "#0A2049"
    readonly property color border:       "#1C4E92"           // 面板细边框
    readonly property color borderSoft:   "#143C71"
    readonly property color borderLight:  "#3FA9FF"           // 高亮边框（hover / 选中）

    /* ---------------- 文字 ---------------- */
    readonly property color textMain:     "#E8F4FF"           // 主标题 / 数值
    readonly property color textNormal:   "#C3DBF5"           // 正文
    readonly property color textSub:      "#7FA6D4"           // 次要说明
    readonly property color textDim:      "#4E7099"           // 刻度 / 占位

    /* ---------------- 强调色 ---------------- */
    readonly property color accent:       "#35C8FF"           // 青蓝：主强调
    readonly property color accent2:      "#2C7BFF"           // 深蓝：次强调
    readonly property color accent3:      "#7C5CFF"           // 紫：第三序列

    /* ---------------- 语义色（报警等级） ---------------- */
    readonly property color danger:       "#FF4B4B"           // 紧急
    readonly property color warn:         "#FFB020"           // 严重
    readonly property color caution:      "#FFE066"           // 警告
    readonly property color info:         "#4EA8FF"           // 提示 / 一般
    readonly property color ok:           "#2BE08A"           // 正常 / 在线

    /* ---------------- 图表 ---------------- */
    readonly property color gridLine:     "#123A6B"           // 图表网格
    readonly property color axisText:     "#5E86B4"           // 坐标轴文字
    readonly property var   seriesColors: ["#35C8FF", "#2C7BFF", "#7C5CFF", "#2BE08A", "#FFB020"]

    /* ---------------- 尺寸 ---------------- */
    readonly property int radius:        4
    readonly property int gap:           12
    readonly property int margin:        12
    readonly property int headerHeight:  72
}
