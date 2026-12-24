import QtQuick 2.15

/* ============================================================================
   StatTile.qml —— 单个指标块（六边形图标 + 名称 + 数值 + 单位）
   ----------------------------------------------------------------------------
   效果图里 “当前总功率 533.42kW” 那一个个方块就是它。
   ========================================================================== */
Item {
    id: tile

    property string icon: "bolt"
    property string label: "实时功率"
    property string value: "533.42"
    property string unit: "kW"
    property color accentColor: Theme.accent
    property bool highlight: false       // 数值用强调色（用于重点指标）

    implicitHeight: 52

    /* 半透明底 + 细边框，让它从卡片背景里“浮”出来 */
    Rectangle {
        anchors.fill: parent
        radius: 3
        color: tile.highlight ? "#103163" : "#0C2450"
        opacity: 0.75
        border.width: 1
        border.color: tile.highlight ? "#2F79C8" : "#153C74"
    }

    Row {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        spacing: 8

        HexIcon {
            width: 34
            height: 34
            anchors.verticalCenter: parent.verticalCenter
            kind: tile.icon
            color: tile.accentColor
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1

            Text {
                text: tile.label
                color: Theme.textSub
                font.family: Theme.fontFamily
                font.pixelSize: 11
            }

            Row {
                spacing: 3

                Text {
                    id: valueText
                    text: tile.value
                    color: tile.highlight ? "#7FE3FF" : Theme.textMain
                    font.family: Theme.fontNum
                    font.pixelSize: 18
                    font.bold: true
                }

                Text {
                    text: tile.unit
                    color: Theme.textSub
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    anchors.bottom: valueText.bottom
                    anchors.bottomMargin: 3
                }
            }
        }
    }
}
