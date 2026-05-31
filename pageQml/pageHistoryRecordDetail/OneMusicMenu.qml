import QtQuick 2.15
import QtQuick.Controls
import "../../qcComponent/menu"
import "../../qcComponent"
import "../../theme"
import  "../../singletonComponent"

/*
    历史记录页面 右键菜单
    提供播放、下一首播放、添加到歌单、下载等功能
*/
QCMenu { // 继承自自定义菜单组件
    id: rightMenu
    property int playListCurrent: -1  // 右键点击的歌曲索引
    width: 200
    clip: false
    topPadding: 10
    bottomPadding: 10
    // 菜单背景
    background: Rectangle {
        clip: false
        radius: 8
        color: "#"+ ThemeManager.theme.backgroundColor_2
    }

    // 播放菜单项
    QCMenuItem {
        width: rightMenu.width
        text: "播放"
        textColor: "#"+ ThemeManager.theme.fontColor
        icon.source: "qrc:/Images/player_2.svg"
        icon.color: "#"+ ThemeManager.theme.iconColor
        background: Rectangle {
           color: parent.highlighted ? "#1F"+ ThemeManager.theme.iconColor : "#00000000"
        }
        onClicked: {
            playOneMusic()
        }
        // 播放单首歌曲的逻辑
        function playOneMusic() {
            let contentData = historyRecordPage.contentData
            let localCurrent = rightMenu.parent.localCurrent
            let index = rightMenu.playListCurrent
            var musicInfo = [{
                id: contentData[index].id,name: contentData[index].name,artists: contentData[index].artists,album: contentData[index].album,
                url: "", coverImg: contentData[index].coverImg,allTime: contentData[index].allTime
            }]
            // 查找该歌曲是否已在播放列表中
            var findIndex = p_music_Player.thisPlayListInfo.findIndex( o => o.id === contentData[index].id)
            // 如果已下载，使用本地URL
            if(localCurrent >= 0) {
                musicInfo[0].url = p_musicDownload.data[localCurrent].url
            }
            console.log("PageHistoryRecordDetail.qml: " + findIndex)
            if(findIndex === -1) {
                // 不在列表中则插入到当前播放之后
                p_music_Player.thisPlayListInfo.splice(p_music_Player.thisPlayingCurrent+1,0,contentData[index])
                p_music_Player.thisPlayListInfoChanged()
                p_music_Player.thisPlayingCurrent += 1
            } else {
                // 已在列表中则跳转到该位置
                p_music_Player.thisPlayingCurrent = findIndex
            }
            p_music_Player.playMusic(contentData[index].id,musicInfo[0])
        }
    }

    // 下一首播放菜单项
    QCMenuItem {
        width: rightMenu.width
        text: "下一首播放"
        textColor: "#"+ ThemeManager.theme.fontColor
        icon.source: "qrc:/Images/player_2.svg"
        icon.color: "#"+ ThemeManager.theme.iconColor
        background: Rectangle {
           color: parent.highlighted ? "#1F"+ ThemeManager.theme.iconColor : "#00000000"
        }
        onClicked: {
            addOneMusic()
        }
        // 将歌曲添加到当前播放列表的下一首位置
        function addOneMusic() {
            let contentData = historyRecordPage.contentData
            let localCurrent = rightMenu.parent.localCurrent
            let index = rightMenu.playListCurrent
            var musicInfo = [{
                id: contentData[index].id,name: contentData[index].name,artists: contentData[index].artists,album: contentData[index].album,
                url: "", coverImg: contentData[index].coverImg,allTime: contentData[index].allTime
            }]
            var findIndex = p_music_Player.thisPlayListInfo.findIndex( o => o.id === contentData[index].id)
            if(localCurrent >= 0) {
                musicInfo[0].url = p_musicDownload.data[localCurrent].url
            }
            console.log("PageMusicPlayListDetail.qml: " + findIndex)
            // 如果已在列表中，不重复添加
            if(findIndex !== -1)  {
                return
            }
            p_music_Player.thisPlayListInfo.splice(p_music_Player.thisPlayingCurrent+1,0,contentData[index])
            p_music_Player.thisPlayListInfoChanged()
            p_music_Player.thisPlayingCurrentChanged()
            console.log("PageMusicPlayListDetail.qml: 已添加："+JSON.stringify(musicInfo[0]))
        }
    }

    // 添加到歌单菜单项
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
            // 动态创建选择歌单弹窗
            let cmp = Qt.createComponent("../../qcComponent/QCSelectAddPlayListPopup.qml")
            if(cmp.status === Component.Ready) {
                cmp = cmp.createObject(windowPage)
                cmp.musicInfo = historyRecordPage.contentData[rightMenu.playListCurrent]
                cmp.open()
            }
        }
    }

    MenuSeparator{}

    // 下载菜单项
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
            // 获取音乐URL并添加到下载队列
            let index = rightMenu.playListCurrent
            let id = p_music_Player.thisPlayListInfo[index].id
            let artists = p_music_Player.thisPlayListInfo[index].artists
            let name = p_music_Player.thisPlayListInfo[index].name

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
}
