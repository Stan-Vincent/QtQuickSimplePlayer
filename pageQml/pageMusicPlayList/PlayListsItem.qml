// PlayListsItem.qml
import QtQuick 2.15
import "../../qcComponent"
import "../../theme"
import "./pageMusicPlayList.js" as PagePlayListJS
import  "../../singletonComponent"

/*
    歌单列表页面 热门歌单网格组件
    以网格形式展示热门歌单，支持懒加载和自适应列数
*/

Item {
    id: playListItem
    property var loadItem: [] // 当前在可视区域内的已加载组件索引
    property var contentData: musicPlayListPage.playListData

    property var contentItemImgSize: Qt.size(minContentItemWidth,minContentItemWidth)
    property real contentItemWidth: 220      // 每个歌单项的宽度
    property real contentItemHeight: contentItemWidth * 1.28   // 歌单项高度（宽高比）
    property real minContentItemWidth: 220   // 最小宽度
    property real spacing: 20
    property real startY: y
    property int columns: 4  // 列数
    property int rows: 4     // 行数
    property alias model: contentRepeater.model

    width: parent.width
    height: children[0].height

    // 数据变化时重新计算可见项
    onContentDataChanged: {
        delayLoaderItemTimer.start()
    }
    onColumnsChanged: {
        contentItemImgSize = Qt.size(contentItemWidth,contentItemWidth)
    }
    onWidthChanged: {
        delaySizeChangeTimer.start()
    }

    // 监听分类切换事件
    Connections {
        target: musicPlayListPage
        function onActiveCatNameChanged() {
            let getPlayListInfo = {
                cat: musicPlayListPage.activeCatName,
                limit: musicPlayListPage.limit,
                offset: 0
            }
            PagePlayListJS.setPlayListData(getPlayListInfo)
        }
    }

    // 监听滚动事件，触发懒加载
    Connections {
        target: musicPlayListPageListView
        function onContentYChanged() {
            delayLoaderItemTimer.start()
        }
    }

    Column {
        width: parent.width
        height: PagePlayListJS.getAllHeight(children,spacing)
        spacing: 20

        // "热门歌单"标题
        Item {
            id: titleItem
            width: parent.width
            height: children[0].height
            Text {
                width: contentWidth
                height: contentHeight
                anchors.verticalCenter: parent.verticalCenter
                font.pointSize: 14
                text: "热门歌单"
                color: "#7F" + thisTheme.fontColor
            }
        }

        // 歌单网格容器
        Item {
            id: contentItem
            width: parent.width
            Repeater {
                id: contentRepeater
                width: parent.width

                // 每个歌单项使用QCPlayListLable组件
                delegate: QCPlayListLable {
                    property int thisRows: Math.floor(index / playListItem.columns)
                    property int thisColumns: Math.abs((playListItem.columns * thisRows) - index)
                    // 计算网格位置
                    y: if(thisRows > 0) return thisRows * contentItemHeight + thisRows*playListItem.spacing
                    else return 0
                    x: if(thisColumns > 0) return thisColumns * contentItemWidth + (thisColumns)*playListItem.spacing
                    else return 0
                    visible: false  // 默认隐藏，由懒加载控制
                    width: contentItemWidth
                    height: contentItemHeight
                    normalColor: "#" + thisTheme.backgroundColor_2
                    hoverdColor: "#2F" + thisTheme.iconColor
                    fontColor: thisTheme.fontColor
                    button.iconSource: "qrc:/Images/player.svg"
                    button.iconColor: "#" + thisTheme.iconColor_2
                    button.color: "#FF" + thisTheme.iconColor
                    button.hovredColor: "#FF" +thisTheme.iconColor
                    imgSource: contentData[index].coverImg + "?thumbnail=" + 240 + "y" + 240
                    imgSourceSize: contentItemImgSize
                    text: contentData[index].name

                    // 点击歌单项跳转到歌单详情
                    onClicked: {
                        let lb = leftBar
                        let rc = rightContent
                        let musicPlayListInfo = JSON.parse(JSON.stringify(contentData[index]))
                        musicPlayListInfo["type"] = "歌单"
                        var func = () => {
                            lb.thisBtnText = ""
                            rc.thisQml = "pageQml/PageMusicPlayListDetail.qml"
                            rc.item.musicPlayListInfo = musicPlayListInfo
                        }
                        func()
                        rightContent.push({callBack:func,name:"playList: "+ musicPlayListInfo.name ,data: {}})
                    }
                    onBtnClicked: {
                        console.log("按钮点击")
                    }
                }

                // 数量变化时重新计算布局
                onCountChanged: {
                    delaySizeChangeTimer.start()
                }
            }
        }
    }

    // 尺寸变化后更新布局的防抖定时器
    Timer {
        id: delaySizeChangeTimer
        interval: 100
        onTriggered: {
            setContentItemLoader(musicPlayListPageListView.contentY,contentData)
            setContentItemSize()
        }
    }

    // 滚动后更新可见项的防抖定时器
    Timer {
        id: delayLoaderItemTimer
        interval: 100
        onTriggered: {
            setContentItemLoader(musicPlayListPageListView.contentY,contentData)
        }
    }

    /*
        自适应组件大小和列数
        根据容器宽度自动调整每行显示的列数
    */
    function setContentItemSize() {
        var w = width
        while(true) {
            if(w >= minContentItemWidth*(columns+1) + columns* spacing) {
                columns += 1
            } else if(w < minContentItemWidth*(columns) + (columns-1)* spacing){
                columns -= 1
            } else break
        }
        contentItemWidth = w/columns - ((columns-1) * spacing) / columns
        rows = Math.ceil(contentData.length / columns)
        contentItem.height = spacing * (rows) +contentItemHeight *(rows)
    }

    /*
        懒加载函数：根据当前滚动位置，只显示可视区域内的歌单项
    */
    function setContentItemLoader(contentY , arr = []) {
        if(arr.length <= 0) return
        let step = musicPlayListPageListView.wheelStep
        let i = 0
        let rows = 0
        let t = loadItem.slice(0,loadItem.length)
        let stY = playListItem.startY
        loadItem = []
        let startRows = contentY / contentItemHeight
        // 遍历所有歌单，找出在可视区域内的项
        for(i = 0; i < arr.length;i++) {
            rows = Math.floor(i / columns)
            var startY = (stY + rows * contentItemHeight + (rows-1)* spacing)
            var endY = (musicPlayListPageListView.contentY +musicPlayListPageListView.height)
            if((startY+contentItemHeight+step) >= contentY) {
                if(startY < endY+step) {
                    loadItem.push(i)
                } else break
            }
        }
        // 如果最后一项索引超过Repeater数量，扩展Repeater
        if(loadItem[loadItem.length - 1] >= contentRepeater.count ) {
            contentRepeater.model = loadItem[loadItem.length - 1]+1
        }
        let scrollDirection = musicPlayListPageListView.scrollDirection
        // 根据滚动方向显示组件（正向/反向）
        if(scrollDirection === 0) {
            for(i = 0 ; i < loadItem.length;i ++) {
                if(!contentRepeater.itemAt(loadItem[i])) continue
                contentRepeater.itemAt(loadItem[i]).visible = true
            }
        } else {
            for(i = loadItem.length - 1; i >= 0;i --) {
                if(!contentRepeater.itemAt(loadItem[i])) continue
                contentRepeater.itemAt(loadItem[i]).visible = true
            }
        }
        // 隐藏移出可视区域外的组件
        for(i = 0; i < t.length;i++) {
            if(loadItem.indexOf(t[i]) === -1) {
                if(!contentRepeater.itemAt(loadItem[i])) continue
                contentRepeater.itemAt(t[i]).visible = false
            }
        }
    }
}
