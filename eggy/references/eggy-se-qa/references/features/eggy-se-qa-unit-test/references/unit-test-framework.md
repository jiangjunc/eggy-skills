# 单元测试框架

## 架构总览

借助 CLI `exec --platform server` 在真实运行时中直接 `require` 模块、调用函数，逐个验证输入输出。不使用外部框架，不使用 Mock，不修改任何游戏代码。

| 角色 | 职责 |
|---|---|
| CLI | 通过 `exec --platform server` 在运行时中执行测试入口 |
| 测试文件（如 `server/unit_test.lua`） | 极简断言框架 + 状态快照/恢复 + 测试套件 |
| 真实运行时 | 提供引擎服务，测试中创建的 Unit 是真实的 |
| 日志 | 断言结果以 `[UnitTest:PASS]` / `[UnitTest:FAIL]` 输出到编辑器日志，用 `$CLI log grep "UnitTest" --play-session <id>` 读取（CLI 连不上时才退回直接读 `log.txt`） |

### 运行时环境约束

Eggy 运行时是高度受限的 Lua 环境，通过实际探测确认：

| 标准库 | 可用性 | 说明 |
|---|---|---|
| `package` | ❌ nil | 无 `package.loaded`，无法清空缓存获取新模块实例 |
| `loadfile` / `dofile` / `loadstring` | ❌ nil | 无法动态加载文件或执行代码字符串 |
| `io` / `os` | ❌ nil | 无文件 I/O 和系统时间 |
| `require` | ✅ | 可用，但内部缓存，每次返回同一实例 |
| `math` / `string` / `table` | ✅ | 标准库可用 |
| `pcall` / `print` | ✅ | 用于错误捕获和日志输出 |

### 状态隔离

由于 `package.loaded` 不可用，`require` 始终返回同一实例。测试通过 **API 快照/恢复** 实现隔离：

1. **测试前**：通过模块公开 API 保存当前状态（如遍历格子保存地形值、记录已有建筑 ID）
2. **测试中**：在模块上直接操作，`pcall` 包裹防止异常中断
3. **测试后**：恢复状态，销毁测试中创建的 Unit

> 测试应在游戏初始状态（如 BUILD 阶段、场上无建筑）时运行，此时模块状态最干净。

**关于侵入性**：API 快照/恢复依赖模块暴露足够的公开 API 来保存和恢复内部状态。这是 `package.loaded` 不可用时的妥协方案，并非完全零侵入：

- 如果模块**恰好已有**足够的 API（如 `GetTerrain`/`SetTerrain`/`GetBuildings`/`RemoveBuilding`），测试仅作为普通消费者调用，无需修改游戏代码
- 如果模块的 API **不足以**完整恢复状态（如内部计数器 `nextBuildingId` 无法重置），模块**可选地**提供测试支持 API（如 `ResetState`/`GetInternalState`），但这属于对游戏代码的侵入，**不强求**

> **设计建议**：模块是否提供测试支持 API 由模块作者自行权衡。提供则测试更完整，不提供则测试覆盖范围受限，但不影响游戏代码的整洁性。

## 优势与局限

**优势**：测试代码不修改游戏逻辑（仅在 `require` 时加载）、无 Mock 真实环境验证、确定性构造绕过随机、失败精确定位到具体函数和断言。

**局限**：无法获取全新模块实例（依赖快照/恢复）、部分内部状态可能无法通过现有 API 恢复（如计数器）、测试需了解模块内部状态结构才能正确快照、浮点精度需用容差比较（`checkInRange`）、不覆盖依赖状态机时序或跨端通信的逻辑。

## 框架接入

**原则**：

- **不修改游戏逻辑**：测试代码仅在 `require` 时加载，不修改任何游戏逻辑代码。移除测试文件后游戏正常运行
- **按需加载**：测试脚本通过 `require` 加载，不加载不执行
- **无 Mock**：引擎服务真实可用，测试路径与游戏一致
- **可选测试支持 API**：模块可选地提供状态重置/查询 API 供测试使用，但不强求。未提供时测试仅覆盖可通过现有 API 隔离的部分

### 1. 创建测试文件

在 `server/` 或 `client/` 目录下创建测试文件（如 `server/unit_test.lua`），包含断言框架和测试套件。

