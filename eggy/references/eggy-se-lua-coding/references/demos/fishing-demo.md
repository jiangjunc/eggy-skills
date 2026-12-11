# 钓鱼岛Demo

一个完整的钓鱼小游戏：玩家进入钓鱼区域触发钓鱼，通过点击数字按钮的小游戏完成钓鱼获得金币，金币可在商店升级鱼竿/钓鱼等级以解锁更稀有的鱼。涵盖了触发器区域、RemoteEvent 双端通信、DataStore 存档、EUI 多界面管理、TimerService 定时器、TweenService 动画、特效播放、掉落权重抽奖等核心用法。

> **本地模块说明**：`REUtil`、`Util`、`FXUtil`、`TeleportUtil`、`GameUI`、`MgrGameUI`、`MgrPlayerData`、`GameCfg` 等均为该模板工程的本地模块；`REUtil:GetRE`、`Util:WaitForChild`、`MgrGameUI:IsScreenOpen`、`GameUI:CreateSceneNode`、`GameCfg:GetLootRst` 等属于项目内封装，不是官方 API。

## 项目结构

```
LuaSource_钓鱼岛/
├── data/
│   ├── Prefab.lua               # 预设资源ID表（编辑器插件自动导出）
│   └── UINodes.lua              # UI节点ID表（编辑器插件自动导出）
├── common/
│   ├── GameCfg.lua              # 游戏配置：鱼类/鱼竿等级/掉落权重 + 抽奖函数
│   ├── Util.lua                 # 通用工具：WaitForChild、消息通知、跑马灯
│   ├── REUtil.lua               # RemoteEvent管理 + 客户端请求CD拦截
│   ├── FXUtil.lua               # 特效播放工具
│   └── TeleportUtil.lua         # 传送工具
├── server/
│   ├── main.lua                 # 服务端入口：管理器注册、玩家进出、帧更新分发
│   ├── MgrUtil.lua              # 服务端工具初始化
│   ├── TableMgr.lua             # 表数据管理器
│   ├── _trigger/
│   │   ├── GlobalVars.lua       # 全局变量库（table增删改查）
│   │   └── function_0.lua       # 触发器系统占位
│   ├── Mgr/
│   │   ├── MgrFish.lua          # 钓鱼逻辑：开始/完成/取消/超时/升级
│   │   ├── MgrPlayer.lua        # 玩家管理：角色加载/标签/信号清理
│   │   └── MgrPlayerData.lua    # 玩家存档管理：初始化/保存/自动存档
│   └── Data/
│       └── PlayerData.lua       # 存档类：DataStore读写/同步Attribute
└── client/
    ├── main.lua                 # 客户端入口：启动各模块
    ├── GameUI.lua               # EUI节点获取封装
    ├── MgrGameUI.lua            # 界面管理器：打开/关闭/动画/ScreenHandler加载
    ├── LocalMgrUtil.lua         # 客户端工具初始化
    ├── LocalFishEnter.lua       # 钓鱼入口：触发区域、商店触发、金币动画
    ├── LocalMotorUnitCtrl.lua   # 本地马达/旋转/Tween动画控制
    └── ScreenHandlers/
        ├── ScreenFishing.lua    # 钓鱼界面：数字点击小游戏 + 进度条
        └── ScreenShop.lua       # 商店界面：等级展示 + 升级按钮
```

## 服务端入口 (server/main.lua)

核心设计：
- 注册 MgrPlayer、MgrFish、MgrPlayerData 三个管理器
- 统一处理玩家进出和帧更新，通过 `pcall` 保护每个管理器调用
- 处理玩家在事件注册前就加入的情况

```lua
local Task = game:GetService("Task")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
MgrUtil = require("server.MgrUtil")
MgrUtil:Start()

local MgrMap = {
    MgrPlayer = require("server.Mgr.MgrPlayer"),
    MgrFish = require("server.Mgr.MgrFish"),
    MgrPlayerData = require("server.Mgr.MgrPlayerData"),
}

local function HandlePlayerAdded(player)
    for k, mgr in pairs(MgrMap) do
        if mgr.OnPlayerAdded then
            pcall(function() mgr:OnPlayerAdded(player) end)
        end
    end
end

local function HandlePlayerRemoving(player)
    player:SetAttribute("Removing", true)
    for k, mgr in pairs(MgrMap) do
        if mgr.OnPlayerRemoving then
            pcall(function() mgr:OnPlayerRemoving(player) end)
        end
    end
end

local function HandleTimeUpdate(deltaTime)
    for k, mgr in pairs(MgrMap) do
        if mgr.Update then
            pcall(function() mgr:Update(player) end)
        end
    end
end 

local function GameStart()
    for k, mgr in pairs(MgrMap) do
        if mgr.Start then
            pcall(function() mgr:Start() end)
        end
    end
end

Players.PlayerAdded:Connect(HandlePlayerAdded)
Players.PlayerRemoving:Connect(HandlePlayerRemoving)
--处理玩家在事件注册之前就加入的情况
local plst = Players:GetPlayers()
for _, player in pairs(plst)  do
    HandlePlayerAdded(player)
end

GameStart()
RunService.Heartbeat:Connect(HandleTimeUpdate)
```

