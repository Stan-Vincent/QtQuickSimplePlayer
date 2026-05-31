import QtQuick
import QtQuick.Controls
import "../"
import "../singletonComponent"

/**
 * 音量控制按钮组件
 * 包含音量图标按钮和垂直滑块，支持悬停展开滑块面板
 */
MouseArea {
    id: qcVolumeBtn

    /** 文字颜色 */
    property string textColor: ""

    /** 滑块面板背景色 */
    property string backgroundColor: ""

    /** 滑块轨道背景色 */
    property string sliderBackgroundColor: ""

    /** 滑块已填充部分颜色 */
    property string sliderColor: ""

    /** 滑块手柄颜色 */
    property string handleColor: ""

    /** 滑块手柄边框颜色 */
    property string handleBorderColor: ""

    /** 音量图标按钮背景色 */
    property string btnColor: ""

    /** 音量图标颜色 */
    property string btnIconColor: ""

    /** 音量图标按钮悬停色 */
    property string btnHovredColor: ""

    width: parent.height
    height: 165
    anchors.bottom: parent.bottom

    /** 状态管理：normal（收起）/ hoverd（展开） */
    state: "normal"
    states: [
        State {
            name: "normal"
            PropertyChanges {
                target: volumeSliderBackground
                height: 0       // 滑块面板收起
                opacity: 0
            }
        },
        State {
            name: "hoverd"
            PropertyChanges {
                target: volumeSliderBackground
                height: 130     // 滑块面板展开
                opacity: 1
            }
        }
    ]

    /** 状态切换的平滑动画 */
    transitions: [
        Transition {
            from: "normal"
            to: "hoverd"
            NumberAnimation {
                target: volumeSliderBackground
                property: "height"
                duration: 300
                easing.type: Easing.InOutQuad
            }
            NumberAnimation {
                target: volumeSliderBackground
                property: "opacity"
                duration: 300
                easing.type: Easing.InOutQuad
            }
        },
        Transition {
            from: "hoverd"
            to: "normal"
            NumberAnimation {
                target: volumeSliderBackground
                property: "height"
                duration: 300
                easing.type: Easing.InOutQuad
            }
            NumberAnimation {
                target: volumeSliderBackground
                property: "opacity"
                duration: 300
                easing.type: Easing.InOutQuad
            }
        }
    ]

    hoverEnabled: true

    /** 点击事件传递给下层 */
    onClicked: function (mouse) {
        mouse.accepted = false
    }

    /** 鼠标离开时收起滑块面板 */
    onExited: {
        qcVolumeBtn.state = "normal"
    }

    /** 滑块面板背景 */
    Rectangle {
        id: volumeSliderBackground
        width: parent.width
        height: 130
        color: backgroundColor
        radius: 12
        anchors.bottom: volumeIconBtn.top
        anchors.bottomMargin: 5
        anchors.horizontalCenter: parent.horizontalCenter

        /** 音量百分比数值显示：仅在拖动滑块时可见 */
        Text {
            anchors.bottom: volumeSlider.top
            anchors.bottomMargin: 1
            anchors.horizontalCenter: parent.horizontalCenter
            opacity: volumeSlider.pressed ? 1 : 0
            color: textColor
            text: parseInt(volumeSlider.value *100)
        }

        /** 垂直音量滑块 */
        Slider {
            id: volumeSlider
            width: 12
            height: parent.height - 40
            visible: true
            anchors.centerIn: parent
            orientation: Qt.Vertical    // 垂直方向

            from: 0.                    // 最小值 0
            value: p_music_Player.volume // 绑定当前音量
            to: 1.                      // 最大值 1

            /** 滑块轨道背景 */
            background: Rectangle {
                radius: width/2
                color: sliderBackgroundColor

                /** 已填充部分（从底部向上） */
                Rectangle {
                    width: parent.width
                    height:(1-volumeSlider.visualPosition) * parent.height
                    anchors.bottom: parent.bottom
                    radius: width/2
                    color: sliderColor
                }
            }

            /** 滑块手柄（拖动按钮） */
            handle: Rectangle {
                z: 2
                implicitWidth: 20
                implicitHeight: width
                x: -((width - volumeSlider.width)/2)
                y: (volumeSlider.availableHeight - height)*volumeSlider.visualPosition
                color: volumeSlider.pressed ? handleBorderColor : handleColor
                border.width: 1.5
                border.color: handleBorderColor
                radius: 100
            }

            /** 滑块拖动时更新播放器音量 */
            onMoved: {
                p_music_Player.lastVolume = p_music_Player.volume
                p_music_Player.volume = value
            }
        }
    }

    /** 音量图标按钮 */
    QCToolTipButton {
        id: volumeIconBtn
        width: 35
        height: width
        propagateComposedEvents: true    // 允许事件穿透
        cursorShape: Qt.PointingHandCursor
        anchors.bottom: parent.bottom

        /** 音量 > 0 显示音量图标，否则显示静音图标 */
        iconSource: if(volumeSlider.value) return "qrc:/Images/volume.png"
        else return "qrc:/Images/stopVolume.png"

        hovredColor: btnHovredColor
        iconColor: btnIconColor

        /** 点击切换静音/取消静音 */
        onClicked: function (mouse) {
            mouse.accepted = false
            if(p_music_Player.volume !== 0 ) {
                p_music_Player.volume = 0          // 静音
            } else {
                p_music_Player.volume = p_music_Player.lastVolume  // 恢复上次音量
            }
        }

        /** 鼠标进入时展开音量面板 */
        onEntered: {
            qcVolumeBtn.state = "hoverd"
        }
    }
}
