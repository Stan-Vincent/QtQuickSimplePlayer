#ifndef FRAMELESSWINDOW_H
#define FRAMELESSWINDOW_H

#include <QQuickWindow>

// FramelessWindow：无边框窗口组件
// 继承 QQuickWindow，实现自定义窗口边框和系统级窗口缩放/拖动功能
// 支持 8 个方向（四角 + 四边）的鼠标拖拽缩放
class FramelessWindow : public QQuickWindow
{
    Q_OBJECT
    // 鼠标位置枚举属性，供 QML 绑定使用
    Q_PROPERTY(MousePosition mouse_pos READ getMouse_pos WRITE setMouse_pos
               NOTIFY mouse_posChanged FINAL)

public:
    // 鼠标位置枚举：标记鼠标当前处于窗口的哪个边缘/角落
    enum MousePosition {
        NORMAL = 0,     // 普通区域
        TOPLEFT = 1,    // 左上角
        TOP,            // 上边缘
        TOPRIGHT,       // 右上角
        LEFT,           // 左边缘
        RIGHT,          // 右边缘
        BOTTOMLEFT,     // 左下角
        BOTTOM,         // 下边缘
        BOTTOMRIGHT     // 右下角
    };
    Q_ENUM(MousePosition);

    explicit FramelessWindow(QWindow * parent = nullptr);
    MousePosition getMouse_pos() const;
    void setMouse_pos(MousePosition newMouse_pos);

signals:
    void mouse_posChanged();

protected:
    void mousePressEvent(QMouseEvent* event);
    void mouseReleaseEvent(QMouseEvent* event);
    void mouseMoveEvent(QMouseEvent* event);

private:
    void setWindowGeometry(const QPointF &pos);  // 根据拖拽方向调整窗口大小和位置
    void setCursorIcon();                         // 根据鼠标位置设置对应的缩放光标
    MousePosition getMousePos(const QPointF &pos); // 判断鼠标所在的窗口区域

    int step = 8;                 // 边缘检测宽度（像素），鼠标在此范围内进入缩放模式
    MousePosition mouse_pos = NORMAL;  // 当前鼠标所在区域
    QPointF start_pos;            // 鼠标按下时的全局位置
    QPointF old_pos;              // 拖动前窗口位置
    QSize old_size;               // 拖动前窗口大小
};

#endif // FRAMELESSWINDOW_H
