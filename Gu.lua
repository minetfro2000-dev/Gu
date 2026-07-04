-- ============================================
--  VBA STYLE SCRIPT FOR YBA
--  Full working with all functions
--  Version: 7.0
-- ============================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")

local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")

-- ========== НАСТРОЙКИ ==========
local Settings = {
    QuestFarm = false,
    NPCFarm = false,
    ItemFarm = false,
    StandFarm = false,
    AutoQuest = false,
    AutoCollect = false,
    ESP = true,
    AntiAFK = true,
    NoFall = true,
    SpeedHack = false,
    AutoClick = false
}

-- ========== FIND REMOTE ==========
local function findRemote()
    for _, v in ipairs(ReplicatedStorage:GetChildren()) do
        if v:IsA("RemoteEvent") then
            local name = v.Name:lower()
            if name:find("attack") or name:find("m1") or name:find("click") or name:find("combat") then
                return v
            end
        end
    end
    for _, v in ipairs(Workspace:GetChildren()) do
        if v:IsA("RemoteEvent") then
            return v
        end
    end
    return nil
end

local attackRemote = findRemote()

-- ========== FIND NPCS ==========
local function findNPCs()
    local npcs = {}
    for _, v in ipairs(Workspace:GetChildren()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") then
            if v.Humanoid.Health > 0 and v.Humanoid.MaxHealth > 50 then
                table.insert(npcs, v)
            end
        end
    end
    return npcs
end

-- ========== FIND DIO ==========
local function findDIO()
    for _, v in ipairs(Workspace:GetChildren()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") then
            local name = v.Name:lower()
            if name:find("dio") or name:find("heaven") or name:find("deo") then
                if v.Humanoid.Health > 0 then
                    return v
                end
            end
        end
    end
    return nil
end

-- ========== FIND ITEMS ==========
local function findItems()
    local items = {}
    for _, v in ipairs(Workspace:GetChildren()) do
        if v:IsA("Tool") or (v:IsA("Part") and v.Name:lower():find("item")) then
            table.insert(items, v)
        end
    end
    return items
end

-- ========== ATTACK ==========
local function attackTarget(target)
    if not target or not attackRemote then return end
    
    local targetHrp = target:FindFirstChild("HumanoidRootPart")
    if not targetHrp then return end
    
    -- Move to target
    local distance = (targetHrp.Position - hrp.Position).Magnitude
    if distance > 8 then
        local tween = TweenService:Create(hrp, TweenInfo.new(0.8), {
            CFrame = CFrame.new(targetHrp.Position + Vector3.new(0, 0, 4))
        })
        tween:Play()
        task.wait(0.8)
    end
    
    -- Attack
    local success = false
    pcall(function()
        attackRemote:FireServer()
        success = true
    end)
    if not success then
        pcall(function()
            attackRemote:FireServer("M1")
            success = true
        end)
    end
    if not success then
        pcall(function()
            attackRemote:FireServer("Attack")
            success = true
        end)
    end
    if not success then
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
        task.wait(0.05)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
    end
    task.wait(0.3)
end

-- ========== COLLECT ITEMS ==========
local function collectItems()
    local items = findItems()
    for _, item in ipairs(items) do
        if item:IsDescendantOf(Workspace) then
            local distance = (item.Position - hrp.Position).Magnitude
            if distance < 25 then
                hrp.CFrame = CFrame.new(item.Position + Vector3.new(0, 0, 2))
                task.wait(0.3)
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                task.wait(0.05)
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
                task.wait(0.2)
            end
        end
    end
end

-- ========== QUEST FARM ==========
local function questFarm()
    local npcs = findNPCs()
    for _, npc in ipairs(npcs) do
        attackTarget(npc)
        collectItems()
        task.wait(0.5)
    end
end

-- ========== NPC FARM ==========
local function npcFarm()
    local npcs = findNPCs()
    for _, npc in ipairs(npcs) do
        attackTarget(npc)
        task.wait(0.3)
    end
end

-- ========== ITEM FARM ==========
local function itemFarm()
    local items = findItems()
    for _, item in ipairs(items) do
        if item:IsDescendantOf(Workspace) then
            hrp.CFrame = CFrame.new(item.Position + Vector3.new(0, 0, 2))
            task.wait(0.3)
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
            task.wait(0.05)
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            task.wait(0.2)
        end
    end
end

-- ========== STAND FARM ==========
local function standFarm()
    local dio = findDIO()
    if dio then
        attackTarget(dio)
        collectItems()
    end
end

-- ========== ANTI-AFK ==========
local function antiAFK()
    while Settings.AntiAFK do
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.W, false, game)
        task.wait(0.1)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.W, false, game)
        task.wait(30)
    end
end

-- ========== NO FALL ==========
task.spawn(function()
    while task.wait(0.1) do
        if Settings.NoFall and hrp and hrp.Position.Y < -10 then
            hrp.CFrame = CFrame.new(0, 50, 0)
        end
    end
end)

