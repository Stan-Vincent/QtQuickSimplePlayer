import QtQuick
import QtQuick.Controls
import "./qcComponent"

// ============================================================
// 搜索框组件
// 包含文本输入框和搜索按钮
// 支持回车搜索和按钮点击搜索，切换右侧内容到搜索详情页
// ============================================================
Rectangle {
    width: 180
    height: searchTextField.height + 10
    radius: width / 2
    border.width: 2

    /** 获得焦点时显示主题色边框，否则透明 */
    border.color: if (searchTextField.focus) return "#FF" + thisTheme.iconColor
        else return "#00000000"

    color: "#1F" + thisTheme.iconColor

    /** 边框颜色过渡动画 */
    Behavior on border.color {
        ColorAnimation {
            duration: 200
        }
    }

    // ---------- 文本输入框 ----------
    TextField {
        id: searchTextField

        /** 占位弹出框（用于触发搜索建议等，当前预留） */
        property Popup popup: Popup {
            width: 0
            height: 0
            closePolicy: Popup.CloseOnPressOutsideParent
        }

        width: parent.width - 20 - height
        height: contentHeight + 5
        focus: searchTextField.popup.visible
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 10
        font.pointSize: fontSize
        color: "#" + thisTheme.fontColor

        background: Rectangle {
            color: "#00000000"
            border.width: 0
        }

        /** 点击输入框时打开弹出框 */
        onPressed: {
            searchTextField.popup.open()
        }

        /** 回车键执行搜索 */
        Keys.onReturnPressed: function () {
            parent.gotoSearchDetailPage()
            rightContent.push({ callBack: gotoSearchDetailPage, name: "search" + searchTextField.text, data: {} })
        }
    }

    // ---------- 搜索按钮 ----------
    QCToolTipButton {
        width: searchTextField.height
        height: width
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: 10
        cursorShape: Qt.PointingHandCursor
        iconSource: "qrc:/Images/search.svg"
        hovredColor: "#1F" + thisTheme.iconColor
        iconColor: "#" + thisTheme.iconColor

        onClicked: {
            parent.gotoSearchDetailPage()
            rightContent.push({ callBack: gotoSearchDetailPage, name: "search" + searchTextField.text, data: {} })
        }
    }

    /**
     * 切换到搜索详情页面
     * 将输入框内容（或 placeholder）传递给搜索页面
     */
    function gotoSearchDetailPage() {
        searchTextField.focus = false

        leftBar.thisQml = ""
        leftBar.thisBtnText = ""
        rightContent.thisQml = "pageQml/PageMusicSearchDetail.qml"

        if (searchTextField.text === "") {
            rightContent.item.searchText = searchTextField.placeholderText
            rightContent.item.updateAll()
        } else {
            rightContent.item.searchText = searchTextField.text
            rightContent.item.updateAll()
        }
    }
}
