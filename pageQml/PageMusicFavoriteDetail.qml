// PageMusicFavoriteDetail.qml
import QtQuick
import "../qcComponent"
import "../theme"
import "./pageMusicFavoriteDetail"
import  "../singletonComponent"

/*
    我的喜欢音乐详情页
    展示用户标记为"喜欢"的所有音乐列表
*/

Item {
    id: musicFavoritePage
    // 当前主题对象
    property QCTheme thisTheme: ThemeManager.theme
    // 喜欢音乐的数据来源：从 FavoriteManager 单例获取
    property var contentData: FavoriteManager.data
    // 字体大小
    property int fontSize: 12
    // 当前选中的列表项索引
    property int contentCurrent: musicFavoritePageListView.currentIndex

    width: parent.width
    height: parent.height



    // 全局鼠标区域：控制滚动
    MouseArea {
        anchors.fill: parent
        onWheel: function (wheel) {

//            musicFavoritePageListView.isWheeling = true
            var step = musicFavoritePageListView.contentY
            var contentHeight = musicFavoritePageListView.contentHeight
            var wheelStep = musicFavoritePageListView.wheelStep
            // 最大可滚动距离 = 内容高度 - 头部高度 - 容器高度
            let maxContentY = contentHeight - musicFavoritePageListView.headerItem.height - musicFavoritePageListView.height
            // 向上滚动
            if(wheel.angleDelta.y >= 0) {
                if(musicFavoritePageListView.contentY - wheelStep <= -musicFavoritePageListView.headerItem.height) {
                    step = -musicFavoritePageListView.headerItem.height
                } else {
                    step = musicFavoritePageListView.contentY - wheelStep
                }
                musicFavoritePageListView.scrollDirection = 1
            // 向下滚动
            }  else if(wheel.angleDelta.y < 0) {
                if(musicFavoritePageListView.contentY + wheelStep >= maxContentY) {
                    step = maxContentY

                } else {
                    step = musicFavoritePageListView.contentY + wheelStep
                }
                musicFavoritePageListView.scrollDirection = 0
            }
            musicFavoritePageAni.to = step
            musicFavoritePageAni.start()
        }
    }
    // 平滑滚动动画
    PropertyAnimation {
        id: musicFavoritePageAni
        target: musicFavoritePageListView
        property: "contentY"
        duration: 300
        easing.type: Easing.InOutQuad
        onStopped: {
//            musicFavoritePageListView.isWheeling = false
        }
    }

    // 主列表视图：展示喜欢的音乐列表
    ListView {
        id: musicFavoritePageListView
        // 每次滚动的步长
        property int wheelStep: 300
        // 滚动方向：0=向下, 1=向上
        property int scrollDirection: 0
        width: musicFavoritePage.width
        height: musicFavoritePage.height
        clip: true
        currentIndex: -1
        interactive: false
        // 头部组件：标题等
        header: HeaderItem {}
        // 底部组件
        footer: FooterItem {}
        // 数据模型绑定到喜欢音乐列表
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

    // 音乐列表项显示委托
    Component {
        id: listViewDelegate
        OneMusicDelegate {}
    }
    // 列表项的背景装饰矩形
    Rectangle {
       parent: musicFavoritePageListView.contentItem
       y: -15
       width: musicFavoritePageListView.width-50
       height: musicFavoritePageListView.count <= 0 ? 0: musicFavoritePageListView.count * 80 + 30
       anchors.horizontalCenter: parent.horizontalCenter
       radius: 12
       color: "#"+thisTheme.backgroundColor_2
    }

    // 空数据提示文本：当喜欢列表为空时显示
    Text {
        parent: musicFavoritePageListView
        visible: musicFavoritePageListView.model.length  <= 0
        anchors.horizontalCenter: parent.horizontalCenter
        y: musicFavoritePageListView.headerItem ?
           musicFavoritePageListView.headerItem.height + 15 : 0

        font.pointSize: fontSize + 2
        elide: Text.ElideRight
        color:  "#" +musicFavoritePage.thisTheme.fontColor
        text: "去添加你喜欢的音乐吧!"
    }


}
