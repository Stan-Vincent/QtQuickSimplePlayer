pragma Singleton
import QtQuick
import qc.window

/*
    收藏管理器（单例）
    管理"我喜欢的音乐"列表的增删改查，支持持久化存储
*/
Item {
    id: favoriteManager

    property var data: []                    // 收藏的音乐列表
    property string savePath: "userInfo/favoriteMusic.json"  // 存储路径
    property int maxCount: 100               // 最大收藏数量

    // 初始化时从文件加载收藏数据
    Component.onCompleted: {
        let t = QCTool.readFile(savePath)
        try {
            t = JSON.parse(t)
        } catch(err) {
            t = []
            console.log("FavoriteManager.qml: " + err)
        }
        data = t
    }

    /*
        添加收藏
        @param obj 音乐对象或数组
        自动去重，新添加的放在最前面
    */
    function append(obj) {
        if(Array.isArray(obj)) {
            for(let i = 0; i < obj.length;i++) {
                let index = data.findIndex( o => o.id === obj.id)
                if(index !== -1) continue
                data.unshift(obj)
            }
        } else {
            let index = data.findIndex( o => o.id === obj.id)
            if(index !== -1) return
            data.unshift(obj)
        }

        // 限制最大数量
        if(data.length > maxCount) {
            data = data.slice(0,maxCount)
        }

        favoriteManager.dataChanged()
        QCTool.writeFile(savePath,JSON.stringify(data))
    }

    /*
        移除收藏
        @param obj 音乐对象（根据id匹配）
    */
    function remove(obj) {
        let index = data.findIndex( o => o.id === obj.id)
        if(index === -1) return

        data.splice(index,1)
        favoriteManager.dataChanged()
        QCTool.writeFile(savePath,JSON.stringify(data))
    }

    /*
        根据id查找收藏索引
        @param id 音乐id
        @returns 索引，未找到返回-1
    */
    function favoriteIndexOf(id) {
        let index = data.findIndex( o => o.id === id)
        return index
    }
}
