#ifndef MUSICDOWNLOAD_H
#define MUSICDOWNLOAD_H

#include <QObject>
#include <QJsonObject>
#include <QJsonArray>
#include <QJsonDocument>
#include <QCoreApplication>
#include <QMap>
#include <QThread>
#include <QDebug>
#include <mutex>
#include "downloadtaskthread.h"

// MusicDownload：音乐下载管理器
// 管理多个并发的下载任务，维护下载队列和已下载列表
// 提供从 QML 调用的接口来添加、开始、暂停、取消下载任务
class MusicDownload  : public QObject
{
    Q_OBJECT
    // QML 绑定属性
    Q_PROPERTY(int count READ getCount NOTIFY countChanged FINAL)
    Q_PROPERTY(QMap<QString,Downloadtaskthread*> downloadInfos
               READ downloadInfos WRITE setDownloadInfos
               NOTIFY downloadInfosChanged FINAL)
    Q_PROPERTY(QString downloadSavePath READ downloadSavePath
               WRITE setDownloadSavePath NOTIFY downloadSavePathChanged FINAL)
    Q_PROPERTY(QJsonArray data READ data NOTIFY dataChanged FINAL)
public:
    explicit MusicDownload(QObject * parent = nullptr);
    ~MusicDownload();

    Q_INVOKABLE void startDownload(const QString& taskId, const QJsonObject & obj);  // 开始任务
    Q_INVOKABLE void pauseDownload(const QString& taskId);      // 暂停任务
    Q_INVOKABLE void cancelDownload(const QString& taskId);     // 取消任务
    Q_INVOKABLE void addTask(const QString &url,const QString &fileName,
                             const QString & taskId);           // 添加下载任务
    Q_INVOKABLE void moveTask(const QString& taskId);           // 移除任务

    Q_INVOKABLE int loaclIndexOf(const QString & id);           // 查找本地列表中是否已存在
    Q_INVOKABLE void addLocalMusic(const QJsonValue& obj);      // 添加本地音乐到列表

    // 属性访问器
    int getCount() const;
    void setCount(int newCount);
    QMap<QString,Downloadtaskthread*> downloadInfos() const;
    void setDownloadInfos(const QMap<QString,Downloadtaskthread*> &newDownloadInfos);
    QString downloadSavePath() const;
    void setDownloadSavePath(const QString &newDownloadSavePath);
    QJsonArray data() const;
    void setData(const QJsonArray &newData);

signals:
    void dataValueChanged();
    void countChanged();
    void downloadInfosChanged();
    void downloadSavePathChanged();
    void dataChanged();

private slots:
    void onDataValueChanged();   // 数据变更时保存到文件

private:
    void writeFile(const QString &filePath, const QJsonArray &jsonData);  // 写入 JSON 文件
    QJsonArray readFile(const QString &filePath);  // 读取 JSON 文件

    QMap<QString,Downloadtaskthread*> m_downloadInfos;  // 下载中/等待中的任务映射表
    QJsonArray m_data;          // 已下载完成的数据
    std::mutex m_mutex;         // 线程安全互斥锁
    QString m_downloadSavePath = "Download/";       // 下载文件保存目录
    QString m_savePath = "userInfo/downloadInfo.json";  // 下载记录持久化文件
    int m_count = 0;            // 当前任务数
    int m_taskCount = 0;        // 已完成任务计数
};

#endif // MUSICDOWNLOAD_H
