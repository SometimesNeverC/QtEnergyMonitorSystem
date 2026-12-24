import QtQuick 2.15

/* ============================================================================
   HeaderBar.qml —— 顶部系统状态栏
   ----------------------------------------------------------------------------
   左：日期时间 + 所在城市
   中：系统大标题（带发光描边 + 两侧渐隐装饰线）
   右：系统在线状态灯 + 全局告警指示灯（脉冲红点）+ 两个圆形图标按钮
   —— 对应需求 2.1 “顶部为全局告警指示灯与系统状态栏”
   ========================================================================== */
Item {
    id: bar

    property string cityName: "成都市"
    property string clockText: Qt.formatDateTime(new Date(), "yyyy-MM-dd HH:mm:ss")
    property int alarmCount: 3
    property bool systemOnline: true

    height: Theme.headerHeight

    /* 秒级时钟 */
    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: bar.clockText = Qt.formatDateTime(new Date(), "yyyy-MM-dd HH:mm:ss")
    }

    /* ---------- 背景 ---------- */
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#0B2E66" }
            GradientStop { position: 0.55; color: "#071B3E" }
            GradientStop { position: 1.0; color: "#05122B" }
        }
    }

    /* 顶部一道亮线 */
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.00; color: "#00000000" }
            GradientStop { position: 0.50; color: "#4FB8FF" }
            GradientStop { position: 1.00; color: "#00000000" }
        }
        opacity: 0.8
    }

    /* 底部渐隐分隔线 */
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 2
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.00; color: "#00000000" }
            GradientStop { position: 0.20; color: "#1D63B8" }
            GradientStop { position: 0.50; color: "#5AC8FF" }
            GradientStop { position: 0.80; color: "#1D63B8" }
            GradientStop { position: 1.00; color: "#00000000" }
        }
        opacity: 0.85
    }

    /* ---------- 中间标题 ---------- */
    Text {
        id: title
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -3
        text: "能源监测管理系统"
        color: "#EAF8FF"
        font.family: Theme.fontFamily
        font.pixelSize: 27
        font.bold: true
        font.letterSpacing: 5
        style: Text.Outline
        styleColor: "#2E9BE8"
    }

    Text {
        anchors.top: title.bottom
        anchors.topMargin: -2
        anchors.horizontalCenter: parent.horizontalCenter
        text: "ENERGY  MONITORING  SYSTEM"
        color: "#4E8FC4"
        font.family: "Arial"
        font.pixelSize: 8
        font.letterSpacing: 3
        opacity: 0.85
    }

    /* 标题两侧的装饰渐隐线 */
    Rectangle {
        height: 1
        width: Math.min(170, (bar.width - title.width) / 2 - 40)
        anchors.right: title.left
        anchors.rightMargin: 26
        anchors.verticalCenter: title.verticalCenter
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#00000000" }
            GradientStop { position: 1.0; color: "#4FB8FF" }
        }
        opacity: 0.8
    }
    Rectangle {
        height: 1
        width: Math.min(170, (bar.width - title.width) / 2 - 40)
        anchors.left: title.right
        anchors.leftMargin: 26
        anchors.verticalCenter: title.verticalCenter
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#4FB8FF" }
            GradientStop { position: 1.0; color: "#00000000" }
        }
        opacity: 0.8
    }

    /* ---------- 左侧：时间 / 城市 ---------- */
    Row {
        anchors.left: parent.left
        anchors.leftMargin: 18
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        Text {
            text: bar.clockText
            color: Theme.textNormal
            font.family: "Consolas"
            font.pixelSize: 13
            anchors.verticalCenter: parent.verticalCenter
        }

        Rectangle {
            width: 1
            height: 14
            color: "#2A5E9E"
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            text: bar.cityName
            color: Theme.textSub
            font.family: Theme.fontFamily
            font.pixelSize: 13
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    /* ---------- 右侧：状态 + 告警 + 按钮 ---------- */
    Row {
        anchors.right: parent.right
        anchors.rightMargin: 18
        anchors.verticalCenter: parent.verticalCenter
        spacing: 14

        /* 系统运行状态 */
        Row {
            spacing: 6
            anchors.verticalCenter: parent.verticalCenter

            Item {
                width: 8
                height: 8
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    anchors.centerIn: parent
                    width: 8; height: 8; radius: 4
                    color: bar.systemOnline ? Theme.ok : Theme.danger
                }
                // 呼吸光晕：scale 在 1 → 2.6 之间来回，透明度压暗形成光晕
                Rectangle {
                    anchors.centerIn: parent
                    width: 8; height: 8; radius: 4
                    color: bar.systemOnline ? Theme.ok : Theme.danger
                    opacity: 0.30

                    SequentialAnimation on scale {
                        running: true
                        loops: Animation.Infinite
                        PropertyAnimation { from: 1.0; to: 2.6; duration: 1300; easing.type: Easing.OutQuad }
                        PropertyAnimation { from: 2.6; to: 1.0; duration: 0 }
                    }
                }
            }

            Text {
                text: bar.systemOnline ? "系统在线" : "系统离线"
                color: bar.systemOnline ? Theme.ok : Theme.danger
                font.family: Theme.fontFamily
                font.pixelSize: 13
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        Rectangle {
            width: 1
            height: 16
            color: "#2A5E9E"
            anchors.verticalCenter: parent.verticalCenter
        }

        /* 全局告警指示灯 */
        Row {
            spacing: 6
            anchors.verticalCenter: parent.verticalCenter

            Item {
                width: 10
                height: 10
                anchors.verticalCenter: parent.verticalCenter

                // 静态光晕
                Rectangle {
                    anchors.centerIn: parent
                    width: 10; height: 10; radius: 5
                    color: Theme.danger
                    opacity: 0.35
                    scale: 2.0
                }
                // 呼吸闪烁的核心点
                Rectangle {
                    anchors.centerIn: parent
                    width: 10; height: 10; radius: 5
                    color: Theme.danger

                    SequentialAnimation on opacity {
                        running: true
                        loops: Animation.Infinite
                        NumberAnimation { from: 1.0; to: 0.25; duration: 850; easing.type: Easing.InOutQuad }
                        NumberAnimation { from: 0.25; to: 1.0; duration: 850; easing.type: Easing.InOutQuad }
                    }
                }
            }

            Text {
                text: "全局告警 " + bar.alarmCount
                color: Theme.textMain
                font.family: Theme.fontFamily
                font.pixelSize: 13
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        /* 圆形图标按钮 */
        Repeater {
            model: ["bell", "refresh"]

            Item {
                width: 26
                height: 26
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: hit.containsMouse ? "#174C8C" : "#0C2851"
                    border.width: 1
                    border.color: hit.containsMouse ? "#4FB8FF" : "#1C4E92"
                }

                GlyphIcon {
                    anchors.centerIn: parent
                    width: 14
                    height: 14
                    kind: modelData
                    color: hit.containsMouse ? "#9FDFFF" : Theme.textSub
                    lineWidth: 1.5
                }

                MouseArea {
                    id: hit
                    anchors.fill: parent
                    hoverEnabled: true
                }
            }
        }
    }
}
