// HeaderItem.qml
import QtQuick 2.15
import "../../qcComponent"
import "../../theme"
import "./pageMusicPlayList.js" as PagePlayListJS
import  "../../singletonComponent"

/*
    歌单列表页面 顶部组件
    包含歌单标题、分类筛选器（可展开/折叠的网格分类）
*/

Column {
    id: header
    width: parent.width - (musicPlayListPageListView.leftMargin + musicPlayListPageListView.rightMargin)
    height: PagePlayListJS.getAllHeight(children,spacing)
    anchors.horizontalCenter: parent.horizontalCenter
    spacing: 15

    // 初始化时加载歌单分类数据
    Component.onCompleted: {
        PagePlayListJS.setPlayListCat({})
    }

    // 标题区域：显示"歌单"及总数统计
    Item {
        id: playListInfoTitle
        width: parent.width
        height: children[0].height
        Row {
            width: parent.width
            height: children[0].height
            Column {
                width: parent.width
                height: PagePlayListJS.getAllHeight(children,spacing)
                spacing: 3
                anchors.verticalCenter: parent.verticalCenter
                Text {
                    width: contentWidth
                    height: contentHeight
                    font.pointSize: 18
                    text: "歌单"
                    color: "#FF" + thisTheme.fontColor
                }
                Text {
                    width: contentWidth
                    height: contentHeight
                    font.pointSize: 10
                    text: boutiquePlayListAllCount + " 精品歌单," + playListAllCount + " 歌单"
                    color: "#AF" + thisTheme.fontColor
                }
            }
        }
    }

    // 歌单分类选择区域
    Column {
        id: playListCatClassify
        property string activeName: "ACG"  // 当前激活的分类名
        property real contentItemWidth: 90   // 分类项宽度
        property real contentItemHeight: 35  // 分类项高度
        property bool isDropDown: true       // 是否折叠
        width: parent.width
        height: PagePlayListJS.getAllHeight(children,spacing)
        spacing: 10

        // 分类标题行：显示"歌单分类"和快捷标签
        Item {
           width: parent.width
           height: 35
           Row {
               id: playListCatClassifyTitle
               width: children[0].width + 30
               height: children[0].height
               anchors.verticalCenter: parent.verticalCenter
               spacing: 5
               Text {
                   width: contentWidth
                   height: contentHeight
                   anchors.verticalCenter: parent.verticalCenter
                   font.pointSize: 14
                   text: "歌单分类"
                   color: "#7F" + thisTheme.fontColor
               }
               // 折叠/展开按钮
               QCToolTipButton {
                   width: 30
                   height: width
                   anchors.verticalCenter: parent.verticalCenter
                   cursorShape: Qt.PointingHandCursor
                   rotation: playListCatClassify.isDropDown ? 0 : -90
                   iconSource: "qrc:/Images/dropDown.svg"
                   hovredColor: "#2F" + thisTheme.iconColor
                   iconColor: "#FF" + thisTheme.fontColor
                   onClicked: function (mouse) {
                       playListCatClassify.isDropDown = !playListCatClassify.isDropDown
                   }
                   Behavior on rotation {
                       RotationAnimation {
                           duration: 300
                           easing.type: Easing.InOutQuad
                       }
                   }
               }
           }

           // 快捷分类标签（如ACG、华语等）
           Item {
               id: headerSelectBar
               width: parent.width - playListCatClassifyTitle.width
               height: 30
               anchors.right: parent.right
               Row {
                   anchors.right: parent.right
                   spacing: 10
                   Repeater {
                       model: headerData.length
                       delegate: Rectangle {
                           property bool isHoverd: false
                           width: children[0].contentWidth + 20
                           height: children[0].contentHeight + 10
                           radius: width/2
                           color: headerData[index].name === activeCatName ?  "#2F" +thisTheme.iconColor : "#00000000"
                           Text {
                               anchors.centerIn: parent
                               font.pointSize: musicPlayListPage.fontSize - 1
                               font.bold: parent.isHoverd
                               text: headerData[index].name
                               color: if(headerData[index].name === activeCatName) return "#" +thisTheme.iconColor
                               else return "#"+ thisTheme.fontColor
                           }
                           MouseArea {
                               anchors.fill: parent
                               hoverEnabled: true
                               onClicked: {
                                   musicPlayListPage.activeCatName = headerData[index].name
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
           }
       }

        // 完整分类网格（可折叠/展开）
        ListView {
            interactive: false
            width: parent.width
            height: playListCatClassify.isDropDown ? 0 : contentHeight
            spacing: 15
            clip: true
            opacity: playListCatClassify.isDropDown ? 0 : 1
            model: playListCategories ? playListCategories.length : 0
            delegate: Item {
                width: playListCatClassify.width
                height:  gridCat.height
                Row {
                    width: parent.width
                    height: gridCat.height
                    spacing: 10

                    // 分类名称标签
                    Item {
                        id: classifyName
                        width: playListCatClassify.contentItemWidth
                        height: playListCatClassify.contentItemHeight
                        Rectangle {
                            width: children[0].width + 20
                            height: children[0].height + 10
                            anchors.verticalCenter: parent.verticalCenter
                            radius: width/2
                            color: "#00000000"
                            Text {
                                width: contentWidth
                                height: contentHeight
                                anchors.centerIn: parent
                                font.pointSize: fontSize
                                text: playListCategories[index].classifyName
                                color: "#7F" + thisTheme.fontColor
                            }
                        }
                    }

                    // 该分类下的具体标签网格
                    Grid {
                        id: gridCat
                        property var thisData: playListCategories ? playListCategories[gridCat.thisIndex].data : []
                        property real thisIndex: index
                        width: parent.width - classifyName.width - parent.spacing
                        height: rows * playListCatClassify.contentItemHeight
                        padding: 0
                        spacing: 0
                        columns: Math.floor(width / playListCatClassify.contentItemWidth )
                        rows: Math.ceil(gridCat.thisData.length / columns)
                        Repeater {
                            model: playListCategories ? gridCat.thisData.length : 0
                            delegate: Item {
                                property bool isHoverd: false
                                width: playListCatClassify.contentItemWidth
                                height: playListCatClassify.contentItemHeight
                                Rectangle {
                                    width: children[0].width + 20
                                    height: children[0].height + 10
                                    anchors.verticalCenter: parent.verticalCenter
                                    radius: width/2
                                    color: if(activeCatName === gridCat.thisData[index].name)
                                    return "#2F" + thisTheme.iconColor
                                    else return "#00000000"
                                    Text {
                                        width: contentWidth
                                        height: contentHeight
                                        anchors.centerIn: parent
                                        font.pointSize: fontSize
                                        font.bold: isHoverd
                                        text: gridCat.thisData[index].name
                                        color: if(activeCatName === gridCat.thisData[index].name)
                                        return "#FF" + thisTheme.iconColor
                                        else return "#" + thisTheme.fontColor
                                        // 点击切换分类
                                        MouseArea {
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: {
                                                musicPlayListPage.activeCatName = gridCat.thisData[index].name
                                            }
                                            onEntered: {
                                                isHoverd = true
                                            }
                                            onExited: {
                                                isHoverd = false
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // 折叠/展开动画
            Behavior on height {
                NumberAnimation {
                    property: "height"
                    duration: 300
                    easing.type: Easing.InOutQuad
                }
            }
            Behavior on opacity {
                NumberAnimation {
                    property: "opacity"
                    duration: 300
                    easing.type: Easing.InOutQuad
                }
            }
        }
    }
}
