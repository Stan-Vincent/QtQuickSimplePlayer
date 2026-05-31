import QtQuick
import Qt5Compat.GraphicalEffects

/**
 * 圆角裁剪图片组件
 * 通过 OpacityMask 结合圆角 Rectangle 实现图片圆角裁剪效果
 */
Item {
    /** 图片源文件路径，默认使用应用图标 */
    property string source: "qrc:/Images/QingQueQ.png"

    /** 圆角半径 */
    property double radius: 8

    /** 图片加载状态，暴露内部 Image 的状态属性 */
    property int status: img.status

    /** 图片填充模式别名 */
    property alias fillMode: img.fillMode

    /** 图片源尺寸别名 */
    property alias sourceSize: img.sourceSize

    width: 30
    height: 30

    /** 内部图片：负责加载源图片，默认隐藏自身（由 OpacityMask 渲染） */
    Image {
        id: img
        anchors.fill: parent
        visible: false  // 隐藏自身，通过 OpacityMask 显示
        source: parent.source
        fillMode: Image.PreserveAspectCrop  // 保持宽高比裁剪
    }

    /** 透明度遮罩：用 mask 的形状裁剪 img 的显示区域 */
    OpacityMask {
        anchors.fill: parent
        source: img          // 源为内部图片
        maskSource: mask     // 遮罩源为下文的圆角矩形
    }

    /** 圆角矩形遮罩：作为裁剪形状，自身不可见 */
    Rectangle {
        id: mask
        anchors.fill: parent
        radius: parent.radius   // 使用外部传入的 radius
        visible: false
    }
}
