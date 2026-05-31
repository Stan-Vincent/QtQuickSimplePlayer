#ifndef DOWNLOADTASK_H
#define DOWNLOADTASK_H

#include <QNetworkAccessManager>  // 网络访问管理器，处理 HTTP 请求
#include <QNetworkReply>          // 网络请求的响应
#include <QObject>
#include <QDebug>
#include <QFile>                  // 文件操作
#include <QDir>                   // 目录操作
#include <QFileInfo>              // 文件信息
#include <QThread>                // 线程支持

// DownloadTask：单个文件下载任务类
// 管理一个 HTTP 下载任务的完整生命周期：开始、暂停、取消、进度追踪
class DownloadTask  : public QObject {
    Q_OBJECT
    // Q_PROPERTY 声明，供 QML 绑定使用
    Q_PROPERTY(TaskStatus status READ status WRITE setStatus NOTIFY statusChanged FINAL)
    Q_PROPERTY(QString url READ url WRITE setUrl NOTIFY urlChanged FINAL)
    Q_PROPERTY(QString fileName READ fileName WRITE setFileName NOTIFY fileNameChanged FINAL)
    Q_PROPERTY(QString savePath READ savePath WRITE setSavePath NOTIFY savePathChanged FINAL)
    Q_PROPERTY(double progressValue READ progressValue NOTIFY progressValueChanged FINAL)

public:
    // 任务状态枚举
    enum TaskStatus {
        Normal = 0,  // 初始状态
        Loading,     // 下载中
        Paused,      // 已暂停
        Cancel,      // 已取消
        Ready,       // 下载完成
        Error        // 下载出错
    };
    Q_ENUM(TaskStatus);

    explicit DownloadTask();
    explicit DownloadTask(QObject *parent);
    DownloadTask(const QString &url,const QString &savePath,const QString &fileName);
    ~DownloadTask();

    Q_INVOKABLE void startDownload();   // 开始下载（QML 可调用）
    Q_INVOKABLE void pauseDownload();   // 暂停下载
    Q_INVOKABLE void cancelDownload();  // 取消下载

    // 属性访问器
    TaskStatus status() const;
    void setStatus(TaskStatus newStatus);
    QString url() const;
    void setUrl(const QString &newUrl);
    QString fileName() const;
    void setFileName(const QString &newfileName);
    QString savePath() const;
    void setSavePath(const QString &newSavePath);
    double progressValue() const;
    void setProgressValue(double newProgressValue);

signals:
    void downloadRelay(const QString &filename, const QString& savePath);  // 下载成功，传递文件信息
    void downloadFinished();            // 下载完成（无论成功或失败）
    void downloadError(const QString &error, const QString &filename);     // 下载错误
    void statusChanged(int);
    void urlChanged(QString);
    void fileNameChanged(QString);
    void savePathChanged(QString);
    void progressValueChanged(double);

public slots:
    void onDownloadReadyRead();         // 收到可读数据时回调
    void onDownloadProgress(qint64 bytesReceived, qint64 bytesTotal);  // 下载进度更新
    void onFinished();                  // 下载完成时回调

private:
    QNetworkAccessManager *m_manger = nullptr;  // 网络管理器
    QNetworkReply *m_reply = nullptr;           // 网络响应
    QFile m_file;                               // 本地文件
    QString m_url = "";                         // 下载 URL
    QString m_fileName = "";                    // 文件名
    QString m_savePath = "";                    // 保存路径
    double m_progressValue = 0;                 // 下载进度百分比
    TaskStatus m_status = TaskStatus::Normal;   // 当前状态
    int m_progressByte = 0;                     // 本次连接的已下载字节数
    int m_bufferByte = 0;                       // 暂停前已下载的字节数（断点续传用）
    bool m_paused = true;                       // 是否暂停
};

#endif // DOWNLOADTASK_H
