import QtQuick

/**
 * 分页切换栏组件
 * 提供上一页/下一页、页码按钮以及跳转到最后一页的功能
 */
Item { // 底部页脚部分
    id: footer

    /** 页码按钮的背景颜色 */
    property string color: ""

    /** 当前页码的边框颜色 */
    property string borderColor: ""

    /** 页码文字颜色 */
    property string fontColor: ""

    /** 上一页按钮图标源 */
    property string preBtnSource: ""

    /** 下一页按钮图标源 */
    property string nextBtnSource: ""

    /** 当前选中页码（从0开始） */
    property int curretIndex: 0

    /** 总页数 */
    property int count: 10

    /** 最多显示的页码按钮数量 */
    property int maxItems: 8

    width: parent.width
    height: 120

    /** 页码切换时触发 */
    signal clicked()

    /** 水平排列的按钮行 */
    Row {
        width: footer.getAllWidth(children,spacing)
        height: 35
        spacing: 10
        anchors.centerIn: parent

        /** 后退一页按钮 */
        Rectangle {
            property bool isHoverd: false
            width: 35
            height: width
            radius: 12
            color: footer.color

            /** 向上的箭头图标 */
            QCImage {
                width: parent.width * .45
                height: width
                anchors.centerIn: parent
                rotation: 90
                source: footer.preBtnSource
                color: footer.fontColor
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true

                /** 点击后退一页，不能小于0 */
                onClicked: function (mouse) {
                    if(!(footer.curretIndex-1 < 0) ) {
                        footer.curretIndex = footer.curretIndex-1
                    }
                }
                onEntered: {
                    parent.isHoverd = true
                }
                onExited: {
                    parent.isHoverd = false
                }
            }
        }

        /** 页码按钮列表 */
        Repeater {
            id: repeater

            /** 偏移量：当总页数超过最大显示数时，计算开始显示的偏移 */
            property int offset: footer.count - footer.maxItems > 0 ? footer.count - footer.maxItems - 1 : 0

            anchors.centerIn: parent

            /** 显示数量：取总页数和最大显示数中较小的值 */
            model: footer.count > footer.maxItems ? footer.maxItems : footer.count

            /** 单个页码按钮 */
            delegate: Rectangle {
                /** 实际的页码索引（考虑了偏移量） */
                property int thisIndex: index + repeater.setIndexOffset(footer.curretIndex)
                property bool isHoverd: false

                width: 35
                height: width
                radius: 12
                color: footer.color

                /** 当前选中页码显示边框 */
                border.color: footer.curretIndex === thisIndex ? footer.borderColor : "#00000000"

                /** 页码数字 */
                Text {
                    anchors.centerIn: parent
                    font.pointSize: 12
                    text: thisIndex+1          // 页码从1开始显示
                    color: footer.fontColor
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    hoverEnabled: true

                    /** 点击跳转到该页码 */
                    onClicked: function (mouse) {
                        footer.curretIndex = parent.thisIndex
                        footer.clicked()
                    }
                    onEntered: {
                        parent.isHoverd = true
                    }
                    onExited: {
                        parent.isHoverd = false
                    }
                }
            }

            /**
             * 计算当前页码的偏移量
             * 用于在总页数超过最大显示数时，确定从哪个页码开始显示
             */
            function setIndexOffset(index) {
                if(repeater.offset <=0) return 0
                if(repeater.offset - index > 0) {
                    return index
                } else {
                    return repeater.offset
                }
            }
        }

        /** 省略号按钮：总页数超过最大显示数时显示 */
        Rectangle {
            property bool isHoverd: false
            visible: footer.count > footer.maxItems
            width: 35
            height: width
            radius: 12
            color: "#00000000"

            /** 省略号文本 */
            Text {
                anchors.centerIn: parent
                font.pointSize: 20
                text: "···"
                color: footer.fontColor
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onClicked: function (mouse) {
                    // 当前未实现点击行为
                }
                onEntered: {
                    parent.isHoverd = true
                }
                onExited: {
                    parent.isHoverd = false
                }
            }
        }

        /** 最后一页按钮：总页数超过最大显示数时显示 */
        Rectangle {
            property bool isHoverd: false
            visible: footer.count > footer.maxItems
            width: 35
            height: width
            radius: 12
            color: footer.color

            /** 若当前是最后一页则显示边框选中状态 */
            border.color: footer.curretIndex === footer.count-1 ? footer.borderColor : "#00000000"

            /** 显示最后一页页码 */
            Text {
                anchors.centerIn: parent
                font.pointSize: 12
                text: footer.count
                color: footer.fontColor
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true

                /** 点击直接跳转到最后一页 */
                onClicked: function (mouse) {
                    footer.curretIndex = footer.count-1
                }
                onEntered: {
                    parent.isHoverd = true
                }
                onExited: {
                    parent.isHoverd = false
                }
            }
        }

        /** 前进一页按钮 */
        Rectangle {
            property bool isHoverd: false
            width: 35
            height: width
            radius: 12
            color: footer.color

            /** 向下的箭头图标 */
            QCImage {
                width: parent.width * .45
                height: width
                anchors.centerIn: parent
                rotation: -90
                source: footer.nextBtnSource
                color: footer.fontColor
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                /** 点击前进一页，不能超过总页数 */
                onClicked: function (mouse) {
                    if(!(footer.curretIndex+1 >= footer.count) ) {
                        footer.curretIndex = footer.curretIndex+1
                    }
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

    /**
     * 计算所有可见子项的总宽度（含间距）
     * @param children 子项数组
     * @param spacing 间距
     * @return 总宽度
     */
    function getAllWidth(children,spacing) {
        var w = 0
        var visibleCount = 0
        for(var i = 0; i < children.length;i++) {
            if(children[i].visible) {
                w += children[i].width
            } else {
                visibleCount++;
            }
        }
        return w + spacing * (children.length-1-visibleCount-1)
    }
}
