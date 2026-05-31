import QtQuick
import Qt5Compat.GraphicalEffects

/**
 * 自定义可着色图标组件
 * 基于 Image 封装，支持通过 ColorOverlay 对图标进行颜色覆盖
 */
Image {
    id: imgRoot

    /** 图标叠加颜色，支持十六进制颜色值，默认透明 */
    property string color: "#00000000"

    width: 30   // 组件宽度
    height: width  // 组件高度，默认等于宽度（正方形）

    /** 默认图标源文件路径 */
    source: "qrc:/Images/bookmark.svg"

    /** 颜色叠加层：将图标渲染为指定颜色 */
    ColorOverlay {
        anchors.fill: parent  // 充满父对象
        source: parent        // 源对象为父级 Image
        color: imgRoot.color  // 叠加的目标颜色
    }
}
