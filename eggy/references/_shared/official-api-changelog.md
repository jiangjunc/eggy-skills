# 官方 API / 功能变更台账（2026-10 ~ 2026-12）

> 本文件是 **eggy 技能包的本地补充**，不属于编辑器随附的官方 skills。
> 官方 skills 里没有覆盖到的"最近两个月新增能力"集中记在这里；`references/` 下的官方目录内容按官方原样保留，方便以后整目录覆盖式同步。

## 0. 来源与基线

- **官方随附 skills**：`~/.eggitor/fs/.codemaker/skills`、`~/.eggitor/se/.codemaker/skills`（本机快照 2026-11-28），2026-12-11 同步进本技能包 `references/`。
- **官方手册（周更变更说明）**：
  - FS 运行时：`https://ugc.163.com/manual/pc_md/lua/eggy_api_changelog_<YYYYMMDD>.html`
  - SE 运行时：`https://ugc.163.com/manual/se/game_api/changelog/changelog_<YYYYMMDD>.html`
  - SE 编辑器 SDK：`https://ugc.163.com/manual/se/editor_api/changelog/editor_sdk_api_changelog_<YYYYMMDD>.html`
  - 手册目录：`https://ugc.163.com/manual/`；FS 概览：`https://u5-creator.s3.game.163.com/manual/pc_md/overview.html`
- **本次已核对到**：FS `20261210`、SE 运行时 `20261210`、SE 编辑器 `20261210`。

## 1. 使用规则

1. 写不熟悉的新 API 前，先在本文件查一遍；表里没有、又拿不准，再实时核对（见第 6 节）。
2. 本表只记"新增接口 / 签名变化 / 删除 / 类型变化"这类会直接写错代码的差异，纯文字描述改动不记。
3. 方法风格按线区分：**FS 点号**（`Role.set_camera_shake`），**SE 冒号**（`EggyUnit:SetFaceTexture`）。
4. 官方周更页偶尔出现"先删后加"（文档分支抖动，如 `ProximityPrompt`、`CodeProjService`），**不要**只凭某一周的"删除"就把代码删掉；判断能力是否存在看类型索引或运行时。
5. 本机 `.eggitor/eggy_api/api_lua_doc/EggyAPI.lua`（`version.json` 当前为 0.0.5）明显滞后于手册，**不能**当最新 API 清单使用。

## 2. SE 运行时新增（按能力域）

### 2.1 EUI / 文本

| 能力 | 用法 / 属性 | 版本 |
| --- | --- | --- |
| `EUISlider`（UI 滑动器，客户端和服务端） | `World:CreateUnit("EUISlider", {...})` | 20261022 |
| `EUIAspectRatioConstraint` | `.AspectRatio: Float`、`.AspectType: Enums.EUIAspectType`、`.DominantAxis: Enums.EUIDominantAxis` | 20261203 |
| `EUISizeConstraint` | `.MinSize` / `.MaxSize: Vector2` | 20261203 |
| `EUITextSizeConstraint` | 约束**基础渲染字号**；每标签最多挂一个；不约束富文本内显式字号，不提供 `TextScaled` 放大适配 | 20261203 |
| 文本自适应 | `EUITextLabel` / `EUIRichTextLabel` / `EUISimpleRichTextLabel` 的 `.AutomaticSize`（0 关、1 仅宽、2 仅高、3 宽高） | 20261203 |
| 富文本渐变 | `.GradientEnabled`、`.GradientColors: Color[]`、`.GradientAngle: Float`（富文本与简易富文本都有） | 20261210 |
| 节点克隆 | `EUINodeBase:Clone(deep?, parent?)`（编辑器侧同版本为 `Clone()` 无参） | 20261126 |

### 2.2 输入系统

