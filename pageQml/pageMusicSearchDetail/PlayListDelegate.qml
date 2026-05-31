// PlayListDelegate.qml
import QtQuick 2.15
import "../../qcComponent"

/*
    搜索页面 歌单搜索结果的委托项
    显示歌单封面、名称、创建者、歌曲数、播放数，支持双击跳转歌单详情
*/

Rectangle {
    property bool isHoverd: false
    visible: false  // 默认隐藏，由懒加载控制
    x:0
    y: index * contentItemHeight+15
    width: content.width - 20
    height: contentItemHeight
    radius: 12
    color: if(contentCurrent === index) return  "#3F" + thisTheme.iconColor
    else if(isHoverd) return  "#2F" + thisTheme.iconColor
    else return Qt.rgba(0,0,0,0)

    Row {
        width: parent.width - 20
        height: parent.height - 20
        anchors.centerIn: parent
        spacing: 10

        // 歌单封面
        RoundImage {
            width: parent.height
            height: width
            source:  coverImg + "?param=" + width + "y" + height
        }

        // 歌单名称
        Text {
            width: parent.width * .4
            horizontalAlignment: Text.AlignLeft
            anchors.verticalCenter: parent.verticalCenter
            font.pointSize: fontSize - 1
            font.weight: 2
            elide: Text.ElideRight
            text: name
            color: "#"+ thisTheme.fontColor
        }

        // 创建者昵称
        Text {
            width: parent.width *.3 - parent.height
            horizontalAlignment: Text.AlignLeft
            anchors.verticalCenter: parent.verticalCenter
            font.pointSize: fontSize - 1
            font.weight: 2
            elide: Text.ElideRight
            text: nickname
            color: "#"+ thisTheme.fontColor
        }

        // 歌曲数量
        Text {
            width: parent.width *.1
            horizontalAlignment: Text.AlignLeft
            anchors.verticalCenter: parent.verticalCenter
            font.pointSize: fontSize - 2
            font.weight: 2
            elide: Text.ElideRight
            text: trackCount
            color: "#"+ thisTheme.fontColor
        }

        // 播放次数
        Text {
            width: parent.width *.2
            horizontalAlignment: Text.AlignLeft
            anchors.verticalCenter: parent.verticalCenter
            font.pointSize: fontSize - 2
            font.weight: 2
            elide: Text.ElideRight
            text: playCount
            color: "#"+ thisTheme.fontColor
        }
    }

    // 父对象变化时自动居中
    onParentChanged: {
        if(parent != null) {
            anchors.horizontalCenter = parent.horizontalCenter
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true

        // 双击跳转到歌单详情页
        onDoubleClicked: {
            let lb = leftBar
            let rc = rightContent
            let musicPlayListInfo = {id:id,type:"歌单",name:name,coverImg:coverImg,nickname:nickname,description:description}
            var func = () => {
                lb.thisBtnText = ""
                rc.thisQml = "pageQml/PageMusicPlayListDetail.qml"
                rc.item.musicPlayListInfo = musicPlayListInfo
            }
            func()
            rightContent.push({callBack:func,name:leftBar.thisBtnText ,data: {}})
        }

        // 单击选中
        onClicked: function (mouse) {
            forceActiveFocus()
            contentCurrent = index
        }
        onEntered: {
            parent.isHoverd = true
        }
        onExited: {
            parent.isHoverd = false
        }
    }
}
