#include "downloadtask.h"

// 默认构造函数
DownloadTask::DownloadTask()
{
}

// 带父对象的构造函数
DownloadTask::DownloadTask(QObject * parent) : QObject(parent) {
}

// 完整构造函数：设置下载 URL、保存路径和文件名
DownloadTask::DownloadTask(const QString &url, const QString &savePath,const QString &fileName) :
    m_url(url), m_savePath(savePath), m_fileName(fileName)
{
}

// 析构函数：释放网络资源
DownloadTask::~DownloadTask() {
    if (m_reply) {
        m_reply->deleteLater();     // 推迟删除网络响应
    }
    if (m_manger) {
        m_manger->deleteLater();    // 推迟删除网络管理器
    }
    qDebug() << "已析构";
}

// startDownload：开始/恢复下载
// 支持断点续传：通过 HTTP Range 头部从已下载位置继续
void DownloadTask::startDownload()
{
    qDebug() << "运行线程: "<< QThread::currentThreadId();
    if(m_status == TaskStatus::Loading) return;  // 已在下载中则忽略

    // 延迟初始化网络管理器
    if(m_manger == nullptr) {
        m_manger = new QNetworkAccessManager(this);
    }

    setStatus(TaskStatus::Loading);  // 设置状态为下载中
    m_paused = false;

    // 构造 HTTP 请求，支持断点续传
    QNetworkRequest request;
    request.setUrl(QUrl(m_url));
    // Range 头部指定从已下载字节之后开始请求
    request.setRawHeader(QByteArray("Range"),
        QString("bytes=" + QString::number(m_bufferByte) + "-").toLocal8Bit());
    m_reply = m_manger->get(request);   // 发起 GET 请求
    qDebug() << "音乐"+ m_fileName + "开始下载";

    // 准备本地文件
    QString fullPath = m_savePath + "/" + m_fileName;
    QFileInfo fileInfo(fullPath);
    QDir dir = fileInfo.absoluteDir();
    if (!dir.exists()) {
        dir.mkpath(".");                // 如果目录不存在则创建
    }
    m_file.setFileName(fullPath);
    if (!m_file.open(QIODevice::WriteOnly | QIODevice::Append)) {
        m_reply->abort();               // 文件打开失败则终止请求
        return;
    }

    // 连接网络响应信号（使用 UniqueConnection 防止重复连接）
    connect(m_reply, &QNetworkReply::finished, this, &DownloadTask::onFinished,
            Qt::UniqueConnection);
    connect(m_reply, &QNetworkReply::readyRead, this, &DownloadTask::onDownloadReadyRead,
            Qt::UniqueConnection);
    connect(m_reply, &QNetworkReply::downloadProgress, this, &DownloadTask::onDownloadProgress,
            Qt::UniqueConnection);
}

// pauseDownload：暂停下载
void DownloadTask::pauseDownload()
{
    if(m_status != TaskStatus::Loading) return;
    m_paused = true;
    setStatus(TaskStatus::Paused);
    if(m_reply) {
        m_reply->abort();               // 中断网络请求
    }
    qDebug() << "暂停下载音乐：" << m_fileName
             << "已下载byte: " << m_progressByte + m_bufferByte;
}

// cancelDownload：取消下载并清理文件
void DownloadTask::cancelDownload()
{
    setStatus(TaskStatus::Cancel);
    if(m_reply) {
        m_reply->abort();
    }
    qDebug() << "取消下载音乐：" << m_fileName;
}

// onDownloadReadyRead：读取网络缓冲区数据并写入文件
void DownloadTask::onDownloadReadyRead()
{
    QByteArray data = m_reply->readAll();   // 读取缓冲区中所有数据
    m_progressByte += data.length();        // 累加本次下载字节数
    m_file.write(data);                     // 写入本地文件
}

// onDownloadProgress：更新下载进度百分比
void DownloadTask::onDownloadProgress(qint64 bytesReceived, qint64 bytesTotal)
{
    if (bytesTotal > 0) {
        // 总进度 = (本次接收的 + 之前缓存的) / 总计
        double progress = (double)(bytesReceived+m_bufferByte)
                        / (bytesTotal+m_bufferByte) * 100;
        setProgressValue(progress);
    }
}

