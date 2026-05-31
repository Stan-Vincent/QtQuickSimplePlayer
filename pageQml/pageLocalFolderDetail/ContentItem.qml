// ContentItem.qml
import QtQuick 2.15
import "../../qcComponent"
import "../../theme"
import "./pageLocalFolderDetail.js" as PageLocalFolderJS
import  "../../singletonComponent"

/*
    本地文件夹 主体内容组件
    包含一个Loader，根据当前模式动态加载文件夹视图或全部视图
*/

Item {
    id: content
    property real columns: 3
    property real spacing: 20
    property real rows: 0
    property real startY: y
    property alias loaderItem: loaderItem  // 暴露Loader引用
    anchors.top: header.bottom
    anchors.topMargin: 20
    anchors.horizontalCenter: parent.horizontalCenter
    width: parent.width - (localFolderPageListView.leftMargin + localFolderPageListView.rightMargin)
    height: parent.height - header.height

    // 动态加载器：根据当前模式加载不同的视图组件
    Loader {
        id: loaderItem
        width: parent.width
        height: parent.height
    }
}
