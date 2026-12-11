# 示例插件代码解析

基于 `editor/lib_ed/ugc_plugin/sample/index.html` 提取的关键代码模式。

**示例插件文件位置**：`editor/lib_ed/ugc_plugin/sample/`

```
sample/
├── config.json        # 插件配置文件
├── index.html         # 测试界面
└── test.lua           # Lua 测试脚本
```

> `qwebchannel.js` 不再需要放置在插件目录中，框架自动注入。

---

## 模式 1：监听 backendReady 事件

```javascript
// 框架自动注入 qwebchannel.js 并初始化 WebChannel
// 前端只需监听 backendReady 事件
document.addEventListener('backendReady', function() {
    console.log('后端初始化成功');
    
    // 初始化完成后执行业务逻辑
    showResult('createResult', '后端连接成功！可以开始测试API调用。', false);
    loadHtmlFileList();  // 自动加载文件列表
});
```

**要点**：
- 框架在页面加载完成后自动注入 qwebchannel.js 并初始化 WebChannel
- 前端不需要 `<script src="qwebchannel.js">` 和 `new QWebChannel(...)`
- 监听 `backendReady` 事件后 `window.backend` 即可用
- 注册成功后可执行后续的初始化操作（如加载文件列表）
- 使用 `showResult` 给用户反馈连接状态

---

## 模式 2：两类编辑器通用的只读调用

```javascript
function getAllEuiNodes() {
    try {
        window.backend.runEditorAPI('get_all_eui_node_ids', [], function(result) {
            if (result && result.success === true) {
                var nodeIds = result.result || [];
                showResult('getAllResult', '找到 ' + nodeIds.length + ' 个 EUI 节点: ' + JSON.stringify(nodeIds), false);
            } else {
                showResult('getAllResult', '获取失败: ' + (result ? result.error : '未知错误'), true);
            }
        });
    } catch (e) {
        showResult('getAllResult', '调用失败: ' + e.message, true);
    }
}
```

**要点**：
- 无参数 API 传空数组 `[]`
- 返回数组结果用 `JSON.stringify` 展示
- `get_all_eui_node_ids` 在本仓库的帧同步编辑器和状态同步编辑器 API 快照中都存在，仍应在目标版本验证

---

## 模式 3：模式相关 API 必须显式分流

```javascript
function callModeSpecificApi(mode, apiName, args, callback) {
    var allowedByMode = {
        fs: {
            get_all_unit_ids: true,
            query_unit_ids: true,
            create_obstacle: true
        },
        se: {
            get_all_eui_node_ids: true,
            apply_asset_to_scene_cmd: true
        }
    };

    if (!allowedByMode[mode] || allowedByMode[mode][apiName] !== true) {
        callback({success: false, error: 'API not allowed for mode: ' + mode});
        return;
    }

    window.backend.runEditorAPI(apiName, args, callback);
}
```

**要点**：
- `create_obstacle` / `get_all_unit_ids` / `query_unit_ids` 是帧同步编辑器的快照方法，在当前状态同步编辑器实例中为 `nil`
- UI 或配置必须先明确模式，再开放对应能力
- 方法不在允许清单或运行时返回 `method not found` 时应停止，不自动换成同名猜测

---

## 模式 4：执行 Lua 脚本（runLuaScript）

```javascript
function runLuaScript() {
    var path = document.getElementById('pathInput').value;
    if (!path) {
        showResult('scriptResult', '请输入脚本路径！', true);
        return;
    }

    try {
        window.backend.runLuaScript(path, function(result) {
            showResult('scriptResult', '执行结果: ' + result,
                result.indexOf('Error') !== -1);
        });
    } catch (e) {
        showResult('scriptResult', '调用失败: ' + e.message, true);
    }
}
```

**要点**：
- `runLuaScript` 返回字符串，不是字典
- 通过 `indexOf('Error')` 判断是否失败
- 路径必须是绝对路径

---

