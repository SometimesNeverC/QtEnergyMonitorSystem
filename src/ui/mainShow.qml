import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15
import "qrc:/qml/components"

Rectangle {
    id:root
    color: "#020b24"
    property QtObject module: null

    //gradient 是控制矩形框的颜色渐变的
    //渐变色会跟COLOR的值起冲突最终图形的颜色只会取值一个
    //position的值为0到1之间
    gradient: Gradient {
        GradientStop { position: 0.0; color: "#041b4d" }
        GradientStop { position: 1.0; color: "#020b28" }
    }


    ColumnLayout{
        anchors.fill: root
        anchors.margins: 12
        spacing: 8

        //标题栏
        TitleBar{
            Layout.fillWidth: true
            Layout.preferredHeight: 64
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 520
            spacing: 12

            // 左侧：变电站
            Panel {
                Layout.preferredWidth: 2.6
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "变电站概述"
            }

            // 中间：地图 + 任务管理
            ColumnLayout {
                Layout.preferredWidth: 4.8
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10

                Rectangle {
                    Layout.preferredHeight: 4
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: "#071d52"
                    border.color: "#1769d1"
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: "地图区域预留"
                        color: "#6c93d6"
                        font.pixelSize: 20
                    }
                }

                TaskBar {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    Layout.fillHeight: true
                }
            }

            // 右侧：光伏站点概况
            Panel {
                Layout.preferredWidth: 2.6
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "光伏站点概况"
            }
        }


        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 280
            spacing: 10

            Panel {
                Layout.preferredWidth: 2.6
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "报警分析"
            }

            Panel {
                Layout.preferredWidth: 4.8
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "报警信息"
            }

            Panel {
                Layout.preferredWidth: 2.6
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "平台月报警统计"
            }
        }


    }

}
