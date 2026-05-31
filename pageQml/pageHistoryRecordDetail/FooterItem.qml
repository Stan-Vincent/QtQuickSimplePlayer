// FooterItem.qml
import QtQuick 2.15
import "../../qcComponent"
import "../../theme"
import "./pageHistoryRecordDetail.js" as PageHistoryRecordJS

/*
    最近播放 底部占位组件
    用于给ListView底部留出空白空间
*/

Item {
    width: historyRecordPageListView.width
    height: 150
}
