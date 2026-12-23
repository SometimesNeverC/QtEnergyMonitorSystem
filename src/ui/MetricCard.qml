import QtQuick 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: root

    property string label: ""
    property string value: ""
    property string unit: ""
    property string iconSource: ""
    property color valueColor: "#ffffff"

    color: "#0a2864"
    border.color: "#1d5db8"
    border.width: 1
    radius: 4

    RowLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 10

        Image {
            width: 34
            height: 34
            source: root.iconSource
            fillMode: Image.PreserveAspectFit
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Text {
                text: root.label
                color: "#8db4e8"
                font.pixelSize: 13
            }

            Row {
                spacing: 4

                Text {
                    text: root.value
                    color: "#ffffff"
                    font.pixelSize: 22
                    font.bold: true
                }

                Text {
                    text: root.unit
                    color: "#9fc3ee"
                    font.pixelSize: 12
                    anchors.baseline: parent.baseline
                }
            }
        }
    }
}
