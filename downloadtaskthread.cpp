#include "downloadtaskthread.h"

// 默认构造函数
Downloadtaskthread::Downloadtaskthread()
{
}

// 完整构造函数：创建下载任务并连接信号中转
Downloadtaskthread::Downloadtaskthread(const QString &url, const QString &savePath,
                                       const QString &fileName)
{
    m_url = url;
    m_fileName = fileName;
    // 创建实际的下载任务对象
    m_downloadTask = new DownloadTask(url, savePath, fileName);
    // 将 DownloadTask 的信号转发到本层的信号，方便 QML 统一监听
    connect(m_downloadTask, &DownloadTask::statusChanged,
            this, &Downloadtaskthread::setStatus);
    connect(m_downloadTask, &DownloadTask::progressValueChanged,
            this, &Downloadtaskthread::setProgressValue);
    connect(m_downloadTask, &DownloadTask::downloadRelay,
            this, &Downloadtaskthread::downloadRelay);
    connect(m_downloadTask, &DownloadTask::downloadError,
            this, &Downloadtaskthread::downloadError);
}

// 析构函数：安全清理线程和下载任务
Downloadtaskthread::~Downloadtaskthread()
{
    if(m_downloadTask) {
        // 如果任务正在下载，先暂停
        if(m_downloadTask->status() == DownloadTask::TaskStatus::Loading) {
            m_downloadTask->pauseDownload();
        }
        m_downloadTask->deleteLater();   // 延迟删除下载任务
    }
    if(m_thread) {
        if(m_thread->isRunning()) {
            m_thread->quit();            // 退出线程事件循环
            m_thread->wait();            // 等待线程结束
        }
        m_thread->deleteLater();
    }
}

// ---- 属性访问器 ----

int Downloadtaskthread::status() const
{
    return m_status;
}

void Downloadtaskthread::setStatus(int newStatus)
{
    if (m_status == newStatus)
        return;
    m_status = newStatus;
    emit statusChanged(m_status);
}

QString Downloadtaskthread::savePath() const
{
    return m_savePath;
}

void Downloadtaskthread::setSavePath(const QString &newSavePath)
{
    if (m_savePath == newSavePath)
        return;
    m_savePath = newSavePath;
    emit savePathChanged();
}

// start：在新线程中启动下载任务
// 将 DownloadTask 移动到工作线程，通过信号触发下载
void Downloadtaskthread::start()
{
    std::unique_lock<std::mutex> locker(m_mutex);

    if(m_thread == nullptr) {
        m_thread = new QThread();           // 创建工作线程
    }
    qDebug() << "启动" << m_thread->thread()
             << "启动线程: " << QThread::currentThread();

    if(m_thread != m_downloadTask->thread()) {
        // 将下载任务移动到工作线程
        m_downloadTask->moveToThread(m_thread);
        // 线程启动时自动调用 DownloadTask::startDownload
        connect(m_thread, &QThread::started,
                m_downloadTask, &DownloadTask::startDownload);
        // 下载完成后退出工作线程
        connect(m_downloadTask, &DownloadTask::downloadFinished,
                m_thread, [=]() {
            qDebug() << "已退出线程: "<< QThread::currentThread();
            m_thread->quit();
            m_thread->wait();
        });
    }
    m_thread->start();                      // 启动线程（触发 started 信号）
}

// pause：暂停下载（线程安全）
void Downloadtaskthread::pause()
{
    std::lock_guard<std::mutex> locker(m_mutex);
    if(m_thread->isRunning()) {
        m_downloadTask->pauseDownload();
    }
}

// 取消下载（基于线程暂停实现）
void Downloadtaskthread::cancel()
{
    // 实际项目中应调用 cancelDownload，这里与 pause 共用同一机制
    pause();
}

double Downloadtaskthread::getProgressValue() const
{
    return m_progressValue;
}

void Downloadtaskthread::setProgressValue(double newProgressValue)
{
    if (qFuzzyCompare(m_progressValue, newProgressValue))
        return;
    m_progressValue = newProgressValue;
    emit progressValueChanged(m_progressValue);
}

QString Downloadtaskthread::getFileName() const
{
    return m_fileName;
}

void Downloadtaskthread::setFileName(const QString &newFileName)
{
    if (m_fileName == newFileName)
        return;
    m_fileName = newFileName;
    emit fileNameChanged(m_fileName);
}

// setMusicInfo：预留的音乐元信息设置接口
void Downloadtaskthread::setMusicInfo(const QString &source,const QString &name,
                                      const QString &artist,const QString &album)
{
    Q_UNUSED(source)
    Q_UNUSED(name)
    Q_UNUSED(artist)
    Q_UNUSED(album)
    // 当前未实现具体逻辑
}
