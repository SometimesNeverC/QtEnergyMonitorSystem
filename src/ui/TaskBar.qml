import QtQuick 2.15
import QtQuick.Layouts 1.15

//任务管理栏
Rectangle{
    id:root

    property string label: ""
    property string value: ""
    property color valueColor: "#ffffff"

    color: "#082156"
    border.color: "#1a57ad"
    border.width: 1
    radius: 3

    ColumnLayout{
        Layout.fillWidth: true
        Layout.fillHeight: true
        anchors.centerIn: root
        spacing: 8

        Text{
            text: root.value
            color: root.valueColor
            font.pixelSize: 26
            font.bold: true
            horizontalAlignment: Text.AlignHCenter

        }
        Text{
            text: root.label
            color: "#91b8e9"
            font.pixelSize: 14
            horizontalAlignment: Text.AlignHCenter
        }

    }
}