## 钓鱼逻辑 (server/Mgr/MgrFish.lua)

核心设计：
- `StartFish`：根据鱼竿等级配置钓鱼时间，通过掉落权重随机决定钓到的鱼，通知客户端打开钓鱼界面
- `DoneFish`：钓鱼成功，给玩家加金币并同步存档
- `FishTimeEnd`：超时，鱼跑掉
- `Update`：每帧检查钓鱼是否超时
- `RodLevelUp`/`FishLevelUp`：消耗金币升级，解锁更稀有的鱼

```lua
local Task = game:GetService("Task")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local World = game:GetService("World")
local Mgr = {}

local ONCE_FISH_TIME = 10
local SAVE_CLOSE_TIME = 5
local playerFishMap = {}
local GameCfg = require("common.GameCfg")

local function StartFish(player)
    local fishInfo = playerFishMap[player.UserId]
    if fishInfo then
        print("[MgrFish] 已经在钓了!", player)
        return
    end

    local pData = _G.MgrPlayerData:GetDataInst(player)
    if not pData then
        print("[MgrFish] 玩家存档无了!", player)
        return
    end

    local fishLv = pData.Data.FishLevel
    local rodLv = pData.Data.RodLevel

    local rodLvCfg = GameCfg.RodLevelMap[rodLv]
    local fishLvCfg = GameCfg.FishLevelMap[fishLv]
    if not fishLvCfg or not rodLvCfg then
        print("[MgrFish] 钓鱼等级无配置!", fishLv, rodLv)
        return
    end

    fishInfo = {
        UserId = player.UserId,
        TotalTime = rodLvCfg.FishTime,
        RewardTime = World:GetServerTime() + rodLvCfg.FishTime,
        EndTime = World:GetServerTime() + rodLvCfg.FishTime + SAVE_CLOSE_TIME,
        FishId = GameCfg:GetLootRst(fishLvCfg.Loot),  --掉落权重抽奖
    }
    playerFishMap[player.UserId] = fishInfo
    _G.REUtil:GetRE("OpenScreenRE"):FireClient(player, {
        screenName = "ScreenFishing",
        passBy = fishInfo,
    })
end

local function DoneFish(player)
    local fishInfo = playerFishMap[player.UserId]
    if not fishInfo then return end
    if World:GetServerTime() < fishInfo.RewardTime then
        print("[MgrFish] 拒绝提前结算", player.UserId)
        return
    end

    local fishCfg = GameCfg.FishMap[fishInfo.FishId]

    local pData = _G.MgrPlayerData:GetDataInst(player)
    if not pData then
        print("[MgrFish] 玩家存档无了!", player)
        return
    end

    pData:UpdateData(function(data)
        data.FishCoin = data.FishCoin + fishCfg.Coin
    end, true)

    fishInfo.DoReward = true
    playerFishMap[player.UserId] = nil
    _G.REUtil:GetRE("OpenScreenRE"):FireClient(player, {
        screenName = "ScreenFishing",
        passBy = fishInfo,
    })
end

local function CancelFish(player)
    local fishInfo = playerFishMap[player.UserId]
    if not fishInfo then return end
    playerFishMap[player.UserId] = nil
    _G.REUtil:GetRE("CloseScreenRE"):FireClient(player, "ScreenFishing")
end	

local function FishTimeEnd(player)
    local fishInfo = playerFishMap[player.UserId]
    if not fishInfo then return end
    playerFishMap[player.UserId] = nil
    _G.REUtil:GetRE("OpenScreenRE"):FireClient(player, {
        screenName = "ScreenFishing",
        passBy = { TimeOver = true },
    })
end

local function RodLevelUp(player)
    local pData = _G.MgrPlayerData:GetDataInst(player)
    if not pData then return end

    local rodLv = pData.Data.RodLevel
    if rodLv >= GameCfg.MaxRodLv then
        _G.Util:MsgNotice(player, "等级已经到达上限!")
        return 
    end

    local coin = pData.Data.FishCoin
    local rodLvCfg = GameCfg.RodLevelMap[rodLv]
    if rodLvCfg.Cost > coin then
        _G.Util:MsgNotice(player, "金币不足，快去钓鱼赚金币吧!")
        return 
    end

    --确认升级
    pData:UpdateData(function(data)
        data.RodLevel = data.RodLevel + 1
        data.FishCoin = data.FishCoin - rodLvCfg.Cost
    end, true)

    _G.REUtil:GetRE("RodLevelUp"):FireClient(player, {
        rodLevel = pData.Data.RodLevel,
        fishCoin = pData.Data.FishCoin,
    })
end

function Mgr:Start()
    _G.REUtil:GetRE("ReqFish").OnServerEvent:Connect(StartFish)
    _G.REUtil:GetRE("CancelFish").OnServerEvent:Connect(CancelFish)

    _G.REUtil:GetRE("DoneFish").OnServerEvent:Connect(function(player, done) 
        if done ~= true and done ~= false then return end
        if done == true then
            DoneFish(player)
        else
            FishTimeEnd(player)
        end
    end)

    _G.REUtil:GetRE("RodLevelUp").OnServerEvent:Connect(RodLevelUp)
    _G.REUtil:GetRE("FishLevelUp").OnServerEvent:Connect(FishLevelUp)
end

function Mgr:Update(deltaTime)
    local nowTime = World:GetServerTime()
    local removeMap = {}
    for uid, fishInfo in pairs(playerFishMap) do
        if fishInfo.EndTime < nowTime then
            removeMap[uid] = true
        end
    end

    for uid, v in pairs(removeMap) do
        local player = Players:GetPlayerByUserId(uid)
        if player then
            FishTimeEnd(player)
        else
            playerFishMap[uid] = nil
        end
    end
end
```

