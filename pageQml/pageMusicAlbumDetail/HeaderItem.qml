// HeaderItem.qml
import QtQuick 2.15
import "../../qcComponent"
import "../../theme"
import "./pageMusicAlbumDetail.js" as PageMusicAlbumJS

/*
    专辑详情 顶部组件
    显示专辑封面、名称、描述、全部播放按钮、列表表头（序号/歌名/作者/时长）
*/

Item {
    id: listViewHeader
    width: musicAlbumPage.width - 60
    height: children[0].height + 70
    anchors.horizontalCenter: parent.horizontalCenter
    Column {
        width: parent.width
        height: PageMusicAlbumJS.getAllHeight(children,spacing)
        anchors.top: parent.top
        anchors.topMargin: 40
        spacing: 20

        // 专辑信息区域：封面图 + 文本信息
        Row {
            width: parent.width
            height: 200
            spacing: 20

            // 专辑封面圆形图片
            RoundImage {
                id: playListDetailCoverImg
                width: parent.height
                height: width
                source: albumInfo ? albumInfo.picUrl + "?thumbnail=" + 240 + "y" + 240 : ""
                sourceSize: Qt.size(240,240)
            }

            // 专辑文本信息
            Column {
                width: parent.width - playListDetailCoverImg.width - parent.spacing
                anchors.verticalCenter: playListDetailCoverImg.verticalCenter
                spacing: 15

                // 专辑类型标签
                Text {
                    width: parent.width
                    height: contentHeight
                    font.pointSize: musicAlbumPage.fontSize - 1
                    wrapMode: Text.Wrap
                    elide: Text.ElideRight
                    color: "#FF" + thisTheme.iconColor
                    text: albumInfo ?  albumInfo.type : "歌单"
                }

                // 专辑名称
                Text {
                    width: parent.width
                    height: contentHeight
                    font.pointSize: 25
                    wrapMode: Text.Wrap
                    elide: Text.ElideRight
                    color: "#"+ thisTheme.fontColor
                    text: albumInfo ? albumInfo.name : ""
                }

                // 专辑描述
                Text {
                    width: parent.width
                    height: contentHeight
                    font.pointSize: fontSize - 2
                    wrapMode: Text.Wrap
                    elide: Text.ElideRight
                    color: "#"+ thisTheme.fontColor
                    text: albumInfo ? albumInfo.description : ""
                }
            }
        }

        // 操作按钮行：全部播放 + 添加到播放列表
        Row {
            width: parent.width
            height: 55
            spacing: 15

            // 全部播放按钮
            QCToolTipButton {
                width: parent.height
                height: width
                color: "#" +thisTheme.iconColor
                iconSource: "qrc:/Images/player.svg"
                hovredColor: "#" + thisTheme.iconColor
                iconColor: "#"+ thisTheme.iconColor_2
                transformOrigin: Item.Center
                onEntered: {
                    scale = 1.2
                }
                onExited: {
                    scale = 1
                }
                Behavior on scale {
                    ScaleAnimator {
                        duration: 200
                        easing.type: Easing.InOutQuad
                    }
                }
                onClicked: {
                    PageMusicAlbumJS.playerAll()
                }
            }

            // 添加到播放列表按钮
            QCToolTipButton {
                width: parent.height
                height: width
                iconSource: "qrc:/Images/addPlayList.svg"
                hovredColor: "#1F" + thisTheme.iconColor
                iconColor: "#" +thisTheme.iconColor
                onClicked: {
                    PageMusicAlbumJS.addPlayAll()
                }
            }
        }

        // 列表表头：序号、歌名、作者、时长
        Row {
            width: parent.width - 30
            height: children[0].contentHeight
            spacing: 10
            anchors.horizontalCenter: parent.horizontalCenter
            Text {
                width: parent.width *.15 - 40
                horizontalAlignment: Text.AlignLeft
                anchors.verticalCenter: parent.verticalCenter
                font.pointSize: fontSize
                font.weight: 2
                elide: Text.ElideRight
                text: "序号"
                color: "#"+ thisTheme.fontColor
            }
            Text {
                width: parent.width * .4
                horizontalAlignment: Text.AlignLeft
                anchors.verticalCenter: parent.verticalCenter
                font.pointSize: fontSize
                font.weight: 2
                elide: Text.ElideRight
                text: "歌名"
                color: "#"+ thisTheme.fontColor
            }
            Text {
                width: parent.width *.35
                horizontalAlignment: Text.AlignLeft
                anchors.verticalCenter: parent.verticalCenter
                font.pointSize: fontSize
                font.weight: 2
                elide: Text.ElideRight
                text: "作者"
                color: "#"+ thisTheme.fontColor
            }
            Text {
                width: parent.width *.1
                horizontalAlignment: Text.AlignLeft
                anchors.verticalCenter: parent.verticalCenter
                font.pointSize: fontSize
                font.weight: 2
                elide: Text.ElideRight
                text: "时长"
                color: "#"+ thisTheme.fontColor
            }
        }
    }
}
