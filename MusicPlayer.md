# MusicPlayer 项目文档

## 一、源代码文件职责说明

### 1. C++ 源文件

#### `main.cpp`
- **作用**：应用程序入口，初始化 Qt GUI 应用和 QML 引擎
- 注册 C++ 类型到 QML 系统（FramelessWindow、ImageColor、MusicDownload、DownloadTask、DesktopLyric）
- 设置 QCTool 作为上下文属性暴露给 QML
- 加载主 QML 文件 `main.qml`

#### `framelesswindow.h / framelesswindow.cpp`
- **作用**：自定义无边框窗口组件
- 支持 8 个方向（四角 + 四边）的鼠标拖拽缩放
- 自动切换光标样式（缩放指示）
- 保持最小尺寸约束

#### `desktoplyric.h / desktoplyric.cpp`
- **作用**：桌面歌词悬浮窗口
- 创建透明、置顶的无边框窗口
- 通过位图遮罩（QBitmap）实现局部显示区域
- 支持鼠标拖拽移动

#### `imagecolor.h / imagecolor.cpp`
- **作用**：图片颜色分析工具
- 计算图片的平均颜色
- 使用 K-means++ 算法提取图片的 5 种主要颜色
- 按亮度排序输出

#### `downloadtask.h / downloadtask.cpp`
- **作用**：单个 HTTP 下载任务
- 支持开始、暂停、取消操作
- 支持断点续传（HTTP Range 头部）
- 实时进度回调
- 下载完成后自动重命名添加文件后缀

#### `downloadtaskthread.h / downloadtaskthread.cpp`
- **作用**：下载任务的线程包装器
- 将 DownloadTask 移入独立 QThread 中执行
- 通过信号桥接线程与 UI 层的通信

#### `musicdownload.h / musicdownload.cpp`
- **作用**：音乐下载管理器
- 管理多个并发的下载任务队列
- 维护已下载列表的持久化（JSON 文件）
- 提供 QML 可调用的接口

#### `qctool.h / qctool.cpp`
- **作用**：通用 JSON 文件读写工具
- 作为上下文属性暴露给 QML 直接调用

### 2. QML 源文件

#### 主界面

| 文件 | 作用 |
|------|------|
| `main.qml` | 应用主入口，组装标题栏+左侧栏+右侧内容+底部栏，管理歌词页面切换动画 |
| `QCMusicPlayer.qml` | 核心音乐播放器逻辑，封装 MediaPlayer，管理播放模式、上下曲、进度等 |
| `MusicResource.qml` | 网络 API 封装，通过 XMLHttpRequest 访问本地网易云 API 服务 |

#### 界面布局组件

| 文件 | 作用 |
|------|------|
| `QCTitleBar.qml` | 顶部标题栏，包含窗口控制按钮和下拉菜单 |
| `QCTitleBarSearchBox.qml` | 标题栏上的搜索框组件 |
| `QCLeftBar.qml` | 左侧导航栏，显示功能按钮和我的歌单列表 |
| `QCRightContent.qml` | 右侧内容区容器，根据导航切换显示不同页面 |
| `QCBottomBar.qml` | 底部播放控制栏，包含播放/暂停、上下曲、进度条、音量、播放模式等 |

#### 页面（Page）

| 文件 | 作用 |
|------|------|
| `pageQml/PageFindMusic.qml` | 发现音乐页面，展示推荐内容 |
| `pageQml/PageMusic.qml` | 当前播放音乐的详情页面 |
| `pageQml/PageMusicPlayList.qml` | 歌单广场，展示热门/精品歌单 |
| `pageQml/PageMusicLyricDetail.qml` | 歌词全屏展示页面 |
| `pageQml/PageMusicSearchDetail.qml` | 搜索结果页面 |
| `pageQml/PageArtistsDetail.qml` | 歌手详情页面 |
| `pageQml/PageLocalFolderDetail.qml` | 本地文件夹浏览页面 |
| `pageQml/PageHistoryRecordDetail.qml` | 最近播放记录页面 |
| `pageQml/PageLocalDownloadDetail.qml` | 本地下载管理页面 |
| `pageQml/PageMusicAlbumDetail.qml` | 专辑详情页面 |
| `pageQml/PageMusicPlayListDetail.qml` | 歌单详情页面 |
| `pageQml/PageMusicFavoriteDetail.qml` | 我喜欢的音乐页面 |
| `pageQml/PageMyMusicPlayListDetail.qml` | 我的歌单详情页面 |
| `pageQml/PageEditMyPlayListDetail.qml` | 编辑歌单页面 |

