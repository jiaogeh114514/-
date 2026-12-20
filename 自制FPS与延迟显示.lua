-- 独立版：实时 FPS + NetworkPing | 移动端可拖动 | Delta 兼容
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local TextService = game:GetService("TextService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "PerfOverlay"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Name = "DragFrame"
frame.Size = UDim2.new(0, 220, 0, 36)
frame.Position = UDim2.new(0, 20, 0, 140)
frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
frame.BackgroundTransparency = 0.35
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = frame

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, -12, 1, 0)
label.Position = UDim2.new(0, 6, 0, 0)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.fromRGB(0, 255, 100)
label.TextSize = 15
label.Font = Enum.Font.GothamBold
label.TextXAlignment = Enum.TextXAlignment.Center
label.TextYAlignment = Enum.TextYAlignment.Center
label.Text = "FPS: --  |  Ping: -- ms"
label.Parent = frame

-- 优先读取同源 NetworkPing，失败回退 Data Ping
local function getPing()
    -- 1. LocalPlayer:GetNetworkPing()（和顶栏同源，通常返回秒，需要 *1000）
    local ok, netPing = pcall(function()
        return player:GetNetworkPing()
    end)
    if ok and type(netPing) == "number" and netPing > 0 then
        -- 防御：如果直接返回的是毫秒（>10），就不乘1000
        local ms = netPing < 10 and (netPing * 1000) or netPing
        return string.format("%.0f ms", ms)
    end

    -- 2. 回退 Stats Data Ping
    local ok2, val = pcall(function()
        local item = Stats.Network.ServerStatsItem["Data Ping"]
        if not item then return nil end
        local okStr, s = pcall(function() return item:GetValueString() end)
        if okStr and type(s) == "string" then
            local num = s:match("([%d%.]+)")
            if num then return tonumber(num) end
        end
        local okNum, n = pcall(function() return item:GetValue() end)
        if okNum and type(n) == "number" then return n end
        return nil
    end)
    if ok2 and val then
        return string.format("%.0f ms", val)
    end

    return "-- ms"
end

-- 实时 FPS，每 1 秒刷新一次
local frameCount = 0
local lastTime = os.clock()

RunService.RenderStepped:Connect(function()
    frameCount = frameCount + 1
    local now = os.clock()
    local elapsed = now - lastTime
    if elapsed >= 1 then
        local fps = math.floor(frameCount / elapsed + 0.5)
        label.Text = string.format("FPS: %d  |  Ping: %s", fps, getPing())
        frameCount = 0
        lastTime = now
    end
end)

-- 自适应宽度
local function updateWidth()
    local okSize, textSize = pcall(function()
        return TextService:GetTextSize(label.Text, label.TextSize, label.Font, Vector2.new(10000, 100))
    end)
    if okSize and textSize then
        frame.Size = UDim2.new(0, math.clamp(textSize.X + 28, 160, 320), 0, 36)
    end
end
task.delay(1.1, updateWidth)

-- 拖动逻辑（移动端 + PC）
local dragging, dragStart, startPos = false, nil, nil
frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)
