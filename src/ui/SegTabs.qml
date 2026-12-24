import QtQuick 2.15

/* ============================================================================
   SegTabs.qml —— 分段切换按钮（近24小时 / 近7天 / 近30天）
   ========================================================================== */
Item {
    id: seg

    property var items: ["近24小时", "近7天", "近30天"]
    property int currentIndex: 0
    property color accentColor: Theme.accent

    signal selected(int index, string text)

    implicitHeight: 24
    implicitWidth: row.implicitWidth

    Row {
        id: row
        spacing: 4
        anchors.verticalCenter: parent.verticalCenter

        Repeater {
            model: seg.items

            Rectangle {
                width: 66
                height: 24
                radius: 3
                color: index === seg.currentIndex ? "#1E63B4" : "transparent"
                border.width: 1
                border.color: index === seg.currentIndex ? "#4FB8FF" : "#1E4C8C"

                Text {
                    anchors.centerIn: parent
                    text: modelData
                    color: index === seg.currentIndex ? "#D6F3FF" : Theme.textSub
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        seg.currentIndex = index;
                        seg.selected(index, modelData);
                    }
                }
            }
        }
    }
}
