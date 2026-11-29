# config.json 配置文件规范

UGC 插件通过 `config.json` 声明元数据和窗口配置。编辑器通过扫描插件目录下的 `config.json` 自动发现和加载插件。

---

## 字段规范总表

| 字段 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| `name` | string | ✅ | — | 插件名称，用于菜单项显示和标识 |
| `version` | string | ✅ | — | 语义化版本号（如 `"1.0.0"`） |
| `entry` | string | ✅ | — | 入口 HTML 文件的相对路径（相对于 config.json 所在目录） |
| `description` | string | ❌ | `""` | 插件简要描述 |
| `category` | string | ❌ | `"default"` | 一级菜单分类名，相同 category 的插件归入同一子菜单 |
| `ui` | object | ❌ | `{}` | 窗口 UI 配置对象 |
| `ui.window_title` | string | ❌ | 取 `name` 的值 | 窗口标题，允许与 name 不同 |
| `ui.is_docked` | boolean | ❌ | `false` | 是否以 dock 面板形式嵌入编辑器（`false` = 独立窗口） |
| `ui.size` | [int, int] | ❌ | `[1024, 768]` | 初始窗口尺寸 `[width, height]` |

---

## 字段详细说明

### `name`（必填）

插件的显示名称。用于：
- 编辑器 UGC 菜单中的菜单项文本
- `ui.window_title` 未指定时作为窗口标题的回退值

```json
"name": "地形编辑工具"
```

### `version`（必填）

语义化版本号字符串。推荐遵循 `major.minor.patch` 格式。

```json
"version": "1.2.0"
```

### `entry`（必填）

入口 HTML 文件的路径，**必须是相对路径**，相对于 `config.json` 所在目录。后端通过 `os.path.join(plugin_dir, entry)` 自动解析为绝对路径。

```json
// ✅ 正确：相对路径
"entry": "index.html"
"entry": "pages/main.html"

// ❌ 错误：绝对路径
"entry": "C:/plugins/my_plugin/index.html"
```

**校验行为**：如果解析后的绝对路径指向的文件不存在，插件被跳过并打印警告。

### `description`（选填）

插件的简要描述文本。缺省为空字符串。

```json
"description": "提供高级地形编辑功能"
```

### `category`（选填）

一级菜单分类名。`category` 相同的插件会被归入 UGC 菜单下的同一个子菜单。缺省为 `"default"`。

```json
"category": "地形工具"
```

菜单结构示例：
```
UGC
├── 地形工具
│   ├── 地形刷
│   └── 地形导入器
└── default
    └── UGC Eggitor Plugin
```

### `ui.window_title`（选填）

窗口标题栏文本。缺省时取顶层 `name` 字段的值。适用于 name 用于菜单标识、window_title 用于更详细窗口标题的场景。

```json
"ui": {
    "window_title": "地形编辑工具 v1.2"
}
```

### `ui.is_docked`（选填）

控制插件窗口模式。`false`（默认）为独立浮动窗口，`true` 为 dock 面板嵌入编辑器。

```json
"ui": {
    "is_docked": false
}
```

> 注：dock 模式的实际 UI 集成取决于编辑器主框架支持情况。

### `ui.size`（选填）

初始窗口尺寸，格式为 `[width, height]` 的两元素整数数组。缺省为 `[1024, 768]`。

```json
"ui": {
    "size": [800, 600]
}
```

**校验行为**：
- 值必须是长度为 2 的数组
- 元素必须可转为整数
- 类型错误时回退到默认值 `[1024, 768]` 并打印警告

---

## 校验规则与错误处理

`PluginConfig` 类在加载 config.json 时执行以下校验：

| 校验项 | 行为 |
|--------|------|
| JSON 解析失败 | 抛出 ValueError，插件被跳过 |
| 顶层不是 JSON 对象 | 抛出 ValueError，插件被跳过 |
| 缺少 name/version/entry | 抛出 ValueError，插件被跳过 |
| `ui` 不是对象 | 打印警告，使用默认 ui 值 |
| `ui.size` 格式错误 | 打印警告，回退到 `[1024, 768]` |
| entry 指向的文件不存在 | 打印警告（插件仍加载但运行时可能出错） |

所有校验错误都不会阻止其他插件的正常加载。

---

## 配置加载流程

```
1. discover_plugins(root_dir)
   │
   ├─ 扫描 root_dir 下所有一级子目录
   ├─ 查找每个子目录中的 config.json
   │
   ├─ 对每个 config.json:
   │   └─ PluginConfig(config_path)
   │       ├─ 读取 JSON → 校验必填字段
   │       ├─ 填充选填字段默认值
   │       ├─ 解析 entry → 绝对路径
   │       └─ 校验入口文件存在性
   │
   └─ 返回 [PluginConfig, ...] 列表
       │
       ├─ register_plugin_menus(plugins)
       │   └─ 按 category 分组 → {category: [PluginConfig, ...]}
       │
       └─ UGCPluginWindow.from_config(config)
           ├─ 使用 entry_path 加载 HTML
           ├─ 使用 ui_window_title 设置窗口标题
           └─ 使用 ui_size 设置窗口尺寸
```

---

## 完整示例

```json
{
    "name": "UGC Eggitor Plugin",
    "version": "1.0.0",
    "description": "Advanced editing tools",
    "category": "default",
    "entry": "index.html",
    "ui": {
        "window_title": "UGC Eggitor Plugin Window",
        "is_docked": false,
        "size": [1024, 768]
    }
}
```

## 最简示例（仅必填字段）

```json
{
    "name": "My Plugin",
    "version": "1.0.0",
    "entry": "index.html"
}
```

等效于：
```json
{
    "name": "My Plugin",
    "version": "1.0.0",
    "description": "",
    "category": "default",
    "entry": "index.html",
    "ui": {
        "window_title": "My Plugin",
        "is_docked": false,
        "size": [1024, 768]
    }
}
```