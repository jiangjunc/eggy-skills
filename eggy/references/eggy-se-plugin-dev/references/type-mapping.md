# 前后端类型映射参考

> 本页说明 `backend.runEditorAPI` 兼容桥的传参转换。示例变量 `apiNameFromMatchingReference` 表示调用方已经完成这一选择。

## 类型映射总表

前端只需传递基础 JavaScript 数据类型，后端 `_convert_arg_type` 方法会根据 API 定义的参数类型（EType）自动完成转换。

| 前端 JS 类型 | 后端 EType | 转换目标 | 前端传参示例 |
|-------------|-----------|---------|------------|
| `string` | Str / String | Python `str`（UTF-8 编码） | `'hello'` |
| `number`（整数） | Int / Int32 | Python `int` | `102818` |
| `number`（浮点） | Float | Python `float` | `3.14` |
| `number`（浮点） | Fixed | `Fix32` 定点数 | `2.5` |
| `boolean` | Bool | Python `bool` | `true` |
| `Array` | List / ListXXX | Python `list`（元素递归转换） | `[1, 2, 3]` |
| `Object` | Dict | `compact_dict` | `{type: 'house'}` |
| `[x, y, z]` 或 `{x, y, z}` | Vector3 / Point3 | `math3d.vector` | `[0, 2, 0]` |
| `null` / `undefined` | — | Python `None` | `null` |

---

## 详细转换规则

### String（Str / String）

```javascript
// 前端传参
window.backend.runEditorAPI('log', ['Hello World'], callback);
window.backend.runEditorAPI('log', ['搜索模式'], callback);
```

**后端转换逻辑**：
- `unicode` 字符串 → UTF-8 编码的字节串（`value.encode('utf-8')`）
- 其他类型 → `str(value)`
- `None` → 空字符串 `""`

### Int / Int32（整数）

```javascript
// 前端传参
window.backend.runEditorAPI('destroy_eui_node', [nodeId], callback);
```

**后端转换逻辑**：直接 `int(value)`

### Float / Fixed（浮点数/定点数）

```javascript
// 前端传参
window.backend.runEditorAPI(apiNameFromMatchingReference, [3.14], callback);
```

**后端转换逻辑**：
- Float → `float(value)`
- Fixed → `Fix32(float(value))`（转为定点数）

### Bool（布尔值）

```javascript
// 前端传参
window.backend.runEditorAPI('set_eui_node_visible', [nodeId, true], callback);
```

**后端转换逻辑**：
- `bool` → 直接使用
- `str` → `'true'`/`'1'`/`'yes'`/`'on'` 为 `True`
- 其他 → `bool(value)`

### List / ListXXX（数组）

```javascript
// 前端传参
window.backend.runEditorAPI(apiNameFromMatchingReference, [[1, 2, 3]], callback);
```

**后端转换逻辑**：
- `list` → 直接使用（ListXXX 会递归转换元素类型）
- `str` → `json.loads(value)`（解析 JSON 字符串为列表）
- 其他 → `[value]`（包装为单元素列表）

### Dict（字典）

```javascript
// 前端传参
window.backend.runEditorAPI(apiNameFromMatchingReference, [
    'building_001',
    { type: 'house', size: [10, 8, 12] }
], callback);
```

**后端转换逻辑**：
- `dict` → `compact_dict(value)`
- `str` → `compact_dict(json.loads(value))`
- 其他 → `compact_dict()`（空字典）

### Vector3 / Point3（3D 坐标）

```javascript
// 以下 create_obstacle 仅用于说明帧同步编辑器快照的 Point3 转换，不可用于状态同步编辑器。
// 方式一：三元素数组（推荐）
window.backend.runEditorAPI('create_obstacle', [102818, [0, 2, 0]], callback);

// 方式二：对象格式
window.backend.runEditorAPI('create_obstacle', [102818, {x: 0, y: 2, z: 0}], callback);
```

**后端转换逻辑**：
- `[x, y, z]` 或 `(x, y, z)` → `math3d.vector(x, y, z)`
- `{x, y, z}` → `math3d.vector(value['x'], value['y'], value['z'])`
- `str` → JSON 解析后转 `Vector3`
- 默认 → `Vector3(Fix32(0), Fix32(0), Fix32(0))`

### UnitID / ObstacleKey / CreatureKey / UnitKey（ID 类型）

```javascript
// 前端传参（整数或字符串均可）
window.backend.runEditorAPI(apiNameFromMatchingReference, [12345], callback);
```

**后端转换逻辑**：
- `int` → 直接使用
- `str` → 尝试 `int(value)`，若非数字则保留字符串

---

## 返回值序列化（result 部分）

`runEditorAPI` 调用成功时回调收到的 `result.result` 字段，由 `PluginInterface._convert_result`（位于 `editor/editor_new/view/webview/ugc_plugin/UGCPluginWindow.py`）递归处理后才推送到前端。其设计思想：**对容器类型递归下钻、对已知 Python 对象转为 JSON 友好结构**，确保 WebChannel 能稳定序列化、前端拿到的 `result.result` 始终是纯 JSON 数据。

### 后端类型 → 前端可见类型映射表

| 后端类型 | 前端可见类型 | 转换逻辑 |
|---------|------------|---------|
| `dict` | plain object | 递归转换每个 value，键不变 |
| `list` | plain array | 递归转换每个元素 |
| `tuple` | array | `list(value)` 后递归（元组不可序列化为 JSON 数组以外形态） |
| `Vector3` | `[x, y, z]` | `list(value)` 拉平为三元素数组 |
| `EditUnit`（含可调用 `serialize`） | object | 调用 `instance.serialize()` 取返回值 |
| 其他 | 原样透传 | 不做转换，依赖 QWebChannel 默认 JSON 序列化 |

