#include "qctool.h"

// 默认构造函数
QCTool::QCTool()
{
}

// writeFile：将 JSON 数据写入文件
// 自动检测并创建目录，使用 QJsonDocument 格式化输出
void QCTool::writeFile(const QString &filePath, const QString &obj)
{
    QFileInfo fileInfo(filePath);
    QDir dir = fileInfo.absoluteDir();
    if(!dir.exists()) {
        dir.mkpath(".");                     // 创建目录（如果不存在）
    }
    QFile file(filePath);
    if(!file.open(QIODevice::WriteOnly)) {
        qDebug() << "写入失败";
        return;
    }

    QJsonParseError error;
    QJsonDocument jsonDoc = QJsonDocument::fromJson(obj.toUtf8(), &error);
    if (error.error == QJsonParseError::NoError) {
        file.write(jsonDoc.toJson());        // 写入格式化的 JSON
        file.close();
    }
}

// readFile：读取文件全部内容并返回 QString
QString QCTool::readFile(const QString &filePath)
{
    QString obj;
    QFile file(filePath);
    if(!file.open(QIODevice::ReadOnly)) {
        qDebug() << "文件打开失败";
        return obj;
    }
    QByteArray data(file.readAll());
    file.close();
    return QString(data);
}
