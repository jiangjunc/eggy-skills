# 1V1竞技场Demo

一个完整的 1V1 PVP 对战玩法：玩家进入匹配区域触发匹配倒计时，匹配成功后传送至战场进行对战。战斗支持跳跃砸击、翻滚碰撞、举投等攻击方式，含击退力效果，一方阵亡即结算胜负。涵盖了触发器匹配、多战场管理、Controller 事件（跳跃/翻滚/碰撞/死亡/举投）、物理力（ApplyForce）、SceneGui 头顶血条、DataStore 存档、成就系统等核心用法。

> **本地模块说明**：`REUtil`、`Util`、`FXUtil`、`TeleportUtil`、`GameUI`、`MgrGameUI`、`MgrPlayerData`、`MgrMatch`、`MgrPVPGame`、`AchievementUtil` 等均为该模板工程的本地模块；`REUtil:GetRE`、`Util:MsgNotice`、`MgrPlayerData:GetDataInst`、`GameUI:CreateSceneNode`、`FXUtil:PlayFX` 等属于项目内封装，不是官方 API。

## 项目结构

```
LuaSource_1V1竞技场/
├── data/
│   ├── Prefab.lua               # 预设资源ID表（编辑器插件自动导出）
│   └── UINodes.lua              # UI节点ID表（编辑器插件自动导出）
├── common/
│   ├── Util.lua                 # 通用工具：WaitForChild、消息通知、确认弹窗
│   ├── REUtil.lua               # RemoteEvent管理 + 客户端请求CD拦截
│   ├── FXUtil.lua               # 特效播放工具
│   ├── TeleportUtil.lua         # 传送工具
│   └── AchievementUtil.lua      # 成就系统：ArchiveService成就进度/自定义存档
├── server/
│   ├── main.lua                 # 服务端入口：管理器注册、玩家进出、帧更新分发
│   ├── MgrUtil.lua              # 服务端工具初始化
│   ├── TableMgr.lua             # 表数据管理器
│   ├── _trigger/
│   │   ├── GlobalVars.lua       # 全局变量库（table增删改查）
│   │   └── function_0.lua       # 触发器系统占位
│   ├── Mgr/
│   │   ├── MgrMatch.lua         # 匹配系统：触发区域、倒计时、队伍分配、开始游戏
│   │   ├── MgrPVPGame.lua       # PVP战斗：战场管理、伤害/击退、死亡结算、胜负判定
│   │   ├── MgrPlayer.lua        # 玩家控制：Controller事件监听、攻击判定、死亡处理
│   │   └── MgrPlayerData.lua    # 玩家存档管理：初始化/保存/自动存档
│   └── Data/
│       └── PlayerData.lua       # 存档类：DataStore读写/同步Attribute
└── client/
    ├── main.lua                 # 客户端入口：启动各模块
    ├── GameUI.lua               # EUI节点获取封装
    ├── MgrGameUI.lua            # 界面管理器：打开/关闭/动画/ScreenHandler加载
    ├── LocalMgrUtil.lua         # 客户端工具初始化
    ├── LocalPlayerCtrl.lua      # 本地玩家控制：跳跃/落地检测、头顶血条创建
    └── ScreenHandlers/
        ├── ScreenBattle.lua     # 战斗界面：倒计时、己方/敌方血条、撤退按钮
        └── DialogNoticeConfirm.lua  # 确认弹窗
```

## 匹配系统 (server/Mgr/MgrMatch.lua)

核心设计：
- 在 `Ground1` 下查找带 `Team` 属性的子单位，每个队伍一个触发器区域
- 玩家进入触发器后锁定（WalkSpeed=0、空气墙激活），跳跃/冲刺/翻滚则取消匹配
- 两队都有人后开始 5 秒倒计时，倒计时结束调用 `MgrPVPGame:StartGame`
- `BackToLobby`：传送回出生点、恢复血量、隐藏血条

