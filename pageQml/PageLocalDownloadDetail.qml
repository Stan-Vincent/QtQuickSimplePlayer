//PageLocalDownloadDetail.qml
import QtQuick
import QtQuick.Dialogs
import "../qcComponent"
import "../theme"
import "./pageLocalDownloadDetail"
import "./pageLocalDownloadDetail/pageLocalDownloadDetail.js" as PageLocalDownloadJS

/*
    本地音乐与下载详情页
    展示用户本地设备中的音乐文件列表，支持导入 mp3/flac 文件
*/

Item {
    id: musicLocalDownloadPage
    // 当前主题对象
    property QCTheme thisTheme: ThemeManager.theme
    // 歌单信息（备用）
    property var musicPlayListInfo: null
    // 头部数据（当前只有"本地音乐"标签）
    property var headerData: [{headerText: "本地音乐",qml:""},
    //        {headerText: "正在下载",qml:""},
    ]
    // 内容数据来源：从全局音乐下载管理器获取
    property var contentData: p_musicDownload.data
    // 字体大小
    property real fontSize: 12
    // 当前选中的头部标签索引
    property int headerCurrent: 0
    // 当前选中的列表项索引
    property int contentCurrent: musicLocalDownloadPageListView.currentIndex
    width: parent.width
    height: parent.height

    /*
        计算 Column 内所有子组件的总高度
        children: 子组件数组, spacing: 子组件间距
        对于 Text 类型使用 contentHeight，其他组件使用 height
    */
    function getAllHeight(children,spacing) {
        var h = 0
        for(var i = 0;i < children.length;i++) {
            if(children[i] instanceof Text) {
                h += children[i].contentHeight
            } else {
                h += children[i].height
            }
        }
        h += (children.length-1) *spacing
    //        console.log("height: " + h)
        return h
    }

    // 文件选择对话框：支持选择 mp3 和 flac 格式的音乐文件
    FileDialog {
        id: fileDialog
        fileMode: FileDialog.OpenFiles
        nameFilters: ["MP3 Music Files(*.mp3)","FLAC Music Files(*.flac)"]
        acceptLabel: "确定"
        rejectLabel: "取消"
    }

    // 全局鼠标区域：控制滚动
    MouseArea {
        anchors.fill: parent
        onWheel: function (wheel) {

//            musicLocalDownloadPageListView.isWheeling = true
            var step = musicLocalDownloadPageListView.contentY
            var contentHeight = musicLocalDownloadPageListView.contentHeight
            var wheelStep = musicLocalDownloadPageListView.wheelStep
            // 最大可滚动距离 = 内容高度 - 头部高度 - 容器高度
            let maxContentY = contentHeight - musicLocalDownloadPageListView.headerItem.height - musicLocalDownloadPageListView.height
            // 向上滚动
            if(wheel.angleDelta.y >= 0) {
                if(musicLocalDownloadPageListView.contentY - wheelStep < -musicLocalDownloadPageListView.headerItem.height) {
                    step = -musicLocalDownloadPageListView.headerItem.height
                } else {
                    step = musicLocalDownloadPageListView.contentY - wheelStep
                }
                musicLocalDownloadPageListView.scrollDirection = 1
            // 向下滚动
            }  else if(wheel.angleDelta.y < 0) {
                if(musicLocalDownloadPageListView.contentY + wheelStep >= maxContentY) {
                    step = maxContentY
                } else {
                    step = musicLocalDownloadPageListView.contentY + wheelStep
                }
                musicLocalDownloadPageListView.scrollDirection = 0
            }
            musicLocalDownloadPageAni.to = step
            musicLocalDownloadPageAni.start()
        }
    }
    // 平滑滚动动画
    PropertyAnimation {
        id: musicLocalDownloadPageAni
        target: musicLocalDownloadPageListView
        property: "contentY"
        duration: 300
        easing.type: Easing.InOutQuad
        onStopped: {
//            musicLocalDownloadPageListView.isWheeling = false
        }
    }
    // 主列表视图：展示本地音乐列表
    ListView {
        id: musicLocalDownloadPageListView
        // 每次滚动的步长
        property int wheelStep: 300
        // 滚动方向：0=向下, 1=向上
        property int scrollDirection: 0
        width: parent.width
        height: parent.height
        clip: true
        currentIndex: -1
        interactive: false

        // 头部组件：标题和添加按钮
        header: HeaderItem {}
        // 底部组件
        footer: FooterItem {}
        // 数据模型绑定到下载管理器数据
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
       parent: musicLocalDownloadPageListView.contentItem
       y: -15
       width: musicLocalDownloadPageListView.width-50
       height: musicLocalDownloadPageListView.count <= 0 ? 0: musicLocalDownloadPageListView.count * 80 + 30
       anchors.horizontalCenter: parent.horizontalCenter
       radius: 12
       color: "#"+thisTheme.backgroundColor_2
    }

    // 空数据提示文本：当没有本地音乐时显示
    Text {
        parent: musicLocalDownloadPageListView
        visible: musicLocalDownloadPageListView.model.length  <= 0
        anchors.horizontalCenter: parent.horizontalCenter
        y: musicLocalDownloadPageListView.headerItem ?
           musicLocalDownloadPageListView.headerItem.height + 15 : 0

        font.pointSize: fontSize + 2
        elide: Text.ElideRight
        color:  "#" +musicLocalDownloadPage.thisTheme.fontColor
        text: "当前暂无下载的音乐!"
    }
}
