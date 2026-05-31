pragma Singleton
import QtQuick
import qc.window

/*
    历史记录管理器（单例）
    管理最近播放的历史记录，支持持久化存储
*/
Item {
    id: historyRecordManager

    property string savePath: "userInfo/historyRecord.json"  // 存储路径
    property int maxCount: 100                                // 最大记录数量

    /*
        获取历史记录数据
        @returns 音乐对象数组
    */
    function getData() {
        let data = QCTool.readFile(savePath)
        try {
            data = JSON.parse(data)
        } catch(err) {
            data = []
            console.log("HistoryRecordManager.qml: " + err)
        }
        return data
    }

    /*
        添加历史记录
        @param obj 音乐对象
        自动去重，新播放的放在最前面
    */
    function add(obj) {
        let data = QCTool.readFile(savePath)
        try {
            data = JSON.parse(data)
        } catch(err) {
            data = []
            console.log("HistoryRecordManager.qml: " + err)
        }

        // 去重：如果已存在则不添加
        let index = data.findIndex( o => o.id === obj.id)
        if(index !== -1) return

        data.unshift(obj)

        // 限制最大数量
        if(data.length > maxCount) {
            data = data.slice(0,maxCount)
        }

        QCTool.writeFile(savePath,JSON.stringify(data))
    }

    /*
        移除历史记录（当前为空实现）
    */
    function remove(obj) {
        // TODO: 实现移除功能
    }
}