```lua
-- @runtime server
-- @api-type tgUnit TriggerUnit
-- @api-type otherUnit SpaceUnit
local World = game:GetService("World")
local Players = game:GetService("Players")
local Task = game:GetService("Task")
local Mgr = {
    MatchAreaInfo = {},
}

local MatchReadyTime = 5
local LeaveAreaOffset = Vector3.New(5, 0, 0)

local AreaGround = World:FindFirstChild("Ground1")
local SpawnPoint = World:FindFirstChild("SpawnPoint")

---@param player Player
---@param posPart SpaceUnit
local function EnterMatchArea(player, posPart, team, tAreaInfo)
    player.Character.Position = posPart.Position + Vector3.New(0, 1, 0)
    
    if not Mgr.NormalWalkSpeed then
        Mgr.NormalWalkSpeed =  player.Character.Controller.WalkSpeed
    end
    player:SetAttribute("InMatch", true)
    player.Character.Controller.WalkSpeed = 0   --锁定移动

    local occupyInfo = {
        UserId = player.UserId,
        Team = team,
        PosPart = posPart,
        Links = {},
    }

    --激活空气墙
    for _,airWall in pairs(posPart:GetChildren()) do
        if airWall.Name == "AirWall" then
            airWall.CanCollide = true
        end
    end

    --跳跃/前扑/翻滚则离开匹配区域
    occupyInfo.Links["Jump"] = player.Character.Controller.OnJump:Connect(function() 
        ClearOccupy(player, tAreaInfo, posPart.UnitId, posPart.Position + LeaveAreaOffset)
        tAreaInfo.UidOccupyMap[posPart.UnitId] = nil
    end)
    occupyInfo.Links["ActionState"] = player.Character.Controller.StateChanged:Connect(function(_, newState)
        if newState ~= Enums.ControllerStateType.EggyRush
            and newState ~= Enums.ControllerStateType.EggyRoll then
            return
        end
        ClearOccupy(player, tAreaInfo, posPart.UnitId, posPart.Position + LeaveAreaOffset)
        tAreaInfo.UidOccupyMap[posPart.UnitId] = nil
    end)

    tAreaInfo.UidOccupyMap[posPart.UnitId] = occupyInfo
end

local function StartGame(tAreaInfo)
    local pLst = {}
    for uid, occupy in pairs(tAreaInfo.UidOccupyMap) do
        local player = Players:GetPlayerByUserId(occupy.UserId)
        if player then
            table.insert(pLst, {Player = player, Team = occupy.Team})
        end
        ClearOccupy(player, tAreaInfo, uid)
    end
    tAreaInfo.UidOccupyMap = {}
    tAreaInfo.CountDown = -1
    _G.MgrPVPGame:StartGame(pLst)
end    

---@param player Player
function Mgr:BackToLobby(player)
    player:SetAttribute("InGame", false)
    _G.TeleportUtil:SimpleTeleport(player, SpawnPoint.Position + Vector3.New(math.random(-2,2), 1, math.random(-2, 2)))
    pcall(function() 
        local EggyController = player.Character.Controller
        EggyController.HPBarShowMode = Enums.HpBarShowMode.None
        if EggyController:GetState() == Enums.ControllerStateType.Dead then 
            return
        end
        EggyController.Health = EggyController.MaxHealth
    end)
end

function Mgr:Start()
    local tAreaInfo = {
        MatchCount = 2,
        A = {},
        B = {},
        UidOccupyMap = {},
        CountDownUnit = World:FindFirstChild("Ground1"):FindFirstChild("MatchCountDown"),
        CountDown = 0,
    }

    --遍历Ground1子单位，查找带Team属性的触发器
    for k, v in pairs(AreaGround:GetChildren()) do
        local team = v:GetAttribute("Team")
        if team then
            local tgUnit = v:FindFirstChild("TGUnit")
            if tgUnit then
                local tMap =  tAreaInfo[team]
                if tMap then 
                    tMap[v.UnitId] = true
                    tgUnit.OnTriggerEnter:Connect(function(otherUnit)
                        if tAreaInfo.UidOccupyMap[v.UnitId] then return end
                        if not otherUnit:HasTag("Player") then return end
                        local player = Players:GetPlayerFromCharacter(otherUnit)
                        if not player then return end 
                        if player:GetAttribute("InMatch") then return end
                        EnterMatchArea(player, v, team, tAreaInfo)
                    end)
                end
            end    
        end
    end
    self.MatchAreaInfo["Match1v1"] = tAreaInfo
end

--每秒检查匹配状态
local nextUpdateInterval = 0
function Mgr:Update(deltaTime)
    local nowTime = World:GetServerTime()
    if nextUpdateInterval > nowTime then return end
    nextUpdateInterval = nowTime + 1
    
    for k, tAreaInfo in pairs(self.MatchAreaInfo) do
        local curCount = 0
        for uid, Occupy in pairs(tAreaInfo.UidOccupyMap) do
           curCount = curCount + 1
        end

        if tAreaInfo.MatchCount == curCount then
            --人数够了，开始倒计时
            if tAreaInfo.CountDown == - 1 then 
                tAreaInfo.CountDown = MatchReadyTime
            elseif tAreaInfo.CountDown > 0 then
                tAreaInfo.CountDown = tAreaInfo.CountDown - 1
            end
            if tAreaInfo.CountDown == 0 then 
                tAreaInfo.CountDownUnit.Content = "传送中"
                Task:Spawn(function()
                    StartGame(tAreaInfo)
                end)
            else
                tAreaInfo.CountDownUnit.Content = tostring(tAreaInfo.CountDown)
            end
        else
            tAreaInfo.CountDown = -1
            tAreaInfo.CountDownUnit.Content = string.format("%d/%d", curCount, tAreaInfo.MatchCount)
        end
    end
end

_G.MgrMatch = Mgr
```