- `InputContext`：`.Enabled`、`.Priority`、`.Sink`（拦截低优先级同源输入）。
- `InputAction`：`.Type: Enums.InputActionType`、`.Enabled`、`.DisplayName`、`.PreferredBinding`，`:GetState() -> Any`，事件 `.Pressed` / `.Released` / `.StateChanged(value)`。
- `InputBinding`：`.KeyCode`、`.Type: Enums.InputBindingType`、方向键 `.Up/.Down/.Left/.Right/.Forward/.Backward`、`.PrimaryModifier` / `.SecondaryModifier`、`.UIButton` / `.UIModifier`、缩放 `.Scale/.Vector2Scale/.Vector3Scale`、`:Fire(state)`（仅 Scriptable 绑定）。
- `Enums.KeyCode` 新增轴值：`None=0`、`MousePosition=1033`、`MouseDelta=1048`、`TouchPosition=1034`、`TouchDelta=1049`、`TouchPinch=1050`、`MouseWheel=1035`（均为速率值，非累计位移）。
- `UserInputService.PreferredInput`（`Enums.PreferredInput`：KeyboardAndMouse / Touch）；`SetTouchSimulationEnabled` / `GetTouchSimulationEnabled`；`SetGameProcessedEventEnabled` / `IsGameProcessedEventEnabled`（默认关闭，开启后有额外 UI 命中开销）。

版本：20261203。

### 2.3 蛋仔 / 角色

- `EggyUnit:SetFaceTexture(assetId: String)`、`EggyUnit:SetSkeletonOffset(bone: Enums.EggySkeletalBone, offset: Vector3)`、`EggyUnit:SetSkeletonScale(bone, scale: Vector3)`（20261029）。
- `EggyUnit` / `HumanUnit`：`EnableFresnelEffect(scale, color, intensity)`（20261112）。
- 乘坐：`EggyController.Sit: Bool`（写 true 坐入、false 起身）、`.SeatPart`、事件 `.Seated: Signal<fun(active, seat)>`（20261029）。
- `BaseController:SetExtraVelocity(velocity: Vector3)`（喷气背包 / 传送带）、`.CapsuleHeight` / `.CapsuleRadius`（20261112、20261029）。
- `HumanUnit`：`.ModelColor1~4`、`.SkinId`、`.SkinSlots`、`.UseSkinList`（多槽位皮肤开关，启用自定义外观后失效）。

### 2.4 多槽位皮肤与贴图

- `SkinSlot`：`SkinId` + `ModelColor1~4` + `MainTexture` / `NormalTexture` / `MRETexture`（20261203）。
- `RenderUnit` / `RenderTriggerUnit` / `SkinUnit` / `WorldUnit`：
  - `SetSlotSkinId(slotIndex: Enums.SkinSlotIndex, skinId: String)`
  - `SetSlotModelColor(slotIndex, colorIndex: Enums.ModelColorIndex, color)`
  - `GetAllSlotSkinIds() -> String[]`（槽位 1~4）
  - `SkinUnit:SetSlotMaterialParam(slotIndex, materialParam: MaterialParam)`
  （20261105）
- `*Unit:SetTexture(textureAssetId: String, texIndex: Enums.TextureChannel, slotIndex: Enums.SkinSlotIndex)`——以当前皮肤为底派生只改某贴图通道的自定义皮肤，传空串清除该通道（20261029）。
- `MaterialParam.PatternColor: Color3` / `.PatternAlpha: Float`（20261210）。

### 2.5 光照 / 渲染 / 环境

- 动态真光源：`DynamicLight`（基类）+ `DynamicPointLight` / `DynamicRectLight` / `DynamicSpotLight`，配合 `Enums.ShadowMode`、`Enums.ShadowQuality`。
- `LightingService` 多光源参数：`MultiLightEnabled`、`MultiLightGridSize`、`MultiLightGridYScale`、`MultiLightOriginDistance`、`MultiLightRectEnabled`、`MultiLightRectHD`、`ShadowDistance`、`ShadowMode`、`SoftShadowWidth`；`SimpleLight.Shadows`（20261022）。
- `HighlightUnit`：挂单位下，给自身及后代可高亮单位加描边/内部填充；`.Enabled`、`.OutlineColor` / `.OutlineTransparency`、`.FillColor` / `.FillTransparency`、`.DepthMode`（AlwaysOnTop / Occluded）。支持 ModelUnit / WorldUnit / RenderUnit 等（20261210）。
- `EnvironmentParticles`：雨雪、飘尘、花瓣、发光颗粒，挂在 `LightingService` 下，可多实例（20261126）。
- 局部风场：`WindForce` / `FixedWindForce` / `ExplosionWindForce` + `Enums.WindForceType` / `Enums.WindShapeType`；只影响开了风场贴图的植被，且仅高画质生效（20261029）。
- `Sky` 双通道渐变与过渡：`GradientWeight/GradientStartColor/GradientEndColor/GradientCenter/GradientSoftness/GradientDirection`、`Secondary*` 对应副通道、`TransitionProgress/TransitionStyle/TransitionAxis/TransitionWipeWeight/TransitionBurnColor/TransitionBurnNoiseSpeed`（20261112）。
- `PendulumMotorUnit` 继承由 `BaseMotorUnit` 改为 `AngularMotorUnit`（20261210）。