#### 公共组件 (qcComponent)

| 文件 | 作用 |
|------|------|
| `qcComponent/QCImage.qml` | 支持加载状态和特效的图片组件 |
| `qcComponent/RoundImage.qml` | 圆形图片裁剪组件 |
| `qcComponent/QCDesktopLyric.qml` | 桌面歌词浮窗的 QML 实现 |
| `qcComponent/QCPlayListLable.qml` | 播放列表标签 |
| `qcComponent/QCScrollBar.qml` | 自定义滚动条 |
| `qcComponent/QCSwitchPageBar.qml` | 页面切换工具栏 |
| `qcComponent/QCThisPlayListLabel.qml` | 当前播放列表浮窗 |
| `qcComponent/QCToolTipButton.qml` | 带提示的按钮 |
| `qcComponent/QCVolumeBtn.qml` | 音量调节按钮 |
| `qcComponent/QCMiniPage.qml` | 迷你页面容器 |
| `qcComponent/QCThemeConfigLabel.qml` | 主题配置入口标签 |
| `qcComponent/QCCreatePlayListPopup.qml` | 创建歌单弹窗 |
| `qcComponent/QCSelectAddPlayListPopup.qml` | 选择添加到歌单弹窗 |
| `qcComponent/menu/QCMenu.qml` | 右键菜单组件 |
| `qcComponent/menu/QCMenuItem.qml` | 菜单项组件 |
| `qcComponent/themeConfig/RightMenu.qml` | 主题配置右键菜单 |
| `qcComponent/themeConfig/AddThemePopup.qml` | 添加主题弹窗 |
| `qcComponent/themeConfig/SettingThemePopup.qml` | 主题设置主界面 |

#### 主题系统

| 文件 | 作用 |
|------|------|
| `theme/QCTheme.qml` | 主题对象封装，定义颜色属性 |
| `theme/QCThemeManager.qml` | 主题管理器，切换/保存/加载主题配置 |

#### 单例组件

| 文件 | 作用 |
|------|------|
| `singletonComponent/FavoriteManager.qml` | 收藏管理，存储/读取我喜欢的音乐列表 |
| `singletonComponent/HistoryRecordManager.qml` | 历史记录管理，存储/读取播放历史 |
| `singletonComponent/MyPlayListManager.qml` | 我的歌单管理 |

---

## 二、项目架构描述

### 1. 整体架构

```
┌─────────────────────────────────────────────────────────────┐
│                     main.qml (FramelessWindow)              │
│  ┌───────────────────────────────────────────────────────┐  │
│  │  QCTitleBar (标题栏)                                    │  │
│  ├──────────┬────────────────────────────────────────────┤  │
│  │          │  QCRightContent (内容区)                    │  │
│  │ QCLeftBar│  ┌────────────────────────────────────┐    │  │
│  │ (导航栏)  │  │ PageFindMusic                      │    │  │
│  │          │  │ PageMusicPlayList                   │    │  │
│  │          │  │ PageArtistsDetail  ...              │    │  │
│  │          │  └────────────────────────────────────┘    │  │
│  ├──────────┴────────────────────────────────────────────┤  │
│  │  QCBottomBar (底部播放控制栏)                          │  │
│  └───────────────────────────────────────────────────────┘  │
│                                                             │
│  PageMusicLyricDetail (歌词全屏页面, Loader 动态加载)      │
│                                                             │
│  QCThisPlayListLabel (当前播放列表浮窗)                    │
└─────────────────────────────────────────────────────────────┘
```

### 2. 模块划分

#### 2.1 UI 层（QML）
- **主容器**：main.qml — 无边框窗口，组合所有子组件
- **布局组件**：标题栏、导航栏、内容区、底部栏
- **页面组件**：14 个功能页面，通过导航栏动态切换
- **公共组件**：图片、滚动条、菜单、弹窗、主题配置等可复用组件
- **主题系统**：集中管理颜色配置，支持多主题切换

#### 2.2 业务逻辑层（QML + C++）
- **音乐播放**：QCMusicPlayer.qml — MediaPlayer 封装，播放模式管理
- **网络请求**：MusicResource.qml — 通过 XMLHttpRequest 调用本地网易云 API
- **下载管理**：MusicDownload (C++) — 多任务并发下载，断点续传
- **歌词解析**：MusicResource.qml — LRC 歌词解析，支持双语

