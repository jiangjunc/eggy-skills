# PluginInterface API 参考

`PluginInterface` 是 UGC 插件的后端接口类，通过 QWebChannel 暴露给前端 JavaScript。前端通过 `window.backend` 访问所有方法。

---

## runEditorAPI

调用编辑器 API 方法，支持自动参数类型转换。

### 后端签名

```python
@pyqtSlot(str, list, result='QVariant')
def runEditorAPI(self, api_name, arg_list):
```

### 参数

| 参数 | 类型 | 说明 |
|------|------|------|
| `api_name` | `string` | 当前模式 `EditorAPI` 方法名（如 `'get_all_eui_node_ids'`、`'log'`） |
| `arg_list` | `Array` | 参数数组，按 API 定义的参数顺序传递 |

### 返回格式

```javascript
// 成功
{ success: true, result: <any> }

// 失败
{ success: false, error: '<error message>' }
```

### 错误情况

| 错误信息 | 原因 |
|---------|------|
| `editor_context not available` | 编辑器上下文未初始化 |
| `editor_api not available` | 编辑器 API 不可用 |
| `API method "xxx" not found` | API 方法名不存在 |
| `API description for "xxx" not found` | API 描述信息未找到 |
| `Not enough arguments` | 参数数量不足 |
| `Too many arguments` | 参数数量过多 |
| `Type conversion failed for parameter xxx` | 参数类型转换失败 |
| `API call failed: xxx` | API 调用执行失败 |

### 自动类型转换机制

后端会根据 API 定义的参数类型描述（`EdAPIDef`）自动将前端传入的 JS 基础类型转换为目标 Python/引擎类型。前端无需关心具体的引擎类型，只需传基础数据类型即可。

类型转换详见 [类型映射参考](type-mapping.md)。

### 前端调用示例

```javascript
// 两种模式都包含的只读接口
window.backend.runEditorAPI('get_all_eui_node_ids', [], function(result) {
    if (result && result.success === true) {
        console.log('EUI 节点:', result.result);
    } else {
        console.error('查询失败:', result ? result.error : '未知错误');
    }
});

// 字符串参数示例
window.backend.runEditorAPI('log', ['Hello from Frontend'], function(result) {
    console.log('log 结果:', result);
});
```

---

## runLuaScript

执行指定路径的 Lua 脚本文件。

### 后端签名

```python
@pyqtSlot(str, result=str)
def runLuaScript(self, path):
```

### 参数

| 参数 | 类型 | 说明 |
|------|------|------|
| `path` | `string` | Lua 脚本文件的**绝对路径** |

### 返回格式

返回**字符串**（非字典）：

| 返回值 | 含义 |
|--------|------|
| `"ok"` | 脚本执行成功 |
| `"fail"` | 脚本执行失败（`lua.run()` 返回 falsy） |
| `"file does not exist"` | 文件路径不存在 |
| `"Error: <message>"` | 执行过程中发生异常 |

### 前端调用示例

```javascript
window.backend.runLuaScript('C:/path/to/script.lua', function(result) {
    if (result === 'ok') {
        showResult('scriptResult', '脚本执行成功', false);
    } else {
        var isError = result.indexOf('Error') !== -1 || result === 'fail';
        showResult('scriptResult', '结果: ' + result, isError);
    }
});
```

---

## navigateTo

在当前插件窗口内切换到另一个 HTML 页面。

### 后端签名

```python
@pyqtSlot(str, result='QVariant')
def navigateTo(self, path):
```

### 参数

| 参数 | 类型 | 说明 |
|------|------|------|
| `path` | `string` | HTML 文件的**绝对路径** |

### 返回格式

```javascript
// 成功
{ success: true }

// 失败
{ success: false, error: '<error message>' }
```

### 前端调用示例

```javascript
window.backend.navigateTo('C:/plugins/my_plugin/settings.html', function(result) {
    if (result && result.success === true) {
        console.log('页面切换成功');
    } else {
        console.error('切换失败:', result ? result.error : '未知错误');
    }
});
```

---

## listHtmlFiles

列出当前 HTML 文件所在目录下的所有 HTML 文件。

### 后端签名

```python
@pyqtSlot(result='QVariant')
def listHtmlFiles(self):
```

### 参数

无参数。

### 返回格式

