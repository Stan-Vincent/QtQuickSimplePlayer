import QtQuick
import QtQuick.Controls
import Qt5Compat.GraphicalEffects
import qc.window
import "../../qcComponent"

/*
    歌词详情页 背景管理组件
    根据当前歌曲封面自动切换背景：封面模糊背景或渐变背景
    使用双缓冲机制实现背景图片平滑切换
*/

Item {
    width: parent.width
    height: parent.height

    // 图片颜色提取工具
    ImageColor {
        id: imgColor
    }

    // 背景加载器
    Loader {
        id: background
        anchors.fill: parent
        sourceComponent: gradientBackground  // 默认使用渐变背景
        Rectangle {
            anchors.fill: parent {
            }
        }
    }

    // 封面模糊背景组件（双缓冲切换）
    Component {
        id: imgBackground
        Item {
            property string source: p_music_Player.thisPlayMusicInfo.coverImg

            // 图片来源变化时切换显示缓冲
            onSourceChanged: {
                if(backgroundImg.visible) {
                    backgroundImgBuffer.source = source
                } else {
                    backgroundImg.source = source
                }
            }

            anchors.fill: background

            // 图片缓冲A
            Image {
                id: backgroundImg
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(500,500)
                opacity: 1
                onStatusChanged: {
                    if(status === Image.Error) {
                        console.log("切换背景失败！！")
                    }
                    // 图片加载完成后切换显示
                    if(status === Image.Ready && !visible) {
                        visible = true
                        backgroundImgBuffer.source = ""
                        backgroundImgBuffer.visible = false
                        blurBackgroundImg.source = backgroundImg
                        console.log("当前显示: img1")
                    }
                }
            }

            // 图片缓冲B
            Image {
                id: backgroundImgBuffer
                visible: false
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(500,500)
                opacity: 1
                onStatusChanged: {
                    if(status === Image.Error) {
                        console.log("切换背景失败！！")
                    }
                    if(status === Image.Ready&& !visible) {
                        visible = true
                        backgroundImg.source = ""
                        backgroundImg.visible = false
                        blurBackgroundImg.source = backgroundImgBuffer
                        console.log("当前显示: img2")
                    }
                }
            }

            // 高斯模糊效果
            GaussianBlur {
                id: blurBackgroundImg
                anchors.fill: parent
                radius: musicLyricPage.backgroundImgBlur
                samples: 120
            }

            // 半透明暗色遮罩
            ColorOverlay {
                anchors.fill: parent
                source: parent
                color: "#3F000000"
            }
        }
    }

    // 渐变背景组件（从封面提取主色调生成渐变色）
    Component {
        id: gradientBackground
        Item {
            anchors.fill: parent

            // 线性渐变
            LinearGradient {
                id: linear
                anchors.fill: parent
                start: Qt.point(0,0)
                end: Qt.point(width,height)
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "red" }
                    GradientStop { position: 1.0; color: "blue" }
                }

                // 监听封面图状态，加载完成后提取颜色
                Connections {
                    target: content.coverItem
                    function onStatusChanged() {
                        if(content.coverItem.status === Image.Ready) {
                            var callBack = res => {
                                var colors = imgColor.getMainColors(res.image)
                                linear.gradient.stops[0].color = colors[2]
                                linear.gradient.stops[1].color = colors[3]
                            }
                            content.coverItem.grabToImage(callBack,Qt.size(200,200))
                        }
                    }
                }

                // 组件初始化时提取颜色
                Component.onCompleted: {
                    if(content.coverItem.status === Image.Ready) {
                        var callBack = res => {
                            var colors = imgColor.getMainColors(res.image)
                            linear.gradient.stops[0].color = colors[0]
                            linear.gradient.stops[1].color = colors[1]
                            linear.gradient.stops[2].color = colors[2]
                        }
                        content.coverItem.grabToImage(callBack,Qt.size(200,200))
                    }
                }
            }

            // 半透明暗色遮罩
            ColorOverlay {
                anchors.fill: parent
                color: "#3F000000"
            }
        }
    }
}
