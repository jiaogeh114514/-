-- 显示最初主游戏英文名 + 子服ID + 快捷复制按钮 | 移动端可拖动 | Delta 兼容
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "GameNameOverlay"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 360, 0, 44)
frame.Position = UDim2.new(0, 20, 0, 80)
frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
frame.BackgroundTransparency = 0.35
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = frame

-- 文字标签（留出右侧按钮空间）
local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, -78, 1, 0)
label.Position = UDim2.new(0, 8, 0, 0)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.fromRGB(0, 255, 100)
label.TextSize = 15
label.Font = Enum.Font.GothamBold
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextYAlignment = Enum.TextYAlignment.Center
label.TextTruncate = Enum.TextTruncate.AtEnd
label.Text = "正在解析最初游戏名..."
label.Parent = frame

-- 复制按钮
local copyBtn = Instance.new("TextButton")
copyBtn.Name = "CopyButton"
copyBtn.Size = UDim2.new(0, 60, 0, 28)
copyBtn.Position = UDim2.new(1, -68, 0.5, -14)
copyBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 80)
copyBtn.BorderSizePixel = 0
copyBtn.AutoButtonColor = true
copyBtn.Text = "复制"
copyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
copyBtn.TextSize = 14
copyBtn.Font = Enum.Font.GothamBold
copyBtn.Parent = frame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 6)
btnCorner.Parent = copyBtn

-- 用注入器的 request 强制英文请求
local function httpGetJson(url)
    local ok, res = pcall(function()
        return request({
            Url = url,
            Method = "GET",
            Headers = { ["Accept-Language"] = "en-US" }
        })
    end)
    if ok and res and res.Success and res.Body then
        local ok2, data = pcall(function()
            return HttpService:JSONDecode(res.Body)
        end)
        if ok2 then return data end
    end
    return nil
end

local function getRootPlaceId()
    local url = "https://games.roblox.com/v1/games?universeIds=" .. tostring(game.GameId)
    local data = httpGetJson(url)
    if data and data.data and data.data[1] and data.data[1].rootPlaceId then
        return data.data[1].rootPlaceId, data.data[1].name
    end
    return nil, nil
end

local function getPlaceNameEnglish(placeId)
    local url = "https://games.roblox.com/v1/games/" .. tostring(placeId)
    local data = httpGetJson(url)
    if data and data.name then
        return data.name
    end
    return nil
end

local function getFallbackName()
    local ok, info = pcall(function()
        return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId, Enum.InfoType.Asset)
    end)
    if ok and info and info.Name then
        return info.Name
    end
    return "未知游戏"
end

-- 保存当前要复制的名字
local currentCopyName = ""

-- 复制逻辑：优先用 Delta/执行器提供的 setclipboard，回退到 UI 剪贴板不可用提示
local function copyToClipboard(text)
    if not text or text == "" then return false end
    local ok = pcall(function()
        if type(setclipboard) == "function" then
            setclipboard(text)
        else
            error("no setclipboard")
        end
    end)
    if ok then return true end
    -- 部分环境可用 Clipboard 服务？Roblox 客户端无此服务，这里只做尝试
    return false
end

copyBtn.MouseButton1Click:Connect(function()
    if currentCopyName == "" then
        copyBtn.Text = "未加载"
        task.wait(1)
        copyBtn.Text = "复制"
        return
    end
    local ok = copyToClipboard(currentCopyName)
    if ok then
        copyBtn.Text = "已复制"
        copyBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 220)
    else
        copyBtn.Text = "失败"
        copyBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
    end
    task.wait(1.2)
    copyBtn.Text = "复制"
    copyBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 80)
end)

task.spawn(function()
    local rootPlaceId, universeName = getRootPlaceId()
    local rootName = nil

    if universeName and universeName ~= "" then
        rootName = universeName
    elseif rootPlaceId then
        rootName = getPlaceNameEnglish(rootPlaceId)
    end

    local currentPlaceId = tostring(game.PlaceId)

    if rootName then
        currentCopyName = rootName
        local isSub = (rootPlaceId and tostring(rootPlaceId) ~= currentPlaceId)
        if isSub then
            label.Text = "原游戏: " .. rootName .. " → 子服[" .. currentPlaceId .. "]"
        else
            label.Text = "原游戏: " .. rootName .. " [" .. currentPlaceId .. "]"
        end
    else
        local fallback = getFallbackName()
        currentCopyName = fallback
        label.Text = "游戏: " .. fallback .. " [" .. currentPlaceId .. "]"
    end

    local okSize, textSize = pcall(function()
        return TextService:GetTextSize(label.Text, label.TextSize, label.Font, Vector2.new(10000, 100))
    end)
    if okSize and textSize then
        frame.Size = UDim2.new(0, math.clamp(textSize.X + 100, 220, 560), 0, 44)
    end
end)

-- 拖动逻辑（移动端 + PC）
local dragging, dragStart, startPos = false, nil, nil
frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPos = true, input.Position, frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
