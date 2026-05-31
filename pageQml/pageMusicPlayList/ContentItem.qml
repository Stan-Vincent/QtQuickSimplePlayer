// ContentItem.qml
import QtQuick 2.15
import "../../qcComponent"
import "../../theme"
import "./pageMusicPlayList.js" as PagePlayListJS
import  "../../singletonComponent"

/*
    歌单列表页面 主体内容组件
    包含精品歌单和热门歌单两个子组件
*/

Item {
    id: content
    property alias playListItem: playListItem       // 热门歌单列表组件引用
    property alias boutiquePlayListItem: boutiquePlayListItem  // 精品歌单列表组件引用
    property real columns: 3
    property real spacing: 20
    property real rows: 0
    property real startY: y
    anchors.top: header.bottom
    anchors.topMargin: 30
    anchors.horizontalCenter: parent.horizontalCenter
    width: parent.width - (musicPlayListPageListView.leftMargin + musicPlayListPageListView.rightMargin)
    height: children[0].height

    // 垂直排列精品歌单和热门歌单
    Column {
        width: parent.width
        height: PagePlayListJS.getAllHeight(children,spacing)
        spacing: 15

        // 精品歌单
        BoutiquePlayListItem {
            id: boutiquePlayListItem
            startY: y
        }

        // 热门歌单
        PlayListsItem {
            id: playListItem
            startY: y
        }
    }
}