## PVP战斗逻辑 (server/Mgr/MgrPVPGame.lua)

核心设计：
- 初始化 3 个战场（FightArea1~3），每个战场独立管理玩家、比分、时间
- `StartGame`：随机选空闲战场，传送玩家，设置 60 秒结束时间
- `HandlePlayerHurt`：记录伤害来源 + 击退力效果（ApplyForce）
- `HandlePlayerDied`：死亡结算，击杀者队伍加分，判断胜负
- `CheckGameProcess`：每秒检查超时，超时按比分或队伍剩余血量判定胜负
- `CheckJumpHit`：跳跃落地砸击检测（距离+高度判断）

```lua
-- @runtime server
-- @api-type link Connection
local Mgr = {}
local World = game:GetService("World")
local Players = game:GetService("Players")
local Task = game:GetService("Task")

local fightAreaMap = {}

--随机选取空闲战场
local function GetEmptyArea()
    local emptyLst = {}
    for area, info in pairs(fightAreaMap) do
        if info.IsEmpty then
           table.insert(emptyLst, area)
        end
    end
    local count = #emptyLst
    if count == 0 then return end
    local index = count > 1 and math.random(count) or 1
    return emptyLst[index], fightAreaMap[emptyLst[index]]
end

--清空战场
local function ClearAreaInfo(info)
    info.IsPlaying = false
    info.EndTime = 0
    info.RecycleTime = World:GetServerTime() + 3600
    info.PlayerMap = {}
    info.PointMap = {}
    for k, link in pairs (info.Links) do
        link:Disconnect()
    end
    info.Links = {}
    info.IsEmpty = true
end

---@param player Player
local function HandlePlayerWin(player)
    if player:GetAttribute("Removing") then return end
    _G.Util:MsgNotice(player, "恭喜获胜!")
    _G.MgrMatch:BackToLobby(player)
    _G.REUtil:GetRE("CloseScreenRE"):FireClient(player, "ScreenBattle")
    local pData = _G.MgrPlayerData:GetDataInst(player)
    pData:UpdateData(function(data) 
        data.Win = data.Win + 1
    end)
end

---@param player Player
local function HandlePlayerLose(player)
    if player:GetAttribute("Removing") then return end
    _G.Util:MsgNotice(player, "再接再厉!")
    _G.MgrMatch:BackToLobby(player)
    _G.REUtil:GetRE("CloseScreenRE"):FireClient(player, "ScreenBattle")
end

local function DoGameEnd(area, info, winTeam)
    info.IsPlaying = false
    info.EndTime = 0
    info.RecycleTime = World:GetServerTime() + 3 --战场数据仅留三秒

    for uid, team in pairs(info.PlayerMap) do
        local player = Players:GetPlayerByUserId(uid)
        if player then
            if team == winTeam then
                HandlePlayerWin(player)
            else            
                HandlePlayerLose(player)
            end
        end
    end
end

--按队伍剩余血量判定（取扣血最少的队伍）
local function CheckTeamHP(area, info)
    local HPMap = {}
    for uid, team in pairs(info.PlayerMap) do
        local player = Players:GetPlayerByUserId(uid)
        if player then
            local success, costHP = pcall(function() 
                return player.Character.Controller.MaxHealth - player.Character.Controller.Health
            end)
            if success then
                local totalCostHP = HPMap[team] or 0
                totalCostHP = totalCostHP + costHP
                HPMap[team] = totalCostHP
            end
        end
    end

    local sortLst = {}
    for team, v in pairs(HPMap) do
        table.insert(sortLst, {t = team, p = v})
    end
    if #sortLst > 1 then
        table.sort(sortLst, function(a, b) return a.p < b.p end)
    end
    return sortLst[1].t
end  

--按比分判定
local function OnPointUpdate(area, info)
    local sortLst = {}
    for team, point in pairs(info.PointMap) do
        table.insert(sortLst, {t = team, p = point})
    end
    if #sortLst > 1 then
        table.sort(sortLst, function(a, b) return a.p > b.p end)
    end
    return sortLst[1].t
end

--每秒检查战场状态
local function CheckGameProcess(area, info)    
    local nowTime = World:GetServerTime()
    if info.RecycleTime < nowTime then
        ClearAreaInfo(info)
        return
    end
    if not info.IsPlaying then return end
    
    --超时结算
    if info.EndTime < nowTime then        
        local winTeam = OnPointUpdate(area, info)
        if winTeam then
            DoGameEnd(area, info, winTeam)
            return
        end
        DoGameEnd(area, info, CheckTeamHP(area, info))
    end
end

--击退力效果
---@param targetPlayer Player
local function OnHitEffect(targetPlayer, fromPos, kickAway)
    local tUnit = targetPlayer.Character
    if not tUnit then return end

    if kickAway then
        local ctrl = tUnit.Controller
        local offset = tUnit.Position - fromPos
        local mass = tUnit.AssemblyMass
        local power = 400 * mass --大力出奇迹
        local force = power * Vector3.New(offset.x, 0, offset.z).Unit
        ctrl:ApplyForce(force)
    end

    local effectUri = tUnit:GetAttribute("HitEffectUri")
    if type(effectUri) == "string" and effectUri ~= "" then
        local effect = World:CreateUnit("EffectUnit", {
            EffectId = effectUri,
            Position = tUnit.Position,
            Duration = 1,
            Visible = true,
        })
        Task:Delay(1, function()
            if effect and effect.Parent then
                effect:Destroy()
            end
        end)
    end
end

---@param player Player
---@param sourceUnit SpaceUnit
function Mgr:HandlePlayerHurt(player, sourceUnit, kickAway)
    local sourcePlayer = Players:GetPlayerFromCharacter(sourceUnit)
    local LastHurtUID = nil
    if sourcePlayer then
        LastHurtUID = sourcePlayer.UserId
    else
        --如果存在上一场的玩家操作留痕，重开战场时需要清理旧道具
        LastHurtUID = sourceUnit:GetAttribute("LastOwnerUID")
    end
    if LastHurtUID then
        player:SetAttribute("LastHurtUID", LastHurtUID)
    end
    OnHitEffect(player, sourceUnit.Position, kickAway)
end

--玩家死亡结算
---@param player Player
function Mgr:HandlePlayerDied(player, noHurt)
    local LastHurtUID = player:GetAttribute("LastHurtUID")
    for area, info in pairs(fightAreaMap) do
        if info.IsPlaying then
            local inTeam = info.PlayerMap[player.UserId]
            if inTeam then
                if LastHurtUID and not noHurt then
                    local targetTeam = info.PlayerMap[LastHurtUID]
                    if targetTeam then
                        local lastPoint = info.PointMap[targetTeam]
                        info.PointMap[targetTeam]= lastPoint + 1
                    end
                else
                    --自杀/跌落则敌方队伍加分
                    for team, lastPoint in pairs(info.PointMap) do
                        if inTeam ~= team then
                            info.PointMap[team] = lastPoint + 1
                        end
                    end
                end
                --一条命简单处理
                local winTeam = OnPointUpdate(area, info)
                Task:Delay(1, function() DoGameEnd(area, info, winTeam) end) 
            end
        end
    end
end

function Mgr:Start()
    --初始化3个战场
    for i = 1, 3 do
        local FightArea = World:FindFirstChild("FightArea"..i)
        if FightArea then
            fightAreaMap[FightArea] = {
                IsEmpty = true,
                IsPlaying = false,
                EndTime = 0,
                RecycleTime = World:GetServerTime() + 3600,
                PlayerMap = {},
                PointMap = {},
                Links = {},
            }
        end
    end

    _G.REUtil:GetRE("BattleBackRE").OnServerEvent:Connect(HandlePlayerRetreat)
end

--Array<{Player, Team}>
function Mgr:StartGame(pLst)
    local area, info = GetEmptyArea()
    if not area then
        --没有空闲战场，将玩家踢出匹配区域
        for _, pInfo in pairs(pLst) do
            ---@type Player
            local player = pInfo.Player
            _G.TeleportUtil:SimpleTeleport(player, player.Character.Position + Vector3.New(5, 0, 0))
        end
        return
    end

    info.IsEmpty = false
    info.EndTime = World:GetServerTime() + 60   --60秒战斗时间
    info.RecycleTime = info.EndTime + 3
    info.IsPlaying = true
    
    local tPos = area.Position + Vector3.New(0, 1, 0)
    for _, pInfo in pairs(pLst) do
        pcall(function() 
            ---@type Player
            local player = pInfo.Player
            player:SetAttribute("InGame", true)
            info.PlayerMap[player.UserId] = pInfo.Team
            info.PointMap[pInfo.Team] = 0
            local targetPos = tPos + Vector3.New(math.random(-5, 5), 0, math.random(-5,5))
            _G.TeleportUtil:SimpleTeleport(player, targetPos)
            _G.REUtil:GetRE("OpenScreenRE"):FireClient(player, {
                screenName = "ScreenBattle",
                passBy = { EndTime = info.EndTime, PLst = pLst },
            })
        end)
    end
end

--跳跃砸击检测
---@param player Player
---@param targetPlayer Player
function Mgr:CheckJumpHit(player, targetPlayer)
    if player == targetPlayer then return end
    if not player:GetAttribute("InGame") or not targetPlayer:GetAttribute("InGame") then return end

    local pUnit = player.Character
    local tUnit = targetPlayer.Character
    if not pUnit or not tUnit then return end

    --高度差不超过1，水平距离不超过5
    if math.abs(pUnit.Position.y - tUnit.Position.y) > 1 then return end
    local offset = tUnit.Position - pUnit.Position
    if offset.magnitude > 5 then return end

    local ctrl = tUnit.Controller
    self:HandlePlayerHurt(targetPlayer, pUnit, true)  --带击退
    ctrl:TakeDamage(20)
end

_G.MgrPVPGame = Mgr
```

