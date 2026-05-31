pragma Singleton
import QtQuick

/*
    我的歌单管理器（单例）
    管理用户创建的歌单，支持增删歌单和添加歌曲到歌单，持久化存储
*/
Item {
    id: control

    property var data: []                    // 歌单列表
    property string savePath: "userInfo/playlistInfo.json"  // 歌单信息存储路径

    // 初始化时加载歌单数据
    Component.onCompleted: {
        let t = QCTool.readFile(savePath)
        try {
            t = JSON.parse(t)
            if(!Array.isArray(t)) {
                t = []
            }
        } catch(err) {
            t = []
            console.log(err)
        }
        control.data = t
        control.dataChanged()
    }

    /*
        创建新歌单
        @param obj 包含歌单名称的对象
        自动生成存储路径和默认属性
    */
    function addPlayList(obj) {
        let savePath = "userInfo/playListData/" + Qt.formatDateTime(new Date(),"yyyyMMddHHmmss") + ".json"
        let playList = {name: obj.name ,type: "歌单",
            coverImg: "",userCoverImg: "",coverImgMode: "0",description: "",dataPath: savePath }

        control.data.push(playList)
        QCTool.writeFile(savePath,"[]")
        QCTool.writeFile("userInfo/playlistInfo.json",JSON.stringify(control.data))
        dataChanged()
    }

    /*
        向指定歌单添加歌曲
        @param index 歌单索引
        @param obj 音乐对象或数组
        自动去重，新添加的放在最前面
    */
    function addMusic(index,obj) {
        let t = QCTool.readFile(control.data[index].dataPath)

        if(Array.isArray(obj)) {
            // 批量添加
            try {
                t = JSON.parse(t)
            } catch(err) {
                t = []
                console.log("array: " + err)
            }

            for(let i = 0; i < obj.length;i++) {
                let findIndex = t.find((o) => o.id === obj[i].id)
                if(findIndex) {
                    console.log("MyPlayListManager.qml: " + control.data[index].name + "歌单添加音乐失败！")
                    continue
                }
                t.unshift(obj[i])
                console.log("MyPlayListManager.qml: " + control.data[index].name + "歌单添加音乐: " + JSON.stringify(obj[i]) )
            }

            // 更新封面为第一首歌的封面
            control.data[index].coverImg = t[0].coverImg
            updateDataValue()
            QCTool.writeFile(control.data[index].dataPath,JSON.stringify(t))
        } else {
            // 添加单首
            try {
                t = JSON.parse(t)
            } catch(err) {
                t = []
                console.log("playListManager: " +err)
            }

            let findIndex = t.find((o) => o.id === obj.id)
            if(findIndex) {
                console.log("MyPlayListManager.qml: " + control.data[index].name + "歌单添加音乐失败！")
                return
            }

            t.unshift(obj)
            control.data[index].coverImg = obj.coverImg
            updateDataValue()
            QCTool.writeFile(control.data[index].dataPath,JSON.stringify(t))
            console.log("MyPlayListManager.qml: " + control.data[index].name + "歌单添加音乐: " + JSON.stringify(obj) )
        }
    }

    // 更新歌单信息到文件
    function updateDataValue() {
        QCTool.writeFile(savePath,JSON.stringify(data))
    }
}
