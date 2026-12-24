import QtQuick 2.15

/* ============================================================================
   FilterBar.qml —— 仪表盘筛选栏
   ----------------------------------------------------------------------------
   对应需求：“支持按区域、设备类型、能源类型进行切换筛选”。
   右侧显示数据更新时间 + 刷新按钮，改筛选条件时会触发 filterChanged，
   主页面接住这个信号后重新取数（当前用假数据模拟）。
   ========================================================================== */
Item {
    id: fbar

    property string updatedAt: Qt.formatDateTime(new Date(), "HH:mm:ss")
    property string region: "全部区域"
    property string deviceType: "全部设备"
    property string energyType: "电"

    signal filterChanged()
    signal refreshRequested()

    implicitHeight: 46

    Rectangle {
        anchors.fill: parent
        radius: 3
        color: "#0A1E42"
        opacity: 0.9
        border.width: 1
        border.color: "#143C71"
    }

    /* 左侧：三个下拉框 */
    Row {
        anchors.left: parent.left
        anchors.leftMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        Dropdown {
            label: "区域"
            model: ["全部区域", "一号厂区", "二号厂区", "综合办公楼", "空压站"]
            onSelected: { fbar.region = text; fbar.filterChanged(); }
        }

        Dropdown {
            label: "设备类型"
            model: ["全部设备", "变压器", "配电柜", "光伏逆变器", "空压机", "照明回路"]
            onSelected: { fbar.deviceType = text; fbar.filterChanged(); }
        }

        Dropdown {
            label: "能源类型"
            model: ["电", "水", "天然气", "蒸汽"]
            onSelected: { fbar.energyType = text; fbar.filterChanged(); }
        }
    }

    /* 右侧：更新时间 + 刷新 */
    Row {
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "数据更新于 " + fbar.updatedAt
            color: Theme.textDim
            font.family: Theme.fontFamily
            font.pixelSize: 11
        }

        /* 刷新按钮 */
        Rectangle {
            width: 62
            height: 26
            radius: 3
            anchors.verticalCenter: parent.verticalCenter
            color: refreshHit.containsMouse ? "#17518F" : "#0E2B57"
            border.width: 1
            border.color: refreshHit.containsMouse ? "#4FB8FF" : "#20548F"

            Row {
                anchors.centerIn: parent
                spacing: 4

                GlyphIcon {
                    width: 12
                    height: 12
                    anchors.verticalCenter: parent.verticalCenter
                    kind: "refresh"
                    color: "#8FD6FF"
                    lineWidth: 1.8
                    rotation: refreshHit.containsMouse ? 90 : 0
                    Behavior on rotation { NumberAnimation { duration: 200 } }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "刷新"
                    color: "#8FD6FF"
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }
            }

            MouseArea {
                id: refreshHit
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    fbar.updatedAt = Qt.formatDateTime(new Date(), "HH:mm:ss");
                    fbar.refreshRequested();
                }
            }
        }
    }
}