## 玩家控制 (server/Mgr/MgrPlayer.lua)

核心设计：
- 监听 Controller 的 `Died`、`OnLiftBegin`/`OnLiftEnd`（举投）、`OnCollisionEnter`（碰撞）事件
- 翻滚碰撞造成 10 点伤害
- 死亡时记录击杀者、更新成就和存档
- 跳跃落地时检测砸击其他玩家

```lua
-- @runtime server
-- @api-type unit SpaceUnit
local Mgr = {}
Mgr.PlayerSignal = {}

---@param player Player
local function HandlePlayerLanded(player)
    if not player:GetAttribute("InGame") then return end
    local character = player.Character
    local effectUri = character:GetAttribute("LandingEffectUri")
    if type(effectUri) == "string" and effectUri ~= "" then
        _G.FXUtil:PlayFX(effectUri, character.Position, nil, Vector3.New(2, 1, 2), 1)
    end
    
    --检测跳跃砸击
    for _, otherPlayer in pairs(Players:GetPlayers()) do
        _G.MgrPVPGame:CheckJumpHit(player, otherPlayer)
    end
end

function Mgr:Start()
    _G.REUtil:GetRE("PlayerOnLanded").OnServerEvent:Connect(HandlePlayerLanded)
end

---@param player Player
local function GetPlayerControl(player)
    local character = player.Character
    if character and character.Controller then
        local ctrl = character.Controller

        --死亡事件
        ctrl.Died:Connect(function()
            if not player:GetAttribute("InGame") then return end
            local LastHurtUID = player:GetAttribute("LastHurtUID")
            if LastHurtUID then
                local other = Players:GetPlayerByUserId(LastHurtUID)
                if other then
                    _G.AchievementUtil:UpdateAchievement(other, _G.AchievementUtil.AchievementType.KillCount, 1)
                    local pData = _G.MgrPlayerData:GetDataInst(other)
                    pData:UpdateData(function(data) 
                        data.Kill = data.Kill + 1
                    end)
                end
            end
            _G.MgrPVPGame:HandlePlayerDied(player)
            player:SetAttribute("LastHurtUID", nil)
        end)

        --举投开始：标记伤害来源
        ctrl.OnLiftBegin:Connect(function(unit) 
            if not player:GetAttribute("InGame") then return end
            if unit:HasTag("Player") then
                local targetPlayer = Players:GetPlayerFromCharacter(unit)
                if targetPlayer then
                    targetPlayer:SetAttribute("LastHurtUID", player.UserId)
                end
            else
                unit:SetAttribute("LastOwnerUID", player.UserId)
            end
        end)

        --碰撞事件：翻滚时碰撞造成伤害
        ctrl.OnCollisionEnter:Connect(function(unit, info)
            if not player:GetAttribute("InGame") then return end
            local isInRoll = ctrl:GetState() == Enums.ControllerStateType.EggyRoll
            if unit:HasTag("Player") then
                local targetPlayer = Players:GetPlayerFromCharacter(unit)	
                if targetPlayer and isInRoll then
                    _G.MgrPVPGame:HandlePlayerHurt(targetPlayer, character)
                    ---@type EggyController
                    local targetCtrl = unit.Controller
                    targetCtrl:TakeDamage(10)
                end
            end
        end)

        return ctrl
    end
end

---@param player Player
function Mgr:OnPlayerAdded(player)
    GetPlayerControl(player)
    local checkCharAddLinkMap = self.PlayerSignal[player.UserId]
    if checkCharAddLinkMap then return end

    checkCharAddLinkMap = {}
    checkCharAddLinkMap["CharacterAdded"] = player.CharacterAdded:Connect(function(character)
        ---@type SpaceUnit
        local eggy = self:GetPlayerUnit(player)
        GetPlayerControl(player)
        if not eggy:HasTag("Player") then
            eggy:AddTag("Player")
        end
    end)

    checkCharAddLinkMap["CharacterRemoving"] = player.CharacterRemoving:Connect(function(character)
        print("[MgrPlayer] CharacterRemoving")
    end)
    self.PlayerSignal[player.UserId] = checkCharAddLinkMap
end
```

