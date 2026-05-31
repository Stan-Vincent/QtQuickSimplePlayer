import QtQuick
import QtQuick.Controls
import "../../qcComponent"
import "../../theme"

// 发现音乐 - 新歌速递内容组件
// 展示最新音乐列表，按地区分类，支持懒加载
Item {
    id: newMusicContent

    // 当前主题对象
    property QCTheme thisTheme: ThemeManager.theme

    // 头部地区分类数据: 全部/华语/欧美/韩国/日本
    property var headerData: [{name:"全部",type:"0"},
    {name:"华语",type:"7"},
    {name:"欧美",type:"96"},
    {name:"韩国",type:"8"},
    {name:"日本",type:"16"},]

    // 歌曲列表数据
    property var contentData: []
    // 当前已加载的可见组件索引列表（用于懒加载优化）
    property var loadItem: []
    // 字体大小
    property double fontSize: 11
    // 起始Y坐标
    property double startY: parent.y
    // 每个歌曲项的高度
    property int contentItemHeight: 80
    // 当前选中的歌曲索引
    property int current: -1
    // 当前选中的地区分类索引
    property int headerCurrent: 0

    width: parent.width
    height: header.height + content.height + 80

    // 当地区分类切换时，重新加载歌曲列表
    onHeaderCurrentChanged: {
        setContentModel()
    }

    // 地区分类头部行
    Row {
        id: header
        width: newMusicContent.width * 0.9
        height: 15
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 10

        // 重复生成地区分类标签
        Repeater {
            model: ListModel{}
            delegate: headerDelegate
            // 初始化时加载分类数据
            Component.onCompleted:  {
                model.append(headerData)
            }
        }
    }

    // 地区分类标签委托组件
    Component {
        id: headerDelegate
        Text {
            property bool isHoverd: false
            font.weight: 1
            // 当前选中的分类或悬停时加粗
            font.bold: newMusicContent.headerCurrent === index || isHoverd
            font.pointSize: newMusicContent.fontSize
            text: name  // 显示分类名称
            color: "#c3c3c3"
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                // 点击切换分类
                onClicked: {
                    newMusicContent.headerCurrent = index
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

    // 歌曲列表容器
    Rectangle {
        id: content
        property double startY: parent.startY + y
        width: newMusicContent.width * .9
        anchors.top: header.bottom
        anchors.topMargin: 20
        anchors.horizontalCenter: parent.horizontalCenter
        clip: false
        radius: 10
        Item {
            width: parent.width - 20
            anchors.horizontalCenter: parent.horizontalCenter
            // 歌曲列表项的Repeater
            Repeater {
                id: contentRepeater
                delegate: contentDelegate
                // 当列表数量变化时，更新懒加载状态
                onCountChanged: {
                    setContentItemLoader(findMusicFlickable.contentY)
                }
            }
        }
        // 初始化时加载歌曲数据
        Component.onCompleted: {
            setContentModel()
        }
    }

    // 单首歌曲委托项组件
    Component {
        id: contentDelegate
        Rectangle {
            property bool isHoverd: false
            width: content.width - 20
            height: newMusicContent.contentItemHeight
            visible: false  // 默认隐藏，由懒加载控制显示
            radius: 10
            // Y坐标：按索引排列，每个项目间隔contentItemHeight
            y: index * newMusicContent.contentItemHeight + 10
            // 背景色：选中时为半透明主题色，悬停时为浅半透明，否则透明
            color: if(newMusicContent.current === index) return "#2F" + thisTheme.iconColor
            else if(isHoverd) return "#1F" + thisTheme.iconColor
            else return "#00000000"
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true

                // 双击播放该歌曲
                onDoubleClicked: {
                    var musicInfo = [{
                        id: contentData[index].id,name: contentData[index].name,artists: contentData[index].artists,album: contentData[index].album,
                        url: "", coverImg: contentData[index].coverImg,allTime: contentData[index].allTime
                    }]
                    // 检查歌曲是否已在播放列表中
                    var findIndex = p_music_Player.thisPlayListInfo.findIndex( o => o.id === contentData[index].id)
                    if(findIndex === -1) {
                        // 不在列表中则插入到当前播放位置之后
                        p_music_Player.thisPlayListInfo.splice(p_music_Player.thisPlayingCurrent+1,0,contentData[index])
                        p_music_Player.thisPlayListInfoChanged()
                        p_music_Player.thisPlayingCurrent += 1
                    } else {
                        // 已在列表中则直接跳转到该位置
                        p_music_Player.thisPlayingCurrent = findIndex
                    }

                    p_music_Player.playMusic(contentData[index].id,musicInfo[0])
                }

                // 单击选中该歌曲
                onClicked: {
                    newMusicContent.current = index
                }
                onEntered: {
                    parent.isHoverd = true
                }
                onExited: {
                    parent.isHoverd = false
                }

                // 歌曲信息行布局
                Row {
                    width: parent.width - 20
                    height: parent.height - 20
                    anchors.centerIn: parent
                    spacing: 10

                    // 序号 + 封面图
                    Row {
                        width: 90
                        height: 60
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10
                        Text {
                            horizontalAlignment: Text.AlignHCenter
                            anchors.verticalCenter: parent.verticalCenter
                            font.pointSize: fontSize
                            font.weight: 2
                            elide: Text.ElideRight
                            text: index+1  // 显示序号（从1开始）
                            color: "#"+ thisTheme.fontColor
                        }
                        // 歌曲封面圆形图片
                        RoundImage {
                            id: coverImg
                            width: 60
                            height: width
                            anchors.verticalCenter: parent.verticalCenter
                            source:  contentData[index].coverImg + "?thumbnail=" + 70 + "y" + 70
                            sourceSize: Qt.size(70,70)
                        }
                    }

                    // 歌曲名称
                    Text {
                        width: parent.width * .3
                        horizontalAlignment: Text.AlignLeft
                        anchors.verticalCenter: parent.verticalCenter
                        font.pointSize: fontSize
                        font.weight: 2
                        elide: Text.ElideRight
                        text: contentData[index].name
                        color: "#"+ thisTheme.fontColor
                    }

                    // 艺术家列表（可点击跳转到艺术家详情）
                    Row {
                        id: artistsList
                        property int thisIndex: index
                        width: parent.width *.3 - 50
                        clip: true
                        spacing: 0
                        anchors.verticalCenter: parent.verticalCenter
                        Repeater {
                            id: artistsRepeater
                            model: contentData[artistsList.thisIndex].artists.length
                            delegate: Text {
                                id: artistsText
                                property int currentIndex: index
                                property bool isHoverd: false
                                height: contentHeight
                                anchors.verticalCenter: parent.verticalCenter
                                font.weight: 2
                                font.pointSize: fontSize - 1
                                // 艺术家名字之间用" / "分隔
                                text: if(index === contentData[artistsList.thisIndex].artists.length - 1) return contentData[artistsList.thisIndex].artists[index].name
                                else return contentData[artistsList.thisIndex].artists[index].name + " / "
                                color: isHoverd ? "#"+ thisTheme.fontColor : "#AF"+ thisTheme.fontColor

                                // 监听容器宽度变化，自动调整文本省略
                                Connections {
                                    target: artistsList
                                    function onWidthChanged() {
                                        artistsText.surplusWidth()
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    // 点击艺术家跳转到艺术家详情页
                                    onClicked: {
                                        let lb = leftBar
                                        let rc = rightContent
                                        let getArtistInfo = contentData[artistsList.thisIndex].artists[index]
                                        var func = () => {
                                            lb.thisBtnText = ""
                                            rc.thisQml = "pageQml/PageArtistsDetail.qml"
                                            rc.item.getArtistInfo = getArtistInfo
                                        }
                                        func()
                                        rightContent.push({callBack:func,name:"artist: "+ getArtistInfo.name ,data: {}})
                                    }
                                    onEntered: {
                                        parent.isHoverd = true
                                    }
                                    onExited: {
                                        parent.isHoverd = false
                                    }
                                }

                                // 自适应宽度函数：计算当前文本在剩余空间中的显示方式
                                function surplusWidth() {
                                    let ch = null
                                    let allWidth = 0
                                    for(let i = 0; i <= artistsText.currentIndex;i++) {
                                        allWidth += artistsRepeater.itemAt(i).contentWidth
                                    }
                                    let surplusW = artistsList.width - allWidth
                                    if(surplusW >= 0) {
                                        // 空间充足，不省略
                                        elide = Text.ElideNone
                                        width = contentWidth
                                    } else {
                                        // 空间不足，逐步缩小并省略
                                        if(width - Math.abs(surplusW) < width) {
                                            elide = Text.ElideRight
                                            width = width - Math.abs(surplusW)
                                        } else {
                                            width = 0
                                        }
                                    }
                                }
                            }
                            // 初始化时设置艺术家行高度
                            Component.onCompleted: {
                                artistsList.height = itemAt(0).height
                            }
                        }
                    }

                    // 专辑名称（可点击跳转到专辑详情）
                    MouseArea {
                        property bool isHoverd: false
                        width: parent.width *.3 - 80
                        height: children[0].height
                        anchors.verticalCenter: parent.verticalCenter
                        cursorShape: Qt.PointingHandCursor
                        hoverEnabled: true
                        onClicked: {
                            let lb = leftBar
                            let rc = rightContent
                            let getAlbumInfo = contentData[artistsList.thisIndex].album
                            var func = () => {
                                lb.thisBtnText = ""
                                rc.thisQml = "pageQml/PageMusicAlbumDetail.qml"
                                rc.item.getAlbumInfo = getAlbumInfo
                            }
                            func()
                            rightContent.push({callBack:func,name:"album: "+ getAlbumInfo.name ,data: {}})
                        }
                        onEntered: {
                            isHoverd = true
                        }
                        onExited: {
                            isHoverd = false
                        }
                        Text {
                            width: parent.width
                            height: contentHeight
                            horizontalAlignment: Text.AlignLeft
                            anchors.verticalCenter: parent.verticalCenter
                            font.pointSize: fontSize - 1
                            font.weight: 2
                            elide: Text.ElideRight
                            text: contentData[index].album.name
                            color: parent.isHoverd ? "#"+ thisTheme.fontColor : "#AF"+ thisTheme.fontColor
                        }
                    }

                    // 歌曲时长
                    Text {
                        width: parent.width *.1
                        horizontalAlignment: Text.AlignLeft
                        anchors.verticalCenter: parent.verticalCenter
                        font.pointSize: fontSize - 2
                        font.weight: 2
                        elide: Text.ElideRight
                        text: contentData[index].allTime
                        color: "#"+ thisTheme.fontColor
                    }
                }
            }
        }
    }

    // 设置内容数据模型：根据当前分类获取音乐列表
    function setContentModel() {
        content.height = 0

        // 获取音乐详情后的回调
        var musicDetailCallBack = res => {
            contentData = res.data
            content.height = contentData.length * 80 + 20
            setContentItemLoader(findMusicFlickable.contentY)
        }
        // 获取新歌列表后的回调（再通过id获取详细信息）
        var newMusiccallBack = res => {
            var ids = res.data.map(obj => {return obj.id})
            ids = ids.join(',')
            p_musicRes.getMusicDetail({ids: ids,callBack:musicDetailCallBack})
        }
        // 发起新歌列表请求
        p_musicRes.getNewMusic({type: headerData[headerCurrent].type,callBack:newMusiccallBack})
    }

    // 懒加载函数：根据滚动位置显示/隐藏歌曲项
    function setContentItemLoader(contentY) {
        if(contentData.length <= 0) return
        var step = findMusicFlickable.wheelStep
        var i = 0
        // 保存之前的加载状态
        var t = loadItem.slice(0,loadItem.length)
        loadItem = []
        // 遍历所有歌曲，判断哪些在当前可视区域内
        for(i = 0; i < contentData.length;i++) {
            var startY = (content.startY + i * contentItemHeight)
            var endY = (findMusicFlickable.contentY +findMusicFlickable.height)
            if(startY+step >= contentY) {
                if(startY < endY+step) {
                    loadItem.push(i)
                } else break
            }
        }

        // 如果最后一项的索引超过Repeater数量，则扩展Repeater模型
        if(loadItem[loadItem.length - 1] > contentRepeater.count ) {
            contentRepeater.model = loadItem[loadItem.length - 1]+1
        }

        // 显示当前可视区域内的组件
        for(i = 0; i < loadItem.length;i++) {
            contentRepeater.itemAt(loadItem[i]).visible = true
        }
        // 隐藏移出可视区域的组件
        for(i = 0; i < t.length;i++) {
            if(loadItem.indexOf(t[i]) === -1) {
                contentRepeater.itemAt(t[i]).visible = false
            }
        }
    }
}