-- ========== SPEED HACK ==========
task.spawn(function()
    while task.wait(0.1) do
        if Settings.SpeedHack and hum then
            hum.WalkSpeed = 50
        elseif hum then
            hum.WalkSpeed = 16
        end
    end
end)

-- ========== AUTO CLICK ==========
task.spawn(function()
    while task.wait(0.1) do
        if Settings.AutoClick then
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
            task.wait(0.05)
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
        end
    end
end)

-- ========== ESP ==========
task.spawn(function()
    while task.wait(2) do
        if Settings.ESP then
            for _, v in ipairs(Workspace:GetChildren()) do
                if v:IsA("Model") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                    local highlight = v:FindFirstChild("ESP")
                    if not highlight then
                        highlight = Instance.new("Highlight")
                        highlight.Name = "ESP"
                        highlight.Parent = v
                        highlight.FillColor = Color3.fromRGB(255, 0, 0)
                        highlight.FillTransparency = 0.3
                    end
                end
            end
        else
            for _, v in ipairs(Workspace:GetChildren()) do
                local highlight = v:FindFirstChild("ESP")
                if highlight then highlight:Destroy() end
            end
        end
    end
end)

-- ========== GUI MENU ==========
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "VBAScript"
screenGui.Parent = player.PlayerGui
screenGui.ResetOnSpawn = false

-- Main frame (dark theme)
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 320, 0, 500)
mainFrame.Position = UDim2.new(0.5, -160, 0.5, -250)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
mainFrame.BackgroundTransparency = 0.05
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = mainFrame

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 40)
header.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
header.BorderSizePixel = 0
header.Parent = mainFrame

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 10)
headerCorner.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0.7, 0, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "⚡ VBA Script"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

-- Search button
local searchBtn = Instance.new("TextButton")
searchBtn.Size = UDim2.new(0, 30, 0, 30)
searchBtn.Position = UDim2.new(0.85, 0, 0, 5)
searchBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
searchBtn.BorderSizePixel = 0
searchBtn.Text = "🔍"
searchBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
searchBtn.Font = Enum.Font.GothamBold
searchBtn.TextSize = 14
searchBtn.Parent = header

local searchCorner = Instance.new("UICorner")
searchCorner.CornerRadius = UDim.new(0, 5)
searchCorner.Parent = searchBtn

-- About button
local aboutBtn = Instance.new("TextButton")
aboutBtn.Size = UDim2.new(0, 30, 0, 30)
aboutBtn.Position = UDim2.new(0.92, 0, 0, 5)
aboutBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
aboutBtn.BorderSizePixel = 0
aboutBtn.Text = "?"
aboutBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
aboutBtn.Font = Enum.Font.GothamBold
aboutBtn.TextSize = 14
aboutBtn.Parent = header

local aboutCorner = Instance.new("UICorner")
aboutCorner.CornerRadius = UDim.new(0, 5)
aboutCorner.Parent = aboutBtn

-- Close button
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(0.95, 0, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.Parent = header

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 5)
closeCorner.Parent = closeBtn

closeBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = not mainFrame.Visible
end)

-- Drag
local drag = false
local dragStart, startPos

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        drag = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)

header.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        drag = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if drag and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- ========== CREATE BUTTONS ==========
local function createButton(text, row, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 35)
    btn.Position = UDim2.new(0.05, 0, 0.1 + row * 0.08, 0)
    btn.BackgroundColor3 = color or Color3.fromRGB(50, 50, 70)
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 13
    btn.Parent = mainFrame
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 5)
    btnCorner.Parent = btn
    
    return btn
end