## 模式 5：自定义 API 调用（callCustomAPI）

```javascript
function callCustomAPI() {
    var apiName = document.getElementById('customApiName').value;
    var argsStr = document.getElementById('customApiArgs').value;

    if (!apiName) {
        showResult('customResult', '请输入API方法名！', true);
        return;
    }

    // 解析 JSON 参数
    var args = [];
    try {
        args = JSON.parse(argsStr);
        if (!Array.isArray(args)) {
            args = [args];
        }
    } catch (e) {
        showResult('customResult', '参数JSON格式错误: ' + e.message, true);
        return;
    }

    try {
        window.backend.runEditorAPI(apiName, args, function(result) {
            if (result && result.success === true) {
                showResult('customResult', '调用成功: ' + JSON.stringify(result.result, null, 2), false);
            } else {
                showResult('customResult', '调用失败: ' + (result ? result.error : '未知错误'), true);
            }
        });
    } catch (e) {
        showResult('customResult', '调用异常: ' + e.message, true);
    }
}
```

**要点**：
- 支持动态 API 名称和 JSON 参数输入
- JSON 解析需额外 try-catch
- 非数组参数自动包装为数组

---

## 模式 6：页面导航（navigateTo）

```javascript
// 通过下拉框选择切换页面
function navigateBySelect() {
    var select = document.getElementById('htmlFileSelect');
    var path = select.value;
    if (!path) {
        showResult('navigateResult', '请选择一个HTML文件！', true);
        return;
    }

    try {
        window.backend.navigateTo(path, function(result) {
            if (result && result.success === true) {
                showResult('navigateResult', '页面切换成功，正在加载...', false);
            } else {
                showResult('navigateResult', '页面切换失败: ' + (result ? result.error : '未知错误'), true);
            }
        });
    } catch (e) {
        showResult('navigateResult', '调用失败: ' + e.message, true);
    }
}
```

---

## 模式 7：加载 HTML 文件列表（listHtmlFiles）

```javascript
function loadHtmlFileList() {
    try {
        window.backend.listHtmlFiles(function(result) {
            var select = document.getElementById('htmlFileSelect');
            select.innerHTML = '';
            
            if (result && result.success === true && result.result) {
                var files = result.result;
                if (files.length === 0) {
                    var opt = document.createElement('option');
                    opt.value = '';
                    opt.textContent = '当前目录无HTML文件';
                    select.appendChild(opt);
                } else {
                    for (var i = 0; i < files.length; i++) {
                        var opt = document.createElement('option');
                        opt.value = files[i].path;
                        opt.textContent = files[i].name;
                        select.appendChild(opt);
                    }
                }
            } else {
                var opt = document.createElement('option');
                opt.value = '';
                opt.textContent = '获取失败';
                select.appendChild(opt);
            }
        });
    } catch (e) {
        console.error('loadHtmlFileList错误:', e);
    }
}
```

**要点**：
- 在 WebChannel 初始化完成后自动调用
- 动态填充 `<select>` 下拉框
- 使用 `for` 循环（而非 `forEach`），兼容性更好
- 处理空列表和失败两种情况

---

## 通用模式：showResult 结果展示

```javascript
function showResult(elementId, message, isError) {
    if (typeof isError === 'undefined') isError = false;
    var resultDiv = document.getElementById(elementId);
    if (!resultDiv) return;
    resultDiv.style.display = 'block';
    resultDiv.className = isError ? 'result error' : 'result';
    resultDiv.textContent = typeof message === 'object'
        ? JSON.stringify(message, null, 2) : message;
}
```

**要点**：
- `isError` 参数有默认值处理
- 对象类型自动 JSON 格式化
- 通过 CSS class 切换成功/错误样式
- 结果区域默认隐藏，显示时设为 `display: block`

---

## 深色主题 CSS 模板

示例插件使用了深色主题，可直接复用的关键样式：

