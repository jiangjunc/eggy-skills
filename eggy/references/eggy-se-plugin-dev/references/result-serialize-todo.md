# 返回值序列化 TODO

## 用途

跟踪 `PluginInterface._convert_result`（位于 `editor/editor_new/view/webview/ugc_plugin/UGCPluginWindow.py`）尚未覆盖的后端类型，以及由此引申的下游 API 文档同步任务。本文件与 [`type-mapping.md`](type-mapping.md) 的「返回值序列化（result 部分）」章节配套：

- `type-mapping.md` 描述**已覆盖**的 5 类分支 + 前端可见结构 + 防御性判断
- 本文件登记**未覆盖**类型 + 关联 API 文档的修订项 + 何时必须更新本文件

新增一个 `_convert_result` 分支后，必须把对应条目从下方"未覆盖类型清单"移除，并同步更新 `type-mapping.md` 与相关 cheatsheet 的"返回值/Returns"列。

---

## 未覆盖类型清单

`_convert_result` 当前未显式处理下列类型，前端拿到的结构由 QWebChannel 默认 JSON 序列化决定，可能与文档预期不一致。

| 类型名 | 典型来源 API | 影响范围 | 状态 |
|-------|------------|---------|------|
| `Fix32` | 任何返回定点数的 `Vector3` 元素或 Float 字段 | 前端拿到的可能是浮点近似值，与底层定点表现不一致 | TBD（待补全 `_convert_result` 分支） |

> 占位条目：实际遇到未覆盖类型时（如自定义 `Edit*` 类、`UnitData` 等），按上表格式追加新行，写明来源 API + 影响范围 + 状态。

---

## 文档同步 Todo

下列 API 参考文档的"返回值/Returns"列尚未与 `_convert_result` 实际行为对齐，未来扩展类型分支时需要批量修订。

| 文档 | 路径 | 待修订内容 |
|------|------|-----------|
| EditorAPI - 全量 | `references/editor-api-se.md` | 返回值列描述的是后端 Python 类型，应同步标注前端可见 JSON 结构 |
| EditorAPI - cheatsheet | `references/editor-api-se-cheatsheet.md` | 同上，速查表的"返回类型"列需要与 type-mapping.md 一致 |

> 当前 `_convert_result` 仅覆盖 5 类分支，先把上表登记为整体修订项；待覆盖范围进一步扩展（如 `Fix32`、`EditCreature` 等）后再开专项 change 集中刷新。

---

## 更新触发条件

修改 `PluginInterface._convert_result` 时（包括但不限于以下场景），必须同步更新本文件 + `type-mapping.md` + 2 份 editor-api 文档的返回值列：

1. **新增类型分支**（如 `elif isinstance(result, Fix32): ...`）：把该类型从"未覆盖类型清单"移除，在 `type-mapping.md` 的「当前覆盖范围」小节追加新行 + 示例
2. **修改已有分支转换逻辑**（如 `Vector3` 改成对象格式）：更新 `type-mapping.md` 的映射表 + 示例 + 限制说明
3. **删除已有分支**（极少见）：在本文件标注并说明影响，前端代码可能需要兼容性处理
4. **Python 3 升级**：`iteritems()` → `items()`，本文件添加 Py3 兼容备忘条目，行为无变化时不影响文档

更新流程建议：

```
修改 _convert_result
  ↓
更新 result-serialize-todo.md（清单条目）
  ↓
更新 type-mapping.md（覆盖范围 + 示例 + 限制）
  ↓
评估是否需同步刷新 editor-api-se.md / editor-api-se-cheatsheet.md
  ↓
若涉及前端契约变更，同步刷新 ugc-plugin.mdc rule
```

---

## 相关文档

- [`type-mapping.md`](type-mapping.md) — 已覆盖类型的详细映射、示例、限制
- [`editor-api-se.md`](editor-api-se.md) / [`editor-api-se-cheatsheet.md`](editor-api-se-cheatsheet.md) — EditorAPI 全量与速查
- `H:/agentic-coding/.codemaker/rules/ugc-plugin.mdc` — UGC 插件开发 rule，含「后端返回值序列化」简述