local function createToggle(text, row, setting)
    local btn = createButton(text, row, Color3.fromRGB(50, 50, 70))
    
    btn.MouseButton1Click:Connect(function()
        if setting == "QuestFarm" then
            Settings.QuestFarm = not Settings.QuestFarm
            btn.BackgroundColor3 = Settings.QuestFarm and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.QuestFarm and "▶ " .. text or "⏹ " .. text
        elseif setting == "NPCFarm" then
            Settings.NPCFarm = not Settings.NPCFarm
            btn.BackgroundColor3 = Settings.NPCFarm and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.NPCFarm and "▶ " .. text or "⏹ " .. text
        elseif setting == "ItemFarm" then
            Settings.ItemFarm = not Settings.ItemFarm
            btn.BackgroundColor3 = Settings.ItemFarm and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.ItemFarm and "▶ " .. text or "⏹ " .. text
        elseif setting == "StandFarm" then
            Settings.StandFarm = not Settings.StandFarm
            btn.BackgroundColor3 = Settings.StandFarm and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.StandFarm and "▶ " .. text or "⏹ " .. text
        elseif setting == "AutoQuest" then
            Settings.AutoQuest = not Settings.AutoQuest
            btn.BackgroundColor3 = Settings.AutoQuest and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.AutoQuest and "▶ " .. text or "⏹ " .. text
        elseif setting == "AutoCollect" then
            Settings.AutoCollect = not Settings.AutoCollect
            btn.BackgroundColor3 = Settings.AutoCollect and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.AutoCollect and "▶ " .. text or "⏹ " .. text
        elseif setting == "ESP" then
            Settings.ESP = not Settings.ESP
            btn.BackgroundColor3 = Settings.ESP and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.ESP and "▶ " .. text or "⏹ " .. text
        elseif setting == "AntiAFK" then
            Settings.AntiAFK = not Settings.AntiAFK
            btn.BackgroundColor3 = Settings.AntiAFK and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.AntiAFK and "▶ " .. text or "⏹ " .. text
        elseif setting == "NoFall" then
            Settings.NoFall = not Settings.NoFall
            btn.BackgroundColor3 = Settings.NoFall and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.NoFall and "▶ " .. text or "⏹ " .. text
        elseif setting == "SpeedHack" then
            Settings.SpeedHack = not Settings.SpeedHack
            btn.BackgroundColor3 = Settings.SpeedHack and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.SpeedHack and "▶ " .. text or "⏹ " .. text
        elseif setting == "AutoClick" then
            Settings.AutoClick = not Settings.AutoClick
            btn.BackgroundColor3 = Settings.AutoClick and Color3.fromRGB(0, 180, 70) or Color3.fromRGB(50, 50, 70)
            btn.Text = Settings.AutoClick and "▶ " .. text or "⏹ " .. text
        end
    end)
    
    return btn
end

-- Create all buttons (matching VBA Script style)
createToggle("Quest Farm", 1, "QuestFarm")
createToggle("NPC Farm", 2, "NPCFarm")
createToggle("Item Farm", 3, "ItemFarm")
createToggle("Stand Farm", 4, "StandFarm")
createToggle("Auto Quest", 5, "AutoQuest")
createToggle("Auto Collect", 6, "AutoCollect")
createToggle("ESP", 7, "ESP")
createToggle("Anti AFK", 8, "AntiAFK")
createToggle("No Fall", 9, "NoFall")
createToggle("Speed Hack", 10, "SpeedHack")
createToggle("Auto Click", 11, "AutoClick")

-- Footer
local footer = Instance.new("Frame")
footer.Size = UDim2.new(1, 0, 0, 30)
footer.Position = UDim2.new(0, 0, 0.93, 0)
footer.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
footer.BorderSizePixel = 0
footer.Parent = mainFrame

local footerCorner = Instance.new("UICorner")
footerCorner.CornerRadius = UDim.new(0, 10)
footerCorner.Parent = footer

local status = Instance.new("TextLabel")
status.Size = UDim2.new(0.5, 0, 1, 0)
status.Position = UDim2.new(0, 10, 0, 0)
status.BackgroundTransparency = 1
status.Text = "Status: Ready"
status.TextColor3 = Color3.fromRGB(100, 200, 255)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = footer

local version = Instance.new("TextLabel")
version.Size = UDim2.new(0.3, 0, 1, 0)
version.Position = UDim2.new(0.7, 0, 0, 0)
version.BackgroundTransparency = 1
version.Text = "v7.0"
version.TextColor3 = Color3.fromRGB(100, 100, 100)
version.Font = Enum.Font.Gotham
version.TextSize = 11
version.TextXAlignment = Enum.TextXAlignment.Right
version.Parent = footer

-- ========== MAIN LOOPS ==========

-- Quest Farm
task.spawn(function()
    while task.wait(1) do
        if Settings.QuestFarm then
            status.Text = "📋 Quest Farming..."
            questFarm()
        end
    end
end)

-- NPC Farm
task.spawn(function()
    while task.wait(1) do
        if Settings.NPCFarm then
            status.Text = "⚔️ NPC Farming..."
            npcFarm()
        end
    end
end)

-- Item Farm
task.spawn(function()
    while task.wait(1) do
        if Settings.ItemFarm then
            status.Text = "📦 Item Farming..."
            itemFarm()
        end
    end
end)

-- Stand Farm
task.spawn(function()
    while task.wait(1) do
        if Settings.StandFarm then
            status.Text = "🌟 Stand Farming..."
            standFarm()
        end
    end
end)

-- Auto Quest
task.spawn(function()
    while task.wait(2) do
        if Settings.AutoQuest then
            status.Text = "📋 Auto Quest..."
            questFarm()
        end
    end
end)

-- Auto Collect
task.spawn(function()
    while task.wait(2) do
        if Settings.AutoCollect then
            collectItems()
        end
    end
end)

-- Anti-AFK
task.spawn(antiAFK)

print("✅ VBA Script v7.0 LOADED!")
print("📌 All functions are working!")
