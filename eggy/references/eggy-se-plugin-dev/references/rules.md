# UGC 插件开发规则

## 🚨 API 模式边界

- 官网公开 Editor Lua API 以 `editor:GetService(...)` 为入口，优先使用。
- `backend.runEditorAPI` 是插件兼容桥，帧同步编辑器与状态同步编辑器暴露的方法不同；只能使用当前模式快照中存在、并经目标版本验证的方法。
- 直接 Lua 的兼容桥入口是 `EditorAPI`，不是 `StateSyncEditorApi` 或 `FrameSyncEditorApi`。
- `create_obstacle`、`get_all_unit_ids`、`query_unit_ids` 只在帧同步编辑器快照中存在，不得放进状态同步编辑器或跨模式模板。

---

## 🚨 Chrome 77 JavaScript 兼容性约束

UGC 插件运行在 **Chrome 77.0.3865.129** 内核（PyQt5 v5.14.2 QtWebEngine）。以下 JS 特性 **不可使用**：

| 不支持特性 | 替代方案 |
|-----------|---------|
| 可选链 `?.` | `&&` 短路或 `if` 判空 |
| 空值合并 `??` | `\|\|` 或三元运算符 |
| `Promise.allSettled` | `Promise.all` + `.catch` 包装 |
| `globalThis` | `window`（浏览器环境） |
| `String.replaceAll` | `str.split(search).join(replace)` 或 `str.replace(/pattern/g, replace)` |
| `Array.at()` | `arr[arr.length - 1]`（负索引场景） |
| `structuredClone` | `JSON.parse(JSON.stringify(obj))`（无循环引用时） |

```javascript
// ❌ 错误
var name = user?.profile?.name ?? 'Anonymous';
var text = str.replaceAll('-', '_');

// ✅ 正确
var name = (user && user.profile && user.profile.name) || 'Anonymous';
var text = str.split('-').join('_');
```

---

## 🚨 Chrome 77 CSS 兼容性约束

| 不支持特性 | 替代方案 |
|-----------|---------|
| `gap`（Flexbox） | `margin` 代替间距 |
| `clamp()` | `min-width` / `max-width` 组合 |
| `:is()` / `:where()` / `:has()` | 展开为多个选择器 |
| `aspect-ratio` | `padding-top` 百分比技巧 |
| Container Queries | Media Queries |
| CSS Nesting | 平铺书写或预处理器 |
| `@property` | CSS 变量 `var()` + JS 控制 |

> 💡 建议使用 `-webkit-` 前缀确保兼容：`display: -webkit-flex; display: flex;`

---

## 🚨 Chrome 77 Web API 限制

以下 Web API **不可使用**，需通过 WebChannel 调用后端实现替代：

- FileSystem Access API → 后端 Python 文件操作
- Navigation API → `navigateTo()` 页面导航
- Screen Wake Lock API → 不适用
- Trusted Types → 不适用

---

## 📋 远端服务器通信约束（fetch 直连模式）

UGC 插件的 H5 页面可直接使用 `fetch()` 与远端 HTTP 服务器通信，无需经过 QWebChannel。以下约束 **必须** 遵守。

### ⚠️ CORS 限制（file:// 环境）

页面以 `file://` 协议加载，请求 Origin 为 `"null"`。远端服务器 **必须** 设置 `Access-Control-Allow-Origin: *`，否则请求会被浏览器 CORS 策略拦截。

```javascript
// ⚠️ 只有 CORS 允许 * 的服务器才能访问
fetch('https://jsonplaceholder.typicode.com/posts/1')  // ✅ 该 API 允许 *
fetch('https://internal-api.example.com/data')          // ❌ 可能被 CORS 拦截
```

### ⚠️ 超时处理（AbortController + setTimeout）

Chrome 77 的 `fetch` **没有** 原生 `timeout` 选项，**必须** 使用 `AbortController` + `setTimeout` 实现超时：

