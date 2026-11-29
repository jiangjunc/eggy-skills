# 形态自动匹配决策表

> 阶段 ③ Match 的唯一权威来源。AI 严格按表选择形态组合,不凭感觉推断。

---

## 一、形态清单

GM 面板支持 5 种基础形态,可自由组合:

| 形态 | 代号 | 骨架文件 | 简述 |
|:---|:---|:---|:---|
| 网格 | Grid | `skeletons/grid.lua.tpl` | 固定按钮网格(N 列自动换行) |
| 滚动列表 | List | `skeletons/list.lua.tpl` | 垂直滚动,每行一条指令 |
| Tab 分组 | Tab | `skeletons/tab-bar.lua.tpl` | 顶部按钮条 + 下方内容区(套 Grid/List) |
| 输入行 | Input | `skeletons/input-row.lua.tpl` | 单行输入框 + 查询/执行按钮 |
| 控制台 | Console | `skeletons/console.lua.tpl` | 底部输入框 + 上方滚动输出区 |

---

## 二、主决策表

**优先级从上到下,第一个命中即采用**。

| # | 触发条件 | 选用形态 | 备注 |
|:---:|:---|:---|:---|
| 1 | 用户明确说"控制台/命令行/cmdline/console/REPL" | **Console** | 不再走其他判断,指令清单可当预置命令 |
| 2 | 指令带 `group` 字段(≥ 2 组) | **Tab** 包裹每组的子形态 | 每组内部再走主决策表的 3~5 |
| 3 | 指令数 > 20(或单组内 > 20) | **List + 顶部搜索框** | 搜索框用 Input 骨架,filter `COMMAND_GROUPS[*].commands` |
| 4 | 任一指令带 `params` 字段 / 用户提"输入参数/玩家 ID/数值" | **Input + (Grid\|List)** | Input 放在按钮区上方,`params` 字段决定输入框数量 |
| 5 | 指令数 ≤ 8 且无分组无输入 | **Grid** | 默认首选 |
| 6 | 指令数 > 8 且无分组无输入 | **List** | 超出 Grid 可读性阈值 |

### 组合结果速查

| 用户场景 | 匹配结果 | 使用的 skeleton |
|:---|:---|:---|
| 5 条无分组指令 | Grid | `grid.lua.tpl` |
| 12 条无分组指令 | List | `list.lua.tpl` |
| 25 条无分组指令 | List + 搜索框 | `list.lua.tpl` + `input-row.lua.tpl`(作搜索框) |
| 3 组,每组 5 条 | Tab + Grid | `tab-bar.lua.tpl` + `grid.lua.tpl` |
| 3 组,其中一组 12 条 | Tab + 混合(该组用 List,其他组用 Grid) | `tab-bar.lua.tpl` + `list.lua.tpl`/`grid.lua.tpl` |
| "按玩家 ID 传送" + 4 条其他指令 | Input + Grid | `input-row.lua.tpl` + `grid.lua.tpl` |
| "命令行输入指令"需求 | Console | `console.lua.tpl` |

---

## 三、模糊地带处理

部分边界需要 AI 主观判断,给出倾向与兜底动作:

| 模糊情况 | 倾向处理 | 兜底 |
|:---|:---|:---|
| 指令数 = 8(正好边界) | 按文字长度决定:最长指令名 ≤ 5 字 → Grid;> 5 字 → List | 用 `ask_user_question` 问 |
| 指令数 = 21(刚过搜索框阈值) | 加搜索框 | — |
| 单组指令 = 2~3 条但组数 ≥ 2 | 仍用 Tab(分组语义明确) | — |
| 只有 1 组(但带 `group` 字段) | 不用 Tab,按主决策表 5~6 处理 | — |
| 用户说"简单点" | 优先 Grid(不加搜索框,不加输入) | — |
| 用户说"强大点/完整点" | 升级一级(Grid → List,List → Tab + List) | — |
| 同时有 `group` 和 `params` | Tab + Input + (Grid\|List) 三层组合 | — |

---

## 四、判定流程伪代码

AI 按此伪代码逐步匹配,每步只回答 true/false,依次进入下一步:

```text
function matchForm(request):
    cmds = request.commands
    total = len(cmds)
    hasGroup = any(c.group != nil for c in cmds)
    hasParams = any(c.params != nil for c in cmds)
    keywords = normalize(request.text)

    # Step 1: Console 独占
    if keywords contains {"控制台","命令行","cmdline","console","REPL"}:
        return FORM(console = true)

    # Step 2: 分组 → Tab
    if hasGroup and num_groups(cmds) >= 2:
        subForms = {}
        for g in groups(cmds):
            subForms[g.name] = pickSubForm(g.commands, hasParams, keywords)
        return FORM(tab = subForms, input = hasParams)

    # Step 3: 大量指令 → List + 搜索
    if total > 20:
        return FORM(list = true, search = true, input = hasParams)

    # Step 4: 需要输入 → Input 叠加
    if hasParams or keywords contains {"输入","参数","玩家ID","数值","指定"}:
        inner = pickSubForm(cmds, false, keywords)  # Grid 或 List
        return FORM(input = true, inner = inner)

    # Step 5~6: 基础形态
    return pickSubForm(cmds, false, keywords)


function pickSubForm(cmds, _, keywords):
    total = len(cmds)
    longestName = max(len(c.name) for c in cmds)

    if total <= 8:
        if total == 8 and longestName > 5:
            return FORM(list = true)
        return FORM(grid = true)
    else:
        return FORM(list = true)
```

---

## 五、形态与尺寸建议

形态选定后的默认面板尺寸建议(玩家可在 `STYLE` 中覆盖):

| 形态组合 | PANEL_W × PANEL_H | 备注 |
|:---|:---:|:---|
| Grid(≤ 8) | 1200 × 780 | 3 列 × 3 行可容纳 |
| List(9~20) | 1200 × 900 | 单列滚动 |
| List + 搜索框(> 20) | 1200 × 960 | 多加 60 给搜索框 |
| Tab + Grid | 1280 × 820 | 加 80 给 Tab 条 + 40 间距 |
| Tab + List | 1280 × 920 | 同上 |
| Input + Grid | 1200 × 880 | 加 80 给输入行 + 20 间距 |
| Console | 1280 × 820 | 输出区占 70%,输入区占底部 80 |

---

## 六、形态推断自检

阶段 ③ 结束前,AI 必须回答:

- [ ] 选定的形态能容纳所有指令?(Grid 网格行数 × 列数 ≥ 指令数)
- [ ] 如有 `params`,Input 形态是否已就位?
- [ ] 如有 `group`,是否用 Tab 包裹了每个组?
- [ ] 面板尺寸是否能在 1920×1080 屏幕居中显示不溢出?(PANEL_W ≤ 1500,PANEL_H ≤ 960)
- [ ] Tab 条或搜索框的预留高度是否计入 `content_y_start`?

若有任一项为否,返回上一级重新匹配。
