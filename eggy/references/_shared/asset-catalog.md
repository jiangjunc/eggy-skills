# 官方资产目录 official-assets（选资源前先看预览图）

`official-assets/` 是技能包内置的官方资源清单与预览图，位于 `eggy/official-assets/`（与 `SKILL.md`、`references/` 同级），随 `eggy` 文件夹一起分发。**查找或调用任何官方资源前，先按编号查预览图，初步确认视觉效果，再决定用哪个 ID。**

## 清单与预览列

| 资源类型 | CSV | 预览列 | 说明 |
|---|---|---|---|
| 世界单位（建筑 / 摆件等） | `worldunit.csv` | `预览` | 含单位类型、包围盒、中心点、模型预设 ID |
| 特效单位 | `effectunit.csv` | `预览` | 特效类单位 |
| 渲染单位 | `renderunit.csv` | `预览` | 含模型预设 ID |
| 模型 | `model.csv` | `图片` | 场景模型与道具 |
| 图片 / 图标 | `image.csv` | `图片` | 2D 图片、头像、UI 图标 |
| 时装 | `fashion_suit.csv` / `fashion_parts.csv` / `fashion_part_suit.csv` / `fashion_accessory.csv` | `预览` | 套装 / 部件 / 部件套装 / 配饰 |
| 动画 | `animation.csv` | 无 | 官方未提供预览图，只能按名称判断 |
| 音频 | `audio.csv` | 无 | 官方未提供预览图，只能按名称判断 |

预览值有两种形式：

- `https://u5-creator.s3.game.163.com/manual/assets/...`：官方在线缩略图，直接下载或用支持读图的工具打开。
- `previews/<表名>/<编号>.png`：官方页内联 base64 图落盘后的本地副本，路径相对 `official-assets/`。

个别资源预览为空，表示官方页本身没有配图，不得臆造。

## 使用流程

1. 先按关键词在对应 CSV 里筛名称，得到候选 `<编号>` 与 `<预览>`。
2. **打开预览图确认**：形态、颜色、风格、尺寸感是否符合需求；有读图能力就直接读图，外链先下载到临时目录再读。
3. 预览符合再使用该编号（`official://<type>/<id>`、模型预设 ID、图片 ID 等）；预览为空时改用名称/类型判断，并明确告知用户"该资源官方无预览"。
4. 预览只用于初筛；最终效果以场景/试玩实拍为准（`$CLI screenshot game` 或 `eggy-shot`，见 [截屏通道选择](tooling.md#截屏通道选择)）。

## 边界

- CSV 里没有的编号不要使用，也不要根据旧示例补造 ID。
- 不要用同名资源的不同编号互相替代；外观可能不同。
- 目标环境缺少 `official-assets/`（例如只拷了 `SKILL.md` 与部分 `references/`）时跳过本流程，改用知识库检索（`$CLI docs search ... --docset asset`）并说明未做预览确认。