## 存档管理 (server/Mgr/MgrPlayerData.lua + server/Data/PlayerData.lua)

核心设计：
- `MgrPlayerData`：管理所有玩家的存档实例，玩家加入时创建并初始化，离开时保存并销毁，每帧检查自动存档
- `PlayerData`：存档类，使用 `DataStoreService` 读写，支持重试、加锁、自动存档间隔、Attribute 同步

```lua
-- MgrPlayerData.lua
local Mgr = {}
local DataMap = {}
local World = game:GetService("World")
local Task = game:GetService("Task")
local PlayerData = require("server.Data.PlayerData")

function Mgr:GetDataInst(player)
    local pData = DataMap[player.UserId]
    if not pData then return end
    if not pData.Inited then
        if not pData.Locked then
            Task:Spawn(function() 
                pData:Init(TRY_COUNT_INT)
            end)
        end
        return 
    end
    return pData
end

function Mgr:OnPlayerAdded(player)
    local pData = PlayerData.New(player)
    DataMap[player.UserId] = pData
    Task:Spawn(function() 
        pData:Init(TRY_COUNT_INT)
    end)
end

function Mgr:OnPlayerRemoving(player)
    local pData = DataMap[player.UserId]
    if pData then
        Task:Spawn(function() 
            pData:Save(TRY_COUNT_SAVE)
            pData:Destroy()
        end)
    end
    DataMap[player.UserId] = nil
end

function Mgr:Update(deltaTime)
    local nowTime = World:GetServerTime()
    for uid, pData in pairs(DataMap) do
        if not pData.Locked then
            if pData.Inited then
                if pData.Changed and pData.NextSaveTime < nowTime then
                     Task:Spawn(function() 
                        pData:Save(TRY_COUNT_SAVE)
                    end)
                end    
            else
                Task:Spawn(function() 
                    pData:Init(TRY_COUNT_SAVE)
                end)
            end
        end
    end
end

_G.MgrPlayerData = Mgr
```

