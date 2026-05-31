import QtQuick 2.12
import QtQuick.Controls 2.15
import Qt5Compat.GraphicalEffects
import "../theme"
import "../singletonComponent"

/**
 * 新建歌单弹出框组件
 * 允许用户输入歌单名称并创建新的歌单
 */
Popup {
    id: control

    /** 确认创建信号 */
    signal confirm()

    /** 取消创建信号 */
    signal cancel()

    width: 400
    height: 180
    modal: true           // 模态对话框
    anchors.centerIn: parent
    closePolicy: Popup.NoAutoClose  // 不自动关闭

    /** 背景模糊遮罩层 */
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

    /** 弹出框内容区域 */
    contentItem: Item {
        Column {
            width: parent.width
            height: parent.height
            spacing: 20
            padding: 15

            /** 标题 */
            Item {
                width: parent.width - parent.padding*2
                height: children[0].height
                Text {
                    height: contentHeight
                    anchors.horizontalCenter: parent.horizontalCenter
                    font.pointSize: 14
                    text: "新建歌单"
                }
            }

            /** 歌单名称输入区域 */
            Rectangle {
                width: parent.width - parent.padding *2
                height: 30
                anchors.horizontalCenter: parent.horizontalCenter
                radius: 8
                color: "#" + ThemeManager.theme.backgroundColor

                /** 文本输入框 */
                TextField {
                    id: nameTextField
                    property Popup popup: Popup {
                        width: 0
                        height: 0
                        closePolicy: Popup.CloseOnPressOutsideParent
                    }
                    focus: popup.visible
                    width: parent.width - 10
                    height: contentHeight+5
                    anchors.centerIn: parent
                    placeholderText: "请输入歌单标题"
                    text: ""
                    font.pointSize: 12
                    color: "#"+ ThemeManager.theme.fontColor
                    background: Rectangle {
                        color: "#00000000"
                        border.width: 0
                    }
                    onPressed: {
                        popup.open()
                    }
                }
            }

            /** 确定/取消按钮行 */
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 15

                /** 添加按钮 */
                Rectangle {
                    width: 80
                    height: 40
                    radius: 10
                    color: "#"+ThemeManager.theme.iconColor_2
                    Text {
                        text: "添加"
                        font.pointSize: 12
                        anchors.centerIn: parent
                        color: "#"+ThemeManager.theme.fontColor
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            MyPlayListManager.addPlayList({name: nameTextField.text})
                            control.close()
                            control.destroy()
                            control.confirm()
                        }
                    }
                }

                /** 取消按钮 */
                Rectangle {
                    width: 80
                    height: 40
                    radius: 10
                    color: "#"+ThemeManager.theme.iconColor_2
                    Text {
                        text: "取消"
                        font.pointSize: 12
                        anchors.centerIn: parent
                        color: "#"+ThemeManager.theme.fontColor
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            control.close()
                            control.destroy()
                            control.cancel()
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
            anchors.rightMargin: 2
            anchors.top: parent.top
            anchors.topMargin: 2
            color: if(isHoverd) return "#1F"+ ThemeManager.theme.iconColor
                   else return "#00000000"

            /** 两条旋转矩形构成 X 图标 */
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
                    control.cancel()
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
