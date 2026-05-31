// AlbumDelegate.qml
import QtQuick 2.15
import "../../qcComponent"

/*
    搜索页面 专辑搜索结果的委托项
    显示专辑封面、名称、艺术家，支持双击跳转专辑详情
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

        // 专辑封面
        RoundImage {
            width: parent.height
            height: width
            source: coverImg + "?param=" + width + "y" + height
        }

        // 专辑名称
        Text {
            width: parent.width * .5
            horizontalAlignment: Text.AlignLeft
            anchors.verticalCenter: parent.verticalCenter
            font.pointSize: fontSize - 1
            font.weight: 2
            elide: Text.ElideRight
            text: name
            color: "#"+ thisTheme.fontColor
        }

        // 艺术家名称
        Text {
            width: parent.width *.5 - parent.height
            horizontalAlignment: Text.AlignLeft
            anchors.verticalCenter: parent.verticalCenter
            font.pointSize: fontSize - 1
            font.weight: 2
            elide: Text.ElideRight
            text: artist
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

        // 双击跳转到专辑详情页
        onDoubleClicked: {
            let lb = leftBar
            let rc = rightContent
            let getAlbumInfo = contentModel.get(index)
            var func = () => {
                lb.thisBtnText = ""
                rc.thisQml = "pageQml/PageMusicAlbumDetail.qml"
                rc.item.getAlbumInfo = getAlbumInfo
            }
            func()
            rightContent.push({callBack:func,name:"album: "+ getAlbumInfo.name ,data: {}})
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
