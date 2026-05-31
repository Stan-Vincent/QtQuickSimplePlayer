import QtQuick
import QtQuick.Controls
import "./singletonComponent"
import "./qcComponent"
import "./theme"

// ============================================================
// 左侧导航栏
// 包含：发现音乐、我的音乐、我创建的歌单三个分区
// 每个分区的按钮支持高亮选中、悬停效果，点击可切换右侧内容
// ============================================================
Rectangle {
    id: leftBar

    /** 当前主题对象 */
    property QCTheme thisTheme: ThemeManager.theme

    // ---------- 发现音乐数据 ----------
    property var findMusicData: {
        "headerText": "发现音乐",
        "btnData": [
            { btnIcon: "qrc:/Images/discoverMusic.svg", btnText: "发现音乐", isActive: true, qml: "pageQml/PageFindMusic.qml" },
            { btnIcon: "qrc:/Images/playList.svg", btnText: "歌单", isActive: true, qml: "pageQml/PageMusicPlayList.qml" },
        ],
        "isActive": true
    }

    // ---------- 我的音乐数据 ----------
    property var myMusicData: {
        "headerText": "我的音乐",
        "btnData": [
            { btnIcon: "qrc:/Images/myFavorite.svg", btnText: "我喜欢的音乐", isActive: true, qml: "pageQml/PageMusicFavoriteDetail.qml" },
            { btnIcon: "qrc:/Images/folder.svg", btnText: "文件夹", isActive: true, qml: "pageQml/PageLocalFolderDetail.qml" },
            { btnIcon: "qrc:/Images/recentlyPlayed.svg", btnText: "最近播放", isActive: true, qml: "pageQml/PageHistoryRecordDetail.qml" },
            { btnIcon: "qrc:/Images/download.svg", btnText: "下载", isActive: true, qml: "pageQml/PageLocalDownloadDetail.qml" },
        ],
        "isActive": true
    }

    // ---------- 我创建的歌单数据 ----------
    property var myCreatePlaylistData: {
        "headerText": "我创建的歌单",
        "btnData": [],
        "isActive": true
    }

    /** 当前选中的右侧页面 QML 路径 */
    property string thisQml: "pageQml/PageFindMusic.qml"

    /** 当前选中的按钮文字 */
    property string thisBtnText: "发现音乐"

    /** 用户歌单信息存储路径 */
    property string savePlayListInfoPath: "userInfo/playlistInfo.json"

    /** 每个按钮的高度 */
    property int btnHeight: 40

    /** 字体大小 */
    property int fontSize: 11

    width: 200
    height: parent.height
    color: "#" + thisTheme.backgroundColor

    // ============================================================
    // 初始化：从 MyPlayListManager 加载用户创建的歌单
    // ============================================================
    Component.onCompleted: {
        let data = []
        for (let i = 0; i < MyPlayListManager.data.length; i++) {
            let t = {
                btnIcon: "qrc:/Images/addPlayList.svg",
                btnText: MyPlayListManager.data[i].name,
                isActive: true,
                qml: "pageQml/PageMyMusicPlayListDetail.qml"
            }
            data.push(t)
        }
        leftBar.myCreatePlaylistData.btnData = data
        leftBar.myCreatePlaylistDataChanged()
    }

    /** 监听歌单数据变化，实时更新左侧导航 */
    Connections {
        target: MyPlayListManager
        function onDataChanged() {
            let data = []
            for (let i = 0; i < MyPlayListManager.data.length; i++) {
                let t = {
                    btnIcon: "qrc:/Images/addPlayList.svg",
                    btnText: MyPlayListManager.data[i].name,
                    isActive: true,
                    qml: "pageQml/PageMyMusicPlayListDetail.qml"
                }
                data.push(t)
            }
            leftBar.myCreatePlaylistData.btnData = data
            leftBar.myCreatePlaylistDataChanged()
        }
    }

    // ============================================================
    // 可滚动的导航菜单
    // ============================================================
    Flickable {
        id: leftBarFlickable
        width: parent.width
        height: parent.height
        contentHeight: height
        contentWidth: width

        Column {
            id: leftBarColumn
            spacing: 10

            // ---------- 发现音乐列表 ----------
            ListView {
                id: findMusicListView
                width: leftBarFlickable.width
                height: contentHeight
                spacing: 3
                interactive: false
                model: leftBar.findMusicData.btnData

                header: Text {
                    width: parent.width
                    height: text === "" ? 0 : contentHeight + 5
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    elide: Text.ElideRight
                    font.pointSize: leftBar.fontSize - 1
                    text: leftBar.findMusicData.headerText
                    color: "#" + thisTheme.fontColor
                }

                delegate: findMusicDelegate
            }

            // ---------- 我的音乐列表 ----------
            ListView {
                id: myMusicListView
                width: leftBarFlickable.width
                height: contentHeight
                spacing: 3
                interactive: false
                model: leftBar.myMusicData.btnData

                header: Text {
                    width: parent.width
                    height: text === "" ? 0 : contentHeight + 5
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    font.pointSize: leftBar.fontSize - 1
                    text: leftBar.myMusicData.headerText
                    elide: Text.ElideRight
                    color: "#" + thisTheme.fontColor
                }

                delegate: myMusicDelegate
            }

            // ---------- 我创建的歌单列表 ----------
            ListView {
                id: myCreatePlayListListView
                property var popup: null
                width: leftBarFlickable.width
                height: contentHeight
                spacing: 3
                interactive: false
                model: leftBar.myCreatePlaylistData.btnData
                delegate: createPlayListDelegate

                header: Item {
                    width: parent.width
                    height: children[0].height + 10

                    Text {
                        width: parent.width - 15
                        height: text === "" ? 0 : contentHeight
                        elide: Text.ElideRight
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        font.pointSize: leftBar.fontSize - 1
                        text: leftBar.myCreatePlaylistData.headerText
                        color: "#" + thisTheme.fontColor
                    }

                    // 右侧"+"按钮，点击弹出新建歌单对话框
                    MouseArea {
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        width: 15
                        height: width
                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            if (myCreatePlayListListView.popup == null) {
                                let cmp = Qt.createComponent("qcComponent/QCCreatePlayListPopup.qml")
                                myCreatePlayListListView.popup = cmp.createObject(windowPage)
                            }
                            myCreatePlayListListView.popup.open()
                        }

                        // 绘制"+"图标
                        Canvas {
                            anchors.fill: parent
                            onPaint: {
                                let ctx = getContext("2d");
                                ctx.strokeStyle = "#" + thisTheme.fontColor;
                                ctx.lineWidth = 1.5;
                                ctx.beginPath();
                                ctx.moveTo(width / 2, 0)
                                ctx.lineTo(width / 2, height);
                                ctx.moveTo(0, height / 2)
                                ctx.lineTo(width, height / 2);
                                ctx.closePath();
                                ctx.stroke();
                            }
                        }
                    }
                }
            }
        }
    }

    // ============================================================
    // 发现音乐 — 单项按钮组件
    // ============================================================
    Component {
        id: findMusicDelegate
        Rectangle {
            property bool isHoverd: false
            property bool isThisBtn: leftBar.thisBtnText === leftBar.findMusicData.btnData[index].btnText
            width: leftBarFlickable.width - 15
            height: leftBar.btnHeight
            radius: 50
            color: if (isHoverd) return "#1F" + thisTheme.iconColor
                else return "#00000000"

            // 选中状态的高亮条
            Rectangle {
                width: isThisBtn ? parent.width : 0
                height: parent.height
                color: if (isThisBtn) return "#2F" + thisTheme.iconColor
                    else return "#1F" + thisTheme.iconColor
                radius: parent.radius

                // 宽度动画（选中时平滑展开）
                Behavior on width {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.InOutQuad
                    }
                }
            }

            Row {
                width: parent.width
                height: parent.height - 10
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: parent.radius / 4
                spacing: 10

                QCImage {
                    id: icon
                    width: 20
                    height: width
                    anchors.verticalCenter: parent.verticalCenter
                    sourceSize: Qt.size(32, 32)
                    source: leftBar.findMusicData.btnData[index].btnIcon
                    color: "#" + thisTheme.fontColor
                }

                Text {
                    width: parent.width
                    height: contentHeight
                    font.pointSize: leftBar.fontSize
                    font.bold: isThisBtn ? true : false
                    elide: Text.ElideRight
                    anchors.verticalCenter: parent.verticalCenter
                    text: leftBar.findMusicData.btnData[index].btnText
                    color: "#" + thisTheme.fontColor
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true

                onClicked: function (mouse) {
                    if (leftBar.thisBtnText === leftBar.findMusicData.btnData[index].btnText) return
                    let func = () => {
                        leftBar.thisQml = leftBar.findMusicData.btnData[index].qml
                        leftBar.thisBtnText = leftBar.findMusicData.btnData[index].btnText
                    }
                    func()
                    rightContent.push({ callBack: func, name: leftBar.findMusicData.btnData[index].btnText, data: {} })
                }

                onEntered: { parent.isHoverd = true }
                onExited: { parent.isHoverd = false }
            }

            onParentChanged: {
                if (parent != null) {
                    anchors.horizontalCenter = parent.horizontalCenter
                }
            }
        }
    }

    // ============================================================
    // 我的音乐 — 单项按钮组件
    // ============================================================
    Component {
        id: myMusicDelegate
        Rectangle {
            property bool isHoverd: false
            property bool isThisBtn: leftBar.thisBtnText === leftBar.myMusicData.btnData[index].btnText
            width: leftBarFlickable.width - 15
            height: leftBar.btnHeight
            radius: 50
            color: if (isHoverd) return "#1F" + thisTheme.iconColor
                else return "#00000000"

            // 选中状态的高亮条
            Rectangle {
                width: isThisBtn ? parent.width : 0
                height: parent.height
                color: if (isThisBtn) return "#2F" + thisTheme.iconColor
                    else return "#1F" + thisTheme.iconColor
                radius: parent.radius

                Behavior on width {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.InOutQuad
                    }
                }
            }

            Row {
                width: parent.width
                height: parent.height - 10
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: parent.radius / 4
                spacing: 10

                QCImage {
                    id: icon
                    width: 20
                    height: width
                    anchors.verticalCenter: parent.verticalCenter
                    sourceSize: Qt.size(32, 32)
                    source: leftBar.myMusicData.btnData[index].btnIcon
                    color: "#" + thisTheme.fontColor
                }

                Text {
                    width: parent.width - icon.width - parent.spacing
                    height: contentHeight
                    font.pointSize: leftBar.fontSize
                    font.bold: isThisBtn ? true : false
                    elide: Text.ElideRight
                    anchors.verticalCenter: parent.verticalCenter
                    text: leftBar.myMusicData.btnData[index].btnText
                    color: "#" + thisTheme.fontColor
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true

                onClicked: function (mouse) {
                    if (leftBar.thisBtnText === leftBar.myMusicData.btnData[index].btnText) return
                    let func = () => {
                        leftBar.thisQml = leftBar.myMusicData.btnData[index].qml
                        leftBar.thisBtnText = leftBar.myMusicData.btnData[index].btnText
                    }
                    func()
                    rightContent.push({ callBack: func, name: leftBar.myMusicData.btnData[index].btnText, data: {} })
                }

                onEntered: { parent.isHoverd = true }
                onExited: { parent.isHoverd = false }
            }

            onParentChanged: {
                if (parent != null) {
                    anchors.horizontalCenter = parent.horizontalCenter
                }
            }
        }
    }

    // ============================================================
    // 我创建的歌单 — 单项按钮组件
    // ============================================================
    Component {
        id: createPlayListDelegate
        Rectangle {
            property bool isHoverd: false
            property bool isThisBtn: leftBar.thisBtnText === leftBar.myCreatePlaylistData.btnData[index].btnText
            width: leftBarFlickable.width - 15
            height: leftBar.btnHeight
            radius: 50
            color: if (isHoverd) return "#1F" + thisTheme.iconColor
                else return "#00000000"

            // 选中状态的高亮条
            Rectangle {
                width: isThisBtn ? parent.width : 0
                height: parent.height
                color: if (isThisBtn) return "#2F" + thisTheme.iconColor
                    else return "#1F" + thisTheme.iconColor
                radius: parent.radius

                Behavior on width {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.InOutQuad
                    }
                }
            }

            Row {
                width: parent.width
                height: parent.height - 10
                anchors.verticalCenter: parent.verticalCenter
                padding: parent.radius / 4
                spacing: 10

                QCImage {
                    id: icon
                    width: 20
                    height: width
                    anchors.verticalCenter: parent.verticalCenter
                    sourceSize: Qt.size(32, 32)
                    source: leftBar.myCreatePlaylistData.btnData[index].btnIcon
                    color: "#" + thisTheme.fontColor
                }

                Text {
                    width: parent.width - icon.width - parent.spacing - parent.padding
                    height: contentHeight
                    font.pointSize: leftBar.fontSize
                    font.bold: isThisBtn ? true : false
                    elide: Text.ElideRight
                    anchors.verticalCenter: parent.verticalCenter
                    text: leftBar.myCreatePlaylistData.btnData[index].btnText
                    color: "#" + thisTheme.fontColor
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true

                onClicked: function (mouse) {
                    if (leftBar.thisBtnText === leftBar.myCreatePlaylistData.btnData[index].btnText) return
                    let func = () => {
                        leftBar.thisQml = leftBar.myCreatePlaylistData.btnData[index].qml
                        leftBar.thisBtnText = leftBar.myCreatePlaylistData.btnData[index].btnText
                        rightContent.item.playListInfo = MyPlayListManager.data[index]
                    }
                    func()
                    rightContent.push({ callBack: func, name: "playList: " + leftBar.myCreatePlaylistData.btnData[index].btnText, data: {} })
                }

                onEntered: { parent.isHoverd = true }
                onExited: { parent.isHoverd = false }
            }

            onParentChanged: {
                if (parent != null) {
                    anchors.horizontalCenter = parent.horizontalCenter
                }
            }
        }
    }

    /**
     * 判断指定按钮名称是否为当前选中项
     * @param name - 按钮文字
     * @returns 是否匹配当前选中项
     */
    function getBtnCurrent(name) {
        var thisIndex = 0
        return thisBtnText === name
    }
}