### 2.6 物理 / 水体 / IK

- `WaterUnit`：深水区域，进入物体受浮力与阻尼，触发入水 / 出水 / 水下表现（20261112）。
- `IKControl`：挂在 `HumanUnit` 下的单链 IK，客户端生效（20261112）。

### 2.7 流式与性能

- `ModelUnit.ModelStreamingMode`（`Enums.ModelStreamingMode`：Default/Atomic/Persistent…，默认等价 Atomic，整棵父子树一起决定加载）（20261203）。
- `World.AOIType`、`World.StreamingMinRadius`：**初始化时读取，运行期改无效**（20261203）。
- `SkeletalSocketMount.PhysicsSyncEnabled`：关闭后子单位只挂模型、不再做物理同步（20261029）。

### 2.8 动画 / 音频

- `AnimationTrack.IgnoreSignals: Bool` 与 `:SetIgnoreSignals(value)`：关掉动画自带音效/特效触发（不影响 `AddCue`），下次 `Play` 生效（20261105）。
- `Animator:GetTrackByAnimationId(animationId) -> AnimationTrack`（20261022）。

### 2.9 交互 / 相机 / 文本测量 / 剧情

- `ProximityPrompt` + `ProximityPromptService`：邻近交互提示，支持距离、按键、长按与自定义界面（20261126）。
- `CameraService.ViewportSize: Vector2`（服务端或取不到渲染分辨率时为 nil）、事件 `AfterCameraUpdate(deltaTime)`（20261203、20261112）。
- `TextService:GetTextBoundsAsync(params) -> Vector2`：参数表含 `Text` / `Font` / `Size` / `Width`（Width>0 先换行再测）（20261203）。
- `StoryService.OnDialogStart` / `OnDialogEnd(player?, storyID, dialogIndex)`（20261105）。
- `StarterGui:GetCoreGuiOpacity(coreGuiType)`（20261112）。

### 2.10 商业化 / 多图

- `CommodityService:GetGoodsInfo(goodsId) -> GoodsInfo?`；`GoodsInfo` 含价格 `Price`、限购 `PurchaseLimit/BatchLimit/TimeSpan`、`Status: Enums.GoodsStatus`、`GetType: Enums.GoodsGetType`、展示位 `ShowInMall/ShowInRecommend` 等（20261210）。
- `Game.PlaceId` / `Game.GameId`（多关卡所属主图）/ `Game.JobId`（服务器实例，可填 `TeleportOptions.ServerInstanceId`，仅服务端可读）（20261112）。

## 3. SE 编辑器 SDK 新增服务（编辑态，2026-10 ~ 12）

