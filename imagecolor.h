#ifndef IMAGECOLOR_H
#define IMAGECOLOR_H

#include <QObject>
#include <QImage>
#include <QColor>
#include <QVector>
#include <QRandomGenerator>
#include <cmath>
#include <QDebug>

// ImageColor：图片颜色分析类
// 提供从图片中提取主要颜色的功能，使用 K-means++ 聚类算法
// 可获取图片的平均颜色或最主要的 k 种颜色
class ImageColor : public QObject
{
    Q_OBJECT
public:
    ImageColor();
    explicit ImageColor(const QImage &image);

    // 获取图片的平均颜色，返回 HTML 颜色名（如 "#RRGGBB"）
    Q_INVOKABLE QString avgColor(const QImage &image);
    // 使用 K-means++ 算法获取图片的主要颜色列表
    Q_INVOKABLE QVector<QColor> getMainColors(const QImage &image);

    double m_minDistance = 15;  // 聚类的最小颜色距离阈值
    const int k = 5;            // 聚类中心数量（提取 5 种主要颜色）
    const int maxIterations = 5; // K-means 最大迭代次数

private:
    // 计算两个颜色的欧氏距离
    double colorDistance(const QColor &c1, const QColor &c2);
    // K-means++ 初始化聚类中心
    QVector<QColor> kmeans_plusplus(const QImage& image, int k);
};

#endif // IMAGECOLOR_H
