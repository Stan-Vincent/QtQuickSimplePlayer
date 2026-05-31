#ifndef DESKTOPLYRIC_H
#define DESKTOPLYRIC_H

#include <QObject>
#include <QQuickView>
#include <QQuickWindow>     // 快速窗口基类
#include <QJsonObject>      // JSON 对象
#include <QJsonArray>       // JSON 数组
#include <QPixmap>          // 像素图
#include <QImage>           // 图片

// DesktopLyric：桌面歌词窗口类
// 继承 QQuickWindow，提供透明的、可拖动的桌面歌词显示窗口
// 支持通过遮罩(Mask)实现部分区域的显示与隐藏
class DesktopLyric : public QQuickWindow
{
    Q_OBJECT
public:
    explicit DesktopLyric(QQuickWindow *parent = nullptr);

    // 设置矩形填充遮罩：在指定位置显示一个矩形区域，其余部分透明
    Q_INVOKABLE void setFillMask(const int x,const int y,const int w,const int h);
    // 设置填充遮罩（JSON 重载版本）：可设置单个或多个矩形区域
    Q_INVOKABLE void setFillMask(const QJsonValue &o);
protected:
    // 鼠标事件处理，实现窗口拖动
    void mousePressEvent(QMouseEvent *event) override;
    void mouseReleaseEvent(QMouseEvent *event) override;
    void mouseMoveEvent(QMouseEvent *event) override;
private:
    QPoint m_oldPos;     // 拖动前的窗口位置
    QPoint m_startPos;   // 鼠标按下时的全局位置
};

#endif // DESKTOPLYRIC_H
