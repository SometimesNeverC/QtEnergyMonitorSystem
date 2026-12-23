import QtQuick 2.15
import QtQuick.Layouts 1.15

//时间、位置、标题
Rectangle{
    id: root

    property string time: ""
    property string address: ""

    RowLayout{

        Text {
            id: time
            text: qsTr(root.time + " " +root.address)
            font.pixelSize: 14
            color: "#91b8e9"
            horizontalAlignment: Text.AlignLeft
        }

        Text {
            id: titleName
            text: qsTr("能源监控系统")
            font.pixelSize: 30
            color: "white"
            horizontalAlignment: Text.AlignHCenter
        }

    }

}
