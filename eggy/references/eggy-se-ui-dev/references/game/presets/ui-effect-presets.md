# EUI 预设 - UI 动效（EUIEffect）

> 本文件随补丁移植。补丁来源使用 `scripts/gen_effect_presets.py` 生成，推荐表由脚本中的 `RECOMMEND` 维护；本仓库未包含该脚本、原始配表或 csb，不能在此重跑生成或重新核验资源。更新时从来源工程重新生成并同步，不臆造 ID 或时长。
> `EffectId` 直接填下表的**整数 ID**（不是 `official://` URI）。用法与播放行为见 [`api-effect.md`](../api/api-effect.md)。

- 来源工程数据表：`script/data/client/ui_editor_animation_node_style_se.py`（补丁来源说明运行时固定读 `_se` 表），共 114 条，下表只收 `IsOpen=True` 的 109 条；本次核对清单数量，未核对原始配表。
- `IsOpen=False` 的条目编辑器动效列表不展示，属于未外放资源，**禁止使用**。
- **时长**：csb 内对应动画段的帧区间按 60fps 估算（秒），`-` 表示未解析到。单次播放没有结束回调，需要按时长用计时器隐藏。
- **LoopPlay**：按动画段名推荐，段名含 `loop` 的用 `true`，其余用 `false`。
- 特效画面按 `Size / 164` 缩放，默认 `Size = (164, 164)` 为原始大小。

---

## 常用场景推荐

| 场景 | EffectId | 名称 | 段 | 时长(s) | 典型用途 |
|------|----------|------|----|---------|----------|
| 获得金币 / 资源 | 18 | 获得资源 | in | 0.50 | 拾取、结算加钱 |
| 小型爆开 | 5 / 6 | 星星爆开 / 蓝色星星爆开 | in / in | 0.43 / 0.62 | 命中、点击反馈 |
| 中心爆开 | 7 / 9 | 星星中心爆开 / 卡通风格爆开 | in / in | 0.57 / 0.57 | 踩怪、击破、消除 |
| 蓄力后爆开 | 10 | 光线汇聚后爆开 | in | 1.13 | 大招、开宝箱 |
| 碎片向上爆开 | 1 | 星星碎片向上爆开 | in | 0.57 | 升级、获得道具 |
| 胜利 / 通关庆祝 | 13 / 12 | 彩带散开（表内名：彩带中心散开） / 胜利庆祝（表内名：扁平风格胜利庆祝彩带元素） | in / in | 0.57 / 0.33 | 结算弹窗、通关 |
| 循环闪光 | 11 / 14 / 2 | 黄色星星循环闪烁 / 彩虹光效（表内名：物品循环光效） / 金色旋转（表内名：循环旋转光效） | loop / loop / loop | 2.48 / 3.32 / 0.92 | 无敌、稀有物品、选中高亮 |
| 提醒 | 4 | 红圈提醒（表内名：红圈提醒循环动效） | loop | 0.83 | 红圈提醒、引导注意 |
| 刷新 | 3 | 刷新（表内名：刷新动效） | refresh_in | 0.33 | 刷新列表、重置 |
| 升级提示（三段） | 22 / 23 / 24 | 升级提示-显示 / 升级提示-循环 / 升级提示-结束 | in / loop / out | 0.17 / 1.00 / 0.50 | 显示后循环，结束时播退场 |
| 集火（三段） | 19 / 20 / 21 | 集火-显示 / 集火-循环 / 集火-结束 | in / loop / out | 0.50 / 0.50 / 0.50 | 锁定目标 |
| 判定字样 | 44 / 45 / 46 / 47 | exe / good / miss / per | click / click / click / click | 0.48 / 0.48 / 0.48 / 0.48 | exe / good / miss / per |
| 背景氛围 | 15 / 16 / 17 | 星星缓慢飘落（表内名：星星缓慢循环飘落） / 漂浮气泡（表内名：向上漂浮的气泡） / 黄色射线（表内名：黄色射线光循环） | loop / loop / loop | 8.38 / 0.08 / 4.92 | 飘落星星、气泡、射线光 |

---

## 全量清单（按用途分组）

### 通用动效（17 条）

> 爆开、庆祝、循环光效、提醒等通用效果，UI 小游戏优先从这里选

