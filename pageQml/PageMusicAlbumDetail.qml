// PageMusicAlbumDetail.qml
import QtQuick
import "../qcComponent"
import "../theme"
import "./pageMusicAlbumDetail"
import "./pageMusicAlbumDetail/pageMusicAlbumDetail.js" as PageMusicAlbumJS

/*
    专辑详情页
    展示某个专辑的详细信息以及专辑内的所有歌曲列表
*/

Item {
    id: musicAlbumPage
    // 当前主题对象
    property QCTheme thisTheme: ThemeManager.theme
    // 专辑信息（从 API 获取）
    property var albumInfo: null
    // 待处理的专辑信息（外部赋值后触发数据加载）
    property var getAlbumInfo: null
    // 专辑内歌曲数据列表
    property var contentData: []
    // 字体大小
    property int fontSize: 12
    // 当前选中的列表项索引
    property int contentCurrent: musicAlbumPageListView.currentIndex
    width: parent.width
    height: parent.height

    // 当外部传入 getAlbumInfo 时自动获取专辑详情
    onGetAlbumInfoChanged: {
        PageMusicAlbumJS.getAlbumInfoData(getAlbumInfo)
    }

    // 全局鼠标区域：控制滚动
    MouseArea {
        anchors.fill: parent
        onWheel: function (wheel) {

//            musicAlbumPageListView.isWheeling = true
            var step = musicAlbumPageListView.contentY
            var contentHeight = musicAlbumPageListView.contentHeight
            var wheelStep = musicAlbumPageListView.wheelStep
            // 最大可滚动距离 = 内容高度 - 容器高度 - 头部高度
            let maxContentY = contentHeight - musicAlbumPageListView.height - musicAlbumPageListView.headerItem.height
            // 向上滚动
            if(wheel.angleDelta.y >= 0) {
                if(musicAlbumPageListView.contentY - wheelStep < -musicAlbumPageListView.headerItem.height) {
                    step = -musicAlbumPageListView.headerItem.height
                } else {
                    step = musicAlbumPageListView.contentY - wheelStep
                }
                musicAlbumPageListView.scrollDirection = 1
            // 向下滚动
            }  else if(wheel.angleDelta.y < 0) {
                if(musicAlbumPageListView.contentY + wheelStep + musicAlbumPageListView.height >= maxContentY) {
                    step = maxContentY
                } else {
                    step = musicAlbumPageListView.contentY + wheelStep
                }
                musicAlbumPageListView.scrollDirection = 0
            }
            if(musicAlbumPageAni.to !== step) {
                musicAlbumPageAni.to = step
                musicAlbumPageAni.start()
            }
        }
    }
    // 平滑滚动动画
    PropertyAnimation {
        id: musicAlbumPageAni
        target: musicAlbumPageListView
        property: "contentY"
        duration: 300
        easing.type: Easing.InOutQuad
        onStopped: {
//            musicAlbumPageListView.isWheeling = false
        }
    }

    // 主列表视图：展示专辑内的歌曲列表
    ListView {
        id: musicAlbumPageListView
        // 每次滚动的步长
        property int wheelStep: 300
        // 滚动方向：0=向下, 1=向上
        property int scrollDirection: 0
        width: musicAlbumPage.width
        height: musicAlbumPage.height
        clip: true
        currentIndex: -1
        interactive: false
        // 头部组件：专辑封面、名称、简介等
        header: HeaderItem {}
        // 底部组件
        footer: FooterItem {}
        // 数据模型绑定到专辑歌曲列表
        model: contentData
        delegate: listViewDelegate

        // 自定义滚动条
        QCScrollBar.vertical: QCScrollBar {
            handleNormalColor: "#1F" + thisTheme.iconColor
        }
    }

    // 单曲右键菜单
    OneMusicMenu {
        id: oneMusicMenu
    }

    // 歌曲列表项显示委托
    Component {
        id: listViewDelegate
        OneMusicDelegate {}
    }
    // 列表项的背景装饰矩形
    Rectangle {
       parent: musicAlbumPageListView.contentItem
       y: -15
       width: musicAlbumPageListView.width-50
       height: musicAlbumPageListView.count * 80 + 30
       anchors.horizontalCenter: parent.horizontalCenter
       radius: 12
       color: "#"+thisTheme.backgroundColor_2
   }
}
