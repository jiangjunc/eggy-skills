# 引导小游戏Demo

一个入门级的小游戏示例：玩家推动球体去碰撞方块得分，方块被命中后随机变换位置和旋转，游戏有 60 秒倒计时。涵盖了单位查找、碰撞事件、CFrame 变换、客户端/服务端通信（RemoteEvent）、EUI 界面更新、定时器（Heartbeat）等核心用法，适合作为最小可运行项目的学习起点。

## 项目结构

```
LuaSource_引导小游戏/
├── data/
│   ├── Prefab.lua               # 预设资源ID表（编辑器插件自动导出）
│   └── UINodes.lua              # UI节点ID表（编辑器插件自动导出）
├── server/
│   ├── main.lua                 # 服务端入口：游戏核心逻辑（碰撞、计分、倒计时、重置）
│   ├── TableMgr.lua             # 表数据管理器（通用数据查询封装）
│   └── _trigger/
│       ├── GlobalVars.lua       # 全局变量库（table 增删改查工具函数）
│       └── function_0.lua       # 触发器系统占位（引入 ProfileService）
└── client/
    └── main.lua                 # 客户端入口：UI显示、倒计时刷新、按钮事件
```

## 服务端入口 (server/main.lua)

核心设计：
- 通过 `World:FindFirstChild` 查找场景中的球体、方块、过滤墙
- 在球体上注册 `OnCollisionEnter`，记录最后触碰的玩家
- 在方块上注册 `OnCollisionEnter`，命中时播放特效、重置球体、随机变换方块、计分
- 用 `RunService.Heartbeat` 检测倒计时结束和球体跌出平台

```lua
local World = game:GetService("World") --获取游戏世界
local Task = game:GetService("Task")
local ball = World:FindFirstChild("球体") --获取世界下的球体
local passWall = World:FindFirstChild("过滤墙")--获取世界下的过滤墙
local PhysicsService = game:GetService("PhysicsService") --获取物理服务

--过滤墙半透明显示
passWall.ModelVisible = true
passWall.ModelAlpha = 0.5
passWall.ModelColor1 = tonumber("0000ff", 16)

local cube = World:FindFirstChild("方块") --获取世界下的方块

local Players = game:GetService("Players")
--创建与客户端通信的事件
local gameStartRE = RemoteEvent.New("GameStart")
local updatePointRE = RemoteEvent.New("UpdatePoint")

local GameInfoMap = {}

local startCFrame = ball.CFrame --记录球体的初始坐标CF
local cubeCFrame = cube.CFrame --记录方块的初始状态
local startPos = ball.Position --记录球体的初始坐标

--重置球体：速度归零 + 还原CFrame
local function ResetBall()
    ball.LinearVelocity = Vector3.New(0, 0, 0) --线速度归零
    ball.AngularVelocity = Vector3.New(0, 0, 0)--角速度归零
    ball.CFrame = startCFrame
    ball:SetAttribute("LastOwnerUID", nil)
end

--重置方块
local function ResetCube()
    cube.CFrame = cubeCFrame
end

--随机变换方块位置和旋转
local function RandomUpdateCube()
    cube.Position = cubeCFrame.Position + Vector3.New(0, 0, math.random(10) - 5) --z轴-5到5随机
    cube.Rotation = Quaternion.FromEulerAngles(0, math.random(90) - 45, 0) -- 绕 Y 轴随机 -45° 到 45°
end

--注册球体触碰事件，并为球体打上玩家标记
ball.OnCollisionEnter:Connect(function(otherUnit) 
    local player = Players:GetPlayerFromCharacter(otherUnit)
    if player then
        ball:SetAttribute("LastOwnerUID", player.UserId)
    end
end)

--在方块上添加碰撞事件
cube.OnCollisionEnter:Connect(function(otherUnit)
    if otherUnit == ball then
        local nowTime = World:GetServerTime()
        local lastHitTime = ball:GetAttribute("LastHitTime")
        if lastHitTime and nowTime - lastHitTime < 1 then
            --防止球体抖动导致的高频触发
            return
        end

        ball:SetAttribute("LastHitTime", nowTime)
        -- HitEffectUri 由编辑器资源选择器写入，不能把 preset URI 当成 EffectId
        local effectUri = ball:GetAttribute("HitEffectUri")
        if type(effectUri) == "string" and effectUri ~= "" then
            local effectUnit = World:CreateUnit("EffectUnit", {
                EffectId = effectUri,
                Position = ball.Position,
                Duration = 1,
                Visible = true,
            })
            Task:Delay(1, function()
                if effectUnit and effectUnit.Parent then
                    effectUnit:Destroy()
                end
            end)
        end
        local LastOwnerUID = ball:GetAttribute("LastOwnerUID")--取得玩家id
        ResetBall() --触发重置
        RandomUpdateCube()

        if not LastOwnerUID then return end
        local player = Players:GetPlayerByUserId(LastOwnerUID)--获取推球的玩家
        if player then
            local gameInfo = GameInfoMap[LastOwnerUID]  
            if not gameInfo then
                --首次命中：初始化游戏信息，60秒倒计时
                gameInfo = {
                    UserId = LastOwnerUID,
                    gamePoint = 0,
                    gameEndTime = 60 + nowTime --设置倒计时结束时间
                }
                GameInfoMap[LastOwnerUID] = gameInfo --缓存游戏进度
                gameStartRE:FireClient(player, { started = true, endTime = gameInfo.gameEndTime })
            else
                --后续命中：加分并通知客户端
                gameInfo.gamePoint = gameInfo.gamePoint + 1
                updatePointRE:FireClient(player, gameInfo.gamePoint)
            end
        end
    end
end)

--处理倒计时结束,并通知客户端
local function GameEnd(gameInfo)
    local player = Players:GetPlayerByUserId(gameInfo.UserId)
    gameStartRE:FireClient(player, {
        started = false,
        endTime = -1,
        message = "游戏结束，最终得分:" .. gameInfo.gamePoint,
    })
    GameInfoMap[gameInfo.UserId] = nil
    ResetCube() --还原方块位置
    ResetBall()
end

--重置按钮事件
local gameResetRE = RemoteEvent.New("GameReset")
gameResetRE.OnServerEvent:Connect(function(player) 
    local gameInfo = GameInfoMap[player.UserId]
    if gameInfo then
        GameEnd(gameInfo)
    else
        ResetCube()
        ResetBall()
    end
end)

--Heartbeat：检测倒计时结束 + 球体跌出平台
local RunService = game:GetService("RunService")
RunService.Heartbeat:Connect(function(deltaTime) 
    local nowTime = World:GetServerTime()
    for uid, gameInfo in pairs(GameInfoMap) do 
        if gameInfo.gameEndTime < nowTime then
           GameEnd(gameInfo)
        end
    end

    if startCFrame.Y - ball.Position.y > 5  --球体高度低于初始高度5单位
    or (ball.Position.x < passWall.Position.x and ball.LinearVelocity.Magnitude < 1) then --球体静止在非出生点
        ResetBall()--触发重置
    end
end)
```