// onFinished：下载完成后处理
void DownloadTask::onFinished()
{
    m_file.close();  // 关闭文件

    // 无错误处理：下载成功，添加文件后缀并重命名
    auto noError_func = [&]() {
        qDebug() << "获取数据文件大小："
                 << m_reply->header(QNetworkRequest::ContentLengthHeader).toInt()
                 + m_bufferByte;

        setStatus(TaskStatus::Ready);
        // 从 URL 中提取文件后缀名
        QString suffix = m_url.sliced(m_url.lastIndexOf('.', -1));
        QFileInfo fileInfo(m_file);
        QString newFileName = fileInfo.absoluteFilePath() + suffix;
        if(QFile::exists(m_file.fileName())) {
            if(m_file.rename(newFileName)) {        // 重命名添加后缀
                qDebug() << "音乐: "+ m_fileName + "下载完成" + m_file.fileName();
                emit downloadRelay(m_fileName, "file:///" + m_file.fileName());
            } else {
                setStatus(TaskStatus::Error);
                m_file.remove();                    // 写入失败则删除文件
                qDebug() << "音乐: " + m_fileName + "写入失败";
                emit downloadError("写入失败",m_fileName);
            }
        }
    };
    // 错误处理：记录已下载字节数以备续传
    auto defaultError_func = [&]() {
        m_bufferByte += m_progressByte;             // 保存已下载字节
        setStatus(TaskStatus::Error);
        qDebug() << "音乐: " << m_fileName + "下载失败" << m_reply->errorString();
        emit downloadError(m_reply->errorString(), m_fileName);
    };
    // 取消/暂停处理
    auto canceledError_func = [&]() {
        if(m_status == TaskStatus::Paused) {
            m_bufferByte += m_progressByte;         // 暂停时保存进度
        }
        if(m_status == TaskStatus::Cancel) {
            m_progressByte = 0;                     // 取消时清零
            m_bufferByte = 0;
            m_file.remove();                        // 删除未完成的文件
        }
    };

    // 根据错误类型分发处理
    switch(m_reply->error()) {
        case QNetworkReply::NoError:
            noError_func();
            break;
        case QNetworkReply::OperationCanceledError:
            canceledError_func();                   // 用户主动取消或暂停
            break;
        default:
            defaultError_func();                    // 其他网络错误
            break;
    }

    m_progressByte = 0;                             // 重置本次连接的字节计数
    m_reply->deleteLater();                         // 清理网络响应
    m_reply = nullptr;

    emit downloadFinished();                        // 发送下载完成信号
}

// ---- 属性 getter/setter ----

double DownloadTask::progressValue() const
{
    return m_progressValue;
}

void DownloadTask::setProgressValue(double newProgressValue)
{
    if (qFuzzyCompare(m_progressValue, newProgressValue))
        return;
    m_progressValue = newProgressValue;
    emit progressValueChanged(m_progressValue);
}

DownloadTask::TaskStatus DownloadTask::status() const
{
    return m_status;
}

void DownloadTask::setStatus(TaskStatus newStatus)
{
    if (m_status == newStatus)
        return;
    m_status = newStatus;
    emit statusChanged(m_status);
}

QString DownloadTask::url() const
{
    return m_url;
}

void DownloadTask::setUrl(const QString &newUrl)
{
    if (m_url == newUrl)
        return;
    m_url = newUrl;
    emit urlChanged(m_url);
}

QString DownloadTask::fileName() const
{
    return m_fileName;
}

void DownloadTask::setFileName(const QString &newfileName)
{
    if (m_fileName == newfileName)
        return;
    m_fileName = newfileName;
    emit fileNameChanged(m_fileName);
}

QString DownloadTask::savePath() const
{
    return m_savePath;
}

void DownloadTask::setSavePath(const QString &newSavePath)
{
    if (m_savePath == newSavePath)
        return;
    m_savePath = newSavePath;
    emit savePathChanged(m_savePath);
}
