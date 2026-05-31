// QCScrollBar.qml - 自定义滚动条组件
import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Controls.impl 2.12
import QtQuick.Templates 2.12 as T

/**
 * 自定义滚动条组件
 * 继承自 T.ScrollBar，支持自定义手柄颜色、尺寸和交互样式
 */
T.ScrollBar {
    id: control

    /** 手柄默认颜色（正常状态） */
    property color handleNormalColor: "darkCyan"

    /** 手柄悬停颜色（比正常颜色稍亮） */
    property color handleHoverColor: Qt.lighter(handleNormalColor,1.1)

    /** 手柄按下颜色（比正常颜色稍暗） */
    property color handlePressColor: Qt.darker(handleNormalColor,1.1)

    /** 手柄宽度（交互模式下的尺寸） */
    property real handleWidth: 10

    /** 手柄高度（交互模式下的尺寸） */
    property real handleHeight: 10

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    /** 背景整体尺寸和手柄之间的间隔 */
    padding: 1

    /** 可见性策略：当策略为 AlwaysOff 时隐藏 */
    visible: control.policy !== T.ScrollBar.AlwaysOff

    /** 滚动条手柄（滑块）的外观定义 */
    contentItem: Rectangle {
        implicitWidth: control.interactive ? handleWidth : 2
        implicitHeight: control.interactive ? handleHeight : 2

        radius: width / 2  // 半圆手柄
        /** 根据按压/悬停/正常状态切换颜色 */
        color: if(control.pressed) return handlePressColor
               else if(control.hovered) return handleHoverColor
               else return handleNormalColor

        // 超出显示范围时显示滚动条，否则透明隐藏
        opacity:(control.policy === T.ScrollBar.AlwaysOn || control.size < 1.0)?1.0:0.0
    }

    // 一般不需要背景，以下为注释掉的默认背景实现
    /*background: Rectangle{
        implicitWidth: control.interactive ? handleHeight : 2
        implicitHeight: control.interactive ? handleHeight : 2
        color: "skyblue"
        //opacity: 0.3
    }*/
}
