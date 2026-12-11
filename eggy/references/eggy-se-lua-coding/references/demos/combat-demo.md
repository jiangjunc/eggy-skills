# 综合战斗Demo

一个以飞行物（Fly）自动对战为核心的综合性战斗玩法：玩家在装备区域配置战机和武器，进入 PVE 区域后系统自动创建战机单位进行自动炮火对战。战斗系统包含武器 CD、伤害、持续燃烧（DOT）、护盾、核心特效（冷却加速/伤害增强/全弹发射/引燃/盾反）等机制，子弹支持贝塞尔曲线、追踪、正弦运动等轨迹。涵盖了资产加载（CreateAsset）、WeldConstraint 焊接、TweenService 补间、Heartbeat 逐帧轨迹、相机锁定、装备随机抽奖等核心用法。

> **本地模块说明**：`REUtil`、`Util`、`FXUtil`、`TeleportUtil`、`GameCfg`、`CurveUtil`、`MgrPlayerData`、`MgrFightArea`、`MgrGameUI`、`GameUI` 等均为该模板工程的本地模块；`REUtil:GetRE`、`Util:WaitForChild`、`MgrGameUI:SetControlUI`、`GameCfg:GetWPNDef`、`CurveUtil:GetNearPos` 等属于项目内封装，不是官方 API。

## 项目结构

```
LuaSource_地图名称001/
├── data/
│   ├── Prefab.lua               # 预设资源ID表（编辑器插件自动导出）
│   └── UINodes.lua              # UI节点ID表（编辑器插件自动导出）
├── common/
│   ├── GameCfg.lua              # 游戏配置：飞行物/武器/核心/子弹/掉落 + 抽奖/描述函数
│   ├── Util.lua                 # 通用工具：WaitForChild、消息通知、确认弹窗
│   ├── REUtil.lua               # RemoteEvent管理 + 客户端请求CD拦截
│   ├── FXUtil.lua               # 特效播放工具
│   ├── TeleportUtil.lua         # 传送工具
│   ├── AchievementUtil.lua      # 成就系统
│   ├── BulletUtil.lua           # 子弹轨迹：贝塞尔曲线/追踪/直线/正弦运动
│   ├── FlyBaseUtil.lua          # 飞行物模型加载：CreateAsset + WeldConstraint
│   ├── CurveUtil.lua            # 曲线数学：贝塞尔/指数插值/凸多边形检测
│   └── AnimationUtil.lua        # 动画播放：LoadAnimation + 骨骼遮罩
├── server/
│   ├── main.lua                 # 服务端入口：管理器注册、玩家进出、帧更新分发
│   ├── MgrUtil.lua              # 服务端工具初始化
│   ├── TableMgr.lua             # 表数据管理器
│   ├── DataUtil.lua             # 数据工具
│   ├── _trigger/
│   │   ├── GlobalVars.lua       # 全局变量库
│   │   ├── function_0.lua       # 触发器系统占位
│   │   └── ability_None.lua     # 技能触发器占位
│   ├── Mgr/
│   │   ├── MgrPVE.lua           # PVE模式：请求对战/创建战机/结算奖励
│   │   ├── MgrPVPGame.lua       # PVP模式：战场管理/伤害/击退/死亡结算
│   │   ├── MgrFightArea.lua     # 战场区域管理：CombatInfo实例管理
│   │   ├── MgrMatch.lua         # 匹配系统：触发区域/倒计时/队伍分配
│   │   ├── MgrPlayer.lua        # 玩家控制：Controller事件/攻击判定
│   │   ├── MgrPlayerData.lua    # 玩家存档管理
│   │   ├── MgrEquipData.lua     # 装备管理：随机抽奖/更换装备
│   │   ├── MgrGM.lua            # GM命令：重置/加金币/测试（仅Studio）
│   │   └── MgrMessage.lua       # 跨服消息：MessageService发布/订阅
│   └── Data/
│       ├── CombatInfo.lua       # 战场信息类：游戏阶段/武器开火/核心特效/胜负判定
│       ├── FlyInst.lua          # 飞行物实例：HP/护盾/DOT/武器CD/伤害结算
│       └── PlayerData.lua       # 存档类：DataStore读写
└── client/
    ├── main.lua                 # 客户端入口
    ├── GameUI.lua               # EUI节点获取封装
    ├── MgrGameUI.lua            # 界面管理器
    ├── LocalMgrUtil.lua         # 客户端工具初始化
    ├── LocalPlayerCtrl.lua      # 本地玩家控制
    ├── LocalMotorUnitCtrl.lua   # 本地马达/旋转/Tween动画
    ├── LocalSceneEnter.lua      # 场景入口：商店触发/PVE触发/主界面
    └── ScreenHandlers/
        ├── ScreenMain.lua       # 主界面
        ├── ScreenBattle.lua     # 战斗界面
        ├── ScreenEquip.lua      # 装备界面：武器展示/随机抽奖/模型预览
        └── DialogNoticeConfirm.lua  # 确认弹窗
```

## PVE模式 (server/Mgr/MgrPVE.lua)

核心设计：
- 玩家进入 PVE 触发区域后发起对战请求
- 从 `MgrFightArea` 获取空闲战场，创建玩家和敌方的 `FlyInst`
- 战斗结束后根据胜负发放金币奖励