```lua
-- PlayerData.lua
-- @runtime server
local PlayerData = {}
PlayerData.__index = PlayerData

local DataStoreService = game:GetService("DataStoreService")
local AUTO_SAVE_TIME_INTERVAL = 30
local KEY_PLAYER_DATA = "PlayerData"
local KEY_GLOBAL = "global"

local InitData = {
    FishCoin = 0,
    FishCount = 0,
    FishLevel = 1,
    RodLevel = 1,
}

function PlayerData.New(player)
    local t = {}
    setmetatable(t, PlayerData)
    t.Player = player
    return t
end

function PlayerData:Init(tryCount)
    if not self.Player then return end
    if self.Locked then return end
    if not tryCount then tryCount = 1 end

    self.Locked = true
    local myDataStore = DataStoreService:GetDataStore(KEY_PLAYER_DATA, KEY_GLOBAL)
    while tryCount > 0 do
        local success, data = pcall(function() 
            return myDataStore:GetAsync(self.Player.UserId)
        end)
       
        if success then
            if not data then
                data = {}
                for k,v in pairs(InitData) do
                    if type(v) ~= "table" then
                        data[k] = v
                    end
                end
            end
            self.Data = data
            self.Locked = false
            self.Inited = true
            self.NextSaveTime = World:GetServerTime() + AUTO_SAVE_TIME_INTERVAL
            self:Sync()
            return
        end
        tryCount = tryCount - 1
        Task:Wait(1)
    end
    self.Locked = false
    self.Inited = false
end

function PlayerData:Save(tryCount)
    if not self.Player then return end
    if self.Locked or not self.Inited then return end
    local myDataStore = DataStoreService:GetDataStore(KEY_PLAYER_DATA, KEY_GLOBAL)
    if not tryCount then tryCount = 1 end
    self.Locked = true
    while tryCount > 0 do
        local success, data = pcall(function() 
            return myDataStore:SetAsync(self.Player.UserId, self.Data)
        end)
        if success then
            self.Locked = false
            self.Changed = false
            self.NextSaveTime = World:GetServerTime() + AUTO_SAVE_TIME_INTERVAL
            return
        end
        tryCount = tryCount - 1
        Task:Wait(1)
    end
    self.Locked = false
end

function PlayerData:UpdateData(updateCallBack, doSync)
    if not self.Inited then return end
    if updateCallBack then
        updateCallBack(self.Data) 
        self.Changed = true
        if doSync then
            self.NextSaveTime = 0
            self:Sync()
        end
    end
end   

function PlayerData:Sync()
    for k, v in pairs(InitData) do
        local curValue = self.Data[k]
        self.Player:SetAttribute(k, curValue)
    end
end
```

## 游戏配置与抽奖 (common/GameCfg.lua)

鱼类配置、鱼竿/钓鱼等级配置、掉落权重抽奖：

```lua
local GameCfg = {}

GameCfg.FishMap = {
    Fish001 = {Id = "Fish001",  Name = "草鱼",  Icon = "official://image/37132",    ReqStep = 3,    Coin = 40},
    Fish002 = {Id = "Fish002",  Name = "小丑鱼",    Icon = "official://image/37137",    ReqStep = 2,    Coin = 25},
    -- ...
    Fish012 = {Id = "Fish012",  Name = "七彩鱼",    Icon = "official://image/37129",    ReqStep = 6,    Coin = 300},
    Fish013 = {Id = "Fish013",  Name = "大章鱼",    Icon = "official://image/33706",    ReqStep = 6,    Coin = 250},
}

GameCfg.MaxRodLv = 5
GameCfg.RodLevelMap = {}
GameCfg.RodLevelMap[1] = { Cost = 100, FishTime = 4 }
GameCfg.RodLevelMap[2] = { Cost = 500, FishTime = 4.5 }
-- ...
GameCfg.RodLevelMap[5] = { Cost = 0, FishTime = 6 }

GameCfg.MaxFishLv = 5
GameCfg.FishLevelMap = {}
GameCfg.FishLevelMap[1] = {
    Cost = 100,
    Loot = {
        Fish001 = 1, Fish002 = 1, Fish003 = 1, Fish004 = 1,
    }
}
-- 等级越高，可钓到的鱼种类越多，稀有鱼权重越高
GameCfg.FishLevelMap[5] = {
    Cost = 0,
    Loot = {
        Fish001 = 1, Fish002 = 1, Fish003 = 1, Fish004 = 1,
        Fish005 = 2, Fish006 = 2, Fish007 = 2,
        Fish008 = 3, Fish009 = 3, Fish010 = 3,
        Fish011 = 4, Fish012 = 4, Fish013 = 4,
    }
}

--权重抽奖：loot表中value为权重，随机返回命中的key
function GameCfg:GetLootRst(loot)
    local total = 0
    for _, v in pairs(loot) do
        total = total + v
    end

    local randomValue = math.random(total)
    for k, v in pairs(loot) do
        if randomValue > v then
            randomValue = randomValue - v
        else
            return k
        end
    end
end

return GameCfg
```

## RemoteEvent管理 (common/REUtil.lua)

统一管理 RemoteEvent 的创建和缓存，并提供客户端请求 CD 拦截：

