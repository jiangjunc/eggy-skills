---
name: eggy-se-plugin-dev
description: |
  蛋仔派对 UGC 插件（H5）开发技能。提供基于 PyQt5 WebChannel 的 H5 插件前后端通信、编辑器 API 调用和 Lua 脚本执行的开发指导。

  使用场景：
  - 创建 UGC 插件前端界面（HTML/CSS/JS）
  - 通过 WebChannel 调用编辑器 API（runEditorAPI）
  - 执行 Lua 脚本（runLuaScript）
  - 实现插件页面导航和多页面管理
  - 用户提到"UGC"、"插件"、"plugin"、"H5 插件"、"WebChannel"等关键词时
  - 帧同步（fs）或状态同步（SE）编辑时 API 查询
---

# UGC 插件（H5）开发指南

## 目录

- [核心规范](#核心规范) · [核心原则](#核心原则) · [开发工作流](#开发工作流)
- [代码模板库](#代码模板库) · [常用 API 速查](#常用-api-速查) · [参考文档](#参考文档)

按需跳读；写代码时优先复制模板库里的封装，不要自创调用方式。

## 核心规范
[规范文档](references/rules.md)

## 核心原则

### 1. API 层级与模式边界（必须!）

- 当前官方公开 Editor Lua API 以 `editor:GetService("World"|"Selection"|"Publish"|...)` 为入口。能用公开服务完成的操作优先用公开服务。
- `window.backend.runEditorAPI(name, args, callback)` 是 UGC 插件宿主暴露的兼容桥，方法名来自当前编辑器模式下的 `EditorAPI` 对象，不等同于官网的服务方法清单。
- FS 与 SE 的 `EditorAPI` 方法集合不同。`create_obstacle`、`get_all_unit_ids`、`query_unit_ids` 属于本仓库 FS 快照，在当前 SE 实例中为 `nil`，不得作为跨模式示例。
- 直接运行 Lua 时全局入口是 `EditorAPI`；不要生成并不存在的 `StateSyncEditorApi` / `FrameSyncEditorApi` 全局变量。
- 调用前先选对模式，并对关键方法做目标版本能力验证；失败必须进入回退或明确报错。

### 2. Chrome 77 兼容性（必须!）

UGC 插件运行在 **Chrome 77.0.3865.129** 内核中，许多现代 JS/CSS 特性不可用。

- **禁止使用**：可选链 `?.`、空值合并 `??`、`replaceAll`、`Array.at()`、CSS `gap`（Flex）、`clamp()`、`:has()` 等
- 详细速查表见 [Chrome 77 兼容性参考](references/chrome77-compat.md)

### 3. WebChannel 异步回调模式（必须!）

默认规则：WebChannel 后端 RPC **必须使用回调函数**，不能同步调用或直接 `await`。
已明确标注为 thenable/Promise 的接口是例外，例如 `backend.getPluginId()`；浏览器直连远端服务的 `fetchWithTimeout(...)` 不经过 WebChannel，也可使用 `async/await`。

```javascript
// ✅ 正确：回调模式
window.backend.runEditorAPI('get_all_eui_node_ids', [], function(result) {
    if (result && result.success === true) {
        console.log('数据:', result.result);
    } else {
        console.error('错误:', result ? result.error : '未知错误');
    }
});

// ❌ 错误：同步调用返回 undefined
var result = window.backend.runEditorAPI('get_all_eui_node_ids', []);

// ❌ 错误：runEditorAPI 不是 Promise，不可 await
var result = await window.backend.runEditorAPI('get_all_eui_node_ids', []);
```

### 4. 全局 backend 对象与 backendReady 事件

框架会自动注入 `qwebchannel.js` 并初始化 WebChannel，完成后设置 `window.backend` 并派发 `backendReady` 事件。前端 **不需要** 手动引入 `qwebchannel.js`，也 **不需要** 手动调用 `new QWebChannel(...)`。

```javascript
// ✅ 推荐：监听 backendReady 事件
document.addEventListener('backendReady', function() {
    // window.backend 已可用
    init();
});

// ⚠️ 兼容性写法（页面脚本可能在事件之后运行）
if (window.backend) {
    init();
} else {
    document.addEventListener('backendReady', function() { init(); });
}
```

## 开发工作流

### 步骤 1：创建插件目录结构

标准文件结构：

```
my_plugin/
├── config.json        # 插件配置文件（必须）
└── index.html         # 前端界面（入口文件）
```

> `qwebchannel.js` 不再需要手动放置，框架自动注入。

### 步骤 2：编写配置文件

在插件目录下创建 `config.json`，声明插件元数据和窗口配置：

```json
{
    "name": "我的插件",
    "version": "1.0.0",
    "description": "插件功能描述",
    "category": "default",
    "entry": "index.html",
    "ui": {
        "window_title": "我的插件窗口",
        "is_docked": false,
        "size": [1024, 768]
    }
}
```

**必填字段**：`name`、`version`、`entry`（相对路径）
**选填字段**：`description`、`category`、`ui.window_title`、`ui.is_docked`、`ui.size`（均有默认值）

> 完整字段规范详见 [config.json 规范](references/config-schema.md)

### 步骤 3：监听 backendReady 事件

框架会自动注入 `qwebchannel.js` 并初始化 WebChannel，前端只需监听 `backendReady` 事件：

```html
<!DOCTYPE html>
<html>
<head>
    <title>我的 UGC 插件</title>
</head>
<body>
    <div id="app">
        <!-- 插件界面内容 -->
    </div>

    <script>
        // 监听框架自动注入完成事件
        document.addEventListener('backendReady', function() {
            console.log('后端连接成功');
            init();
        });

        function init() {
            // window.backend 已可用，开始业务逻辑
        }
    </script>
</body>
</html>
```

### 步骤 4：调用编辑器 API

通过 `runEditorAPI` 统一调用编辑器 API：

```javascript
// 调用模式：window.backend.runEditorAPI(apiName, argsArray, callback)
window.backend.runEditorAPI('get_all_eui_node_ids', [], function(result) {
    if (result && result.success === true) {
        console.log('EUI 节点:', result.result);
    } else {
        console.error('查询失败:', result ? result.error : '未知错误');
    }
});
```

- API 参考详见 [API 参考文档](references/api-reference.md)
- 类型映射详见 [类型映射参考](references/type-mapping.md)

### 步骤 5：处理返回结果与错误

统一的错误处理模式：

```javascript
function callAPI(apiName, args, elementId) {
    try {
        window.backend.runEditorAPI(apiName, args, function(result) {
            if (result && result.success === true) {
                showResult(elementId, '成功: ' + JSON.stringify(result.result), false);
            } else {
                var errorMsg = result ? result.error : '未知错误';
                showResult(elementId, '失败: ' + errorMsg, true);
            }
        });
    } catch (e) {
        console.error('调用异常:', e);
        showResult(elementId, '异常: ' + e.message, true);
    }
}
```

### 步骤 6：页面导航（多页面管理）

使用 `navigateTo` 在同一窗口内切换页面：

```javascript
// 切换到指定 HTML 文件
window.backend.navigateTo('/absolute/path/to/page.html', function(result) {
    if (result && result.success === true) {
        console.log('页面切换成功');
    }
});

// 列出同目录下所有 HTML 文件
window.backend.listHtmlFiles(function(result) {
    if (result && result.success === true) {
        var files = result.result; // [{name: 'index.html', path: '/abs/path/index.html'}, ...]
        files.forEach(function(file) {
            console.log(file.name, file.path);
        });
    }
});
```

### 步骤 7：UI 交互与反馈

提供用户反馈的基础模式：

```javascript
// 通用结果显示函数
function showResult(elementId, message, isError) {
    var resultDiv = document.getElementById(elementId);
    if (!resultDiv) return;
    resultDiv.style.display = 'block';
    resultDiv.className = isError ? 'result error' : 'result';
    resultDiv.textContent = typeof message === 'object'
        ? JSON.stringify(message, null, 2)
        : message;
}

// 输入验证示例
function validateAndCall() {
    var value = document.getElementById('inputField').value;
    if (!value) {
        showResult('resultDiv', '请输入有效值！', true);
        return;
    }
    callAPI('some_api', [value], 'resultDiv');
}
```

### 步骤 8：远端服务器通信（fetch 直连）

当插件需要从外部 HTTP 服务拉取数据（而非调用编辑器 API）时，可以跳过 QWebChannel，直接使用 `fetch`：

```javascript
// 直接 fetch 远端 API（不经过 QWebChannel）
const response = await fetchWithTimeout('https://api.example.com/data', { method: 'GET' });
const data = await response.json();
```

**何时使用 fetch 直连：**
- 从外部服务器拉取资产列表、配置数据
- 向远端 API 提交表单或上报数据
- 访问第三方公开 API

**何时使用 QWebChannel：**
- 调用编辑器 API（创建组件、查询单位等）
- 执行 Lua 脚本
- 需要访问本地文件系统

> ⚠️ **CORS 限制**：`file://` 下 Origin 为 `"null"`，远端服务器必须 `Access-Control-Allow-Origin: *`。
> ⚠️ **超时**：Chrome 77 fetch 无原生 timeout，必须用 `AbortController` + `setTimeout`。
> 详见下方代码模板：`fetchWithTimeout`、`doFetch`、`classifyError`。

### 步骤 9：模型 / 特效预览窗口

当插件需要在 Canvas 中实时预览游戏引擎渲染的模型或特效时，本技能的 `lib/model_preview/` 下预置了一套**参考库资产**：`orbit-camera.js`（黑盒库，封装帧流接收与轨道相机节流）+ `index.html`（可裁剪的完整参考页）。推荐直接引用 js 库、按需裁剪 html；需要"静态一帧"或"自写 3D 管线"等非常规场景时才绕过本库。

**最小起步代码**（fs 与 se 都支持的接口；完整版见 [预览系统参考 §8](references/preview-system.md#8-最小起步代码)）：

```html
<!-- my_plugin/index.html -->
<script src="./orbit-camera.js"></script>
<canvas id="preview-canvas" width="512" height="512" tabindex="0"></canvas>
<button onclick="previewModel()">预览</button>

<script>
  var backend = null, orbit = null;
  var MODEL_PATH = 'char/danzai01_lod/danzai01_lod.gim';

  document.addEventListener('backendReady', onReady);
  if (window.backend) onReady();

  async function onReady() {
    backend = window.backend;
    var pluginId = await backend.getPluginId();
    orbit = new OrbitCamera(document.getElementById('preview-canvas'), backend, pluginId);
    orbit.init();
    await orbit.initScene();
    window.addEventListener('beforeunload', function() { if (orbit) orbit.destroy(); });
  }

  function previewModel() {
    var ctrlId = orbit.getControllerId();
    backend.runEditorAPI('preview_model', [ctrlId, MODEL_PATH, 0, 0, 0], function(r) {
      if (r && r.success === true) {
        orbit.reset();
        orbit.startStream(512, 512);
      }
    });
  }
</script>
```

**复杂场景请查 [`references/preview-system.md`](references/preview-system.md)**，包括但不限于：

- 📡 **多预览区共存**：同一插件需要多个 Canvas 同时预览不同模型（用不同 `sub_id` 区分）
- 🎬 **动画播放控制**：需要播放 / 暂停 / 跳帧动画（SE 独有的动画 6 件套）
- 🖱️ **自定义鼠标键位**：当前"左键平移 / 右键旋转"不符合需求，想切换成"左键旋转 / 右键平移"
- 🛠️ **自写 js 不用 OrbitCamera**：场景特殊（如仅要静态截图、自定义渲染逻辑），直接用 `runEditorAPI` + `backendSignal` 搭建

预览系统依赖两个已登记的 PluginInterface 扩展接口：[`getPluginId`](references/api-reference.md#getpluginid) 与 [`backendSignal`](references/api-reference.md#backendsignal)（下方"常用 API 速查"与"参考文档"表格已追加）。

### 步骤 10：本地文件系统访问

当插件需要"用户选目录 → 列出目录里的文件 → 批量处理"时（如批量上传图片资产、批量导入模型、批量替换贴图），用 `backend.pickDirectory` + `backend.listDirectoryFiles` 这一组 PluginInterface 方法。它们绕开 QtWebEngine 5.14.2 沙箱中 `<input type="file" webkitdirectory>` 拿不到绝对路径的限制，由后端 `QFileDialog` 弹窗 + `os.listdir` 直接给出绝对路径。

**最小起步代码**（"选目录 + 列出图片 + 显示"完整链路）：

```html
<button onclick="pickAndScan()">选择图片目录</button>
<ul id="file-list"></ul>

<script>
function pickAndScan() {
    window.backend.pickDirectory('选择图片目录', function(r1) {
        if (!r1 || r1.success !== true) {
            alert(r1 ? r1.error : '取消选择');
            return;
        }
        var dirPath = r1.result;  // 绝对路径，已用 / 分隔

        window.backend.listDirectoryFiles(
            dirPath, ['.png', '.jpg', '.jpeg'],
            function(r2) {
                if (!r2 || r2.success !== true) {
                    alert('列目录失败: ' + (r2 ? r2.error : '未知错误'));
                    return;
                }
                var ul = document.getElementById('file-list');
                ul.innerHTML = '';
                r2.result.forEach(function(f) {
                    var li = document.createElement('li');
                    li.textContent = f.name + ' (' + f.size + 'B) → ' + f.path;
                    ul.appendChild(li);
                });
                // 后续直接用 r2.result[i].path 作为绝对路径调上传/导入 API
            }
        );
    });
}
</script>
```

**何时使用**：

- ✅ **批量上传图片资产**：用户选 `D:/my_images` → 列出全部 png/jpg → 逐个传给 `custom_file_upload_picture(absolute_path, nick_name)`
- ✅ **批量导入模型 / 替换贴图 / 音频上传**：所有"用户提供本地目录、对每个文件调一次后端 API"的场景
- ✅ **任何无法预先硬编码路径的本地批量处理**

**与其他能力的边界**：

- ❌ **远端 HTTP 资源**：用 [步骤 8 的 fetch 直连](#步骤-8远端服务器通信fetch-直连)，不要用本组接口
- ❌ **同插件目录的 HTML 文件**：用 [`listHtmlFiles`](references/api-reference.md#listhtmlfiles)（专门为同目录 HTML 优化）
- ❌ **递归子目录**：本 change 范围内 `listDirectoryFiles` 只列当前目录，子目录静默跳过；若需递归请等待后续扩展或自行多次调用

> ⚠️ **隐私提醒**：返回的绝对路径含用户名（如 `D:/Users/张三/...`），写日志或分享时注意脱敏。
> 完整契约（参数语义、返回字段、错误情况、扩展名匹配规则）详见 [`api-reference.md`](references/api-reference.md#pickdirectory) 的 `pickDirectory` 与 `listDirectoryFiles` 两节。

## 代码模板库

### backendReady 事件监听模板

```javascript
// 推荐写法：监听框架自动派发的 backendReady 事件
document.addEventListener('backendReady', function() {
    console.log('后端连接成功');
    onBackendReady();
});

function onBackendReady() {
    // window.backend 已可用，在此处执行初始化操作
}
```

```javascript
// 兼容写法：处理脚本可能在事件之后运行的情况
if (window.backend) {
    onBackendReady();
} else {
    document.addEventListener('backendReady', function() { onBackendReady(); });
}
```

### runEditorAPI 通用封装

```javascript
/**
 * 调用编辑器 API 的通用封装
 * @param {string} apiName - API 方法名
 * @param {Array} args - 参数数组
 * @param {function} onSuccess - 成功回调 function(data)
 * @param {function} onError - 失败回调 function(errorMsg)
 */
function callEditorAPI(apiName, args, onSuccess, onError) {
    if (!window.backend) {
        if (onError) onError('后端未连接');
        return;
    }
    try {
        window.backend.runEditorAPI(apiName, args, function(result) {
            if (result && result.success === true) {
                if (onSuccess) onSuccess(result.result);
            } else {
                var msg = result ? result.error : '未知错误';
                if (onError) onError(msg);
            }
        });
    } catch (e) {
        if (onError) onError('调用异常: ' + e.message);
    }
}

// 使用示例
callEditorAPI('get_all_eui_node_ids', [],
    function(nodes) { console.log('EUI 节点:', nodes); },
    function(err) { console.error('获取失败:', err); }
);
```

### runLuaScript 调用模板

```javascript
function executeLuaScript(path, resultElementId) {
    if (!path) {
        showResult(resultElementId, '请输入脚本路径', true);
        return;
    }
    try {
        window.backend.runLuaScript(path, function(result) {
            var isError = !result || result.indexOf('Error') !== -1 || result === 'fail';
            showResult(resultElementId, '执行结果: ' + result, isError);
        });
    } catch (e) {
        showResult(resultElementId, '执行异常: ' + e.message, true);
    }
}
```

### showResult 展示函数

```javascript
function showResult(elementId, message, isError) {
    if (typeof isError === 'undefined') isError = false;
    var div = document.getElementById(elementId);
    if (!div) return;
    div.style.display = 'block';
    div.className = isError ? 'result error' : 'result';
    div.textContent = typeof message === 'object'
        ? JSON.stringify(message, null, 2) : message;
}
```

### 错误处理包装函数

```javascript
function safeCall(fn) {
    try {
        fn();
    } catch (e) {
        console.error('操作失败:', e);
        alert('操作失败: ' + e.message);
    }
}

// 使用示例
safeCall(function() {
    window.backend.runEditorAPI('get_all_eui_node_ids', [], function(result) {
        // 处理结果
    });
});
```

### navigateTo 页面导航函数

```javascript
function navigateToPage(path) {
    if (!path) return;
    window.backend.navigateTo(path, function(result) {
        if (result && result.success === true) {
            console.log('页面切换成功');
        } else {
            console.error('页面切换失败:', result ? result.error : '未知错误');
        }
    });
}
```

### fetchWithTimeout 超时封装模板

```javascript
/**
 * 带超时的 fetch 封装（Chrome 77 兼容）
 * 使用 AbortController + setTimeout 实现（Chrome 66+ 支持）
 * @param {string} url - 请求 URL
 * @param {object} options - fetch 选项（method, headers, body 等）
 * @param {number} timeout - 超时毫秒数，默认 10000
 * @returns {Promise<Response>}
 */
const fetchWithTimeout = (url, options, timeout) => {
    if (timeout === undefined) timeout = 10000;
    const controller = new AbortController();
    const fetchOptions = Object.assign({}, options, { signal: controller.signal });
    const timeoutId = setTimeout(() => controller.abort(), timeout);
    return fetch(url, fetchOptions).then((response) => {
        clearTimeout(timeoutId);
        return response;
    }).catch((err) => {
        clearTimeout(timeoutId);
        throw err;
    });
};
```

### doFetch 完整请求流程模板

```javascript
/**
 * 执行 fetch 并处理完整的响应/错误流程
 * @param {string} url - 请求 URL
 * @param {object} options - fetch options
 * @param {string} resultId - 结果容器 DOM id
 */
const doFetch = async (url, options, resultId) => {
    showLoading(resultId);
    try {
        const response = await fetchWithTimeout(url, options);

        // HTTP 状态码错误（4xx / 5xx）
        if (!response.ok) {
            let bodyText = '';
            try { bodyText = await response.text(); } catch (e) { /* ignore */ }
            showResult(resultId,
                '[HTTP ' + response.status + ' ' + response.statusText + ']\n' + bodyText, true);
            return;
        }

        // 尝试解析 JSON
        const text = await response.text();
        let data;
        try {
            data = JSON.parse(text);
        } catch (parseErr) {
            showResult(resultId,
                '[JSON 解析错误] 响应不是有效 JSON。\n\n原始响应:\n' + text, true);
            return;
        }

        showResult(resultId, data, false);
    } catch (err) {
        showResult(resultId, classifyError(err), true);
    }
};
```

### classifyError 错误分类模板

```javascript
/**
 * 对 fetch 错误进行分类，返回可读的错误描述
 * @param {Error} err - 捕获到的错误对象
 * @returns {string} 可读的错误提示
 */
const classifyError = (err) => {
    // AbortError: 请求被 AbortController 取消（超时）
    if (err.name === 'AbortError') {
        return '[超时] 请求超时，已自动取消。请检查网络或目标服务器是否可达。';
    }
    // TypeError: 通常是网络层错误（DNS 失败、网络断开、CORS 阻止）
    if (err.name === 'TypeError') {
        const msg = err.message || '';
        if (msg.toLowerCase().indexOf('failed to fetch') !== -1) {
            return '[网络/CORS 错误] 请求失败。可能原因：\n'
                 + '  1. 网络不可达\n'
                 + '  2. 目标服务器未设置 Access-Control-Allow-Origin: *\n'
                 + '  3. URL 格式不正确\n'
                 + '原始错误: ' + msg;
        }
        return '[网络错误] ' + msg;
    }
    // SyntaxError: JSON 解析失败
    if (err.name === 'SyntaxError') {
        return '[JSON 解析错误] 服务器返回的内容不是有效的 JSON。\n原始错误: ' + err.message;
    }
    return '[错误] ' + (err.message || String(err));
};
```

### config.json 完整模板

```json
{
    "name": "插件名称",
    "version": "1.0.0",
    "description": "插件功能描述",
    "category": "default",
    "entry": "index.html",
    "ui": {
        "window_title": "插件窗口标题",
        "is_docked": false,
        "size": [1024, 768]
    }
}
```

### config.json 最简模板（仅必填字段）

```json
{
    "name": "插件名称",
    "version": "1.0.0",
    "entry": "index.html"
}
```

## 常用 API 速查

| 方法 | 前端调用 | 参数 | 返回格式 |
|------|---------|------|---------|
| **调用编辑器 API** | `backend.runEditorAPI(name, args, cb)` | `name`: API 方法名, `args`: 参数数组 | `{success, result/error}` |
| **执行 Lua 脚本** | `backend.runLuaScript(path, cb)` | `path`: 脚本文件绝对路径 | 字符串: `"ok"` / `"fail"` / `"Error: ..."` |
| **页面导航** | `backend.navigateTo(path, cb)` | `path`: HTML 文件绝对路径 | `{success, error?}` |
| **列出 HTML 文件** | `backend.listHtmlFiles(cb)` | 无参数 | `{success, result: [{name, path}]}` |
| **测试连接** | `backend.testConnection(cb)` | 无参数 | `{success, message}` |
| **获取插件 ID** | `await backend.getPluginId()` / `backend.getPluginId(cb)` | 无参数 | `string`（形如 `'plugin_xxx'`，预览系统必用） |
| **后端推送信号** | `backend.backendSignal.connect(cb)` / `.disconnect(cb)` | `cb(payload)` 收 `{method, plugin_id, sub_id, data}`；**MUST 按 plugin_id/sub_id 过滤** | Qt signal，不是方法 |
| **选目录对话框** | `backend.pickDirectory(title, cb)` | `title`: 对话框标题（可省略） | `{success, result: '<absolute_path>'}` 或 `{success: false, error}` |
| **列目录文件** | `backend.listDirectoryFiles(dir, exts, cb)` | `dir`: 目录绝对路径, `exts`: 扩展名数组（`null`/空数组不过滤；大小写不敏感、容忍无前导点） | `{success, result: [{name, path, size}]}` |
| **远端 fetch（直连）** | `fetchWithTimeout(url, options, timeout)` | `url`: 远端 URL, `options`: fetch 选项 | `Promise<Response>`（需自行解析） |

> 完整 API 文档详见 [API 参考](references/api-reference.md)。远端通信模板详见上方 `fetchWithTimeout` / `doFetch` / `classifyError` 代码模板。

## 参考文档

| 文档 | 内容 |
|------|------|
| [系统架构](references/architecture.md) | 前后端架构、通信机制、初始化流程 |
| [API 参考](references/api-reference.md) | PluginInterface 方法与信号的完整文档 |
| [类型映射](references/type-mapping.md) | 前后端类型转换规则与注意事项 |
| [Chrome 77 兼容性](references/chrome77-compat.md) | 不支持特性速查表与替代方案 |
| [示例插件解析](references/sample-plugin.md) | 示例插件代码模式提取 |
| [config.json 规范](references/config-schema.md) | 配置文件字段规范、校验规则、加载流程 |
| [预览系统参考](references/preview-system.md) | 模型/特效预览系统的集成指南与生命周期（含 OrbitCamera 库与三种集成模式） |
| [编辑时 API（状态同步 se）](references/editor-api-se.md) | 插件兼容桥的状态同步版本接口清单；直接 Lua 入口仍为 `EditorAPI` |
| [返回值序列化 TODO](references/result-serialize-todo.md) | 返回值序列化未覆盖类型与文档同步跟踪 |
