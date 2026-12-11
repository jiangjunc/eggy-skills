# 组件静态优化（ IsStaticOptimization ）

**一句话**：把不会移动的物件标记为静态（Bool 属性 `IsStaticOptimization`，默认 `false`，属性面板「优化」分类），运行时引擎据此批量优化渲染与物理开销。

## 适用判定（设置前必须确认）

| 维度 | ✅ 可用 | ❌ 禁用 |
|---|---|---|
| 物体行为 | 整局游戏位置/姿态不变、无需脚本操作：建筑、地面、围墙、固定装饰 | 运行时会移动/旋转/缩放、需交互、需脚本读取或绑定逻辑 |
| 单位类型 | basepart 系（如 WorldUnit，`editable: true`） | TerrainUnit、Trigger 等 `editable: false`，设置无效 |

> 设置前可用 `GetProperty('UnitType')` 读取单位类型，确认是否属于可用类型。

## 运行时代价（为何要严格判定）

标记后该物体在运行时**不再是完整 Unit**——引擎只创建渲染代理 + 静态物理体（质量 0），不创建 Unit 对象。后果：

- **脚本取不到**：运行时不进入 Unit 父子树，按名 / 按树查找（`GetDescendants`、`FindFirstChild` 等）均取不到该物体，无法绑定逻辑或监听事件。
- **不可变**：运行时改位置 / 旋转 / 缩放 / 外观均不生效。
- **仅运行时优化标记**：编辑器内该物体仍是完整 Unit，可正常编辑；此属性不影响编辑时行为。

## 设置与验证

走命令栈，支持 Undo/Redo。直接设置即可，**级联由命令层自动处理**（见下节），无需手动逐个设置子物体。

多实例环境在命令中显式加 `--editor-instance <目标实例>`。先确认地图身份，`status --json` 应返回 `running=true`、`editor_mode="se"`、`is_se_mode=true`、`edit_mode=true`、`in_game_runtime=false`、`editor_state="idle"`。用 `editor-unit search` 定位目标，核对名称、类型和层级；切图或重启试玩后重新查 UnitID。

```powershell
$CLI = "$env:USERPROFILE\.eggitor\cli\editor-cli.exe"
& $CLI editor-unit set-property <unit_id> IsStaticOptimization true --dry-run --json
& $CLI editor-unit set-property <unit_id> IsStaticOptimization true --yes --json
& $CLI editor-unit get-property <unit_id> IsStaticOptimization --json
```

> 预演核准作用范围后再执行。`true` 启用，`false` 取消；父子结构逐个回读受影响物体，确认级联结果符合预期。

## 级联行为（不对称，重要）

设置不是单体操作，而是沿父子树级联，**方向随值不同**：

| 设值 | 级联方向 | 效果 |
|---|---|---|
| `true` | 向下 → 所有子孙 | 整棵子树标记为静态 |
| `false` | 向上 → 所有祖先（含自身） | 自身及上层全部取消静态 |

- 一次设置 = 一条 Undo 记录，按一次 Ctrl+Z **整体回退**。
- **必要性**：含皮肤子组件（SkinUnit）的物体，静态化时须连皮肤一起标记，运行时外观才能正确合并；只标父体会导致外观异常。级联即为保证整棵树状态一致。

## 误用诊断

| 现象 | 原因 |
|---|---|
| 运行时按名/按树查找取不到 / 改属性无效（编辑时正常） | 被设 `IsStaticOptimization=true`，运行时非完整 Unit、不在父子树中 |
| 取消某子物体的静态优化，结果父链全被取消 | `false` 向上级联所有祖先（不对称级联，符合预期） |
| 设了静态优化但运行时无优化效果 | 目标是 `editable: false` 类型（地形 / 触发器），设置未生效 |

先收集用户复现步骤，回读编辑态属性并检查父子链。如果要取消静态优化，预演前确认向上级联的范围。修复前明确验收标准，例如「该物件运行时能按名找到，交互恢复」。修复后用同一场景复现，读取 `$CLI log tail --level error` 或 `$CLI log grep <regex>`，按 `[level/platform]` 区分出错侧；CLI 不可用时从本轮 `log.txt` 尾部检查。没有报错不等于交互通过，必须实际验证交互。