## 本地玩家控制 (client/LocalPlayerCtrl.lua)

核心设计：
- 等待角色和 Controller 加载完成
- 创建头顶血条（SceneGui）
- 监听跳跃/落地事件，落地时通知服务端检测砸击
- 监听血量变化触发受伤特效

```lua
-- @runtime client
local LocalPlayerCtrl = {}
local Players = game:GetService("Players")
local Task = game:GetService("Task")
local World = game:GetService("World")

local lastJump = false

--创建头顶血条
---@param unit SpaceUnit
local function CreateHPBar(unit)
    local sceneGui    = game:GetService("SceneGui")
    local sceneNode2 = sceneGui:CreateSceneNodeAttachUnit(
        unit,
        "ugc_head",              -- 绑定到头部骨骼
        Vector3.New(0, 1.5, 0),  -- 向上偏移 1.5 单位
        true                     -- 跟随单位显隐
    )

    --头顶血条背景
    local hpBg = game:GetService("World"):CreateUnit("EUIImage", { Parent = sceneNode2,
        Name     = "img_hp_bg",
        Image    = "official://image/30008",                    -- 血条背景预设
        Position = Vector2.New(0, 0),
        Size     = Vector2.New(200, 20),
    })

    --血条填充
    local hpBar = game:GetService("World"):CreateUnit("EUILoadingBar", { Parent = sceneNode2,
        Name      = "bar_hp",
        Image     = "official://image/30007",                   -- 血条填充预设
        Position  = Vector2.New(0, 0),
        Size      = Vector2.New(200, 20),
        Percent   = 100,                     -- 初始满血 0~100
        Direction = 0,                       -- 从左到右填充
    })
end

function LocalPlayerCtrl:Start()
    local LocalPlayer = Players.LocalPlayer
    while not LocalPlayer.Character or not LocalPlayer.Character.Controller do
        Task:Wait(0.033)
    end

    local character = LocalPlayer.Character
    local ctrl = character.Controller
   
    CreateHPBar(character)
    ctrl.OnJump:Connect(function() 
        lastJump = true
    end)

    ctrl.OnLanded:Connect(function()
        if lastJump then 
            lastJump = false
            _G.REUtil:GetRE("PlayerOnLanded"):FireServer()
        end
    end)

    local lastHP = ctrl.Health
    ctrl.HealthChanged:Connect(function(h)
        if h > lastHP then return end
        lastHP = h
        OnHitEffect()
    end)
end

return LocalPlayerCtrl
```