| 服务 / 能力 | 入口 | 关键方法 | 版本 |
| --- | --- | --- | --- |
| `RunService` | `editor:GetService("RunService")` | 试玩运行状态 | 20261015 |
| `Editor.Loaded` / `Editor:IsLoaded()` | 全局 `Editor` | 编辑器世界就绪后再跑插件逻辑 | 20261015 |
| `EditorStatesService` | `GetSaveState()`、`SubmitSaveMap(forceCustomModel?)` | 查询保存状态、异步触发保存 | 20261203 |
| `CodeProjService` | 地图 Lua 源码本地↔编辑器同步 | `InitProject()`、`Diff(mapId, localManifest)`、`Pull(mapId, paths?, includeContent?)`、`PullAll(mapId)`、`ApplyChanges(mapId, changes, expectedManifestHash, idempotencyKey, yes?)`、`ReplaceAll(...)`、`Validate(...)` | 20261126 |
| `DocumentationService` | `SearchAsync(query, callback, docset?, limit?)` | 只读检索云端知识库（`Enums.Docset`，与 `editor-cli docs search --docset` 对齐） | 20261126 |
| `LogQueryService` | `GetInfo()`、`GetHistory(offset?, maxBytes?, …)`、`GetBuffered(limit?, level?, since?, grep?, playSession?)`、`GetSlice(...)`、`GetRecentLines(...)`、`GetExceptionContext(...)`、`GetLatestContext(...)` | 读编辑器日志文件与内存缓冲，异常根因提取 | 20261126 |
| `MapArchive` | `Create(options?)`、`List(...)`、`Delete(slotName)`、`GetCapacity(location?)`、`GetAutoSaveConfig()` / `SetAutoSaveConfig(...)`、`Restore(...)`、`GetRestoreState()`、`OnRestoreFinished` | 地图存档/回档；回档会重建场景，**以 `OnRestoreFinished` 为准**，同步返回只表示"已受理"；Auto/Special/Exit 档不可删 | 20261126 |
| `PathfindingService` | 导航网格编辑期辅助 | `GetBakeSummary()`、`GetBakeSettings()` / `SetBakeSettings(...)`、`BatchSetUnitsBakeSetting(entries)`、`Bake()`、`ClearNavmesh()`、`DumpBakeInfo(filter?, fileName?)`、单位级 `GetUnitBakeSetting(unit)` / `SetUnitBakeMode` 等 | 20261126 |
| `CaptureService` | `CaptureAsync(options?) -> CaptureTaskInfo`、`GetCaptureResult(taskId) -> CaptureTaskResult` | 编辑器视口 / 游戏窗口异步截图；终端结果保留 300 秒 | 20261203 |
| `ReflectionService` | `GetClasses(phase?, category?)`、`GetClass(name, phase?, category?)`、`GetMethodsOfClass`、`GetPropertiesOfClass`、`GetEventsOfClass`、`Search(...)` | 查运行时 / 编辑时 API 元数据（只返回 publish≠false 的成员）——**核对 API 是否真的存在优先用它** | 20261203 |
| `HttpService` / `CloudAPIClient` | `HttpService:CreateCloudAPIClient(apiKey?, options?)` | 云平台 API 客户端，异步请求需在 Task 协程里调用 | 20261203 |
| `ChangeHistoryService` | `TryBeginRecording(name, displayName)`、`FinishRecording(identifier, operation)`、`Undo()`、`Redo()` | 把多次写操作合并成一步撤销；同时只允许一个录制，无嵌套 | 20261210 |
| `World` 扩展 | — | `CaptureScreenshot(options?) -> String`、`GetChildren() -> Unit[]`、`QueryUnitSummaries(query?, name?, unitType?, parent?, …)` | 20261105 / 20261203 |
| `Unit` 变更监听 | — | `GetPropertyChangedSignal(propName)`、`GetAttributeChangedSignal(attrName)`、`DisconnectAllPropertyChangedSignals(propName?)`、`DisconnectAllAttributeChangedSignals(attrName?)` | 20261203 |
| `AssetService` 上传目录 | — | `EnsureUploadedFolder`、`ListUploadedFolders`、`MoveAssetsToUploadedFolder`、`MoveAssetsOutOfUploadedFolder`、`RenameUploadedFolder`、`RemoveUploadedFolder` / `RemoveUploadedFolderWithAssets`、`GetCustomAssetSize`、`ListReferencedAssets` | 20261029 / 20261105 |
| `EUIService` | — | `ExitEUIEditor()`、`SetResolution(index)`、`SwitchCanvas(canvas)`、`SwitchCanvasByName(name)` | 20261022 / 20261126 |

## 4. FS 运行时新增（2026-10-09 ~ 12-10）

