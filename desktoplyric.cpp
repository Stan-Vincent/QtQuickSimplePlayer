#include "desktoplyric.h"
#include <QBitmap>     // 单色位图，用于设置窗口遮罩
#include <QPainter>    // 绘图器

// 构造函数：创建透明的、置顶的无边框窗口
DesktopLyric::DesktopLyric(QQuickWindow * parent) : QQuickWindow(parent)
{
    // 设置窗口标志：置顶显示 | 无边框
    this->setFlags(Qt::WindowStaysOnTopHint | Qt::FramelessWindowHint);
    this->setColor(Qt::transparent);  // 窗口背景透明
    this->show();                     // 立即显示
}

// 设置矩形填充遮罩（四个整数参数版本）
// 在透明窗口的 (x,y) 位置绘制 w×h 的不透明矩形，其余部分透明
void DesktopLyric::setFillMask(const int x,const int y,const int w,const int h)
{
    // 创建与窗口大小相同的单色位图
    QBitmap bitmap(this->width(),this->height());
    QPainter painter(&bitmap);
    painter.setBrush(Qt::color0);        // 默认填充透明（黑色）
    painter.drawRect(0, 0, this->width(), this->height()); // 整个区域透明
    painter.setBrush(Qt::color1);        // 设置中间区域为不透明（白色）
    painter.drawRect(x, y, w, h);        // 在指定位置绘制不透明矩形
    painter.end();

    this->setMask(bitmap);               // 应用遮罩，实现局部显示
}

// 设置填充遮罩（JSON 重载版本）
// 支持单个矩形对象 {"x":...,"y":...,"w":...,"h":...}
// 或多个矩形数组 [{...},{...},...]
void DesktopLyric::setFillMask(const QJsonValue &o)
{
    QBitmap bitmap(this->width(),this->height());
    QPainter painter(&bitmap);
    painter.setBrush(Qt::color0);
    painter.drawRect(0, 0, this->width(), this->height());

    QJsonArray jsonArr = o.toArray();          // 尝试转为数组
    if(jsonArr.isEmpty()) {                     // 如果是单个对象而非数组
        painter.setBrush(Qt::color1);
        painter.drawRect(o["x"].toDouble(), o["y"].toDouble(),
                         o["w"].toDouble(), o["h"].toDouble());
    } else {
        // 遍历数组，为每个矩形绘制不透明区域
        for(int i = 0; i < jsonArr.count(); i++ ) {
            QJsonObject obj = jsonArr[i].toObject();
            painter.setBrush(Qt::color1);
            painter.drawRect(obj["x"].toDouble(), obj["y"].toDouble(),
                             obj["w"].toDouble(), obj["h"].toDouble());
        }
    }
    painter.end();
    this->setMask(bitmap);
}

// 鼠标按下事件：记录起始位置和窗口当前位置
void DesktopLyric::mousePressEvent(QMouseEvent *event)
{
    this->m_startPos = event->globalPosition().toPoint(); // 鼠标全局位置
    this->m_oldPos = position();                           // 窗口当前位置
    event->ignore();
    QQuickWindow::mousePressEvent(event);
}

// 鼠标释放事件：更新记录的窗口位置
void DesktopLyric::mouseReleaseEvent(QMouseEvent *event)
{
    this->m_oldPos = this->position();                     // 更新位置
    QQuickWindow::mouseReleaseEvent(event);
}

// 鼠标移动事件：实现窗口拖拽
void DesktopLyric::mouseMoveEvent(QMouseEvent *event)
{
    if (event->buttons() & Qt::LeftButton) { // 左键按下时拖动
        // 新位置 = 旧窗口位置 - 鼠标起始偏移 + 当前鼠标位置
        this->setPosition(this->m_oldPos - this->m_startPos
                          + event->globalPosition().toPoint());
    }
    QQuickWindow::mouseMoveEvent(event);
}