```javascript
const fetchWithTimeout = (url, options, timeout) => {
    if (timeout === undefined) timeout = 10000;
    const controller = new AbortController();
    const fetchOptions = Object.assign({}, options, { signal: controller.signal });
    const timeoutId = setTimeout(() => controller.abort(), timeout);
    return fetch(url, fetchOptions).then((resp) => {
        clearTimeout(timeoutId);
        return resp;
    }).catch((err) => {
        clearTimeout(timeoutId);
        throw err;
    });
};
```

### ⚠️ 错误分类（4 类标准错误）

fetch 请求的错误 **必须** 按以下 4 类进行分类处理，不可静默忽略：

| 错误类型 | Error.name | 含义 | 处理方式 |
|---------|-----------|------|---------|
| 超时 | `AbortError` | AbortController 取消 | 提示"请求超时" |
| 网络/CORS | `TypeError` | 网络不可达或 CORS 拒绝 | 提示网络错误 + CORS 可能 |
| HTTP 错误 | — | `!response.ok`（4xx/5xx） | 显示状态码和状态文本 |
| JSON 解析 | `SyntaxError` | 响应非有效 JSON | 显示原始响应文本 |

---

## 🚨 WebChannel 异步调用约束

PyQt5 WebChannel **只支持异步调用**。默认情况下，后端 RPC **必须** 使用回调函数。
只有文档明确标注为 thenable/Promise 的接口可以 `await`，例如 `backend.getPluginId()`；直连远端 HTTP 的 `fetchWithTimeout(...)` 不经过 WebChannel，也可以使用 `async/await`。

```javascript
// ❌ 错误：同步调用，返回 undefined
var result = window.backend.runEditorAPI('get_all_eui_node_ids', []);

// ❌ 错误：runEditorAPI 不是 Promise，不可 await
var result = await window.backend.runEditorAPI('get_all_eui_node_ids', []);

// ✅ 正确：回调模式
window.backend.runEditorAPI('get_all_eui_node_ids', [], function(result) {
    if (result && result.success === true) {
        console.log('单位列表:', result.result);
    }
});

// ✅ 例外：getPluginId 已明确标注支持 await
var pluginId = await window.backend.getPluginId();
```

---

## 🚨 返回值严格判断

**必须** 使用 `=== true` 严格判断，不可使用 `==` 或 truthy 检查。

```javascript
// ❌ 错误
if (result.success) { ... }
if (result.success == true) { ... }

// ✅ 正确
if (result && result.success === true) {
    // 成功：使用 result.result
    var data = result.result;
} else {
    // 失败：使用 result.error
    var errorMsg = result ? result.error : '未知错误';
}
```

---

## 📋 前端参数传递规范

前端只需传递基础 JS 数据类型，后端自动完成目标类型转换：

| 前端类型 | 后端 EType | 传参示例 |
|---------|-----------|---------|
| `string` | Str/String | `'hello'` |
| `number`（整数） | Int/Int32 | `102818` |
| `number`（浮点） | Float/Fixed | `3.14` |
| `boolean` | Bool | `true` |
| `Array` | List/ListXXX | `[1, 2, 3]` |
| `Object` | Dict | `{type: 'house'}` |
| `[x, y, z]` | Vector3/Point3 | `[0.0, 2.0, 0.0]` |
| `null`/`undefined` | None | `null` |

```javascript
// 无参数 API 仍传空数组
window.backend.runEditorAPI('get_all_eui_node_ids', [], callback);

// 有参数 API 按对应模式快照中的签名组成数组
window.backend.runEditorAPI('log', ['Hello from Frontend'], callback);
```

### ⚠️ 类型转换注意事项

- JavaScript `undefined` → Python `None`
- 大数值可能精度丢失
- 循环引用对象无法序列化
- 中文字符串自动 UTF-8 编码转换

---

## 📋 WebChannel 自动注入与 backendReady 事件

框架会在页面加载完成后 **自动注入** `qwebchannel.js` 并初始化 WebChannel，前端 **不需要** 手动引入 `qwebchannel.js`，也 **不需要** 手动调用 `new QWebChannel(...)`。

前端通过监听 `backendReady` 事件获知 `window.backend` 已就绪：

