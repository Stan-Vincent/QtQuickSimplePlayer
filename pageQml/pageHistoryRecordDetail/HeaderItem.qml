// HeaderItem.qml
import QtQuick 2.15
import "../../qcComponent"
import "../../theme"
import "./pageHistoryRecordDetail.js" as PageHistoryRecordJS

/*
    最近播放 顶部筛选栏组件
    提供按日期/最近一周/最近一月等分类查看历史记录
*/

Item {
    width: historyRecordPageListView.width - 60
    height: children[0].height + 70
    anchors.horizontalCenter: parent.horizontalCenter

    Column {
        width: parent.width
        height: PageHistoryRecordJS.getAllHeight(children,spacing)
        anchors.top: parent.top
        anchors.topMargin: 30
        spacing: 20

        // 分类选择栏容器
        Rectangle {
            id: headerSelect
            radius: width/2
            color: "#0F" + thisTheme.iconColor
            Row {
                // 根据headerData生成分类选项
                Repeater {
                    model: ListModel {
                        Component.onCompleted: {
                            append(historyRecordPage.headerData)
                        }
                    }
                    delegate: headerSelectDelegate
                    // 根据内部子项计算容器宽高
                    onCountChanged: {
                        var w = 0
                        var h = 0
                        for(var i = 0; i < count;i++) {
                            w += itemAt(i).width
                            if(h < itemAt(i).height) {
                                h = itemAt(i).height
                            }
                        }
                        headerSelect.width = w
                        headerSelect.height = h
                    }
                }
            }
        }
    }

    // 分类选项按钮委托
    Component {
        id: headerSelectDelegate
        Rectangle {
            property bool isHoverd: false
            width: children[0].contentWidth + 35
            height: children[0].contentHeight + 25
            radius: width/2
            // 选中状态：深色主题色背景；悬停状态：浅色背景
            color: if(headerCurrent === index) return "#2F" + thisTheme.iconColor
            else if(isHoverd) return "#1F" + thisTheme.iconColor
            else return "#00000000"

            // 背景色过渡动画
            Behavior on color {
                ColorAnimation {
                    duration: 200
                    easing.type:  Easing.InOutQuad
                }
            }

            // 分类文本
            Text {
                font.pointSize: historyRecordPage.fontSize
                font.bold: historyRecordPage.headerCurrent  === index
                anchors.centerIn: parent
                text: headerText
                color: "#"+ thisTheme.fontColor
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onClicked: function (mouse){
                    forceActiveFocus()
                    headerCurrent = index
                }
                onEntered: {
                    parent.isHoverd = true
                }
                onExited: {
                    parent.isHoverd = false
                }
            }
        }
    }
}
