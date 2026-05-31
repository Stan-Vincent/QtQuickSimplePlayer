// AlbumsDelegate.qml
import QtQuick
import QtQuick.Controls
import "../../qcComponent"
import "./pageArtistsDetail.js" as PageArtistJS

/*
    歌手详情页 专辑列表委托组件
    以网格形式展示艺术家的专辑，支持懒加载和自适应列数
*/

Item {
    property var loadItem: []          // 当前在可视区域内的组件索引
    property real contentItemWidth: 160        // 专辑项宽度
    property real contentItemHeight: contentItemWidth * 1.4  // 专辑项高度（宽高比）
    property real minContentItemWidth: 160     // 最小宽度
    property real spacing: 20
    property int columns: 4  // 列数
    property int rows: 4     // 行数

    width: artistsPageListView.width - 60
    height: contentItemHeight * rows + rows * spacing

    // 父对象变化时居中
    onParentChanged: {
        if(parent != null) {
            anchors.horizontalCenter = parent.horizontalCenter
        }
    }
    onWidthChanged: {
        setContentItemSize()
    }

    // 监听滚动事件触发懒加载
    Connections {
        target: artistsPageListView
        function onContentYChanged() {
            contentItemLoaderTimer.start()
        }
    }

    Repeater {
        id: contentRepeater
        width: parent.width
        model: 0
        delegate: Item {
            property int thisRows: Math.floor(index / columns)
            property int thisColumns: Math.abs((columns * thisRows) - index)
            // 网格坐标计算
            y: if(thisRows > 0) return thisRows * contentItemHeight + thisRows*spacing
            else return 0
            x: if(thisColumns > 0) return thisColumns * contentItemWidth + (thisColumns)*spacing
            else return 0
            visible: false  // 默认隐藏，由懒加载控制
            width: contentItemWidth
            height: contentItemHeight

            // 专辑项内容：封面 + 名称 + 发布日期
            Column {
                width: parent.width
                height: parent.height
                spacing: 10
                padding: 0

                // 专辑封面
                RoundImage {
                    id: albumCoverImg
                    property bool isHoverd: false
                    width: contentItemWidth
                    height: width
                    y: isHoverd ? -15 : 0
                    source: albumsData ? albumsData[index].picUrl + "?thumbnail=" + 250 + "y" + 250 : ""
                    sourceSize: Qt.size(250,250)

                    // 悬停上移动画
                    Behavior on y {
                        NumberAnimation {
                            duration: 300
                            easing.type: Easing.InOutQuad
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        // 点击跳转到专辑详情
                        onClicked: {
                            let lb = leftBar
                            let rc = rightContent
                            let getAlbumInfo = albumsData[index]
                            var func = () => {
                                lb.thisBtnText = ""
                                rc.thisQml = "pageQml/PageMusicAlbumDetail.qml"
                                rc.item.getAlbumInfo = getAlbumInfo
                            }
                            func()
                            rightContent.push({callBack:func,name:"album: "+ getAlbumInfo.name ,data: {}})
                        }
                        onEntered: {
                            parent.isHoverd = true
                        }
                        onExited: {
                            parent.isHoverd = false
                        }
                    }
                }

                // 专辑名称
                Text {
                    width: parent.width
                    height: parent.height - albumCoverImg.height - parent.spacing*2 - createDate.height
                    elide: Text.ElideRight
                    wrapMode: Text.Wrap
                    font.pointSize: 11
                    text: albumsData[index].name
                    color: "#" + thisTheme.fontColor
                }

                // 发布日期
                Text {
                    id: createDate
                    width: parent.width
                    height: contentHeight
                    elide: Text.ElideRight
                    font.pointSize: 11
                    text: Qt.formatDateTime(new Date(albumsData[index].publishTime),"yyyy-MM-dd")
                    color: "#AF" + thisTheme.fontColor
                }
            }
        }

        // 数量变化时重新计算尺寸
        onCountChanged: {
            setContentItemSize()
        }
        Component.onCompleted: {
            contentItemLoaderTimer.start()
        }
    }

    // 防抖定时器：滚动后延迟加载
    Timer {
        id: contentItemLoaderTimer
        interval: 200
        onTriggered: {
            setContentItemLoader(artistsPageListView.contentY,albumsData)
        }
    }

    /*
        自适应组件大小和列数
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
        rows = Math.ceil(albumsData.length / columns)
    }

    /*
        懒加载函数：根据滚动位置显示/隐藏专辑项
    */
    function setContentItemLoader(contentY , arr = []) {
        if(arr.length <= 0) return
        let step = artistsPageListView.wheelStep
        let i = 0
        let rows = 0
        let t = loadItem.slice(0,loadItem.length)
        let stY = artistsPageListView.headerItem.height
        loadItem = []
        for(i = 0; i < arr.length;i++) {
            rows = Math.floor(i / columns)
            var startY = (stY + rows * contentItemHeight + (rows-1)* spacing)
            var endY = (artistsPageListView.contentY +artistsPageListView.height)
            if((startY+contentItemHeight+step) >= contentY) {
                if(startY < endY+step) {
                    loadItem.push(i)
                } else break
            }
        }
        if(loadItem[loadItem.length - 1] > contentRepeater.count ) {
            contentRepeater.model = loadItem[loadItem.length - 1]+1
        }
        let scrollDirection = artistsPageListView.scrollDirection
        if(scrollDirection === 0) {
            for(i = 0 ; i < loadItem.length;i ++) {
                contentRepeater.itemAt(loadItem[i]).visible = true
            }
        } else {
            for(i = loadItem.length - 1; i >= 0;i --) {
                contentRepeater.itemAt(loadItem[i]).visible = true
            }
        }
        for(i = 0; i < t.length;i++) {
            if(loadItem.indexOf(t[i]) === -1) {
                contentRepeater.itemAt(t[i]).visible = false
            }
        }
    }
}