```lua
local REUtil = {}
local World = game:GetService("World")
local RunService = game:GetService("RunService")

REUtil.REMap = {}
local RECDCheckMap = {}

function REUtil:GetRE(eventName)
    local targetRE = REUtil.REMap[eventName]
    if not targetRE then 
        targetRE = RemoteEvent.New(eventName)
        REUtil.REMap[eventName] = targetRE
    end
    return targetRE
end

--CD拦截成功Return true 
function REUtil:CheckRECD(player, reName, duration)
    if not duration then duration = 1 end
    local pMap = RECDCheckMap[player.UserId]
    if not pMap then
        pMap = {}
        RECDCheckMap[player.UserId] = pMap
    end
    local workTime = pMap[reName]
    local nowTime = World:GetServerTime()
    if not workTime or workTime < nowTime then
        pMap[reName] = nowTime + duration
        return
    end
    return true
end

if RunService:IsServer() then
    local Players = game:GetService("Players")
    Players.PlayerRemoving:Connect(function(player)
        RECDCheckMap[player.UserId] = nil        
    end)
end

_G.REUtil = REUtil
```

## 钓鱼入口 (client/LocalFishEnter.lua)

核心设计：
- 监听触发器区域（TGUnitFish / TGUnitShop）的进入/离开，显示钓鱼按钮或打开商店
- 在触发器单位上创建场景 UI（3D 空间中的 UI）
- 监听玩家 Attribute 变化刷新金币显示，带数字滚动动画

```lua
local LocalFishEnter = {}
local Players = game:GetService("Players")
local Task = game:GetService("Task")
local World = game:GetService("World")
local LocalPlayer = Players.LocalPlayer
local LabelCoin = nil

function LocalFishEnter:ReqFish()
    if _G.REUtil:CheckRECD(LocalPlayer, "ReqFish", 1) then return end
    _G.REUtil:GetRE("ReqFish"):FireServer()
end

local function DoCoinAnim(from, to)
    local stepCount = 15
    local stepValue = (to - from)/stepCount
    local curValue = from
    local startPlay = false
    while stepCount > 0 do
        if startPlay or #_G.MgrGameUI:IsAnyScreenOpen({"ScreenMain"})==0 then
            stepCount = stepCount - 1
            curValue = curValue + stepValue
            LabelCoin.Text = tostring(math.floor(curValue))
            startPlay = true
        end
        Task:Wait(0.033)
    end
    LabelCoin.Text = tostring(to)
end

function LocalFishEnter:Start()
    local UIRoot = _G.GameUI:GetUIRoot()
    local ScreenMain = UIRoot:FindFirstChild("ScreenMain")
    local ScreenFishing = UIRoot:FindFirstChild("ScreenFishing")
    local BtnFishEnter = ScreenMain:FindFirstChild("BtnFishEnter", true)
    ScreenMain.Visible = true
    ScreenMain.LocalZOrder = 0
    ScreenFishing.LocalZOrder = 10

    self.BtnFishEnter = BtnFishEnter
    BtnFishEnter.OnClicked:Connect(function() 
        self:ReqFish()
    end)

    --钓鱼触发区域
    local TGUnitFish = _G.Util:WaitForChild(World, "TGUnitFish")
    TGUnitFish.OnTriggerEnter:Connect(function(otherUnit) 
        if otherUnit == Players.LocalPlayer.Character then
            BtnFishEnter.Visible = true
        end
    end)
    TGUnitFish.OnTriggerExit:Connect(function(otherUnit) 
        if otherUnit == Players.LocalPlayer.Character then
            BtnFishEnter.Visible = false
        end
    end)

    --在触发器单位上创建场景UI
    local sceneNode = _G.GameUI:CreateSceneNode("map://preset/u621115343554ccea235520655847b05", TGUnitFish)
    if sceneNode then
        sceneNode.Visible = true
    end
    
    --商店触发区域
    local TGUnitShop = _G.Util:WaitForChild(World, "TGUnitShop")
    TGUnitShop.OnTriggerEnter:Connect(function(otherUnit) 
        if otherUnit == Players.LocalPlayer.Character then
            if _G.MgrGameUI:IsScreenOpen("ScreenFishing") then return end
            _G.MgrGameUI:OpenScreen("ScreenShop", {})
        end
    end)
    TGUnitShop.OnTriggerExit:Connect(function(otherUnit) 
        if otherUnit == Players.LocalPlayer.Character then
            if not _G.MgrGameUI:IsScreenOpen("ScreenShop") then return end
            _G.MgrGameUI:CloseScreen("ScreenShop")
        end
    end)
    _G.GameUI:CreateSceneNode("map://preset/uf5ad80a4c6a40d59b7f6e0eb99a58c0", TGUnitShop, Vector3.New(0, 7, 0))

    --监听金币变化
    LocalPlayer:GetAttributeChangedSignal("FishCoin"):Connect(UpdatePlayerCoin)
    UpdatePlayerCoin()
end

return LocalFishEnter
```

## 钓鱼界面 (client/ScreenHandlers/ScreenFishing.lua)