### 2. 极简断言框架

不依赖外部库，自行实现断言工具：

```lua
local function createRunner(suiteName)
    local r = { suiteName = suiteName, passed = 0, failed = 0 }

    function r:check(name, ok, detail)
        if ok then
            self.passed = self.passed + 1
            print("[UnitTest:PASS] " .. self.suiteName .. " :: " .. name)
        else
            self.failed = self.failed + 1
            local msg = "[UnitTest:FAIL] " .. self.suiteName .. " :: " .. name
            if detail then msg = msg .. " | " .. tostring(detail) end
            print(msg)
        end
    end

    function r:checkEqual(name, actual, expected)
        self:check(name, actual == expected,
            "expected " .. tostring(expected) .. " got " .. tostring(actual))
    end

    function r:checkTrue(name, val)  self:check(name, val == true, "expected true") end
    function r:checkFalse(name, val) self:check(name, val == false, "expected false") end
    function r:checkNil(name, val)   self:check(name, val == nil, "expected nil") end
    function r:checkNotNil(name, val) self:check(name, val ~= nil, "expected non-nil") end

    function r:finish()
        print(string.format("[UnitTest:END] %s | passed=%d failed=%d",
            self.suiteName, self.passed, self.failed))
    end

    return r
end
```

### 3. 编写测试套件

每个测试场景通过 `runScenario` 执行，保证快照/恢复总是执行：

```lua
local function runScenario(r, name, fn)
    local saved = snapshot()           -- 保存模块状态
    local ok, err = pcall(fn, r, ...)  -- pcall 包裹，异常不中断
    if not ok then
        print("[UnitTest:ERROR] " .. name .. " | " .. tostring(err))
        r.failed = r.failed + 1
    end
    cleanup(saved)                     -- 恢复状态（即使失败也执行）
end
```

### 4. 确定性构造

游戏中随机逻辑（如随机建筑类型）难以精确断言。使用模块中已有的确定性接口构造指定数据：

```lua
-- 用 PlaceRecipeProduct 放置指定类型和等级的建筑，绕过随机逻辑
local b = BuildingSystem.PlaceRecipeProduct(gx, gz, {
    name = "ruby", level = 1, color = { 255, 0, 0 }
})
```

## 运行测试

0. **代码同步判脏**：若工作区的 Lua 由编辑器插件自动同步（编辑即生效），跳过本步。否则试玩运行的是编辑器内存中的代码，启动前先 `$CLI --json code diff`——干净直接启动；脏且为 AI 本会话所改则 `$CLI code push` 后启动（完整约定见根技能 `SKILL.md`《通用约定》）
1. 启动试玩，**轮询确认试玩已进入**（每 5 秒 `$CLI status` 一次，最多 10 次，直到 `In Game Runtime: True`；仍为 `False` 说明还在加载继续等；超时报错退出），并记下 `$CLI play start` 返回的 `session`
2. CLI 执行测试：

> 运行全部套件：

```bash
$CLI exec --platform server "require('server.unit_test').Run()"
```

> 运行指定套件：

```bash
$CLI exec --platform server "require('server.unit_test').Run('SelectedSuite')"
```

3. 用 `$CLI log grep "UnitTest" --play-session <session>` 读取日志，检查 `[UnitTest:PASS]` / `[UnitTest:FAIL]` 标记
4. 如需回归，改代码后重复 1~4

### 注意事项：状态污染

由于无法获取全新模块实例，测试共享游戏运行中的同一模块状态。即使每个场景做了快照/恢复，仍有残留风险（如内部计数器不可回退、快照遗漏新字段）。因此：

- **单元测试与集成测试不要在同一次试玩中混跑**：集成测试会驱动游戏状态机流转，改变模块状态，污染后续单元测试的隔离环境
- **单元测试应在游戏初始状态运行**：如 BUILD 阶段、场上无建筑时，模块状态最干净
- **重复运行需重启试玩**：多次执行 `Run()` 会累积状态残留，建议每次跑测前 `play stop` → `play start` 重新进入干净状态
- **套件间存在隐式依赖**：按 `SUITE_ORDER` 顺序执行，前序套件的状态残留可能影响后序套件。若单独运行某套件结果异常，尝试在干净状态下单独运行