| 能力 | 签名 | 版本 |
| --- | --- | --- |
| 屏幕震动 | `Role.set_camera_shake(_shake_type, _shake_max_amplitude, _shake_time, _shake_curve)` | 20261015 |
| 滑动条 | `GameAPI.create_eui_slider_at_position(_parent, _x, _y, _width, _height, _name)` | 20261022 |
| 滑动条属性 | `Role.set_slider_progress/_min_value/_max_value/_step/_direction/_disabled/_range_enabled(_node, _value)`、`Role.set_slider_track_image/_progress_image/_handle_image/_handle_pressed_image/_handle_disabled_image(_node, _image)` | 20261022 |
| 摇杆 | `Role.set_joystick_visible/_enabled(_node, _bool)`、`Role.set_joystick_offset(_node, _angle, _distance)`；事件 `ET_EUI_JOYSTICK_CHANGED_EVENT`（角度和距离变化） | 20261119 / 20261203 |
| 模型自定义动画 | `Unit.model_play_custom_animation(_anim_id, _start_time, _is_loop, _play_speed)`、`Unit.model_stop_custom_animation()` | 20261112 |
| 技能蓄力 | `Ability.set_accumulate_enabled(_enable)` | 20261119 |
| 动态光阴影 | `VirtualUnit.set_dynamic_light_shadow_enabled/_quality(...)` 与对应 `get_*` | 20261022 |
| 其他 | `GlobalAPI.get_pinyin_match_rate(_original_text, _target_text)`、`Role.is_voice_listening()`、`GameAPI.create_obstacle_with_anim_v2(_anim_type, _u_key, _pos, _duration, _intensity, _role, _rotation, _scale)` | 20261009 |
| 新事件 | `ET_MAP_ROLE_BECAME_VIP`、`ET_MAP_ROLE_SUBSCRIBED_AUTHOR`、`ET_MAP_ROLE_FAN_CLUB_LEVEL_UP` | 20261203 |

**已删除（20261105）**：`GameAPI.get_obstacle_by_raycast`、`get_obstacles_by_raycast`、`get_first_customtriggerspace_in_raycast`、`get_customtriggerspaces_in_raycast`。新代码不要再依赖；老地图里若还能跑，说明编辑器版本较旧。

**改名（20261203）**：`Role.set_joystick_value(_node, _angle, _distance)` → `Role.set_joystick_offset(_node, _angle, _distance)`，参数不变。

## 5. 最容易写错的点

1. **Color → Color3**：20261203 起 `ModelColor1~4`、灯光 `Color`、`MaterialParam` 各色值、`WaterUnit.WaterSplashColor` 等大批属性类型改为 `Color3`，仍按旧 `Color` 传会类型不匹配。
2. **`SpaceUnit.Tags` 上移 `Unit.Tags`**（`AddTag` / `HasTag` / `RemoveTag` 同样上移，20261112）：旧写法仍可用，新代码直接用 `Unit` 版本。
3. **`BaseController:MoveTo` 参数变化**（20261105）、**`TweenInfo.New` 参数变化**（20261112、20261029）——按当前签名传参，别照旧例子抄。
4. **`UserSettings` / `UserGameSettings` 仅客户端**，服务端读不到。
5. 官方周更页有"文档分支抖动"，如 20261119 一次列出 `ProximityPrompt`、`CodeProjService`、`MapArchive` 等"删除"，20261126 又全部"新增"。**这类以类型索引 / ReflectionService 为准。**

## 6. 拿不准时怎么核对

1. **SE 编辑态**：`local rs = editor:GetService("ReflectionService")`，用 `GetMethodsOfClass("EggyUnit", "runtime")` / `GetPropertiesOfClass(...)` / `Search(...)` 查真实签名。
2. **FS 侧**：`editor-cli docs search`（`--docset` 与 `Enums.Docset` 对齐）或直接翻官方手册页面。
3. **官方类型索引**：SE `https://ugc.163.com/manual/se/game_api/README.html`；FS `https://ugc.163.com/manual/pc_md/lua/EggyAPI.html`（注意该页偶尔滞后于周更）。
4. 查到的结论建议回写本文件的对应小节，标注版本号，方便下次同步时比对。

## 7. 本次覆盖的版本清单

- **FS**：20261009、20261015、20261022、20261029（无变更）、20261105、20261112、20261119、20261126（无变更）、20261203、20261210（无变更）
- **SE 运行时**：20261015、20261022、20261029、20261105、20261112、20261119、20261126、20261203、20261210
- **SE 编辑器 SDK**：20261015、20261022、20261029、20261105、20261112、20261119、20261126、20261203、20261210
