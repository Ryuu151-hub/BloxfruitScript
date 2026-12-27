-- 1dleryu PvP v2 — Blox Fruits
-- Executor: any with CoreGui access (syn, KRNL, gethui-capable)
-- UI: draggable icon + panel, close button, live toggles

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local CoreGui           = game:GetService("CoreGui")

local LP = Players.LocalPlayer

local cfg = {
    esp          = true,
    aimbot       = true,
    autoSwing    = false,
    teamCheck    = true,
    fov          = 200,
    aimSmooth    = 0.35,
    iconSize     = 44,
}

local flags = {
    esp        = cfg.esp,
    aimbot     = cfg.aimbot,
    autoSwing  = cfg.autoSwing,
    teamCheck  = cfg.teamCheck,
}

local panelOpen = true

-- ============================================================
-- Parent helper — CoreGui if we have it, PlayerGui fallback
-- ============================================================
local function uiParent()
    local ok, gui = pcall(function()
        local g = Instance.new("ScreenGui")
        g.Name = "1dleryu_PvP"
        g.ResetOnSpawn = false
        g.IgnoreGuiInset = true
        g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        g.Parent = CoreGui
        return g
    end)
    if ok and gui then return gui end
    local g = Instance.new("ScreenGui")
    g.Name = "1dleryu_PvP"
    g.ResetOnSpawn = false
    g.IgnoreGuiInset = true
    g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    g.Parent = LP:WaitForChild("PlayerGui")
    return g
end

local gui = uiParent()

-- ============================================================
-- ESP
-- ============================================================
local espFolder = Instance.new("Folder")
espFolder.Name = "ESP_1dleryu"
espFolder.Parent = gui

local espEntries = {}

local function buildESP(plr)
    if plr == LP then return end

    local box = Instance.new("BillboardGui")
    box.Name = plr.Name
    box.Size = UDim2.new(0, 72, 0, 72)
    box.AlwaysOnTop = true
    box.Enabled = flags.esp
    box.Parent = espFolder

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255, 70, 70)
    label.TextStrokeTransparency = 0
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Text = plr.Name
    label.Parent = box

    local function bind(ch)
        if not ch then return end
        task.wait(0.15)
        local hrp = ch:FindFirstChild("HumanoidRootPart")
        if hrp then box.Adornee = hrp end
    end

    if plr.Character then bind(plr.Character) end
    plr.CharacterAdded:Connect(bind)

    espEntries[plr] = box
end

for _, plr in ipairs(Players:GetPlayers()) do
    buildESP(plr)
end
Players.PlayerAdded:Connect(buildESP)
Players.PlayerRemoving:Connect(function(plr)
    local box = espEntries[plr]
    if box then box:Destroy() end
    espEntries[plr] = nil
end)

local function setESPEnabled(state)
    for _, box in pairs(espEntries) do
        if box and box.Parent then box.Enabled = state end
    end
end

-- ============================================================
-- Aimbot
-- ============================================================
local cam = workspace.CurrentCamera

local function closestTarget()
    local best, bestD = nil, math.huge
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LP then continue end
        if flags.teamCheck and plr.Team == LP.Team and plr.Team ~= nil then continue end

        local ch = plr.Character
        if not ch then continue end

        local hum = ch:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then continue end

        local hrp = ch:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end

        local part = ch:FindFirstChild("Head") or hrp
        local screenPos, depth = cam:WorldToViewportPoint(part.Position)
        if depth <= 0 then continue end

        local d = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
        if d > cfg.fov then continue end

        if d < bestD then
            bestD = d
            best = part
        end
    end

    return best
end

RunService.RenderStepped:Connect(function()
    if not flags.aimbot then return end
    local target = closestTarget()
    if not target then return end
    local look = CFrame.new(cam.CFrame.Position, target.Position)
    cam.CFrame = cam.CFrame:Lerp(look, cfg.aimSmooth)
end)

-- ============================================================
-- Auto Swing
-- ============================================================
task.spawn(function()
    while true do
        task.wait(0.18)
        if not flags.autoSwing then continue end
        local ch = LP.Character
        if not ch then continue end
        local target = closestTarget()
        if not target then continue end

        for _, t in ipairs(ch:GetChildren()) do
            if t:IsA("Tool") then
                pcall(function() t:Activate() end)
                break
            end
        end
    end
end)

-- ============================================================
-- UI — draggable icon + panel
-- ============================================================
local icon = Instance.new("ImageButton")
icon.Name = "Icon"
icon.Size = UDim2.new(0, cfg.iconSize, 0, cfg.iconSize)
icon.Position = UDim2.new(0, 24, 0, 24)
icon.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
icon.BorderSizePixel = 0
icon.Image = "rbxassetid://44833178"
icon.ImageColor3 = Color3.fromRGB(255, 90, 90)
icon.AutoButtonColor = false
icon.Parent = gui
Instance.new("UICorner", icon).CornerRadius = UDim.new(0, 10)

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.new(0, 240, 0, 220)
panel.Position = UDim2.new(0, 24, 0, 24)
panel.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
panel.BorderSizePixel = 0
panel.Visible = panelOpen
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 32)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "1dleryu PvP"
title.TextColor3 = Color3.fromRGB(255, 90, 90)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.Parent = panel

local closeBtn = Instance.new("ImageButton")
closeBtn.Size = UDim2.new(0, 22, 0, 22)
closeBtn.Position = UDim2.new(1, -30, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 30)
closeBtn.BorderSizePixel = 0
closeBtn.Image = ""
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 90, 90)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.AutoButtonColor = false
closeBtn.Parent = panel
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

local y = 36
local function addToggle(label, key)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -16, 0, 32)
    btn.Position = UDim2.new(0, 8, 0, y)
    y = y + 36
    btn.BackgroundColor3 = Color3.fromRGB(38, 38, 48)
    btn.BorderSizePixel = 0
    btn.TextColor3 = Color3.fromRGB(230, 230, 230)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.Text = label .. ": " .. tostring(flags[key])
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.AutoButtonColor = false
    btn.Parent = panel
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    btn.MouseButton1Click:Connect(function()
        flags[key] = not flags[key]
        btn.Text = label .. ": " .. tostring(flags[key])
        if key == "esp" then setESPEnabled(flags.esp) end
    end)
end

addToggle("ESP", "esp")
addToggle("Aimbot", "aimbot")
addToggle("Auto Swing", "autoSwing")
addToggle("Team Check", "teamCheck")

-- ---- Drag — panel ----
local dragging, dragStart, startPos

panel.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = panel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                    startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- ---- Drag — icon ----
local iconDragging, iconStart, iconStartPos

icon.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        iconDragging = true
        iconStart = input.Position
        iconStartPos = icon.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                iconDragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not iconDragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - iconStart
        icon.Position = UDim2.new(iconStartPos.X.Scale, iconStartPos.X.Offset + delta.X,
                                   iconStartPos.Y.Scale, iconStartPos.Y.Offset + delta.Y)
    end
end)

-- ---- Icon click — toggles panel ----
icon.MouseButton1Click:Connect(function()
    panelOpen = not panelOpen
    panel.Visible = panelOpen
end)

-- ---- Close button ----
closeBtn.MouseButton1Click:Connect(function()
    panelOpen = false
    panel.Visible = false
end)

print("[1dleryu PvP] loaded — icon top-left, drag it, click to toggle panel")
