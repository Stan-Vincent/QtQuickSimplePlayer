pragma Singleton
import QtQuick 2.15
import qc.window

/*
    主题管理器（单例）
    管理所有系统主题和用户自定义主题的切换、添加、保存
*/
Item {
    id: control

    property string themeName: theme.name                     // 当前主题名称
    property QCTheme theme: QCTheme {}                        // 当前主题对象
    property QCTheme lastTheme: QCTheme {}                    // 上一个主题对象（用于切换动画等）
    property var themeData: {
        "system": {"name": "系统主题",briefIntroduction: "系统自带的主题","data":[]},
        "user": {"name": "自定义主题",briefIntroduction: "这里是简介~","data": []} ,
        "keyValue": ["system","user"]
    }  // 所有主题数据：按类型分组
    property var config: { "name": control.theme.name , "type": control.theme.type }  // 当前配置
    property string userThemeDataSavePath: "userInfo/themeData.json"    // 用户主题数据保存路径
    property string userConfigSavePath: "userInfo/themeConfig.json"     // 用户配置保存路径

    // 初始化时加载默认主题和用户自定义主题
    Component.onCompleted: {
        // 添加默认的粉色主题
        control.themeData["system"].data.push(control.theme)

        // 预置青色主题
        let obj = [
        {
           name: "青色",fontColor: "263339",
           backgroundColor:"E0F2F1",backgroundColor_2:"FFFFFF",
           iconColor:"26A69A",iconColor_2:"FFFFFF",type: "system"
        }]

        // 解析用户自定义主题数据
        let parseUserData = () => {
            let data = QCTool.readFile(control.userThemeDataSavePath)
            try {
                data = JSON.parse(data)
                if(!Array.isArray(data)) data = []
            } catch(err) {
                data = []
                console.log("转换失败！" + err)
            }
            return data
        }

        // 添加用户主题和预置主题
        control.add(parseUserData())
        control.add(obj)
    }

    // 主题切换时更新配置
    onThemeChanged: {
        config.name = theme.name
        config.type = theme.type
    }

    /*
        切换主题
        @param name 主题名称
        @param type 主题类型（system/user），可选
    */
    function switchTheme(name, type = "system") {
        let obj = null
        let i = 0

        // 先在指定类型中查找
        for( i =0;i < control.themeData[type].data.length;i++) {
            if(control.themeData[type].data[i].name === name) {
                obj = control.themeData[type].data[i]
                break
            }
        }

        // 未找到则在所有类型中查找
        if(!obj)
        for(let key in control.themeData) {
            if(typeof control.themeData[key] !== "object" || Array.isArray(control.themeData[key])) continue
            let value = control.themeData[key].data
            for( i =0;i < value.length;i++) {
                if(value[i].name === name) {
                    obj = value[i]
                    break
                }
            }
        }

        if(!obj) {
            console.log("主题切换失败！" + obj)
            return
        }

        control.lastTheme = control.theme
        control.theme = obj
    }

    /*
        添加主题
        @param obj 单个主题对象或主题对象数组
        @param isWrite 是否持久化保存（默认true）
    */
    function add(obj, isWrite = true) {
        let arr = []
        let isChanged = false
        if(Array.isArray(obj)) {
            arr = obj
        } else {
            arr.push(obj)
        }

        for(let i = 0; i < arr.length;i++) {
            // 动态创建QCTheme组件实例
            let component = Qt.createComponent("QCTheme.qml");
            let t = null
            if (component.status === Component.Ready) {
                t = component.createObject(control);
            }
            if(!t) {
                console.log("主题控件创建失败")
                continue
            }

            // 填充主题属性
            t.name = arr[i].name || ""
            t.fontColor = arr[i].fontColor || ""
            t.backgroundColor = arr[i].backgroundColor || ""
            t.backgroundColor_2 = arr[i].backgroundColor_2 || ""
            t.iconColor = arr[i].iconColor || ""
            t.iconColor_2 = arr[i].iconColor_2 || ""
            t.type = arr[i].type || ""

            control.themeData[t.type].data.push(t)
            isChanged = true
        }

        // 持久化保存用户主题
        if(isWrite) {
            QCTool.writeFile(control.userThemeDataSavePath,JSON.stringify(control.themeData["user"].data))
        }

        control.themeDataChanged()
    }

    /*
        查找主题索引
        @param obj 主题对象
        @returns 主题在数组中的索引，未找到返回-1
    */
    function indexOf(obj) {
        let index = -1
        let i = 0
        for(let key in control.themeData) {
            if(typeof control.themeData[key] !== "object" || Array.isArray(control.themeData[key])) continue
            let value = control.themeData[key].data
            for( i =0;i < value.length;i++) {
                if(value[i].name === obj.name) {
                    index = i
                    break
                }
            }
        }
        return index
    }

    // 更新用户主题数据到文件
    function updateUserData() {
        QCTool.writeFile(control.userThemeDataSavePath,JSON.stringify(control.themeData["user"].data))
    }
}
