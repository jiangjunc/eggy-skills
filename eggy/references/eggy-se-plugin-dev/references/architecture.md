# UGC 插件系统架构

## 架构概览

```
┌──────────────────────────────────────────────────────────────────┐
│                Eggitor H5 Plugin Architecture                    │
├──────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌─────────────┐    QWebChannel     ┌──────────────────────┐     │
│  │   Frontend  │ ◄──────────────►   │     Backend          │     │
│  │  (HTML/JS)  │                    │   (Python/PyQt5)     │     │
│  └──┬──────┬───┘                    └──────────────────────┘     │
│     │      │                                  │                   │
│     │      │ fetch()                          ▼                   │
│     │      ▼                        ┌──────────────────────┐     │
│     │ ┌──────────────┐              │  Editor API Layer    │     │
│     │ │Remote Server │              │  Type Conversion     │     │
│     │ │ (HTTP API)   │              │  Lua Script Engine   │     │
│     │ └──────────────┘              └──────────────────────┘     │
│     ▼                                        │                    │
│  ┌─────────────┐                             ▼                    │
│  │ UI Controls │                   ┌──────────────────────┐      │
│  │ Error       │                   │   Game Engine Core   │      │
│  │ Handling    │                   │   (apis, libs,       │      │
│  └─────────────┘                   │     sdk ...)         │      │
│                                    └──────────────────────┘      │
└──────────────────────────────────────────────────────────────────┘
```

## 各层职责

### 前端层（Frontend）

- **技术栈**：HTML/CSS/JS，运行在 Chrome 77.0.3865.129 内核
- **职责**：
  - 插件 UI 界面渲染
  - 用户交互处理（按钮、输入框、表单等）
  - 通过 QWebChannel 向后端发送 API 调用请求
  - 接收并展示后端返回的结果

### 通信层（QWebChannel）

- **技术栈**：PyQt5 QWebChannel（`qwebchannel.js` + `QWebChannel` Python 类）
- **职责**：
  - 建立前端 JS 与后端 Python 之间的双向通信桥梁
  - 将 Python 对象（`PluginInterface`）暴露给 JS 作为 `window.backend`
  - 处理跨语言的数据序列化/反序列化
- **约束**：仅支持异步调用，前端默认必须使用回调函数接收结果；明确标注为 thenable/Promise 的接口除外

### 后端层（Backend）

- **技术栈**：Python / PyQt5
- **核心类**：
  - `PluginInterface(QObject)` — 提供所有前端可调用的后端方法
  - `UGCPluginWindow(QMainWindow)` — 管理插件窗口和 WebEngine
- **职责**：
  - 接收前端的 API 调用请求
  - 自动类型转换（JS 基础类型 → Python/游戏引擎类型）
  - 调用编辑器 API（`EditorAPI`）
  - 执行 Lua 脚本（通过 `framecore.lua`）
  - 管理页面导航

### 游戏引擎核心层（Game Engine Core）

- **职责**：提供底层游戏编辑器功能
- **包含**：EditorAPI（编辑器 API 集合）、Lua 脚本引擎、SDK 等

## PluginInterface 注册机制

`PluginInterface` 类继承自 `QObject`，使用 `@pyqtSlot` 装饰器声明 WebChannel 可调用的方法：

```python
class PluginInterface(QObject):
    @pyqtSlot(str, list, result='QVariant')
    def runEditorAPI(self, api_name, arg_list):
        """调用编辑器 API"""
        ...

    @pyqtSlot(str, result=str)
    def runLuaScript(self, path):
        """执行 Lua 脚本"""
        ...

    @pyqtSlot(str, result='QVariant')
    def navigateTo(self, path):
        """页面导航"""
        ...

    @pyqtSlot(result='QVariant')
    def listHtmlFiles(self):
        """列出同目录 HTML 文件"""
        ...

    @pyqtSlot(result='QVariant')
    def testConnection(self):
        """测试连接"""
        ...
```

注册过程在 `UGCPluginWindow.initWindow()` 中完成：

```python
self.channel = QWebChannel()
self.plugin_interface = PluginInterface(self.web_view, html_path)
self.channel.registerObject('backend', self.plugin_interface)
self.web_view.page().setWebChannel(self.channel)
```

注册后，前端通过 `channel.objects.backend` 即可访问所有 `@pyqtSlot` 方法。

## UGCPluginWindow 初始化流程

```
1. UGCPluginWindow.__init__(html_path, title)
   │
   ├─ 2. initWindow(html_path, title)
   │     │
   │     ├─ 创建 QWebEngineView (web_view)
   │     ├─ 创建 QWebChannel (channel)
   │     ├─ 创建 PluginInterface (plugin_interface)
   │     │     └─ 传入 web_view 和 html_path 引用
   │     │
   │     ├─ 注册 backend 对象到 WebChannel
   │     │     channel.registerObject('backend', plugin_interface)
   │     │
   │     ├─ 绑定 WebChannel 到 WebEngine 页面
   │     │     web_view.page().setWebChannel(channel)
   │     │
   │     ├─ 自动注入 qwebchannel.js（框架负责）
   │     │     _inject_qwebchannel_script()
   │     │     ├─ _ensure_qwebchannel_js()
   │     │     │     └─ 从 qwebchannel.py 的 QWEBCHANNEL_JS 常量生成 js 文件
   │     │     └─ 绑定 loadFinished → _on_load_finished
   │     │
   │     ├─ 加载入口 HTML 文件
   │     │     web_view.load(QUrl.fromLocalFile(html_path))
   │     │
   │     ├─ 设置窗口图标和标题
   │     └─ 设置窗口大小 (1024x768)
   │
   ├─ 3. 页面加载完成 → _on_load_finished(ok)
   │     │
   │     ├─ 动态创建 <script> 标签注入 qwebchannel.js
   │     ├─ 自动执行 new QWebChannel() 初始化
   │     ├─ 设置 window.backend = channel.objects.backend
   │     └─ 派发 document 'backendReady' 事件
   │
   └─ 前端监听 backendReady 事件即可使用 window.backend
```

