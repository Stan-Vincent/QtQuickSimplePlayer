//PageFindMusic.qml
import QtQuick
import QtQuick.Controls
import "../qcComponent"
import "../theme"

/*
    发现音乐页
    展示最新音乐等分类内容，顶部有分类切换标签，下方通过 Loader 动态加载对应内容
*/

Item {
    id: findMusicPage
    // 当前主题对象
    property QCTheme thisTheme: ThemeManager.theme
    // 头部导航栏数据：每个元素包含显示文本和对应 QML 文件路径
    property var headerData: [
        {headerText: "最新音乐",qml:"pageFindMusicContent/FindMusicNewMusicContent.qml"},
    ]
    // 字体大小
    property double fontSize: 12
    anchors.fill: parent

    // 可滚动的视图区域
    Flickable {
        id: findMusicFlickable

        // 头部高度
        property double headerHeight: 40
        // 鼠标滚轮每次滚动的步长
        property int wheelStep: 300
        // 是否正在滚动（用于节流控制）
        property bool isWheeling: false
        width: parent.width
        height: parent.height
        contentWidth: parent.width
        // 内容总高度 = 头部 + 内容 + 底部间距
        contentHeight: findMusicHeader.height + findMusicContent.height + 30
        // 禁止用户直接拖拽（由 MouseArea 统一控制）
        interactive: false
        clip: true
        // 自定义滚动条
        QCScrollBar.vertical: QCScrollBar {
            handleNormalColor: "#1F" + thisTheme.iconColor
        }

        // 当 contentY 变化时，启动延时加载定时器
        onContentYChanged: {
            contentItemLoaderTimer.start()
        }
        // 滚动和点击事件处理
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            // 点击时让 Flickable 获得焦点，关闭其他弹出组件
            onClicked: function (mouse){
                forceActiveFocus()
            }
            // 鼠标滚轮滚动事件：计算目标滚动位置并启动动画
            onWheel: function (wheel) {

                findMusicFlickable.isWheeling = true
                var step = findMusicFlickable.contentY
                // 向上滚动
                if(wheel.angleDelta.y >= 0) {
                    if(findMusicFlickable.contentY - findMusicFlickable.wheelStep < 0) {
                        step = 0
                    } else {
                        step = findMusicFlickable.contentY - findMusicFlickable.wheelStep
                    }
                // 向下滚动
                }  else if(wheel.angleDelta.y < 0) {
                    if(findMusicFlickable.contentY + findMusicFlickable.wheelStep + findMusicFlickable.height >= findMusicFlickable.contentHeight) {
                        step = findMusicFlickable.contentHeight - findMusicFlickable.height
                    } else {
                        step = findMusicFlickable.contentY + findMusicFlickable.wheelStep
                    }
                }
                // 如果目标位置变化，启动平滑滚动动画
                if(findMusicFilckAni.to !== step) {
                    findMusicFilckAni.to = step
                    findMusicFilckAni.start()
                }
            }
        }
        // 平滑滚动动画：使用缓动函数使滚动更自然
        PropertyAnimation {
            id: findMusicFilckAni
            target: findMusicFlickable
            property: "contentY"
            duration: 300
            easing.type: Easing.InOutQuad
            // 动画结束标记滚动完成
            onStopped: {
                findMusicFlickable.isWheeling = false
            }
        }


        // 头部导航标签区域
        Rectangle {
            id: findMusicHeader

            // 父级 Flickable 引用
            property var rootFlickable: findMusicFlickable
            // 当前选中的标签索引
            property int current: 0
            // 标签内上下内边距
            property int topBottomPadding: 25
            // 标签内左右内边距
            property int leftRightPadding: 35
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 20
            // 胶囊形状（半圆角）
            radius: width/2
            color: "#0F" + thisTheme.iconColor
            // 水平排列头部标签项
            Row {
                Repeater {
                    id: findMusicRepeater
                    width: count * 40
                    height: findMusicFlickable.headerHeight
                    // 数据模型由 JS 动态填充
                    model: ListModel {
                    }
                    delegate: repeaterDelegate
                    // 当标签数量变化时，重新计算容器的总宽高
                    onCountChanged: {
                        var w = 0
                        var h = 0
                        for(var i = 0; i < count;i++) {
                            w += itemAt(i).width
                            if(h < itemAt(i).height) {
                                h = itemAt(i).height
                            }
                        }
                        findMusicHeader.width = w
                        findMusicHeader.height = h
                    }
                    // 组件初始化完成后，将头部数据填充到模型中
                    Component.onCompleted: {
                        model.append(findMusicPage.headerData)
                    }
                }
            }
        }
        // 动态内容加载器：根据当前选中的标签加载对应的 QML 内容组件
        Loader {
            id: findMusicContent
            anchors.top: findMusicHeader.bottom
            anchors.topMargin: 30
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            // 高度随加载内容自适应
            height: item != null ? item.height : 0
            // 根据当前选中标签的 qml 路径加载内容
            source: findMusicPage.headerData[findMusicHeader.current].qml
            onStatusChanged: {
                if(status === Loader.Ready) {
                    console.log("当前加载内容: " + item)
                }
            }
        }

        // 头部导航标签的委托项组件（每个标签的外观和行为）
        Component {
            id: repeaterDelegate
            Rectangle {
                // 是否悬停
                property bool isHoverd: false
                // 宽度根据文字自适应
                width: children[0].contentWidth + findMusicHeader.leftRightPadding
                height: children[0].contentHeight + findMusicHeader.topBottomPadding
                radius: width/2
                // 背景色：选中状态 -> 半透明；悬停状态 -> 更淡透明；默认 -> 全透明
                color: if(findMusicHeader.current === index) return "#1F" + thisTheme.iconColor
                else if(isHoverd) return "#0F" + thisTheme.iconColor
                else return "#00000000"

                // 背景色切换动画
                Behavior on color {
                    ColorAnimation {
                        duration: 200
                        easing.type:  Easing.InOutQuad
                    }
                }

                // 标签显示文本
                Text {
                    font.pointSize: findMusicPage.fontSize
                    // 选中的标签加粗
                    font.bold: findMusicHeader.current === index
                    anchors.centerIn: parent
                    text: headerText
                    color: "#" + thisTheme.fontColor
                }
                // 标签的鼠标交互区域
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    // 点击切换当前选中标签，同时更新内容加载器
                    onClicked: function (mouse){
                        forceActiveFocus()
                        findMusicHeader.current = index
                    }
                    // 鼠标进入时设置悬停状态
                    onEntered: {
                        parent.isHoverd = true
                    }
                    // 鼠标离开时取消悬停状态
                    onExited: {
                        parent.isHoverd = false
                    }
                }
            }
        }

    }

    // 内容加载器延迟刷新定时器（防抖）：滚动停止 250ms 后通知内容组件加载可视区域数据
    Timer {
        id: contentItemLoaderTimer
        interval: 250
        onTriggered: {
            findMusicContent.item.setContentItemLoader(findMusicFlickable.contentY)
        }
    }
}

