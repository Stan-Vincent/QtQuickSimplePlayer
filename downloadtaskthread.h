#ifndef DOWNLOADTASKTHREAD_H
#define DOWNLOADTASKTHREAD_H

#include <QObject>
#include <QThread>              // Qt 线程类
#include <mutex>                // C++ 互斥锁，保证线程安全
#include "downloadtask.h"       // 底层下载任务

// Downloadtaskthread：下载任务的线程包装类
// 将 DownloadTask 放入独立线程执行，防止网络 IO 阻塞 UI 线程
// 提供与 QML 绑定的属性接口
class Downloadtaskthread : public QObject {
    Q_OBJECT
    // QML 可绑定的属性
    Q_PROPERTY(QString fileName READ getFileName WRITE setFileName NOTIFY fileNameChanged FINAL)
    Q_PROPERTY(double progressValue READ getProgressValue NOTIFY progressValueChanged FINAL)
    Q_PROPERTY(int status READ status NOTIFY statusChanged FINAL)
    Q_PROPERTY(QString savePath READ savePath WRITE setSavePath NOTIFY savePathChanged FINAL)

public:
    Downloadtaskthread();
    Downloadtaskthread(const QString &url, const QString &savePath,const QString &fileName );
    ~Downloadtaskthread();

    void start();           // 启动下载线程
    void pause();           // 暂停下载
    void cancel();          // 取消下载

    // 设置音乐文件的元信息
    void setMusicInfo(const QString &source,const QString &name,
                      const QString &artist,const QString &album);

    // 属性访问器
    double getProgressValue() const;
    void setProgressValue(double newProgressValue);
    QString getFileName() const;
    void setFileName(const QString &newFileName);
    int status() const;
    void setStatus(int newStatus);
    QString savePath() const;
    void setSavePath(const QString &newSavePath);

signals:
    void downloadRelay(const QString &filename, const QString& savePath);
    void downloadError(const QString &error, const QString &filename);
    void nameChanged();
    void progressValueChanged(double progress);
    void fileNameChanged(const QString& fileName);
    void statusChanged(int status);
    void savePathChanged();
    void artistsChanged();
    void albumChanged();

private:
    DownloadTask *m_downloadTask = nullptr;  // 实际的下载任务对象
    std::mutex m_mutex;                      // 线程同步互斥锁
    QThread *m_thread = nullptr;             // 工作线程
    QString m_url = "";
    QString m_savePath = "";
    QString m_fileName = "";
    int m_status = 0;
    double m_progressValue = 0;
};

#endif // DOWNLOADTASKTHREAD_H
