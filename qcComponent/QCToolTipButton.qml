import QtQuick
import QtQuick.Controls

/**
 * 带提示文字的工具栏按钮组件
 * 继承自 MouseArea，集成了图标显示、悬停高亮和延迟提示框功能
 */
MouseArea {
    id: qcTipBtn

    /** 提示框对象的别名引用 */
    property alias toolTip: toolTip

    /** 是否处于悬停状态 */
    property bool isHovred: false

    /** 是否处于高亮状态 */
    property bool isHighlight: false

    /** 按钮默认背景颜色 */
    property string color: "#00000000"

    /** 按钮悬停时的背景颜色 */
    property string hovredColor: ""

    /** 图标源文件路径 */
    property string iconSource: "qrc:/Images/prePlayer.svg"

    /** 图标颜色 */
    property string iconColor: ""

    /** 提示文字内容 */
    property string text: ""

    width: 30
    height: width

    hoverEnabled: true               // 启用悬停检测
    cursorShape: Qt.PointingHandCursor // 鼠标指针为手型

    /** 鼠标进入时设置悬停状态并显示提示框 */
    onEntered:  {
        isHovred = true
        toolTip.isHoverd = true
    }

    /** 鼠标离开时取消悬停状态并隐藏提示框 */
    onExited: {
        isHovred = false
        toolTip.isHoverd = false
    }

    /** 按钮背景圆角矩形 */
    Rectangle {
        anchors.fill: parent
        radius: 100
        /** 悬停或高亮时显示高亮色，否则显示默认色 */
        color: if(isHovred || isHighlight) return parent.hovredColor
        else return parent.color
    }

    /** 图标显示 */
    QCImage {
        width: parent.width*.55
        height: width
        anchors.centerIn: parent
        source: parent.iconSource
        sourceSize: Qt.size(32,32)
        color: parent.iconColor
    }

    /** 提示框组件：延迟显示/自动消失的文本提示 */
    Rectangle {
        id: toolTip

        /** 提示文字内容 */
        property string text: qcTipBtn.text

        /** 字体属性别名 */
        property alias font: toolTipText.font

        /** 延时出现时间（毫秒） */
        property int delay: 1000

        /** 超时消失时间（毫秒），-1 表示不自动消失 */
        property int timeOut: -1

        /** 是否处于悬停显示状态 */
        property bool isHoverd: false

        z: qcTipBtn.z + 5  // 确保提示框显示在按钮上方
        width: toolTipText.contentWidth + 20
        height: toolTipText.contentHeight + 10

        anchors {
            top: parent.bottom
            horizontalCenter: parent.horizontalCenter
        }

        /** 状态管理：控制提示框的显示与隐藏 */
        state: "noVisible"
        states: [
            State {
                name: "noVisible"  // 不可见状态
                PropertyChanges {
                    target: toolTip
                    opacity: 0
                }
            },
            State {
                name: "visible"    // 可见状态
                PropertyChanges {
                    target: toolTip
                    opacity: 1
                }
            }
        ]

        /** 状态切换时的透明度动画过渡 */
        transitions: [
            Transition {
                from: "noVisible"
                to: "visible"
                PropertyAnimation {
                    target: toolTip
                    property: "opacity"
                    duration: 300
                    easing.type: Easing.Linear
                }
            },
            Transition {
                from: "visible"
                to: "noVisible"
                PropertyAnimation {
                    target: toolTip
                    property: "opacity"
                    duration: 300
                    easing.type: Easing.Linear
                    onStopped: {
                        console.log("提示框隐藏完成")
                    }
                }
            }
        ]

        /** 悬停状态变化时启动/停止延时计时器 */
        onIsHoverdChanged: {
            if(text === "") return
            if(isHoverd) {
                toolTipTim.interval = delay
                toolTipTim.start()
            } else if(!isHoverd) {
                toolTipTim.interval = 0
                toolTip.state = "noVisible"
            }
        }

        /** 可见性变化时，设置超时自动隐藏 */
        onVisibleChanged: {
            if(visible) {
                if(timeOut > 0) {
                    toolTipTim.interval = timeOut
                    toolTipTim.start()
                }
            }
        }

        /** 提示文本显示 */
        Text {
            id: toolTipText
            anchors.centerIn: parent
            text: toolTip.text
        }

        /** 计时器：控制延迟显示和超时隐藏 */
        Timer {
            id: toolTipTim
            onTriggered: {
                // 延迟时间到且仍悬停，显示提示框
                if(toolTip.state === "noVisible" && toolTip.isHoverd) {
                    toolTip.state = "visible"
                    return
                }
                // 可见状态下超时，隐藏提示框
                if(toolTip.state === "visible") {
                    toolTip.state = "noVisible"
                }
            }
        }
    }
}
