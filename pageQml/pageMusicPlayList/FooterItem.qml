// FooterItem.qml
import QtQuick 2.15
import "../../qcComponent"
import "../../theme"
import "./pageMusicPlayList.js" as PagePlayListJS

/*
    歌单列表页面 底部组件
    包含"到底了"提示文本和分页切换栏
*/

Item {
    width: musicPlayListPageListView.width
    height: 150
    // 有歌单数据时才显示
    visible: playListData.length
    anchors.top: content.bottom

    // "到底了"提示
    Text {
        anchors.centerIn: parent
        font.pointSize: 12
        text: "当前已经到底咯！"
        color: "#" + thisTheme.fontColor
    }

    // 分页切换栏
    QCSwitchPageBar {
        id: switchPageBar
        width: parent.width
        height: 40
        count: Math.ceil(playListAllCount / limit)  // 总页数
        maxItems: 5  // 最多显示的页码按钮数
        preBtnSource: "qrc:/Images/dropDown.svg"
        nextBtnSource: "qrc:/Images/dropDown.svg"
        color: "#1F" + thisTheme.iconColor
        fontColor: "#"+ thisTheme.fontColor
        borderColor: "#7F" + thisTheme.iconColor

        // 页码切换时重新加载歌单数据
        onCurretIndexChanged: {
            content.playListItem.model = 0
            musicPlayListPageListView.contentY = content.playListItem.y
            let getPlayListInfo = {
                cat: musicPlayListPage.activeCatName,
                limit: musicPlayListPage.limit,
                offset: switchPageBar.curretIndex
            }
            PagePlayListJS.setPlayListData(getPlayListInfo)
        }
    }
}
