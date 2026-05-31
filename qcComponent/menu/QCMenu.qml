// QCmenu.qml - 自定义菜单组件
import QtQuick
import QtQuick.Controls
import QtQuick.Controls.impl
import QtQuick.Templates as T
import Qt5Compat.GraphicalEffects

/**
 * 自定义右键菜单组件
 * 基于 T.Menu 封装，支持自定义边框颜色、背景颜色和默认菜单项样式
 */
T.Menu  {
    id: control

    /** 菜单边框颜色 */
    property color borderColor: "black"

    /** 菜单背景颜色 */
    property color backgroundColor: "white"

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)

    margins: 0
    overlap: 1

    /** 图标尺寸 */
    icon.width: 24
    icon.height: 24

    /** 默认字体设置 */
    font{
        family: "黑体"
        pixelSize: 14
    }

    /** 默认菜单项委托 */
    delegate: QCMenuItem{}

    /** 菜单项列表视图 */
    contentItem: ListView {
        implicitHeight: contentHeight
        model: control.contentModel
        interactive: Window.window ? contentHeight > Window.window.height : false
        clip: true
        currentIndex: control.currentIndex

        ScrollIndicator.vertical: ScrollIndicator {}
    }

    /** 菜单背景 */
    background: Rectangle {
        implicitWidth: 122
        implicitHeight: 32
        color: control.backgroundColor
        border.width: 1
        border.color: control.borderColor
    }

    /** 模态遮罩 */
    T.Overlay.modal: Rectangle {
        color: Color.transparent(control.palette.shadow, 0.5)
    }

    /** 非模态遮罩 */
    T.Overlay.modeless: Rectangle {
        color: Color.transparent(control.palette.shadow, 0.12)
    }
}