## 战斗界面 (client/ScreenHandlers/ScreenBattle.lua)

核心设计：
- 倒计时用 `TimerService:CreateTimer` 每 0.5 秒刷新
- 实时更新己方和敌方血条百分比
- 撤退按钮弹出确认弹窗

```lua
-- @runtime client
-- @api-type v Connection
local ScreenHandler = {}
ScreenHandler.UINodes = {
    "BtnBack",
    "LabelTime",
    "PlayHPRoot",
    "EnemyHPRoot",
}
ScreenHandler.UINodeMap = {}

local World = game:GetService("World")
local TimerService = game:GetService("TimerService")
local Players = game:GetService("Players")

local function HandleBtnBackClick(player)
    ---@type RemoteEvent
    local re = _G.REUtil:GetRE("BattleBackRE")
    _G.Util:PopNoticeConfirm("退出战场默认战败，是否确认退出？", function(yesNo)
        if yesNo then 
            re:FireServer()
        end
    end)
end

function ScreenHandler:Init()
    self.Inited = true
    self.UINodeMap.BtnBack.OnClicked:Connect(HandleBtnBackClick)
end

local LastEndTime = 0
local Timer = nil
local PassBy = nil

local function UpdateSelfHP()
    local ctrl = Players.LocalPlayer.Character.Controller
    local hpRate = ctrl.Health/ctrl.MaxHealth
    ScreenHandler.UINodeMap.PlayHPRoot.Percent = math.floor(hpRate * 100)
end

local function UpdateEnemyHP(enemy)
    local simpleGetEnemy = nil
    for _, pInfo in pairs(PassBy.PLst) do
        if pInfo.Player ~= Players.LocalPlayer then
            simpleGetEnemy = pInfo.Player
        end
    end

    local success, hpRate = pcall(function() 
        local ctrl = simpleGetEnemy.Character.Controller
        return ctrl.Health/ctrl.MaxHealth
    end)
    if not success then hpRate = 1 end

    ScreenHandler.UINodeMap.EnemyHPRoot.Percent = math.floor(hpRate * 100)
end

local function UpdateLabelTime()
    local leftTime = math.ceil(LastEndTime - World:GetServerTime()) 
    if leftTime > 0 then
        ScreenHandler.UINodeMap.LabelTime.Text = tostring(leftTime)
    else
        ScreenHandler.UINodeMap.LabelTime.Text = "0"
    end
    UpdateSelfHP()
    UpdateEnemyHP()
end

function ScreenHandler:OpenScreen(passBy)
    PassBy = passBy
    LastEndTime = passBy.EndTime
    local leftTime = math.ceil(LastEndTime - World:GetServerTime()) 
    if Timer then
        Timer:Cancel()
        Timer = nil
    end
    if leftTime > 0 then
        Timer = TimerService:CreateTimer(-1, 0.5, true, UpdateLabelTime)
    else
        self.UINodeMap.LabelTime.Text = "0"
    end
end

function ScreenHandler:CloseScreen()
     if Timer then
        Timer:Cancel()
        Timer = nil
    end
    PassBy = nil
    if self.Links then
        for k, v in pairs(self.Links) do
            v:Disconnect()
        end
        self.Links = {}
    end
end

return ScreenHandler
```