| ID | 名称 | 段 | LoopPlay | 时长(s) | csb |
|----|------|----|----------|---------|-----|
| 1 | 星星碎片向上爆开 | in | false | 0.57 | `vx_common_get_star_in.csb` |
| 2 | 金色旋转（表内名：循环旋转光效） | loop | true | 0.92 | `vx_common_loop_light_1.csb` |
| 3 | 刷新（表内名：刷新动效） | refresh_in | false | 0.33 | `vx_common_in_refresh_1.csb` |
| 4 | 红圈提醒（表内名：红圈提醒循环动效） | loop | true | 0.83 | `vx_common_loop_diffuse_1.csb` |
| 5 | 星星爆开 | in | false | 0.43 | `vx_common_get_star_2_in.csb` |
| 6 | 蓝色星星爆开 | in | false | 0.62 | `vx_common_get_star_3_in.csb` |
| 7 | 星星中心爆开 | in | false | 0.57 | `vx_common_get_star_4_in.csb` |
| 8 | 音游风格炸开 | in | false | 0.48 | `vx_common_get_music_1_in.csb` |
| 9 | 卡通风格爆开 | in | false | 0.57 | `vx_common_get_star_5_in.csb` |
| 10 | 光线汇聚后爆开 | in | false | 1.13 | `vx_common_get_star_6_in.csb` |
| 11 | 黄色星星循环闪烁 | loop | true | 2.48 | `vx_common_light_star_1_loop.csb` |
| 12 | 胜利庆祝（表内名：扁平风格胜利庆祝彩带元素） | in | false | 0.33 | `vx_tanchuang_score_star.csb` |
| 13 | 彩带散开（表内名：彩带中心散开） | in | false | 0.57 | `vx_common_get_ribbon_1_in.csb` |
| 14 | 彩虹光效（表内名：物品循环光效） | loop | true | 3.32 | `vx_common_light_glow_1_loop.csb` |
| 15 | 星星缓慢飘落（表内名：星星缓慢循环飘落） | loop | true | 8.38 | `vx_common_drop_leaf_1_loop.csb` |
| 16 | 漂浮气泡（表内名：向上漂浮的气泡） | loop | true | 0.08 | `vx_common_water_bubble_1_loop.csb` |
| 17 | 黄色射线（表内名：黄色射线光循环） | loop | true | 4.92 | `vx_common_loop_light_2.csb` |

### 战斗提示（7 条）

> 塔防玩法的获得资源、集火、升级提示；集火和升级提示按显示/循环/结束拆成三条

| ID | 名称 | 段 | LoopPlay | 时长(s) | csb |
|----|------|----|----------|---------|-----|
| 18 | 获得资源 | in | false | 0.50 | `battle_ui_tower_defence_coin_1.csb` |
| 19 | 集火-显示 | in | false | 0.50 | `battle_ui_tower_defence_focus_fire.csb` |
| 20 | 集火-循环 | loop | true | 0.50 | `battle_ui_tower_defence_focus_fire.csb` |
| 21 | 集火-结束 | out | false | 0.50 | `battle_ui_tower_defence_focus_fire.csb` |
| 22 | 升级提示-显示 | in | false | 0.17 | `battle_ui_tower_defence_level_0.csb` |
| 23 | 升级提示-循环 | loop | true | 1.00 | `battle_ui_tower_defence_level_0.csb` |
| 24 | 升级提示-结束 | out | false | 0.50 | `battle_ui_tower_defence_level_0.csb` |

### 判定反馈（4 条）

> 音游风格的点击判定字样

| ID | 名称 | 段 | LoopPlay | 时长(s) | csb |
|----|------|----|----------|---------|-----|
| 44 | exe | click | false | 0.48 | `vx_dance_touch_vfx_S30_exe.csb` |
| 45 | good | click | false | 0.48 | `vx_dance_touch_vfx_S30_good.csb` |
| 46 | miss | click | false | 0.48 | `vx_dance_touch_vfx_S30_miss.csb` |
| 47 | per | click | false | 0.48 | `vx_dance_touch_vfx_S30_per.csb` |

### 赛季与主线（15 条）

> 赛季、主线剧情专用，画面带具体内容，通用场景慎用

