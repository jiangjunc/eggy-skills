# 编辑器的编辑时 API 速查清单

> **定位**：本文档是 [`editor-api-se.md`](./editor-api-se.md) 的人类易读浓缩版，用于"知道有这个 API"的快速纵览。
> **完整签名/参数中文释义/返回值描述**：请回查原文档，每个 API 的详细段落标题与本表的 `API 名` 字段一一对应。
> **统计**：共 **185** 个快照接口，按使用场景拆为 **11** 个功能分组。
> **类型缩写**：`Float×4` = 4 个 `Float` 参数（如 `x, y, width, height`)；`Int×4` 同理（如 `r, g, b, a`，0~255）。

---

## 📑 目录

1. [EUI · 节点创建（14）](#1-eui--节点创建14)
2. [EUI · 节点结构与查询（11）](#2-eui--节点结构与查询11)
3. [EUI · 通用变换与可见性（11）](#3-eui--通用变换与可见性11)
4. [EUI · 文本/标签样式（14）](#4-eui--文本标签样式14)
5. [EUI · 按钮 / 图片 / 输入框 / 进度条（14）](#5-eui--按钮--图片--输入框--进度条14)
6. [EUI · 编辑模式与 3D 层（7）](#6-eui--编辑模式与-3d-层7)
7. [预设管理 · Asset / Folder / Package（43）](#7-预设管理--asset--folder--package43)
8. [单位与元数据 · Unit / Meta（13）](#8-单位与元数据--unit--meta13)
9. [地形 · Terrain（31）](#9-地形--terrain31)
10. [预览 · Preview / Camera / Model（19）](#10-预览--preview--camera--model19)
11. [游戏控制 / 截图 / 工具方法（8）](#11-游戏控制--截图--工具方法8)

---

## 1. EUI · 节点创建（14）

> 各类 EUI 节点的工厂方法，全部返回新建节点的 `ENode` 或更具体的子类型句柄。

| API | 用途 | 参数（类型） | 返回 |
|---|---|---|---|
| `create_eui_node(node_type, name, parent_id)` | 通用创建 EUI 节点 | `Str, Str, ENode` | `ENode` |
| `create_eui_node_from_prefab(prefab_id, parent_id)` | 通过预设克隆节点子树 | `Int, ENode` | `ENode` |
| `create_eui_canvas_layer_node(name, parent_id)` | 创建画布层 | `Str, ECanvas` | `ECanvas` |
| `create_eui_3d_layer_node(parent_id)` | 创建 3D Layer 节点 | `ENode` | `ENode` |
| `create_eui_listview_node(parent_id, x, y, w, h, name)` | 创建列表节点 | `ENode, Float×4, Str` | `ENode` |
| `create_eui_clipping_node(parent_id, x, y, w, h, name, clipping_id)` | 创建遮罩节点 | `ENode, Float×4, Str, Int` | `ENode` |
| `create_eui_animation_node(preset_id, parent_id, x, y, w, h, name)` | 创建动效节点 | `Int, ENode, Float×4, Str` | `ENode` |
| `create_eui_button_node(preset_id, parent_id, x, y, w, h, name)` | 创建按钮节点 | `Int, ENode, Float×4, Str` | `EButton` |
| `create_eui_label_node(parent_id, x, y, w, h, name, text)` | 创建文本节点 | `ENode, Float×4, Str, Str` | `ELabel` |
| `create_eui_image_node(preset_id, parent_id, x, y, w, h, name)` | 创建图片节点 | `Int, ENode, Float×4, Str` | `EImage` |
| `create_eui_input_node(parent_id, x, y, w, h, name, text)` | 创建输入框 | `ENode, Float×4, Str, Str` | `EInputField` |
| `create_eui_progressbar_node(preset_id, parent_id, x, y, w, h, name)` | 创建进度条 | `Int, ENode, Float×4, Str` | `EProgressbar` |
| `sync_eui_3d_layer_child(layer_node_id, child_node_id)` | 修改 3D Layer 子节点数据 | `ENode, ENode` | `Bool` |
| `modify_eui_3d_layer_prefab(node_id, key, value)` | 修改 3D Layer 预设属性 | `ENode, Str, ETypeMeta` | `Bool` |

---

## 2. EUI · 节点结构与查询（11）

> 节点树遍历、按名查找、属性读取、删除/高亮等"读"与"删"操作。

| API | 用途 | 参数（类型） | 返回 |
|---|---|---|---|
| `get_all_eui_node_ids()` | 获取所有 EUI 节点 ID | — | `List` |
| `get_eui_node_ids_by_name(name)` | 按名称查询节点 | `Str` | `List` |
| `get_eui_node_parent(node_id)` | 获取父节点 | `ENode` | `ENode` |
| `get_eui_node_children(node_id)` | 获取子节点列表 | `ENode` | `List` |
| `get_eui_node_type(node_id)` | 获取节点类型字符串 | `ENode` | `Str` |
| `get_eui_node_attr(node_id, attr_name)` | 获取节点属性 | `ENode, Str` | `ETypeMeta` |
| `get_eui_3d_layer_prefab_data(node_id)` | 获取 3D Layer 预设数据 | `ENode` | `Dict` |
| `get_eui_tree_data()` | 获取整棵 UI 树数据 | — | `Dict` |
| `destroy_eui_node(node_id)` | 删除节点 | `ENode` | `Bool` |
| `highlight_eui_node(node_id)` | 高亮节点（返回边界） | `ENode` | `Dict` |
| `clear_eui_highlight()` | 清除高亮 | — | `Bool` |

---

## 3. EUI · 通用变换与可见性（11）

> 适用于绝大多数节点类型的通用 setter（位置/尺寸/层级/透明度/可见/可交互/属性）。

| API | 用途 | 参数（类型） | 返回 |
|---|---|---|---|
| `set_eui_node_pos(node_id, x, y)` | 设置位置 | `ENode, Float, Float` | `Bool` |
| `set_eui_node_size(node_id, width, height)` | 设置尺寸 | `ENode, Float, Float` | `Bool` |
| `set_eui_node_opacity(node_id, opacity)` | 设置透明度（0~1） | `ENode, Float` | `Bool` |
| `set_eui_node_visible(node_id, visible)` | 设置编辑器可见性 | `ENode, Bool` | `Bool` |
| `set_eui_node_canvas_visible(node_id, visible)` | 设置画布可见性 | `ENode, Bool` | `Bool` |
| `set_eui_node_touch_enabled(node_id, enabled)` | 交互开关 | `ENode, Bool` | `Bool` |
| `set_eui_node_name(node_id, name)` | 重命名节点 | `ENode, Str` | `Bool` |
| `set_eui_node_parent(node_id, new_parent_id)` | 改父节点 | `ENode, ENode` | `Bool` |
| `set_eui_node_sibling_index(node_id, index)` | 设置同级顺序 | `ENode, Int` | `Bool` |
| `set_eui_node_attr(node_id, attr_name, value)` | 通用属性 setter | `ENode, Str, ETypeMeta` | `Bool` |
| `set_eui_node_attrs(node_id, attr_dict)` | 批量属性 setter | `ENode, Dict` | `Bool` |

---

## 4. EUI · 文本/标签样式（14）

> 全部针对 `ELabel` 节点：内容/字体/字号/颜色/背景/描边/阴影。

| API | 用途 | 参数（类型） | 返回 |
|---|---|---|---|
| `set_eui_label_text(node_id, text)` | 设置文字内容 | `ELabel, Str` | `Bool` |
| `set_eui_label_color(node_id, r, g, b, a)` | 文字颜色（0~255） | `ELabel, Int×4` | `Bool` |
| `set_eui_label_font(node_id, font_key)` | 设置字体路径 | `ELabel, Str` | `Bool` |
| `set_eui_label_font_size(node_id, font_size)` | 设置字号 | `ELabel, Int` | `Bool` |
| `set_eui_label_background_color(node_id, r, g, b, a)` | 背景颜色 | `ELabel, Int×4` | `Bool` |
| `set_eui_label_background_opacity(node_id, opacity)` | 背景不透明度（0~1） | `ELabel, Float` | `Bool` |
| `set_eui_label_outline_enabled(node_id, enabled)` | 描边开关 | `ELabel, Bool` | `Bool` |
| `set_eui_label_outline_color(node_id, r, g, b, a)` | 描边颜色 | `ELabel, Int×4` | `Bool` |
| `set_eui_label_outline_width(node_id, width)` | 描边宽度 | `ELabel, Float` | `Bool` |
| `set_eui_label_outline_opacity(node_id, opacity)` | 描边不透明度 | `ELabel, Float` | `Bool` |
| `set_eui_label_shadow_enabled(node_id, enabled)` | 阴影开关 | `ELabel, Bool` | `Bool` |
| `set_eui_label_shadow_color(node_id, r, g, b, a)` | 阴影颜色 | `ELabel, Int×4` | `Bool` |
| `set_eui_label_shadow_x_offset(node_id, x_offset)` | 阴影 X 偏移 | `ELabel, Float` | `Bool` |
| `set_eui_label_shadow_y_offset(node_id, y_offset)` | 阴影 Y 偏移 | `ELabel, Float` | `Bool` |

---

## 5. EUI · 按钮 / 图片 / 输入框 / 进度条（14）

> 各控件子类型专属 setter，对应 `EButton` / `EImage` / `EInputField` / `EProgressbar`。

| API | 用途 | 参数（类型） | 返回 |
|---|---|---|---|
| `set_eui_button_enabled(node_id, enabled)` | 按钮启用 | `EButton, Bool` | `Bool` |
| `set_eui_button_text(node_id, text)` | 按钮文字 | `EButton, Str` | `Bool` |
| `set_eui_button_text_color(node_id, r, g, b, a)` | 按钮文字颜色 | `EButton, Int×4` | `Bool` |
| `set_eui_button_font_size(node_id, font_size)` | 按钮字号 | `EButton, Int` | `Bool` |
| `set_eui_button_normal_image(node_id, texture_path)` | 按钮常态图 | `EButton, Str` | `Bool` |
| `set_eui_button_pressed_image(node_id, texture_path)` | 按钮按下图 | `EButton, Str` | `Bool` |
| `set_eui_image_color(node_id, r, g, b, a)` | 图片颜色 | `EImage, Int×4` | `Bool` |
| `set_eui_image_texture(node_id, texture_path)` | 图片贴图 | `EImage, Str` | `Bool` |
| `set_eui_input_field_text(node_id, text)` | 输入框内容 | `EInputField, Str` | `Bool` |
| `set_eui_input_field_placeholder(node_id, placeholder)` | 输入框占位文字 | `EInputField, Str` | `Bool` |
| `set_eui_progressbar_value(node_id, value)` | 进度条当前值 | `EProgressbar, Int` | `Bool` |
| `set_eui_progressbar_min(node_id, min_value)` | 进度条最小值 | `EProgressbar, Int` | `Bool` |
| `set_eui_progressbar_max(node_id, max_value)` | 进度条最大值 | `EProgressbar, Int` | `Bool` |
| `set_eui_progressbar_transition(node_id, value, duration)` | 进度条过渡 | `EProgressbar, Int, Float` | `Bool` |

---

## 6. EUI · 编辑模式与 3D 层（7）

> 模式判定与切换、UI 编辑器入口、原生 URL 编解码。

| API | 用途 | 参数（类型） | 返回 |
|---|---|---|---|
| `open_eui_editor()` | 打开 UI 编辑器 | — | `Bool` |
| `is_in_eui_edit_mode()` | 是否处于 UI 编辑模式 | — | `Bool` |
| `is_in_3d_layer_edit_mode()` | 是否处于 3D 层编辑模式 | — | `Bool` |
| `switch_to_3d_layer_edit_mode(layer_id)` | 切到场景界面预设模式 | `ENode` | `Bool` |
| `switch_to_normal_canvas_edit_mode()` | 切回普通画布模式 | — | `Bool` |
| `create_native_icon_url(icon_url)` | 包装为原生 URL | `Str` | `Str` |
| `unpack_native_icon_url(icon_url, need_res_prefix)` | 解包原生 URL | `Str, Bool` | `Str` |

---

## 7. 预设管理 · Asset / Folder / Package（43）

> 预设增删改查、文件夹管理、包级遍历、序列化与默认数据读取。

| API | 用途 | 参数（类型） | 返回 |
|---|---|---|---|
| `create_asset_cmd(prefab_type, package_id, folder_key)` | 创建预设 | `Str, Str, Str` | — |
| `create_sub_asset_cmd(asset_key, unit_type, override_data)` | 创建子预设 | `Str, Str, SELuaTable` | — |
| `duplicate_asset_cmd(asset_ids, package_id, folder_key)` | 复制预设 | `List, Str, Str` | — |
| `remove_asset_cmd(asset_id_list, package_id)` | 删除预设 | `List, Str` | — |
| `remove_sub_asset_cmd(asset_key)` | 删除子预设 | `Str` | — |
| `reset_asset_cmd(asset_id, package_id)` | 重置预设数据 | `Str, Str` | — |
| `change_asset_value_cmd(asset_id, change_data_list, package_id)` | 修改预设属性值 | `Str, List, Str` | — |
| `apply_asset_to_scene_cmd(asset_id)` | 应用预设到场景 | `Str` | — |
| `sync_asset_from_unit_cmd(unit_id)` | 从单位同步预设数据 | `Int` | — |
| `create_asset_folder_cmd(package_id, folder_key, name, parent_folder_key)` | 创建文件夹 | `Str, Str, Str, Str` | — |
| `duplicate_asset_folder_cmd(folder_keys, package_id)` | 复制文件夹 | `List, Str` | — |
| `move_asset_folder_cmd(package_id, folder_key, new_parent_folder_key)` | 移动文件夹 | `Str, Str, Str` | — |
| `move_assets_to_folder_cmd(package_id, folder_key, asset_ids)` | 移动预设到文件夹 | `Str, Str, List` | — |
| `rename_asset_folder_cmd(package_id, folder_key, new_name)` | 重命名文件夹 | `Str, Str, Str` | — |
| `combine_asset_id(base_id, sub_key)` | 合并主+子 → 完整 ID | `Str, Str` | `Str` |
| `parse_asset_id(asset_id)` | 解析 ID → 主键+子键 | `Str` | `List` |
| `is_official_asset_id(asset_id)` | 是否官方预设 | `Str` | `Bool` |
| `is_official_folder_key(folder_key)` | 是否官方文件夹 | `Str` | `Bool` |
| `get_all_asset_ids()` | 所有预设 ID | — | `List` |
| `get_all_asset_keys(package_id)` | 包内所有预设 Key | `Str` | `List` |
| `get_asset_keys_in_folder(folder_key)` | 文件夹内预设 Key | `Str` | `List` |
| `get_asset_folder_key(asset_id)` | 预设所在文件夹 | `Str` | `Str` |
| `get_asset_id_hierarchy(asset_id)` | 预设 ID 层级链 | `Str` | `List` |
| `get_asset_package(package_id)` | 包对象 | `Str` | `SEAny` |
| `get_asset_package_id(asset_id)` | 预设所属包 ID | `Str` | `Str` |
| `get_asset_value(asset_id, attr_key, default)` | 预设属性值 | `Str, Str, SEAny` | `SEAny` |
| `get_asset_serialize_data(asset_id)` | 预设序列化数据 | `Str` | `SELuaTable` |
| `get_asset_unit_data(asset_id)` | 预设单位数据 | `Str` | `SELuaTable` |
| `get_asset_unit_type(prefab_key)` | 预设单位类型 | `Str` | `Str` |
| `get_asset_unit_children_types(unit_type)` | 单位子类型列表 | `Str` | `List` |
| `get_asset_enable_copy(asset_id)` | 是否允许复制 | `Str` | `Bool` |
| `get_asset_enable_delete(asset_id)` | 是否允许删除 | `Str` | `Bool` |
| `get_asset_enable_edit(asset_id)` | 是否允许编辑 | `Str` | `Bool` |
| `get_custom_folder_key(package_id)` | 自定义文件夹 Key | `Str` | `Str` |
| `get_package_id_list()` | 所有包 ID | — | `List` |
| `get_package_id_by_index(index)` | 按索引获取包 ID | `Int` | `Str` |
| `get_package_editable_params(package_id)` | 包可编辑参数 | `Str` | `List` |
| `get_package_prefab_folder_keys(package_id)` | 包内文件夹 Key | `Str` | `List` |
| `get_package_prefab_folder_data(package_id, folder_key)` | 文件夹数据 | `Str, Str` | `SELuaTable` |
| `get_package_all_prefab_metas()` | 所有预设 Meta | — | `SELuaTable` |
| `get_prefab_default_data(prefab_type)` | 预设默认数据 | `Str` | `SELuaTable` |
| `get_prefab_eids_by_type(prefab_type)` | 按类型查预设 ID | `Str` | `List` |
| `get_prefab_icon_path(asset_id)` | 预设图标路径 | `Str` | `Str` |

---

## 8. 单位与元数据 · Unit / Meta（13）

> 单位实例化、单位类型枚举、Meta 类型继承判定。

| API | 用途 | 参数（类型） | 返回 |
|---|---|---|---|
| `create_unit_by_asset(asset_id, create_pos, create_angle, create_scale)` | 通过预设创建单位 | `Str, List×3` | `List` |
| `enable_meta_create_unit(unit_type)` | 是否可创建该类型单位 | `Str` | `Bool` |
| `get_all_unit_types()` | 所有单位类型 | — | `List` |
| `get_unit_attr_meta_list(prefab_type)` | 预设属性 Meta 列表 | `Str` | `List` |
| `get_unit_meta_name(prefab_type)` | Meta 名称 | `Str` | `Str` |
| `get_unit_metas(prefab_type)` | 预设 Meta 数据 | `Str` | `SELuaTable` |
| `get_unit_root_type(prefab_type)` | 预设根类型 | `Str` | `Str` |
| `is_unit_meta(prefab_type)` | 是否为预设 Meta | `Str` | `Bool` |
| `is_meta_child(meta_type, target_meta_type)` | Meta 继承判定 | `Str, Str` | `Bool` |
| `check_unit_type_in(unit_type, target_types)` | 类型继承匹配 | `Str, Str` | `Bool` |
| `get_cue_data_from_map()` | 读取地图 Cue 数据 | — | `Str` |
| `save_cue_data_to_map(cue_json)` | 写入地图 Cue 数据 | `Str` | `Bool` |
| `game_execute(content)` | 在游戏中执行代码 | `Str` | — |

---

## 9. 地形 · Terrain（31）

> 地形 CRUD、高度图/混合贴图/染色贴图的逐点与批量操作、map 文件导入导出。

| API | 用途 | 参数（类型） | 返回 |
|---|---|---|---|
| `create_terrain(position, width, height)` | 创建地形 | `List, Int, Int` | `List` |
| `delete_terrain(unit_id)` | 删除地形 | `Int` | — |
| `change_terrain_size(unit_id, new_width, new_height)` | 修改地形尺寸 | `Int, Int, Int` | — |
| `is_terrain_unit(unit_id)` | 是否为地形单位 | `Int` | `Bool` |
| `get_all_terrain_unit_ids()` | 所有地形单位 ID | — | `List` |
| `get_terrain_info(unit_id)` | 地形基础信息 | `Int` | `SELuaTable` |
| `get_terrain_size_limits()` | 地形尺寸限制 | — | `SELuaTable` |
| `get_terrain_height_at(unit_id, x, z)` | 获取格点高度 | `Int, Int, Int` | `Float` |
| `get_terrain_height_at_world_pos(unit_id, world_x, world_z)` | 世界坐标处高度 | `Int, Float, Float` | `Float` |
| `set_terrain_height_at(unit_id, x, z, height)` | 设置格点高度 | `Int, Int, Int, Int` | — |
| `get_terrain_height_map(unit_id)` | 获取高度图 | `Int` | `List` |
| `set_terrain_height_map(unit_id, height_data)` | 设置高度图（增量） | `Int, List` | — |
| `replace_terrain_height_map(unit_id, height_data)` | 全量覆写高度图 | `Int, List` | — |
| `get_terrain_blend_map(unit_id)` | 获取材质混合贴图 | `Int` | `List` |
| `set_terrain_blend_map(unit_id, blend_data)` | 设置混合贴图 | `Int, List` | — |
| `replace_terrain_blend_map(unit_id, blend_data)` | 全量覆写混合贴图 | `Int, List` | — |
| `get_terrain_blend_weights_at(unit_id, x, z)` | 获取格点 4 槽权重 | `Int, Int, Int` | `List` |
| `set_terrain_blend_weights_at(unit_id, x, z, weights)` | 设置格点 4 槽权重 | `Int, Int, Int, List` | — |
| `set_terrain_blend_weights(unit_id, slot1, slot2, slot3, slot4)` | 批量设置纹理权重 | `Int, List×4` | — |
| `get_terrain_texture_id(unit_id, slot_index)` | 槽位纹理 ID | `Int, Int` | `Int` |
| `set_terrain_texture_id(unit_id, slot_index, texture_id)` | 设置槽位纹理 | `Int, Int, Int` | — |
| `get_terrain_material_params(unit_id, slot_index)` | 槽位材质参数 | `Int, Int` | `SELuaTable` |
| `set_terrain_material_params(unit_id, slot_index, params)` | 设置槽位材质参数 | `Int, Int, SELuaTable` | — |
| `get_terrain_tint_map(unit_id)` | 获取染色贴图 | `Int` | `List` |
| `set_terrain_tint_map(unit_id, tint_data)` | 设置染色贴图 | `Int, List` | — |
| `replace_terrain_tint_map(unit_id, tint_data)` | 全量覆写染色贴图 | `Int, List` | — |
| `get_terrain_tint_color_at(unit_id, x, z)` | 获取格点染色 | `Int, Int, Int` | `SELuaTable` |
| `set_terrain_tint_color_at(unit_id, x, z, r, g, b, alpha)` | 设置格点染色 | `Int, Int, Int, Int×4` | — |
| `set_terrain_tint_colors(unit_id, r_list, g_list, b_list, alpha_list)` | 批量设置染色 | `Int, List×4` | — |
| `save_terrain_map_file(unit_id, map_type)` | 导出 map 到临时文件 | `Int, Str` | `Str` |
| `load_terrain_map_file(unit_id, map_type, filename)` | 从临时文件加载 map | `Int, Str, Str` | — |

---

## 10. 预览 · Preview / Camera / Model（19）

> 预览场景生命周期、动画播放控制、模型/特效预览、相机轨道、预览帧流。

| API | 用途 | 参数（类型） | 返回 |
|---|---|---|---|
| `init_preview_scene(plugin_id, sub_id)` | 初始化预览场景 | `Str, Str` | — |
| `destroy_preview_scene(controller_id)` | 销毁预览场景 | `Str` | — |
| `clear_preview(controller_id)` | 清除预览 | `Str` | — |
| `preview_prefab(controller_id, prefab_id, x, y, z)` | 预览预设 | `Str, Int, Fixed×3` | — |
| `preview_model(controller_id, model_path, x, y, z)` | 预览模型 | `Str, Str, Fixed×3` | — |
| `preview_sfx(controller_id, sfx_path, x, y, z)` | 预览特效 | `Str, Str, Fixed×3` | — |
| `preview_play_animation(controller_id, anim_name)` | 播放动画 | `Str, Str` | `Bool` |
| `preview_pause_animation(controller_id)` | 暂停动画 | `Str` | `Bool` |
| `preview_resume_animation(controller_id)` | 恢复动画 | `Str` | `Bool` |
| `preview_stop_animation(controller_id)` | 停止动画 | `Str` | `Bool` |
| `preview_seek_animation(controller_id, time_seconds)` | 跳转到指定秒 | `Str, Fixed` | `Bool` |
| `get_animation_state(controller_id)` | 获取动画状态 | `Str` | `Dict` |
| `get_model_animations(controller_id, keyword)` | 模型动画列表（可滤词） | `Str, Str` | `List` |
| `set_model_position(controller_id, x, y, z)` | 设置模型位置 | `Str, Fixed×3` | — |
| `set_model_rotation(controller_id, yaw, pitch, roll)` | 设置模型旋转 | `Str, Fixed×3` | — |
| `set_camera_distance(controller_id, distance)` | 设置相机距离 | `Str, Fixed` | — |
| `set_camera_orbit(controller_id, azimuth, elevation, distance, x, y, z)` | 设置相机轨道+目标 | `Str, Fixed×6` | — |
| `start_preview_stream(controller_id, width, height)` | 启动预览帧流 | `Str, Int, Int` | — |
| `stop_preview_stream(controller_id)` | 停止预览帧流 | `Str` | — |

---

## 11. 游戏控制 / 截图 / 工具方法（8）

> 试玩控制、截图、日志、地形坐标互转。

| API | 用途 | 参数（类型） | 返回 |
|---|---|---|---|
| `run_game()` | 开始试玩（常规 CLI 推荐 `$CLI play start`） | — | — |
| `stop_game()` | 停止试玩（常规 CLI 推荐 `$CLI play stop`） | — | — |
| `take_screenshot()` | 截屏（默认尺寸，常规 CLI 推荐 `$CLI screenshot <game|editor> [-o <path>] [--stdout] [--no-clobber]`） | — | `Str`（路径） |
| `take_screenshot_with_size(width, height)` | 截屏（指定尺寸，常规 CLI 推荐 `$CLI screenshot <game|editor> [-o <path>] [--stdout] [--no-clobber]`） | `Int, Int` | `Str`（路径） |
| `log(content)` | 输出日志 | `Str` | — |
| `get_editor_log()` | 读取编辑器日志 | — | `Str` |
| `terrain_grid_to_world_pos(unit_id, grid_x, grid_z)` | 地形格子 → 世界坐标 | `Int, Int, Int` | `List`（[x,y,z]) |
| `world_pos_to_terrain_grid(unit_id, world_x, world_y, world_z)` | 世界坐标 → 地形格子 | `Int, Float×3` | `SELuaTable`（{grid_x,grid_z}) |

---

## 📚 使用建议

1. **快速定位**：先在目录里挑分组，再在表内 `Ctrl+F` 搜 API 名片段（如 `outline`、`terrain_blend`）。
2. **查详情**：本表只列签名要点，参数中文释义、官方原话描述、特殊枚举值（如 `map_type` 接收 `height/blend/tint/fluid`）请回查 [`editor-api-se.md`](./editor-api-se.md) 中同名小节。
3. **Lua 调用**：所有 API 形如 `EditorAPI.<name>(...)`，本表为节省横向空间省略了模块前缀。
4. **类型记号**：
   - `Float×4` 表示连续 4 个 `Float`，`Int×4` 同理；
   - 句柄类型（`ENode/EButton/ELabel/EImage/EInputField/EProgressbar/ECanvas`）由对应 `create_*` API 返回；
   - `SEAny` / `SELuaTable` / `ETypeMeta` 是状态同步运行时的复杂类型，调用前请确保来源正确。
5. **空"返回"列**：表示原文档未声明返回值（多为 cmd 命令或异步操作）。

> **本清单总条目数**：14 + 11 + 11 + 14 + 14 + 7 + 43 + 13 + 31 + 19 + 8 = **185**，与原文档逐一对应。