### 各类型示例

#### dict 返回值

```javascript
// 后端 API 返回 {'unit_id': 102818, 'name': 'house_01', 'meta': {'level': 3}}
window.backend.runEditorAPI('get_unit_info', [102818], function(result) {
    if (result && result.success === true) {
        // result.result === {unit_id: 102818, name: 'house_01', meta: {level: 3}}
        console.log(result.result.unit_id, result.result.meta.level);
    }
});
```

#### list 返回值

```javascript
// 后端 API 返回 [Vector3(1,2,3), Vector3(4,5,6)]
window.backend.runEditorAPI('get_path_points', [], function(result) {
    if (result && result.success === true) {
        // result.result === [[1, 2, 3], [4, 5, 6]]，列表内 Vector3 也被递归序列化
        result.result.forEach(function(p) {
            console.log('point:', p[0], p[1], p[2]);
        });
    }
});
```

#### tuple 返回值

```javascript
// 后端 API 返回 ('house_01', 102818, True)
window.backend.runEditorAPI('lookup_unit', ['house_01'], function(result) {
    if (result && result.success === true) {
        // result.result === ['house_01', 102818, true]，元组转数组
        var name = result.result[0], id = result.result[1], exists = result.result[2];
    }
});
```

#### Vector3 返回值

```javascript
// 后端 API 返回 Vector3(1, 2, 3)
window.backend.runEditorAPI('get_unit_position', [unitId], function(result) {
    if (result && result.success === true) {
        // result.result === [1, 2, 3]
        var x = result.result[0], y = result.result[1], z = result.result[2];
    }
});
```

#### EditUnit 返回值

```javascript
// 后端 API 返回 EditUnit 实例，serialize() 返回 {'id': 102818, 'pos': [0, 2, 0], 'props': {...}}
window.backend.runEditorAPI('get_edit_unit', [102818], function(result) {
    if (result && result.success === true) {
        // result.result === {id: 102818, pos: [0, 2, 0], props: {...}}
        console.log(result.result.id, result.result.pos);
    }
});
```

### 当前覆盖范围

`_convert_result` 当前实现已覆盖以下 5 类分支（截至本文档创建时）：

```python
def _convert_result(self, result):
    if isinstance(result, dict):
        for key, value in result.iteritems():
            result[key] = self._convert_result(value)
    elif isinstance(result, list):
        result = [self._convert_result(r) for r in result]
    elif isinstance(result, tuple) or isinstance(result, Vector3):
        result = list(result)
    elif isinstance(result, EditUnit) and getattr(result, "serialize", None) and callable(result.serialize):
        result = result.serialize()
    return result
```

未来扩展（如 `Fix32`、其他 `Edit*` 类）见 [`result-serialize-todo.md`](result-serialize-todo.md)。

### 限制与防御性判断

- **未覆盖类型可能原样透传**：未列出的 Python 对象不会经过显式转换，QWebChannel 会尝试 JSON 序列化。如果对象不可序列化，前端可能收到 `null` 或异常；如果可序列化（如 `Fix32` 退化为数字字面量），结构与精度不可预期。前端 SHOULD 对 `result.result` 做 `Array.isArray` / `typeof` / 字段存在性等防御性判断。
- **Vector3 → list 后元素类型**：`list(Vector3)` 后元素仍是 Python 数值（可能是 `Fix32` 或 `float`），经 QWebChannel 默认序列化为 JS `number`，但底层精度表现取决于 Python 数值类型；如果 Vector3 内部是 `Fix32(2.5)`，前端拿到的可能是浮点近似值。
- **EditUnit 缺失 `serialize` 方法**：若实例不具备可调用的 `serialize` 方法，会落入"其他类型"分支按原样透传，前端通常拿不到有意义的字段，应在 API 实现层保证 `serialize` 存在。
- **dict 在原对象上修改**：当前实现使用 `result[key] = ...` 在原 dict 上写回，如果调用方仍持有该 dict 引用会被原地修改。这是后端行为，前端不感知，但插件作者在调试时需注意。
- **Python 2 `iteritems` 依赖**：现实现仅 Python 2 兼容；Py3 升级时需要改为 `items()`。本条限制属于实现细节，不影响前端契约。

---

## ⚠️ 注意事项

### JavaScript `undefined` → Python `None`

```javascript
// ❌ 不要传 undefined
window.backend.runEditorAPI('some_api', [undefined], callback);

// ✅ 使用 null 明确表示空值
window.backend.runEditorAPI('some_api', [null], callback);
```

### 大数值精度丢失

JavaScript 的 `Number` 类型使用 IEEE 754 双精度浮点数，超过 `Number.MAX_SAFE_INTEGER`（2^53 - 1）的整数会丢失精度。如需传递大整数，建议使用字符串。

### 循环引用对象无法序列化

WebChannel 通过 JSON 序列化传递数据，含循环引用的对象会导致序列化失败。

```javascript
// ❌ 循环引用会报错
var obj = {};
obj.self = obj;
window.backend.runEditorAPI(apiNameFromMatchingReference, [obj], callback); // 序列化失败
```

### 中文字符串 UTF-8 编码

中文字符串在后端会自动进行 UTF-8 编码转换（`unicode` → `str.encode('utf-8')`），前端正常传递中文即可。

```javascript
// ✅ 中文字符串正常传递
window.backend.runEditorAPI('log', ['测试单位'], callback);
```

### JSON 字符串需正确转义

如果参数值本身包含特殊字符（引号、反斜杠等），需确保 JSON 格式正确。

```javascript
// ✅ 包含特殊字符的字符串
window.backend.runEditorAPI('log', ['包含"引号"的文本'], callback);
```
