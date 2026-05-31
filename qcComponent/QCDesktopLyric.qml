import QtQuick
import QtQuick.Controls
import Qt5Compat.GraphicalEffects
import qc.window

/**
 * 桌面歌词窗口组件
 * 继承自 DesktopLyric，显示在桌面上的浮动歌词窗口，支持歌词滚动、控制栏和渐变字体效果
 */
DesktopLyric  {
    id: root

    /** 父窗口引用 */
    property var parentWindow: null

    /** 播放器引用 */
    property var mediaPlayer: null

    /** 歌词数据模型，包含 tim（时间戳）、lyric（原文）、tlrc（翻译/音译） */
    property ListModel lyricData: ListModel {}

    /** 歌词字体族 */
    property string family: "黑体"

    /** 默认歌词文本（无歌词时显示） */
    property string lyric: "播放歌词"

    /** 歌词文字颜色 */
    property string textColor: "#00ACC1"

    /** 歌词字号 */
    property double fontSize: 18

    /** 当前播放的歌词索引 */
    property int current: -1

    /** 是否悬停在歌词窗口上 */
    property bool isHoverd: false

    width: 700
    height: 120
    minimumWidth: width
    minimumHeight: height
    title: lyric        // 窗口标题显示当前歌词
    color: "#00000000"  // 窗口背景透明

    /** 当前歌词变更时，更新显示的原文和翻译文本，并计算内容遮罩区域 */
    onCurrentChanged: {
        if(current <= -1) return
        lyricText.text = lyricData.get(current).lyric
        tlrcText.text = lyricData.get(current).tlrc

        setContentMask(lyricContent.x+lyricColumn.x,lyricContent.y+lyricColumn.y)
    }

    /** 悬停状态变化时，切换显示全部内容遮罩或仅显示歌词区域遮罩 */
    onIsHoverdChanged: {
        if(isHoverd) {
            setFillMask(0,0,root.width,root.height)          // 显示全部
        }else {
            setContentMask(lyricContent.x+lyricColumn.x,lyricContent.y+lyricColumn.y) // 仅显示歌词
        }
    }

    /** 组件初始化完成时，设置当前歌词并默认显示控制栏（然后延迟隐藏） */
    Component.onCompleted: {
        if(current > 0) {
            lyricText.text = lyricData.get(current).lyric
            tlrcText.text = lyricData.get(current).tlrc
            setContentMask(lyricContent.x+lyricColumn.x,lyricContent.y+lyricColumn.y)
        }
        isHoverd = true          // 默认显示控制栏
        hoverdTimeOut.restart()  // 启动自动隐藏计时器
    }

    /** 监听父窗口关闭事件，同步关闭歌词窗口 */
    Connections {
        target: parentWindow
        function onClosing(e) {
            close()
        }
    }

    /** 监听播放器位置变化，自动更新当前歌词索引 */
    Connections {
        enabled: visible &&  mediaPlayer != null
        target: mediaPlayer
        function onPositionChanged() {
            let tim = 0
            let index = 0
            let pos = mediaPlayer.position

            /** 遍历歌词数据，找到当前时间对应的歌词索引 */
            for(let i = 0; i < lyricData.count;i++) {
                if(pos >= lyricData.get(i).tim) {
                    if(i === lyricData.count-1) {
                       index = i
                       break
                    } else if(pos < lyricData.get(i+1).tim) {
                       index = i
                       break
                    }
                }
            }
            current = index
        }
    }

    /** 歌词半透明背景层 */
    Rectangle {
        id: lyricBackground
        width: root.width
        height: root.height
        radius: 5
        clip: true
        /** 悬停时显示半透明深色背景，否则完全透明 */
        color: if(isHoverd) return "#AF000000"
        else return "#00000000"

        MouseArea {
            z: 99
            width: root.width
            height: root.height
            clip: true
            anchors.centerIn: parent
            propagateComposedEvents: true   // 允许事件穿透
            hoverEnabled: true
            cursorShape: Qt.OpenHandCursor  // 手型光标

            /** 点击时显示控制栏并停止自动隐藏计时 */
            onClicked: {
                isHoverd = true
                hoverdTimeOut.stop()
            }

            /** 鼠标离开时重启自动隐藏计时 */
            onExited: {
                hoverdTimeOut.restart()
            }

            /** 歌词和控制栏的纵向排列 */
            Column {
                id: lyricContent
                width: root.width - 40
                height: root.height - 20
                clip: true
                anchors.centerIn: parent
                spacing: 5

                /** 顶部控制栏：前后切换、播放暂停、关闭按钮 */
                Row {
                    id: toolBar
                    width: 35 * children.length
                    height: 35
                    anchors.horizontalCenter: parent.horizontalCenter

                    /** 上一首按钮 */
                    QCToolTipButton {
                        width: 35
                        height: width
                        propagateComposedEvents: true
                        cursorShape: Qt.PointingHandCursor
                        iconSource: "qrc:/Images/prePlayer.svg"
                        hovredColor: "#4FFFFFFF"
                        iconColor: "#FFFFFFFF"
                        onClicked: function (mouse) {
                            mouse.accepted = false
                            p_music_Player.preMusicPlay()
                        }
                    }

                    /** 播放/暂停按钮（图标根据播放状态动态切换） */
                    QCToolTipButton {
                        width: 35
                        height: width
                        propagateComposedEvents: true
                        cursorShape: Qt.PointingHandCursor
                        iconSource: if(p_music_Player.playbackState === 1) return "qrc:/Images/stop.svg"
                                    else return "qrc:/Images/player.svg"
                        hovredColor: "#4FFFFFFF"
                        iconColor: "#FFFFFFFF"
                        onClicked: function (mouse) {
                            mouse.accepted = false
                            if(p_music_Player.isPaused) {
                                p_music_Player.play()
                            } else {
                                p_music_Player.pause()
                            }
                        }
                    }

                    /** 下一首按钮（旋转180度复用上一首图标） */
                    QCToolTipButton {
                        width: 35
                        height: width
                        propagateComposedEvents: true
                        cursorShape: Qt.PointingHandCursor
                        iconSource: "qrc:/Images/prePlayer.svg"
                        hovredColor: "#4FFFFFFF"
                        iconColor: "#FFFFFFFF"
                        transformOrigin: Item.Center
                        rotation: 180
                        onClicked: function (mouse) {
                            mouse.accepted = false
                            p_music_Player.nextMusicPlay()
                        }
                    }

                    /** 关闭歌词窗口按钮 */
                    Rectangle {
                        id: quitWindowBtn
                        property bool isHoverd: false
                        width: 35
                        height: width
                        radius: 100
                        anchors.verticalCenter: parent.verticalCenter
                        color: if(isHoverd) return "#4FFFFFFF"
                               else return "#00000000"

                        /** 关闭图标（X 形状：两条旋转的矩形条） */
                        Rectangle {
                            width: parent.width/2
                            height: 3
                            border.color: "#FFFFFFFF"
                            anchors.centerIn: parent
                            rotation: 45
                            color: "#FFFFFFFF"
                        }
                        Rectangle {
                            width: parent.width/2
                            height: 3
                            border.color: "#FFFFFFFF"
                            anchors.centerIn: parent
                            rotation: -45
                            color: "#FFFFFFFF"
                        }
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                forceActiveFocus()
                                root.close()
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

                /** 歌词文本列：包含原文和翻译 */
                Column {
                    id: lyricColumn

                    /** 子项最大宽度（用于遮罩计算） */
                    property double maxChildWidth: lyricText.contentWidth

                    width: maxChildWidth
                    height: lyricText.height + tlrcText.height + spacing
                    spacing: 5
                    anchors.horizontalCenter: parent.horizontalCenter

                    /** 原文歌词，带渐变色效果 */
                    Text {
                        id: lyricText
                        anchors.horizontalCenter: parent.horizontalCenter
                        height: text === "" ? 0 : contentHeight
                        font.pointSize: fontSize
                        font.family: family
                        font.bold: true
                        text: lyric
                        color: textColor

                        /** 内容宽度变化时更新最大宽度 */
                        onContentWidthChanged: function (contentWidth) {
                            if(contentWidth > lyricColumn.maxChildWidth) {
                                lyricColumn.maxChildWidth = contentWidth
                            }
                        }

                        /** 渐变色图层效果 */
                        layer.enabled: true
                        layer.effect: LinearGradient  {
                            anchors.fill: lyricText
                            source: lyricText
                            start: Qt.point(0,0)
                            end: Qt.point(0,lyricText.contentHeight)
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "#fbc2eb" }
                                GradientStop { position: 1.0; color: "#a18cd1" }
                            }
                        }
                    }

                    /** 翻译/音译歌词，带渐变色效果 */
                    Text {
                        id: tlrcText
                        y: lyricText.height + parent.spacing
                        anchors.horizontalCenter: parent.horizontalCenter
                        height: text === "" ? 0 : contentHeight
                        font.pointSize: fontSize - 2    // 翻译字体略小
                        font.family: family
                        font.bold: true
                        text: ""
                        color: textColor

                        /** 渐变色图层效果 */
                        layer.enabled: true
                        layer.effect: LinearGradient  {
                            anchors.fill: tlrcText
                            source: tlrcText
                            start: Qt.point(0,0)
                            end: Qt.point(0,tlrcText.contentHeight)
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "#fbc2eb" }
                                GradientStop { position: 1.0; color: "#a18cd1" }
                            }
                        }

                        /** 内容宽度变化时更新最大宽度 */
                        onContentWidthChanged: function (contentWidth) {
                            if(contentWidth > lyricColumn.maxChildWidth) {
                                lyricColumn.maxChildWidth = contentWidth
                            }
                        }
                    }
                }
            }
        }
    }

    /** 自动隐藏控制栏的计时器：3秒后隐藏 */
    Timer {
        id: hoverdTimeOut
        interval: 3000
        onTriggered: {
            isHoverd = false
        }
    }

    /**
     * 设置内容遮罩区域
     * 计算歌词文本的位置和大小，只显示歌词区域，其余部分透明
     * @param stratX 起始X坐标
     * @param stratY 起始Y坐标
     */
    function setContentMask(stratX,stratY,spacing) {
        if(isHoverd) return
        var maskPos = []
        for(let i = 0; i < lyricColumn.children.length;i++) {
            var child = lyricColumn.children[i]
            if(child instanceof Text) {
                let newX = stratX+child.x
                let newY = stratY+child.y
                maskPos.push({"x": newX,"y": newY,"w": child.contentWidth,"h": child.contentHeight})
            }
        }
        setFillMask(maskPos)
    }
}