## 成就系统 (common/AchievementUtil.lua)

通过 `ArchiveService` 管理成就进度和自定义存档：

```lua
-- @runtime server
local Util = {}
local ArchiveService = game:GetService("ArchiveService")

Util.AchievementType = {
    KillCount = "KillCount",
}

local AchievementMap = {
    KillCount = {
        FirstBlood = 1,    --成就事件ID
        KO100 = 2,
    },
}

--自定义存档验证
function Util:CheckCustomAchievement(player)
    local aid = "FirstBlood"
    local count = 1
    local killCount = ArchiveService:GetCustomArchiveByName(player, aid)
    if killCount ~= nil then
        print("获取到存档数据: " .. tostring(killCount))
    else
        killCount = 0
    end
    killCount = killCount + count
    ArchiveService:SetCustomArchiveByName(player, aid, killCount)
end 

--更新成就进度
function Util:UpdateAchievement(player, aType, count)
    for aName, eventId in pairs(AchievementMap[aType]) do
        ArchiveService:AddAchievementProgress(player, eventId, count)
        local curCount = ArchiveService:GetAchievementProgress(player, eventId)
        local isCompleted = ArchiveService:IsAchievementCompleted(player, eventId)
    end
end 

_G.AchievementUtil = Util
```

## 关键API

### 服务获取
```lua
-- @runtime server
local World = game:GetService("World")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Task = game:GetService("Task")
local TimerService = game:GetService("TimerService")
local DataStoreService = game:GetService("DataStoreService")
local ArchiveService = game:GetService("ArchiveService")
local SceneGui = game:GetService("SceneGui")
```

