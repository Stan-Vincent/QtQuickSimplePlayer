#include "imagecolor.h"

// 默认构造函数
ImageColor::ImageColor()
{
}

// 带图片的构造函数：构造时即计算平均颜色
ImageColor::ImageColor(const QImage &image)
{
    this->avgColor(image);
}

// colorDistance：计算两个颜色在 RGB 空间中的欧氏距离
// 距离越小表示颜色越相似
double ImageColor::colorDistance(const QColor &c1, const QColor &c2)
{
    int dr = c1.red() - c2.red();
    int dg = c1.green() - c2.green();
    int db = c1.blue() - c2.blue();
    return std::sqrt(dr * dr + dg * dg + db * db);
}

// avgColor：计算图片所有像素的平均颜色
// 遍历每个像素累加 RGB 值，除以总像素数得到平均值
QString ImageColor::avgColor(const QImage &image)
{
    qDebug() << "图片宽高" << "w: " << image.width() << " h: "<< image.height();

    int totalRed = 0;
    int totalGreen = 0;
    int totalBlue = 0;
    int totalPixels = image.width() * image.height();

    // 遍历图片所有像素，累加 RGB 值
    for (int y = 0; y < image.height(); ++y) {
        for (int x = 0; x < image.width(); ++x) {
            QColor color(image.pixel(x, y));
            totalRed += color.red();
            totalGreen += color.green();
            totalBlue += color.blue();
        }
    }

    // 计算各通道平均值
    int avgRed = totalRed / totalPixels;
    int avgGreen = totalGreen / totalPixels;
    int avgBlue = totalBlue / totalPixels;

    QColor avgColor(avgRed, avgGreen, avgBlue);
    qDebug() << "Average color: " << avgColor.name();
    return avgColor.name();  // 返回 "#RRGGBB" 格式字符串
}

// kmeans_plusplus：K-means++ 初始化算法
// 相比随机初始化，能更均匀地选取初始聚类中心，提高聚类质量
// 步骤：选第一个随机中心 -> 按距离概率分布依次选其余中心
QVector<QColor> ImageColor::kmeans_plusplus(const QImage& image, int k)
{
    QVector<QColor> centroids;

    if (image.width() <= 0) return centroids;

    // 第 1 步：随机选择第一个聚类中心
    int x = QRandomGenerator::global()->bounded(image.width());
    int y = QRandomGenerator::global()->bounded(image.height());
    centroids.append(image.pixelColor(x, y));

    // 第 2 步：按距离权重选择剩余中心
    for (int i = 1; i < k; ++i) {
        QVector<double> minDistances(image.width() * image.height(),
                                     std::numeric_limits<double>::max());
        double totalDist = 0.0;

        // 计算每个像素到最近中心的距离
        for (int y = 0; y < image.height(); ++y) {
            for (int x = 0; x < image.width(); ++x) {
                QColor pixel = image.pixelColor(x, y);
                for (int j = 0; j < centroids.size(); ++j) {
                    double d = colorDistance(pixel, centroids[j]);
                    minDistances[y * image.width() + x] = std::min(
                        minDistances[y * image.width() + x], d);
                }
                totalDist += minDistances[y * image.width() + x];
            }
        }

        // 按距离比例随机选择下一个中心（越远的像素被选中概率越大）
        double randVal = QRandomGenerator::global()->bounded(totalDist);
        double sum = 0.0;
        x = 0; y = 0;
        for (y = 0; y < image.height(); ++y) {
            for (x = 0; x < image.width(); ++x) {
                sum += minDistances[y * image.width() + x];
                if (sum >= randVal) break;
            }
            if (sum >= randVal) break;
        }
        centroids.append(image.pixelColor(x, y));
    }
    return centroids;
}

// getMainColors：使用 K-means 算法提取图片的主要颜色
// 输出按亮度排序的 QColor 数组
QVector<QColor> ImageColor::getMainColors(const QImage &image)
{
    qDebug() << "图片宽高" << "w: " << image.width() << " h: "<< image.height();

    // 使用 K-means++ 初始化 k 个聚类中心
    QVector<QColor> centroids(kmeans_plusplus(image, this->k));
    QVector<int> centroidsCnt(this->k);
    if(image.width() <= 0) return centroids;

    // 迭代更新聚类中心
    for (int iter = 0; iter < this->maxIterations; ++iter) {
        // 存储每个聚类中的像素
        QVector<QVector<QColor>> newCentroids(this->k);
        QVector<int> clusterSizes(this->k, 0);

        // 分配每个像素到最近的聚类中心
        for (int y = 0; y < image.height(); ++y) {
            for (int x = 0; x < image.width(); ++x) {
                QColor pixel = image.pixelColor(x, y);
                int closestCentroid = 0;
                double minDistance = m_minDistance;  // 距离阈值过滤
                for (int i = 1; i < this->k; ++i) {
                    double distance = colorDistance(pixel, centroids[i]);
                    if (distance < minDistance) {
                        minDistance = distance;
                        closestCentroid = i;
                    }
                }
                newCentroids[closestCentroid].append(pixel);
                clusterSizes[closestCentroid]++;
            }
        }

        // 更新聚类中心为簇内像素的均值颜色
        for (int i = 0; i < this->k; ++i) {
            if (clusterSizes[i] > 0) {
                int r = 0, g = 0, b = 0;
                for (const QColor &color : newCentroids[i]) {
                    r += color.red();
                    g += color.green();
                    b += color.blue();
                }
                r /= clusterSizes[i];
                g /= clusterSizes[i];
                b /= clusterSizes[i];
                centroids[i] = QColor(r, g, b);
            }
            centroidsCnt[i] += clusterSizes[i];
        }
    }

    // 按亮度（lightness）从小到大排序
    std::sort(centroids.begin(), centroids.end(), [&](QColor a, QColor b) {
        return a.lightnessF() < b.lightnessF();
    });

    return centroids;
}
