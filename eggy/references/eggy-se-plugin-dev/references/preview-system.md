# 预览系统（Preview System）参考

> **定位**：本文档是 `ugc-plugin-dev` 技能中"模型 / 特效预览窗口"能力的完整集成指南。  
> **上游入口**：[`SKILL.md` → 步骤 9：模型 / 特效预览窗口](../SKILL.md#步骤-9模型--特效预览窗口)（简要指引与最小起步）  
> **接口来源**：[`api-reference.md`](./api-reference.md) 描述 PluginInterface；[`editor-api-se.md`](./editor-api-se.md)。
> **参考实现**：[`../lib/model_preview/orbit-camera.js`](../lib/model_preview/orbit-camera.js)（黑盒库）与 [`../lib/model_preview/index.html`](../lib/model_preview/index.html)（可裁剪参考页）

---

## 1. 概述

"预览系统"让 UGC 插件可以在自己的 Canvas 里实时渲染游戏引擎推送的**模型**或**特效**画面，开发者无需接触任何 3D 管线或 WebGL —— 后端按帧把引擎截图编码成 `data:image/png;base64,...` 字符串，前端只需要收帧、绘制、再通过 EditorAPI 反向调整相机即可。

支持能力：

- 🔍 模型/特效预览（路径驱动）
- 🎥 鼠标轨道相机：左键平移目标点、右键绕目标旋转、滚轮推拉距离
- 📡 后端主动推流：通过 `backendSignal` 单向异步信号，不是请求响应模式
- 🪟 多预览区共存：同一插件可以用不同 `sub_id` 开多个 Canvas，互不串扰
- 🎬 动画控制（状态同步编辑器支持，帧同步编辑器不支持）：播放 / 暂停 / 恢复 / 停止 / seek / 查询状态

后端推帧到前端 Canvas 的整体架构：

```
┌────────────────────────────────────────────────────────────────────────┐
│                   Preview System Data Flow                             │
├────────────────────────────────────────────────────────────────────────┤
│                                                                        │
│  Frontend (HTML/JS, Chrome 77)                 Backend (Python/PyQt5)  │
│  ────────────────────────────                 ───────────────────────  │
│                                                                        │
│   <canvas id="preview">                        PluginInterface         │
│        ▲                                       ├─ runEditorAPI()       │
│        │ drawImage(img)                        ├─ getPluginId() ───┐   │
│        │                                       └─ backendSignal ───┼─┐ │
│   Image.onload                                                     │ │ │
│        ▲                                                           │ │ │
│        │ img.src = "data:image/png;base64,..."                     │ │ │
│        │                                                           │ │ │
│   OrbitCamera._handleFrameReady(data)                              │ │ │
│        ▲                                                           │ │ │
│        │ {method:'frameReady', plugin_id, sub_id, data}            │ │ │
│        │                                                           │ │ │
│   backendSignal.connect(cb)◄────── Qt signal emit ◄──── EditorAPI ─┘ │ │
│                                       (frameReady)   (preview scene) │ │
│        │                                                             │ │
│        │ runEditorAPI('set_camera_orbit', [...])                     │ │
│        └──► QWebChannel ──────────────────► EditorAPI ◄──────────────┘ │
│                                             (set_camera_orbit,        │
│                                              preview_model, ...)      │
│                                                                        │
└────────────────────────────────────────────────────────────────────────┘
```

两条通道的语义区别：

- **请求响应通道**（`runEditorAPI` + 回调）：前端主动问、后端同步答，走 QWebChannel 正向 RPC。
- **单向推送通道**（`backendSignal` + `connect`）：后端主动推、前端被动收，走 Qt signal；**前端不能 reject**，只能按 `plugin_id + sub_id` 过滤丢弃。

---

## 2. 核心组件

`lib/model_preview/` 目录预置了两个协作组件，角色明确分工：

### 📦 `orbit-camera.js` —— 黑盒库

| 维度 | 说明 |
|---|---|
| **定位** | 封装帧流解码、`backendSignal` 过滤、相机节流（50ms）三件关键逻辑的**不可改**库 |
| **改动策略** | 本 change 生效后，**公开 API** 向后兼容；内部实现可改但不能破坏公开 API；破坏性改动须走独立 OpenSpec 变更 |
| **何时用** | 任何需要"轨道相机 + 帧流"的预览场景，**推荐直接引用而非重写** |
| **何时不用** | 用户明确"只要静态一帧"、"不要轨道相机"、"我自己写 3D"等场景可绕过本库直接用 `runEditorAPI` 与 `backendSignal` |

### 📄 `index.html` —— 可裁剪参考实现

| 维度 | 说明 |
|---|---|
| **定位** | 完整可运行的预览窗口示例（~613 行），包含工具栏 / 类型下拉 / 预设下拉 / Canvas / 调试面板 |
| **改动策略** | **可整体拷贝、可按需裁剪**；裁剪必须保留"最小集成骨架"（见下） |
| **何时用** | 用户需要功能完整的预览工具 / 作为学习范本 / 快速 POC |
| **何时改** | UI 主题不合、功能列不齐、需要自定义按钮或内嵌到其他面板 |

### ⚠️ 最小集成骨架（MUST 保留）

无论怎么裁剪，下面这 6 件事不能丢：

1. `<canvas>` 元素（`width` / `height` attribute 必须写，不能只在 CSS 里定尺寸）
2. `<script src="./orbit-camera.js">` 加载
3. 监听 `backendReady` 事件拿 `window.backend`
4. `await backend.getPluginId()` 拿插件唯一 ID
5. `new OrbitCamera(...)` → `orbit.init()` → `await orbit.initScene()`
6. 页面销毁时调 `orbit.destroy()`（防帧流泄漏）

---

## 3. 扩展的 PluginInterface 接口

除了 [`api-reference.md`](./api-reference.md) 已登记的 5 个基础方法外，预览系统还依赖**两个扩展接口**。

### 3.1 `backend.getPluginId()`

| 字段 | 内容 |
|---|---|
| **调用形态** | 异步（WebChannel 包装，支持 `await` 与回调两种形态） |
| **参数** | 无 |
| **返回** | `string` 形如 `"plugin_xxxx"`（同一插件实例内稳定，跨实例唯一） |
| **典型用途** | ① 作为 `init_preview_scene(plugin_id, sub_id)` 的第一个参数；② 作为 `backendSignal` payload 过滤的依据 |
| **事实源** | [`api-reference.md` → `getPluginId`](./api-reference.md#getpluginid) |

```javascript
// 推荐: await 形态
var pluginId = await backend.getPluginId();

// 兼容: 回调形态（Chrome 77 支持 await 语法，两种都可用）
backend.getPluginId(function(id) { /* ... */ });
```

### 3.2 `backend.backendSignal`

| 字段 | 内容 |
|---|---|
| **形态** | Qt signal（**不是方法**），通过 `connect/disconnect` 订阅 |
| **Payload** | `{method: string, plugin_id: string, sub_id: string, data: any}` |
| **已知 method** | `frameReady`：帧推送，`data` 为 `"data:image/png;base64,..."` 字符串 |
| **过滤要求** | ⚠️ 前端 **MUST** 检查 `payload.plugin_id === 本插件id && payload.sub_id === 本预览区id`，否则多插件/多预览区会收到彼此的帧 |
| **清理要求** | 页面销毁前 **MUST** 调 `backend.backendSignal.disconnect(callback)`；`OrbitCamera.destroy()` 内部已处理 |
| **事实源** | [`api-reference.md` → `backendSignal`](./api-reference.md#backendsignal) |

```javascript
function onSignal(payload) {
    if (!payload || payload.plugin_id !== MY_ID || payload.sub_id !== MY_SUB) return;
    if (payload.method === 'frameReady') { /* draw payload.data */ }
}
backend.backendSignal.connect(onSignal);
// 页面卸载时
backend.backendSignal.disconnect(onSignal);
```

---

## 4. EditorAPI 预览 API 链路

预览相关的 `EditorAPI` 分为**四组**：生命周期、资源加载、相机控制由帧同步编辑器和状态同步编辑器共同支持，动画控制仅由状态同步编辑器支持。每条 API 的完整签名回查对应原始文档。

### 4.1 场景生命周期（两类编辑器通用）

| API | 作用 | 编辑器接口 |
|---|---|---|
| `init_preview_scene(plugin_id, sub_id)` | 创建预览场景，返回 `controller_id` | [参考](./editor-api-se.md#statesynceditorapiinit_preview_scene) |
| `clear_preview(controller_id)` | 清除当前预览内容（场景保留） | [参考](./editor-api-se.md#statesynceditorapiclear_preview) |
| `destroy_preview_scene(controller_id)` | 销毁预览场景 | [参考](./editor-api-se.md#statesynceditorapidestroy_preview_scene) |
| `start_preview_stream(controller_id, w, h)` | 启动按帧推送 | [参考](./editor-api-se.md#statesynceditorapistart_preview_stream) |
| `stop_preview_stream(controller_id)` | 停止推送 | [参考](./editor-api-se.md#statesynceditorapistop_preview_stream) |

### 4.2 资源加载

| API | 作用 | 编辑器接口 |
|---|---|---|
| `preview_model(controller_id, model_path, x, y, z)` | 加载模型 | [参考](./editor-api-se.md#statesynceditorapipreview_model) ✅ |
| `preview_sfx(controller_id, sfx_path, x, y, z)` | 加载特效 | [参考](./editor-api-se.md#statesynceditorapipreview_sfx) ✅ |
| `preview_prefab(controller_id, prefab_id, x, y, z)` | 加载预设（按 ID） | [参考](./editor-api-se.md#statesynceditorapipreview_prefab) ✅ |

### 4.3 相机控制

| API | 作用 | 编辑器接口 |
|---|---|---|
| `set_camera_orbit(controller_id, azimuth, elevation, distance, tx, ty, tz)` | 设置轨道相机（方位/仰角/距离/目标） | [参考](./editor-api-se.md#statesynceditorapiset_camera_orbit) ✅ |
| `set_camera_distance(controller_id, distance)` | 单独调距离 | — 见接口清单 |
| `set_model_position(controller_id, x, y, z)` | 设置已加载模型位置 | — 见接口清单 |
| `set_model_rotation(controller_id, yaw, pitch, roll)` | 设置已加载模型旋转 | — 见接口清单 |

> `OrbitCamera` 黑盒库内部自动调用 `set_camera_orbit`（50ms 节流），使用本库时**不要**同时手动调这条 API 避免抖动。

### 4.4 动画控制（状态同步编辑器支持，帧同步编辑器不支持）

| API | 作用 | 编辑器接口 |
|---|---|---|
| `get_model_animations(controller_id, keyword)` | 列出模型可用动画名 | [参考](./editor-api-se.md#statesynceditorapiget_model_animations) |
| `preview_play_animation(controller_id, anim_name)` | 播放动画 | [参考](./editor-api-se.md#statesynceditorapipreview_play_animation) |
| `preview_pause_animation(controller_id)` | 暂停 | [参考](./editor-api-se.md#statesynceditorapipreview_pause_animation) |
| `preview_resume_animation(controller_id)` | 恢复 | [参考](./editor-api-se.md#statesynceditorapipreview_resume_animation) |
| `preview_stop_animation(controller_id)` | 停止 | [参考](./editor-api-se.md#statesynceditorapipreview_stop_animation) |
| `preview_seek_animation(controller_id, time_seconds)` | 跳转到秒 | [参考](./editor-api-se.md#statesynceditorapipreview_seek_animation) |
| `get_animation_state(controller_id)` | 查询当前状态 `Dict` | [参考](./editor-api-se.md#statesynceditorapiget_animation_state) |

> **编辑器能力差异**：`preview_*_animation` 6 件套、`get_animation_state`、`get_model_animations` 共 **8 条接口**，仅状态同步编辑器支持；其余生命周期 / 资源加载（含 `preview_prefab`）/ 相机控制 API，帧同步编辑器和状态同步编辑器都支持。

---

## 5. 生命周期时序图

完整的预览窗口生命周期如下，横向四列分别是"用户操作 / 前端 JS / 后端 PyQt / EditorAPI"。**虚线箭头**代表 `backendSignal` 异步信号推送，**实线箭头**代表 `runEditorAPI` 同步调用 + 回调。

```
 用户操作            前端 JS                    后端 PyQt                EditorAPI
 ────────           ──────                    ─────────                 ─────────

 [打开页面]
     │
     ├─ <script src="orbit-camera.js">
     │
     │  event "backendReady"    ◄──── WebChannel 注入完成 ── (auto)
     │        │
     │  await backend.getPluginId()  ──► pyqtSlot 返回 ──► "plugin_xxx"
     │        │
     │  new OrbitCamera(canvas, backend, pluginId, log, subId)
     │  orbit.init()
     │     ├─ addEventListener(mousedown/move/up/wheel)
     │     └─ backendSignal.connect(_handleBackendSignal)
     │        │
     │  await orbit.initScene()
     │     └─ runEditorAPI('init_preview_scene',      ────────────────► EditorAPI.init_preview_scene(plugin_id, sub_id)
     │        [pluginId, subId], cb)                                                │
     │                                                                     creates preview scene
     │                                                ◄──── {success,result:ctrlId} ◄┘
     │     controllerId = result.result

 [点击"预览"]
     │
     ├─ backend.runEditorAPI('preview_model',         ────────────────► EditorAPI.preview_model(ctrlId, path, x,y,z)
     │   [ctrlId, path, 0,0,0], cb)                                                 │
     │                                                                        load model
     │                                                ◄─── {success,...} ◄───────────┘
     │
     ├─ orbit.reset()              (本地状态重置)
     │
     └─ orbit.startStream(512, 512) ──────────────────► EditorAPI.start_preview_stream(ctrlId, 512, 512)
                                                                     │
                                                                engine begins rendering loop
                                                                     │
                                          ╭── every frame ────┬──────┘
                                          │                   │
             ctx.drawImage(img)           ▼                   ▼
                  ▲                     emit                payload
                  │                 backendSignal       {method:'frameReady',
             Image.onload              ─ ─ ─ ─ ─ ─ ─ ─ ─  plugin_id, sub_id,
                  ▲                                        data:'data:image/png;base64,...'}
                  │                           ╲
             _handleFrameReady               ╲ (异步推送,不走 WebChannel RPC)
                  ▲                           ▼
                  │       ╭────────────── backendSignal ╰──►
                  │       │
             _handleBackendSignal (过滤 plugin_id + sub_id)
                  ▲
                  │ connect
                  │

 [鼠标拖拽]
     │
     ├─ _handleMouseMove → _scheduleCameraUpdate
     │   (50ms 节流,最多 20 次/秒)
     │      │
     │      └─ runEditorAPI('set_camera_orbit',       ────────────────► EditorAPI.set_camera_orbit(ctrlId, a,e,d, tx,ty,tz)
     │         [ctrlId, a,e,d, tx,ty,tz])                                           │
     │                                                                      next frame uses new params

 [点击"清除"]
     │
     ├─ orbit.stopStream() ──────────────────────────► EditorAPI.stop_preview_stream(ctrlId)
     │                                                        (引擎停止推帧,但场景仍存在)
     │
     └─ runEditorAPI('clear_preview', [ctrlId]) ─────► EditorAPI.clear_preview(ctrlId)
                                                              (清空当前模型/特效)

 [页面卸载 / 切换]
     │
     ├─ orbit.destroy()
     │    ├─ removeEventListener(...)
     │    ├─ stopStream()                             ────────────────► EditorAPI.stop_preview_stream(ctrlId)
     │    └─ backendSignal.disconnect(_handleBackendSignal)
     │
     └─ (可选) runEditorAPI('destroy_preview_scene',  ────────────────► EditorAPI.destroy_preview_scene(ctrlId)
         [ctrlId])
```

**关键时序约束**：

| 顺序约束 | 违反后果 |
|---|---|
| `backendReady` 必须先于 `new OrbitCamera` | `backend` 为 `undefined`，后续全失败 |
| `getPluginId` 必须先于 `initScene`（后者第 1 参需要） | 收不到任何帧（`sub_id` 过滤失败） |
| `initScene` 必须先于 `preview_model/sfx`（需要 `controller_id`） | API 报 `controller_id not found` |
| `initScene` 必须先于 `startStream`（同上） | 黑屏，无帧推送 |
| `destroy` 必须在页面卸载前调 | 帧流泄漏：引擎持续推帧到已卸载页面 |

---

## 6. OrbitCamera 类 API

### 6.1 公开 API 表

| 成员 | 类型 | 说明 | 典型调用时机 |
|---|---|---|---|
| `new OrbitCamera(canvas, backend, pluginId, log?, subId?)` | 构造器 | `canvas`: `<canvas>` 元素；`backend`: `window.backend`；`pluginId`: `getPluginId()` 返回值；`log`: 日志函数（可选，默认 `console.log`）；`subId`: 子 ID（可选，默认 `'default'`） | `backendReady` 之后、`await getPluginId()` 之后 |
| `init()` | 方法 | 绑定鼠标/滚轮事件、`backendSignal.connect` | 构造器后立即调用 |
| `destroy()` | 方法 | 移除所有监听器 + 调 `stopStream()` + `backendSignal.disconnect` | 页面 `beforeunload` / 切换前 |
| `reset()` | 方法 | 相机参数重置到默认（azim=0, elev=0.3, dist=15, target=0,0,0）并推送 | 加载新模型后 |
| `setTarget(x, y, z)` | 方法 | 更新相机目标点（保留 azim/elev/dist） | 模型位置非原点时手动校准 |
| `initScene()` | `async` 方法 | 调用 `init_preview_scene` 并保存返回的 `controller_id` | `init()` 后立即 `await` |
| `getControllerId()` | 方法 | 返回已保存的 `controller_id` 或 `null` | 需要传给 `preview_model/sfx/clear_preview` 等 API 时 |
| `startStream(width?, height?)` | 方法 | 调 `start_preview_stream` + 同步 Canvas 位图尺寸；`width/height` 默认取 `canvas.width/height` 或 512 | 模型加载成功回调里 |
| `stopStream()` | 方法 | 调 `stop_preview_stream`；`destroy` 内部已调 | 清除按钮 |
| `getFPS()` | 方法 | 返回当前显示帧率（整数） | 调试面板定时刷新 |

**公开状态字段**（直接读/写是"可配置点"的一种；见 6.2）：

- `_cameraState`：`{azimuth, elevation, distance, targetX, targetY, targetZ}` —— 相机轨道参数；修改后需要调 `_scheduleCameraUpdate()` 生效（或调 `reset()` / `setTarget()`）。

> 共 **1 个构造器 + 9 个方法 + 1 个状态字段** 构成公开 API 面。

### 6.2 可配置点清单（不改 js 源码前提下）

| # | 旋钮 | 入口 | 说明 |
|---|---|---|---|
| 1 | **`sub_id` 多预览区** | 构造器第 5 参 | 同一插件多个预览 Canvas 时 MUST 传不同字符串；不传默认 `'default'` |
| 2 | **Canvas 尺寸** | `orbit.startStream(w, h)` 传参 或 `<canvas width height>` attribute | 传参优先；CSS 尺寸仅影响显示，位图尺寸以 attribute / startStream 参数为准 |
| 3 | **初始相机** | `orbit._cameraState` 字段（构造后、`init` 前读写） | 默认 `azim=0, elev=0.3, dist=15`；大建筑调大 `distance`、小道具调小 |
| 4 | **相机目标点** | `orbit.setTarget(x, y, z)` | 模型不在原点时校准；优于直接改 `_cameraState.targetX/Y/Z` |
| 5 | **鼠标键位** | **MUST 改源码** `orbit-camera.js::_handleMouseDown` | ⚠️ 当前硬编码"左键平移/右键旋转"，与多数 3D 编辑器相反；若要改意味着**脱离黑盒契约**，建议在用户插件内 fork 一份或走独立 OpenSpec 变更 |

> 可配置点 1~4 是**无侵入**旋钮，改动时仅调用公开 API；第 5 项需要改源码，已脱离"黑盒"承诺。

---

## 7. 集成模式（三选一）

根据用户插件的复杂度，在以下三种目录结构里选其一。

### α 预览即主页

```
my_plugin/
├── config.json         # entry 指向 index.html
├── index.html          # 预览页自身（拷贝 lib/model_preview/index.html 裁剪）
└── orbit-camera.js     # 拷贝 lib/model_preview/orbit-camera.js 不改
```

- **适用**：整个插件只做预览、无其他功能页
- **优点**：扁平、学习成本最低
- **陷阱**：无

### β 预览在子目录

```
my_plugin/
├── config.json         # entry 指向根 index.html（业务主页）
├── index.html          # 业务主页；按钮触发 navigateTo('./ui_model_preview/preview.html')
└── ui_model_preview/
    ├── preview.html    # 裁剪自 lib/model_preview/index.html
    └── orbit-camera.js # 拷贝
```

- **适用**：多功能插件，把预览作为一个子模块
- **优点**：预览代码与业务主页解耦；返回按钮可跳回主页
- **陷阱**：`lib/model_preview/index.html:216-233` 的 `goBackHome()` **硬编码**了"父目录 index.html"路径；复制后如果父目录没有 `index.html`（或层级不对）必须改写跳转逻辑

### γ 多功能页平级

```
my_plugin/
├── config.json         # entry 指向 home.html
├── home.html           # 业务主页
├── preview.html        # 预览页；跟其他功能页平级
├── settings.html       # 其他功能页
└── orbit-camera.js     # 所有页面共用一份
```

- **适用**：多个功能页并列，预览只是其中之一
- **优点**：所有页面 `<script src="./orbit-camera.js">` 引用统一；导航灵活
- **陷阱**：`navigateTo()` 传的必须是**绝对路径**（Qt WebEngine 的 `file://` 协议下相对路径不稳）；如果页面多，建议用一个 `navigate(page)` 辅助函数统一拼绝对路径

---

## 8. 最小起步代码

一份**理论可跑**的最短预览页面（~55 行），使用帧同步编辑器和状态同步编辑器都支持的 API，展示从 `backendReady` 到显示第一帧的完整路径。

```html
<!DOCTYPE html>
<html lang="zh">
<head>
  <meta charset="UTF-8">
  <title>Minimal Preview</title>
  <script src="./orbit-camera.js"></script>
</head>
<body>
  <button id="btn-preview">预览模型</button>
  <button id="btn-clear">清除</button>
  <canvas id="preview-canvas" width="512" height="512"
          style="background:#1e1e1e;border:1px solid #444;" tabindex="0"></canvas>

<script>
  var backend = null;
  var orbit   = null;
  var MODEL_PATH = 'char/danzai01_lod/danzai01_lod.gim'; // 示例路径

  document.addEventListener('backendReady', onReady);
  if (window.backend) onReady();

  async function onReady() {
    backend = window.backend;
    var pluginId = await backend.getPluginId();

    orbit = new OrbitCamera(
      document.getElementById('preview-canvas'),
      backend,
      pluginId
      // log / subId 可省略
    );
    orbit.init();
    await orbit.initScene();

    document.getElementById('btn-preview').onclick = previewModel;
    document.getElementById('btn-clear').onclick   = clearAndStop;
    window.addEventListener('beforeunload', cleanup);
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

  function clearAndStop() {
    var ctrlId = orbit.getControllerId();
    orbit.stopStream();
    backend.runEditorAPI('clear_preview', [ctrlId]);
  }

  function cleanup() { if (orbit) orbit.destroy(); }
</script>
</body>
</html>
```

**示例引用的接口一致性**：

- PluginInterface：`backendReady` 事件、`backend.getPluginId()`、`backend.runEditorAPI(...)`、`backend.backendSignal`（隐含，通过 `OrbitCamera` 订阅）
- 帧同步编辑器和状态同步编辑器均支持的 `EditorAPI`：`init_preview_scene` / `preview_model` / `start_preview_stream` / `stop_preview_stream` / `clear_preview` / `set_camera_orbit`（由 `OrbitCamera` 内部在鼠标交互时调用）
- `OrbitCamera` 公开方法：`init` / `initScene` / `getControllerId` / `startStream` / `stopStream` / `reset` / `destroy`

> 若要演示状态同步编辑器独有的接口（帧同步编辑器不支持；动画控制 6 件套等），请放在**本文档第 4 节**或新增"进阶示例"段落，**不要**污染本最小起步代码。

---

## 9. 常见坑清单

| # | 症状 | 根因 | 修复 |
|---|---|---|---|
| 1 | 关闭插件页面后，后台 CPU 仍在渲染帧 | 没有调 `orbit.destroy()`，`start_preview_stream` 之后**帧流泄漏**，引擎继续推帧 | 监听 `beforeunload` / 页面 `navigateTo` 前调 `orbit.destroy()`；或至少主动 `orbit.stopStream()` |
| 2 | 多预览区互相"串帧"（A 区显示了 B 区的画面） | 两个 `OrbitCamera` 实例**共享了默认 `sub_id='default'`** | 构造器第 5 参传不同字符串（例如 `'main'` / `'thumb1'`） |
| 3 | 画面黑屏，`preview_model` 返回 success 但 Canvas 一直空白 | 在 `initScene` **未完成**前就调了 `startStream`（`controllerId` 为 `null`） | 使用 `await orbit.initScene()` 严格等待返回，再执行后续；避免同步位置直接 `initScene()` 不加 `await` |
| 4 | Canvas 显示大小正确但**图像模糊/拉伸** | CSS 的 `width/height` 与 `<canvas>` 的 `width/height` **attribute** 不一致 | `startStream(w, h)` 的 `w/h` 要与 Canvas attribute 一致；如果 CSS 尺寸不同则显示会被缩放；**位图尺寸**由 attribute 决定，不是 CSS |
| 5 | 页面初始化报 `Cannot read property 'runEditorAPI' of undefined` | 在 `backendReady` **之前**就 `new OrbitCamera(...)`（`window.backend` 还没注入） | 把所有 `OrbitCamera` 初始化代码放进 `backendReady` 回调；兼容性用 `if (window.backend) { ... } else { document.addEventListener('backendReady', ...) }` |
| 6 | 鼠标右键有浏览器默认菜单弹出，影响旋转操作 | Canvas 容器没禁用 `contextmenu` 事件 | `OrbitCamera.init()` 内部已对 canvas 加 `contextmenu` 阻断；**若换了容器绑事件**需手动 `el.addEventListener('contextmenu', e => e.preventDefault())` |
| 7 | 鼠标拖拽非常"卡顿",不是 60fps | 这是**刻意的**：`set_camera_orbit` 调用做了 50ms 节流（~20fps），避免 WebChannel 拥塞 | 这是预期行为；如果要改节流窗口，改 `orbit-camera.js::_scheduleCameraUpdate` 的 `minInterval` 常量（需脱离黑盒契约） |