```javascript
// ✅ 推荐：监听 backendReady 事件
document.addEventListener('backendReady', function() {
    console.log('后端连接成功');
    // window.backend 已可用，开始业务逻辑
    init();
});

// ⚠️ 如果页面脚本可能在 backendReady 之后才运行（如动态加载），需要兼容判断
if (window.backend) {
    init();
} else {
    document.addEventListener('backendReady', function() { init(); });
}
```

```javascript
// ❌ 不再需要以下写法
<script src="./qwebchannel.js"></script>  // 框架自动注入
new QWebChannel(qt.webChannelTransport, function(channel) { ... });  // 框架自动完成
```

---

## 📋 标准化返回格式

### runEditorAPI 返回格式（字典）

```javascript
// 成功
{ success: true, result: <data> }

// 失败
{ success: false, error: '<error message>' }
```

### runLuaScript 返回格式（字符串）

```javascript
// 成功
"ok"

// 失败
"fail"
"Error: <error message>"

// 文件不存在
"file does not exist"
```

```javascript
// 判断 runLuaScript 结果
window.backend.runLuaScript(path, function(result) {
    var isError = !result || result.indexOf('Error') !== -1 || result === 'fail';
    showResult('scriptResult', '结果: ' + result, isError);
});
```

---

## 📋 后端返回值序列化（result 部分）

`runEditorAPI` 成功回调中 `result.result` 字段经 `PluginInterface._convert_result` 递归序列化处理后才推送到前端，前端拿到的是已序列化的 **纯 JSON 数据结构**，不会出现 Python 原生对象。

| 后端类型 | 前端可见结构 | 关键转换说明 |
|---------|------------|------------|
| `dict` | plain object | 递归转换每个 value，键不变 |
| `list` | plain array | 递归转换每个元素 |
| `tuple` | array | `list(value)` 转为数组 |
| `Vector3` | `[x, y, z]` | `list(value)` 拉平为三元素数组 |
| `EditUnit`（含 `serialize`） | object | 调用 `instance.serialize()` 返回的字典 |

```javascript
// 示例：API 返回 Vector3(1, 2, 3)
window.backend.runEditorAPI('get_unit_position', [unitId], function(result) {
    if (result && result.success === true) {
        // result.result === [1, 2, 3]，不是 Vector3 对象
        var x = result.result[0], y = result.result[1], z = result.result[2];
    }
});
```

⚠️ 当前覆盖范围有限，未列出的复杂类型（如 `Fix32`、自定义对象）可能原样透传，前端 SHOULD 对 `result.result` 类型做防御性判断（`Array.isArray` / `typeof` / 字段存在性检查），不可假设结构。

> 📖 详细映射与示例见 `references/type-mapping.md` 的「返回值序列化（result 部分）」章节。

---

## 📋 config.json 配置文件规范

每个 UGC 插件目录 **必须** 包含 `config.json` 配置文件，编辑器通过它自动发现和加载插件。

### 必填字段

| 字段 | 类型 | 说明 |
|------|------|------|
| `name` | string | 插件名称，用于菜单项显示和标识 |
| `version` | string | 语义化版本号（如 `"1.0.0"`） |
| `entry` | string | 入口 HTML 文件的 **相对路径**（相对于 config.json 所在目录） |

> ⚠️ 缺少任意必填字段会导致插件加载失败并被跳过。

### 选填字段与默认值

| 字段 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `description` | string | `""` | 插件简要描述 |
| `category` | string | `"default"` | 一级菜单分类，相同 category 的插件归入同一子菜单 |
| `ui.window_title` | string | 取 `name` 的值 | 窗口标题 |
| `ui.is_docked` | boolean | `false` | 是否 dock 模式（`false` = 独立窗口） |
| `ui.size` | [int, int] | `[1024, 768]` | 初始窗口尺寸 `[width, height]` |

### entry 路径规则

- **必须** 使用相对路径，相对于 config.json 所在目录
- 后端自动解析为绝对路径
- 入口文件不存在时插件被跳过

### 完整示例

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