```lua
local Mgr = {}
local World = game:GetService("World")
local Players = game:GetService("Players")
local Task = game:GetService("Task")
local FlyInst = require("server.Data.FlyInst")
local SpawnPoint = World:FindFirstChild("SpawnPoint")

function Mgr:Start()
    _G.REUtil:GetRE("PVEReq").OnServerEvent:Connect(function(player)
        Mgr:StartGame(player)
    end)
end

function Mgr:StartGame(player)
    local area, cInfo = _G.MgrFightArea:GetEmptyArea()
    if not area then
         _G.TeleportUtil:SimpleTeleport(player, player.Character.Position + Vector3.New(5, 0, 0))
        return
    end

    player:SetAttribute("InGame", true)

    cInfo:StartGame("PVE", 3, 60)  --3秒准备，60秒战斗
    local toArea = cInfo.Area
    local FlyAttA = toArea:FindFirstChild("FlyAttA")
    local FlyAttB = toArea:FindFirstChild("FlyAttB")
    
    --创建玩家飞行物
    local equipData = _G.MgrEquipData:GetEquipData(player)
    local flyInst = FlyInst.New(player.UserId)
    flyInst:InitData(equipData)
    flyInst:CreateUnit(FlyAttA.CFrame)
    cInfo:AddFlyInst(player.UserId, flyInst)
    
    --创建敌方飞行物（随机配置）
    local tempNPCLst = _G.GameCfg.GMFlyCfg
    local enemyInst = FlyInst.New("Enemy")
    enemyInst:InitData(tempNPCLst[math.random(#tempNPCLst)])
    enemyInst:CreateUnit(FlyAttB.CFrame)
    cInfo:AddFlyInst("Enemy", enemyInst)

    _G.REUtil:GetRE("EnterFightArea"):FireClient(player, {
        combatInfo = cInfo:ToClientData(), -- 只发送可序列化数据，不发送带方法/连接的实例
        team = "A",
    })
end

function Mgr:EndGame(userId, isWin, cInfo)
    local player = Players:GetPlayerByUserId(userId)
    if not player then return end

    player:SetAttribute("InGame", false)

    local coin = isWin and 200 or 100
    local rst = {
        Win = isWin,
        Coin = coin,
        LobbyPos = SpawnPoint.Position + Vector3.New(math.random(-2,2), 1, math.random(-2, 2)),
    }

    local dataInst = _G.MgrPlayerData:GetDataInst(player)
    if dataInst then
        dataInst:ModifyCoin(coin, true)
    end

    _G.REUtil:GetRE("BattleEnd"):FireClient(player, rst) 
end

_G.MgrPVE = Mgr
```

## 战场信息 (server/Data/CombatInfo.lua)

核心设计：
- 游戏阶段：Prepare（准备）→ Playing（战斗）→ End（结束）
- `DoWPNFire`：武器开火，处理伤害/护盾/DOT/核心特效
- 核心特效系统：CD_Reduce（冷却加速）、DMG_Increase（伤害增强）、Fire_All（全弹发射）、DOT_ExtraAdd（引燃）、SHIELD_BACK（盾反）
- `Update`：每 0.1 秒检查游戏状态，自动开火，超时加速

