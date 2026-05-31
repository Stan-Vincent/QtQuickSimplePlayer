// ContentItem.qml
import QtQuick 2.15
import "../../qcComponent"
import "./pageMusicSearchDetail.js" as PageSearchJS

/*
    搜索页面 主体内容组件
    包含歌曲列表的Repeater，用于显示搜索结果
*/

Rectangle {
    id: content
    property double startY: parent.startY + y
    property alias contentRepeater: contentRepeater  // 暴露Repeater引用供外部控制
    width: musicSearchPageFlickable.width - 80
    height: contentRepeater.count * 80 + 30  // 根据列表项数量自动计算高度
    anchors.top: header.bottom
    anchors.topMargin: 20
    anchors.horizontalCenter: parent.horizontalCenter
    radius: 10
    color: "#" + thisTheme.backgroundColor_2

    // 歌曲列表Repeater
    Repeater {
        id: contentRepeater
        delegate: songsDelegate  // 使用OneMusicDelegate.qml中的songsDelegate
        onCountChanged: {
            // 数量变化时的处理（目前为空）
        }
    }
}
