// LyricListView.qml
import QtQuick
import QtQuick.Controls
import "../../qcComponent"

/*
    歌词详情页 歌词滚动组件
    支持根据播放进度高亮当前歌词，支持滚轮手动滑动和自动跟随播放
*/

Item {
    id: lyricItemRoot
    property var mediaPlayer: null         // 播放器引用
    property var lyricData: ListModel{}    // 歌词数据模型

    property string coverImg: ""           // 封面图（暂未使用）
    property string textColor: "#FFFFFF"   // 当前歌词文本颜色
    property string contentItemColor: "000000"  // 歌词项背景色
    property string scroolBarColor: "1F000000"  // 滚动条颜色

    property double contItemMaxScale: 1.2   // 当前行最大缩放比例
    property double contItemMinScale: 0.9   // 非当前行最小缩放比例

    property alias currentIndex: listView.currentIndex  // 当前歌词索引

    property int fontSize: 17             // 歌词字体大小
    property int current: -1              // 当前播放到的歌词索引
    property int delayFollow: 10000       // 手动滑动后延迟多久重新跟随播放（毫秒）
    property bool isFollow: true          // 是否跟随正在播放的歌词

    // 初始化时触发播放器位置更新
    Component.onCompleted: {
        mediaPlayer.positionChanged()
    }

    onIsFollowChanged: {
        console.log("当前是否跟随: " + isFollow)
    }

    // 当前播放歌词变化时，如果处于跟随模式则滚动到对应行
    onCurrentChanged: {
        var lrc =  lyricData.get(current).lyric
        var tlrc = lyricData.get(current).tlrc
        if(isFollow) listView.currentIndex = current
    }

    // 计算歌词项的缩放比例：当前行最大，越远越小
    function setScaleOffset(index,currentIndex) {
        var offset = Math.abs(index - currentIndex)
        if(offset > 3) offset = 4
        return  contItemMaxScale - offset/10.
    }

    // 计算歌词项的模糊程度：越远越模糊
    function setBlurOffset(index) {
        var offset = Math.abs(index - currentIndex)
        if(offset > 3) offset = 3
        return  15*offset
    }

    // 监听播放器位置变化，更新当前歌词索引
    Connections {
        enabled: mediaPlayer != null
        target: mediaPlayer
        function onPositionChanged() {
            let tim = 0
            let index = 0
            let pos = mediaPlayer.position
            // 遍历歌词，找到当前播放进度对应的歌词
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

    // 鼠标滚轮滑动歌词
    MouseArea {
        anchors.fill: lyricItemRoot
        onWheel: function (wheel) {
            var wy =  wheel.angleDelta.y
            if(wy < 0 && lyricItemRoot.currentIndex < listView.count-1) {
                lyricItemRoot.currentIndex += 1
            } else if(wy > 0 && lyricItemRoot.currentIndex > 0) {
                lyricItemRoot.currentIndex -= 1
            }
            // 手动滑动后取消跟随模式
            lyricItemRoot.isFollow = false
            lyricTimer.restart()
        }
    }

    // 歌词列表视图
    ListView {
        id: listView
        width: parent.width - 30
        height: parent.height
        anchors.centerIn: parent
        clip: true
        currentIndex: 0
        interactive: false  // 禁止默认滚动，使用自定义滚轮操作
        highlightMoveDuration: 500
        // 高亮范围保持在视图中间偏上位置
        preferredHighlightBegin: parent.height / 2-40
        preferredHighlightEnd: parent.height / 2
        highlightRangeMode: ListView.StrictlyEnforceRange
        spacing: 15
        model: lyricData

        delegate: lyricDelegate

        // 初始显示动画
        populate: Transition {
            NumberAnimation {
                property: "opacity"
                from: 0
                to: 1.0
                duration: 1000
            }
        }

        // 移动动画
        move: Transition {
            NumberAnimation {
                property: "y"
                duration: 400
                easing.type: Easing.OutQuart
                onRunningChanged: {
                    console.log("AA")
                }
            }
        }

        // 自定义滚动条
        QCScrollBar.vertical: QCScrollBar {
            handleNormalColor:  "#"+ scroolBarColor
        }
    }

    // 歌词跟随复位定时器：手动滑动后10秒自动恢复跟随
    Timer {
        id: lyricTimer
        interval: 10000
        onTriggered: {
            lyricItemRoot.isFollow = true
        }
    }

    // 占位委托项（备用）
    Component {
        id: delayCmp
        Rectangle {
            width: 200
            height: 80
        }
    }

    // 歌词显示委托项
    Component {
        id: lyricDelegate
        Rectangle {
            id: lyricItem
            property bool isHoverd: false
            property double offsetScale: lyricItemRoot.setScaleOffset(index,currentIndex)
            property double maxWidth: lyricItemRoot.width * .6
            property int blur: lyricItemRoot.setBlurOffset(index)
            width: children[0].width
            height: children[0].height
            radius: 12
            transformOrigin: Item.Left
            scale: offsetScale  // 当前行放大，其他行缩小
            color: if(isHoverd) return "#2F" + lyricItemRoot.contentItemColor
            else return "#00000000"

            // 缩放动画
            Behavior on scale {
                NumberAnimation {
                    property: "scale"
                    duration: 500
                    easing.type: Easing.OutQuart
                }
            }

            // 背景色动画
            Behavior on color {
                ColorAnimation {
                    duration: 350
                    easing.type: Easing.OutCubic
                }
            }

            // 歌词文本容器
            Rectangle {
                id: lyricBack
                width: children[0].width + 30
                height: children[0].height + 30
                color: "#00000000"

                Column {
                    id: textColumn
                    property double childMaxWidth: children[0].contentWidth
                    anchors.centerIn: parent
                    width: childMaxWidth > lyricItem.maxWidth ? lyricItem.maxWidth : childMaxWidth
                    height: children[0].height + children[1].height + spacing
                    spacing: 10

                    // 原文歌词
                    Text {
                        width: parent.width
                        height: text === "" ? 0 : contentHeight
                        font.pointSize: lyricItemRoot.fontSize
                        font.bold: lyricItemRoot.current === index
                        wrapMode: Text.Wrap
                        text: lyric
                        color: if(lyricItemRoot.current === index) return lyricItemRoot.textColor
                        else return "#70FFFFFF"

                        Behavior on color {
                            ColorAnimation {
                                duration: 300
                                easing.type: Easing.Linear
                            }
                        }
                        onContentWidthChanged: function(contentWidth) {
                            if(contentWidth > parent.childMaxWidth) {
                                parent.childMaxWidth = contentWidth
                            }
                        }
                    }

                    // 翻译歌词
                    Text {
                        width: parent.width
                        height: text === "" ? 0 : contentHeight
                        font.pointSize: lyricItemRoot.fontSize
                        font.bold: lyricItemRoot.current === index
                        wrapMode: Text.Wrap
                        text: tlrc
                        color: if(lyricItemRoot.current === index) return lyricItemRoot.textColor
                        else return "#70FFFFFF"
                        Behavior on color {
                            ColorAnimation {
                                duration: 300
                                easing.type: Easing.Linear
                            }
                        }
                        onContentWidthChanged: function(contentWidth) {
                            if(contentWidth > parent.childMaxWidth) {
                                parent.childMaxWidth = contentWidth
                            }
                        }
                    }
                }
            }

            // 点击歌词跳转到对应时间点
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    if(mediaPlayer) {
                        mediaPlayer.position = tim
                    } else {
                        console.log("无播放源")
                    }
                    lyricItemRoot.currentIndex = index
                    lyricItemRoot.current = index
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
