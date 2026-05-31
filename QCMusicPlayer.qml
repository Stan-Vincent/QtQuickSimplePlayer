import QtQuick
import QtMultimedia
import "./singletonComponent"

// ============================================================
// 核心音乐播放器
// 封装 MediaPlayer 并提供播放/暂停/上下曲/播放模式切换等控制
// ============================================================
Item {
    id: musicPlayer

    // -------------------- 播放模式枚举 --------------------
    enum PlayerMode {
        ONELOOPPLAY = 0,    // 单曲循环
        LOOPPLAY,           // 列表循环
        RANDOMPLAY,         // 随机播放
        PLAYLISTPLAY        // 顺序播放
    }

    // -------------------- 公开属性 --------------------

    /** 随机播放时当前随机索引 */
    property int randomCurrent: -1

    /** 当前正在播放的歌曲在播放列表中的索引 */
    property int thisPlayingCurrent: -1

    /** 当前播放列表（歌曲信息数组） */
    property var thisPlayListInfo: []

    /** 随机播放时打乱后的索引数组 */
    property var randomPlayListIndex: []

    /** 当前正在播放的歌曲信息 */
    property var thisPlayMusicInfo: {
        "id": "",
        "name": "",
        "artists": [{ "id": "", "name": "" }],
        "album": { "id": "", "name": "" },
        "coverImg": "",
        "url": "",
        "allTime": "00:00"
    }

    /** 当前歌曲的歌词（ListModel，供界面绑定） */
    property ListModel thisMusicLyric: ListModel {}

    /** 播放源 URL（直接绑定到 MediaPlayer.source） */
    property string source: musicPlayer.thisPlayMusicInfo.url

    /** 媒体时长（毫秒），透传自 MediaPlayer.duration */
    property alias duration: mediaPlayer.duration

    /** 当前播放位置（毫秒），透传自 MediaPlayer.position */
    property alias position: mediaPlayer.position

    /** 播放状态，透传自 MediaPlayer.playbackState */
    property alias playbackState: mediaPlayer.playbackState

    /** 缓冲进度（0 ~ 1），透传自 MediaPlayer.bufferProgress */
    property alias bufferProgress: mediaPlayer.bufferProgress

    /** 播放模式总数（4 种模式循环切换） */
    property int playModelength: 4

    /** 当前播放模式，默认列表循环 */
    property int playMode: QCMusicPlayer.PlayerMode.LOOPPLAY

    /** 音量（0 ~ 1），默认 0.7 */
    property double volume: .7

    /** 记录上一次的音量，用于暂停恢复 */
    property double lastVolume: volume

    /** 是否处于暂停状态 */
    property bool isPaused: true

    // ============================================================
    // 属性变化响应
    // ============================================================

    /** 当前音乐信息变化时 → 自动请求歌词 */
    onThisPlayMusicInfoChanged: {
        console.log("当前播放音乐信息:" + thisPlayingCurrent + "  " + JSON.stringify(thisPlayMusicInfo))
        // 本地文件不获取歌词
        if ("file" === thisPlayMusicInfo.url.slice(0, 4) || thisPlayMusicInfo.id === "") {
            console.log("本地音乐：无歌词")
            return
        }
        thisMusicLyric.clear()
        var lyricCallBack = res => {
            if (!res.data) return
            thisMusicLyric.append(res.data)
        }
        p_musicRes.getMusicLyric({ id: thisPlayMusicInfo.id, callBack: lyricCallBack })
    }

    /** 播放列表变化时 → 重新生成随机播放索引 */
    onThisPlayListInfoChanged: {
        var i = 0, j = 0
        var t = null
        randomPlayListIndex = Array.from({ length: thisPlayListInfo.length - 0 }, (_, index) => index + 0)
        // Fisher-Yates 洗牌算法打乱索引
        for (let i = randomPlayListIndex.length - 1; i > 0; i--) {
            const j = Math.floor(Math.random() * (i + 1));
            [randomPlayListIndex[i], randomPlayListIndex[j]] = [randomPlayListIndex[j], randomPlayListIndex[i]];
        }
        console.log(JSON.stringify(randomPlayListIndex))
    }

    /** 组件初始化 → 如果已有播放列表，尝试获取第一首歌的 URL */
    Component.onCompleted: {
        if (thisPlayMusicInfo.url || thisPlayListInfo.length <= 0) return
        let musicUrlCallBack = res => {
            if (res.data.url === "") {
                console.log("音乐URL获取失败！！")
                return
            }
            let t = JSON.parse(JSON.stringify(thisPlayMusicInfo))
            t.url = res.data.url
            thisPlayMusicInfo = t
            console.log("当前歌曲总数: " + thisPlayListInfo.length)
        }
        p_musicRes.getMusicUrl({ id: thisPlayMusicInfo.id, callBack: musicUrlCallBack })
    }

    /** 暂停/播放切换 → 配合缓升缓降动画控制音量与 MediaPlayer 状态 */
    onIsPausedChanged: {
        if (isPaused) {
            delayVolumeAni.to = 0.1
        } else {
            mediaPlayer.play()
            delayVolumeAni.to = lastVolume
        }
        lastVolume = volume
        delayVolumeAni.restart()
    }

    // ---------- 音量缓升缓降动画 ----------
    NumberAnimation {
        id: delayVolumeAni
        target: musicPlayer
        property: "volume"
        duration: 300
        easing.type: Easing.Linear

        /** 动画停止后的状态检查 */
        onStopped: {
            if (isPaused) {
                // 暂停逻辑：先降低音量再暂停，最后恢复音量
                mediaPlayer.pause()
                volume = lastVolume
            }
            // 检查是否播放成功
            if (mediaPlayer.playbackState === MediaPlayer.PlayingState) {
                musicPlayer.isPaused = false
            } else {
                // 如果播放失败则重新获取一次音乐 URL
                if (musicPlayer.isPaused === false) {
                    musicPlayer.playMusic(thisPlayMusicInfo.id, thisPlayMusicInfo)
                }
                musicPlayer.isPaused = true
            }
        }
    }

    // ============================================================
    // 底层媒体播放器
    // ============================================================
    MediaPlayer {
        id: mediaPlayer
        source: musicPlayer.source
        audioOutput: AudioOutput {
            volume: musicPlayer.volume
        }

        /** 播放状态变化时同步 isPaused 标记，并在歌曲结束时自动切歌 */
        onPlaybackStateChanged: {
            if (playbackState === MediaPlayer.StoppedState || playbackState === MediaPlayer.PausedState) {
                musicPlayer.isPaused = true
            }
            if (playbackState === MediaPlayer.StoppedState && position === duration) {
                autoNextPlay()
            }
        }

        onErrorChanged: {
            // 错误处理预留
        }
    }

    // ============================================================
    // 播放控制函数
    // ============================================================

    /**
     * 播放指定音乐并设置当前音乐信息
     * @param id   - 歌曲 ID
     * @param info - 歌曲信息对象
     */
    function playMusic(id, info) {
        let musicUrlCallBack = res => {
            if (res.data.url === "") {
                console.log("音乐URL获取失败！！")
                return
            }
            let t = JSON.parse(JSON.stringify(info))
            t.url = res.data.url
            thisPlayMusicInfo = t
            console.log("当前歌曲总数: " + thisPlayListInfo.length)
            musicPlayer.isPaused = false
        }

        // 本地文件直接播放，否则通过网络获取播放 URL
        if (info.url && "file" === info.url.slice(0, 4)) {
            thisPlayMusicInfo = info
            console.log("当前歌曲总数: " + thisPlayListInfo.length)
            musicPlayer.isPaused = false
        } else {
            p_musicRes.getMusicUrl({ id: id, callBack: musicUrlCallBack })
        }

        // 添加到历史记录
        HistoryRecordManager.add(info)
    }

    /** 暂停播放 */
    function pause() {
        musicPlayer.isPaused = true
    }

    /** 恢复播放 */
    function play() {
        musicPlayer.isPaused = false
    }

    /** 切换到上一首 */
    function preMusicPlay() {
        var current = thisPlayingCurrent
        if (current <= -1) return

        // 随机模式：通过随机索引数组计算上一首索引
        if (QCMusicPlayer.PlayerMode.RANDOMPLAY === playMode) {
            for (var i = 0; i < randomPlayListIndex.length; i++) {
                if (current === randomPlayListIndex[i]) {
                    current = i
                    break
                }
            }
            randomCurrent = current ? current - 1 : randomPlayListIndex.length - 1
            current = randomPlayListIndex[randomCurrent]
        } else {
            // 普通模式：索引减一，到头则跳到最后
            current = current ? current - 1 : thisPlayListInfo.length - 1
        }
        thisPlayingCurrent = current
        playMusic(thisPlayListInfo[current].id, thisPlayListInfo[current])
    }

    /** 切换到下一首 */
    function nextMusicPlay() {
        var current = thisPlayingCurrent
        if (current <= -1) return

        // 随机模式：通过随机索引数组计算下一首索引
        if (QCMusicPlayer.PlayerMode.RANDOMPLAY === playMode) {
            for (var i = 0; i < randomPlayListIndex.length; i++) {
                if (current === randomPlayListIndex[i]) {
                    current = i
                    break
                }
            }
            randomCurrent = (current + 1) % randomPlayListIndex.length
            current = randomPlayListIndex[randomCurrent]
        } else {
            // 普通模式：索引加一，循环
            current = (current + 1) % thisPlayListInfo.length
        }
        thisPlayingCurrent = current
        playMusic(thisPlayListInfo[current].id, thisPlayListInfo[current])
    }

    /**
     * 根据当前播放模式自动播放下一首
     * - 单曲循环：重新播放当前曲
     * - 列表循环 / 随机：下一首
     * - 顺序播放：如果不在列表末尾则下一首，否则停止
     */
    function autoNextPlay() {
        var mode = musicPlayer.playMode
        switch (mode) {
            case QCMusicPlayer.PlayerMode.ONELOOPPLAY:
                play()
                break
            case QCMusicPlayer.PlayerMode.LOOPPLAY:
                nextMusicPlay()
                break
            case QCMusicPlayer.PlayerMode.RANDOMPLAY:
                nextMusicPlay()
                break
            case QCMusicPlayer.PlayerMode.PLAYLISTPLAY:
                if (thisPlayingCurrent + 1 === thisPlayListInfo.length) return
                nextMusicPlay()
                break
        }
    }

    /** 循环切换播放模式（ONELOOPPLAY → LOOPPLAY → RANDOMPLAY → PLAYLISTPLAY → ...） */
    function setPlayerModel() {
        playMode = (playMode + 1) % playModelength
    }
}
