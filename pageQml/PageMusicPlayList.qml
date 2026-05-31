import QtQuick
import Qt5Compat.GraphicalEffects
import "../qcComponent"
import "../theme"
import "./pageMusicPlayList"
import "./pageMusicPlayList/pageMusicPlayList.js" as PagePlayListJS

/*
    音乐歌单页
    展示精品歌单和分类歌单，支持按分类（电子、游戏、ACG 等）切换浏览
*/

Item {
    id: musicPlayListPage
    width: parent.width
    height: parent.height
    // 当前主题对象
    property QCTheme thisTheme: ThemeManager.theme
    // 头部歌单分类标签数据
    property var headerData: [
        {name:"电子"},
        {name:"游戏"},
        {name:"ACG"},
        {name:"欧美"},
        {name:"华语"},
        {name:"古风"},
        {name:"流行"},
    ]

    // 已加载的内容项引用数组
    property var loadItem: []
    // 歌单分类列表（从 API 获取）
    property var playListCategories: null
    // 精品歌单数据
    property var boutiquePlayListData: []
    // 普通歌单数据
    property var playListData: []

    // 当前激活的分类名称
    property string activeCatName: "游戏"

    // 精品歌单项宽度
    property real boutiquePlayListItemWidth: 160
    // 精品歌单项高度（按比例计算）
    property real boutiquePlayListItemHeight: boutiquePlayListItemWidth * 1.4
    // 精品歌单项最小宽度
    property real minBoutiquePlayListItemWidth: 160

    // 精品歌单总数
    property int boutiquePlayListAllCount: 0
    // 精品歌单当前加载数量
    property int boutiquePlayListCount: 0
    // 普通歌单总数
    property int playListAllCount: 0
    // 普通歌单当前加载数量
    property int playListCount: 0

    // 字体大小
    property int fontSize: 12
    // 每次请求的数量限制
    property int limit: 100
    // 当激活分类变化时的处理（目前空实现）
    onActiveCatNameChanged: {
//        musicPlayListPageListView.contentY = content.y
    }

    // 全局鼠标滚轮事件区域，控制 Flickable 的滚动
    MouseArea {
        anchors.fill: parent
        onWheel: function (wheel) {

//            musicPlayListPage.isWheeling = true
            var step = musicPlayListPageListView.contentY
            var contentHeight = musicPlayListPageListView.contentHeight
            var wheelStep = musicPlayListPageListView.wheelStep
            // 计算最大可滚动距离（减去底部边距）
            let maxContentY = contentHeight - musicPlayListPageListView.height + musicPlayListPageListView.bottomMargin
            // 向上滚动
            if(wheel.angleDelta.y >= 0) {
                if(musicPlayListPageListView.contentY - wheelStep <= -musicPlayListPageListView.topMargin) {
                    step = -musicPlayListPageListView.topMargin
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
    // 滚动动画：使用缓动函数平滑滚动
    PropertyAnimation {
        id: musicPlayListPageAni
        target: musicPlayListPageListView
        property: "contentY"
        duration: 300
        easing.type: Easing.InOutQuad
        onStopped: {
//            musicPlayListPage.isWheeling = false
        }
    }

    // 主滚动视图
    Flickable {
        id: musicPlayListPageListView
        // 每次滚动的像素步长
        property int wheelStep: 300
        // 滚动方向：0 向下，1 向上
        property int scrollDirection: 0
        leftMargin: 20
        rightMargin: 20
        topMargin: 40
        bottomMargin: 40
        width: parent.width
        height: parent.height
        clip: true
        // 禁止用户直接拖拽（由 MouseArea 统一控制）
        interactive: false
        // 内容总高度 = 头部 + 内容区 + 底部
        contentHeight: header.height + content.height + footer.height
        // 组件初始化完成后请求数据：精品歌单和普通歌单
        Component.onCompleted: {
            let getBoutiquePlayListInfo = {
                cat: activeCatName,
                limit: musicPlayListPage.limit,
                offset: 0
            }
            let getPlayListInfo = {
                cat: activeCatName,
                limit: musicPlayListPage.limit,
                offset: 0
            }
            PagePlayListJS.setBoutiquePlayListData(getBoutiquePlayListInfo)
            PagePlayListJS.setPlayListData(getPlayListInfo)
        }

//        onContentYChanged: {
//            delayLoaderItemTimer.start()
//        }
        // 自定义垂直滚动条
        QCScrollBar.vertical: QCScrollBar {
            handleNormalColor: "#1F" + thisTheme.iconColor
        }

        // 头部组件：包含分类切换标签、简介等
        HeaderItem {
            id: header
        }

        // 内容主体组件：包含精品歌单和分类歌单网格
        ContentItem {
            id: content
        }

        // 底部组件
        FooterItem {
            id: footer
        }
    }



}
