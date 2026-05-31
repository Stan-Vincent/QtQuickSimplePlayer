// OneMusicDelegate.qml
import QtQuick 2.15
import "../../qcComponent"
import "../../theme"
import "./pageLocalDownloadDetail.js" as PageLocalDownloadJS
import  "../../singletonComponent"

/*
    本地与下载 单首歌曲委托项
    显示歌曲序号、收藏按钮、下载按钮、歌名、艺术家、专辑、时长
*/

Rectangle {
    property bool isHoverd: false
    property int localCurrent: -1  // 本地下载索引，>=0表示已下载到本地
    width: musicLocalDownloadPage.width - 80
    height: 80
    radius: 12
    // 背景色：选中->半透明主题色，悬停->浅半透明，默认->透明
    color: if(musicLocalDownloadPageListView.currentIndex === index) return  "#3F" + thisTheme.iconColor
    else if(isHoverd) return  "#2F" + thisTheme.iconColor
    else return Qt.rgba(0,0,0,0)
    // 父对象变化时自动水平居中
    onParentChanged: {
        if(parent != null) {
            anchors.horizontalCenter = parent.horizontalCenter
        }
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        hoverEnabled: true

        // 左键双击：播放歌曲
        onDoubleClicked: function (mouse) {
            if( mouse.button === Qt.LeftButton ) {
                PageLocalDownloadJS.addPlayOneMusic(index,localCurrent)
            }
        }

        // 左键单击：选中；右键单击：打开右键菜单
        onClicked: function (mouse) {
            if( mouse.button === Qt.LeftButton ) {
                musicLocalDownloadPageListView.currentIndex = index
            }
            if( mouse.button === Qt.RightButton ) {
                PageLocalDownloadJS.openRightMenu(parent,mouseX,mouseY,index)
            }
        }
        onEntered: {
            parent.isHoverd = true
        }
        onExited: {
            parent.isHoverd = false
        }

        // 歌曲信息行
        Row {
            width: parent.width - 20
            height: parent.height - 20
            anchors.centerIn: parent
            spacing: 10

            // 序号 + 收藏 + 下载
            Row {
                width: 70
                height: 30
                anchors.verticalCenter: parent.verticalCenter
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
                    onClicked: {
                        if(isFavorite) {
                            isFavorite = false
                            p_favoriteMusic.remove(contentData[index].id)
                            iconSource = "qrc:/Images/myFavorite.svg"
                        } else {
                            isFavorite = true
                            p_favoriteMusic.append(contentData[index])
                            iconSource = "qrc:/Images/myFavorite2.svg"
                        }
                    }
                    Component.onCompleted: {
                        isFavorite = p_favoriteMusic.favoriteIndexOf(contentData[index].id) < 0 ? false : true
                    }
                }

                // 下载按钮
                QCToolTipButton {
                    id: downloadBtn
                    width: 30
                    height: width
                    cursorShape: Qt.PointingHandCursor
                    iconSource: if(localCurrent >= 0) return "qrc:/Images/download_OK.svg"
                    else return "qrc:/Images/download.svg"
                    iconColor: "#"+ thisTheme.fontColor
                    hovredColor: "#00000000"
                    color: "#00000000"
                    onClicked: {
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
                    Component.onCompleted: {
                       localCurrent = p_musicDownload.loaclIndexOf(contentData[index].id)
                    }
                }
            }

            // 歌曲名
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

            // 艺术家列表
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
                        text: if(index === contentData[artistsList.thisIndex].artists.length - 1) return contentData[artistsList.thisIndex].artists[index].name
                        else return contentData[artistsList.thisIndex].artists[index].name + " / "
                        color: isHoverd ? "#"+ thisTheme.fontColor : "#AF"+ thisTheme.fontColor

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
                                rightContent.push({callBack:func,name:"artist: "+ getArtistInfo.name ,data: {}})
                            }
                            onEntered: {
                                parent.isHoverd = true
                            }
                            onExited: {
                                parent.isHoverd = false
                            }
                        }

                        // 自适应宽度算法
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

            // 专辑名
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

            // 时长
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
