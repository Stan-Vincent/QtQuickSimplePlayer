//PageHistoryRecordDetail.qml
import QtQuick
import QtQuick.Dialogs
import "../qcComponent"
import "../theme"
import "../singletonComponent"
import "./pageHistoryRecordDetail"
import "./pageHistoryRecordDetail/pageHistoryRecordDetail.js" as PageHistoryRecordJS

/*
    最近播放历史记录详情页
    展示用户最近播放过的音乐列表，支持单曲操作
*/

Item {
    id: historyRecordPage
    // 当前主题对象
    property QCTheme thisTheme: ThemeManager.theme
    // 歌单信息（备用）
    property var musicPlayListInfo: null
    // 头部数据（当前只有"单曲"标签）
    property var headerData: [{headerText: "单曲",qml:""},
    ]
    // 历史记录数据来源：从 HistoryRecordManager 单例获取
    property var contentData: HistoryRecordManager.getData()
    // 字体大小
    property int fontSize: 12
    // 当前选中的头部标签索引
    property int headerCurrent: 0
    // 当前选中的列表项索引
    property int contentCurrent: historyRecordPageListView.currentIndex
    width: parent.width
    height: parent.height


    // 全局鼠标区域：控制滚动
    MouseArea {
        anchors.fill: parent
        onWheel: function (wheel) {

//            historyRecordPageListView.isWheeling = true
            var step = historyRecordPageListView.contentY
            var contentHeight = historyRecordPageListView.contentHeight
            var wheelStep = historyRecordPageListView.wheelStep
            // 最大可滚动距离 = 内容高度 - 头部高度 - 容器高度
            let maxContentY = contentHeight - historyRecordPageListView.headerItem.height - historyRecordPageListView.height
            // 向上滚动
            if(wheel.angleDelta.y >= 0) {
                if(historyRecordPageListView.contentY - wheelStep <= -historyRecordPageListView.headerItem.height) {
                    step = -historyRecordPageListView.headerItem.height
                } else {
                    step = historyRecordPageListView.contentY - wheelStep
                }
                historyRecordPageListView.scrollDirection = 1
            // 向下滚动
            }  else if(wheel.angleDelta.y < 0) {
                if(historyRecordPageListView.contentY + wheelStep >= maxContentY) {
                    step = maxContentY
                } else {
                    step = historyRecordPageListView.contentY + wheelStep
                }
                historyRecordPageListView.scrollDirection = 0
            }
            historyRecordPageAni.to = step
            historyRecordPageAni.start()
        }
    }
    // 平滑滚动动画
    PropertyAnimation {
        id: historyRecordPageAni
        target: historyRecordPageListView
        property: "contentY"
        duration: 300
        easing.type: Easing.InOutQuad
        onStopped: {
//            historyRecordPageListView.isWheeling = false
        }
    }
    // 主列表视图：展示历史记录音乐列表
    ListView {
        id: historyRecordPageListView
        // 每次滚动的步长
        property int wheelStep: 300
        // 滚动方向：0=向下, 1=向上
        property int scrollDirection: 0
        width: historyRecordPage.width
        height: historyRecordPage.height
        clip: true
        currentIndex: -1
        interactive: false

        // 头部组件：标题和模式切换
        header: HeaderItem {}
        // 底部组件
        footer: FooterItem {}
        // 数据模型绑定到历史记录数据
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
       parent: historyRecordPageListView.contentItem
       y: -15
       width: historyRecordPageListView.width-50
       height: historyRecordPageListView.count <= 0 ? 0: historyRecordPageListView.count * 80 + 30
       anchors.horizontalCenter: parent.horizontalCenter
       radius: 12
       color: "#"+thisTheme.backgroundColor_2
    }
    // 空数据提示文本：当历史记录为空时显示
    Text {
        parent: historyRecordPageListView
        visible: historyRecordPageListView.model.length  <= 0
        anchors.horizontalCenter: parent.horizontalCenter
        y: historyRecordPageListView.headerItem ?
           historyRecordPageListView.headerItem.height + 15 : 0

        font.pointSize: fontSize + 2
        elide: Text.ElideRight
        color:  "#" +historyRecordPage.thisTheme.fontColor
        text: "当前暂无历史记录!"
    }

}
