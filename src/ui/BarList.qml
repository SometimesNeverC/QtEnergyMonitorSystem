import QtQuick 2.15

/* ============================================================================
   BarList.qml —— 横向条形排行（报警等级分布 / 分项能耗）
   ----------------------------------------------------------------------------
   items 传入 [{ label, value, color }]，条长按最大值归一化，
   入场时用 prog 从 0 长到 1。
   ========================================================================== */
Item {
    id: bl

    property var items: []
    property int labelWidth: 48
    property int valueWidth: 52
    property real prog: 0

    readonly property real maxAll: {
        var m = 0;
        for (var i = 0; i < items.length; ++i)
            if (items[i].value > m) m = items[i].value;
        return m > 0 ? m : 1;
    }

    readonly property real totalAll: {
        var t = 0;
        for (var i = 0; i < items.length; ++i) t += items[i].value;
        return t > 0 ? t : 1;
    }

    Column {
        anchors.fill: parent
        spacing: 0

        Repeater {
            model: bl.items

            Item {
                width: bl.width
                height: bl.height / Math.max(1, bl.items.length)

                Text {
                    id: lab
                    width: bl.labelWidth
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.label
                    color: Theme.textNormal
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                }

                Text {
                    id: val
                    width: bl.valueWidth
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignRight
                    text: modelData.value + "  (" + (modelData.value / bl.totalAll * 100).toFixed(1) + "%)"
                    color: modelData.color
                    font.family: Theme.fontNum
                    font.pixelSize: 11
                }

                Rectangle {
                    id: track
                    anchors.left: lab.right
                    anchors.leftMargin: 8
                    anchors.right: val.left
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    height: 7
                    radius: 3.5
                    color: "#0D2751"

                    Rectangle {
                        width: track.width * (modelData.value / bl.maxAll) * bl.prog
                        height: parent.height
                        radius: 3.5
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: modelData.color }
                            GradientStop { position: 1.0; color: Qt.lighter(modelData.color, 1.35) }
                        }

                        // 末端高亮点
                        Rectangle {
                            width: 7; height: 7; radius: 3.5
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            color: "#FFFFFF"
                            opacity: 0.85
                        }
                    }
                }
            }
        }
    }
}
