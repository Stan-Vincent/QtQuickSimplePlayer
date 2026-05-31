// 引入必要的 Qt 头文件
#include <QGuiApplication>       // GUI 应用程序类
#include <QQmlApplicationEngine> // QML 应用引擎
#include <QQmlContext>           // QML 上下文，用于注册 C++ 对象到 QML
#include "framelesswindow.h"     // 无边框窗口
#include "imagecolor.h"          // 图片颜色提取
#include "downloadtask.h"        // 下载任务
#include "musicdownload.h"       // 音乐下载管理
#include "desktoplyric.h"        // 桌面歌词
#include "qctool.h"              // 通用工具

int main(int argc, char *argv[])
{
    // 创建 Qt GUI 应用程序实例
    QGuiApplication app(argc, argv);

    // 创建 QML 应用引擎，负责加载和运行 QML 文件
    QQmlApplicationEngine engine;
    // 主 QML 文件的 URL，通过 Qt 资源系统 (qrc) 访问
    const QUrl url(u"qrc:/musicPlayerDemo/main.qml"_qs);

    // 将 C++ 类注册到 QML 类型系统，使 QML 中可以直接使用这些组件
    qmlRegisterType<FramelessWindow>("qc.window",1,0,"FramelessWindow"); // 无边框窗口
    qmlRegisterType<ImageColor>("qc.window",1,0,"ImageColor");           // 图片颜色分析
    qmlRegisterType<MusicDownload>("qc.window",1,0,"MusicDownload");     // 下载管理器
    qmlRegisterType<DownloadTask>("qc.window",1,0,"DownloadTask");       // 单个下载任务
    qmlRegisterType<DesktopLyric>("qc.window",1,0,"DesktopLyric");       // 桌面歌词窗口

    QCTool qcTool;                // 创建通用工具实例
    // 将 QCTool 对象注册为 QML 上下文属性，QML 中可直接通过 QCTool 访问
    engine.rootContext()->setContextProperty("QCTool", &qcTool);

    // 设置应用程序的组织名称（用于 QSettings 等）
    QCoreApplication::setOrganizationName("appEarlyAutumn.org");

    // 连接引擎的 objectCreated 信号，当主 QML 加载失败时退出应用
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
        &app, [url](QObject *obj, const QUrl &objUrl) {
            if (!obj && url == objUrl)  // 如果对象创建失败且 URL 匹配
                QCoreApplication::exit(-1); // 返回错误码退出
        }, Qt::QueuedConnection);       // 使用队列连接确保线程安全
    engine.load(url);                   // 加载主 QML 文件

    return app.exec();                  // 进入事件循环
}