```javascript
// 成功
{
    success: true,
    result: [
        { name: 'index.html', path: 'C:/plugins/my_plugin/index.html' },
        { name: 'settings.html', path: 'C:/plugins/my_plugin/settings.html' }
    ]
}

// 失败
{ success: false, error: '<error message>' }
```

文件列表按文件名字母顺序排序，路径使用正斜杠 `/` 分隔。

### 前端调用示例

```javascript
window.backend.listHtmlFiles(function(result) {
    if (result && result.success === true) {
        var files = result.result;
        var select = document.getElementById('fileSelect');
        select.innerHTML = '';
        for (var i = 0; i < files.length; i++) {
            var opt = document.createElement('option');
            opt.value = files[i].path;
            opt.textContent = files[i].name;
            select.appendChild(opt);
        }
    }
});
```

---

## testConnection

简单的连接测试方法，用于验证前后端 WebChannel 通信是否正常。

### 后端签名

```python
@pyqtSlot(result='QVariant')
def testConnection(self):
```

### 参数

无参数。

### 返回格式

```javascript
{ success: true, message: 'Connection OK' }
```

### 前端调用示例

```javascript
window.backend.testConnection(function(result) {
    if (result && result.success === true) {
        console.log('连接正常:', result.message);
    } else {
        console.error('连接异常');
    }
});
```

---

## getPluginId

返回当前插件实例的唯一标识符。该 ID 用于预览系统中识别哪些 `backendSignal` 推送属于本实例、并作为 `init_preview_scene` 的第一个参数。

### 后端签名

```python
@pyqtSlot(result=str)
def getPluginId(self):
```

### 参数

无参数。

### 返回格式

| 类型 | 示例 | 说明 |
|------|------|------|
| `string` | `"plugin_7f3a9c"` | 形如 `plugin_<hex>`；同一插件实例生命周期内稳定，跨实例唯一 |

### 错误情况

该方法本身不报错。若返回空字符串或 `undefined`，通常说明后端未正确初始化，应先确认 `backendReady` 事件已触发。

### 典型用途

1. 与 `EditorAPI.init_preview_scene(plugin_id, sub_id)` 对接，作为第一个参数
2. 作为 `backendSignal` 推送 payload 中 `plugin_id` 字段的过滤依据（避免处理其他插件/实例的消息）

### 前端调用示例

```javascript
// 推荐：await 形态（Chrome 77 支持 async/await，WebChannel slot 返回被包装为 thenable）
async function setup() {
    var pluginId = await window.backend.getPluginId();
    console.log('当前插件 ID:', pluginId);
    // 用于后续 init_preview_scene / backendSignal 过滤
}

// 兼容：回调形态
window.backend.getPluginId(function(id) {
    console.log('当前插件 ID:', id);
});
```

