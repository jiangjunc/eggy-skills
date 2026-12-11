# EUI API 事实核验清单

> 本文件记录**已被实证验证**的 EUI API 行为陷阱与可用模式。
>
> 📌 **维护原则**:只收录踩过的坑(实证 > 推测),不试图穷举所有 API。每条目附验证源 + 验证日期,半年未触发的旧条目可在归档时降级为附录。
>
> 📌 **使用方式**:在生成涉及染色、点击、可视节点的 EUI 代码前,先查本表;若用到的 API 不在本表中,可参考 目标工程的 `EggyAPI.lua` 直接核对方法签名。

---

## 索引

| API / 模式 | 类目 | 状态 | 锚点 |
|---|---|---|---|
| `EUIImage.Color` 属性 | EUIImage | ✅ 生效 | [#fact-1](#fact-1-euiimagecolor-属性生效) |
| `EUIImage` + `OnClicked` 当作色块按钮 | EUIImage | ✅ 推荐模式 | [#fact-2](#fact-2-euiimage-当作色块按钮可点击) |
| `_createColorBtn` 工具函数 | pattern | ✅ 推荐 | [#fact-3](#fact-3-_createcolorbtn-工具函数推荐复用) |

---

## fact-1 · `EUIImage.Color` 属性生效

| 字段 | 内容 |
|---|---|
| **API** | `EUIImage.Color` 属性（创建参数 `Color = Color.New(...)` / 运行时直写 `img.Color = ...`） |
| **已验证行为** | **生效**。接受 `Color.New(R, G, B, A)`,RGBA 范围均为 0~255。对于纯白底图(如 `11017 = img_editor_09.png`),染色等价于将整张图染色为目标颜色。<br>改色一律直写 `img.Color = Color.New(...)`。 |
| **验证源** | 试玩实测 + [`styles/gm-panel-dark-bookmark/STYLE-table.lua`](../styles/gm-panel-dark-bookmark/STYLE-table.lua) v3 试玩验证(2026-05-13) |
| **推荐方案** | 用 `11017`(纯白色块)作为 base image,通过 `Color` 字段或 `img.Color = ...` 获得任意纯色块 |
| **验证日期** | 2026-05-13 |

### 正例

```lua
-- ✅ Color 字段生效,渲染为深蓝灰色块
local card = _world:CreateUnit("EUIImage", { Parent = parent,
    Image = "official://image/11017",                              -- 纯白色块底图
    Color = Color.New(34, 44, 66, 255),        -- → 实际渲染为 #222c42
    StretchArea = Vector4.New(6, 6, 6, 6),
    Position = Vector2.New(100, 100),
    Size = Vector2.New(200, 50),
})

-- 运行时改色也生效（直写 Color 属性）
card.Color = Color.New(20, 26, 42, 255)      -- → 改为 #141a2a
```

---

## fact-2 · `EUIImage` 当作色块按钮(可点击)

| 字段 | 内容 |
|---|---|
| **API** | `EUIImage` 节点 + `TouchEnabled = true` + `OnClicked` 事件 |
| **已验证行为** | **可用**。`EUIImage` 在 `TouchEnabled = true` 时可触发 `OnClicked` 事件,与 `EUIButton.OnClicked` 行为一致;**且 `EUIImage` 支持 `Color` 直写**(见 fact-1)。这两个特性合在一起,使 `EUIImage` 成为"色块自造按钮"的天然载体 |
| **验证源** | `EggyAPI.lua:2517-2657` `EUIImage` 类继承自 `EUINodeBase`,基类提供 `OnClicked`、`TouchEnabled`、`SwallowTouchEnabled` 等通用属性与事件 + [`styles/gm-panel-dark-bookmark/STYLE-table.lua`](../styles/gm-panel-dark-bookmark/STYLE-table.lua) v4 试玩验证(2026-05-13) |
| **推荐方案** | 需要纯色色块当按钮（无图素材）时用此模式；若只是想给现有按钮图染色，优先用 `EUIButton` 的三态字段 `ButtonNormalColor` 等（见 [`api-button.md`](./api-button.md)），保留按钮交互/九宫格/文本能力 |
| **验证日期** | 2026-05-13 |

### 正例

```lua
-- ✅ 色块按钮 = EUIImage + TouchEnabled + OnClicked
local btn = _world:CreateUnit("EUIImage", { Parent = parent,
    Image = "official://image/11017",                              -- 纯白色块
    Color = Color.New(28, 36, 54, 255),        -- 深底
    StretchArea = Vector4.New(4, 4, 4, 4),
    Position = Vector2.New(100, 100),
    Size = Vector2.New(64, 28),
    TouchEnabled = true,                        -- ⭐ 关键
    SwallowTouchEnabled = true,                 -- 防止穿透到下方
})
btn.OnClicked:Connect(function(player)
    print("色块按钮被点击!")
end)
-- 内部叠 TextLabel 当按钮文字
_world:CreateUnit("EUITextLabel", { Parent = btn,
    Text = "确定",
    Position = Vector2.New(32, 14),
    Size = Vector2.New(64, 28),
    FontSize = 18,
    TextColor = Color.New(220, 228, 244, 255),
    TextHorizontalAlignment = 1,
    TextVerticalAlignment = 1,
    TouchEnabled = false,                       -- 文字不抢按钮的点击
})
```

---

## fact-3 · `_createColorBtn` 工具函数(推荐复用)

| 字段 | 内容 |
|---|---|
| **API** | 用户自定义工具函数,封装 fact-2 的"色块按钮"模式 |
| **已验证行为** | 在 GM 面板暗色书签风中已大量复用(8 个 Tab + 30+ 行内按钮 + 3 个角色管理按钮 + 关闭/刷新/清空),全部 OnClicked 触发正常 |
| **验证源** | [`styles/gm-panel-dark-bookmark/STYLE-table.lua`](../styles/gm-panel-dark-bookmark/STYLE-table.lua) 中的完整代码 |
| **推荐方案** | 任何 EUI 项目需要"染色按钮"时,直接复制此函数到自己代码中,**避免每次重复写 10 行 EUIImage + TextLabel + OnClicked 的样板代码** |
| **验证日期** | 2026-05-13 |

### 推荐函数实现(从 [`styles/gm-panel-dark-bookmark/STYLE-table.lua`](../styles/gm-panel-dark-bookmark/STYLE-table.lua) 摘)

```lua
-- 约定:EUIButton 使用三态字段 ButtonNormalColor/ButtonPressColor/ButtonDisableColor
-- 染色(multiply)。本函数适用于"纯色色块当按钮、无图素材"的场景;
-- 若只需给现有按钮图染色,直接用 EUIButton + ButtonNormalColor 即可。
local function _createColorBtn(parent, opts)
    -- opts: { name, x, y, w, h, color, stretchArea, onClick }
    local img = _world:CreateUnit("EUIImage", { Parent = parent,
        Name = opts.name or "color_btn",
        Image = "official://image/11017",                          -- 纯白色块,Color 字段染色
        Color = opts.color,
        StretchArea = opts.stretchArea or Vector4.New(4, 4, 4, 4),
        Position = Vector2.New(opts.x, opts.y),
        Size = Vector2.New(opts.w, opts.h),
        TouchEnabled = true,
        SwallowTouchEnabled = true,
    })
    if opts.onClick and img.OnClicked then
        img.OnClicked:Connect(function(player)
            pcall(opts.onClick, player)
        end)
    end
    return img
end

-- 使用示例
local btn = _createColorBtn(parent, {
    name = "btn_confirm",
    x = 100, y = 100,
    w = 80, h = 32,
    color = Color.New(28, 36, 54, 255),
    onClick = function() print("点击") end,
})
-- btn 是 EUIImage,可作父节点:创建文字时传 Parent = btn
```

---

## HTML→EUI 不可复刻特性对照(渐进式增长,踩坑追加)

> 在 HTML 预览到 Lua 翻译阶段,有些 CSS 特性 EUI 无法直接复刻,需要用近似方案。在此整理已踩过的对照,供翻译时参照。

| HTML/CSS 特性 | EUI 是否支持 | 推荐近似方案 |
|---|---|---|
| `clip-path` | ❌ 不支持 | 用色差(深色 + 浅色相邻)模拟"凸出/凹陷",如书签 Tab 用 `TAB_BG_DEEP_COLOR` vs `TAB_BG_RISE_COLOR` |
| `linear-gradient` | ❌ 不支持(需要专门渐变图素材) | 用色块叠多层 + 透明度近似;或换用渐变图按钮(如 10049/10047) |
| `box-shadow` | ❌ 不支持 | 在元素后/下方叠一层半透深色块作"阴影" |
| `:hover` 状态 | ❌ EUI 无 hover 事件 | 仅在 press 状态变色(`OnTouchBegan` 改 `Color`、`OnTouchEnded` 还原;EUIImage 无 `OnPressed/OnReleased`,二者仅 `EUISlider` 拥有)|
| `border` 边框 | ⚠️ 间接支持 | 在元素下方叠一层比元素稍大的色块作边框;或用 `EUIClippingNode` 复杂方案 |
| `border-radius` | ⚠️ 通过 StretchArea 间接支持 | `StretchArea` 用 9-slice 拉伸保持四角原形;但圆角程度由原图决定,不能任意调整 |
| `flex gap` | ❌ 不支持(无布局引擎) | 手动算坐标;每个子元素的 Position 自己加 padding |
| `position: absolute` | ✅ 默认就是 | EUI 所有节点都是绝对定位,无文档流概念 |
| 渐变背景 | ❌ 不支持 | 同 linear-gradient,用图素材或多层色块叠加 |
| 文字描边 | ⚠️ EUITextLabel 部分支持 | 见 `api-text-label.md` 的 `OutlineEnabled` 字段 |

---

## 维护说明

- **新增条目**:踩到新坑时,按本文件的"5 字段表格 + 反例/正例"格式追加
- **更新已有条目**:若编辑器版本升级导致行为变化,更新 "验证日期" 并加 "version note" 行,旧行为放 `<details>` 块保留
- **降级旧条目**:本仓 archive 操作时,半年未触发(无新引用)的旧条目可移到本文件末尾的"附录:历史陷阱"段落,但不删除
