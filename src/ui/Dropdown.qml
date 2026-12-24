import QtQuick 2.15

/* ============================================================================
   Dropdown.qml —— 自绘下拉选择框
   ----------------------------------------------------------------------------
   为什么不用 QtQuick.Controls 的 ComboBox：Controls2 的深色皮肤要额外写一堆
   背景/指示器样式，而且会多一条插件依赖；这里 100 行左右就能做出贴合大屏
   风格的下拉框，配色、箭头、悬停态全在自己的掌控里。

   用法：
       Dropdown {
           label: "区域"
           model: ["全部区域", "一号厂区", "二号厂区"]
           onSelected: console.log(index, text)
       }
   ========================================================================== */
Item {
    id: dd

    property string label: "区域"
    property var model: []
    property int currentIndex: 0
    property bool expanded: false
    property color accentColor: Theme.accent

    readonly property string currentText: (model && model.length > currentIndex)
                                          ? model[currentIndex] : ""

    signal selected(int index, string text)

    implicitWidth: 152
    implicitHeight: 32

    /* ---------- 收起态的框 ---------- */
    Rectangle {
        id: box
        anchors.fill: parent
        radius: 3
        color: dd.expanded ? "#12407A" : "#0A2049"
        border.width: 1
        border.color: dd.expanded ? dd.accentColor : (hit.containsMouse ? "#2F79C8" : "#1E4C8C")

        Row {
            anchors.fill: parent
            anchors.leftMargin: 9
            anchors.rightMargin: 8
            spacing: 6

            Text {
                text: dd.label + "："
                color: Theme.textDim
                font.family: Theme.fontFamily
                font.pixelSize: 12
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: dd.currentText
                color: Theme.textMain
                font.family: Theme.fontFamily
                font.pixelSize: 12
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        GlyphIcon {
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 12
            height: 12
            kind: "chevron"
            color: dd.expanded ? dd.accentColor : Theme.textSub
            lineWidth: 1.8
            rotation: dd.expanded ? 180 : 0

            Behavior on rotation { NumberAnimation { duration: 140 } }
        }

        MouseArea {
            id: hit
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: dd.expanded = !dd.expanded
        }
    }

    /* ---------- 展开的菜单 ---------- */
    Rectangle {
        id: menu
        visible: dd.expanded
        width: dd.width
        height: Math.min(list.contentHeight + 8, 190)
        y: dd.height + 4
        z: 999
        radius: 3
        color: "#0B2450"
        border.width: 1
        border.color: "#2F79C8"

        ListView {
            id: list
            anchors.fill: parent
            anchors.margins: 4
            clip: true
            model: dd.model
            boundsBehavior: Flickable.StopAtBounds

            delegate: Rectangle {
                width: list.width
                height: 28
                radius: 2
                color: (index === dd.currentIndex) ? "#1A4E8E"
                     : (rowHit.containsMouse ? "#123A6E" : "transparent")

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    color: (index === dd.currentIndex) ? "#9FDFFF" : Theme.textNormal
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                }

                MouseArea {
                    id: rowHit
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        dd.currentIndex = index;
                        dd.expanded = false;
                        dd.selected(index, modelData);
                    }
                }
            }
        }
    }
}
