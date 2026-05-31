import QtQuick
import qc.window

// ============================================================
// 音乐资源管理
// 封装所有与后端 API 的 HTTP 通信（歌词、URL、歌单、搜索等）
// 以及歌词解析、时间格式化等工具函数
// ============================================================
Item {
    // -------------------- 网络请求 & API 封装 --------------------

    /**
     * 获取歌曲歌词
     * @param obj.id       - 歌曲 ID
     * @param obj.callBack - 回调函数，接收 {data, status}
     */
    function getMusicLyric(obj) {
        var xhr = new XMLHttpRequest()
        var id = obj.id || ""
        var callBack = obj.callBack || (() => { })
        xhr.onreadystatechange = function () {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    var res = JSON.parse(xhr.responseText)
                    var lyric = {}
                    try {
                        // 判断是否为纯音乐（无歌词）
                        if (!res.hasOwnProperty("pureMusic")) {
                            let lrc = res.lrc.lyric
                            let tlrc = res.tlyric.lyric
                            lyric = parseLyric(lrc, tlrc)   // 解析双语歌词
                        } else {
                            let lrc = res.lrc.lyric
                            lyric = parseLyric(lrc, "")     // 纯音乐，仅原文
                            console.log("这是纯音乐")
                        }
                    } catch (err) {
                        lyric = [{ "lyric": "当前暂无歌词哦~", "tlrc": "", tim: 0 }]
                        console.log("歌词解析错误！" + err)
                    }
                    callBack({ data: lyric, status: xhr.status })
                } else {
                    callBack({ data: null, status: xhr.status })
                    console.error("Request failed: " + xhr.status)
                }
            }
        }
        xhr.open("GET", "http://localhost:3000/lyric?id=" + id)
        xhr.send()
    }

    /**
     * 解析 LRC 格式歌词字符串，返回时间戳对齐的数组
     * @param lrc  - 原文歌词字符串
     * @param tlrc - 翻译歌词字符串
     * @returns [{tim: 时间戳(ms), lyric: 原文, tlrc: 翻译}]
     */
    function parseLyric(lrc, tlrc) {
        var i = 0
        lrc = lrc.split('\n')
        tlrc = tlrc.split('\n')

        try {
            // 解析原文歌词行
            if (Array.isArray(lrc)) {
                for (i = 0; i < lrc.length; i++) {
                    if (!lrc[i]) continue
                    let t = lrc[i].match(/\[(.*?)\]\s*(.*)/)
                    let tim = t[1].split(':')
                    tim = parseInt(tim[0]) * 60 * 1000 + parseInt(parseFloat(tim[1]) * 1000)
                    lrc[i] = { tim: tim, lyric: t[2], tlrc: "" }
                }
            }

            // 解析翻译歌词行
            if (Array.isArray(tlrc)) {
                for (i = 0; i < tlrc.length; i++) {
                    if (!tlrc[i]) continue
                    let t = tlrc[i].match(/\[(.*?)\]\s*(.*)/)
                    let tim = -1
                    if (!t) {
                        tlrc[i] = { tim: tim, lyric: "" }
                        continue
                    }
                    tim = t[1].split(':')
                    tim = parseInt(tim[0]) * 60 * 1000 + parseInt(parseFloat(tim[1]) * 1000)
                    tlrc[i] = { tim: tim, lyric: t[2] }
                }
            }

            // 将翻译歌词按时间戳合并到原文歌词中
            if (Array.isArray(tlrc))
                for (i = 0; i < lrc.length; i++) {
                    let index = tlrc.findIndex(r => lrc[i].tim === r.tim)
                    if (index !== -1) {
                        lrc[i].tlrc = tlrc[index].lyric
                    }
                }
        } catch (err) {
            console.log("歌词解析错误！" + err)
            for (i = 0; i < lrc.length; i++) {
                lrc[i] = { "lyric": lrc[i], "tlrc": "", tim: 0 }
            }
        }

        // 过滤掉无歌词内容的条目
        lrc = lrc.filter(item => item.lyric)
        return lrc
    }

    /**
     * 获取音乐播放 URL
     * @param obj.id       - 歌曲 ID
     * @param obj.callBack - 回调函数，接收 {data, status}
     */
    function getMusicUrl(obj) {
        var xhr = new XMLHttpRequest()
        var id = obj.id || "0"
        var callBack = obj.callBack || (() => { })
        xhr.onreadystatechange = function () {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    var res = JSON.parse(xhr.responseText).data[0]
                    callBack({ data: res, status: xhr.status })
                } else {
                    callBack({ data: null, status: xhr.status })
                    console.error("Request failed: " + xhr.status)
                }
            }
        }
        xhr.open("GET", "http://localhost:3000/song/url?id=" + id)
        xhr.send()
    }

    /**
     * 获取最新音乐列表
     * @param obj.type     - 类型（0: 全部）
     * @param obj.callBack - 回调函数
     */
    function getNewMusic(obj) {
        var xhr = new XMLHttpRequest()
        var type = obj.type || "0"
        var callBack = obj.callBack || (() => { })
        xhr.onreadystatechange = function () {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    var res = JSON.parse(xhr.responseText).data
                    // 将 API 返回的数据映射为统一的歌曲信息格式
                    res = res.map(obj => {
                        return {
                            id: obj.id,
                            name: obj.name,
                            artist: obj.artists.map(ar => ar.name).join("/ "),
                            album: obj.album.name,
                            coverImg: obj.album.picUrl,
                            url: "",
                            allTime: "00:00"
                        }
                    })
                    callBack({ data: res, status: xhr.status })
                } else {
                    callBack({ data: null, status: xhr.status })
                    console.error("Request failed: " + xhr.status)
                }
            }
        }
        xhr.open("GET", "http://localhost:3000/top/song?type=" + type)
        xhr.send()
    }

    /**
     * 获取热门歌单列表
     * @param obj.cat      - 分类（默认 "全部"）
     * @param obj.limit    - 返回数量
     * @param obj.order    - 排序方式（默认 "hot"）
     * @param obj.offset   - 偏移量
     * @param obj.callBack - 回调函数
     */
    function getMusicPlayList(obj) {
        var xhr = new XMLHttpRequest()
        var cat = obj.cat || "全部"
        var limit = obj.limit || ""
        var order = obj.order || "hot"
        var offset = obj.offset || "0"
        var callBack = obj.callBack || (() => { })
        xhr.onreadystatechange = function () {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    var res = JSON.parse(xhr.responseText)
                    callBack({ data: res, status: xhr.status })
                } else {
                    callBack({ data: null, status: xhr.status })
                    console.error("Request failed: " + xhr.status)
                }
            }
        }
        xhr.open("GET", "http://localhost:3000/top/playlist?&cat=" + cat + "&limit=" + limit + "&offset=" + offset)
        xhr.send()
    }

    /**
     * 获取精品歌单
     * @param obj.cat      - 分类
     * @param obj.limit    - 返回数量
     * @param obj.offset   - 偏移量
     * @param obj.callBack - 回调函数
     */
    function getMusicBoutiquePlayList(obj) {
        var xhr = new XMLHttpRequest()
        var cat = obj.cat || "全部"
        var limit = obj.limit || ""
        var offset = obj.offset || "0"
        var callBack = obj.callBack || (() => { })
        xhr.onreadystatechange = function () {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    var res = JSON.parse(xhr.responseText)
                    callBack({ data: res, status: xhr.status })
                } else {
                    callBack({ data: null, status: xhr.status })
                    console.error("Request failed: " + xhr.status)
                }
            }
        }
        xhr.open("GET", "http://localhost:3000/top/playlist/highquality?cat=" + cat + "&limit=" + limit + "&offset=" + offset)
        xhr.send()
    }

    /**
     * 获取歌单详情
     * @param obj.id       - 歌单 ID
     * @param obj.callBack - 回调函数
     */
    function getMusicPlayListDetail(obj) {
        var xhr = new XMLHttpRequest()
        var id = obj.id || "0"
        var callBack = obj.callBack || (() => { })
        xhr.onreadystatechange = function () {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    var res = JSON.parse(xhr.responseText).playlist
                    // 提取关键字段
                    res = {
                        id: res.id,
                        name: res.name,
                        description: res.description,
                        coverImg: res.coverImgUrl.split('?')[0],   // 去除图片 URL 参数
                        trackIds: res.trackIds.map(obj => {
                            return obj.id
                        })
                    }
                    callBack({ data: res, status: xhr.status })
                } else {
                    callBack({ data: null, status: xhr.status })
                    console.error("Request failed: " + xhr.status)
                }
            }
        }
        xhr.open("GET", "http://localhost:3000/playlist/detail?id=" + id)
        xhr.send()
    }

    /**
     * 获取专辑详情
     * @param obj.id       - 专辑 ID
     * @param obj.callBack - 回调函数
     */
    function getMusicAlbumDetail(obj) {
        var xhr = new XMLHttpRequest()
        var id = obj.id || "0"
        var callBack = obj.callBack || (() => { })
        xhr.onreadystatechange = function () {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    var res = JSON.parse(xhr.responseText)
                    callBack({ data: res, status: xhr.status })
                } else {
                    callBack({ data: null, status: xhr.status })
                    console.error("Request failed: " + xhr.status)
                }
            }
        }
        xhr.open("GET", "http://localhost:3000//album?id=" + id)
        xhr.send()
    }

    /**
     * 获取歌曲详情
     * @param obj.ids      - 歌曲 ID 列表（逗号分隔）
     * @param obj.callBack - 回调函数
     */
    function getMusicDetail(obj) {
        var xhr = new XMLHttpRequest()
        var ids = obj.ids || "0"
        var callBack = obj.callBack || (() => { })
        xhr.onreadystatechange = function () {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    var res = JSON.parse(xhr.responseText).songs
                    // 映射为统一格式
                    res = res.map(obj => {
                        return {
                            id: obj.id,
                            name: obj.name,
                            artists: obj.ar,
                            album: obj.al,
                            coverImg: obj.al.picUrl,
                            url: "",
                            allTime: setAllTime(obj.dt)    // 格式化时长
                        }
                    })
                    callBack({ data: res, status: xhr.status })
                } else {
                    callBack({ data: null, status: xhr.status })
                    console.error("Request failed: " + xhr.status)
                }
            }
        }
        xhr.open("GET", "http://localhost:3000/song/detail?ids=" + ids)
        xhr.send()
    }

    /**
     * 搜索音乐/歌手/专辑等
     * @param obj.key      - 搜索关键词
     * @param obj.type     - 搜索类型（1: 单曲, 100: 歌手, 10: 专辑等）
     * @param obj.limit    - 返回数量
     * @param obj.offset   - 偏移量
     * @param obj.callBack - 回调函数
     */
    function search(obj) {
        var xhr = new XMLHttpRequest()
        var key = obj.key || ""
        var type = obj.type || ""
        var limit = obj.limit || "50"
        var offset = obj.offset || "0"
        var callBack = obj.callBack || (() => { })
        xhr.onreadystatechange = function () {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    var res = JSON.parse(xhr.responseText).result
                    callBack({ data: res, status: xhr.status })
                } else {
                    callBack({ data: null, status: xhr.status })
                    console.error("Request failed: " + xhr.status)
                }
            }
        }
        xhr.open("GET", "http://localhost:3000/search?keywords=" + key + "&type=" + type + "&limit=" + limit + "&offset=" + offset)
        xhr.send()
    }

    /**
     * 获取歌手单曲
     * @param obj.id       - 歌手 ID
     * @param obj.callBack - 回调函数
     */
    function getArtistsMusic(obj) {
        var xhr = new XMLHttpRequest()
        var id = obj.id || ""
        var callBack = obj.callBack || (() => { })
        xhr.onreadystatechange = function () {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    var res = JSON.parse(xhr.responseText)
                    callBack({ data: res, status: xhr.status })
                } else {
                    callBack({ data: null, status: xhr.status })
                    console.error("Request failed: " + xhr.status)
                }
            }
        }
        xhr.open("GET", "http://localhost:3000/artists?id=" + id)
        xhr.send()
    }

    // -------------------- 工具函数 --------------------

    /**
     * 将毫秒时长格式化为 mm:ss 或 h:mm:ss
     * @param time - 毫秒数
     * @returns 格式化后的时间字符串
     */
    function setAllTime(time) {
        var h = parseInt(time / 1000 / 3600)
        h = h ? h : ""
        var m = parseInt(time / 1000 / 60)
        m = m < 10 ? "0" + m : m
        var s = parseInt(time / 1000 % 60)
        s = s < 10 ? "0" + s : s
        return h !== "" ? h + ":" : h + m + ":" + s
    }

    /**
     * 设置当前播放歌曲信息（逐个字段赋值并触发 change 信号）
     * @param info - 歌曲信息对象
     */
    function setThisPlayMusic(info) {
        thisPlayMusicInfo.id = info.id || ""
        thisPlayMusicInfo.name = info.name || ""
        thisPlayMusicInfo.artist = info.artist || ""
        thisPlayMusicInfo.album = info.album || ""
        thisPlayMusicInfo.url = info.url || ""
        thisPlayMusicInfo.coverImg = info.coverImg || ""
        thisPlayMusicInfo.allTime = info.allTime || "00:00"
        thisPlayMusicInfoChanged()
    }

    /**
     * 在播放列表中查找指定 ID 的歌曲索引（循环遍历，支持 QQmlListModel）
     * @param findId - 要查找的歌曲 ID
     * @returns 索引（-1 表示未找到）
     */
    function indexOf(findId) {
        var index = -1
        var isFind = false
        for (var j = 0; j < thisPlayListInfo.count; j++) {
            if (thisPlayListInfo.get(j).id === findId) {
                return j
            }
        }
        return index
    }

    /**
     * 向播放列表追加新歌曲（去重）
     * @param info        - 歌曲信息数组
     * @param insertIndex - 插入起始位置（默认 0）
     */
    function appendPlayListInfo(info, insertIndex = 0) {
        var index = -1
        var isFind = false
        var findId = 0
        for (var i = 0; i < info.length; i++) {
            findId = info[i].id
            index = indexOf(findId)
            if (index === -1) {
                thisPlayListInfo.insert(++insertIndex, info[i])
                console.log("已添加 " + thisPlayListInfo.count)
            }
        }
    }
}
