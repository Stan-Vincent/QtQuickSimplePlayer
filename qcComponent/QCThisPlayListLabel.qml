import QtQuick
import QtQuick.Controls
import Qt5Compat.GraphicalEffects
import "./menu"
import "../theme"
import "../singletonComponent"

/*
 * 当前播放列表组件
 * 侧边弹出式列表，显示当前播放队列中的所有歌曲，支持双击播放、右键菜单（添加到歌单/下载/删除）
 */
Item {
    id: qcThisPlayListLabel

    /** 当前播放列表数据（来自播放器单例） */
    property var contentData: p_music_Player.thisPlayListInfo

    /** 列表项字号 */
    property int fontSize: 11

    /** 当前播放歌曲的文字高亮色 */
    property string activeFontColor: "WHITE"

    /** 普通文字颜色 */
    property string fontColor: "WHITE"

    /** 列表背景色 */
    property string backgroundColor: "#FAF2F1"

    /** 列表项默认背景色 */
    property string labelColor: "WHITE"

    /** 列表项悬停背景色 */
    property string labelHoverdColor: "WHITE"

    /** 起始X坐标（动画起始位置） */
    property real startX: 0

    /** 起始Y坐标 */
    property real startY: 0

    width: 350
    height: 500
    x: startX
    y: startY
    visible: false
    opacity: 0

    /** 列表背景层（含阴影效果） */
    Item {
        anchors.fill: parent

        /** 圆角背景矩形 */
        Rectangle {
            id: popupBackground
            anchors.fill: parent
            radius: 8
            color: backgroundColor
        }

        /** 投影阴影 */
        DropShadow {
            z: -1
            width: popupBackground.width
            height: popupBackground.height
            horizontalOffset: 0
            verticalOffset: 3
            radius: 8.0
            color: "#2F000000"
            source: popupBackground
        }
    }

    /** 列表内容区域 */
    Item {
        width: parent.width
        height: parent.height

        /** 阻止鼠标滚轮穿透 */
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onWheel: function (wheel) {
                // 阻止滚轮事件
            }
        }

        /** 当前播放列表 */
        ListView {
            id: qcThisPlayListLabelListView
            width: parent.width
            height: parent.height
            clip: true
            currentIndex: -1

            /** 列表头部：显示当前歌曲信息和操作按钮 */
            header: Item {
                width: qcThisPlayListLabel.width - 40
                height: children[0].height + 20
                anchors.horizontalCenter: parent.horizontalCenter

                Column {
                    anchors.top: parent.top
                    anchors.topMargin: 20
                    width: parent.width
                    height: setHeight(children,spacing)
                    spacing: 10

                    /** 当前播放歌曲名称 */
                    Text {
                        width: parent.width
                        height: contentHeight
                        font.pointSize: fontSize + 2
                        wrapMode: Text.Wrap
                        color: fontColor
                        text: "当前播放 " + p_music_Player.thisPlayMusicInfo.name
                    }

                    /** 总数统计和清空按钮行 */
                    Item {
                        width: parent.width
                        height: children[0].contentHeight

                        /** 歌曲总数 */
                        Text {
                            font.pointSize: fontSize
                            elide: Text.ElideRight
                            color: fontColor
                            text: "总共: " + p_music_Player.thisPlayListInfo.length
                        }

                        /** 清空列表按钮 */
                        Text {
                            anchors.right: parent.right
                            font.pointSize: fontSize
                            elide: Text.ElideRight
                            color: fontColor
                            text: "清空列表"
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    // 重置当前播放信息
                                    p_music_Player.thisPlayMusicInfo = {
                                        "id":"",
                                        "name":"",
                                        "artists": [{"id":"","name":""}],
                                        "album": {"id":"","name":""},
                                        "coverImg":"",
                                        "url":"",
                                        "allTime":"00:00",
                                    }
                                    p_music_Player.thisPlayingCurrent = -1
                                    p_music_Player.thisPlayListInfo = []
                                }
                            }
                        }
                    }

                    /** 分隔线 */
                    Rectangle {
                        width: parent.width
                        height: 1
                        radius: width/2
                        color: fontColor
                    }
                }
            }

            /** 列表数据模型 */
            model: contentData.length

            /** 列表项委托 */
            delegate: listViewDelegate

            /** 当前索引变化时，将播放图标移动到对应列表项 */
            onCurrentIndexChanged: {
                if(currentItem != null) {
                    puausePlayIcon.parent = itemAtIndex(currentIndex)
                } else {
                    puausePlayIcon.parent = this
                }
                console.log("index: "+ currentIndex +" currentItem" +itemAtIndex(currentIndex))
            }

            /** 初始化时将播放图标定位到当前项 */
            Component.onCompleted: {
                if(currentItem != null) {
                   puausePlayIcon.parent = currentItem
                } else {
                    puausePlayIcon.parent = this
                }
            }

            /** 监听播放器当前播放索引变化，同步列表高亮 */
            Connections {
                target: p_music_Player
                function onThisPlayingCurrentChanged() {
                    qcThisPlayListLabelListView.currentIndex = p_music_Player.thisPlayingCurrent
                }
            }
        }
    }

    /** 列表项委托组件定义 */
    Component {
        id: listViewDelegate
        Rectangle {
            property bool isHoverd: false

            /** 当前播放的项目使用高亮色，其他使用普通色 */
            property string fontColor: if(p_music_Player.thisPlayingCurrent === index) return activeFontColor
            else return qcThisPlayListLabel.fontColor

            width: qcThisPlayListLabel.width
            height: children[0].height
            color: if(isHoverd) return labelHoverdColor       // 悬停高亮色
                   else if(index % 2) return backgroundColor  // 偶数行
                   else return labelColor                      // 奇数行

            MouseArea{
                width: qcThisPlayListLabel.width
                height: children[0].height + 15
                acceptedButtons: Qt.RightButton | Qt.LeftButton
                hoverEnabled: true

                /** 双击播放该歌曲 */
                onDoubleClicked: {
                    p_music_Player.thisPlayingCurrent = index
                    p_music_Player.playMusic(contentData[index].id,p_music_Player.thisPlayListInfo[index])
                    console.log("当前index: " + index)
                }

                /** 右键弹出菜单 */
                onClicked: function (mouse){
                    if(mouse.button === Qt.RightButton) {
                        rightMenu.playListCurrent = index
                        rightMenu.parent = this
                        rightMenu.x = mouseX
                        rightMenu.y = mouseY
                        rightMenu.open()
                    }
                }

                onExited: {
                    parent.isHoverd = false
                }
                onEntered: {
                    parent.isHoverd = true
                }

                /** 歌曲信息行：歌名、艺术家、专辑、时长 */
                Row {
                    width: parent.width - 40
                    height: children[0].contentHeight
                    anchors.centerIn: parent
                    spacing: 10

                    /** 歌曲名称 */
                    Text {
                        width: parent.width * .3
                        horizontalAlignment: Text.AlignLeft
                        anchors.verticalCenter: parent.verticalCenter
                        font.pointSize: fontSize - 1
                        elide: Text.ElideRight
                        text: contentData[index].name
                        color: fontColor
                    }

                    /** 艺术家列表（支持点击跳转） */
                    Row {
                        id: artistsList
                        property int thisIndex: index
                        width: parent.width *.3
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

                                /** 多个艺术家之间用 " / " 分隔 */
                                text: if(index === contentData[artistsList.thisIndex].artists.length - 1) return contentData[artistsList.thisIndex].artists[index].name
                                else return contentData[artistsList.thisIndex].artists[index].name + " / "
                                color: fontColor

                                /** 监听父容器宽度变化，触发自适应截断 */
                                Connections {
                                    target: artistsList
                                    function onWidthChanged() {
                                        artistsText.surplusWidth()
                                    }
                                }

                                /** 点击艺术家名称跳转到艺术家详情页 */
                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        let lb = leftBar
                                        let rc = rightContent
                                        let getArtistInfo = contentData[artistsList.thisIndex].artists[index]
                                        if(getArtistInfo.id === "") return

                                        var func = () => {
                                            lb.thisBtnText = ""
                                            rc.thisQml = "pageQml/PageArtistsDetail.qml"
                                            rc.item.getArtistInfo = getArtistInfo
                                        }
                                        func()
                                        rightContent.push({callBack:func,name: "artist: "+lb.thisBtnText ,data: {}})
                                    }

                                    onEntered: {
                                        parent.isHoverd = true
                                    }
                                    onExited: {
                                        parent.isHoverd = false
                                    }
                                }

                                /**
                                 * 自适应宽度：根据可用空间决定是否截断文本
                                 * 如果所有前面的艺术家名字总宽超过容器宽度，则截断当前项
                                 */
                                function surplusWidth() {
                                    let ch = null
                                    let allWidth = 0
                                    for(let i = 0; i <= artistsText.currentIndex;i++) {
                                        allWidth += artistsRepeater.itemAt(i).contentWidth
                                    }
                                    let surplusW = artistsList.width - allWidth
                                    if(surplusW >= 0) {
                                        elide = Text.ElideNone
                                        width = contentWidth
                                    } else {
                                        if(width - Math.abs(surplusW) < width) {
                                            elide = Text.ElideRight
                                            width = width - Math.abs(surplusW)
                                        } else {
                                            width = 0
                                        }
                                    }
                                }
                            }

                            Component.onCompleted:  {
                                artistsList.height = itemAt(0).height
                            }
                        }
                    }

                    /** 专辑名称（点击跳转专辑详情） */
                    MouseArea {
                        property bool isHoverd: false
                        width: parent.width *.2
                        height: children[0].height
                        anchors.verticalCenter: parent.verticalCenter
                        cursorShape: Qt.PointingHandCursor
                        hoverEnabled: true

                        onClicked: {
                            let lb = leftBar
                            let rc = rightContent
                            let getAlbumInfo = contentData[artistsList.thisIndex].album
                            if(getAlbumInfo.id === "") return

                            var func = () => {
                                lb.thisBtnText = ""
                                rc.thisQml = "pageQml/PageMusicAlbumDetail.qml"
                                rc.item.getAlbumInfo = getAlbumInfo
                            }
                            func()
                            rightContent.push({callBack:func,name:"album: "+lb.thisBtnText ,data: {}})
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
                            color: fontColor
                        }
                    }

                    /** 歌曲时长 */
                    Text {
                        width: parent.width *.2-30
                        horizontalAlignment: Text.AlignLeft
                        anchors.verticalCenter: parent.verticalCenter
                        font.pointSize: fontSize - 2
                        elide: Text.ElideRight
                        text: contentData[index].allTime
                        color: fontColor
                    }
                }
            }
        }
    }

    /** 显示动画：列表从侧边滑入并渐显 */
    ParallelAnimation {
        id: openAni
        NumberAnimation {
            target: qcThisPlayListLabel
            property: "x"
            duration: 500
            easing.type: Easing.InOutCubic
            to: qcThisPlayListLabel.startX - qcThisPlayListLabel.width - 20
        }
        NumberAnimation {
            target: qcThisPlayListLabel
            property: "opacity"
            duration: 500
            easing.type: Easing.InOutCubic
            to: 1
        }
        onStarted: {
            qcThisPlayListLabel.visible = true
        }
    }

    /** 隐藏动画：列表滑出并渐隐 */
    ParallelAnimation {
        id: closeAni
        NumberAnimation {
            target: qcThisPlayListLabel
            property: "x"
            duration: 500
            easing.type: Easing.InOutCubic
            to: qcThisPlayListLabel.startX
        }
        NumberAnimation {
            target: qcThisPlayListLabel
            property: "opacity"
            duration: 500
            easing.type: Easing.InOutCubic
            to: 0
        }
        onStopped: {
            qcThisPlayListLabel.visible = false
        }
    }

    /** 当前播放指示图标（显示在正在播放的歌曲旁） */
    QCImage {
        id: puausePlayIcon
        width: 15
        height: width
        visible: qcThisPlayListLabelListView.currentIndex >= 0
        anchors.verticalCenter: parent.verticalCenter
        /** 播放状态显示暂停图标，暂停状态显示播放图标 */
        source: if(p_music_Player.playbackState === 1) return "qrc:/Images/stop.svg"
        else return "qrc:/Images/player.svg"
        color: activeFontColor
    }

    /** 空列表提示信息 */
    Text {
        visible: p_music_Player.thisPlayListInfo.length  <=0
        anchors.centerIn: parent
        font.pointSize: fontSize + 2
        elide: Text.ElideRight
        color: fontColor
        text: "当前还未添加任何歌曲!"
    }

    /** 右键菜单 */
    QCMenu {
        id: rightMenu
        property int playListCurrent: -1
        width: 200
        clip: false
        topPadding: 10
        bottomPadding: 10
        background: Rectangle {
            clip: false
            radius: 8
            color: "#"+ ThemeManager.theme.backgroundColor_2
        }

        /** 添加到指定歌单 */
        QCMenuItem {
            width: rightMenu.width
            text: "添加到歌单"
            textColor: "#"+ ThemeManager.theme.fontColor
            icon.source: "qrc:/Images/musicPlayList.svg"
            icon.color: "#"+ ThemeManager.theme.iconColor
            background: Rectangle {
               color: parent.highlighted ? "#1F"+ ThemeManager.theme.iconColor : "#00000000"
            }
            onClicked: {
                let cmp = Qt.createComponent("QCSelectAddPlayListPopup.qml")
                if(cmp.status === Component.Ready) {
                    cmp = cmp.createObject(windowPage)
                    cmp.musicInfo = p_music_Player.thisPlayListInfo[rightMenu.playListCurrent]
                    cmp.open()
                }
            }
        }

        /** 下载音乐 */
        QCMenuItem {
            width: rightMenu.width
            text: "下载"
            textColor: "#"+ ThemeManager.theme.fontColor
            icon.source: "qrc:/Images/download.svg"
            icon.color: "#"+ ThemeManager.theme.iconColor
            background: Rectangle {
               color: parent.highlighted ? "#1F"+ ThemeManager.theme.iconColor : "#00000000"
            }
            onClicked: {
                let index = rightMenu.playListCurrent
                let id = p_music_Player.thisPlayListInfo[index].id
                let artists = p_music_Player.thisPlayListInfo[index].artists
                let name = p_music_Player.thisPlayListInfo[index].name

                /** 获取音乐下载URL的回调 */
                var musicUrlcallBack = res=> {
                    var url = res.data.url
                    if(!url) {
                        console.log("下载失败！")
                        return
                    }
                    var ar = artists.map(ar => ar.name).join(",")
                    console.log("下载地址: " + url)
                    p_musicDownload.addTask(url,ar + " - "+name,id)
                    p_musicDownload.startDownload(id,p_music_Player.thisPlayListInfo[index])
                }

                p_musicRes.getMusicUrl({id: id,callBack:musicUrlcallBack})
            }
        }

        MenuSeparator{}

        /** 从列表中删除音乐 */
        QCMenuItem {
            width: rightMenu.width
            text: "从列表中删除"
            textColor: "#"+ ThemeManager.theme.fontColor
            icon.source: "qrc:/Images/delete.svg"
            icon.color: "#"+ ThemeManager.theme.iconColor
            background: Rectangle {
               color: parent.highlighted ? "#1F"+ ThemeManager.theme.iconColor : "#00000000"
            }
            onClicked: {
                remove()
            }

            /**
             * 从播放列表中移除指定歌曲
             * 自动处理当前播放项变更逻辑
             */
            function remove() {
                if(rightMenu.playListCurrent >= 0) {
                    let isPlay = !p_music_Player.isPaused   // 当前是否正在播放
                    let current = p_music_Player.thisPlayingCurrent
                    rightMenu.parent = qcThisPlayListLabelListView
                    rightMenu.close()

                    if(p_music_Player.thisPlayListInfo.length -1 > 0) {
                        // 如果删除的是当前播放项，自动切换到相邻项
                        if(rightMenu.playListCurrent === current ) {
                            if(current === 0) {
                                p_music_Player.thisPlayMusicInfo = p_music_Player.thisPlayListInfo[current+1]
                            } else if(current === p_music_Player.thisPlayListInfo.length -1) {
                                p_music_Player.thisPlayMusicInfo = p_music_Player.thisPlayListInfo[--current]
                            } else {
                                p_music_Player.thisPlayMusicInfo = p_music_Player.thisPlayListInfo[current+1]
                            }
                        } else if(rightMenu.playListCurrent < current) {
                            -- current
                        }
                    } else {
                        // 列表清空，重置播放信息
                        p_music_Player.thisPlayMusicInfo = {
                                                        "id":"",
                                                        "name":"",
                                                        "artists":[],
                                                        "album": {},
                                                        "coverImg":"",
                                                        "url":"",
                                                        "allTime":"00:00",
                                                        }
                        current = -1
                    }

                    // 如果正在播放则继续播放新的当前项
                    if(isPlay) {
                        p_music_Player.playMusic(p_music_Player.thisPlayMusicInfo.id,p_music_Player.thisPlayMusicInfo)
                    }

                    p_music_Player.thisPlayListInfo.splice(rightMenu.playListCurrent ,1)
                    p_music_Player.thisPlayListInfoChanged()
                    p_music_Player.thisPlayingCurrent = current
                    p_music_Player.thisPlayingCurrentChanged()
                }
            }
        }
    }

    /** 打开列表（播放显示动画） */
    function open() {
        openAni.restart()
    }

    /** 关闭列表（播放隐藏动画） */
    function close() {
        closeAni.restart()
    }

    /**
     * 计算一组子项的总高度（含间距）
     * @param children 子项数组
     * @param spacing 间距
     * @return 总高度
     */
    function setHeight(children,spacing) {
        var h = 0
        for(var i = 0;i < children.length;i++) {
            if(children[i] instanceof Text) {
                h += children[i].contentHeight
            } else {
                h += children[i].height
            }
        }
        h += (children.length-1) *spacing
        return h
    }
}
