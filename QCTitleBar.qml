import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qc.window
import "./qcComponent"
import "./theme"

// ============================================================
// 顶部标题栏
// 包含：标题文字、前进/后退导航按钮、搜索框、主题切换、窗口控制按钮
// 同时支持窗口拖拽移动和双击最大化
// ============================================================
Rectangle {
    id: titleBar

    /** 当前主题对象 */
    property QCTheme thisTheme: ThemeManager.theme

    /** 字体大小 */
    property int fontSize: 11

    width: parent.width
    height: 60
    color: "#" + thisTheme.backgroundColor

    // ============================================================
    // 窗口拖拽与双击最大化区域
    // ============================================================
    MouseArea {
        property var click_pos: Qt.point(0, 0)
        anchors.fill: parent

        /** 拖拽移动窗口 */
        onPositionChanged: function (mouse) {
            if (!pressed || window.mouse_pos !== FramelessWindow.NORMAL) return

            if (!window.startSystemMove()) {
                // 如果系统拖拽不可用，手动计算偏移
                var offset = Qt.point(mouseX - click_pos.x, mouseY - click_pos.y)
                window.x += offset.x
                window.y += offset.y
            }
        }

        /** 记录按下时的鼠标位置 */
        onPressedChanged: function (mouse) {
            click_pos = Qt.point(mouseX, mouseY)
        }

        /** 双击切换最大化/正常窗口 */
        onDoubleClicked: {
            if (window.visibility === Window.Maximized) {
                window.showNormal()
            } else {
                window.showMaximized()
            }
        }

        // ============================================================
        // 标题栏内部布局
        // ============================================================
        RowLayout {
            width: parent.width - 20
            height: parent.height - 10
            anchors.centerIn: parent

            // ---- 左侧：标题文字 + 导航按钮 + 搜索框 ----
            Row {
                width: 460
                height: parent.height
                spacing: 15

                // 应用标题
                Text {
                    font.pointSize: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Music Player Demo"
                    color: "#" + thisTheme.fontColor
                }

                // 前进 / 后退导航按钮
                Row {
                    width: 70
                    height: 35

                    // 后退按钮
                    QCToolTipButton {
                        property bool isActive: rightContent.pageCurrent > 0 ? true : false
                        enabled: isActive
                        width: 35
                        height: width
                        transformOrigin: Item.Center
                        rotation: 90
                        cursorShape: Qt.PointingHandCursor
                        iconSource: "qrc:/Images/dropDown.svg"
                        hovredColor: "#0F" + thisTheme.iconColor
                        iconColor: isActive ? "#" + thisTheme.iconColor : "#4F" + thisTheme.iconColor
                        toolTip.border.color: "BLACK"

                        onClicked: function (mouse) {
                            forceActiveFocus()
                            rightContent.previousStep()
                        }
                    }

                    // 前进按钮
                    QCToolTipButton {
                        property bool isActive: rightContent.pageCurrent >= rightContent.pageStepCount - 1 ? false : true
                        enabled: isActive
                        width: 35
                        height: width
                        transformOrigin: Item.Center
                        rotation: -90
                        cursorShape: Qt.PointingHandCursor
                        iconSource: "qrc:/Images/dropDown.svg"
                        hovredColor: "#0F" + thisTheme.iconColor
                        iconColor: isActive ? "#" + thisTheme.iconColor : "#4F" + thisTheme.iconColor
                        toolTip.border.color: "BLACK"

                        onClicked: function (mouse) {
                            forceActiveFocus()
                            rightContent.nextStep()
                        }
                    }
                }

                // 搜索框
                QCTitleBarSearchBox {
                    width: 300
                }
            }

            // ---- 中间弹性空白 ----
            Item { Layout.preferredWidth: 10; Layout.fillWidth: true }

            // ---- 右侧：主题切换 + 最小化/最大化/关闭 ----
            Row {
                width: 30 * 5

                // 主题配置按钮
                QCToolTipButton {
                    id: themeConfigBtn
                    width: 35
                    height: width
                    anchors.verticalCenter: parent.verticalCenter
                    cursorShape: Qt.PointingHandCursor
                    iconSource: "qrc:/Images/theme.svg"
                    hovredColor: "#1F" + thisTheme.iconColor
                    iconColor: "#" + thisTheme.fontColor

                    onClicked: function (mouse) {
                        if (p_ThemeManagerConfigLabel.visible) {
                            isHighlight = false
                            p_ThemeManagerConfigLabel.close()
                        } else {
                            isHighlight = true
                            p_ThemeManagerConfigLabel.open()
                        }
                    }
                }

                // 最小化按钮
                Rectangle {
                    id: minWindowBtn
                    property bool isHoverd: false
                    width: 35
                    height: width
                    radius: 100
                    color: if (isHoverd) return "#1F" + thisTheme.iconColor
                        else return "#00000000"

                    // 绘制"最小化"横线图标
                    Rectangle {
                        width: parent.width / 2
                        height: 3
                        anchors.centerIn: parent
                        color: "#" + thisTheme.fontColor
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            forceActiveFocus()
                            window.showMinimized()
                        }
                        onEntered: { parent.isHoverd = true }
                        onExited: { parent.isHoverd = false }
                    }
                }

                // 最大化/还原按钮
                Rectangle {
                    id: minMaxWindowBtn
                    property bool isHoverd: false
                    width: 35
                    height: width
                    radius: 100
                    color: if (isHoverd) return "#1F" + thisTheme.iconColor
                        else return "#00000000"

                    // 绘制"最大化"空心方框图标
                    Rectangle {
                        width: parent.width / 2
                        height: width
                        anchors.centerIn: parent
                        radius: 100
                        color: "#00000000"
                        border.width: 2
                        border.color: "#" + thisTheme.fontColor
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: function (mouse) {
                            forceActiveFocus()
                            if (window.visibility === Window.Maximized) {
                                window.showNormal()
                            } else {
                                window.showMaximized()
                            }
                        }
                        onEntered: { parent.isHoverd = true }
                        onExited: { parent.isHoverd = false }
                    }
                }

                // 关闭按钮
                Rectangle {
                    id: quitWindowBtn
                    property bool isHoverd: false
                    width: 35
                    height: width
                    radius: 100
                    color: if (isHoverd) return "#1F" + thisTheme.iconColor
                        else return "#00000000"

                    // 绘制"关闭"叉号图标（两条旋转线）
                    Rectangle {
                        width: parent.width / 2
                        height: 3
                        border.color: "#" + thisTheme.fontColor
                        anchors.centerIn: parent
                        rotation: 45
                        color: "#" + thisTheme.fontColor
                    }
                    Rectangle {
                        width: parent.width / 2
                        height: 3
                        border.color: "#" + thisTheme.fontColor
                        anchors.centerIn: parent
                        rotation: -45
                        color: "#" + thisTheme.fontColor
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            forceActiveFocus()
                            Qt.quit()
                        }
                        onEntered: { parent.isHoverd = true }
                        onExited: { parent.isHoverd = false }
                    }
                }
            }
        }
    }
}