| ID | 名称 | 段 | LoopPlay | 时长(s) | csb |
|----|------|----|----------|---------|-----|
| 25 | 星星点点的蓝色粒子（表内名：S25翻页） | in | false | 0.42 | `season_chapter_list_character_profile_tips.csb` |
| 26 | S25翻页 | out | false | 0.17 | `season_chapter_list_character_profile_tips.csb` |
| 27 | 呼叫机入场 | in | false | 0.33 | `tanchuang_main_cell_phone_vx.csb` |
| 28 | 呼叫机出场 | out | false | 0.28 | `tanchuang_main_cell_phone_vx.csb` |
| 29 | 主线气泡1 | in | false | 0.17 | `vx_dzbwz_prologue_1.csb` |
| 30 | 主线气泡2 | in | false | 0.17 | `vx_dzbwz_prologue_2.csb` |
| 31 | 光晕1 | loop | true | 0.17 | `vx_dzbwz_prologue_3.csb` |
| 32 | 光晕2 | loop | true | 0.47 | `vx_dzbwz_prologue_4.csb` |
| 33 | 主线7节-画面入场 | in | false | 2.00 | `vx_dzbwz_yaoxing.csb` |
| 34 | 主线7节-trigger_1 | trigger_1_loop | true | 0.67 | `vx_dzbwz_yaoxing.csb` |
| 35 | 主线7节-trigger_2 | trigger_2 | false | 0.58 | `vx_dzbwz_yaoxing.csb` |
| 36 | 主线7节-关闭 | out | false | 0.17 | `vx_dzbwz_yaoxing.csb` |
| 37 | S28碎玻璃 | in | false | 0.33 | `vx_season_s28_suipian.csb` |
| 42 | S29屏幕扰动 | noise_in | false | 0.50 | `vx_season_s29_raodon.csb` |
| 109 | 书 | in | false | 1.38 | `vx_season_s32_w2.csb` |

### 角色表情（51 条）

> 剧情角色的表情动效，与具体角色绑定，名称仅供参考

| ID | 名称 | 段 | LoopPlay | 时长(s) | csb |
|----|------|----|----------|---------|-----|
| 48 | 海瑟喜悦 | in | false | 0.75 | `vx_role_haise_xiyue.csb` |
| 49 | 哑女1 | in | false | 0.75 | `vx_role_sidaila_changtai.csb` |
| 50 | 哑女2 | in | false | 0.75 | `vx_role_sidaila_guishou.csb` |
| 51 | 哑女3 | in | false | 0.75 | `vx_role_sidaila_hudong.csb` |
| 52 | 哑女4 | in | false | 0.75 | `vx_role_sidaila_jingkong.csb` |
| 53 | 哑女5 | in | false | 0.75 | `vx_role_sidaila_kunhuo.csb` |
| 54 | 哑女6 | in | false | 0.75 | `vx_role_sidaila_xiyue.csb` |
| 55 | 画女1 | in | false | 0.75 | `vx_role_nvlang_changtai.csb` |
| 56 | 画女2 | in | false | 0.75 | `vx_role_nvlang_chuanshu.csb` |
| 57 | 画女3 | in | false | 0.75 | `vx_role_nvlang_hudong.csb` |
| 58 | 画女4 | in | false | 0.75 | `vx_role_nvlang_jingkong.csb` |
| 59 | 画女5 | in | false | 0.75 | `vx_role_nvlang_kunhuo.csb` |
| 60 | 画女6 | in | false | 0.75 | `vx_role_nvlang_xiyue.csb` |
| 61 | 护士1 | in | false | 0.75 | `vx_role_haise_changtai.csb` |
| 62 | 护士2 | in | false | 0.75 | `vx_role_haise_dazheng.csb` |
| 63 | 护士3 | in | false | 0.75 | `vx_role_haise_hudong.csb` |
| 64 | 护士4 | in | false | 0.75 | `vx_role_haise_jingkong.csb` |
| 65 | 护士5 | in | false | 0.75 | `vx_role_haise_kunhuo.csb` |
| 66 | 小丑1 | in | false | 0.75 | `vx_role_xiaochou_changtai.csb` |
| 67 | 小丑2 | in | false | 0.75 | `vx_role_xiaochou_hudong.csb` |
| 68 | 小丑4 | in | false | 0.75 | `vx_role_xiaochou_kunhuo.csb` |
| 69 | 舞女1 | in | false | 0.75 | `vx_role_lilisi_idle.csb` |
| 70 | 舞女2 | in | false | 0.75 | `vx_role_lilisi_hudong.csb` |
| 71 | 舞女3 | in | false | 0.75 | `vx_role_lilisi_siwang.csb` |
| 72 | 舞女4 | in | false | 0.75 | `vx_role_lilisi_kunhuo.csb` |
| 73 | 舞女5 | in | false | 0.75 | `vx_role_lilisi_xiyue.csb` |
| 74 | 舞女6 | in | false | 0.75 | `vx_role_lilisi_jingya.csb` |
| 75 | 金发1 | in | false | 0.75 | `vx_role_jinfa_idle.csb` |
| 76 | 金发2 | in | false | 0.75 | `vx_role_jinfa_hudong.csb` |
| 77 | 金发3 | in | false | 0.75 | `vx_role_jinfa_siwang.csb` |
| 78 | 金发4 | in | false | 0.75 | `vx_role_jinfa_kunhuo.csb` |
| 79 | 金发5 | in | false | 0.75 | `vx_role_jinfa_xiyue.csb` |
| 80 | 科学家1 | in | false | 0.75 | `vx_role_kexuejia_idle.csb` |
| 81 | 科学家2 | in | false | 0.75 | `vx_role_kexuejia_siwang.csb` |
| 82 | 科学家3 | in | false | 0.75 | `vx_role_kexuejia_kunhuo.csb` |
| 83 | 科学家4 | in | false | 0.75 | `vx_role_kexuejia_xiyue.csb` |
| 99 | 哑女死亡 | in | false | 0.75 | `vx_role_sidaila_siwang.csb` |
| 100 | 画女死亡 | in | false | 0.75 | `vx_role_nvlang_siwang.csb` |
| 101 | 护士死亡 | in | false | 0.75 | `vx_role_haise_siwang.csb` |
| 102 | 小丑5 | in | false | 0.75 | `vx_role_xiaochou_xiyue.csb` |
| 103 | 海妖1 | in | false | 0.75 | `vx_role_haidaotuan_changtai.csb` |
| 104 | 海妖2 | in | false | 0.75 | `vx_role_haidaotuan_hudong.csb` |
| 105 | 海妖3 | in | false | 0.75 | `vx_role_haidaotuan_siwang.csb` |
| 106 | 海妖4 | in | false | 0.75 | `vx_role_haidaotuan_kunhuo.csb` |
| 107 | 小丑3 | in | false | 0.75 | `vx_role_xiaochou_siwang.csb` |
| 108 | 海妖5 | in | false | 0.75 | `vx_role_haidaotuan_xiyue.csb` |
| 110 | 鬼手1 | in | false | 0.75 | `vx_role_heishou_changtai.csb` |
| 111 | 鬼手2 | in | false | 0.75 | `vx_role_heishou_gesheng.csb` |
| 112 | 鬼手3 | in | false | 0.75 | `vx_role_heishou_kunghuo.csb` |
| 113 | 鬼手4 | in | false | 0.75 | `vx_role_heishou_xiyue.csb` |
| 114 | 鬼手5 | in | false | 0.75 | `vx_role_heishou_xianhua.csb` |

