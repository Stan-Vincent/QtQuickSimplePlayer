import QtQuick
import QtQuick.Controls

/**
 * 歌单卡片标签组件
 * 用于展示歌单封面、标题和播放按钮，支持 normal/hoverd 两种状态的平滑过渡动画
 */
Rectangle {
    id: playListLable

    /** 文字颜色 */
    property string fontColor: "#000000"

    /** 正常状态下的背景色 */
    property string normalColor: "#FFFFFF"

    /** 悬停状态下的背景色 */
    property string hoverdColor: "#FFFFFF"

    /** 歌单标题文字 */
    property string text: ""

    /** 封面图片源路径 */
    property string imgSource: ""

    /** 内部播放按钮的别名引用 */
    property alias button: btn

    /** 封面图源尺寸别名 */
    property alias imgSourceSize: coverImg.sourceSize

    /** 各元素之间的间距 */
    property double spacing: 10

    /** 内边距 */
    property double padding: 15

    /** 标题字号 */
    property int fontSize: 11

    width: 100
    height: width * 1.3
    radius: 10

    /** 播放按钮被点击时触发 */
    signal btnClicked()

    /** 卡片区域被点击时触发 */
    signal clicked()

    /** 当前状态 */
    state: "normal"

    /** 状态定义：normal（正常）和 hoverd（鼠标悬停） */
    states: [
        State {
            name: "normal"
            PropertyChanges {
                target: playListLable
                color: normalColor
            }
            PropertyChanges {
                target: btn
                y: btn.parent.height            // 按钮移出底部
            }
            PropertyChanges {
                target: btn
                opacity: 0                      // 按钮隐藏
            }
        },
        State {
            name: "hoverd"
            PropertyChanges {
                target: playListLable
                color: hoverdColor
            }
            PropertyChanges {
                target: btn
                y: btn.parent.height - btn.height - padding  // 按钮上滑显示
            }
            PropertyChanges {
                target: btn
                opacity: 1                      // 按钮完全显示
            }
        }
    ]

    /** 状态切换过渡动画 */
    transitions: [
        Transition {
            from: "normal"
            to: "hoverd"
            ColorAnimation {
                target: playListLable
                property: "color"
                duration: 300
                easing.type: Easing.InOutQuart
            }
            PropertyAnimation {
                target: btn
                property: "y"
                duration: 300
                easing.type: Easing.InOutQuart
            }
            PropertyAnimation {
                target: btn
                property: "opacity"
                duration: 300
                easing.type: Easing.InOutQuart
            }
        },
        Transition {
            from: "hoverd"
            to: "normal"
            ColorAnimation {
                target: playListLable
                property: "color"
                duration: 300
                easing.type: Easing.InOutQuart
            }
            PropertyAnimation {
                target: btn
                property: "y"
                duration: 300
                easing.type: Easing.InOutQuart
            }
            PropertyAnimation {
                target: btn
                property: "opacity"
                duration: 300
                easing.type: Easing.InOutQuart
            }
        }
    ]

    /** 鼠标交互区域：控制悬停状态和点击信号 */
    MouseArea {
        width: parent.width
        height: parent.height
        hoverEnabled: true

        /** 点击时发出 clicked 信号 */
        onClicked: {
            parent.clicked()
        }

        /** 鼠标进入 -> 切换到 hoverd 状态 */
        onEntered: {
            parent.state = "hoverd"
        }

        /** 鼠标离开 -> 切换到 normal 状态 */
        onExited: {
             parent.state = "normal"
        }

        /** 圆角封面图片 */
        RoundImage {
            id: coverImg
            width: parent.width - padding*2
            height: width
            y: padding
            anchors.topMargin: padding
            anchors.horizontalCenter: parent.horizontalCenter
            source: playListLable.imgSource

            clip: true

            /** 悬浮在封面上的播放按钮 */
            QCToolTipButton {
                id: btn
                width: 50
                height: width
                x: parent.width - width - padding
                y: parent.height - height - padding
                scale: isHovred ? 1.1 : 1

                /** 点击时发出 btnClicked 信号 */
                onClicked: {
                    btnClicked()
                }

                /** 悬停缩放动画 */
                Behavior on scale {
                    ScaleAnimator {
                        target: playListLable
                        duration: 300
                        easing.type: Easing.InOutQuart
                    }
                }
            }
        }

        /** 歌单标题文字 */
        Text {
            width: parent.width - playListLable.padding*2
            height: parent.height - coverImg.height - spacing -  playListLable.padding
            anchors.top: coverImg.bottom
            anchors.topMargin: spacing
            anchors.horizontalCenter: parent.horizontalCenter
            elide: Text.ElideRight      // 超出部分显示省略号
            wrapMode: Text.Wrap         // 自动换行
            font.pointSize: fontSize
            text: playListLable.text
            color: fontColor
        }
    }
}
