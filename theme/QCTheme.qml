import QtQuick 2.15
import QtQuick.Controls

/*
    单个主题数据对象
    存储一个主题的所有颜色配置
*/
QtObject {
    id: control

    property string name: "粉色"              // 主题名称
    property string fontColor: "572C27"       // 文本颜色（十六进制，不含#）
    property string backgroundColor: "FAF2F1" // 背景颜色
    property string iconColor: "FF5966"       // 图标/强调色
    property string iconColor_2: "FFFFFF"     // 次选图标颜色
    property string backgroundColor_2: "FFFFFF" // 次选背景颜色（如卡片背景）
    property string type: "system"            // 主题类型：system（系统）/ user（用户自定义）
}
