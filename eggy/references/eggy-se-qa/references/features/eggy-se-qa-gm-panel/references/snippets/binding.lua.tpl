-- ============================================================================
-- snippet: binding
-- 用途  : 指令回调绑定机制(BindCommand / SetFallback / AddCommand / _onCommand)
-- 插入  : module-shell 的 {{BINDING_INSERT}} 标记位置(即 return GmPanel 之前)
--
-- 【依赖的外部变量】(来自 module-shell)
--   _handlers      table<key, fn(player)>     已绑定的回调表
--   _fallback      fun(key, player) | nil     未绑定指令的兜底回调
--
--   以及(skeleton 内部按钮创建时需调用):
--   _onCommand(key, player)   私有触发函数(本 snippet 定义)
--
-- 【导出的函数名】(其他 skeleton 必须以此调用)
--   _onCommand(key, player)    ← 私有,按钮的 OnClicked 回调内调
--   GmPanel.BindCommand(key, handler)
--   GmPanel.SetFallback(handler)
--   GmPanel.AddCommand(group, spec)  ← 运行时追加(可选实现)
--
-- 【拼装备注】
--   若形态是 Tab,AddCommand 需配合 Tab 内容区的"动态插入"能力,较复杂,
--   本 snippet 默认 AddCommand 只追加到 COMMAND_GROUPS,
--   要求业务方调用后 Destroy→Init 重建 UI(注释里明示)。
-- ============================================================================

-- ============ _onCommand 私有触发(供 skeleton 引用) ============
---@param key string
---@param player any
local function _onCommand(key, player)
    local fn = _handlers[key]
    if type(fn) == "function" then
        fn(player)
        return
    end
    if type(_fallback) == "function" then
        _fallback(key, player)
        return
    end
    print(("[GmPanel] 未绑定回调: %s"):format(tostring(key)))
end

-- ============ 公开 API ============

---@param key string              指令 key(对应 COMMAND_GROUPS 中的 key 字段)
---@param handler fun(player)     回调,参数为触发点击的 player
function GmPanel.BindCommand(key, handler)
    if type(key) ~= "string" or key == "" then
        print("[GmPanel] BindCommand: key 必须为非空字符串")
        return
    end
    if handler ~= nil and type(handler) ~= "function" then
        print("[GmPanel] BindCommand: handler 必须为 function 或 nil")
        return
    end
    _handlers[key] = handler
end

---@param handler fun(key, player)  未绑定指令触发时的兜底回调;传 nil 清除
function GmPanel.SetFallback(handler)
    if handler ~= nil and type(handler) ~= "function" then
        print("[GmPanel] SetFallback: handler 必须为 function 或 nil")
        return
    end
    _fallback = handler
end

---@param group string     分组名(无分组场景传 nil 或 "default")
---@param spec table       { key=string, name=string, params=table? }
---@return boolean         追加成功返回 true
function GmPanel.AddCommand(group, spec)
    if type(spec) ~= "table" or type(spec.key) ~= "string" or type(spec.name) ~= "string" then
        print("[GmPanel] AddCommand: spec 必须含 key 和 name(均为 string)")
        return false
    end

    -- 追加到 COMMAND_GROUPS;注意:此修改仅影响数据,UI 需要 Destroy→Init 重建才能看到新按钮
    local groupName = group or "default"
    if COMMAND_GROUPS.commands and not COMMAND_GROUPS[1] then
        -- 平铺型:COMMAND_GROUPS = { commands = {...} }
        if groupName == "default" then
            table.insert(COMMAND_GROUPS.commands, spec)
        else
            -- 升级为分组型:不支持,提示用户重建配置
            print("[GmPanel] AddCommand: 当前为平铺型配置,追加分组指令需手动重构 COMMAND_GROUPS")
            return false
        end
    else
        -- 分组型
        local target
        for _, g in ipairs(COMMAND_GROUPS) do
            if g.group == groupName then target = g; break end
        end
        if not target then
            target = { group = groupName, commands = {} }
            table.insert(COMMAND_GROUPS, target)
        end
        table.insert(target.commands, spec)
    end

    print(("[GmPanel] AddCommand 已追加 %s.%s;调用 GmPanel.Destroy() 然后 GmPanel.Init() 重建 UI 以显示"):format(groupName, spec.key))
    return true
end
