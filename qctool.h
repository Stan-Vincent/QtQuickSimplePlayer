#ifndef QCTOOL_H
#define QCTOOL_H

#include <QObject>
#include <QJsonObject>
#include <QJsonDocument>
#include <QJSValue>
#include <QJsonArray>
#include <QFile>
#include <QDir>

// QCTool：通用工具类
// 提供文件读写功能，通过上下文属性暴露给 QML
// QML 中可直接调用 QCTool.writeFile() / QCTool.readFile()
class QCTool : public QObject
{
    Q_OBJECT
public:
    explicit QCTool();
    // 将 JSON 字符串写入指定文件路径
    Q_INVOKABLE void writeFile(const QString &filePath, const QString &jsonData);
    // 读取指定文件内容并返回字符串
    Q_INVOKABLE QString readFile(const QString &filePath);
};

#endif // QCTOOL_H