```lua
local CombatInfo = {}
CombatInfo.__index = CombatInfo
local World = game:GetService("World")
local Players = game:GetService("Players")

function CombatInfo.New(area)
    local t = {
        IsEmpty = true,
        RecycleTime = World:GetServerTime() + 3600,
        Links = {},
        FlyInstMap = {},
        Area = area,
    }
    setmetatable(t, CombatInfo)
    return t
end

CombatInfo.GameStepEnums = {
    Prepare = 0,
    Playing = 1,
    End = 2,
}

--核心特效处理表
local WPNHandleMap = {}
WPNHandleMap[_G.GameCfg.CoreTypeEnums.CD_Reduce] = function(cInfo, wpnInfo, fromFlyInst, targetInst) 
    --随机加速一个武器的冷却
    local wpnLst = {}
    local nowTime = World:GetServerTime()
    local def = wpnInfo.Def
    for k, v in pairs(fromFlyInst.WPNMap) do
        if v ~= wpnInfo and v.NextFireTime > nowTime  then
            table.insert(wpnLst, v)
        end
    end
    local count = #wpnLst
    if count == 0 then return end
    local targetWPNInfo = wpnLst[math.random(count)]
    targetWPNInfo.NextFireTime = targetWPNInfo.NextFireTime - def.Arg
end

WPNHandleMap[_G.GameCfg.CoreTypeEnums.DMG_Increase] = function(cInfo, wpnInfo, fromFlyInst, targetInst) 
    --随机为一个伤害武器增加伤害
    local wpnLst = {}
    for k, v in pairs(fromFlyInst.WPNMap) do
        if v ~= wpnInfo and v.DMG then
            table.insert(wpnLst, v)
        end
    end
    local count = #wpnLst
    if count == 0 then return end
    local targetWPNInfo = wpnLst[math.random(count)]
    targetWPNInfo.DMG = targetWPNInfo.DMG + def.Arg
end

WPNHandleMap[_G.GameCfg.CoreTypeEnums.Fire_All] = function(cInfo, wpnInfo, fromFlyInst, targetInst) 
    --所有武器无视CD火力全开
    for k, v in pairs(fromFlyInst.WPNMap) do
        if v ~= wpnInfo then
            cInfo:DoWPNFire(fromFlyInst.OwnerId, k)
        end
    end
end

WPNHandleMap[_G.GameCfg.CoreTypeEnums.SHIELD_BACK] = function(cInfo, wpnInfo, fromFlyInst, targetInst) 
    --盾反：造成当前护盾值等量伤害
    fromFlyInst.SHIELD_BACK = World:GetServerTime() + wpnInfo.Def.Arg
    local curShield = fromFlyInst.Shield
    if curShield and curShield > 0 then
        targetInst:TakeDamage(curShield, false, fromFlyInst)
    end
end

--武器开火
function CombatInfo:DoWPNFire(ownerId, wpnSlot)
    local fromFlyInst = self.FlyInstMap[ownerId]
    local targetInst = nil
    for k, v in pairs(self.FlyInstMap) do
        if k ~= ownerId then
            targetInst = v
            break
        end
    end
    if not targetInst then return false end

    if not self.FireInfo then self.FireInfo = {} end
    table.insert(self.FireInfo, {From = ownerId, To = targetInst.OwnerId, Slot = wpnSlot})
    
    local wpnInfo = fromFlyInst.WPNMap[wpnSlot]
    local wpnDef = wpnInfo.Def
    
    if wpnInfo.DMG and wpnInfo.DMG > 0 then
        targetInst:TakeDamage(wpnInfo.DMG, false, fromFlyInst)
    end
    if wpnInfo.Shield then
        fromFlyInst:AddShield(wpnInfo.Shield)
    end
    if wpnInfo.DOT and wpnInfo.DOT > 0 then
        targetInst:AddDot(wpnInfo.DOT)
    end

    --核心特效
    if wpnInfo.IsCore then
        local handler = WPNHandleMap[wpnDef.CoreType]
        if handler then
            handler(self, wpnInfo, fromFlyInst, targetInst)
        end
    end
    self.NeedSync = true
    return true
end

--每0.1秒更新
local nextUpdateInterval = 0
function CombatInfo:Update(deltaTime)
    if self.IsEmpty then return end
    local nowTime = World:GetServerTime()
    if nextUpdateInterval > nowTime then return end
    nextUpdateInterval = nowTime + 0.1

    if self.RecycleTime < nowTime then
        self:ClearInfo()
        return
    end

    if self.GameStep == CombatInfo.GameStepEnums.Prepare then
        if self.StartTime > nowTime then return end
        self.GameStep = CombatInfo.GameStepEnums.Playing
        for k, flyInst in pairs(self.FlyInstMap) do
            flyInst:InitStartCD()
        end
        self:SyncData()

    elseif self.GameStep == CombatInfo.GameStepEnums.Playing then
        local SpeedUp = self.EndTime < nowTime  --超时加速

        for k, flyInst in pairs(self.FlyInstMap) do
            if flyInst.Broken then
                self:CheckGameEnd()
                break
            end
            --自动开火
            if flyInst:Update(function(wpnSlot) 
                return self:DoWPNFire(k, wpnSlot)
            end) then
                self.NeedSync = true
            end
            --超时后每帧扣1%最大血量
            if SpeedUp then
                flyInst:TakeDamage(math.ceil(flyInst.MaxHP*0.01), false)
            end
        end

        if self.NeedSync then
            self:SyncData()
        end
    end
end

function CombatInfo:StartGame(mode, preTime, keepTime) 
    local nowTime = World:GetServerTime()
    self.IsEmpty = false
    self.BattleMode = mode
    self.StartTime = nowTime + preTime
    self.GameStep = CombatInfo.GameStepEnums.Prepare
    self.EndTime = self.StartTime + keepTime
    self.RecycleTime = self.EndTime + 3600
end

--胜负判定
function CombatInfo:CheckGameEnd()
    if self.BattleMode == "PVE" then
        local ownerId = nil
        local isWin = false
        local anyBroken = false

        for k, flyInst in pairs(self.FlyInstMap) do
            local isOwner = (k ~= "Enemy")
            if flyInst.Broken then
                anyBroken = true
                isWin = not isOwner
            end
            if isOwner then ownerId = k end
        end

        if not anyBroken then return end
        _G.MgrPVE:EndGame(ownerId, isWin, self)
        self:EndGame()
    end
end

-- RemoteEvent 只发送可序列化快照，不发送带元表、方法、Connection 或 Unit 的实例
function CombatInfo:ToClientData()
    local flyData = {}
    for ownerId, flyInst in pairs(self.FlyInstMap) do
        flyData[ownerId] = {
            OwnerId = flyInst.OwnerId,
            HP = flyInst.HP,
            MaxHP = flyInst.MaxHP,
            Shield = flyInst.Shield,
            Broken = flyInst.Broken,
        }
    end
    return {
        BattleMode = self.BattleMode,
        GameStep = self.GameStep,
        StartTime = self.StartTime,
        EndTime = self.EndTime,
        FlyInstMap = flyData,
        FireInfo = self.FireInfo,
    }
end

function CombatInfo:SyncData()
    self.NeedSync = false
    local payload = self:ToClientData()
    for k, v in pairs(self.FlyInstMap) do
        local player = Players:GetPlayerByUserId(k)
        if player then
            _G.REUtil:GetRE("UpdateFightArea"):FireClient(player, payload)
        end
    end
    self.FireInfo = nil
end
```

## 飞行物实例 (server/Data/FlyInst.lua)

核心设计：
- 每个飞行物有 HP、护盾、DOT（持续伤害）、武器列表（3个武器+1个核心）
- `Update`：检查武器 CD 到期自动开火，处理 DOT 持续伤害
- `TakeDamage`：先扣护盾，盾反时反弹伤害，HP 归零则 Broken