### 道具动效（15 条）

> 剧情道具的循环动效，名称是制作说明而非展示名

| ID | 名称 | 段 | LoopPlay | 时长(s) | csb |
|----|------|----|----------|---------|-----|
| 84 | 拆分威亚绳，绳子做夹角上宽下窄，绳子需要能扣在蛋仔身上→；左侧绳子作微微断裂状态 | loop | true | 0.75 | `vx_props_weiya.csb` |
| 85 | 拆分气泡，咕噜冒泡会动 | loop | true | 0.75 | `vx_props_duyao.csb` |
| 86 | 拆分毒药，能放在场景里；若玩家与毒药场景互动，则出现果汁冒毒鬼魂动效 | loop | true | 0.75 | `vx_props_duyaoping.csb` |
| 87 | 拆分火焰，火焰燃烧动起来loop循环 | loop | true | 0.75 | `vx_props_huoyan.csb` |
| 88 | 拆分花车的旗子、车轮，会动 | loop | true | 0.75 | `vx_props_huache.csb` |
| 89 | 拆分小刀，能放在场景里，上下切动动态 | loop | true | 0.75 | `vx_props_dao.csb` |
| 90 | 拆分玫瑰，玫瑰可以单独出现 | loop | true | 0.75 | `vx_props_hua.csb` |
| 91 | 拆分日记本，日记本能被角色拿到 | loop | true | 0.75 | `vx_props_shu.csb` |
| 92 | 天雷需拆分，loop循环打雷 | loop | true | 0.75 | `vx_props_lei.csb` |
| 93 | 船帆会动 | loop | true | 0.75 | `vx_props_chuan.csb` |
| 94 | 拆分针筒，能放在场景里 | loop | true | 0.75 | `vx_props_zhen.csb` |
| 95 | 拆分画框，能放在场景里；微微发光特效 | loop | true | 0.75 | `vx_props_huakuang.csb` |
| 96 | 从角色身上冒出，幽灵微微扭动loop循环 | loop | true | 0.75 | `vx_props_guihun.csb` |
| 97 | 气泡振动动效loop循环 | loop | true | 0.75 | `vx_props_sos.csb` |
| 98 | 心心冒泡，微微抖动loop循环 | loop | true | 0.75 | `vx_props_chuanxin.csb` |
