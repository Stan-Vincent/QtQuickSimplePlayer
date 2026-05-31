#include "framelesswindow.h"

// 构造函数：创建无边框窗口
FramelessWindow::FramelessWindow(QWindow * parent) : QQuickWindow(parent)
{
    this->setFlags(Qt::Window | Qt::FramelessWindowHint | Qt::WindowMinMaxButtonsHint);
    this->setColor(Qt::transparent);  // 背景透明，由 QML 层绘制
    this->show();
}

// mousePressEvent：鼠标按下时记录起始状态
void FramelessWindow::mousePressEvent(QMouseEvent *event)
{
    this->start_pos = event->globalPosition();   // 记录鼠标按下时的全局坐标
    this->old_pos = this->position();            // 记录窗口当前位置
    this->old_size = this->size();               // 记录窗口当前大小
    event->ignore();
    QQuickWindow::mousePressEvent(event);
}

// mouseReleaseEvent：鼠标释放时更新位置记录
void FramelessWindow::mouseReleaseEvent(QMouseEvent *event)
{
    this->old_pos = this->position();
    QQuickWindow::mouseReleaseEvent(event);
}

// mouseMoveEvent：鼠标移动时的处理
// 左键按下时执行窗口拖拽/缩放；未按下时更新鼠标样式
void FramelessWindow::mouseMoveEvent(QMouseEvent *event)
{
    QPointF pos = event->position();
    if(event->buttons() & Qt::LeftButton) {
        // 左键拖拽时根据鼠标所在区域调整窗口
        this->setWindowGeometry(event->globalPosition());
        if(pos.y() <= 80) {
            // 顶部区域拖拽可扩展为窗口移动（当前未启用）
        }
    } else {
        // 未按下时：检测鼠标位置并设置对应光标样式
        this->mouse_pos = this->getMousePos(pos);
        this->setCursorIcon();
    }
    QQuickWindow::mouseMoveEvent(event);
}

// setWindowGeometry：根据鼠标拖拽方向和偏移量调整窗口几何属性
// 支持 8 个方向的窗口缩放，保持最小尺寸约束
void FramelessWindow::setWindowGeometry(const QPointF &pos)
{
    QPointF offset = this->start_pos - pos;       // 计算鼠标拖拽偏移量
    if(offset.x() == 0 && offset.y() == 0) return;

    // 辅助 lambda：根据新尺寸和位置调整窗口，确保不小于最小尺寸
    static auto set_geometry_func = [this](const QSize &size, const QPointF &pos) {
        QPointF t_pos = this->old_pos;
        QSize t_size = minimumSize();
        if(size.width() > minimumWidth()) {
            t_pos.setX(pos.x());
            t_size.setWidth(size.width());
        } else if(this->mouse_pos == LEFT) {
            t_pos.setX(this->old_pos.x() + this->old_size.width() - minimumWidth());
        }
        if(size.height() > minimumHeight()) {
            t_pos.setY(pos.y());
            t_size.setHeight(size.height());
        } else if(this->mouse_pos == TOP) {
            t_pos.setY(this->old_pos.y() + this->old_size.height() - minimumHeight());
        }
        this->setGeometry(t_pos.x(), t_pos.y(), t_size.width(), t_size.height());
        this->update();
    };

    // 根据 8 个方向分别计算偏移
    switch (this->mouse_pos) {
    case TOPLEFT:
        set_geometry_func(this->old_size + QSize(offset.x(), offset.y()),
                          this->old_pos - offset);
        break;
    case TOP:
        set_geometry_func(this->old_size + QSize(0, offset.y()),
                          this->old_pos - QPointF(0, offset.y()));
        break;
    case TOPRIGHT:
        set_geometry_func(this->old_size - QSize(offset.x(), -offset.y()),
                          this->old_pos - QPointF(0, offset.y()));
        break;
    case LEFT:
        set_geometry_func(this->old_size + QSize(offset.x(), 0),
                          this->old_pos - QPointF(offset.x(), 0));
        break;
    case RIGHT:
        set_geometry_func(this->old_size - QSize(offset.x(), 0),
                          this->position());
        break;
    case BOTTOMLEFT:
        set_geometry_func(this->old_size + QSize(offset.x(), -offset.y()),
                          this->old_pos - QPointF(offset.x(), 0));
        break;
    case BOTTOM:
        set_geometry_func(this->old_size + QSize(0, -offset.y()),
                          this->position());
        break;
    case BOTTOMRIGHT:
        set_geometry_func(this->old_size - QSize(offset.x(), offset.y()),
                          this->position());
        break;
    default:
        break;
    }
}

// setCursorIcon：根据鼠标所在窗口区域设置对应的缩放光标样式
void FramelessWindow::setCursorIcon()
{
    static bool isSet = false;
    switch (this->mouse_pos) {
    case TOPLEFT:
    case BOTTOMRIGHT:
        this->setCursor(Qt::SizeFDiagCursor);   // ↖↘ 对角线缩放
        isSet = true;
        break;
    case TOP:
    case BOTTOM:
        this->setCursor(Qt::SizeVerCursor);     // ↕ 垂直缩放
        isSet = true;
        break;
    case TOPRIGHT:
    case BOTTOMLEFT:
        this->setCursor(Qt::SizeBDiagCursor);   // ↗↙ 对角线缩放
        isSet = true;
        break;
    case LEFT:
    case RIGHT:
        this->setCursor(Qt::SizeHorCursor);     // ↔ 水平缩放
        isSet = true;
        break;
    default:
        if(isSet) {
            isSet = false;
            this->unsetCursor();                // 恢复默认光标
        }
        break;
    }
}

// getMousePos：根据鼠标坐标判断其位于窗口的哪个区域
// 边缘检测宽度为 step（8 像素）
FramelessWindow::MousePosition FramelessWindow::getMousePos(const QPointF &pos)
{
    int x = pos.x();
    int y = pos.y();
    int w = this->width();
    int h = this->height();

    MousePosition mouse_pos = NORMAL;

    if(x >= 0 && x <= this->step && y >= 0 && y <= this->step) {
        mouse_pos = TOPLEFT;
    } else if(x > this->step && x < (w - this->step) && y >= 0 && y <= this->step) {
        mouse_pos = TOP;
    } else if(x >= (w - this->step) && x <= w && y >= 0 && y <= this->step) {
        mouse_pos = TOPRIGHT;
    } else if(x >= 0 && x <= this->step && y > this->step && y < (h - this->step)) {
        mouse_pos = LEFT;
    } else if(x >= (w - this->step) && x <= w && y > this->step && y < (h - this->step)) {
        mouse_pos = RIGHT;
    } else if(x >= 0 && x <= this->step && y >= (h - this->step) && y < h) {
        mouse_pos = BOTTOMLEFT;
    } else if(x > this->step && x < (w - this->step) && y >= (h - this->step) && y <= h) {
        mouse_pos = BOTTOM;
    } else if(x >= (w - this->step) && x <= w && y >= (h - this->step) && y <= h) {
        mouse_pos = BOTTOMRIGHT;
    }
    return mouse_pos;
}

FramelessWindow::MousePosition FramelessWindow::getMouse_pos() const
{
    return mouse_pos;
}

void FramelessWindow::setMouse_pos(MousePosition newMouse_pos)
{
    if (mouse_pos == newMouse_pos)
        return;
    mouse_pos = newMouse_pos;
    emit mouse_posChanged();
}
