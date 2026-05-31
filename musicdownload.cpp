#include "musicdownload.h"

// 构造函数：读取已保存的下载记录
MusicDownload::MusicDownload(QObject * parent) : QObject(parent)
{
    m_data = readFile(m_savePath);  // 从文件加载已下载列表
    connect(this, &MusicDownload::dataValueChanged,
            this, &MusicDownload::onDataValueChanged);  // 数据变化时自动保存
}

// 析构函数：清理所有下载任务对象
MusicDownload::~MusicDownload()
{
    for(const auto taskInfo : m_downloadInfos.values()) {
        if(taskInfo) {
            taskInfo->deleteLater();
        }
    }
    qDebug() << "已析构";
}

// startDownload：启动指定 ID 的下载任务
// 在下载完成时自动将歌曲信息添加到已下载列表并持久化
void MusicDownload::startDownload(const QString &taskId, const QJsonObject & obj)
{
    if(m_downloadInfos.find(taskId) == m_downloadInfos.end()) {
        qDebug() << "无此任务！";
        return;
    }

    // 连接下载成功信号：将歌曲信息保存到已下载列表
    connect(m_downloadInfos[taskId], &Downloadtaskthread::downloadRelay,
            this, [this, obj, taskId](const QString& fileName, const QString & savePath) {
        Q_UNUSED(fileName)
        // 检查是否已存在，避免重复添加
        if(this->loaclIndexOf(QString::number(obj["id"].toInteger())) >= 0) return;
        QJsonObject o(obj);
        o["url"] = savePath;     // 更新为本地文件路径
        this->m_data.insert(0, o);  // 插入到列表开头
        this->m_taskCount++;
        this->moveTask(taskId);     // 从下载队列移除
        emit dataValueChanged();    // 触发保存
    });
    m_downloadInfos[taskId]->start();  // 启动线程下载
}

// pauseDownload：暂停指定任务
void MusicDownload::pauseDownload(const QString& taskId)
{
    if(m_downloadInfos.find(taskId) == m_downloadInfos.end()) return;
    m_downloadInfos[taskId]->pause();
}

// cancelDownload：取消下载（等同于移除任务）
void MusicDownload::cancelDownload(const QString& taskId)
{
    moveTask(taskId);
}

// addTask：添加新的下载任务到队列
void MusicDownload::addTask(const QString &url, const QString &fileName,
                            const QString & taskId)
{
    std::lock_guard<std::mutex> locker(m_mutex);
    if(m_downloadInfos.find(taskId) != m_downloadInfos.end()) return;  // 已存在则忽略

    m_downloadInfos.insert(taskId,
        new Downloadtaskthread(url, m_downloadSavePath, fileName));
    setCount(m_downloadInfos.count());
    qDebug() << "已添加任务！" << "当前任务数: " << m_count;
}

// moveTask：从下载队列中移除指定任务
void MusicDownload::moveTask(const QString& taskId)
{
    std::lock_guard<std::mutex> locker(m_mutex);
    if(m_downloadInfos.find(taskId) == m_downloadInfos.end()) return;

    Downloadtaskthread *dt = m_downloadInfos.take(taskId);
    dt->deleteLater();              // 延迟删除任务对象
    setCount(m_downloadInfos.count());
}

// loaclIndexOf：在已下载列表中按歌曲 ID 查找索引
int MusicDownload::loaclIndexOf(const QString &findId)
{
    for(int i = 0; i < m_data.count(); i++) {
        QString id = QString::number(m_data.at(i).toObject()["id"].toInteger());
        if(id == findId) {
            return i;
        }
    }
    return -1;  // 未找到
}

// addLocalMusic：将本地音乐信息添加到已下载列表
// 支持传入数组（批量）或单个对象
void MusicDownload::addLocalMusic(const QJsonValue& obj)
{
    QJsonArray jsonArr = obj.toArray();
    if(!jsonArr.isEmpty()) {
        int len = jsonArr.count();
        bool isChanged = false;
        for(int i = 0; i < len; i++) {
            if(loaclIndexOf(obj.toString()) >= 0) continue;  // 跳过已存在的
            m_data.insert(0, jsonArr[len - i - 1]);
            isChanged = true;
        }
        if(isChanged) {
            writeFile(m_savePath, m_data);
            emit dataValueChanged();
        }
    } else {
        if(loaclIndexOf(obj.toString()) >= 0) return;
        m_data.insert(0, obj);
        writeFile(m_savePath, m_data);
        emit dataValueChanged();
    }
}

// writeFile：将 JSON 数组写入文件
void MusicDownload::writeFile(const QString &filePath, const QJsonArray &obj)
{
    QJsonDocument jsonDoc(obj);
    QFileInfo fileInfo(filePath);
    QDir dir = fileInfo.absoluteDir();
    if(!dir.exists()) {
        dir.mkpath(".");
    }
    QFile file(filePath);
    if(!file.open(QIODevice::WriteOnly)) {
        qDebug() << "写入失败";
        return;
    }
    file.write(jsonDoc.toJson());
    file.close();
    qDebug() << "文件保存地址: "<< fileInfo.absoluteFilePath();
}

// readFile：从文件读取 JSON 数组
QJsonArray MusicDownload::readFile(const QString &filePath)
{
    QJsonArray obj;
    QFile file(filePath);
    if(!file.open(QIODevice::ReadOnly)) {
        qDebug() << "文件打开失败";
        return obj;
    }
    QByteArray data(file.readAll());
    file.close();

    QJsonParseError error;
    QJsonDocument jsonDoc = QJsonDocument::fromJson(data, &error);
    if (error.error == QJsonParseError::NoError && jsonDoc.isObject()) {
        qDebug() << "C++ json转换数据失败!";
        return obj;
    } else {
        qDebug() << "C++ json转换数据成功!";
        return jsonDoc.array();
    }
}

// onDataValueChanged：数据变更时自动持久化到 JSON 文件
void MusicDownload::onDataValueChanged()
{
    QJsonDocument jsonDoc(m_data);
    QFileInfo fileInfo(m_savePath);
    QDir dir = fileInfo.absoluteDir();
    if(!dir.exists()) {
        dir.mkpath(".");
    }
    QFile file(m_savePath);
    if(!file.open(QIODevice::WriteOnly)) {
        qDebug() << "写入失败";
        return;
    }
    file.write(jsonDoc.toJson());
    file.close();
}

// ---- 属性 getter/setter ----

QJsonArray MusicDownload::data() const { return m_data; }
void MusicDownload::setData(const QJsonArray &newData)
{
    if (m_data == newData) return;
    m_data = newData;
    emit dataChanged();
}

int MusicDownload::getCount() const { return m_count; }
void MusicDownload::setCount(int newCount)
{
    if (m_count == newCount) return;
    m_count = newCount;
    emit countChanged();
}

QMap<QString,Downloadtaskthread*> MusicDownload::downloadInfos() const
{
    return m_downloadInfos;
}

void MusicDownload::setDownloadInfos(
    const QMap<QString,Downloadtaskthread*> &newDownloadInfos)
{
    if (m_downloadInfos == newDownloadInfos) return;
    m_downloadInfos = newDownloadInfos;
    emit downloadInfosChanged();
}

QString MusicDownload::downloadSavePath() const { return m_downloadSavePath; }
void MusicDownload::setDownloadSavePath(const QString &newDownloadSavePath)
{
    if (m_downloadSavePath == newDownloadSavePath) return;
    m_downloadSavePath = newDownloadSavePath;
    emit downloadSavePathChanged();
}
