# 单位属性 JSON 编辑（原子方法 + Lua 组合批量）

提供原子方法，批量由 Lua 循环组合。桌面 `editor-cli exec --platform editor` 与手机端 `run_lua_code(mode=edit)` 同一契约。

## 原子方法

| 方法 | 返回 | 用途 |
|---|---|---|
| `get_unit_json(unit_id)` | JSON 字符串 | 读 summary + values + 轻量 meta |
| `get_unit_attr_schema(unit_id, keys_json?)` | JSON 字符串 | 读 key 类型/枚举/范围/route |
| `list_units_by_template(template)` | Lua table `{ok,count,unit_ids}` | 按 eid/unit_key/unit_type 枚举单位，供 `ipairs` 循环 |
| `edit_unit_attrs(unit_id, patch_json)` | JSON 字符串 | 校验并修改单单位属性，写后回读 |
| `get_unit_kv(unit_id, key)` / `set_unit_kv(unit_id, key, type, value)` | 原子值 | 自定义 KV 的读写（已有 EditorAPI） |

## 固定流程

1. 定位：`get_selected_unit_ids()` / `query_unit_ids(name,false)` / `list_units_by_template(eid)`。
2. 读当前值：`get_unit_json(unit_id)`。
3. 改前读约束：`get_unit_attr_schema(unit_id, keys_json)`。
4. 写：`edit_unit_attrs(unit_id, patch_json)`；写后以返回的 `applied[].final` 校验。

## 批量由 Lua 循环组合

```lua
local ids = EditorAPI.list_units_by_template('1504197').unit_ids
for _, uid in ipairs(ids) do
    local r = EditorAPI.edit_unit_attrs(uid, '{"model_alpha":0.5}')
    if not r:find('"ok":true') then print('fail ' .. tostring(uid) .. ' ' .. r) end
end
```

批量加自定义 KV：

```lua
local ids = EditorAPI.list_units_by_template('1504197').unit_ids
for _, uid in ipairs(ids) do
    EditorAPI.set_unit_kv(uid, 'ai_hp', 'Int', 100)
end
```

> `list_units_by_template` 返回的是 Lua table，可直接 `ipairs`；`get_unit_json` 等返回 JSON 字符串，用 `print` 输出给 Agent 阅读。

## FS 与 SE 差异

- FS：键小写，如 `position/model_angle/scale/FrictionCoefficient`；自定义 KV 落在 `components.kv`。
- SE：键按 meta 命名，如 `Position/Rotation/Scale/ModelAlpha/BodyType`；自定义 KV 落在 `Attributes`。
- 新 KV key 的 `type` 常用：`Int / Float / Bool / Str / Vector3`。

## 防呆红线

- patch 只写要改的键，禁止把 `values` 全量回写。
- `world_position/real_scale` 由 `position/scale` 联动，改父键。
- `MotorList/interacts/expression_device_list/components/Attributes` 等复合键走专用指令，v1 只读。
- 未知 key / 越界 / 枚举非法返回错误与 hint，不反复盲试。

## 自测与评测：编辑态 vs 试玩期

- 本文所有 EditorAPI（`get_unit_json` / `get_unit_attr_schema` / `edit_unit_attrs` / `list_units_by_template`）**只在空闲编辑态可用**；试玩期间编辑器侧读不到编辑对象（`get_unit_json` 返回 `E_CONTEXT`、`list_units_by_template` 返回 0、`get_unit_attr` 返回 nil）。**改完先在编辑态回读校验，再起试玩**。
- 编辑器 Lua 沙盒：**没有 `tonumber`**，字符串也不隐式转数字（`'123' + 0` 报错）——需要数字时从 CLI 传入，或在 Lua 里先确认拿到的是 number。
- 单位 ID（UnitID）**每次加载 / 试玩重启都会变**，脚本里不要写死；定位请用名字或 `list_units_by_template`。

## FS 地图与运行时边界（写评测/断言必读）

- **FS 图 `header.map` 不能含 `is_se_map` 键**（存在即被引擎拒绝：`ValueError: SEMapData cannot load as MapData`，与取值无关）。SE 图则必须带 `is_se_map: true`。
- 试玩期只能从**逻辑端**观测（`exec --platform lockstep`）；客户端端 `local` 在 exec 下是**空沙盒**（无 `GameAPI/LuaAPI/World/game`）。
- 逻辑端可用的观测面：
  - `GameAPI.get_all_obstacles()` —— 运行时障碍物列表（总数）
  - `GameAPI.get_obstacles_by_key(eid)` —— 按 eid 分组的组件计数
  - `GameAPI.get_unit_id_by_name(name)` —— 按名字取 id（不存在返回 nil）
  - `LuaAPI.get_unit_id(unit)` / `LuaAPI.get_value_type(unit)`
- **读不到**组件属性值与自定义 KV：`unit:GetAttribute('X')`、`unit.X`、`unit:has_kv(k)`、`unit:get_kv_by_type(t,k)`、`Obstacle:get_billboard_text()` / `is_touch_enable()` 等在逻辑端返回 nil。
- 所以"属性到底改没改"只能靠**间接可观测效应**验证，例如 `physic_enable = false` 会让组件从 `get_all_obstacles()` 中消失（计数变化可被精确断言）。

## 省 token 的读法（默认已开启）

`editor-unit attrs get` 的返回**直接进你的上下文**，读全量很贵。默认已按省 token 口径裁剪，另有三个开关按需使用：

| 用法 | 返回大小（以 SE 一个 85 键组件为例） | 什么时候用 |
|---|---|---|
| `attrs get <uid> --json`（默认） | ~8 KB | 先看"有哪些键、中文名、哪些只读"；可写键只给中文名，`readonly_keys` 给只读键名单 |
| `attrs get <uid> --keys k1,k2 --json` | ~1 KB | **改哪个键就只读哪个键**：最适合"读当前值 → 改 → 回读"闭环 |
| `attrs get <uid> --out <file> --json` | stdout 只回摘要（文件 ~13 KB） | 需要完整 JSON（大 dump、离线排查）；用 grep/head 按需读文件 |
| `attrs schema <uid> --keys k1,k2 --json` | ~0.9 KB/键 | 要类型/枚举/范围/默认值/依赖等**深约束**时 |

要点：

- 默认（紧凑）**不给** `type/constraints/enum/default`：类型与枚举一律用 `attrs schema --keys` 查，别猜。
- 单次 stdout 超过 `--max-chars`（默认 8000）会被截断并给出 `omitted_keys` 与 `hint`；要完整内容就用 `--keys` 分段拉或 `--out` 落盘。
- **批量场景禁止逐个读全量**：113 个组件 × 8 KB ≈ 900 KB（≈ 30 万 token）。正确流程：`list_units_by_template` 拿 id（小）→ `attrs schema --keys MotorList` 之类的类目级 schema 只查一次 → 循环 `attrs apply --patch-file` → 抽样回读 3~5 个。