> **前端适配要点**：前端 HTML **不需要** 手动 `<script src="qwebchannel.js">` 引入，也不需要手动 `new QWebChannel(...)`。框架在页面加载完成后自动完成注入和初始化，前端只需监听 `backendReady` 事件。

## 配置驱动加载流程

编辑器通过 `config.json` 配置文件自动发现和加载 UGC 插件：

```
1. discover_plugins(root_dir)
   │  扫描 editor/lib_ed/ugc_plugin/ 下所有一级子目录
   │
   ├─ 查找每个子目录中的 config.json
   │
   ├─ 对每个 config.json:
   │   └─ PluginConfig(config_path)
   │       ├─ json.load() → 读取配置
   │       ├─ 校验必填字段（name/version/entry）
   │       ├─ 填充选填字段默认值
   │       │   ├─ description → ""
   │       │   ├─ category → "default"
   │       │   ├─ ui.window_title → name
   │       │   ├─ ui.is_docked → False
   │       │   └─ ui.size → [1024, 768]
   │       ├─ 解析 entry 相对路径 → 绝对路径
   │       └─ 校验入口 HTML 文件存在性
   │
   └─ 返回 [PluginConfig, ...] 列表
       │
       ├─ register_plugin_menus(plugins)
       │   └─ 按 category 分组
       │       → {category: [PluginConfig, ...]}
       │       → 供编辑器菜单框架注册 UGC 子菜单
       │
       └─ 对每个插件:
           └─ UGCPluginWindow.from_config(config)
               ├─ cls(config.entry_path, config.ui_window_title)
               │   └─ 调用 initWindow() → 正常的窗口初始化流程
               └─ window.resize(config.ui_size)
                   └─ 覆盖默认的 1024x768 尺寸
```

**关键类和函数**（均在 `UGCPluginWindow.py` 中）：

| 名称 | 类型 | 职责 |
|------|------|------|
| `PluginConfig` | 类 | 解析 config.json，提供校验和默认值 |
| `discover_plugins(root_dir)` | 函数 | 扫描目录，返回 PluginConfig 列表 |
| `register_plugin_menus(plugins)` | 函数 | 按 category 分组，返回分组字典 |
| `UGCPluginWindow.from_config(config)` | 类方法 | 从配置创建窗口（向后兼容） |

## 远端服务器通信（fetch 直连）

除了通过 QWebChannel 调用编辑器 API，H5 前端也可以直接使用 `fetch` 与远端 HTTP 服务器通信。这是架构图中 `Frontend → Remote Server` 路径。

### 两条通信路径对比

| 路径 | 用途 | 通信方式 | 适用场景 |
|------|------|---------|---------|
| Frontend → Backend（QWebChannel） | 调用编辑器 API、执行 Lua 脚本 | 异步回调 | 创建/查询组件、页面导航、本地文件操作 |
| Frontend → Remote Server（fetch） | 访问外部 HTTP 服务 | Promise / async-await | 拉取远端数据、提交表单、调用第三方 API |

### 关键约束

1. **CORS**：页面以 `file://` 加载，Origin 为 `"null"`。远端服务器必须设置 `Access-Control-Allow-Origin: *`，否则请求被浏览器拦截。
2. **超时**：Chrome 77 的 `fetch` 无原生 `timeout` 选项，必须使用 `AbortController` + `setTimeout` 实现。
3. **错误分类**：fetch 错误分为 4 类——超时（`AbortError`）、网络/CORS（`TypeError`）、HTTP 状态码（4xx/5xx）、JSON 解析（`SyntaxError`）。

### 示例文件

| 文件 | 内容 |
|------|------|
| `editor/lib_ed/ugc_plugin/sample/server_communication_demo.html` | 远端通信完整示例（GET/POST/自定义请求/超时/错误处理） |

> 代码模板详见 SKILL.md 中的 `fetchWithTimeout`、`doFetch`、`classifyError` 模板。

## 关键文件路径

| 文件 | 用途 |
|------|------|
| `editor/editor_new/view/webview/ugc_plugin/UGCPluginWindow.py` | 后端框架（PluginInterface + PluginConfig + UGCPluginWindow + 自动注入逻辑） |
| `editor/editor_new/view/webview/ugc_plugin/qwebchannel.py` | qwebchannel.js 源码常量（`QWEBCHANNEL_JS`），供框架自动注入使用 |
| `editor/lib_ed/ugc_plugin/sample/index.html` | 示例插件前端 |
| `editor/lib_ed/ugc_plugin/sample/config.json` | 示例插件配置文件 |
| `custom/client/editor/editor_api/frame_sync/EdAPIDef.py` | 编辑器 API 定义 |
