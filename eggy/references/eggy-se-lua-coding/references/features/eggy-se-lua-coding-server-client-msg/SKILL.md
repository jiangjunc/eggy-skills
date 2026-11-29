---
name: eggy-se-lua-coding-server-client-msg
description: >
  编写 Lua 代码使用 RemoteEvent 模块进行客户端与服务端之间的通信
---

## 使用的 API 模块

`RemoteEvent`：已被注入到全局域，可以直接使用

## 推荐的编码模式

不同的事件消息之间通过名称（字符串）进行区分，建议将事件定义写在生成项目的 `common/` 文件夹下，供客户端与服务器共同引入，避免定义不对称。

## 事件参数

当前公开接口每次只发送一个可选 `args: Any`。需要多个字段时统一封装成 table；不要按旧接口传多个位置参数。

- 服务端接收事件时，第一个参数总是 `player`，代表发送事件的玩家，是底层框架自动注入的；客户端在发送消息时**不需要**携带这个参数：

```lua
RemoteEvent.New("ExampleEvent").OnServerEvent:Connect(function(player, payload)
    print(payload.arg1, payload.arg2, payload.arg3)
end)
```

服务端必须把 `payload` 当成不可信输入：先校验类型、字段白名单、数值范围、玩家权限与调用频率，再修改权威状态。不要接受客户端直接传入奖励数、目标玩家或任意资源 ID。

```lua
RemoteEvent.New("ExampleEvent"):FireServer({ arg1 = arg1, arg2 = arg2, arg3 = arg3 })
```

- 客户端接收事件时，没有自动注入的参数；服务端在向单个玩家的客户端发送事件时，需要在 `FireClient()` 的第一个参数传入需要发送给的玩家：

```lua
RemoteEvent.New("ExampleEvent").OnClientEvent:Connect(function(payload)
    print(payload.arg1, payload.arg2, payload.arg3)
end)
```

```lua
local payload = { arg1 = arg1, arg2 = arg2, arg3 = arg3 }
RemoteEvent.New("ExampleEvent"):FireClient(player, payload) -- 向某个玩家的客户端发送
RemoteEvent.New("ExampleEvent"):FireAllClients(payload) -- 向所有玩家的客户端发送
```

## 代码示例

1. 使用单向通信的不同事件进行通信：

`common/remote_events.lua` ：

```lua
return {
  ["ServerToClientEvent"] = RemoteEvent.New("ServerToClientEvent"),
  ["ClientToServerEvent"] = RemoteEvent.New("ClientToServerEvent"),
}
```

`client/main.lua` ：

```lua
local remoteEvents = require("common.remote_events")
remoteEvents["ServerToClientEvent"].OnClientEvent:Connect(function()
    print("ServerToClientEvent received on client, fire ClientToServerEvent back to server")
    remoteEvents["ClientToServerEvent"]:FireServer()
end)
```

`server/main.lua` ：

```lua
local remoteEvents = require("common.remote_events")
remoteEvents["ClientToServerEvent"].OnServerEvent:Connect(function(player)
    print("ClientToServerEvent received on server")
end)

local TaskService = game:GetService("Task")
TaskService:Delay(5, function()
    remoteEvents["ServerToClientEvent"]:FireAllClients()
end)
```

2. 使用双向通信的单一事件进行通信（使用 table 参数进行动态适配）：

```lua
return {
  ["BidirectionalEvent"] = RemoteEvent.New("BidirectionalEvent"),
}
```

`client/main.lua` ：

```lua
local remoteEvents = require("common.remote_events")
remoteEvents["BidirectionalEvent"].OnClientEvent:Connect(function(payload)
    print("BidirectionalEvent received on client, fire BidirectionalEvent back to server")
    remoteEvents["BidirectionalEvent"]:FireServer({})
end)
```

`server/main.lua` ：

```lua
local remoteEvents = require("common.remote_events")
remoteEvents["BidirectionalEvent"].OnServerEvent:Connect(function(player, payload)
    if type(payload) ~= "table" then return end
    print("BidirectionalEvent received on server")
end)

local TaskService = game:GetService("Task")
TaskService:Delay(5, function()
    remoteEvents["BidirectionalEvent"]:FireAllClients({})
end)
```
