// OneMusicDelegate.qml
import QtQuick 2.15
import "../../qcComponent"
import "../../theme"
import "./pageHistoryRecordDetail.js" as PageHistoryRecordJS
import  "../../singletonComponent"

/*
    最近播放 单首歌曲委托项
    显示歌曲序号、收藏按钮、下载按钮、歌名、艺术家、专辑、时长
*/

Rectangle {
    property bool isHoverd: false
    property int localCurrent: -1  // 本地下载状态索引，>=0表示已下载
    width: historyRecordPage.width - 80
    height: 80
    radius: 12
    // 背景色：选中->半透明主题色，悬停->浅半透明，默认->透明
    color: if(historyRecordPageListView.currentIndex === index) return  "#3F" + thisTheme.iconColor
    else if(isHoverd) return  "#2F" + thisTheme.iconColor
    else return Qt.rgba(0,0,0,0)
    // 当父对象变化时，自动水平居中
    onParentChanged: {
        if(parent != null) {
            anchors.horizontalCenter = parent.horizontalCenter
        }
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton  // 同时接受左右键
        hoverEnabled: true

        // 左键双击：播放该歌曲
        onDoubleClicked: function (mouse) {
            if( mouse.button === Qt.LeftButton ) {
                PageHistoryRecordJS.addPlayOneMusic(index,localCurrent)
            }
        }

        // 左键单击：选中该项；右键单击：打开右键菜单
        onClicked: function (mouse) {
            if( mouse.button === Qt.LeftButton ) {
                historyRecordPageListView.currentIndex = index
            }
            if( mouse.button === Qt.RightButton ) {
                PageHistoryRecordJS.openRightMenu(parent,mouseX,mouseY,index)
            }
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

            // 序号 + 收藏按钮 + 下载按钮
            Row {
                width: 70
                height: 30
                anchors.verticalCenter: parent.verticalCenter
                // 序号文本
                Text {
                    horizontalAlignment: Text.AlignHCenter
                    anchors.verticalCenter: parent.verticalCenter
                    font.pointSize: fontSize
                    font.weight: 2
                    elide: Text.ElideRight
                    text: index+1
                    color: "#"+ thisTheme.fontColor
                }
                // 收藏按钮
                QCToolTipButton {
                    id: favoriteBtn
                    property bool isFavorite: false
                    width: 30
                    height: width
                    cursorShape: Qt.PointingHandCursor
                    iconSource: if(isFavorite) return "qrc:/Images/myFavorite2.svg"
                    else return "qrc:/Images/myFavorite.svg"
                    iconColor: "#"+ thisTheme.fontColor
                    hovredColor: "#00000000"
                    color: "#00000000"
                    // 点击切换收藏状态
                    onClicked: {
                        if(isFavorite) {
                            isFavorite = false
                            FavoriteManager.remove(contentData[index].id)
                            iconSource = "qrc:/Images/myFavorite.svg"
                        } else {
                            isFavorite = true
                            FavoriteManager.append(contentData[index])
                            iconSource = "qrc:/Images/myFavorite2.svg"
                        }
                    }
                    // 初始化时检查是否已收藏
                    Component.onCompleted: {
                        isFavorite = FavoriteManager.favoriteIndexOf(contentData[index].id) < 0 ? false : true
                    }
                }

                // 下载按钮
                QCToolTipButton {
                    id: downloadBtn
                    width: 30
                    height: width
                    cursorShape: Qt.PointingHandCursor
                    // 已下载显示勾号，未下载显示下载图标
                    iconSource: if(localCurrent >= 0) return "qrc:/Images/download_OK.svg"
                    else return "qrc:/Images/download.svg"
                    iconColor: "#"+ thisTheme.fontColor
                    hovredColor: "#00000000"
                    color: "#00000000"
                    onClicked: {
                        // 获取音乐下载地址并开始下载
                        var musicUrlcallBack = res=> {
                            var url = res.data.url
                            if(!url) {
                                console.log("下载失败！")
                                return
                            }
                            var ar = contentData[index].artists.map(ar => ar.name).join(",")
                            console.log("下载地址: " + url)
                            p_musicDownload.addTask(url,ar + " - "+contentData[index].name,contentData[index].id)
                            p_musicDownload.startDownload(contentData[index].id,contentData[index])
                        }
                        p_musicRes.getMusicUrl({id:contentData[index].id,callBack:musicUrlcallBack})
                    }
                    // 初始化时检查本地是否已下载
                    Component.onCompleted: {
                       localCurrent = p_musicDownload.loaclIndexOf(contentData[index].id)
                    }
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

            // 艺术家列表（可点击跳转）
            Row {
                id: artistsList
                property int thisIndex: index
                width: parent.width *.3 - 40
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
                        // 艺术家名之间用" / "分隔
                        text: if(index === contentData[artistsList.thisIndex].artists.length - 1) return contentData[artistsList.thisIndex].artists[index].name
                        else return contentData[artistsList.thisIndex].artists[index].name + " / "
                        color: isHoverd ? "#"+ thisTheme.fontColor : "#AF"+ thisTheme.fontColor

                        // 监听容器宽度变化自动调整文本省略
                        Connections {
                            target: artistsList
                            function onWidthChanged() {
                                artistsText.surplusWidth()
                            }
                        }
                        // 点击艺术家跳转到详情页
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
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

                        // 自适应宽度函数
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
                    Component.onCompleted: {
                        artistsList.height = itemAt(0).height
                    }
                }
            }

            // 专辑名称（可点击跳转）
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
