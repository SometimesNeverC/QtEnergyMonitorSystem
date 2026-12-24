import QtQuick 2.15

/* ============================================================================
   AlarmTable.qml —— 实时报警信息表
   ----------------------------------------------------------------------------
   表头 + 虚拟化列表（ListView），行数据来自外部 rows 数组：
       { name, type, device, event, time, level }
   level 取值：紧急 / 严重 / 警告 / 提示 —— 决定徽标颜色。
   ========================================================================== */
Item {
    id: table

    property var rows: []
    property int rowHeight: 30

    /* 各列宽度占比（和表头共用，改一处两边都跟着变） */
    readonly property real c1: width * 0.245
    readonly property real c2: width * 0.095
    readonly property real c3: width * 0.195
    readonly property real c4: width * 0.185
    readonly property real c5: width * 0.155
    readonly property real c6: width * 0.075
    readonly property real c7: width * 0.050

    function levelColor(lv) {
        if (lv === "紧急") return Theme.danger;
        if (lv === "严重") return Theme.warn;
        if (lv === "警告") return Theme.caution;
        return Theme.info;
    }

    /* ---------------- 表头 ---------------- */
    Rectangle {
        id: headerRow
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 30
        color: "#10305F"
        opacity: 0.9

        Row {
            anchors.fill: parent
            anchors.leftMargin: 8

            Repeater {
                model: [
                    { t: "变配电所名称", w: table.c1 },
                    { t: "站点类型",     w: table.c2 },
                    { t: "设备名称",     w: table.c3 },
                    { t: "事件类型",     w: table.c4 },
                    { t: "报警时间",     w: table.c5 },
                    { t: "等级",         w: table.c6 },
                    { t: "操作",         w: table.c7 }
                ]

                Text {
                    width: modelData.w
                    height: headerRow.height
                    verticalAlignment: Text.AlignVCenter
                    text: modelData.t
                    color: "#8FC4F2"
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.bold: true
                }
            }
        }

        Rectangle {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: 1
            color: "#2A6BB4"
            opacity: 0.7
        }
    }

    /* ---------------- 数据行 ---------------- */
    ListView {
        id: list
        anchors.top: headerRow.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        clip: true
        model: table.rows
        boundsBehavior: Flickable.StopAtBounds

        delegate: Rectangle {
            width: list.width
            height: table.rowHeight
            color: rowHit.containsMouse ? "#143C74"
                 : (index % 2 === 0 ? "#0A1F43" : "transparent")
            opacity: index % 2 === 0 ? 0.55 : 1.0

            Row {
                anchors.fill: parent
                anchors.leftMargin: 8

                Text {
                    width: table.c1
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    text: modelData.name
                    color: Theme.textNormal
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }

                Text {
                    width: table.c2
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    text: modelData.type
                    color: Theme.textSub
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }

                Text {
                    width: table.c3
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    text: modelData.device
                    color: Theme.textSub
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }

                Text {
                    width: table.c4
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    text: modelData.event
                    color: Theme.textNormal
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }

                Text {
                    width: table.c5
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    text: modelData.time
                    color: "#7FA6D4"
                    font.family: Theme.fontNum
                    font.pixelSize: 11
                }

                /* 等级徽标 */
                Item {
                    width: table.c6
                    height: parent.height

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 40
                        height: 18
                        radius: 2
                        color: table.levelColor(modelData.level)
                        opacity: 0.16
                        border.width: 1
                        border.color: table.levelColor(modelData.level)
                    }

                    Text {
                        anchors.centerIn: parent
                        text: modelData.level
                        color: table.levelColor(modelData.level)
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        font.bold: true
                    }
                }

                /* 查看 */
                Text {
                    width: table.c7
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    text: "查看"
                    color: viewHit.containsMouse ? "#9FDFFF" : "#3C9BE0"
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.underline: viewHit.containsMouse

                    MouseArea {
                        id: viewHit
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                    }
                }
            }

            /* 行分隔线 */
            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: 1
                color: "#12345F"
                opacity: 0.5
            }

            MouseArea {
                id: rowHit
                anchors.fill: parent
                hoverEnabled: true
                z: -1
            }
        }
    }
}
