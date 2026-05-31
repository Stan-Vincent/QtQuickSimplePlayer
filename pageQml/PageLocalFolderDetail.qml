import QtQuick
import QtQuick.Controls
import Qt.labs.platform
import Qt.labs.folderlistmodel
import "../qcComponent"
import "../theme"
import "./pageLocalFolderDetail"
import "./pageLocalFolderDetail/pageLocalFolderDetail.js" as PageLocalFolderJS

/*
    本地文件夹详情页
    管理本地音乐文件夹，支持添加文件夹并扫描其中的 mp3 文件，
    以"全部"和"文件夹"两种模式展示本地音乐列表
*/

Item {
    id: localFolderPage
    // 当前主题对象
    property QCTheme thisTheme: ThemeManager.theme
    // 所有已添加的文件夹及其音乐文件数据
    property var foldersData: []
    // 当前展示的内容数据（默认取第一个文件夹的内容）
    property var contentData: foldersData.length ? foldersData[0].data : []
    // 头部切换标签数据
    property var headerData: [
        {"name":"全部", "mode":0},
        {"name":"文件夹","mode":1},
    ]
    // 文件夹数据的持久化文件路径
    property string foldersDataSavePath: "userInfo/foldersInfo.json"
    // 字体大小
    property real fontSize: 12
    // 内容加载器别名（供外部操作）
    property alias loaderItem: content.loaderItem
    // 当前显示模式：0=全部音乐, 1=按文件夹浏览
    property int mode: 0
    width: parent.width
    height: parent.height

    // 数据变更信号：数据变化时自动保存到文件
    signal dataValueChanged()

    // 监听 dataValueChanged 信号，保存文件夹数据到 JSON 文件
    onDataValueChanged: {
        QCTool.writeFile(foldersDataSavePath,JSON.stringify(foldersData))
    }

    // 组件初始化时从本地文件加载已保存的文件夹数据
    Component.onCompleted: {
        let t = QCTool.readFile(foldersDataSavePath)
        try {
            t = JSON.parse(t)
        } catch(err) {
            t = []
            console.log("PageLocalFolderDetail.qml: " + err)
        }
        foldersData = t
        // 根据当前模式刷新界面
        PageLocalFolderJS.selectMode(mode)
    }


    // 全局鼠标区域：控制滚动
    MouseArea {
        anchors.fill: parent
        onWheel: function (wheel) {

//            localFolderPage.isWheeling = true
            var step = localFolderPageListView.contentY
            var contentHeight = localFolderPageListView.contentHeight
            var wheelStep = localFolderPageListView.wheelStep
            // 计算最大可滚动距离
            let maxContentY = contentHeight - localFolderPageListView.height + localFolderPageListView.bottomMargin
            // 向上滚动
            if(wheel.angleDelta.y >= 0) {
                if(localFolderPageListView.contentY - wheelStep <= -localFolderPageListView.topMargin) {
                    step = -localFolderPageListView.topMargin
                } else {
                    step = localFolderPageListView.contentY - wheelStep
                }
                localFolderPageListView.scrollDirection = 1
            // 向下滚动
            }  else if(wheel.angleDelta.y < 0) {
                if(localFolderPageListView.contentY + wheelStep >= maxContentY) {
                    step = maxContentY
                } else {
                    step = localFolderPageListView.contentY + wheelStep
                }
                localFolderPageListView.scrollDirection = 0
            }
            localFolderPageAni.to = step
            localFolderPageAni.start()
        }
    }
    // 平滑滚动动画
    PropertyAnimation {
        id: localFolderPageAni
        target: localFolderPageListView
        property: "contentY"
        duration: 300
        easing.type: Easing.InOutQuad
        onStopped: {
//            localFolderPage.isWheeling = false
        }
    }

    // 本地文件夹文件扫描模型：递归扫描指定文件夹中的 mp3 文件
    FolderListModel {
        id: folderListModel
        nameFilters: ["*.mp3"]
        folder: folderDialog.folder
        // 当选择的文件夹变化时，调用 JS 添加文件夹
        onFolderChanged: {
            PageLocalFolderJS.addFolder(folder.toString())
        }
    }

    // 文件夹选择对话框
    FolderDialog {
        id: folderDialog
    }

    // 主滚动视图
    Flickable {
        id: localFolderPageListView
        // 每次滚动的步长
        property int wheelStep: 300
        // 滚动方向：0=向下, 1=向上
        property int scrollDirection: 0
        property int currentIndex: -1
        leftMargin: 20
        rightMargin: 20
        topMargin: 20
        bottomMargin: 40
        width: parent.width
        height: parent.height
        clip: true
        interactive: false
        // 初始内容高度等于容器高度（由子组件撑开）
        contentHeight: height
        // 自定义滚动条
        QCScrollBar.vertical: QCScrollBar {
            handleNormalColor: "#1F" + thisTheme.iconColor
        }
        // 头部组件：模式切换标签、添加文件夹按钮等
        HeaderItem {
            id: header
        }
        // 内容组件：音乐列表或文件夹浏览视图
        ContentItem {
            id: content
        }
        // 底部组件
        FooterItem {
            id: footer
        }
    }

}