```lua
local FlyInst = {}
FlyInst.__index = FlyInst
local World = game:GetService("World")

function FlyInst.New(ownerId)
    local t = { OwnerId = ownerId }
    setmetatable(t, FlyInst)
    return t
end

function FlyInst:CreateWPNInfo(id, isCore)
    local def = _G.GameCfg:GetWPNDef(id, isCore)
    local wpnInfo = {
        Id = id,
        IsCore = isCore,
        Def = def,
    }
    wpnInfo.NextFireTime = 0
    wpnInfo.CD = def.CD
    wpnInfo.DMG = def.DMG
    wpnInfo.DOT = def.DOT
    wpnInfo.Shield = def.Shield
    return wpnInfo
end

function FlyInst:InitData(instData)
    self.FlySlot = instData.FlySlot
    self.Def = _G.GameCfg.FlyBaseCfg[instData.FlySlot]
    self.HP = self.Def.HP
    self.MaxHP = self.Def.HP
    self.GotDOT = 0
    self.DOTTime = 0

    self.WPNMap = {
        WPNSlot_1 = self:CreateWPNInfo(instData.WPNSlot_1, false),
        WPNSlot_2 = self:CreateWPNInfo(instData.WPNSlot_2, false),
        WPNSlot_3 = self:CreateWPNInfo(instData.WPNSlot_3, false),
        Core = self:CreateWPNInfo(self.Def.Core, true),
    }
    self:InitStartCD()
end

function FlyInst:InitStartCD()
    local nowTime = World:GetServerTime()
    for k, info in pairs(self.WPNMap) do
        if info.Def.NoStartCD then
            info.NextFireTime = nowTime
        else
            info.NextFireTime = nowTime + info.CD + math.random()
        end
    end
end

function FlyInst:AddShield(value)
    local last = self.Shield or 0
    self.Shield = last + value
end

function FlyInst:AddDot(value)
    local last = self.GotDOT or 0
    self.GotDOT = last + value
end

--伤害结算：先扣护盾，盾反时反弹
function FlyInst:TakeDamage(dmg, ignoreShiled, fromInst)
    if self.Broken then return end

    local finalDmg = dmg
    if not ignoreShiled and self.Shield and self.Shield > 0 then
        local costShiled = 0
        if finalDmg > self.Shield then
            costShiled = self.Shield
            self.Shield = 0
            finalDmg = finalDmg - self.Shield
        else
            self.Shield = self.Shield - finalDmg
            costShiled = finalDmg
            finalDmg = 0
        end

        --盾反：将护盾承受的伤害反弹给攻击者
        if self.SHIELD_BACK then
            if fromInst then
                fromInst:TakeDamage(costShiled, true)
            end
        end

        if finalDmg == 0 then
            self:SyncData()
            return
        end
    end

    if finalDmg > self.HP then
        finalDmg = self.HP
    end

    self.HP = self.HP - finalDmg
    if self.HP <= 0 then
        self.Broken = true
    end
    self:SyncData()
end

function FlyInst:CreateUnit(cf)
    self.Root = _G.FlyBaseUtil:LoadFlyModel(self.FlySlot, cf)
end

--每帧更新：自动开火 + DOT持续伤害
function FlyInst:Update(cbf)
    local nowTime = World:GetServerTime()
    local NeedSync = false
    for k, info in pairs(self.WPNMap) do
        if info.NextFireTime < nowTime then
            --武器CD到期，开火
            if cbf(k) then
                info.NextFireTime = nowTime + info.CD
                self:SyncData()
            end
        end
    end

    --DOT持续伤害
    if self.GotDOT > 0 then
        if self.DOTTime < nowTime then
            self.DOTTime = nowTime + _G.GameCfg.DOTInterval
            self:TakeDamage(self.GotDOT, true)
            if not self.DOT_KEEP then
                self.GotDOT = math.floor(self.GotDOT * _G.GameCfg.DOTReduceRate) --衰减
            end
            NeedSync = true
        end
    end

    --盾反持续时间
    if self.SHIELD_BACK then
        if self.SHIELD_BACK < nowTime then
            self.SHIELD_BACK = nil
        end
    end

    return NeedSync
end
```

## 装备管理 (server/Mgr/MgrEquipData.lua)

核心设计：
- 装备槽：FlySlot（飞行物）+ WPNSlot_1/2/3（三个武器槽）
- `HandleRandomEquip`：消耗金币随机抽取新装备（排除当前已装备的）
- `HandleChangeEquip`：确认更换装备