核心设计：
- 数字点击小游戏：按顺序点击按钮（1→2→...→ReqStep），点错则重置
- 进度条用 `TimerService:CreateTimer` 每帧更新
- 点击时播放 UI 特效（正确/错误不同效果）
- 钓鱼完成/超时弹出奖励弹窗

```lua
local ScreenHandler = {}
ScreenHandler.UINodes = {
    "BtnClose", "Btn1", "Btn2", "Btn3", "Btn4", "Btn5", "Btn6",
    "ProgressRoot", "FrameNumsArea", "Bg", "UIFXTestYes", "UIFXTestNo",
    "BtnRewardConfirm", "RewardRootBG", "LabelRewardMsg", "ImageReward",
}
ScreenHandler.UINodeMap = {}

local TimerService = game:GetService("TimerService")
local World = game:GetService("World")
local Task = game:GetService("Task")
local GameCfg = require("common.GameCfg")

local curStep = 0
local endTime = 0
local totalTime = 1
local runTimer = nil

local function ResetStep()
    curStep = 0
    local FrameNumsArea = ScreenHandler.UINodeMap.FrameNumsArea
    local startPos = FrameNumsArea.Position
    local size = FrameNumsArea.Size
    local cellSize = ScreenHandler.UINodeMap.Btn1.Size
    local cellX = cellSize.x
    local cellY = cellSize.y
    local countX = math.floor(size.x/cellX) - 2
    local countY = math.floor(size.y/cellY) - 2 

    local fishCfg = GameCfg.FishMap[PassBy.FishId]
    PassBy.ReqStep = fishCfg.ReqStep

    --随机布置按钮位置
    local indexMap = {}
    for i = 1, MaxNum do 
        local btnN = ScreenHandler.UINodeMap["Btn" .. i]
        if i > PassBy.ReqStep then
            btnN.Visible = false
        else
            btnN.Visible = true
            local x,y,indexStr = GetXY()
            while(indexMap[indexStr]) do
                x,y,indexStr = GetXY()
            end
            indexMap[indexStr] = true
            local offsetV2 = Vector2.New(cellX * x, cellY * y)
            btnN.Position = startPos + offsetV2
        end
    end
end

local function HandleNumClick(num)
    local isRight = curStep + 1 == num
    local btnN = ScreenHandler.UINodeMap["Btn" .. num]
    local tempEffect = ScreenHandler.UINodeMap["BtnEffect" .. num]
    tempEffect.Position = btnN.Position
    local effectId = isRight and 2591 or 2425
    tempEffect.EffectId = effectId
    tempEffect.Visible = true
    tempEffect:PlayAnimation()
    Task:Delay(1, function() 
        tempEffect:StopAnimation()
        tempEffect.Visible = false
    end)

    if isRight then   
        btnN.Visible = false
        curStep = curStep + 1
        if curStep == PassBy.ReqStep then
            _G.REUtil:GetRE("DoneFish"):FireServer(true)
        end
    else
        ResetStep()
    end
end

local function UpdateTime()
    local ProgressRoot = ScreenHandler.UINodeMap.ProgressRoot
    local leftTime = endTime - World:GetServerTime()
    if leftTime < 0 then
        _G.REUtil:GetRE("DoneFish"):FireServer(false)
        runTimer:Cancel()
        runTimer = nil
        ProgressRoot.Percent = 1
        return
    end
    local timeRate = 100 - 100*leftTime/totalTime
    ProgressRoot.Percent = math.ceil(timeRate)
end

function ScreenHandler:Init()
    self.Inited = true
    self.Links = {}
    --创建按钮点击特效
    local euiMgr = _G.GameUI:GetEuiManager()
    for i = 1, MaxNum do
        local btnN = self.UINodeMap["Btn" .. i]
        local effect = game:GetService("World"):CreateUnit("EUIEffect", { Parent = self.RootNode,
            EffectId = 2425,
            LoopPlay = false,
        })
        effect.Name = "BtnEffect"..i
        self.UINodeMap[effect.Name] = effect
        effect.Visible = false
        btnN.OnClicked:Connect(function(player) 
            HandleNumClick(i)
        end)
    end
end

function ScreenHandler:OpenScreen(passBy)
    PassBy = passBy
    if PassBy.TimeOver then
        self:TimeOverPop()
        return
    end
    if PassBy.DoReward then
        self:DoReward()
        return
    end
    self.UINodeMap.RewardRootBG.Visible = false
    ResetStep()
    totalTime = PassBy.TotalTime
    endTime = World:GetServerTime() + totalTime
    runTimer = TimerService:CreateTimer(-1, 0.033, true, UpdateTime)
end
```

## 界面管理器 (client/MgrGameUI.lua)

