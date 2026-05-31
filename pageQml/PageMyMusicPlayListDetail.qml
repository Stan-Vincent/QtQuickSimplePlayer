// PageMyMusicPlayListDetail.qml
import QtQuick
import "../qcComponent"
import "../theme"
import "./pageMyMusicPlayListDetail"
import "./pageMyMusicPlayListDetail/pageMusicPlayListDetail.js" as PageMyPlayListJS
import  "../singletonComponent"
/*
    我的歌单详情页（本地歌单）
    展示用户自建歌单的详情，包含歌单内的歌曲列表，支持编辑歌单信息
*/

Item {
    id: musicPlayListPage
    // 当前主题对象
    property QCTheme thisTheme: ThemeManager.theme
    // 歌单信息（包含名称、封面、描述、数据路径等）
    property var playListInfo: null
    // 歌单内的歌曲数据列表
    property var contentData: []
    // 字体大小
    property int fontSize: 12
    // 内容区域宽度
    property real contentWidth: 0
    // 内容区域高度
    property real contentHeight: 0
    width: parent.width
    height: parent.height

    // 组件初始化时记录当前宽高
    Component.onCompleted: {
        contentHeight = height
        contentWidth = width
    }

    // 窗口大小变化时，延时更新内容宽高
    onWidthChanged: {
        timer.restart()
    }
    onHeightChanged: {
        timer.restart()
    }

    // 当歌单信息变化时，从本地 JSON 文件读取歌单数据
    onPlayListInfoChanged : {
        contentData = PageMyPlayListJS.readData(playListInfo.dataPath)
        musicPlayListPageListView.currentIndex = -1
    }



    // 全局鼠标区域：控制滚动
    MouseArea {
        anchors.fill: parent
        onWheel: function (wheel) {

//            musicPlayListPageListView.isWheeling = true
            var step = musicPlayListPageListView.contentY
            var contentHeight = musicPlayListPageListView.contentHeight
            var wheelStep = musicPlayListPageListView.wheelStep
            // 最大可滚动距离 = 内容高度 - 头部高度 - 容器高度
            let maxContentY = contentHeight - musicPlayListPageListView.headerItem.height - musicPlayListPageListView.height
            // 向上滚动
            if(wheel.angleDelta.y >= 0) {
                if(musicPlayListPageListView.contentY - wheelStep < -musicPlayListPageListView.headerItem.height) {
                    step = -musicPlayListPageListView.headerItem.height
                } else {
                    step = musicPlayListPageListView.contentY - wheelStep
                }
                musicPlayListPageListView.scrollDirection = 1
            // 向下滚动
            }  else if(wheel.angleDelta.y < 0) {
                if(musicPlayListPageListView.contentY + wheelStep >= maxContentY) {
                    step = maxContentY
                } else {
                    step = musicPlayListPageListView.contentY + wheelStep
                }
                musicPlayListPageListView.scrollDirection = 0
            }
            musicPlayListPageAni.to = step
            musicPlayListPageAni.start()
        }
    }
    // 平滑滚动动画
    PropertyAnimation {
        id: musicPlayListPageAni
        target: musicPlayListPageListView
        property: "contentY"
        duration: 300
        easing.type: Easing.InOutQuad
        onStopped: {
//            musicPlayListPageListView.isWheeling = false
        }
    }
    // 主列表视图：展示歌单内的歌曲列表
    ListView {
        id: musicPlayListPageListView
        // 每次滚动的步长
        property int wheelStep: 300
        // 滚动方向：0=向下, 1=向上
        property int scrollDirection: 0
        width: musicPlayListPage.width
        height: musicPlayListPage.height
        clip: true
        currentIndex: -1
        interactive: false
        // 头部组件：歌单封面、名称、编辑按钮等
        header: HeaderItem {}
        // 底部组件
        footer: FooterItem {}
        // 数据模型绑定到歌曲数量
        model: contentData.length
        delegate: listViewDelegate

        // 自定义滚动条
        QCScrollBar.vertical: QCScrollBar {
            handleNormalColor: "#1F" + thisTheme.iconColor
        }
    }
    // 歌曲列表项显示委托
    Component {
        id: listViewDelegate
        OneMusicDelegate {}
    }

    // 单曲右键菜单
    OneMusicMenu {
        id: oneMusicMenu
    }

    // 歌曲列表的背景装饰矩形
    Rectangle {
       parent: musicPlayListPageListView.contentItem
       y: -15
       width: musicPlayListPageListView.width-50
       height: musicPlayListPageListView.count <= 0 ? 0: musicPlayListPageListView.count * 80 + 30
       anchors.horizontalCenter: parent.horizontalCenter
       radius: 12
       color: "#"+thisTheme.backgroundColor_2
    }

    // 窗口大小变化防抖定时器：50ms 后更新内容宽高
    Timer {
        id: timer
        interval: 50
        onTriggered: {
            musicPlayListPage.contentWidth = musicPlayListPage.width
            musicPlayListPage.contentHeight = musicPlayListPage.height
        }

    }
}