```lua
local Mgr = {}
local ReqRE = _G.REUtil:GetRE("EquipDataReq")
local OpRE = _G.REUtil:GetRE("EquipOperation")
local UpdateRE = _G.REUtil:GetRE("EquipDataUpdate")
local VALID_SLOT = { FlySlot = true, WPNSlot_1 = true, WPNSlot_2 = true, WPNSlot_3 = true }

local function HandleRandomEquip(player, slotIndex)
    if VALID_SLOT[slotIndex] ~= true then return end
    local dataInst = _G.MgrPlayerData:GetDataInst(player)
    if not dataInst then return end

    local coin = dataInst.Data.Coin
    if _G.GameCfg.EquipRandomCost > coin then
        _G.Util:MsgNotice(player, "金币不足，快去赚金币吧!")
        return 
    end

    local EquipData = Mgr:GetEquipData(player)
    local exceptMap = {}
    local newId = ""
    if slotIndex == "FlySlot" then
        exceptMap[EquipData[slotIndex]] = true
        newId = _G.GameCfg:GetLootRst(_G.GameCfg.CoreLoot, exceptMap)
    else
        --武器槽排除当前3个武器
        exceptMap[EquipData.WPNSlot_1] = true
        exceptMap[EquipData.WPNSlot_2] = true
        exceptMap[EquipData.WPNSlot_3] = true
        newId = _G.GameCfg:GetLootRst(_G.GameCfg.WPNLoot, exceptMap)
    end

    --暂存随机结果（断线保留）
    dataInst:UpdateData(function(data) 
        data.EquipData.RandomSlot = slotIndex
        data.EquipData.RandomRst = newId
        data.Coin = data.Coin - _G.GameCfg.EquipRandomCost
    end, true)

    OpRE:FireClient(player, { slotIndex = slotIndex, newId = newId })
end

local function HandleChangeEquip(player)
    local EquipData = Mgr:GetEquipData(player)
    if not EquipData or not EquipData.RandomRst or not EquipData.RandomSlot then return end
    
    local dataInst = _G.MgrPlayerData:GetDataInst(player)
    dataInst:UpdateData(function(data) 
        data.EquipData[data.EquipData.RandomSlot] = data.EquipData.RandomRst
        data.EquipData.RandomSlot = nil
        data.EquipData.RandomRst = nil
    end, true)

    UpdateRE:FireClient(player, EquipData)
end

function Mgr:GetEquipData(player)
    local dataInst = _G.MgrPlayerData:GetDataInst(player)
    if not dataInst then return end

    local EquipData = dataInst.Data.EquipData
    if not EquipData then
        EquipData = {
            FlySlot = "Fly001",
            WPNSlot_1 = "WPN_001",
            WPNSlot_2 = "WPN_002",
            WPNSlot_3 = "WPN_003",
        }
        dataInst:UpdateData(function(data) 
            data.EquipData = EquipData
        end, true)
    end
    return EquipData
end

function Mgr:Start()
    ReqRE.OnServerEvent:Connect(HandleDataReq)
    OpRE.OnServerEvent:Connect(function(player, payload)
        if type(payload) ~= "table" then return end
        if payload.op == "Random" then
            HandleRandomEquip(player, payload.slotIndex)
        elseif payload.op == "Change" then
            HandleChangeEquip(player)
        end
    end)
end

_G.MgrEquipData = Mgr
```

## 飞行物模型加载 (common/FlyBaseUtil.lua)

核心设计：
- 使用 `World:CreateAsset` 从资产创建飞行物模型
- 焊接关系在编辑器预制资产内配置；当前运行时 `WeldConstraint` 没有公开的动态连接属性
- 使用 `PivotTo` 设置模型位置

```lua
local Util = {}
local World = game:GetService("World")
local FlyInstRoot = World:FindFirstChild("FlyInstRoot")
local GameCfg = require("common.GameCfg")

function Util:LoadFlyModel(flyBaseId, cf)
    if not FlyInstRoot then
        FlyInstRoot = _G.Util:WaitForChild(World, "FlyInstRoot", 1)
    end
    
    local cfg = GameCfg.FlyBaseCfg[flyBaseId]
    --从资产创建模型
    local result = World:CreateAsset(cfg.AssetId)
    
    local model = result[1]
    model.Parent = FlyInstRoot
                     
    local center = _G.Util:WaitForChild(model, "Center", 1)
    if not center then
        model:Destroy()
        return
    end

    model.PrimaryPart = center
    model:PivotTo(cf)  --设置位置
    
    -- WeldConstraint 必须随预制资产一起由编辑器配置；运行时只做存在性校验
    local hasWeld = false
    for _, descendant in pairs(model:GetDescendants()) do
        if descendant:IsA("WeldConstraint") then
            hasWeld = true
            break
        end
    end
    if not hasWeld then
        warn("飞行物预制缺少 WeldConstraint，请在编辑器中配置后重新导出资产")
    end

    return model
end

_G.FlyBaseUtil = Util
```

## 子弹轨迹 (common/BulletUtil.lua)

核心设计：
- `TweenBezier`：二阶贝塞尔曲线轨迹，用 Heartbeat 逐帧更新位置和朝向
- `TweenFollow`：追踪目标，定期重新计算方向，支持追踪衰减
- `TweenTo`：直线运动，用 TweenService
- `TweenSin`：正弦波形运动