## 客户端入口 (client/main.lua)

核心设计：
- 通过 `EuiManager:GetRootNode():FindFirstChild(name, true)` 按节点名获取 EUI 节点
- 监听服务端 RemoteEvent 更新倒计时和得分
- 用 `Heartbeat` 每秒刷新倒计时显示
- 重置按钮通过 RemoteEvent 通知服务端

```lua
-- @runtime client
local Players = game:GetService("Players")
local UINodes = require("data.UINodes") --获取UI资源表
local screenGui = Players.LocalPlayer.PlayerGui.ScreenGui

--获取EUI管理器
local function GetEUI()
    local lp = Players.LocalPlayer
    if not lp then return nil end
    return lp.PlayerGui.EuiManager
end

-- UINodes 表保存编辑器中配置的节点 Name
local function GetNodeByName(name)
    if not name then return nil end
    local euiMgr = GetEUI()
    if not euiMgr then return nil end
    return euiMgr:GetRootNode():FindFirstChild(name, true)
end

local LabelTime = GetNodeByName(UINodes["LabelTime"])
local LabelPoint = GetNodeByName(UINodes["LabelPoint"])

local BtnReset = GetNodeByName(UINodes["BtnReset"])
local gameResetRE = RemoteEvent.New("GameReset")
BtnReset.OnClicked:Connect(function()
    gameResetRE:FireServer()
end)

local World = game:GetService("World")
local RunService = game:GetService("RunService")

--客户端缓存游戏状态
local isGameStart = false
local gameEndTime = -1
local nextUpdateTime = 0

--更新UI显示内容
local function UpdateTime(fromEvent)
    if isGameStart then
        LabelTime.Text = "倒计时:" .. math.floor(gameEndTime - World:GetServerTime()) 
        if fromEvent then
            LabelPoint.Text = "当前得分：0"
        end
    else
        LabelTime.Text = ""
        LabelPoint.Text = "首次将球体命中方块后开始游戏！"
    end
end

--注册通信的事件
local gameStartRE = RemoteEvent.New("GameStart")
local updatePointRE = RemoteEvent.New("UpdatePoint")

gameStartRE.OnClientEvent:Connect(function(payload)
    gameEndTime = payload.endTime
    isGameStart = payload.started
    UpdateTime(true)
    if payload.message then
        screenGui:ShowTips(payload.message, 2)
    end
end)
updatePointRE.OnClientEvent:Connect(function(point) 
   LabelPoint.Text = "当前得分："..point
end)

UpdateTime() --初始化显示
RunService.Heartbeat:Connect(function(deltaTime) 
    if not isGameStart then
        return
    end

    local nowTime = World:GetServerTime()
    if nextUpdateTime > nowTime then
        return
    end

    nextUpdateTime = nowTime + 1 --间隔1秒刷新倒计时
    UpdateTime()
end)
```