```css
body {
    font-family: Arial, sans-serif;
    background-color: #1a1a1a;
    color: #e0e0e0;
}

.container {
    max-width: 800px;
    margin: 0 auto;
    background: #2d2d2d;
    padding: 20px;
    border-radius: 8px;
    border: 1px solid #404040;
}

input[type="text"], input[type="number"] {
    background-color: #4a4a4a;
    color: #ffffff;
    border: 1px solid #555555;
    border-radius: 4px;
    padding: 8px;
}

input:focus {
    border-color: #66aaff;
    outline: none;
    box-shadow: 0 0 5px rgba(102, 170, 255, 0.3);
}

button {
    padding: 10px 20px;
    background-color: #4CAF50;
    color: white;
    border: none;
    border-radius: 4px;
    cursor: pointer;
}

.result {
    padding: 10px;
    background-color: #2a2a2a;
    border-left: 4px solid #4CAF50;
    font-family: 'Courier New', monospace;
}

.result.error {
    border-left-color: #f44336;
    background-color: #3d1a1a;
    color: #ffcdd2;
}
```

---

## server_communication_demo.html 模式解析

基于 `editor/lib_ed/ugc_plugin/sample/server_communication_demo.html` 提取的远端服务器通信模式。该示例展示了 H5 页面直接使用 `fetch` 与远端 HTTP 服务器通信的最小写法，不经过 QWebChannel。

### 模式 9：fetchWithTimeout — 带超时的 fetch 封装

```javascript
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

**要点**：
- Chrome 77 支持 `AbortController`（Chrome 66+），但 `fetch` 无原生 `timeout` 选项
- 使用 `Object.assign` 合并 signal 到 options（避免覆盖原有选项）
- 无论成功或失败都 `clearTimeout`，避免内存泄漏
- 默认超时 10 秒，调用方可自定义

### 模式 10：doFetch — 完整请求 + 响应处理流程

```javascript
const doFetch = async (url, options, resultId) => {
    showLoading(resultId);
    try {
        const response = await fetchWithTimeout(url, options);
        if (!response.ok) { /* HTTP 错误处理 */ }
        const text = await response.text();
        const data = JSON.parse(text);  // 手动解析，便于捕获 SyntaxError
        showResult(resultId, data, false);
    } catch (err) {
        showResult(resultId, classifyError(err), true);
    }
};
```

**要点**：
- 使用 `async/await`（Chrome 55+ 支持）而非 `.then()` 链，更清晰
- 先 `response.text()` 再手动 `JSON.parse()`，而非 `response.json()`——这样可以在 JSON 解析失败时展示原始响应文本
- `showLoading` 提供请求中的视觉反馈
- 所有错误统一走 `classifyError` 分类

### 模式 11：classifyError — 4 类错误分类

```javascript
const classifyError = (err) => {
    if (err.name === 'AbortError') return '[超时] ...';
    if (err.name === 'TypeError')  return '[网络/CORS] ...';
    if (err.name === 'SyntaxError') return '[JSON 解析错误] ...';
    return '[错误] ' + err.message;
};
```

**要点**：
- `AbortError`：`AbortController.abort()` 触发，表示超时
- `TypeError` + `Failed to fetch`：最常见，涵盖网络不可达和 CORS 拒绝两种情况
- `SyntaxError`：服务器返回了非 JSON 响应
- HTTP 状态码错误（4xx/5xx）在 `doFetch` 中通过 `!response.ok` 单独处理，不进入 `classifyError`

### 关键设计点

| 设计点 | 说明 |
|--------|------|
| **ES6 语法** | 使用 `const`/`let`、箭头函数、`async/await`、模板字符串（Chrome 77 全部支持） |
| **零 Python 改动** | 纯前端方案，不经过 QWebChannel 和 Python 后端 |
| **CORS 约束提示** | 页面顶部 info-box 明确告知 `file://` 下的 CORS 限制 |
| **深色主题一致性** | 复用 index.html 的深色主题 CSS，视觉风格统一 |