```lua
local module = {}
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

--二阶贝塞尔曲线轨迹
function module:TweenBezier(p0, p1, p2, b, bulletSpd, onCompleted, startDelay)
    local t = 0
    local up = Vector3.New(0, 1, 0)
    local angle = math.rad(b:GetAttribute("RotateY") or 0)
    local startInverse = CFrame.LookAt(Vector3.New(0, 0, 0), Vector3.New(math.sin(angle), 0, math.cos(angle)), up)
    
    local lastDir = b:GetPivot().LookVector
    local disTime = (p2-p0).Magnitude/bulletSpd
    local renderStepLK = nil

    local function UpdateRender(dt)
        t = t + dt
        if startDelay and startDelay > t then return end
        local pc = _G.CurveUtil:Bezier(p0, p1, p2, t/disTime)
        
        b:PivotTo(CFrame.LookAt(pc, pc+lastDir, up)*startInverse)
        lastDir = b.Position - lastPos  --更新朝向
        
        if t >= disTime or not b.Parent then
            renderStepLK:Disconnect()
            if onCompleted and b.Parent then onCompleted() end
        end
    end
    renderStepLK = RunService.Heartbeat:Connect(UpdateRender)
end

--追踪目标
function module:TweenFollow(target, b, spd, onCompleted, startDelay, followKeepTime, remarkTime, UseFollowWeak, StopFollowWhenWeak)
    local t = 0
    local renderStepLK = nil
    local up = Vector3.New(0, 1, 0)
    
    if not followKeepTime then followKeepTime = 15 end
    local endPos = self:GetTvPos(target)
    local lastDir = CFrame.LookAt(b.Position, endPos, up)
    if not remarkTime then remarkTime = 0 end
    local ReamarkTime = remarkTime
    local nextRemarkTime = t
    
    local function UpdateRender(dt)
        t = t + dt
        if startDelay and startDelay > t then return end
        
        --定期重新获取目标位置
        if nextRemarkTime <= t then
            endPos = self:GetTvPos(target)
            endPos = _G.CurveUtil:GetNearPos(endPos, b.Position)
            lastDir = CFrame.LookAt(b.Position, endPos, up)
            b:PivotTo(lastDir * startInverse)
            nextRemarkTime = t + ReamarkTime
            --追踪衰减
            if UseFollowWeak and t > UseFollowWeak then
                if StopFollowWhenWeak then
                    nextRemarkTime = t + 1000  --停止追踪
                else
                    ReamarkTime = ReamarkTime + remarkTime  --降低追踪频率
                end
            end
        end
        
        --移动
        local look = (b.CFrame.LookVector + lastDir.LookVector).Unit
        local moveDis = dt * spd * look
        b:PivotTo(CFrame.LookAt(b.Position + moveDis, b.Position + look * 100, up) * startInverse)
        
        --命中检测
        local hit = _G.CurveUtil:CheckSamePos(b.Position, endPos) or (b.Position - endPos).Magnitude <= 1 
        if not b.Parent or hit or t >= followKeepTime then
            renderStepLK:Disconnect()
            if onCompleted and b.Parent then
                if hit then onCompleted(b.Position) else onCompleted() end
            end
        end
    end
    renderStepLK = RunService.Heartbeat:Connect(UpdateRender)
end

--直线运动（TweenService）
function module:TweenTo(b, spd, tPos, reverse, startDelay)
    local up = Vector3.New(0, 1, 0)
    local angle = math.rad(b:GetAttribute("RotateY") or 0)
    local startInverse = CFrame.LookAt(Vector3.New(0, 0, 0), Vector3.New(math.sin(angle), 0, math.cos(angle)), up)
    b:PivotTo(CFrame.LookAt(b, tPos, up)*startInverse)

    local look = b.CFrame.LookVector
    tPos = tPos - look * HitReduceDistance
    local disTime = (tPos-b.Position).Magnitude/spd
    local tInfo = TweenInfo.New(disTime, Enums.EasingStyle.Linear, Enums.EasingDirection.InOut, 0, reverse, startDelay)
    local dst = { Position = tPos }
    local tween = TweenService:Create(b, tInfo, dst)
    tween:Play()
    return tween
end

_G.BulletUtil = module
```

## 曲线数学工具 (common/CurveUtil.lua)

贝塞尔曲线、指数插值、凸多边形检测等数学工具：

```lua
local CurveUtil = {}
local DEFAULT_THRESHOLD = 0.01
local FRAME_SECONDS = 1.0 / 60.0

--指数插值（阻尼）
function CurveUtil:Expt(start, to, pct, dt_scale)
    if math.abs(to - start) <= DEFAULT_THRESHOLD then return to end
    local y = CurveUtil:Expty(start, to, pct, dt_scale)
    local delta = (to - start) * y
    return start + delta
end

function CurveUtil:Expty(start, to, pct, dt_scale)
    local friction = 1 - pct
    local a = -math.log(friction)
    return 1 - math.exp(-a * dt_scale)
end

--二阶贝塞尔曲线
function CurveUtil:Bezier(p0, p1, p2, t)
    local cp0 = (1 - t) * (1 - t)
    local cp1 = 2 * t * (1-t)
    local cp2 = t * t
    return cp0 * p0 + cp1 * p1 + cp2 * p2
end

--关键点序列求值（数值）
function CurveUtil:SeqEvalNS(ns, t)
    if t == 0 then return ns.Keypoints[1].Value end
    if t == 1 then return ns.Keypoints[#ns.Keypoints].Value end
    for i = 1, #ns.Keypoints - 1 do
        local this = ns.Keypoints[i]
        local nxt = ns.Keypoints[i + 1]
        if t >= this.Time and t < nxt.Time then
            local alpha = (t - this.Time) / (nxt.Time - this.Time)
            return (nxt.Value - this.Value) * alpha + this.Value
        end
    end
end

--关键点序列求值（颜色，使用Lerp）
function CurveUtil:SeqEvalCS(ns, t)
    -- ...同上，使用 this.Value:Lerp(nxt.Value, alpha)
end

--凸多边形包含检测（射线法）
function CurveUtil:WithinTheConvex(p, points)
    local count = CurveUtil:GetCrossCount(p, points)
    return count % 2 == 1
end

_G.CurveUtil = CurveUtil
```

## 动画播放 (common/AnimationUtil.lua)

支持骨骼遮罩的动画播放：