## 全局变量库 (server/_trigger/GlobalVars.lua)

通用的 table 增删改查工具函数，供触发器系统使用：

```lua
local var_lib = {}
var_lib.var_table = {
}

function var_lib.get_var(target_var_table, value_type, key)
    return target_var_table[key]
end

function var_lib.set_var(target_var_table, value_type, key, value)
    target_var_table[key] = value
end

function var_lib.set_list_index(target_var_table, index, value)
    target_var_table[index] = value
end

function var_lib.insert_list_value(target_var_table, index, value)
    table.insert(target_var_table, index, value)
end

function var_lib.append_list_value(target_var_table, value)
    target_var_table[#target_var_table+1] = value
end

function var_lib.pop_list_index(target_var_table, index)
    table.remove(target_var_table, index)
end

function var_lib.remove_list_value(target_var_table, value)
    for i = 1, #target_var_table do
        if target_var_table[i] == value then
            table.remove(target_var_table, i)
            break
        end
    end
end

function var_lib.clear_list(target_var_table)
    target_var_table = {}
end

return var_lib
```

## 关键API

### 服务获取
```lua
local World = game:GetService("World")
local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")
local RunService = game:GetService("RunService")
local Task = game:GetService("Task")
```

### 世界/单位查找
```lua
local ball = World:FindFirstChild("球体")       --按名称查找世界下的单位
local cube = World:FindFirstChild("方块")
```

### 单位属性与变换
```lua
ball.CFrame = startCFrame                         --设置坐标变换
ball.Position = startPos                          --设置位置
ball.Rotation = Quaternion.FromEulerAngles(0, math.random(90) - 45, 0) -- 欧拉角参数单位为度
ball.LinearVelocity = Vector3.New(0, 0, 0)      --线速度归零
ball.AngularVelocity = Vector3.New(0, 0, 0)     --角速度归零
ball.LinearVelocity.Magnitude                     --速度大小
```

### 碰撞事件
```lua
ball.OnCollisionEnter:Connect(function(otherUnit) 
    local player = Players:GetPlayerFromCharacter(otherUnit)
end)

cube.OnCollisionEnter:Connect(function(otherUnit)
    if otherUnit == ball then
        -- ...
    end
end)
```

### 自定义属性（Attribute）
```lua
ball:SetAttribute("LastOwnerUID", player.UserId)
ball:SetAttribute("LastHitTime", nowTime)
local uid = ball:GetAttribute("LastOwnerUID")
```

### 客户端/服务端通信（RemoteEvent）
```lua
--服务端创建并触发
local gameStartRE = RemoteEvent.New("GameStart")
gameStartRE:FireClient(player, { started = true, endTime = gameInfo.gameEndTime })
gameStartRE:FireAllClients({ started = true, endTime = gameInfo.gameEndTime })

--服务端监听客户端
local gameResetRE = RemoteEvent.New("GameReset")
gameResetRE.OnServerEvent:Connect(function(player) ... end)

--客户端监听服务端
gameStartRE.OnClientEvent:Connect(function(payload) ... end)

--客户端触发服务端
gameResetRE:FireServer()
```

### 特效创建
```lua
-- effectUri 必须来自编辑器选择器或已验证配置，类型为 effect 资源 URI
local effectUnit = World:CreateUnit("EffectUnit", {
    EffectId = effectUri,
    Position = ball.Position,
    Duration = 1,
    Visible = true,
})
```

### 玩家相关
```lua
Players:GetPlayers()                        --获取所有玩家
Players:GetPlayerFromCharacter(otherUnit)   --从单位获取玩家
Players:GetPlayerByUserId(uid)              --从UserId获取玩家
Players.LocalPlayer                         --客户端本地玩家
player.UserId                               --玩家唯一ID
player.Character                            --玩家角色单位
```

### EUI 界面
```lua
local euiMgr = Players.LocalPlayer.PlayerGui.EuiManager
local node = euiMgr:GetRootNode():FindFirstChild(name, true) -- 按 Name 递归查找
node.Text = "倒计时:" .. time         --设置文本
BtnReset.OnClicked:Connect(function() --按钮点击事件
    gameResetRE:FireServer()
end)
```

### 定时器/帧更新
```lua
--Heartbeat 每帧执行
RunService.Heartbeat:Connect(function(deltaTime) ... end)

--延迟执行
Task:Delay(10, function() ... end)

--服务器时间
local nowTime = World:GetServerTime()
```

### 通知
```lua
-- @runtime client
local screenGui = game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui
screenGui:ShowTips("游戏结束，最终得分:" .. gameInfo.gamePoint, 2)
```
