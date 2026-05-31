// QCmenuitem.qml - 自定义菜单项组件
import QtQuick 2.12
import QtQuick.Templates 2.12 as T
import QtQuick.Controls 2.12
import QtQuick.Controls.impl 2.12

/**
 * 自定义菜单项组件
 * 基于 T.MenuItem 封装，支持自定义文字颜色、图标颜色，以及指示器和箭头图标
 */
T.MenuItem {
    id: control

    /** 菜单项文字颜色 */
    property string textColor: "#FFFFFF"

    /** 菜单项图标颜色 */
    property string iconColor: "#FFFFFF"

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding,
                             implicitIndicatorHeight + topPadding + bottomPadding)

    padding: 8
    spacing: 10

    /** 图标尺寸 */
    icon.width: 20
    icon.height: 20
    icon.color: control.palette.windowText

    /** 字体设置 */
    font {
        pointSize: 10
        family: "黑体"
    }

    /** 菜单项内容：图标 + 文字 */
    contentItem: IconLabel {
        readonly property real arrowPadding: control.subMenu && control.arrow ? control.arrow.width + control.spacing : 0
        readonly property real indicatorPadding: control.checkable && control.indicator ? control.indicator.width + control.spacing : 0
        leftPadding: !control.mirrored ? indicatorPadding : arrowPadding
        rightPadding: control.mirrored ? indicatorPadding : arrowPadding

        spacing: control.spacing
        mirrored: control.mirrored
        display: control.display
        alignment: Qt.AlignLeft

        icon: control.icon
        text: control.text
        font: control.font
        color: control.textColor
    }

    /** 选中指示器（可勾选菜单项使用） */
    indicator: ColorImage {
        x: control.mirrored ? control.width - width - control.rightPadding : control.leftPadding
        y: control.topPadding + (control.availableHeight - height) / 2

        visible: control.checked
        source: control.checkable ? "qrc:/qt-project.org/imports/QtQuick/Controls/Basic/images/check.png" : ""
        defaultColor: "#353637"
    }

    /** 子菜单箭头指示器 */
    arrow: ColorImage {
        x: control.mirrored ? control.leftPadding : control.width - width - control.rightPadding
        y: control.topPadding + (control.availableHeight - height) / 2

        visible: control.subMenu
        mirror: control.mirrored
        source: control.subMenu ? "qrc:/qt-project.org/imports/QtQuick/Controls/Basic/images/arrow-indicator.png" : ""
        color: control.palette.windowText
        defaultColor: "#353637"
    }

    /** 菜单项背景（支持按下和高亮状态） */
    background: Rectangle {
        implicitWidth: 200
        implicitHeight: 40
        x: 1
        y: 1
        width: control.width
        height: control.height
        color: control.down ? control.palette.midlight : control.highlighted ? control.palette.light : "transparent"
    }
}