```lua
local AnimationUtil = {}

---播放动画
---@param owner Unit 角色单位
---@param animId string 动画资源ID
---@param opts table|nil { looped, fadeIn, weight, speed, filterType, priority }
---@return AnimationTrack|nil
function AnimationUtil:PlayAnimation(owner, animId, opts)
    if not animId or animId == "" then return nil end

    local animator = owner.Animator
    if not animator then return nil end

    local success, track = pcall(function()
        return animator:LoadAnimation(animId)
    end)
    if not success or not track then return nil end

    opts = opts or {}
    track.Looped = opts.looped or false

    --骨骼过滤（上半身/下半身/全身等动画融合）
    if opts.filterType ~= nil then
        pcall(function() track.FilterType = opts.filterType end)
    end

    track:Play(opts.fadeIn or 0.05, opts.weight or 1, opts.speed or 1)
    return track
end

---停止动画
function AnimationUtil:StopAnimation(track, fadeOut)
    if track and track.IsPlaying then
        track:Stop(fadeOut or 0.1)
    end
end

_G.AnimationUtil = AnimationUtil
```

## 装备界面 (client/ScreenHandlers/ScreenEquip.lua)

核心设计：
- 打开时锁定相机到装备区域，加载飞行物模型预览（带悬浮动画）
- 武器槽可选择，随机抽取新装备后展示对比
- 关闭时恢复相机模式

```lua
local ScreenHandler = {}
ScreenHandler.UINodes = {
    "EquipmentLst", "LabelEquipCoin", "FlySlot",
    "LabelWPNName", "LabelWPNDesc", "BtnEquipExit",
    "BtnRandom", "LabelRandomCost",
    "FrameRandom", "BtnChange", "LabelNameR", "LabelDescR", "BGRandom",
}
ScreenHandler.UINodeMap = {}

local function LockCamera()
    if not EquipArea then
        EquipArea = _G.Util:WaitForChild(World, "EquipArea")
    end
    local cameraAtt = EquipArea:FindFirstChild("CameraAtt")
    local curCamera = World.CurrentCamera
    curCamera.Mode = Enums.CameraMode.NONE
    curCamera.CFrame = cameraAtt.CFrame
end

local function LoadFlyModel()
    if not EquipArea then
        EquipArea = _G.Util:WaitForChild(World, "EquipArea")
    end
    local CenterAtt = EquipArea:FindFirstChild("CenterAtt")

    if lastModel then lastModel:Destroy() end
    lastModel = _G.FlyBaseUtil:LoadFlyModel(curEquipData.FlySlot, CenterAtt.CFrame)
    
    --模型悬浮动画
    local center = _G.Util:WaitForChild(lastModel, "Center")
    local orCFrame = center.CFrame
    local TweenService = game:GetService("TweenService")
    local tweenInfo = TweenInfo.New(2.0, Enums.EasingStyle.Linear, Enums.EasingDirection.InOut, -1, true, 0)
    local goal = { CFrame = orCFrame + Vector3.New(0, 0.5, 0)}
    local tween = TweenService:Create(center, tweenInfo, goal)
    tween:Play()
end

function ScreenHandler:OpenScreen(passBy)
    if self.Links then
        for k, v in pairs(self.Links) do v:Disconnect() end
    end
    self.Links = {}
    self.Links["Update"] = _G.REUtil:GetRE("EquipDataUpdate").OnClientEvent:Connect(SetContent)
    self.Links["Operation"] = _G.REUtil:GetRE("EquipOperation").OnClientEvent:Connect(function(payload)
        if type(payload) ~= "table" then return end
        RandomRst(payload.slotIndex, payload.newId)
    end)

    self.UINodeMap.FrameRandom.Visible = false
    LockCamera()                        --锁定相机
    _G.MgrGameUI:SetControlUI(false)   --隐藏操控UI
    _G.REUtil:GetRE("EquipDataReq"):FireServer()  --请求装备数据
end

function ScreenHandler:CloseScreen()
    --恢复相机
    local curCamera = World.CurrentCamera
    curCamera.Mode = Enums.CameraMode.EGGY
    _G.MgrGameUI:SetControlUI(true)
    
    if lastModel then
        lastModel:Destroy()
        lastModel = nil
    end
end
```

## GM命令 (server/Mgr/MgrGM.lua)

仅在 Studio 环境下启用的 GM 命令系统：

```lua
local Mgr = {}
local RunService = game:GetService("RunService")

local GMMap = {
    Reset = true,          --服务端处理
    AddCoin = true,        --服务端处理
    TestFlyModel = false,  --客户端处理
    TestCamera = false,    --客户端处理
    TestObjKey = true,
    TestFXServer = true,
}

function Mgr:Start()
    if RunService:IsStudio() then
        --发送GM命令列表给客户端
        local GMLstReqRE = _G.REUtil:GetRE("GMLstReq")
        GMLstReqRE.OnServerEvent:Connect(function(player)
            GMLstReqRE:FireClient(player, GMMap)
        end)

        local GMHandleMap = {
            ["Reset"] = HandleReset,
            ["AddCoin"] = HandleAddCoin,
            ["TestObjKey"] = HandleObjKey,
            ["TestFXServer"] = HandleTestFXServer,
        }

        _G.REUtil:GetRE("GMReq").OnServerEvent:Connect(function(player, gmKey)
            local handler = GMHandleMap[gmKey]
            if handler == nil then
                print("[MgrGM] rejected unknown command", player.UserId, gmKey)
                return
            end
            handler(player)
        end)
    end
end
```

## 关键API

### 服务获取
```lua
-- @runtime server
local World = game:GetService("World")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Task = game:GetService("Task")
local TweenService = game:GetService("TweenService")
local DataStoreService = game:GetService("DataStoreService")
local MessageService = game:GetService("MessageService")
local ArchiveService = game:GetService("ArchiveService")
local SceneGui = game:GetService("SceneGui")
```