> 与预览系统的对接详见 [预览系统参考](./preview-system.md#3-扩展的-plugininterface-接口)。

---

## backendSignal

后端主动推送消息给前端的**通用 Qt signal**（不是方法），不走请求响应模式。预览帧推送、未来可能的其他推送类消息都统一通过这一条 signal 分发。

### 形态说明

```python
# 后端端，pyqtSignal 声明（示意）
backendSignal = pyqtSignal('QVariant')
```

前端通过 `connect(callback)` 订阅、`disconnect(callback)` 退订。**这不是一个可 `await` 的方法，也不是 `runEditorAPI` 风格的 RPC。**

### Payload 格式

回调函数收到一个字典参数 `payload`：

```javascript
{
    method:    'frameReady',              // 消息类型字符串
    plugin_id: 'plugin_7f3a9c',           // 目标插件 ID（与 getPluginId() 对齐）
    sub_id:    'default',                 // 目标预览子区（同插件多预览区时区分）
    data:      'data:image/png;base64,...' // 消息数据，类型随 method 变化
}
```

### 已知 method 列表

| method | data 类型 | 含义 |
|--------|-----------|------|
| `frameReady` | `string` | 预览帧，格式为 `data:image/png;base64,<...>`；可直接赋给 `<img>` 的 `src` |

> 未来可能扩展其他 method，回调逻辑 MUST 对 `payload.method` 做分发，对未知 method **静默忽略**（不抛错）。

### ⚠️ 过滤要求

前端 **MUST** 在回调开头按 `plugin_id` + `sub_id` 过滤，否则多插件或多预览区场景下会收到**不属于自己**的推送：

```javascript
function onSignal(payload) {
    if (!payload || typeof payload !== 'object') return;
    // MUST: 过滤不属于自己的消息
    if (payload.plugin_id !== MY_PLUGIN_ID) return;
    if (payload.sub_id    !== MY_SUB_ID)    return;
    // 然后按 method 分发
    if (payload.method === 'frameReady') {
        drawFrame(payload.data);
    }
}
```

### 订阅 / 退订 / 清理

前端调用模式与 Qt 一致：

```javascript
// 订阅
window.backend.backendSignal.connect(onSignal);

// 退订（页面销毁前 MUST 调用，否则帧流泄漏）
window.backend.backendSignal.disconnect(onSignal);
```

### 前端调用示例

```javascript
var MY_PLUGIN_ID = null;
var MY_SUB_ID    = 'default';

document.addEventListener('backendReady', async function() {
    MY_PLUGIN_ID = await window.backend.getPluginId();
    window.backend.backendSignal.connect(onSignal);
});

function onSignal(payload) {
    if (!payload) return;
    if (payload.plugin_id !== MY_PLUGIN_ID || payload.sub_id !== MY_SUB_ID) return;
    switch (payload.method) {
        case 'frameReady':
            var img = new Image();
            img.onload = function() {
                var ctx = document.getElementById('preview-canvas').getContext('2d');
                ctx.drawImage(img, 0, 0);
            };
            img.src = payload.data;
            break;
        default:
            // 未知 method 静默忽略
            break;
    }
}

window.addEventListener('beforeunload', function() {
    try { window.backend.backendSignal.disconnect(onSignal); } catch (e) {}
});
```

> 完整的预览系统集成（含 `OrbitCamera` 封装）详见 [预览系统参考](./preview-system.md#3-扩展的-plugininterface-接口)。

---

## pickDirectory

弹出原生目录选择对话框，返回所选目录的绝对路径。用于"选目录批量处理本地文件"类场景，绕开 QtWebEngine 5.14.2（Chrome 77）沙箱中 `<input type="file" webkitdirectory>` 拿不到绝对路径的限制。

### 后端签名

```python
@pyqtSlot(str, result='QVariant')
def pickDirectory(self, title=""):
```

### 参数

| 参数 | 类型 | 默认值 | 说明 |
|------|------|------|------|
| `title` | `string` | `""` | 对话框标题，留空时显示默认文案 `"选择目录"` |

### 返回格式

```javascript
// 成功（用户选择了目录）
{
    success: true,
    result: 'D:/my_images'   // 绝对路径，分隔符已归一化为 /
}

// 用户取消（点击"取消"或按 Esc）
{ success: false, error: '用户取消选择' }

// 异常（QFileDialog 内部错误）
{ success: false, error: 'pickDirectory error: <details>' }
```

返回路径中的分隔符 `\` 已统一替换为 `/`，前端可直接用于字符串拼接、与 `listDirectoryFiles` 联用。

### 错误情况

| 错误信息 | 原因 |
|---------|------|
| `用户取消选择` | 用户在对话框中点击"取消"或按 Esc |
| `pickDirectory error: <details>` | `QFileDialog` 内部异常（如 Wayland 环境显示器初始化失败） |

后端 MUST 把所有异常包裹为字典返回，不会让异常穿透到前端。前端只需检查 `success === true`。

### 典型用途

- 批量上传本地图片资产（与 `listDirectoryFiles` 联用列出文件清单）
- 批量导入模型 / 替换贴图 / 音频上传等需要"用户指定目录"的工具
- 任何无法预先硬编码路径的本地批量处理场景

### 前端调用示例

```javascript
// 基础用法
window.backend.pickDirectory('选择图片目录', function(result) {
    if (result && result.success === true) {
        console.log('用户选择了目录:', result.result);
        // 接下来通常配合 listDirectoryFiles 列出文件
    } else {
        var msg = result ? result.error : '未知错误';
        console.warn('选择目录失败:', msg);
    }
});

// 省略 title 参数
window.backend.pickDirectory(function(result) {
    if (result && result.success === true) {
        console.log('选择的目录:', result.result);
    }
});
```

---

## listDirectoryFiles

列出指定目录下符合扩展名过滤的文件，返回绝对路径数组。MUST 与 `pickDirectory` 联用——后者拿到的目录路径直接传给本方法即可。

### 后端签名

```python
@pyqtSlot(str, 'QVariant', result='QVariant')
def listDirectoryFiles(self, dir_path, exts):
```

### 参数

| 参数 | 类型 | 说明 |
|------|------|------|
| `dir_path` | `string` | 目录绝对路径（推荐用 `pickDirectory` 返回值） |
| `exts` | `Array<string> \| null` | 扩展名过滤数组；`null` 或空数组 `[]` 表示不过滤 |

**扩展名匹配规则**：

- **大小写不敏感**：传 `'.PNG'` / `'.png'` 等价；目录里的 `a.JPG` 与 `b.jpg` 都会匹配 `'.jpg'`
- **容忍无前导点**：传 `'png'` 与 `'.png'` 等价；后端在比较前自动补齐前导点

### 返回格式

```javascript
// 成功
{
    success: true,
    result: [
        { name: 'a.png', path: 'D:/my_images/a.png',  size: 12345 },
        { name: 'b.jpg', path: 'D:/my_images/b.jpg',  size: 67890 }
    ]
}

// 失败（目录不存在 / 异常）
{ success: false, error: '<error message>' }
```

返回数组**按文件名升序排序**（跨平台一致），路径分隔符统一为 `/`。

返回数组中每个 entry 的字段：

| 字段 | 类型 | 说明 |
|------|------|------|
| `name` | `string` | 文件名（不含目录前缀），如 `'a.png'` |
| `path` | `string` | 绝对路径，分隔符为 `/`，如 `'D:/my_images/a.png'` |
| `size` | `integer` | 文件字节数；单文件读取失败时兜底为 `0` |

**作用域约束**：本方法 MUST 仅列出 `dir_path` **当前层**的文件，子目录会被静默跳过（既不递归、也不报错）。

### 错误情况

| 错误信息 | 原因 |
|---------|------|
| `目录不存在: <path>` | `dir_path` 不存在或不是目录 |
| `listDirectoryFiles error: <details>` | 其他异常（如权限不足、IO 错误） |

后端 MUST 把所有异常包裹为字典返回。单个文件 `os.path.getsize` 失败不会让整个调用失败（该 entry 的 `size` 兜底为 `0`，调用仍返回成功）。

### 前端调用示例

```javascript
// 列出所有 png/jpg 图片（最常见用法）
window.backend.listDirectoryFiles(
    'D:/my_images',
    ['.png', '.jpg', '.jpeg'],
    function(result) {
        if (result && result.success === true) {
            var files = result.result;
            console.log('共 ' + files.length + ' 个图片');
            for (var i = 0; i < files.length; i++) {
                console.log(files[i].name, '→', files[i].path, files[i].size + 'B');
            }
        } else {
            console.error('列目录失败:', result ? result.error : '未知错误');
        }
    }
);

// 不过滤扩展名（列所有文件）
window.backend.listDirectoryFiles('D:/x', null, function(result) {
    if (result && result.success === true) {
        console.log('所有文件:', result.result);
    }
});

// 容忍无前导点 + 大小写不敏感
window.backend.listDirectoryFiles('D:/x', ['png', 'JPG'], function(result) {
    // 等价于传 ['.png', '.jpg']，可匹配 a.PNG / b.jpg / c.JPG / d.png
});
```

### 与 pickDirectory 联用：完整"选目录 + 列文件"组合

最常见的使用模式——先弹窗让用户选目录，拿到路径后立即列出图片：

```javascript
function pickAndScan() {
    window.backend.pickDirectory('选择图片目录', function(r1) {
        if (!r1 || r1.success !== true) {
            console.warn(r1 ? r1.error : '取消选择');
            return;
        }
        var dirPath = r1.result;

        window.backend.listDirectoryFiles(
            dirPath, ['.png', '.jpg', '.jpeg'],
            function(r2) {
                if (!r2 || r2.success !== true) {
                    console.error('列目录失败:', r2 ? r2.error : '未知错误');
                    return;
                }
                var files = r2.result;
                console.log('在', dirPath, '下找到', files.length, '张图片');
                // 直接用 files[i].path 作为绝对路径调用上传 / 导入 API
                files.forEach(function(f) {
                    // window.backend.runEditorAPI('custom_file_upload_picture',
                    //     [f.path, f.name], handleUploadResult);
                });
            }
        );
    });
}
```

> 这两个方法是**配套使用**的基础设施：`pickDirectory` 解决"用户怎么告诉我目录"，`listDirectoryFiles` 解决"目录里有什么文件"。前端拿到 `path` 字段就是绝对路径，无需任何字符串拼接。

