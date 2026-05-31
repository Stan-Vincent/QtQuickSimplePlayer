// FooterItem.qml
import QtQuick 2.15
import "../../qcComponent"
import "./pageMusicSearchDetail.js" as PageSearchJS

/*
    搜索页面 底部组件
    包含分页切换栏，用于搜索结果翻页
*/

Item {
    id: footer
    property alias switchPageBar: switchPageBar  // 暴露分页栏引用

    visible: content.height>0  // 只有搜索到结果时才显示
    width: parent.width
    height: 120
    anchors.top: content.bottom
    anchors.topMargin: 20

    // 分页切换栏
    QCSwitchPageBar {
        id: switchPageBar
        width: parent.width
        height: 40
        count: musicSearchPage.pageCount  // 总页数
        maxItems: 5  // 最多显示5个页码
        preBtnSource: "qrc:/Images/dropDown.svg"
        nextBtnSource: "qrc:/Images/dropDown.svg"
        color: "#1F" + thisTheme.iconColor
        fontColor: "#"+ thisTheme.fontColor
        borderColor: "#7F" + thisTheme.iconColor

        // 页码切换时重新搜索
        onCurretIndexChanged: {
            musicSearchPage.thisPage = curretIndex
            musicSearchPageFlickable.contentY = 0
            PageSearchJS.switchPage(musicSearchPage.thisPage)
        }
    }
}
