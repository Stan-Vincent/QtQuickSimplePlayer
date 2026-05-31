import QtQuick 2.12
import QtQuick.Controls 2.15
import Qt5Compat.GraphicalEffects
import "../theme"
import "../singletonComponent"

/**
 * 选择添加歌单弹出框组件
 * 将音乐添加到指定歌单，展示所有可用歌单列表供用户选择
 */
Popup {
    id: control

    /** 要添加到歌单的音乐信息 */
    property var musicInfo: null

    width: 500
    height: 500
    modal: true
    padding: 0
    anchors.centerIn: parent
    closePolicy: Popup.NoAutoClose

    /** 背景模糊遮罩 */
    Overlay.modal: Rectangle {
        GaussianBlur {
            anchors.fill: parent
            radius: 8
            source: control.parent
        }
    }

    /** 弹出框背景（含颜色叠加和阴影） */
    background: Item {
        Rectangle {
            id: popupBackground
            anchors.fill: parent
            radius: 8
            color: "#" + ThemeManager.theme.backgroundColor
            ColorOverlay {
                anchors.fill: parent
                source: parent
                color: "#1F" + ThemeManager.theme.iconColor
            }
        }
        DropShadow {
            z: -1
            width: popupBackground.width
            height: popupBackground.height
            horizontalOffset: 1
            verticalOffset: 3
            radius: 8.0
            color: "#2F000000"
            source: popupBackground
        }
    }

    /** 弹出框内容 */
    contentItem: Column {
        /** 头部区域：标题 + 新建歌单入口 + 关闭按钮 */
        Item {
            id: header
            width: parent.width
            height: 150
            anchors.horizontalCenter: parent.horizontalCenter

            Column {
                width: parent.width
                height: titleText.height + 80
                padding: 0
                topPadding: 10
                leftPadding: 10
                rightPadding: 10

                /** 标题 "选择歌单" */
                Item {
                    id: titleText
                    width: parent.width - parent.leftPadding - parent.rightPadding
                    height: 60
                    Text {
                        height: contentHeight
                        anchors.centerIn: parent
                        font.pointSize: 14
                        text: "选择歌单"
                        color: "#"+ ThemeManager.theme.fontColor
                    }
                }

                /** 新建歌单入口 */
                Rectangle {
                    width: control.width
                    height: 80
                    radius: 6
                    color: "#00000000"

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        hoverEnabled: true

                        /** 点击创建新的歌单组件 */
                        onClicked: {
                            let cmp = Qt.createComponent("QCCreatePlayListPopup.qml")
                            if(cmp.status === Component.Ready) {
                                cmp = cmp.createObject(windowPage)
                                cmp.open()
                            }
                        }

                        Row {
                            width: parent.width
                            height: parent.height
                            anchors.horizontalCenter: parent.horizontalCenter
                            spacing: 5

                            /** 加号图标 */
                            Rectangle {
                                id: img
                                width: parent.height - 10
                                height: width
                                color: "#6f6f6f"

                                Rectangle {
                                    width: 2
                                    height: parent.height *.6
                                    x: (parent.width - width) / 2
                                    y: (parent.height - height) / 2
                                }
                                Rectangle {
                                    width: parent.height *.6
                                    height: 2
                                    x: (parent.width - width) / 2
                                    y: (parent.height - height) / 2
                                }
                            }

                            /** 新建歌单文字 */
                            Column {
                                width: parent.width - img.width
                                anchors.verticalCenter: img.verticalCenter
                                Text {
                                    font.pointSize: 10
                                    text: "新建歌单"
                                    color: "#"+ ThemeManager.theme.fontColor
                                }
                            }
                        }
                    }
                }
            }

            /** 右上角关闭按钮（X 形状） */
            Rectangle {
                property bool isHoverd: false
                width: 35
                height: width
                radius: 100
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.topMargin: 5
                color: if(isHoverd) return "#1F"+ ThemeManager.theme.iconColor
                       else return "#00000000"

                Rectangle {
                    width: parent.width / 2
                    height: 3
                    border.color: "#"+ ThemeManager.theme.iconColor
                    anchors.centerIn: parent
                    rotation: 45
                    color: "#"+ ThemeManager.theme.iconColor
                }
                Rectangle {
                    width: parent.width / 2
                    height: 3
                    border.color: "#"+ ThemeManager.theme.iconColor
                    anchors.centerIn: parent
                    rotation: -45
                    color: "#"+ ThemeManager.theme.iconColor
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        control.close()
                        control.destroy()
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

        /** 歌单列表 */
        ListView {
            width: parent.width
            height: parent.height - header.height
            clip: true

            /** 歌单数据模型 */
            model: MyPlayListManager.data

            delegate: listviewDelegate

            /** 自定义垂直滚动条 */
            QCScrollBar.vertical: QCScrollBar {
                handleNormalColor: "#1F" + ThemeManager.theme.iconColor
            }
        }
    }

    /** 歌单列表项组件 */
    Component {
        id: listviewDelegate
        Rectangle {
            property bool isHoverd: false
            width: control.width
            height: 80
            color: if(isHoverd) return "#1F"+ ThemeManager.theme.iconColor
            else return "#00000000"

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true

                /** 点击将音乐添加到该歌单 */
                onClicked: {
                    MyPlayListManager.addMusic(index,control.musicInfo)
                    control.close()
                    control.destroy()
                }

                onEntered: {
                    parent.isHoverd = true
                }
                onExited: {
                    parent.isHoverd = false
                }

                /** 歌单项内容布局 */
                Row {
                    width: parent.width - 20
                    height: parent.height
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 5

                    /** 歌单封面 */
                    RoundImage {
                        id: img
                        width: parent.height - 10
                        height: width
                        radius: 5
                        anchors.verticalCenter: parent.verticalCenter
                        source: MyPlayListManager.data[index].coverImgMode === "0" ?
                                MyPlayListManager.data[index].coverImg+ "?thumbnail=" + 80 + "y" + 80 :
                                MyPlayListManager.data[index].userCoverImg
                    }

                    /** 歌单名称 */
                    Column {
                        width: parent.width - img.width
                        anchors.verticalCenter: img.verticalCenter
                        Text {
                            font.pointSize: 10
                            text: MyPlayListManager.data[index].name
                            color: "#"+ ThemeManager.theme.fontColor
                        }
                    }
                }
            }
        }
    }
}