核心设计：
- 通过 `require` 动态加载 ScreenHandler，自动初始化 UINodeMap
- 支持透明度动画开关界面
- 维护当前打开界面列表

```lua
local MgrGameUI = {}
local OpenScreenRE = REUtil:GetRE("OpenScreenRE")
local CloseScreenRE = REUtil:GetRE("CloseScreenRE")
local curShowMap = {}
local euiRoot = Players.LocalPlayer.PlayerGui.EuiManager:GetRootNode()

local function GetNodeByName(nodeName)
    return euiRoot:FindFirstChild(nodeName, true)
end

function MgrGameUI:GetScreen(screenName)
    local nodeName = UINodes[screenName] -- UINodes 保存节点 Name
    local screenNode = GetNodeByName(nodeName)
    local handlerName = string.format("client.ScreenHandlers.%s", screenName)
    local screenHandler = require(handlerName)

    screenHandler.ScreenName = screenName
    screenHandler.RootNode = screenNode
    if not screenHandler.Inited and screenHandler.UINodes and screenHandler.UINodeMap then
        for k, v in pairs(screenHandler.UINodes) do
            local childName = UINodes[v]
            local uiNode = nil
            if childName then
                uiNode = GetNodeByName(childName)
            else
                uiNode = screenNode:FindFirstChild(v, true)
            end
            if uiNode then
                screenHandler.UINodeMap[v] = uiNode
            end
        end
        screenHandler:Init()
    end
    return screenHandler
end 

function MgrGameUI:OpenScreen(screenName, passBy, useAnim)
    local screenHandler = MgrGameUI:GetScreen(screenName)
    if not screenHandler then return end
    if not screenHandler.RootNode.Visible then
        if useAnim then
            screenHandler.RootNode.Opacity = 0
            screenHandler.RootNode.Visible = true
            local duration = 1
            screenHandler.RootNode:TweenOpacity(
                1,
                Enums.EasingDirection.Out,
                Enums.EasingStyle.Linear,
                duration,
                true,
                function() end
            )
            Task:Delay(duration, function()
                screenHandler.AnimOpen = nil
                screenHandler.RootNode.Opacity = 1
            end)
        else
            screenHandler.RootNode.Opacity = 1
            screenHandler.RootNode.Visible = true
        end
    end
    if screenHandler.OpenScreen then
        screenHandler:OpenScreen(passBy)
    end
    curShowMap[screenName] = true
end

OpenScreenRE.OnClientEvent:Connect(function(payload)
    if type(payload) ~= "table" then return end
    MgrGameUI:OpenScreen(payload.screenName, payload.passBy, payload.useAnim)
end)
CloseScreenRE.OnClientEvent:Connect(function(screenName, useAnim)
    MgrGameUI:CloseScreen(screenName, useAnim)
end)

_G.MgrGameUI = MgrGameUI
```

## 本地马达控制 (client/LocalMotorUnitCtrl.lua)

核心设计：
- 遍历世界所有单位，对带有 `RegRotate` / `LocalTweenPosition` 属性的单位应用旋转或位移动画
- 旋转用 `Heartbeat` 手动累加角度
- 位移用 `TweenService` 创建补间动画

```lua
-- @api-type unit SpaceUnit
local World = game:GetService("World")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Task = game:GetService("Task")

local ctrl = {}

function ctrl:TweenRotate(unit)
    local RotateSpd = unit:GetAttribute("RegRotate")
    if not RotateSpd then return end
    local connection = nil
    local rv = unit.Rotation:GetVectorV()
    local orginV = Vector3.New(math.deg(rv.x), math.deg(rv.y), math.deg(rv.z))
    
    connection = RunService.Heartbeat:Connect(function(dt)
        if (not unit or not unit.Parent) and connection then
            connection:Disconnect()
            connection = nil
            return
        end
        orginV = orginV + RotateSpd* dt
        unit.Rotation = Quaternion.FromEulerAngles(orginV.x, orginV.y, orginV.z)
    end)
end

function ctrl:TweenPosition(unit)
    local offsetPos = unit:GetAttribute("LocalTweenPosition")
    if not offsetPos then return end
    local Time = unit:GetAttribute("Time") or 2
    local DelayTime = unit:GetAttribute("DelayTime") or 0
    local IsReverse = unit:GetAttribute("IsReverse")
    local Loop = unit:GetAttribute("Loop") or -1
    
    local tweenInfo = TweenInfo.New(Time, Enums.EasingStyle.Linear, Enums.EasingDirection.InOut, Loop, IsReverse, DelayTime)
    local goal = { Position = unit.Position + offsetPos}
    local tween = TweenService:Create(unit, tweenInfo, goal)
    if tween then
        tween:Play()
    end
end

function ctrl:Start()
    if ctrl.Inited then return end
    ctrl.Inited = true
    local allUnit = World:GetDescendants()
    for k,v in pairs(allUnit) do
        ctrl:DoLocalMotor(v)
    end
    World.DescendantAdded:Connect(function(unit) 
        ctrl:DoLocalMotor(unit)
    end)
end

return ctrl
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
local TweenService = game:GetService("TweenService")
local DataStoreService = game:GetService("DataStoreService")
local PhysicsService = game:GetService("PhysicsService")
```

