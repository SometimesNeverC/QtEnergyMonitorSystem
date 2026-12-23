import QtQuick 2.15
import QtQuick.Layouts 1.15

//全局外部线条
Rectangle {
    id: root

    property string title: ""
    property string iconSource: ""

    color: "#071c4c"
    border.color: "#1559bd"
    border.width: 1
    radius: 4

    // 内描边，用来模拟科技感
    Rectangle {
        anchors.fill: parent
        anchors.margins: 2
        color: "transparent"
        border.color: "#1c4d9c"
        border.width: 1
        radius: 3
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Image {
                width: 18
                height: 18
                source: root.iconSource
                fillMode: Image.PreserveAspectFit
                visible: root.iconSource.length > 0
            }

            Text {
                text: root.title
                color: "#d8ecff"
                font.pixelSize: 16
                font.bold: true
            }

            Item {
                Layout.fillWidth: true
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // 具体内容由外部放入
            // 也可以改成 default property alias content: contentItem
        }
    }
}