### 资产加载与单位创建
```lua
--从资产创建模型（返回单位列表）
local result = World:CreateAsset(assetId)
local model = result[1]
model.Parent = parentUnit
model.PrimaryPart = center
model:PivotTo(cf)                    --设置位置

-- WeldConstraint 的连接关系在编辑器中配置，并随预制资产加载；
-- 当前公开运行时 API 不支持 ConnectUnitIdDict / RootUnitId。

--创建特效
local effectUnit = World:CreateUnit("EffectUnit", {
    EffectId = effectUri, -- 来自编辑器选择器或已验证配置
    Position = pos,
    Rotation = rot,
    Scale = scale,
    Duration = duration,
    Visible = true,
})
Task:Delay(duration, function()
    if effectUnit and effectUnit.Parent then
        effectUnit:Destroy()
    end
end)
```

### 单位变换
```lua
-- @api-type unit SpaceUnit
unit:PivotTo(cf)                     --设置Pivot
unit:GetPivot()                      --获取Pivot
unit.Position                        --位置
unit.CFrame                          --坐标变换
unit:Destroy()                       --销毁
unit:IsA("WorldUnit")                --类型判断
unit:FindFirstChild(name)            --查找子单位
unit:GetChildren()                   --获取子单位
-- 属性集合以具体 Unit 类型的官方页面为准；GetAllProps 不是运行时接口
```

### TweenService 补间动画
```lua
local tweenInfo = TweenInfo.New(time, easingStyle, easingDirection, repeatCount, reverse, delayTime)
local goal = { Position = targetPos, CFrame = targetCF }
local tween = TweenService:Create(unit, tweenInfo, goal)
tween:Play()
```

### Heartbeat 逐帧更新
```lua
local connection = RunService.Heartbeat:Connect(function(dt)
    --每帧执行，dt为帧间隔时间
end)
connection:Disconnect()  --断开
```

### 相机控制
```lua
local camera = World.CurrentCamera
camera.Mode = Enums.CameraMode.NONE   --锁定相机
camera.CFrame = cameraAtt.CFrame      --设置相机位置
camera.Mode = Enums.CameraMode.EGGY   --恢复默认相机
```

### 动画播放
```lua
-- @api-type unit HumanUnit
local animator = unit.Animator
local track = animator:LoadAnimation(animId)
track.Looped = false
track.FilterType = Enums.AnimationFilterType.Trunk  -- 当前公开枚举按单一身体部位过滤
track:Play(fadeIn, weight, speed)
track:Stop(fadeOut)
track.IsPlaying
```

### MessageService 跨服消息
```lua
-- @runtime server
local MessageService = game:GetService("MessageService")
local Task = game:GetService("Task")
local connection = MessageService:SubscribeAsync(topic, callback) -- 订阅消息
Task:Spawn(function()
    MessageService:PublishAsync(topic, message)                    -- 异步发布消息
end)
-- 在玩法/脚本生命周期结束时断开并清理连接
local function StopMessageSubscription()
    if connection then
        connection:Disconnect()
        connection = nil
    end
end
```

### RemoteEvent 通信
```lua
local re = RemoteEvent.New("PVEReq")
re:FireClient(player, data)
re:FireServer(data)
re.OnServerEvent:Connect(function(player, payload) end)
re.OnClientEvent:Connect(function(payload) end)
```

### 触发器区域
```lua
local tgUnit = unit:FindFirstChild("TGUnit")
tgUnit.OnTriggerEnter:Connect(function(otherUnit) ... end)
tgUnit.OnTriggerExit:Connect(function(otherUnit) ... end)
```

### 玩家相关
```lua
-- @api-type player Player
Players.LocalPlayer
Players:GetPlayerByUserId(uid)
Players:GetPlayerFromCharacter(unit)
player.Character
player.UserId
player:SetAttribute("InGame", true)
player:GetAttribute("InGame")
player:GetAttributeChangedSignal("Coin"):Connect(function() ... end)
player.Character:AddTag("Player")
player.Character:HasTag("Player")
```

### DataStore 存档
```lua
-- @runtime server
local store = DataStoreService:GetDataStore("PlayerData", "global")
Task:Spawn(function()
    local success, data = pcall(function() return store:GetAsync(tostring(userId)) end)
    if success then
        local saved = pcall(function() store:SetAsync(tostring(userId), data) end)
    end
end)
```

### EUI 界面
```lua
-- @api-type euiMgr EUIManager
-- @api-type node EUINodeBase
local euiMgr = Players.LocalPlayer.PlayerGui.EuiManager
local node = euiMgr:GetRootNode():FindFirstChild(name, true)
node.Visible = true
node.Opacity = 1
node.Text = "文本"
node.TextColor = Color.New(255, 0, 0, 255)
node.Percent = 50
node.Image = "official://image/15341"
node:FindFirstChild("Icon")
node:GetChildren()
node.OnClicked:Connect(function() ... end)

--场景UI
local sceneNode = euiMgr:CreateSceneNodeAttachUnit(unit, "ugc_head", offset, true)
local img = game:GetService("World"):CreateUnit("EUIImage", { Parent = parentNode, Name = "img", Image = "official://image/30008", Position = Vector2.New(0, 0), Size = Vector2.New(200, 20) })
local bar = game:GetService("World"):CreateUnit("EUILoadingBar", { Parent = parentNode,Name="bar", Image="official://image/30007", Percent=100, Direction=0})
```