### RemoteEvent 通信
```lua
--创建/获取（同名复用）
local re = RemoteEvent.New("ReqFish")

--服务端→客户端
re:FireClient(player, data)
re:FireAllClients(data)

--客户端→服务端
re:FireServer(data)

--监听：当前契约最多一个可选 payload
re.OnServerEvent:Connect(function(player, payload) end)
re.OnClientEvent:Connect(function(payload) end)
```

### DataStore 存档
```lua
-- @runtime server
local DataStoreService = game:GetService("DataStoreService")
local store = DataStoreService:GetDataStore("PlayerData", "global")
Task:Spawn(function()
    local key = tostring(userId)
    local success, data = pcall(function() return store:GetAsync(key) end)
    if success then
        local saved = pcall(function() store:SetAsync(key, data) end)
    end
    -- RemoveAsync 只用于业务已确认需要删除的键，不作为常规保存流程
end)
```

### 玩家 Attribute
```lua
player:SetAttribute("FishCoin", 100)
local coin = player:GetAttribute("FishCoin")
player:GetAttributeChangedSignal("FishCoin"):Connect(function() ... end)
```

### 触发器区域
```lua
local tgUnit = World:FindFirstChild("TGUnitFish")
tgUnit.OnTriggerEnter:Connect(function(otherUnit) ... end)
tgUnit.OnTriggerExit:Connect(function(otherUnit) ... end)
```

### 单位创建与特效
```lua
-- fxUri 必须来自编辑器选择器或已验证配置；Duration 不等于自动销毁 Unit
local effectUnit = World:CreateUnit("EffectUnit", {
    Parent = fxRoot,
    EffectId = fxUri,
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

### EUI 界面
```lua
local euiMgr = Players.LocalPlayer.PlayerGui.EuiManager
local node = euiMgr:GetRootNode():FindFirstChild(name, true)
node.Visible = true
node.Opacity = 0
node.Text = "文本"
node.TextColor = Color.New(255, 0, 0, 255)
node:TweenOpacity(1, Enums.EasingDirection.Out, Enums.EasingStyle.Linear, duration, true, function() end)
node.LocalZOrder = 10                  --层级
node:FindFirstChild(name, true)        --递归查找子节点

--创建UI特效
local effect = game:GetService("World"):CreateUnit("EUIEffect", { Parent = parentNode, EffectId = 2591, LoopPlay = false })
effect:PlayAnimation()
effect:StopAnimation()

--场景UI（3D空间中的UI）
local sceneNode = eui:CreateSceneUIByPrefabKeyAttachUnit(prefabKey, attachUnit, "AttachPoint", offset, true)
```

### TimerService 定时器
```lua
--repeatCount=-1 无限循环, interval=0.033 约30帧/秒
local timer = TimerService:CreateTimer(-1, 0.033, true, function() ... end)
timer:Cancel()
```

### TweenService 补间动画
```lua
local tweenInfo = TweenInfo.New(Time, Enums.EasingStyle.Linear, Enums.EasingDirection.InOut, Loop, IsReverse, DelayTime)
local goal = { Position = unit.Position + offsetPos }
local tween = TweenService:Create(unit, tweenInfo, goal)
tween:Play()
```

### Task 协程
```lua
Task:Spawn(function() ... end)   --异步执行
Task:Wait(0.033)                 --等待
Task:Delay(1, function() ... end) --延迟执行
Task:Defer(function() ... end)    --延迟到下一帧
```

### 玩家相关
```lua
Players.LocalPlayer                              --本地玩家
Players:GetPlayerByUserId(uid)                   --按UserId获取
Players:GetPlayerFromCharacter(unit)             --从角色单位获取
player.Character                                 --角色单位
player.UserId                                   --唯一ID
player.Name                                     --玩家名
player.Character:AddTag("Player")               --为角色单位添加标签
player.Character:HasTag("Player")               --检查角色单位标签
player.CharacterAdded:Connect(function(char) end)
player:Kick()                                   --踢出玩家
```

### 通知
```lua
-- @runtime client
local screenGui = game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui
screenGui:ShowTips(msg, duration)
```
