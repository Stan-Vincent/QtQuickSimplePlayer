// PageMusicSearchDetail.qml
import QtQuick
import QtQuick.Controls
import "../qcComponent"
import "../theme"
import "./pageMusicSearchDetail"
import "./pageMusicSearchDetail/pageMusicSearchDetail.js" as PageSearchJS
/*
    搜索页面
    支持按单曲、专辑、歌单三种类型搜索，展示搜索结果并支持分页
*/
Item {
    id: musicSearchPage
    // 当前主题对象
    property QCTheme thisTheme: ThemeManager.theme
    // 搜索类型切换标签数据
    property var headerData: [{headerText: "单曲",type:"1"},
        {headerText: "专辑",type:"10"},
        {headerText: "歌单",type:"1000"},
    ]
    // 已加载的内容项引用数组
    property var loadItem: []
    // 当前页的搜索结果数据
    property var contentData: []
    // 搜索结果的缓存缓冲区（用于翻页时暂存）
    property var contentCacheBuffer: []
    // 搜索结果的列表模型（绑定到 Repeater）
    property ListModel contentModel: ListModel{}
    // 用户输入的搜索文本
    property string searchText: ""
    // 字体大小
    property int fontSize: 12
    // 当前正在播放的歌曲索引
    property int contentCurrent: -1
    // 当前选中的搜索类型标签索引
    property int headerCurrent: 0
    // 每个搜索项的高度
    property int contentItemHeight: 80
    // 搜索结果总数
    property int allCount: 0
    // 当前已加载的结果数量
    property int count: 0
    // 每次请求的条数
    property int limit: 50
    // 当前页码
    property int thisPage: 0
    // 总页数
    property int pageCount: 0
    // 是否正在搜索中
    property bool isFind: false

    // 内容区的 Repeater 别名（供 JS 文件操作）
    property alias contentRepeater: content.contentRepeater
    // 底部翻页栏的别名（供 JS 文件操作）
    property alias switchPageBar: footer.switchPageBar

    width: parent.width
    height: parent.height

    // 搜索触发信号
    signal searchRelay()

    // 更新整个页面的函数：调用 JS 刷新所有数据
    function updateAll() {
        PageSearchJS.updateAll()
    }

    // 全局鼠标区域：用于获得焦点和滚动控制
    MouseArea {
        anchors.fill: parent
        // 鼠标滚轮滚动控制
        onWheel: function (wheel) {
            musicSearchPageFlickable.isWheeling = true
            var step = musicSearchPageFlickable.contentY
            if(wheel.angleDelta.y >= 0) {
                if(musicSearchPageFlickable.contentY - musicSearchPageFlickable.wheelStep < 0) {
                    step = 0
                } else {
                    step = musicSearchPageFlickable.contentY - musicSearchPageFlickable.wheelStep
                }
            }  else if(wheel.angleDelta.y < 0) {
                if(musicSearchPageFlickable.contentY + musicSearchPageFlickable.wheelStep +
                        musicSearchPageFlickable.height >= musicSearchPageFlickable.contentHeight) {
                    step = musicSearchPageFlickable.contentHeight - musicSearchPageFlickable.height
                } else {
                    step = musicSearchPageFlickable.contentY + musicSearchPageFlickable.wheelStep
                }
            }
            if(musicSearchPageFlickableAni.to !== step) {
                musicSearchPageFlickableAni.to = step
                musicSearchPageFlickableAni.start()
            }
        }
        // 点击页面使所有输入框失去焦点
        onClicked: function (mouse) {
            forceActiveFocus()
            console.log("鼠标穿透")
        }
    }

    // 平滑滚动动画
    PropertyAnimation {
        id: musicSearchPageFlickableAni
        target: musicSearchPageFlickable
        property: "contentY"
        duration: 300
        easing.type: Easing.InOutQuad
        onStopped: {
            musicSearchPageFlickable.isWheeling = false
//            musicSearchPageFlickable.contentYChanged(musicSearchPageFlickable.contentY)
        }
    }

    // 主滚动视图
    Flickable {
        id: musicSearchPageFlickable
        // 每次滚动的步长
        property int wheelStep: 300
        // 是否正在滚动
        property bool isWheeling: false

        anchors.fill: parent
        contentWidth: width
        // 内容总高度 = 头部 + 内容区 + 底部 + 间距
        contentHeight: header.height + content.height + footer.height +40
        clip: true
        interactive: false

        // 滚动时通知 JS 更新可见范围
        onContentYChanged: function (contentY) {
            PageSearchJS.setVisible(musicSearchPageFlickable.contentY)
        }

        // 自定义垂直滚动条
        QCScrollBar.vertical: QCScrollBar {
            handleNormalColor: "#1F" + thisTheme.iconColor
        }

        // 头部组件：搜索框和搜索类型切换标签
        HeaderItem {
            id: header
        }
        // 内容组件：搜索结果列表
        ContentItem {
            id: content
        }
        // 底部组件：分页切换栏
        FooterItem {
            id: footer
        }

    }

    // 搜索类型切换标签的委托项组件
    Component {
        id: headerDelegate
        Rectangle {
            // 是否悬停
            property bool isHoverd: false
            // 宽度根据文字自适应
            width: children[0].contentWidth + 35
            height: children[0].contentHeight + 25
            radius: width/2
            // 背景色：选中 -> 半透明；悬停 -> 更淡透明；默认 -> 透明
            color: if(headerCurrent === index) return "#2F" + thisTheme.iconColor
            else if(isHoverd) return "#1F" + thisTheme.iconColor
            else return "#00000000"

            // 背景色切换动画
            Behavior on color {
                ColorAnimation {
                    duration: 200
                    easing.type:  Easing.InOutQuad
                }
            }

            // 标签文本
            Text {
                font.pointSize: fontSize
                font.bold: headerCurrent === index
                anchors.centerIn: parent
                text: headerText
                color: "#"+ thisTheme.fontColor
            }
            // 鼠标交互区域
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true
                // 允许事件穿透到父级
                propagateComposedEvents: true
                onClicked: function (mouse) {
                    mouse.accepted = false
                    headerCurrent = index
                    // 切换搜索类型时重置页面和缓存
                    PageSearchJS.initPageCountInfo()
                    contentCacheBuffer = []
                    contentRepeater.model = null
                    PageSearchJS.search(type)
                }
                onEntered: {
                    parent.isHoverd = true
                }
                onExited: {
                    parent.isHoverd = false
                }
            }
        }
    }
    // 单曲搜索结果项的显示委托
    Component {
        id: songsDelegate
        OneMusicDelegate{}
    }
    // 歌单搜索结果项的显示委托
    Component {
        id: playListDelegate
        PlayListDelegate{}
    }
    // 专辑搜索结果项的显示委托
    Component {
        id: albumDelegate
        AlbumDelegate{}
    }

}

