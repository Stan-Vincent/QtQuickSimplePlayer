// QCThemeConfigLabel.qml - 主题设置弹出框
import QtQuick 2.15
import QtQuick.Controls 2.15
import Qt5Compat.GraphicalEffects
import "../theme"
import "./themeConfig"

/*
 * 主题设置弹出框组件
 * 以列表形式展示所有可用主题，支持按类型分组、切换主题、右键管理用户自定义主题
 */
Item {
    id: themeConfigLabel

    /** 当前应用的主题对象 */
    property QCTheme thisTheme: ThemeManager.theme

    /** 每个主题卡片的宽度 */
    property real itemWidth: 170

    width: 600
    height: 0         // 初始高度为0，通过动画展开
    visible: false
    opacity: 0

    /** 打开弹出框（播放展开动画） */
    function open() {
        openAni.restart()
    }

    /** 关闭弹出框（播放收起动画） */
    function close() {
        closeAni.restart()
    }

    /** 半透明背景层，阻止事件穿透 */
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onWheel: function (mouse) {}

        /** 弹出框背景 */
        Rectangle {
            id: popupBackground
            anchors.fill: parent
            radius: 8
            color: "#" +thisTheme.backgroundColor

            /** 颜色叠加层实现半透明遮罩效果 */
            ColorOverlay {
                anchors.fill: parent
                source: parent
                color: "#1F" +thisTheme.iconColor
            }
        }

        /** 投影阴影 */
        DropShadow {
            z: -1
            width: popupBackground.width
            height: popupBackground.height
            horizontalOffset: 1
            verticalOffset: 3
            radius: 8.0
            color: "#2F000000"
            source: popupBackground
        }
    }

    /** 主题列表视图 */
    ListView {
        id: listView
        width: themeConfigLabel.width
        height: themeConfigLabel.height
        spacing: 20
        clip: true
        anchors.centerIn: parent

        header: listViewHeader    // 列表头部（标题）
        delegate: listViewDelegate // 列表项（主题分组）
        model: ThemeManager.themeData.keyValue.length  // 主题类型数量

        /** 自定义垂直滚动条 */
        QCScrollBar.vertical: QCScrollBar {
            handleNormalColor: "#2F" + thisTheme.iconColor
        }

        footer: listViewFooter    // 列表尾部（添加自定义主题入口）
    }

    /** 展开动画：同时改变透明度和高度 */
    ParallelAnimation {
        id: openAni
        NumberAnimation {
            target: themeConfigLabel
            property: "opacity"
            duration: 300
            easing.type: Easing.InOutQuad
            to: 1
        }
        NumberAnimation {
            target: themeConfigLabel
            property: "height"
            duration: 300
            easing.type: Easing.InOutQuad
            to: 400
        }
        onStarted: {
            themeConfigLabel.visible = true
        }
    }

    /** 收起动画 */
    ParallelAnimation {
        id: closeAni
        NumberAnimation {
            target: themeConfigLabel
            property: "opacity"
            duration: 300
            easing.type: Easing.InOutQuad
            to: 0
        }
        NumberAnimation {
            target: themeConfigLabel
            property: "height"
            duration: 300
            easing.type: Easing.InOutQuad
            to: 0
        }
        onStopped: {
            themeConfigLabel.visible = false
        }
    }

    /** 列表头部组件：标题 "主题设置" */
    Component {
        id: listViewHeader
        Item {
           width: themeConfigLabel.width - 30
           height: titleText.contentHeight + 35
           anchors.horizontalCenter: parent.horizontalCenter
           Text {
               id: titleText
               text: "主题设置"
               font.pointSize: 23
               anchors.top: parent.top
               anchors.topMargin: 15
               color: "#"+ thisTheme.fontColor
           }
       }
    }

    /** 列表尾部组件：添加自定义主题入口 */
    Component {
        id: listViewFooter
        Item {
            width: themeConfigLabel.width - 30
            height: titleText.contentHeight + 35
            anchors.horizontalCenter: parent.horizontalCenter
            Text {
                id: titleText
                property bool isHoverd: false
                text: "添加自定义主题"
                font.pointSize: 12
                anchors.top: parent.top
                anchors.topMargin: 15
                scale: isHoverd ? 1.1 : 1
                color: isHoverd ? "#"+ themeConfigLabel.thisTheme.iconColor
                                : "#"+ themeConfigLabel.thisTheme.fontColor
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                       addThemePopup.open()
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
    }

    /** 列表项组件：相同类型的主题集合（按类型分组显示） */
    Component {
        id: listViewDelegate
        Column {
            id: listViewItem

            /** 当前组的主题类型 key */
            property var key: ThemeManager.themeData.keyValue[index]

            width: themeConfigLabel.width - 30
            height: getAllHeight(children,spacing)
            spacing: 8

            onParentChanged: {
                if(parent != null) {
                    anchors.horizontalCenter = parent.horizontalCenter
                }
            }

            /** 主题类型名称 */
            Text {
                id: titleText
                width: parent.width
                text: ThemeManager.themeData[listViewItem.key].name
                wrapMode: Text.Wrap
                font.pointSize: 15
                color: "#"+ thisTheme.fontColor
            }

            /** 主题类型简介 */
            Text {
                id: briefIntroductionText
                width: parent.width
                text: ThemeManager.themeData[listViewItem.key].briefIntroduction
                wrapMode: Text.Wrap
                font.pointSize: 12
                color: "#"+ thisTheme.fontColor
            }

            /** 该类型下的主题网格 */
            Grid {
                property var key: ThemeManager.themeData.keyValue[index]
                width: parent.width
                spacing: (width - (itemWidth*columns)) / (columns-1)
                columns: 3
                Repeater {
                    model: ThemeManager.themeData[parent.key].data.length
                    delegate: miniPageDelegate
                }
            }
        }
    }

    /** 单个主题卡片组件 */
    Component {
        id: miniPageDelegate
        Item {
            id: miniPage

            /** 所属主题类型 key */
            property var key: parent.key

            property bool isHoverd: false

            /** 当前展示的主题对象 */
            property QCTheme thisTheme: ThemeManager.themeData[parent.key].data[index]

            width: themeConfigLabel.itemWidth
            height: children[0].height

            /** 悬停时放大效果 */
            scale: isHoverd ? 1.1 : 1
            Behavior on scale {
               NumberAnimation {
                   target: miniPage
                   property: "scale"
                   duration: 200
                   easing.type: Easing.InOutQuad
               }
            }

            Column {
               width: parent.width
               height: themeConfigLabel.getAllHeight(children,spacing)
               spacing: 5

               /** 主题缩略预览 */
               QCMiniPage {
                   thisTheme: miniPage.thisTheme
                   width: themeConfigLabel.itemWidth
                   height: themeConfigLabel.itemWidth * .7
               }

               /** 主题名称行，含选中标识 */
               Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 10

                    /** 选中标记圆点：当前应用的主题显示 */
                    Rectangle {
                      width: 15
                      height: width
                      anchors.verticalCenter: parent.verticalCenter
                      visible: ThemeManager.themeData[miniPage.key].data[index].name === themeConfigLabel.thisTheme.name &&
                               ThemeManager.themeData[miniPage.key].data[index].type === themeConfigLabel.thisTheme.type
                      radius: 100
                      color: "#"+ themeConfigLabel.thisTheme.iconColor
                    }

                    /** 主题名称 */
                    Text {
                       text: miniPage.thisTheme.name
                       font.pointSize: 12
                       anchors.verticalCenter: parent.verticalCenter
                       color: "#"+ themeConfigLabel.thisTheme.fontColor
                    }
                }
            }

            /** 鼠标交互区域 */
            MouseArea {
               width: parent.width
               height: parent.height
               acceptedButtons: Qt.LeftButton | Qt.RightButton
               cursorShape: Qt.PointingHandCursor
               hoverEnabled: true

               onEntered: {
                   miniPage.isHoverd = true
               }
               onExited: {
                   miniPage.isHoverd = false
               }

               onClicked: function (mouse) {
                   /** 左键切换主题 */
                   if(mouse.button === Qt.LeftButton) {
                       ThemeManager.switchTheme(miniPage.thisTheme.name,miniPage.thisTheme.type)
                   }
                   /** 右键弹出管理菜单（仅用户自定义主题） */
                   if(mouse.button === Qt.RightButton && miniPage.thisTheme.type === "user") {
                       rightMenu.parent = this
                       rightMenu.x = mouseX
                       rightMenu.y = mouseY
                       rightMenu.open()
                       settingThemePopup.updataTheme = miniPage.thisTheme
                    }
               }
            }
        }
    }

    /** 右键菜单（修改主题） */
    RightMenu {
        id: rightMenu
    }

    /** 添加主题弹出框 */
    AddThemePopup {
        id: addThemePopup
        parent: windowPage
    }

    /** 设置主题弹出框 */
    SettingThemePopup {
        id: settingThemePopup
        parent: windowPage
    }

    /**
     * 计算一组子项的总高度（含间距）
     * @param children 子项数组
     * @param spacing 间距
     * @return 总高度
     */
    function getAllHeight(children,spacing) {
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
