// FooterItem.qml
import QtQuick
import QtQuick.Controls
import Qt5Compat.GraphicalEffects
import "../../qcComponent"
import "../../"

/*
    歌词详情页 底部播放控制栏组件
    包含播放模式切换、上一首、播放/暂停、下一首、桌面歌词、音量控制、播放列表、进度条等
*/

Item {
    id: footer
    property real iconSize: 50
    width: parent.width
    height: 90
    anchors.top: content.bottom

    Item {
        width: parent.width - 20
        height: parent.height - 15
        anchors.centerIn: parent
        Row {
            width: parent.width*.3
            height: 35
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5
            // 左侧预留空位
        }

        // 中央播放控制
        Item {
            width: 400
            height: 50
            anchors.centerIn: parent
            Row {
                height: 35
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 10

                // 播放模式切换按钮
                QCToolTipButton {
                    id: musicPlayModeIcon
                    width: 35
                    height: width
                    propagateComposedEvents: true
                    cursorShape: Qt.PointingHandCursor
                    iconSource: "qrc:/Images/loopPlay.svg"
                    hovredColor: "#4F000000"
                    iconColor: "#FFFFFF"
                    toolTip.border.color: "BLACK"
                    onClicked: function (mouse){
                        mouse.accepted = false
                        p_music_Player.setPlayerModel()
                    }
                    // 初始化显示当前播放模式图标
                    Component.onCompleted: {
                        selectPlayMode(p_music_Player.playMode)
                    }

                    // 监听播放模式变化
                    Connections {
                        target: p_music_Player
                        function onPlayModeChanged () {
                            musicPlayModeIcon.selectPlayMode(p_music_Player.playMode)
                        }
                    }

                    // 根据播放模式切换图标：单曲循环/列表循环/随机播放/顺序播放
                    function selectPlayMode(mode) {
                        switch(mode) {
                            case QCMusicPlayer.PlayerMode.ONELOOPPLAY:
                                musicPlayModeIcon.iconSource = "qrc:/Images/repeatSinglePlay.svg"
                            break
                            case QCMusicPlayer.PlayerMode.LOOPPLAY:
                                musicPlayModeIcon.iconSource = "qrc:/Images/loopPlay.svg"
                            break
                            case QCMusicPlayer.PlayerMode.RANDOMPLAY:
                                musicPlayModeIcon.iconSource = "qrc:/Images/randomPlay.svg"
                            break
                            case QCMusicPlayer.PlayerMode.PLAYLISTPLAY:
                                musicPlayModeIcon.iconSource = "qrc:/Images/playListPlay.svg"
                            break
                        }
                    }
                }

                // 上一首按钮
                QCToolTipButton {
                    width: 35
                    height: width
                    propagateComposedEvents: true
                    cursorShape: Qt.PointingHandCursor
                    iconSource: "qrc:/Images/prePlayer.svg"
                    hovredColor: "#4F000000"
                    iconColor: "#FFFFFF"
                    onClicked: function (mouse) {
                        mouse.accepted = false
                        p_music_Player.preMusicPlay()
                    }
                }

                // 播放/暂停按钮
                QCToolTipButton {
                    width: 35
                    height: width
                    propagateComposedEvents: true
                    cursorShape: Qt.PointingHandCursor
                    color:  "#4F000000"
                    iconSource: if(!p_music_Player.isPaused) return "qrc:/Images/stop.svg"
                    else return "qrc:/Images/player.svg"
                    hovredColor: "#4F000000"
                    iconColor: "#FFFFFF"
                    transformOrigin: Item.Center
                    onClicked: function (mouse) {
                        mouse.accepted = false
                        if(p_music_Player.isPaused) {
                            p_music_Player.play()
                        } else {
                            p_music_Player.pause()
                        }
                    }
                    onEntered: {
                        scale = 1.2
                    }
                    onExited: {
                        scale = 1
                    }
                    Behavior on scale {
                        ScaleAnimator {
                            duration: 200
                            easing.type: Easing.InOutQuad
                        }
                    }
                }

                // 下一首按钮
                QCToolTipButton {
                    width: 35
                    height: width
                    propagateComposedEvents: true
                    cursorShape: Qt.PointingHandCursor
                    iconSource: "qrc:/Images/prePlayer.svg"
                    hovredColor: "#4F000000"
                    iconColor: "#FFFFFF"
                    transformOrigin: Item.Center
                    rotation: 180
                    onClicked: function (mouse) {
                        mouse.accepted = false
                        p_music_Player.nextMusicPlay()
                    }
                }

                // 桌面歌词按钮
                QCToolTipButton {
                    id: desktopLyricBtn
                    width: 35
                    height: width
                    propagateComposedEvents: true
                    cursorShape: Qt.PointingHandCursor
                    iconSource: "qrc:/Images/lyric.svg"
                    hovredColor: "#4F000000"
                    iconColor: if(window.desktopLyric && window.desktopLyric.visible) return "#FFFFFFFF"
                    else return "#4F000000"
                    transformOrigin: Item.Center
                    rotation: 0
                    onClicked: function (mouse) {
                        mouse.accepted = false
                        // 如果桌面歌词窗口不存在则创建
                        if(window.desktopLyric === null) {
                            let cmp = Qt.createComponent("../../qcComponent/QCDesktopLyric.qml")
                            if(cmp.status === Component.Ready) {
                                window.desktopLyric = cmp.createObject()
                                window.desktopLyric.parentWindow = window
                                window.desktopLyric.lyricData = p_music_Player.thisMusicLyric
                                window.desktopLyric.mediaPlayer = p_music_Player
                                window.desktopLyric.show()
                            } else {
                                console.log("歌词加载失败！"+cmp.errorString())
                            }
                        } else if(window.desktopLyric.visible) {
                            window.desktopLyric.close()
                        } else {
                            window.desktopLyric.show()
                        }
                    }
                }

                // 初始化计算按钮行宽度
                Component.onCompleted: {
                    var w = 0
                    for(var i = 0; i < children.length;i++) {
                        if(children[i] instanceof Text) {
                            w += children[i].contentWidth
                        } else w += children[i].width
                    }
                    width = w + children.length * spacing - spacing
                }
            }

            // 进度条区域
            Item {
                width: 400
                height: children[0].contentHeight
                anchors.bottom: parent.bottom

                // 当前时间
                Text {
                    font.pointSize: 8
                    text: p_musicRes.setAllTime(bottomBarSlider.value)
                    color: "#CFFFFFFF"
                }

                // 进度条滑块
                Slider {
                    id: bottomBarSlider
                    property bool isMovePressed: false
                    property bool isHoverd: false
                    width: parent.width - parent.children[0].contentWidth*2 - 10
                    height: 3
                    anchors.centerIn: parent
                    from: 0
                    to: p_music_Player.duration
                    value: p_music_Player.position

                    // 进度条背景
                    background: Rectangle {
                        transformOrigin: Item.Center
                        radius: width/2
                        color: bottomBarSlider.isHoverd ? "#7FFFFFFF" : "#4F000000"
                        // 已播放进度
                        Rectangle {
                            width: bottomBarSlider.visualPosition * parent.width
                            height: parent.height
                            radius: width/2
                            color: "#FF000000"
                        }
                        // 悬停效果
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            onEntered: {
                                bottomBarSlider.height = 6
                                bottomBarSlider.isHoverd = true
                            }
                            onExited: {
                                bottomBarSlider.height = 4
                                bottomBarSlider.isHoverd = false
                            }
                        }
                    }

                    // 滑块手柄
                    handle: Rectangle {
                        z: 2
                        id: handle
                        visible: bottomBarSlider.isHoverd
                        implicitWidth: 10
                        implicitHeight: width
                        x: (bottomBarSlider.availableWidth - width)*bottomBarSlider.visualPosition
                        y: -((height - bottomBarSlider.height)/2)
                        color: bottomBarSlider.pressed ? "#7F000000" : "#4E342E"
                        border.width: 2
                        border.color: "#CFFFFFFF"
                        radius: 100
                    }

                    // 拖动进度条时标记移动状态
                    onMoved: {
                        isMovePressed = true
                    }
                    onPressedChanged: {
                        if(isMovePressed && pressed === false) {
                            p_music_Player.position = value
                            isMovePressed = pressed
                        }
                    }

                    // 连接播放器位置更新
                    Connections {
                        target: p_music_Player
                        enabled: !bottomBarSlider.pressed
                        function onPositionChanged() {
                            bottomBarSlider.value = p_music_Player.position
                        }
                    }
                }

                // 总时长
                Text {
                    anchors.right: parent.right
                    font.weight: 1
                    font.pointSize: 8
                    text: p_musicRes.setAllTime(p_music_Player.duration)
                    color: "#CFFFFFFF"
                }
            }
        }

        // 右侧控制区：音量 + 播放列表
        Row {
            width: parent.width*.3
            height: 35
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5

            // 音量控制按钮
            QCVolumeBtn {
                propagateComposedEvents: true
                cursorShape: Qt.PointingHandCursor
                textColor: "#FFFFFF"
                backgroundColor: "#4F000000"
                sliderBackgroundColor: "#7F000000"
                sliderColor: "#CF000000"
                handleBorderColor: "#FFFFFF"
                handleColor: "#AF000000"
                btnColor: "#00000000"
                btnHovredColor: "#4F000000"
                btnIconColor: "#FFFFFF"
            }

            // 当前播放列表按钮
            QCToolTipButton {
                width: 35
                height: width
                propagateComposedEvents: true
                cursorShape: Qt.PointingHandCursor
                iconSource: "qrc:/Images/playListPlay.svg"
                hovredColor: "#4F000000"
                iconColor: "#FFFFFF"
                onClicked: function (mouse) {
                    mouse.accepted = false
                    if(p_qcThisPlayListLable.visible) {
                        p_qcThisPlayListLable.close()
                    } else {
                        p_qcThisPlayListLable.startX = footer.width
                        p_qcThisPlayListLable.startY = footer.y - p_qcThisPlayListLable.height
                        p_qcThisPlayListLable.open()
                    }
                }
            }

            // 初始化计算右侧按钮行宽度
            Component.onCompleted: {
                var w = 0
                for(var i = 0; i < children.length;i++) {
                    if(children[i] instanceof Text) {
                        w += children[i].contentWidth
                    } else w += children[i].width
                }
                width = w + children.length * spacing - spacing
            }
        }
    }
}
