import QtQuick
import "./theme"

// ============================================================
// 右侧内容区域
// 通过 Loader 动态加载不同的页面（发现音乐、歌单、歌手等）
// 并支持页面历史栈的前进/后退导航
// ============================================================
Rectangle {
    id: rightContent

    /** 当前主题对象 */
    property QCTheme thisTheme: ThemeManager.theme

    /** 当前加载的页面对象（透传 Loader.item） */
    property alias item: rightContentLoader.item

    /** 页面历史栈（数组，每项包含 callBack、name、data） */
    property var page: []

    /** 当前要加载的 QML 路径 */
    property string thisQml: ""

    /** 当前在历史栈中的索引 */
    property int pageCurrent: -1

    /** 历史栈总步数 */
    property int pageStepCount: 0

    width: content.width - leftBar.width
    height: parent.height
    radius: 10
    border.width: 2
    color: "#" + thisTheme.backgroundColor
    border.color: "#" + thisTheme.backgroundColor_2

    /** 初始化：加载左侧导航默认选中的页面 */
    Component.onCompleted: {
        let thisQml = leftBar.thisQml
        let btnText = leftBar.thisBtnText
        let func = () => {
            leftBar.thisQml = thisQml
            leftBar.thisBtnText = btnText
        }
        push({ name: leftBar.thisBtnText, callBack: func, data: {} })
    }

    /** 当 leftBar.thisBtnText 不为空时，同步更新 thisQml */
    Binding on thisQml {
        restoreMode: Binding.RestoreBindingOrValue
        when: leftBar.thisBtnText !== ""
        value: leftBar.thisQml
    }

    /**
     * 向历史栈推入一个新页面
     * 如果当前不在栈顶，则先截断当前位置之后的历史
     * 如果新页面的名称与上一个相同，则去重（保留最新的）
     * @param obj - { callBack, name, data }
     */
    function push(obj) {
        // 如果当前不在栈顶，截断后面的历史
        if (pageCurrent !== page.length - 1) {
            page.splice(0, pageCurrent - 1)
        }

        page.push(obj)
        pageCurrent = page.length - 1

        // 去重：如果新命令与前一个命令同名，删除前一个
        if (pageCurrent - 1 >= 0 && page[pageCurrent - 1].name === page[pageCurrent].name) {
            page.splice(pageCurrent - 1, 1)
            pageCurrent = page.length - 1
        }

        pageStepCount = page.length
        console.log("添加操作: " + obj.name + " current: " + pageCurrent + " count: " + pageStepCount)
    }

    /** 后退到历史栈中的上一个页面 */
    function previousStep() {
        if (pageCurrent <= 0) return
        pageCurrent -= 1
        let o = page[pageCurrent]
        o.callBack()
        console.log("当前操作: " + o.name)
    }

    /** 前进到历史栈中的下一个页面 */
    function nextStep() {
        if (pageCurrent >= page.length - 1) return
        pageCurrent += 1
        let o = page[pageCurrent]
        o.callBack()
        console.log("当前操作: " + o.name)
    }

    // ============================================================
    // 动态页面加载器
    // ============================================================
    Loader {
        id: rightContentLoader
        source: rightContent.thisQml

        onLoaded: {
            if (status === Loader.Ready) {
                item.parent = parent
                console.log("当前加载页面: " + thisQml + " item.parent: " + item.parent)
            }
        }
    }
}