### Controller 事件
```lua
-- @api-type ctrl EggyController
local ctrl = player.Character.Controller

ctrl.Died:Connect(function() ... end)                    --死亡
ctrl.OnJump:Connect(function() ... end)                  --跳跃
ctrl.OnLanded:Connect(function() ... end)                --落地
ctrl.StateChanged:Connect(function(oldState, newState)    --前扑/翻滚等主状态
    if newState == Enums.ControllerStateType.EggyRush
        or newState == Enums.ControllerStateType.EggyRoll then ... end
end)
ctrl.OnLiftBegin:Connect(function(unit) ... end)         --举起
ctrl.OnLiftEnd:Connect(function() ... end)               --抓举结束/投出
ctrl.OnCollisionEnter:Connect(function(unit, info) ... end) --碰撞

ctrl.HealthChanged:Connect(function(h) ... end)          --血量变化
local health = ctrl.Health                         --当前血量
local maxHealth = ctrl.MaxHealth                   --最大血量
local walkSpeed = ctrl.WalkSpeed                   --移动速度
local assemblyMass = character.AssemblyMass        --角色物理装配体质量
local state = ctrl:GetState()                      --状态（Enums.ControllerStateType.Dead/EggyRoll等）
ctrl:TakeDamage(20)                 --造成伤害
ctrl:ApplyForce(force)              --施加力（击退）
local hpBarShowMode = ctrl.HPBarShowMode           --血条显示模式（Enums.HpBarShowMode）
```

### 触发器区域
```lua
-- @api-type v Unit
-- @api-type tgUnit TriggerUnit
local tgUnit = v:FindFirstChild("TGUnit")
tgUnit.OnTriggerEnter:Connect(function(otherUnit) ... end)
tgUnit.OnTriggerExit:Connect(function(otherUnit) ... end)
```

### 物理力（击退）
```lua
-- @api-type ctrl EggyController
local offset = tUnit.Position - fromPos
local mass = tUnit.AssemblyMass
local power = 400 * mass
local force = power * Vector3.New(offset.x, 0, offset.z).Unit
ctrl:ApplyForce(force)
```

### SceneGui 头顶血条
```lua
local sceneGui = game:GetService("SceneGui")

--绑定到单位骨骼
local sceneNode = sceneGui:CreateSceneNodeAttachUnit(
    unit,
    "ugc_head",              --骨骼名
    Vector3.New(0, 1.5, 0),  --偏移
    true                     --跟随单位显隐
)

--创建图片
local img = game:GetService("World"):CreateUnit("EUIImage", { Parent = sceneNode,
    Name = "img_hp_bg",
    Image = "official://image/30008",
    Position = Vector2.New(0, 0),
    Size = Vector2.New(200, 20),
})

--创建进度条
local bar = game:GetService("World"):CreateUnit("EUILoadingBar", { Parent = sceneNode,
    Name = "bar_hp",
    Image = "official://image/30007",
    Position = Vector2.New(0, 0),
    Size = Vector2.New(200, 20),
    Percent = 100,
    Direction = 0,
})
bar.Percent = 50   -- 设置百分比
```

### 成就系统
```lua
-- @runtime server
local ArchiveService = game:GetService("ArchiveService")
ArchiveService:AddAchievementProgress(player, eventId, count)
ArchiveService:GetAchievementProgress(player, eventId)
ArchiveService:IsAchievementCompleted(player, eventId)
ArchiveService:GetCustomArchiveByName(player, archiveName)
ArchiveService:SetCustomArchiveByName(player, archiveName, value)
```

### DataStore 存档
```lua
-- @runtime server
local store = DataStoreService:GetDataStore("PlayerData", "global")
Task:Spawn(function()
    local key = tostring(userId)
    local success, data = pcall(function() return store:GetAsync(key) end)
    if success then
        local saved = pcall(function() store:SetAsync(key, data) end)
    end
end)
```

### 单位属性
```lua
-- @api-type unit SpaceUnit
local position = unit.Position                     --位置
local cframe = unit.CFrame                          --坐标变换
local rotation = unit.Rotation                      --旋转
local canCollide = unit.CanCollide                  --可碰撞
unit:GetAttribute("Team")         --读取属性
unit:SetAttribute("InGame", true) --设置属性
unit:AddTag("Player")             --添加标签
unit:HasTag("Player")             --检查标签
unit:RemoveTag("InMatch")         --移除标签
unit:FindFirstChild("TGUnit")     --查找子单位
unit:GetChildren()                --获取所有子单位
```

### RemoteEvent 通信
```lua
local re = RemoteEvent.New("BattleBackRE")
re:FireClient(player, data)
re:FireServer(data)
re.OnServerEvent:Connect(function(player, payload) end)
re.OnClientEvent:Connect(function(payload) end)
```

### TimerService 定时器
```lua
--repeatCount=-1 无限循环
local timer = TimerService:CreateTimer(-1, 0.5, true, function() ... end)
timer:Cancel()
```

### 通知
```lua
-- @runtime client
local screenGui = game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui
screenGui:ShowTips(msg, duration)
```
