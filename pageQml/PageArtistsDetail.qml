//PageArtistsDetail.qml
import QtQuick
import "../qcComponent"
import "../theme"
import "./pageArtistsDetail"
import "./pageArtistsDetail/pageArtistsDetail.js" as PageArtistJS
/*
    歌手详情页
    展示歌手信息、热门单曲和专辑列表，支持在"热门单曲"和"专辑"两个标签间切换
*/

Item {
    id: artistsPage
    // 当前主题对象
    property QCTheme thisTheme: ThemeManager.theme
    // 歌手信息数据
    property var artistInfo: null
    // 专辑列表数据
    property var albumsData: []
    // 专辑内歌曲数据
    property var albumsMusicData: []
    // 歌手热门单曲数据
    property var hotOneMusicData: []
    // 获取到的歌手信息（从 API 返回的原始数据）
    property var getArtistInfo: null
    // 头部切换标签数据
    property var headerData: [
        {headerText: "热门单曲"},
        {headerText: "专辑"},
    ]
    // ListView 当前选中项索引
    property int contentCurrent: artistsPageListView.currentIndex
    // 当前选中的标签索引（0=热门单曲, 1=专辑）
    property int headerCurrent: 0
    // 字体大小
    property int fontSize: 12
    // 当前显示模式：0=热门单曲, 1=专辑
    property int mode: 0

    width: parent.width
    height: parent.height

    // 当外部赋值 getArtistInfo 时，自动切换到热门单曲模式加载数据
    onGetArtistInfoChanged: {
        PageArtistJS.selectMode(0)
    }

    // 全局鼠标区域：用于焦点和滚动控制
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onClicked: function (mouse){
            forceActiveFocus()
        }
        // 鼠标滚轮滚动控制
        onWheel: function (wheel) {

//            artistsPageListView.isWheeling = true
            var step = artistsPageListView.contentY
            var contentHeight = artistsPageListView.contentHeight
            var wheelStep = artistsPageListView.wheelStep
            // 最大可见滚动范围 = 列表高度 - 头部高度
            let maxContentHeight = artistsPageListView.height - artistsPageListView.headerItem.height
            // 向上滚动
            if(wheel.angleDelta.y >= 0) {
                if(artistsPageListView.contentY - wheelStep < -artistsPageListView.headerItem.height) {
                    step = -artistsPageListView.headerItem.height
                } else {
                    step = artistsPageListView.contentY - wheelStep
                }
                artistsPageListView.scrollDirection = 1
            // 向下滚动
            }  else if(wheel.angleDelta.y < 0) {
                if(artistsPageListView.contentY + wheelStep + artistsPageListView.height > contentHeight - maxContentHeight) {
                    step = contentHeight - artistsPageListView.height - maxContentHeight
                } else {
                    step = artistsPageListView.contentY + wheelStep
                }
                artistsPageListView.scrollDirection = 0
            }
            if(artistsPageListAni.to !== step) {
                artistsPageListAni.to = step
                artistsPageListAni.start()
            }
        }
    }
    // 平滑滚动动画
    PropertyAnimation {
        id: artistsPageListAni
        target: artistsPageListView
        property: "contentY"
        duration: 300
        easing.type: Easing.InOutQuad
        onStopped: {
//            artistsPageListView.isWheeling = false
        }
    }

    // 主列表视图：展示歌手的热门单曲或专辑列表
    ListView {
        id: artistsPageListView
        // 每次滚动的步长
        property int wheelStep: 300
        // 滚动方向：0=向下, 1=向上
        property int scrollDirection: 0
        width: parent.width
        height: parent.height
        clip: true
        currentIndex: -1
        interactive: false
        // 头部组件：包含歌手信息、切换标签等
        header: HeaderItem {}

        // 底部留空白
        footer: Item {
            width: parent.width
            height: 20
        }
        // 自定义滚动条
        QCScrollBar.vertical: QCScrollBar {
            handleNormalColor: "#1F" + thisTheme.iconColor
        }
    }

    // 单曲列表的背景装饰矩形（仅在热门单曲模式下显示）
    Rectangle {
       visible: mode === 0
       parent: artistsPageListView.contentItem
       y: -15
       width: artistsPageListView.width -50
       height: artistsPageListView.count <= 0 ? 0: artistsPageListView.count * 80 + 30
       anchors.horizontalCenter: parent.horizontalCenter
       radius: 12
       color: "#"+thisTheme.backgroundColor_2
    }

    // 单曲右键菜单
    OneMusicMenu {
        id: oneMusicMenu
    }

    // 切换显示模式的入口函数：mode=0 热门单曲, mode=1 专辑
    function selectMode(mode = 0) {

        PageArtistJS.selectMode(mode)
    }
    // 热门单曲列表项的显示委托
    Component {
        id: hotOneMusicDelegate
        HotOneMusicDelegate {}
    }
    // 专辑列表项的显示委托
    Component {
        id: albumsDelegate
        AlbumsDelegate {}
    }
}
