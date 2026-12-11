## 编辑器的编辑时 API

> 💡 **速查版**：[editor-api-se-cheatsheet.md](./editor-api-se-cheatsheet.md)

### EditorAPI.apply_asset_to_scene_cmd
**描述**: 应用预设到场景

```lua
EditorAPI.apply_asset_to_scene_cmd(asset_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_id` | `Str` | 预设ID |


### EditorAPI.change_asset_value_cmd
**描述**: 修改预设属性值

```lua
EditorAPI.change_asset_value_cmd(asset_id, change_data_list, package_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_id` | `Str` | 预设ID |
| `change_data_list` | `List` | 修改数据列表 |
| `package_id` | `Str` | 包ID |


### EditorAPI.change_terrain_size
**描述**: 修改地形尺寸

```lua
EditorAPI.change_terrain_size(unit_id, new_width, new_height)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `new_width` | `Int` | 新宽度 |
| `new_height` | `Int` | 新高度 |


### EditorAPI.check_unit_type_in
**描述**: 检查类型继承匹配

```lua
EditorAPI.check_unit_type_in(unit_type, target_types)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_type` | `Str` | 单位类型 |
| `target_types` | `Str` | 目标类型 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否匹配

### EditorAPI.clear_eui_highlight
**描述**: 清除EUI高亮

```lua
EditorAPI.clear_eui_highlight()
```

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.clear_preview
**描述**: 清除预览

```lua
EditorAPI.clear_preview(controller_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `controller_id` | `Str` | 控制器ID |


### EditorAPI.combine_asset_id
**描述**: 合并预设ID

```lua
EditorAPI.combine_asset_id(base_id, sub_key)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `base_id` | `Str` | 主键 |
| `sub_key` | `Str` | 子键 |

#### 返回值
- **类型**: `Str`
- **说明**: 合并后ID

### EditorAPI.create_asset_cmd
**描述**: 创建预设

```lua
EditorAPI.create_asset_cmd(prefab_type, package_id, folder_key)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `prefab_type` | `Str` | 预设类型 |
| `package_id` | `Str` | 包ID |
| `folder_key` | `Str` | 文件夹Key |


### EditorAPI.create_asset_folder_cmd
**描述**: 创建预设文件夹

```lua
EditorAPI.create_asset_folder_cmd(package_id, folder_key, name, parent_folder_key)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `package_id` | `Str` | 包ID |
| `folder_key` | `Str` | 文件夹Key |
| `name` | `Str` | 文件夹名称 |
| `parent_folder_key` | `Str` | 父文件夹Key |


### EditorAPI.create_eui_3d_layer_node
**描述**: 创建EUI 3D Layer节点

```lua
EditorAPI.create_eui_3d_layer_node(parent_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `parent_id` | `ENode` | 父节点ID |

#### 返回值
- **类型**: `ENode`
- **说明**: 节点ID

### EditorAPI.create_eui_animation_node
**描述**: 创建EUI动效节点

```lua
EditorAPI.create_eui_animation_node(preset_id, parent_id, x, y, width, height, name)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `preset_id` | `Int` | 预设ID |
| `parent_id` | `ENode` | 父节点ID |
| `x` | `Float` | X坐标 |
| `y` | `Float` | Y坐标 |
| `width` | `Float` | 宽度 |
| `height` | `Float` | 高度 |
| `name` | `Str` | 节点名称 |

#### 返回值
- **类型**: `ENode`
- **说明**: 节点ID

### EditorAPI.create_eui_button_node
**描述**: 创建EUI按钮节点

```lua
EditorAPI.create_eui_button_node(preset_id, parent_id, x, y, width, height, name)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `preset_id` | `Int` | 预设ID |
| `parent_id` | `ENode` | 父节点ID |
| `x` | `Float` | X坐标 |
| `y` | `Float` | Y坐标 |
| `width` | `Float` | 宽度 |
| `height` | `Float` | 高度 |
| `name` | `Str` | 节点名称 |

#### 返回值
- **类型**: `EButton`
- **说明**: 节点ID

### EditorAPI.create_eui_canvas_layer_node
**描述**: 创建EUI画布层节点

```lua
EditorAPI.create_eui_canvas_layer_node(name, parent_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `name` | `Str` | 节点名称 |
| `parent_id` | `ECanvas` | 父节点ID |

#### 返回值
- **类型**: `ECanvas`
- **说明**: 节点ID

### EditorAPI.create_eui_clipping_node
**描述**: 创建EUI遮罩节点

```lua
EditorAPI.create_eui_clipping_node(parent_id, x, y, width, height, name, clipping_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `parent_id` | `ENode` | 父节点ID |
| `x` | `Float` | X坐标 |
| `y` | `Float` | Y坐标 |
| `width` | `Float` | 宽度 |
| `height` | `Float` | 高度 |
| `name` | `Str` | 节点名称 |
| `clipping_id` | `Int` | 蒙版图片ID |

#### 返回值
- **类型**: `ENode`
- **说明**: 节点ID

### EditorAPI.create_eui_image_node
**描述**: 创建EUI图片节点

```lua
EditorAPI.create_eui_image_node(preset_id, parent_id, x, y, width, height, name)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `preset_id` | `Int` | 预设ID |
| `parent_id` | `ENode` | 父节点ID |
| `x` | `Float` | X坐标 |
| `y` | `Float` | Y坐标 |
| `width` | `Float` | 宽度 |
| `height` | `Float` | 高度 |
| `name` | `Str` | 节点名称 |

#### 返回值
- **类型**: `EImage`
- **说明**: 节点ID

### EditorAPI.create_eui_input_node
**描述**: 创建EUI输入框节点

```lua
EditorAPI.create_eui_input_node(parent_id, x, y, width, height, name, text)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `parent_id` | `ENode` | 父节点ID |
| `x` | `Float` | X坐标 |
| `y` | `Float` | Y坐标 |
| `width` | `Float` | 宽度 |
| `height` | `Float` | 高度 |
| `name` | `Str` | 节点名称 |
| `text` | `Str` | 默认文本 |

#### 返回值
- **类型**: `EInputField`
- **说明**: 节点ID

### EditorAPI.create_eui_label_node
**描述**: 创建EUI文本节点

```lua
EditorAPI.create_eui_label_node(parent_id, x, y, width, height, name, text)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `parent_id` | `ENode` | 父节点ID |
| `x` | `Float` | X坐标 |
| `y` | `Float` | Y坐标 |
| `width` | `Float` | 宽度 |
| `height` | `Float` | 高度 |
| `name` | `Str` | 节点名称 |
| `text` | `Str` | 文本内容 |

#### 返回值
- **类型**: `ELabel`
- **说明**: 节点ID

### EditorAPI.create_eui_listview_node
**描述**: 创建EUI列表节点

```lua
EditorAPI.create_eui_listview_node(parent_id, x, y, width, height, name)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `parent_id` | `ENode` | 父节点ID |
| `x` | `Float` | X坐标 |
| `y` | `Float` | Y坐标 |
| `width` | `Float` | 宽度 |
| `height` | `Float` | 高度 |
| `name` | `Str` | 节点名称 |

#### 返回值
- **类型**: `ENode`
- **说明**: 节点ID

### EditorAPI.create_eui_node
**描述**: 创建EUI节点（通用）

```lua
EditorAPI.create_eui_node(node_type, name, parent_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_type` | `Str` | 节点类型 |
| `name` | `Str` | 节点名称 |
| `parent_id` | `ENode` | 父节点ID |

#### 返回值
- **类型**: `ENode`
- **说明**: 节点ID

### EditorAPI.create_eui_node_from_prefab
**描述**: 通过预设创建EUI节点

```lua
EditorAPI.create_eui_node_from_prefab(prefab_id, parent_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `prefab_id` | `Int` | 预设ID |
| `parent_id` | `ENode` | 父节点ID |

#### 返回值
- **类型**: `ENode`
- **说明**: 根节点ID

### EditorAPI.create_eui_progressbar_node
**描述**: 创建EUI进度条节点

```lua
EditorAPI.create_eui_progressbar_node(preset_id, parent_id, x, y, width, height, name)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `preset_id` | `Int` | 预设ID |
| `parent_id` | `ENode` | 父节点ID |
| `x` | `Float` | X坐标 |
| `y` | `Float` | Y坐标 |
| `width` | `Float` | 宽度 |
| `height` | `Float` | 高度 |
| `name` | `Str` | 节点名称 |

#### 返回值
- **类型**: `EProgressbar`
- **说明**: 节点ID

### EditorAPI.create_native_icon_url
**描述**: 创建原生图标URL

```lua
EditorAPI.create_native_icon_url(icon_url)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `icon_url` | `Str` | 图标URL |

#### 返回值
- **类型**: `Str`
- **说明**: 原生URL

### EditorAPI.create_sub_asset_cmd
**描述**: 创建子预设

```lua
EditorAPI.create_sub_asset_cmd(asset_key, unit_type, override_data)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_key` | `Str` | 预设Key |
| `unit_type` | `Str` | 单位类型 |
| `override_data` | `SELuaTable` | 覆盖数据 |


### EditorAPI.create_terrain
**描述**: 创建地形

```lua
EditorAPI.create_terrain(position, width, height)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `position` | `List` | 世界坐标 |
| `width` | `Int` | 宽度 |
| `height` | `Int` | 高度 |

#### 返回值
- **类型**: `List`
- **说明**: 单位ID列表

### EditorAPI.create_unit_by_asset
**描述**: 通过预设创建单位

```lua
EditorAPI.create_unit_by_asset(asset_id, create_pos, create_angle, create_scale)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_id` | `Str` | 预设ID |
| `create_pos` | `List` | 世界坐标 |
| `create_angle` | `List` | 旋转角度 |
| `create_scale` | `List` | 缩放 |

#### 返回值
- **类型**: `List`
- **说明**: 单位ID列表

### EditorAPI.delete_terrain
**描述**: 删除地形

```lua
EditorAPI.delete_terrain(unit_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |


### EditorAPI.destroy_eui_node
**描述**: 删除EUI节点

```lua
EditorAPI.destroy_eui_node(node_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 节点ID |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.destroy_preview_scene
**描述**: 销毁预览场景

```lua
EditorAPI.destroy_preview_scene(controller_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `controller_id` | `Str` | 控制器ID |


### EditorAPI.duplicate_asset_cmd
**描述**: 复制预设

```lua
EditorAPI.duplicate_asset_cmd(asset_ids, package_id, folder_key)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_ids` | `List` | 预设ID列表 |
| `package_id` | `Str` | 包ID |
| `folder_key` | `Str` | 文件夹Key |


### EditorAPI.duplicate_asset_folder_cmd
**描述**: 复制预设文件夹

```lua
EditorAPI.duplicate_asset_folder_cmd(folder_keys, package_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `folder_keys` | `List` | 文件夹Key列表 |
| `package_id` | `Str` | 包ID |


### EditorAPI.enable_meta_create_unit
**描述**: 判断是否可创建单位

```lua
EditorAPI.enable_meta_create_unit(unit_type)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_type` | `Str` | 单位类型 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否可创建

### EditorAPI.game_execute
**描述**: 执行游戏指令

```lua
EditorAPI.game_execute(content)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `content` | `Str` | 代码 |


### EditorAPI.get_all_asset_ids
**描述**: 获取所有预设ID

```lua
EditorAPI.get_all_asset_ids()
```

#### 返回值
- **类型**: `List`
- **说明**: 预设ID列表

### EditorAPI.get_all_asset_keys
**描述**: 获取包内所有预设Key

```lua
EditorAPI.get_all_asset_keys(package_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `package_id` | `Str` | 包ID |

#### 返回值
- **类型**: `List`
- **说明**: 预设Key列表

### EditorAPI.get_all_eui_node_ids
**描述**: 获取所有EUI节点ID

```lua
EditorAPI.get_all_eui_node_ids()
```

#### 返回值
- **类型**: `List`
- **说明**: 节点ID列表

### EditorAPI.get_all_terrain_unit_ids
**描述**: 获取所有地形单位ID

```lua
EditorAPI.get_all_terrain_unit_ids()
```

#### 返回值
- **类型**: `List`
- **说明**: 地形单位ID列表

### EditorAPI.get_all_unit_types
**描述**: 获取所有单位类型

```lua
EditorAPI.get_all_unit_types()
```

#### 返回值
- **类型**: `List`
- **说明**: 单位类型列表

### EditorAPI.get_animation_state
**描述**: 获取动画播放状态

```lua
EditorAPI.get_animation_state(controller_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `controller_id` | `Str` | controller_id |

#### 返回值
- **类型**: `Dict`
- **说明**: 动画状态

### EditorAPI.get_asset_enable_copy
**描述**: 是否允许复制

```lua
EditorAPI.get_asset_enable_copy(asset_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_id` | `Str` | 预设ID |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否允许

### EditorAPI.get_asset_enable_delete
**描述**: 是否允许删除

```lua
EditorAPI.get_asset_enable_delete(asset_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_id` | `Str` | 预设ID |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否允许

### EditorAPI.get_asset_enable_edit
**描述**: 是否允许编辑

```lua
EditorAPI.get_asset_enable_edit(asset_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_id` | `Str` | 预设ID |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否允许

### EditorAPI.get_asset_folder_key
**描述**: 获取预设所在文件夹Key

```lua
EditorAPI.get_asset_folder_key(asset_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_id` | `Str` | 预设ID |

#### 返回值
- **类型**: `Str`
- **说明**: 文件夹Key

### EditorAPI.get_asset_id_hierarchy
**描述**: 获取预设ID层级列表

```lua
EditorAPI.get_asset_id_hierarchy(asset_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_id` | `Str` | 预设ID |

#### 返回值
- **类型**: `List`
- **说明**: 层级列表

### EditorAPI.get_asset_keys_in_folder
**描述**: 获取文件夹内预设Key列表

```lua
EditorAPI.get_asset_keys_in_folder(folder_key)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `folder_key` | `Str` | 文件夹Key |

#### 返回值
- **类型**: `List`
- **说明**: 预设Key列表

### EditorAPI.get_asset_package
**描述**: 获取包对象

```lua
EditorAPI.get_asset_package(package_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `package_id` | `Str` | 包ID |

#### 返回值
- **类型**: `SEAny`
- **说明**: 包对象

### EditorAPI.get_asset_package_id
**描述**: 获取预设所属包ID

```lua
EditorAPI.get_asset_package_id(asset_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_id` | `Str` | 预设ID |

#### 返回值
- **类型**: `Str`
- **说明**: 包ID

### EditorAPI.get_asset_serialize_data
**描述**: 获取预设序列化数据

```lua
EditorAPI.get_asset_serialize_data(asset_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_id` | `Str` | 预设ID |

#### 返回值
- **类型**: `SELuaTable`
- **说明**: 序列化数据

### EditorAPI.get_asset_unit_children_types
**描述**: 获取预设子类型列表

```lua
EditorAPI.get_asset_unit_children_types(unit_type)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_type` | `Str` | 单位类型 |

#### 返回值
- **类型**: `List`
- **说明**: 子类型列表

### EditorAPI.get_asset_unit_data
**描述**: 获取预设单位数据

```lua
EditorAPI.get_asset_unit_data(asset_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_id` | `Str` | 预设ID |

#### 返回值
- **类型**: `SELuaTable`
- **说明**: 单位数据

### EditorAPI.get_asset_unit_type
**描述**: 获取预设单位类型

```lua
EditorAPI.get_asset_unit_type(prefab_key)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `prefab_key` | `Str` | 预设Key |

#### 返回值
- **类型**: `Str`
- **说明**: 单位类型

### EditorAPI.get_asset_value
**描述**: 获取预设属性值

```lua
EditorAPI.get_asset_value(asset_id, attr_key, default)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_id` | `Str` | 预设ID |
| `attr_key` | `Str` | 属性名 |
| `default` | `SEAny` | 默认值 |

#### 返回值
- **类型**: `SEAny`
- **说明**: 属性值

### EditorAPI.get_cue_data_from_map
**描述**: 获取地图中的Cue数据

```lua
EditorAPI.get_cue_data_from_map()
```

#### 返回值
- **类型**: `Str`
- **说明**: cue_json

### EditorAPI.get_custom_folder_key
**描述**: 获取自定义文件夹Key

```lua
EditorAPI.get_custom_folder_key(package_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `package_id` | `Str` | 包ID |

#### 返回值
- **类型**: `Str`
- **说明**: 文件夹Key

### EditorAPI.get_editor_log
**描述**: 获取日志

```lua
EditorAPI.get_editor_log()
```

#### 返回值
- **类型**: `Str`
- **说明**: 日志内容

### EditorAPI.get_eui_3d_layer_prefab_data
**描述**: 获取EUI 3D Layer预设数据

```lua
EditorAPI.get_eui_3d_layer_prefab_data(node_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 3D Layer节点ID |

#### 返回值
- **类型**: `Dict`
- **说明**: 预设数据字典

### EditorAPI.get_eui_node_attr
**描述**: 获取EUI节点属性

```lua
EditorAPI.get_eui_node_attr(node_id, attr_name)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 节点ID |
| `attr_name` | `Str` | 属性名 |

#### 返回值
- **类型**: `ETypeMeta`
- **说明**: 属性值

### EditorAPI.get_eui_node_children
**描述**: 获取EUI节点子节点列表

```lua
EditorAPI.get_eui_node_children(node_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 节点ID |

#### 返回值
- **类型**: `List`
- **说明**: 子节点ID列表

### EditorAPI.get_eui_node_ids_by_name
**描述**: 按名称查询EUI节点

```lua
EditorAPI.get_eui_node_ids_by_name(name)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `name` | `Str` | 节点名称 |

#### 返回值
- **类型**: `List`
- **说明**: EUI节点ID列表

### EditorAPI.get_eui_node_parent
**描述**: 获取EUI节点父节点ID

```lua
EditorAPI.get_eui_node_parent(node_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 节点ID |

#### 返回值
- **类型**: `ENode`
- **说明**: 父节点ID

### EditorAPI.get_eui_node_type
**描述**: 获取EUI节点类型

```lua
EditorAPI.get_eui_node_type(node_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 节点ID |

#### 返回值
- **类型**: `Str`
- **说明**: 节点类型字符串

### EditorAPI.get_eui_tree_data
**描述**: 获取EUI树状数据

```lua
EditorAPI.get_eui_tree_data()
```

#### 返回值
- **类型**: `Dict`
- **说明**: UI树数据

### EditorAPI.get_model_animations
**描述**: 获取模型动画列表

```lua
EditorAPI.get_model_animations(controller_id, keyword)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `controller_id` | `Str` | controller_id |
| `keyword` | `Str` | 关键字过滤（可选） |

#### 返回值
- **类型**: `List`
- **说明**: 动画列表

### EditorAPI.get_package_all_prefab_metas
**描述**: 获取所有预设Meta

```lua
EditorAPI.get_package_all_prefab_metas()
```

#### 返回值
- **类型**: `SELuaTable`
- **说明**: 所有Meta数据

### EditorAPI.get_package_editable_params
**描述**: 获取包可编辑参数

```lua
EditorAPI.get_package_editable_params(package_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `package_id` | `Str` | 包ID |

#### 返回值
- **类型**: `List`
- **说明**: 参数列表

### EditorAPI.get_package_id_by_index
**描述**: 按索引获取包ID

```lua
EditorAPI.get_package_id_by_index(index)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `index` | `Int` | 索引 |

#### 返回值
- **类型**: `Str`
- **说明**: 包ID

### EditorAPI.get_package_id_list
**描述**: 获取所有包ID列表

```lua
EditorAPI.get_package_id_list()
```

#### 返回值
- **类型**: `List`
- **说明**: 包ID列表

### EditorAPI.get_package_prefab_folder_data
**描述**: 获取文件夹数据

```lua
EditorAPI.get_package_prefab_folder_data(package_id, folder_key)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `package_id` | `Str` | 包ID |
| `folder_key` | `Str` | 文件夹Key |

#### 返回值
- **类型**: `SELuaTable`
- **说明**: 文件夹数据

### EditorAPI.get_package_prefab_folder_keys
**描述**: 获取包内文件夹Key列表

```lua
EditorAPI.get_package_prefab_folder_keys(package_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `package_id` | `Str` | 包ID |

#### 返回值
- **类型**: `List`
- **说明**: 文件夹Key列表

### EditorAPI.get_prefab_default_data
**描述**: 获取预设默认数据

```lua
EditorAPI.get_prefab_default_data(prefab_type)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `prefab_type` | `Str` | 预设类型 |

#### 返回值
- **类型**: `SELuaTable`
- **说明**: 默认数据

### EditorAPI.get_prefab_eids_by_type
**描述**: 按类型获取预设ID

```lua
EditorAPI.get_prefab_eids_by_type(prefab_type)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `prefab_type` | `Str` | 预设类型 |

#### 返回值
- **类型**: `List`
- **说明**: 预设ID列表

### EditorAPI.get_prefab_icon_path
**描述**: 获取预设图标路径

```lua
EditorAPI.get_prefab_icon_path(asset_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_id` | `Str` | 预设ID |

#### 返回值
- **类型**: `Str`
- **说明**: 图标路径

### EditorAPI.get_terrain_blend_map
**描述**: 获取地形材质混合贴图

```lua
EditorAPI.get_terrain_blend_map(unit_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |

#### 返回值
- **类型**: `List`
- **说明**: 贴图数据

### EditorAPI.get_terrain_blend_weights_at
**描述**: 获取指定位置的纹理槽权重百分比

```lua
EditorAPI.get_terrain_blend_weights_at(unit_id, x, z)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `x` | `Int` | X坐标 |
| `z` | `Int` | Z坐标 |

#### 返回值
- **类型**: `List`
- **说明**: 4个槽的权重百分比[slot1,slot2,slot3,slot4]

### EditorAPI.get_terrain_height_at
**描述**: 获取地形指定位置高度

```lua
EditorAPI.get_terrain_height_at(unit_id, x, z)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `x` | `Int` | X坐标 |
| `z` | `Int` | Z坐标 |

#### 返回值
- **类型**: `Float`
- **说明**: 高度值

### EditorAPI.get_terrain_height_at_world_pos
**描述**: 获取世界坐标处的地形高度

```lua
EditorAPI.get_terrain_height_at_world_pos(unit_id, world_x, world_z)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `world_x` | `Float` | 世界X |
| `world_z` | `Float` | 世界Z |

#### 返回值
- **类型**: `Float`
- **说明**: 世界Y高度

### EditorAPI.get_terrain_height_map
**描述**: 获取地形高度图

```lua
EditorAPI.get_terrain_height_map(unit_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |

#### 返回值
- **类型**: `List`
- **说明**: 高度图数据

### EditorAPI.get_terrain_info
**描述**: 获取地形基础信息

```lua
EditorAPI.get_terrain_info(unit_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |

#### 返回值
- **类型**: `SELuaTable`
- **说明**: 地形信息

### EditorAPI.get_terrain_material_params
**描述**: 获取地形材质参数

```lua
EditorAPI.get_terrain_material_params(unit_id, slot_index)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `slot_index` | `Int` | 槽位索引1-4 |

#### 返回值
- **类型**: `SELuaTable`
- **说明**: 材质参数

### EditorAPI.get_terrain_size_limits
**描述**: 获取地形尺寸限制

```lua
EditorAPI.get_terrain_size_limits()
```

#### 返回值
- **类型**: `SELuaTable`
- **说明**: 尺寸限制

### EditorAPI.get_terrain_texture_id
**描述**: 获取地形纹理ID

```lua
EditorAPI.get_terrain_texture_id(unit_id, slot_index)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `slot_index` | `Int` | 槽位索引1-4 |

#### 返回值
- **类型**: `Int`
- **说明**: 纹理ID

### EditorAPI.get_terrain_tint_color_at
**描述**: 获取指定位置的染色颜色

```lua
EditorAPI.get_terrain_tint_color_at(unit_id, x, z)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `x` | `Int` | X坐标 |
| `z` | `Int` | Z坐标 |

#### 返回值
- **类型**: `SELuaTable`
- **说明**: {r,g,b,alpha} 颜色值0~255

### EditorAPI.get_terrain_tint_map
**描述**: 获取地形染色贴图

```lua
EditorAPI.get_terrain_tint_map(unit_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |

#### 返回值
- **类型**: `List`
- **说明**: 贴图数据

### EditorAPI.get_unit_attr_meta_list
**描述**: 获取预设属性Meta列表

```lua
EditorAPI.get_unit_attr_meta_list(prefab_type)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `prefab_type` | `Str` | 预设类型 |

#### 返回值
- **类型**: `List`
- **说明**: 属性Meta列表

### EditorAPI.get_unit_meta_name
**描述**: 获取Meta名称

```lua
EditorAPI.get_unit_meta_name(prefab_type)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `prefab_type` | `Str` | 预设类型 |

#### 返回值
- **类型**: `Str`
- **说明**: Meta名称

### EditorAPI.get_unit_metas
**描述**: 获取预设Meta列表

```lua
EditorAPI.get_unit_metas(prefab_type)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `prefab_type` | `Str` | 预设类型 |

#### 返回值
- **类型**: `SELuaTable`
- **说明**: Meta数据

### EditorAPI.get_unit_root_type
**描述**: 获取预设根类型

```lua
EditorAPI.get_unit_root_type(prefab_type)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `prefab_type` | `Str` | 预设类型 |

#### 返回值
- **类型**: `Str`
- **说明**: 根类型

### EditorAPI.highlight_eui_node
**描述**: 高亮EUI节点

```lua
EditorAPI.highlight_eui_node(node_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 节点ID |

#### 返回值
- **类型**: `Dict`
- **说明**: 节点边界信息

### EditorAPI.init_preview_scene
**描述**: 初始化预览场景

```lua
EditorAPI.init_preview_scene(plugin_id, sub_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `plugin_id` | `Str` | plugin_id |
| `sub_id` | `Str` | sub_id |


### EditorAPI.is_in_3d_layer_edit_mode
**描述**: 当前是否处于场景界面编辑模式

```lua
EditorAPI.is_in_3d_layer_edit_mode()
```

#### 返回值
- **类型**: `Bool`
- **说明**: 是否处于3D编辑模式

### EditorAPI.is_in_eui_edit_mode
**描述**: 当前是否处于UI编辑模式

```lua
EditorAPI.is_in_eui_edit_mode()
```

#### 返回值
- **类型**: `Bool`
- **说明**: 是否处于UI编辑模式

### EditorAPI.is_meta_child
**描述**: 判断Meta继承关系

```lua
EditorAPI.is_meta_child(meta_type, target_meta_type)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `meta_type` | `Str` | Meta类型 |
| `target_meta_type` | `Str` | 目标Meta类型 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否为子类型

### EditorAPI.is_official_asset_id
**描述**: 是否官方预设ID

```lua
EditorAPI.is_official_asset_id(asset_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_id` | `Str` | 预设ID |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否官方

### EditorAPI.is_official_folder_key
**描述**: 是否官方文件夹Key

```lua
EditorAPI.is_official_folder_key(folder_key)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `folder_key` | `Str` | 文件夹Key |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否官方

### EditorAPI.is_terrain_unit
**描述**: 判断是否为地形单位

```lua
EditorAPI.is_terrain_unit(unit_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否地形

### EditorAPI.is_unit_meta
**描述**: 判断是否为预设Meta

```lua
EditorAPI.is_unit_meta(prefab_type)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `prefab_type` | `Str` | 预设类型 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否为Meta

### EditorAPI.load_terrain_map_file
**描述**: 从临时文件加载地形map数据（加载后自动删除文件）

```lua
EditorAPI.load_terrain_map_file(unit_id, map_type, filename)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `map_type` | `Str` | map类型: height/blend/tint/fluid |
| `filename` | `Str` | 文件名 |


### EditorAPI.log
**描述**: 输出日志

```lua
EditorAPI.log(content)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `content` | `Str` | 日志内容 |


### EditorAPI.modify_eui_3d_layer_prefab
**描述**: 修改EUI 3D Layer预设属性

```lua
EditorAPI.modify_eui_3d_layer_prefab(node_id, key, value)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 3D Layer节点ID |
| `key` | `Str` | 属性名 |
| `value` | `ETypeMeta` | 属性值 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.move_asset_folder_cmd
**描述**: 移动预设文件夹

```lua
EditorAPI.move_asset_folder_cmd(package_id, folder_key, new_parent_folder_key)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `package_id` | `Str` | 包ID |
| `folder_key` | `Str` | 文件夹Key |
| `new_parent_folder_key` | `Str` | 新父文件夹Key |


### EditorAPI.move_assets_to_folder_cmd
**描述**: 移动预设到文件夹

```lua
EditorAPI.move_assets_to_folder_cmd(package_id, folder_key, asset_ids)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `package_id` | `Str` | 包ID |
| `folder_key` | `Str` | 文件夹Key |
| `asset_ids` | `List` | 预设ID列表 |


### EditorAPI.open_eui_editor
**描述**: 打开UI编辑器

```lua
EditorAPI.open_eui_editor()
```

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.parse_asset_id
**描述**: 解析预设ID

```lua
EditorAPI.parse_asset_id(asset_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_id` | `Str` | 预设ID |

#### 返回值
- **类型**: `List`
- **说明**: 主键和子键

### EditorAPI.preview_model
**描述**: 预览模型

```lua
EditorAPI.preview_model(controller_id, model_path, target_x, target_y, target_z)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `controller_id` | `Str` | controller_id |
| `model_path` | `Str` | model_path |
| `target_x` | `Fixed` | target_x |
| `target_y` | `Fixed` | target_y |
| `target_z` | `Fixed` | target_z |


### EditorAPI.preview_pause_animation
**描述**: 预览暂停动画

```lua
EditorAPI.preview_pause_animation(controller_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `controller_id` | `Str` | controller_id |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.preview_play_animation
**描述**: 预览播放动画

```lua
EditorAPI.preview_play_animation(controller_id, anim_name)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `controller_id` | `Str` | controller_id |
| `anim_name` | `Str` | 动画名称 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.preview_prefab
**描述**: 预览预设

```lua
EditorAPI.preview_prefab(controller_id, prefab_id, target_x, target_y, target_z)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `controller_id` | `Str` | controller_id |
| `prefab_id` | `Int` | prefab_id |
| `target_x` | `Fixed` | 目标X |
| `target_y` | `Fixed` | 目标Y |
| `target_z` | `Fixed` | 目标Z |


### EditorAPI.preview_resume_animation
**描述**: 预览恢复动画

```lua
EditorAPI.preview_resume_animation(controller_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `controller_id` | `Str` | controller_id |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.preview_seek_animation
**描述**: 预览跳转动画

```lua
EditorAPI.preview_seek_animation(controller_id, time_seconds)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `controller_id` | `Str` | controller_id |
| `time_seconds` | `Fixed` | 时间(秒) |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.preview_sfx
**描述**: 预览特效

```lua
EditorAPI.preview_sfx(controller_id, sfx_path, target_x, target_y, target_z)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `controller_id` | `Str` | controller_id |
| `sfx_path` | `Str` | sfx特效路径 |
| `target_x` | `Fixed` | 目标X |
| `target_y` | `Fixed` | 目标Y |
| `target_z` | `Fixed` | 目标Z |


### EditorAPI.preview_stop_animation
**描述**: 预览停止动画

```lua
EditorAPI.preview_stop_animation(controller_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `controller_id` | `Str` | controller_id |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.remove_asset_cmd
**描述**: 删除预设

```lua
EditorAPI.remove_asset_cmd(asset_id_list, package_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_id_list` | `List` | 预设ID列表 |
| `package_id` | `Str` | 包ID |


### EditorAPI.remove_sub_asset_cmd
**描述**: 删除子预设

```lua
EditorAPI.remove_sub_asset_cmd(asset_key)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_key` | `Str` | 预设Key |


### EditorAPI.rename_asset_folder_cmd
**描述**: 重命名预设文件夹

```lua
EditorAPI.rename_asset_folder_cmd(package_id, folder_key, new_name)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `package_id` | `Str` | 包ID |
| `folder_key` | `Str` | 文件夹Key |
| `new_name` | `Str` | 新名称 |


### EditorAPI.replace_terrain_blend_map
**描述**: 直接替换地形材质混合贴图（全量覆写）

```lua
EditorAPI.replace_terrain_blend_map(unit_id, blend_data)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `blend_data` | `List` | 完整贴图数据 |


### EditorAPI.replace_terrain_height_map
**描述**: 直接替换地形高度图（全量覆写，跳过delta计算）

```lua
EditorAPI.replace_terrain_height_map(unit_id, height_data)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `height_data` | `List` | 完整高度图数据 |


### EditorAPI.replace_terrain_tint_map
**描述**: 直接替换地形染色贴图（全量覆写）

```lua
EditorAPI.replace_terrain_tint_map(unit_id, tint_data)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `tint_data` | `List` | 完整贴图数据 |


### EditorAPI.reset_asset_cmd
**描述**: 重置预设数据

```lua
EditorAPI.reset_asset_cmd(asset_id, package_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `asset_id` | `Str` | 预设ID |
| `package_id` | `Str` | 包ID |


### EditorAPI.run_game
**描述**: 开始试玩

```lua
EditorAPI.run_game()
```


### EditorAPI.save_cue_data_to_map
**描述**: 保存Cue数据到地图

```lua
EditorAPI.save_cue_data_to_map(cue_json)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `cue_json` | `Str` | cue_json |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.save_terrain_map_file
**描述**: 导出地形map数据到临时文件

```lua
EditorAPI.save_terrain_map_file(unit_id, map_type)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `map_type` | `Str` | map类型: height/blend/tint/fluid |

#### 返回值
- **类型**: `Str`
- **说明**: 导出的文件名，失败返回空字符串

### EditorAPI.set_camera_distance
**描述**: 设置相机距离

```lua
EditorAPI.set_camera_distance(controller_id, distance)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `controller_id` | `Str` | controller_id |
| `distance` | `Fixed` | distance |


### EditorAPI.set_camera_orbit
**描述**: 设置相机轨道

```lua
EditorAPI.set_camera_orbit(controller_id, azimuth, elevation, distance, target_x, target_y, target_z)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `controller_id` | `Str` | controller_id |
| `azimuth` | `Fixed` | 方位角 |
| `elevation` | `Fixed` | 仰角 |
| `distance` | `Fixed` | 距离 |
| `target_x` | `Fixed` | 目标X |
| `target_y` | `Fixed` | 目标Y |
| `target_z` | `Fixed` | 目标Z |


### EditorAPI.set_eui_button_enabled
**描述**: 设置EUI按钮节点启用状态

```lua
EditorAPI.set_eui_button_enabled(node_id, enabled)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `EButton` | 节点ID |
| `enabled` | `Bool` | 是否启用 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_button_font_size
**描述**: 设置EUI按钮节点文字字号

```lua
EditorAPI.set_eui_button_font_size(node_id, font_size)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `EButton` | 节点ID |
| `font_size` | `Int` | 字号 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_button_normal_image
**描述**: 设置EUI按钮节点常态图片

```lua
EditorAPI.set_eui_button_normal_image(node_id, texture_path)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `EButton` | 节点ID |
| `texture_path` | `Str` | 图片资源路径 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_button_pressed_image
**描述**: 设置EUI按钮节点按下图片

```lua
EditorAPI.set_eui_button_pressed_image(node_id, texture_path)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `EButton` | 节点ID |
| `texture_path` | `Str` | 图片资源路径 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_button_text
**描述**: 设置EUI按钮节点文字

```lua
EditorAPI.set_eui_button_text(node_id, text)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `EButton` | 节点ID |
| `text` | `Str` | 文字内容 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_button_text_color
**描述**: 设置EUI按钮节点文字颜色

```lua
EditorAPI.set_eui_button_text_color(node_id, r, g, b, a)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `EButton` | 节点ID |
| `r` | `Int` | R |
| `g` | `Int` | G |
| `b` | `Int` | B |
| `a` | `Int` | A |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_image_color
**描述**: 设置EUI图片节点颜色

```lua
EditorAPI.set_eui_image_color(node_id, r, g, b, a)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `EImage` | 节点ID |
| `r` | `Int` | R |
| `g` | `Int` | G |
| `b` | `Int` | B |
| `a` | `Int` | A |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_image_texture
**描述**: 设置EUI图片节点贴图

```lua
EditorAPI.set_eui_image_texture(node_id, texture_path)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `EImage` | 节点ID |
| `texture_path` | `Str` | 图片资源路径 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_input_field_placeholder
**描述**: 设置EUI输入框占位文字

```lua
EditorAPI.set_eui_input_field_placeholder(node_id, placeholder)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `EInputField` | 节点ID |
| `placeholder` | `Str` | 占位文字 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_input_field_text
**描述**: 设置EUI输入框内容

```lua
EditorAPI.set_eui_input_field_text(node_id, text)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `EInputField` | 节点ID |
| `text` | `Str` | 文字内容 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_label_background_color
**描述**: 设置EUI文本节点背景颜色

```lua
EditorAPI.set_eui_label_background_color(node_id, r, g, b, a)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ELabel` | 节点ID |
| `r` | `Int` | R |
| `g` | `Int` | G |
| `b` | `Int` | B |
| `a` | `Int` | A |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_label_background_opacity
**描述**: 设置EUI文本节点背景不透明度

```lua
EditorAPI.set_eui_label_background_opacity(node_id, opacity)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ELabel` | 节点ID |
| `opacity` | `Float` | 不透明度0~1 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_label_color
**描述**: 设置EUI文本节点颜色

```lua
EditorAPI.set_eui_label_color(node_id, r, g, b, a)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ELabel` | 节点ID |
| `r` | `Int` | R |
| `g` | `Int` | G |
| `b` | `Int` | B |
| `a` | `Int` | A |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_label_font
**描述**: 设置EUI文本节点字体

```lua
EditorAPI.set_eui_label_font(node_id, font_key)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ELabel` | 节点ID |
| `font_key` | `Str` | 字体路径 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_label_font_size
**描述**: 设置EUI文本节点字号

```lua
EditorAPI.set_eui_label_font_size(node_id, font_size)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ELabel` | 节点ID |
| `font_size` | `Int` | 字号 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_label_outline_color
**描述**: 设置EUI文本节点描边颜色

```lua
EditorAPI.set_eui_label_outline_color(node_id, r, g, b, a)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ELabel` | 节点ID |
| `r` | `Int` | R |
| `g` | `Int` | G |
| `b` | `Int` | B |
| `a` | `Int` | A |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_label_outline_enabled
**描述**: 设置EUI文本节点描边开关

```lua
EditorAPI.set_eui_label_outline_enabled(node_id, enabled)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ELabel` | 节点ID |
| `enabled` | `Bool` | 是否开启 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_label_outline_opacity
**描述**: 设置EUI文本节点描边不透明度

```lua
EditorAPI.set_eui_label_outline_opacity(node_id, opacity)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ELabel` | 节点ID |
| `opacity` | `Float` | 不透明度0~1 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_label_outline_width
**描述**: 设置EUI文本节点描边宽度

```lua
EditorAPI.set_eui_label_outline_width(node_id, width)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ELabel` | 节点ID |
| `width` | `Float` | 描边宽度 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_label_shadow_color
**描述**: 设置EUI文本节点阴影颜色

```lua
EditorAPI.set_eui_label_shadow_color(node_id, r, g, b, a)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ELabel` | 节点ID |
| `r` | `Int` | R |
| `g` | `Int` | G |
| `b` | `Int` | B |
| `a` | `Int` | A |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_label_shadow_enabled
**描述**: 设置EUI文本节点阴影开关

```lua
EditorAPI.set_eui_label_shadow_enabled(node_id, enabled)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ELabel` | 节点ID |
| `enabled` | `Bool` | 是否开启 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_label_shadow_x_offset
**描述**: 设置EUI文本节点阴影X偏移

```lua
EditorAPI.set_eui_label_shadow_x_offset(node_id, x_offset)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ELabel` | 节点ID |
| `x_offset` | `Float` | X偏移 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_label_shadow_y_offset
**描述**: 设置EUI文本节点阴影Y偏移

```lua
EditorAPI.set_eui_label_shadow_y_offset(node_id, y_offset)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ELabel` | 节点ID |
| `y_offset` | `Float` | Y偏移 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_label_text
**描述**: 设置EUI文本节点内容

```lua
EditorAPI.set_eui_label_text(node_id, text)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ELabel` | 节点ID |
| `text` | `Str` | 文字内容 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_node_attr
**描述**: 设置EUI节点属性（通用）

```lua
EditorAPI.set_eui_node_attr(node_id, attr_name, value)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 节点ID |
| `attr_name` | `Str` | 属性名 |
| `value` | `ETypeMeta` | 属性值 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_node_attrs
**描述**: 批量设置EUI节点属性

```lua
EditorAPI.set_eui_node_attrs(node_id, attr_dict)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 节点ID |
| `attr_dict` | `Dict` | 属性字典 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_node_canvas_visible
**描述**: 设置EUI节点可见性

```lua
EditorAPI.set_eui_node_canvas_visible(node_id, visible)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 节点ID |
| `visible` | `Bool` | 是否可见 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_node_name
**描述**: 设置EUI节点名称

```lua
EditorAPI.set_eui_node_name(node_id, name)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 节点ID |
| `name` | `Str` | 节点名称 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_node_opacity
**描述**: 设置EUI节点透明度

```lua
EditorAPI.set_eui_node_opacity(node_id, opacity)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 节点ID |
| `opacity` | `Float` | 透明度0~1 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_node_parent
**描述**: 设置EUI节点父节点

```lua
EditorAPI.set_eui_node_parent(node_id, new_parent_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 节点ID |
| `new_parent_id` | `ENode` | 目标父节点ID |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_node_pos
**描述**: 设置EUI节点位置

```lua
EditorAPI.set_eui_node_pos(node_id, x, y)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 节点ID |
| `x` | `Float` | x坐标 |
| `y` | `Float` | y坐标 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_node_sibling_index
**描述**: 设置EUI节点同级顺序

```lua
EditorAPI.set_eui_node_sibling_index(node_id, index)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 节点ID |
| `index` | `Int` | 目标索引 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_node_size
**描述**: 设置EUI节点尺寸

```lua
EditorAPI.set_eui_node_size(node_id, width, height)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 节点ID |
| `width` | `Float` | 宽度 |
| `height` | `Float` | 高度 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_node_touch_enabled
**描述**: 设置EUI节点交互开关

```lua
EditorAPI.set_eui_node_touch_enabled(node_id, enabled)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 节点ID |
| `enabled` | `Bool` | 是否可交互 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_node_visible
**描述**: 设置EUI节点编辑器可见性

```lua
EditorAPI.set_eui_node_visible(node_id, visible)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `ENode` | 节点ID |
| `visible` | `Bool` | 是否可见 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_progressbar_max
**描述**: 设置EUI进度条最大值

```lua
EditorAPI.set_eui_progressbar_max(node_id, max_value)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `EProgressbar` | 节点ID |
| `max_value` | `Int` | 最大进度值 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_progressbar_min
**描述**: 设置EUI进度条最小值

```lua
EditorAPI.set_eui_progressbar_min(node_id, min_value)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `EProgressbar` | 节点ID |
| `min_value` | `Int` | 最小进度值 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_progressbar_transition
**描述**: 设置EUI进度条过渡进度

```lua
EditorAPI.set_eui_progressbar_transition(node_id, value, duration)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `EProgressbar` | 节点ID |
| `value` | `Int` | 目标进度值 |
| `duration` | `Float` | 过渡时间(秒) |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_eui_progressbar_value
**描述**: 设置EUI进度条当前值

```lua
EditorAPI.set_eui_progressbar_value(node_id, value)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `node_id` | `EProgressbar` | 节点ID |
| `value` | `Int` | 当前进度值 |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.set_model_position
**描述**: 设置模型位置

```lua
EditorAPI.set_model_position(controller_id, x, y, z)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `controller_id` | `Str` | controller_id |
| `x` | `Fixed` | x |
| `y` | `Fixed` | y |
| `z` | `Fixed` | z |


### EditorAPI.set_model_rotation
**描述**: 设置模型旋转

```lua
EditorAPI.set_model_rotation(controller_id, yaw, pitch, roll)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `controller_id` | `Str` | controller_id |
| `yaw` | `Fixed` | yaw |
| `pitch` | `Fixed` | pitch |
| `roll` | `Fixed` | roll |


### EditorAPI.set_terrain_blend_map
**描述**: 设置地形材质混合贴图

```lua
EditorAPI.set_terrain_blend_map(unit_id, blend_data)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `blend_data` | `List` | 贴图数据 |


### EditorAPI.set_terrain_blend_weights
**描述**: 批量设置地形纹理权重

```lua
EditorAPI.set_terrain_blend_weights(unit_id, slot1_weights, slot2_weights, slot3_weights, slot4_weights)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `slot1_weights` | `List` | 槽1权重列表 |
| `slot2_weights` | `List` | 槽2权重列表 |
| `slot3_weights` | `List` | 槽3权重列表 |
| `slot4_weights` | `List` | 槽4权重列表 |


### EditorAPI.set_terrain_blend_weights_at
**描述**: 设置指定位置的纹理槽权重百分比

```lua
EditorAPI.set_terrain_blend_weights_at(unit_id, x, z, weights)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `x` | `Int` | X坐标 |
| `z` | `Int` | Z坐标 |
| `weights` | `List` | 4个槽的权重百分比 |


### EditorAPI.set_terrain_height_at
**描述**: 设置地形指定位置高度

```lua
EditorAPI.set_terrain_height_at(unit_id, x, z, height)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `x` | `Int` | X坐标 |
| `z` | `Int` | Z坐标 |
| `height` | `Int` | 高度值 |


### EditorAPI.set_terrain_height_map
**描述**: 设置地形高度图

```lua
EditorAPI.set_terrain_height_map(unit_id, height_data)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `height_data` | `List` | 高度图数据 |


### EditorAPI.set_terrain_material_params
**描述**: 设置地形材质参数

```lua
EditorAPI.set_terrain_material_params(unit_id, slot_index, params)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `slot_index` | `Int` | 槽位索引1-4 |
| `params` | `SELuaTable` | 材质参数 |


### EditorAPI.set_terrain_texture_id
**描述**: 设置地形纹理ID

```lua
EditorAPI.set_terrain_texture_id(unit_id, slot_index, texture_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `slot_index` | `Int` | 槽位索引1-4 |
| `texture_id` | `Int` | 纹理ID |


### EditorAPI.set_terrain_tint_color_at
**描述**: 设置指定位置的染色颜色

```lua
EditorAPI.set_terrain_tint_color_at(unit_id, x, z, r, g, b, alpha)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `x` | `Int` | X坐标 |
| `z` | `Int` | Z坐标 |
| `r` | `Int` | R 0~255 |
| `g` | `Int` | G 0~255 |
| `b` | `Int` | B 0~255 |
| `alpha` | `Int` | Alpha强度 0~255 |


### EditorAPI.set_terrain_tint_colors
**描述**: 批量设置地形染色

```lua
EditorAPI.set_terrain_tint_colors(unit_id, r_list, g_list, b_list, alpha_list)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `r_list` | `List` | R通道列表 |
| `g_list` | `List` | G通道列表 |
| `b_list` | `List` | B通道列表 |
| `alpha_list` | `List` | Alpha通道列表 |


### EditorAPI.set_terrain_tint_map
**描述**: 设置地形染色贴图

```lua
EditorAPI.set_terrain_tint_map(unit_id, tint_data)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `tint_data` | `List` | 贴图数据 |


### EditorAPI.run_game
**描述**: 开始试玩

> 常规 CLI 试玩控制优先用 `$CLI play start`；此条保留为 API 参考字典。

```lua
EditorAPI.run_game()
```


### EditorAPI.start_preview_stream
**描述**: 启动预览帧流

```lua
EditorAPI.start_preview_stream(controller_id, width, height)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `controller_id` | `Str` | controller_id |
| `width` | `Int` | 宽度 |
| `height` | `Int` | 高度 |


### EditorAPI.stop_game
**描述**: 停止试玩

> 常规 CLI 试玩控制优先用 `$CLI play stop`；此条保留为 API 参考字典。

```lua
EditorAPI.stop_game()
```


### EditorAPI.stop_preview_stream
**描述**: 停止预览帧流

```lua
EditorAPI.stop_preview_stream(controller_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `controller_id` | `Str` | 控制器ID |


### EditorAPI.switch_to_3d_layer_edit_mode
**描述**: 切换到场景界面预设编辑模式

```lua
EditorAPI.switch_to_3d_layer_edit_mode(layer_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `layer_id` | `ENode` | 3D Layer节点ID |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.switch_to_normal_canvas_edit_mode
**描述**: 切换回普通画布编辑模式

```lua
EditorAPI.switch_to_normal_canvas_edit_mode()
```

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.sync_asset_from_unit_cmd
**描述**: 从单位同步预设数据

```lua
EditorAPI.sync_asset_from_unit_cmd(unit_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |


### EditorAPI.sync_eui_3d_layer_child
**描述**: 修改EUI 3D Layer子节点数据

```lua
EditorAPI.sync_eui_3d_layer_child(layer_node_id, child_node_id)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `layer_node_id` | `ENode` | 3D Layer节点ID |
| `child_node_id` | `ENode` | 子节点ID |

#### 返回值
- **类型**: `Bool`
- **说明**: 是否成功

### EditorAPI.take_screenshot
**描述**: 截取当前屏幕并保存为图片文件

> 常规 CLI 截图优先用 `$CLI screenshot <game|editor> [-o <path>] [--stdout] [--no-clobber]`；此条保留为 API 参考字典。

```lua
EditorAPI.take_screenshot()
```

#### 返回值
- **类型**: `Str`
- **说明**: 截图保存路径

### EditorAPI.take_screenshot_with_size
**描述**: 截取当前屏幕并保存为指定尺寸的图片文件

> 常规 CLI 截图优先用 `$CLI screenshot <game|editor> [-o <path>] [--stdout] [--no-clobber]`；此条保留为 API 参考字典。

```lua
EditorAPI.take_screenshot_with_size(width, height)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `width` | `Int` | 宽度 |
| `height` | `Int` | 高度 |

#### 返回值
- **类型**: `Str`
- **说明**: 截图保存路径

### EditorAPI.terrain_grid_to_world_pos
**描述**: 地形网格坐标转世界坐标

```lua
EditorAPI.terrain_grid_to_world_pos(unit_id, grid_x, grid_z)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `grid_x` | `Int` | 网格X |
| `grid_z` | `Int` | 网格Z |

#### 返回值
- **类型**: `List`
- **说明**: 世界坐标[x,y,z]

### EditorAPI.unpack_native_icon_url
**描述**: 解包原生图标URL

```lua
EditorAPI.unpack_native_icon_url(icon_url, need_res_prefix)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `icon_url` | `Str` | 图标URL |
| `need_res_prefix` | `Bool` | 是否需要res前缀 |

#### 返回值
- **类型**: `Str`
- **说明**: 解包后路径

### EditorAPI.world_pos_to_terrain_grid
**描述**: 世界坐标转地形网格坐标

```lua
EditorAPI.world_pos_to_terrain_grid(unit_id, world_x, world_y, world_z)
```

#### 参数列表:
| 参数 | 类型 | 说明 |
| --- | --- | --- |
| `unit_id` | `Int` | 单位ID |
| `world_x` | `Float` | 世界X |
| `world_y` | `Float` | 世界Y |
| `world_z` | `Float` | 世界Z |

#### 返回值
- **类型**: `SELuaTable`
- **说明**: {grid_x, grid_z} 网格坐标

