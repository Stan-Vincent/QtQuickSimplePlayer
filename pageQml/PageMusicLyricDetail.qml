// PageMusicLyricDetail.qml
import QtQuick
import QtQuick.Controls
import Qt5Compat.GraphicalEffects
import "./pageMusicLyricDetail"
import "../qcComponent"
import "../"

/*
    歌词详情页
    展示正在播放音乐的歌词，包含头部、歌词内容区域、底部控制和背景模糊效果
*/
MouseArea {
    id: musicLyricPage
    // 歌词数据模型
    property ListModel lyricData: ListModel{}
    // 背景模糊强度
    property int backgroundImgBlur: 120

    // 是否正在显示
    property bool isShow: false
    visible: true
    hoverEnabled: true

    // 计算 Column 内所有子组件（包括 Text）的总高度
    // children: 子组件数组, spacing: 子组件间距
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
//        console.log("height: " + h)
        return h
    }

    // 头部组件：包含返回按钮、歌曲信息等
    HeaderItem {
        id: header
    }
    // 歌词内容展示组件
    ContentItem {
        id: content
    }
    // 底部控制组件：包含播放控制、进度条等
    FooterItem {
        id: footer
    }

    // 背景管理器：负责模糊和动态背景效果
    BackgroundManager {
        id: backgroundManager
        z: -1  // 置于最底层
    }
}
