# 原生富文本手册

基于公开 EUI 运行时 API 的菜单 Demo：左侧分类、目录选例，详情展示只读源码、A/B 效果与动态动作。共 7 类 41 例，规则见 [API 参考](../../api/api-rich-text-label.md)。

## 接入

将 [RichTextCases.lua](client/RichTextCases.lua) 和 [RichTextDemo.lua](client/RichTextDemo.lua) 放入地图 `client/`，在本地玩家及 `PlayerGui` 就绪后的客户端入口调用：

```lua
local Demo = require("client.RichTextDemo")
Demo.Init()
-- 也可直接打开案例并动态修改 Text：
Demo.SetCase("reference_color_size", "#f(c:00ff00|s:20)内容#l 默认")
-- 界面结束时：Demo.Destroy()
```

已有入口时合并调用，不覆盖原逻辑。`require` 无 UI 副作用，重复 `Init()` 不叠加界面。只需基础创建/修改/销毁时，可用独立模块 [RichTextExample.lua](client/RichTextExample.lua)。

## 模块接口

| 接口 | 行为 |
|---|---|
| `Init()` | 创建 UI；重复调用保留当前状态 |
| `SelectCategory(categoryId)` | 打开分类目录，保留各例动态状态 |
| `SetCase(caseId, text?)` | 打开详情；可选字符串替换 Text，允许空串；省略则保留改写 |
| `ShowCatalog()` | 返回当前分类目录 |
| `RunCaseAction()` | 切换本例动态文本或参数 |
| `Reset()` | 清全部改写与动作，回到首类目录 |
| `GetState()` | 返回分类、案例、选择及动作状态的独立数据快照 |
| `Destroy()` | 隐藏并销毁自有 UI，可重复调用 |
| `RichTextCases.GetCategories()` | 返回分类及案例列表的深拷贝，无需初始化 UI |
| `RichTextCases.GetPages()` | 兼容别名，返回 `GetCategories()` 的分类及案例列表深拷贝 |
| `RichTextCases.GetCase(caseId)` | 返回案例深拷贝、分类序号、分类内案例序号；未知 ID 返回 `nil` |
| `RichTextCases.FormatSource(text, wrapCells?)` | 返回源码展示字符串：CR/LF 标为 `[CR]` / `[LF]`，按字符格折行；默认 64 格，ASCII 占 1 格，其他字符占 2 格 |

未标模块名的接口属于 `RichTextDemo`。其 `Init()` / `GetState()` 返回快照；其他状态变更返回 `true, snapshot`，失败返回 `false, error` 且不改变状态；`Destroy()` 不返回快照。未初始化时 `RichTextDemo` 仅可调用 Init / GetState / Destroy；`RichTextCases` 四个只读接口随时可用。

同例改字保留预览节点；跨例或属性变化重建预览。销毁按帧完成，销毁后重新初始化应等待下一帧；视口改变后重建以重新计算布局。

## 案例范围

| 分类 ID | 菜单内容 | 数量 |
|---|---|---:|
| `color_size` | 颜色、字号、默认恢复、预设色、快捷色 | 7 |
| `decoration` | 描边、发光、投影、中划线、下划线 | 5 |
| `composition` | 组合、连续片段、换行与换段 | 5 |
| `long_text` | 缩字、裁剪、省略、横/纵滚动、速度、Progress 探针 | 7 |
| `layout` | 宽高约束、单行/换行、行距、字距、对齐 | 7 |
| `font_style` | 字体、斜体、片段字体、默认描边/阴影及恢复、透明度 | 8 |
| `inline_image` | 内置行内图片、尺寸对照 | 2 |

基础例关闭自动缩字，描边与发光分例。Progress 的视觉作用未确认；内置字体/图片依赖客户端版本。不可用的片段事件、渐变与图片 URI 案例已移除。

