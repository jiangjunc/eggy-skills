# Lua 运行环境

世界编辑器的脚本运行在安全沙盒中，出于安全考虑裁剪了部分标准库。

## 库的裁剪

以下标准库被移除，脚本中不能使用：

- `io`
- `os`
- `package`
- `debug`

全局变量与函数按**白名单**管理，下表是完整保留清单（全量表）：**未列出的全局变量与函数均已被删除**，个别保留项带有限制：

| 全局变量/函数 | 限制 |
|---|---|
| `_VERSION` | 无 |
| `error` / `assert` | 无 |
| `ipairs` / `pairs` / `next` | 无 |
| `pcall` / `xpcall` | 无 |
| `tostring` / `type` | 无 |
| `select` | 无 |
| `require` | 仅限加载脚本工程目录下的其他 Lua 模块 |
| `setmetatable` | 不可使用 `__mode` 和 `__gc` 域 |
| `getmetatable` | 仅可获取 table 的 metatable |
| `traceback` | 等价于 `debug.traceback` |
| `print` | 无 |