#### 2.3 系统工具层（C++）
- **无边框窗口**：FramelessWindow — 窗口缩放拖拽
- **桌面歌词**：DesktopLyric — 透明遮罩窗口
- **图片分析**：ImageColor — K-means 颜色聚类
- **网络下载**：DownloadTask / Downloadtaskthread — 多线程下载
- **通用工具**：QCTool — JSON 文件读写

### 3. 数据流向

```
┌──────────┐    HTTP请求    ┌───────────────┐
│ 网易云API │ ←──────────→  │ MusicResource │
│ localhost │    JSON响应    │   (QML XHR)   │
│  :3000    │               └───────┬───────┘
└──────────┘                       │ 歌词/URL/歌单数据
                                   ▼
┌──────────┐               ┌───────────────┐
│ QCTool    │  JSON读写     │ QCMusicPlayer │
│ (C++ 文件)│ ←────────── │  (播放器核心)  │
└──────────┘               └───┬───┬───┬───┘
                               │   │   │
              ┌────────────────┘   │   └────────────────┐
              ▼                    ▼                    ▼
       ┌────────────┐     ┌──────────────┐     ┌──────────────┐
       │ QCBottomBar │     │ 各Page页面   │     │ DesktopLyric  │
       │ (播放控制)  │     │ (展示歌单)   │     │ (桌面歌词)    │
       └────────────┘     └──────────────┘     └──────────────┘

       ┌──────────────┐
       │ MusicDownload │  →  Downloadtaskthread  →  DownloadTask
       │ (下载管理器)  │       (线程包装)           (HTTP下载)
       └──────────────┘
```

### 4. 主要执行流程

#### 4.1 启动流程
```
main.cpp 启动
  → QQmlApplicationEngine 加载 main.qml
  → FramelessWindow 创建
    → 创建 MusicResource (网络API)
    → 创建 QCMusicPlayer (播放器)
    → 创建 MusicDownload (下载管理器)
    → 组装 UI: TitleBar + LeftBar + RightContent + BottomBar
    → Component.onCompleted → 恢复上次操作信息
```

#### 4.2 播放音乐流程
```
用户点击歌曲
  → QCMusicPlayer.playMusic(id, info)
    → MusicResource.getMusicUrl() HTTP请求网易云API获取播放地址
    → 设置 MediaPlayer.source 为播放地址
    → MediaPlayer.play()
    → MusicResource.getMusicLyric() 获取歌词
    → 解析 LRC 歌词 → 存入 thisMusicLyric ListModel
    → HistoryRecordManager.add(info) 记录历史
```

#### 4.3 下载音乐流程
```
用户点击下载
  → MusicDownload.addTask(url, fileName, taskId)
    → 创建 Downloadtaskthread (线程包装)
  → MusicDownload.startDownload(taskId, musicInfo)
    → Downloadtaskthread.start()
      → 移动到 QThread
      → DownloadTask.startDownload() 发起 HTTP GET
      → 支持 Range 断点续传
  → 下载完成 → 重命名添加后缀
    → 从下载队列移除 (moveTask)
    → 添加到已下载列表 (m_data)
    → 持久化到 userInfo/downloadInfo.json
```

#### 4.4 主题切换流程
```
用户在主题弹窗中选择主题
  → ThemeManager.switchTheme(name, type)
    → 更新 ThemeManager.config
    → 所有绑定的颜色属性自动更新 UI
  → 保存配置到 system/operatingInfo.json
  → 下次启动时自动恢复
```

#### 4.5 歌词显示流程
```
播放歌曲时触发 onThisPlayMusicInfoChanged
  → MusicResource.getMusicLyric({id, callback})
    → HTTP GET localhost:3000/lyric?id=xxx
    → 解析 LRC 时间轴 + 翻译歌词
    → callback 返回 [{tim, lyric, tlrc}, ...]
  → 存入 QCMusicPlayer.thisMusicLyric (ListModel)
  → 歌词页面/底部栏通过 ListView 绑定显示
  → MediaPlayer.position 变化驱动歌词滚动
```

### 5. 技术规范

- **语言**：C++17 + QML (Qt 6.x)
- **构建系统**：CMake
- **音频**：Qt Multimedia (MediaPlayer + AudioOutput)
- **网络**：QML XMLHttpRequest (API 调用) + C++ QNetworkAccessManager (下载)
- **持久化**：JSON 文件存储（用户配置、下载记录、收藏、历史）
- **API 依赖**：本地运行的网易云 API 服务 (Node.js, port 3000)
- **UI 特点**：无边框窗口、全 QML 自定义皮肤、多主题支持
- **并发**：QThread 处理下载任务，互斥锁保证数据安全
