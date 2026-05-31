//PageEditMyPlayListDetail.qml
import QtQuick
import QtQuick.Controls
import Qt.labs.platform
import "../theme"
import "../qcComponent"
import "../"
/*
    编辑我的歌单详情页
    提供歌单名称、简介的编辑功能，以及封面图片的自定义选择
*/
Item {
    id: editMyPlayListDetail
    // 原始歌单信息（需要被编辑的对象）
    property var playListInfo: null
    // 编辑中的歌单信息副本（用于暂存修改）
    property var playListInfo_2: null
    // 当前主题对象
    property QCTheme thisTheme: ThemeManager.theme
    // 字体大小
    property int fontSize: 12
    width: parent.width
    height: parent.height

    // 当歌单信息传入时，初始化封面、名称和简介的显示
    onPlayListInfoChanged: {
        // 根据封面模式选择远程封面或用户自定义封面
        coverImage.source = playListInfo.coverImgMode === "0" ?
                    playListInfo.coverImg + "?thumbnail=" + 200 + "y" + 200 :
                    playListInfo.userCoverImg

        nameTextField.text = playListInfo.name
        descriptionTextField.text = playListInfo.description
    }

    // 文件选择对话框：用于选择自定义封面图片
    FileDialog {
        id: fileDialog
        nameFilters: ["图片 (*.jpg *.png)"]

        // 选择文件后将封面模式设为自定义，并更新封面显示
        onAccepted: {
            playListInfo_2.coverImgMode = "1"
            coverImage.source = fileDialog.file
            console.log("PageEditMyPlayListDetail.qml: 选择图片路径：" + fileDialog.file)
        }
    }

    // 主布局：垂直排列编辑表单
    Column {
        width: 800
        height: 400
        padding: 30
        // 页面标题
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignLeft
            font.pointSize: 18
            font.family: "黑体"
            elide: Text.ElideRight
            text: "编辑歌单信息"
            color: "#"+ thisTheme.fontColor
        }
        // 编辑区域：左侧文本编辑 + 右侧封面预览
        Row {
            width: parent.width - parent.leftPadding - parent.rightPadding
            spacing: 15
            padding: 15
            // 左侧文本编辑栏
            Column {
                width: parent.width - coverImage.width - parent.spacing*2 - parent.padding *2
                height: 240
                spacing: 10
                padding: 0
                // 歌单名编辑行
                Row {
                    width: 480
                    height: 30
                    spacing: 5

                    // 标签：歌单名
                    Text {
                        width: 60
                        height: contentHeight
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        font.pointSize: fontSize
                        font.family: "黑体"
                        elide: Text.ElideRight
                        text: "歌单名:"
                        color: "#"+ thisTheme.fontColor
                    }

                    // 名称输入框
                    Rectangle {
                        width: 400
                        height: 30
                        color: "#2F"+ thisTheme.iconColor
                        radius: 8
                        Row {
                            width: parent.width - 15
                            height: parent.height - 15
                            anchors.centerIn: parent
                            // 文本输入字段
                            TextField {
                                id: nameTextField
                                // 使用不可见 Popup 控制焦点（技巧：让 TextField 在弹出时获取焦点）
                                property Popup popup: Popup {
                                    width: 0
                                    height: 0
                                    closePolicy: Popup.CloseOnPressOutsideParent
                                }
                                focus: popup.visible
                                width: parent.width - nameTextCount.width - 10
                                text: ""
                                // 最大长度 50 字符
                                maximumLength: 50
                                anchors.verticalCenter: parent.verticalCenter
        //                                    validator: RegularExpressionValidator {regularExpression: /^.{1,50}$/ }
                                font.pointSize: 12
                                color: "#"+ thisTheme.fontColor
                                background: Rectangle {
                                    color: "#00000000"
                                    border.width: 0
                                }

                                onTextChanged: {

                                }
                                // 点击时弹出 Popup（使 TextField 获得焦点并可输入）
                                onPressed: {
                                    popup.open()
                                }
                            }
                            // 字符计数显示：当前输入数/50
                            Text {
                                id: nameTextCount
                                anchors.verticalCenter: parent.verticalCenter
                                horizontalAlignment: Text.AlignRight
                                font.pointSize: fontSize
                                font.family: "黑体"
                                elide: Text.ElideRight
                                text: nameTextField.text.length+ "/50"
                                color: "#AF"+ thisTheme.fontColor
                            }
                        }
                    }

                }
                // 歌单简介编辑行
                Row {
                    width: 480
                    height: 200
                    spacing: 5
                    // 标签：歌单简介
                    Text {
                        width: 60
                        height: contentHeight
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        font.pointSize: fontSize
                        font.family: "黑体"
                        elide: Text.ElideRight
                        text: "歌单名:"
                        color: "#"+ thisTheme.fontColor
                    }
                    // 简介输入框
                    Rectangle {
                        width: 400
                        height: parent.height
                        color: "#2F"+ thisTheme.iconColor
                        radius: 8
                        Item {
                            width: parent.width - 15
                            height: parent.height - 15
                            anchors.centerIn: parent
                            // 多行文本输入字段
                            TextField {
                                id: descriptionTextField
                                // 使用不可见 Popup 控制焦点
                                property Popup popup: Popup {
                                    width: 0
                                    height: 0
                                    closePolicy: Popup.CloseOnPressOutsideParent
                                }
                                focus: popup.visible
                                width: parent.width
                                height: parent.height - descriptionTextCount.height
                                text: ""
                                // 最大长度 500 字符
                                maximumLength: 500
                                // 允许自动换行
                                wrapMode: Text.WrapAnywhere
//                                validator: RegularExpressionValidator {regularExpression: /^.{1,50}$/ }
                                font.pointSize: 12
                                color: "#"+ thisTheme.fontColor
                                background: Rectangle {
                                    color: "#00000000"
                                    border.width: 0
                                }

                                onTextChanged: {

                                }
                                // 点击时弹出 Popup（使 TextField 获得焦点并可输入）
                                onPressed: {
                                    popup.open()
                                }
                            }
                            // 字符计数显示：当前输入数/500
                            Text {
                                id: descriptionTextCount
                                width: parent.width
                                anchors.top: descriptionTextField.bottom
                                height: contentHeight
                                horizontalAlignment: Text.AlignRight
                                font.pointSize: fontSize
                                font.family: "黑体"
                                elide: Text.ElideRight
                                text: descriptionTextField.text.length+ "/500"
                                color: "#AF"+ thisTheme.fontColor
                            }

                        }


                    }

                }

            }
            // 右侧封面编辑区域
            Column {
                width: 180
                height: width
                spacing: 10
                // 封面图片预览（圆形裁剪）
                RoundImage {
                    id: coverImage
                    width: 180
                    height: width
                    radius: 6
                }
                // 选择封面 / 恢复默认 按钮行
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 10
                    // "选择图片"按钮：打开文件选择对话框
                    Rectangle {
                        width: children[0].contentWidth + 30
                        height: children[0].contentHeight + 20
                        radius: 10
                        color: "#"+ ThemeManager.theme.iconColor_2
                        Text {
                            text: "选择图片"
                            font.pointSize: 12
                            anchors.centerIn: parent
                            color: "#"+ ThemeManager.theme.fontColor
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                fileDialog.open()

                            }
                        }
                    }
                    // "默认"按钮：恢复为歌单的默认封面
                    Rectangle {
                        width: children[0].contentWidth + 30
                        height: children[0].contentHeight + 20
                        radius: 10
                        color: "#"+ ThemeManager.theme.iconColor_2
                        Text {
                            text: "默认"
                            font.pointSize: 12
                            anchors.centerIn: parent
                            color: "#"+ ThemeManager.theme.fontColor
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                // 将封面模式设为默认（远程封面）
                                playListInfo_2.coverImgMode = "0"
                                coverImage.source = playListInfo.coverImg

                            }
                        }
                    }
                }
            }
        }

        // 底部操作按钮：添加（保存）和取消
        Row {
            height: 80
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 15
            // "添加"按钮：保存编辑的歌单信息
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
                        // 将编辑后的信息写回原始歌单对象
                        playListInfo.coverImgMode = playListInfo_2.coverImgMode
                        if(playListInfo.coverImgMode === "1") {
                            playListInfo.userCoverImg = coverImage.source
                        }
                        playListInfo.name = nameTextField.text
                        playListInfo.description = descriptionTextField.text
                        // 通知 MyPlayListManager 保存到本地文件
                        MyPlayListManager.updateDataValue()
                        // 返回到歌单详情页并刷新显示
                        var l = leftBar , r = rightContent
                        l.thisQml = ""
                        l.thisBtnText = ""
                        r.thisQml = "pageQml/PageMyMusicPlayListDetail.qml"
                        r.item.playListInfo = playListInfo

                    }
                }
            }
            // "取消"按钮：放弃修改，返回歌单详情页
            Rectangle {
                width: 80
                height: 40
                radius: 10
                color: "#"+ ThemeManager.theme.iconColor_2
                Text {
                    text: "取消"
                    font.pointSize: 12
                    anchors.centerIn: parent
                    color: "#"+ ThemeManager.theme.fontColor
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        // 直接返回到歌单详情页，不保存任何修改
                        var l = leftBar , r = rightContent
                        l.thisQml = ""
                        l.thisBtnText = ""
                        r.thisQml = "pageQml/PageMyMusicPlayListDetail.qml"
                        r.item.playListInfo = playListInfo

                    }
                }
            }

        }


    }

}
