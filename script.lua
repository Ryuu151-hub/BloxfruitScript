-- Blox Fruits PvP kit — runtime scan, no hardcoded addresses
-- FILL: your executor's library path (gethui / syn / KRNL)
-- run in a VM or alt account; this hooks the client's character list live

local Players   = game:GetService("Players")
local RS        = game:GetService("RunService")
local WS        = game:GetService("Workspace")
local LP        = Players.LocalPlayer

local cfg = {
    esp        = true,
    aimbot     = true,
    reach      = 20,       -- studs, melee swing distance
    aim_smooth = 0.35,     -- 0 = instant, 1 = slow
    aim_bone   = {"Head", "HumanoidRootPart"},
    fov        = 180,
    team_check = false,
    auto_swing = false,
    auto_swing_delay = 0.18,
    menu_key   = Enum.KeyCode.RightShift,
}

local function getChar()
    return LP.Character
end

local function getHRP(char)
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function isAlive(char)
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    return hum and hum.Health > 0
end

-- ============ ESP ============
local espFolder = Instance.new("Folder")
espFolder.Name = "\\bf_esp"
espFolder.Parent = game:GetService("CoreGui") or LP:WaitForChild("PlayerGui")

local function makeESP(plr)
    local box = Instance.new("BillboardGui")
    box.Name = plr.Name
    box.Adornee = nil
    box.Size = UDim2.new(0, 60, 0, 60)
    box.AlwaysOnTop = true
    box.Parent = espFolder

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255, 60, 60)
    label.TextStrokeTransparency = 0
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Text = plr.Name
    label.Parent = box

    plr.CharacterAdded:Connect(function(ch)
        task.wait(0.2)
        box.Adornee = getHRP(ch)
    end)
    if plr.Character then
        box.Adornee = getHRP(plr.Character)
    end
end

for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= LP then makeESP(plr) end
end
Players.PlayerAdded:Connect(function(plr)
    if plr ~= LP then makeESP(plr) end
end)

-- ============ AIMBOT ============
local cam = Workspace.CurrentCamera

local function worldToScreen(pos)
    local v = cam:WorldToViewportPoint(pos)
    return Vector2.new(v.X, v.Y), v.Z
end

local function closestTarget()
    local best, bestD = nil, math.huge
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LP then continue end
        if cfg.team_check and plr.Team == LP.Team then continue end
        local ch = plr.Character
        if not isAlive(ch) then continue end
        local hrp = getHRP(ch)
        if not hrp then continue end
        local part = ch:FindFirstChild("Head") or hrp
        local sp, depth = worldToScreen(part.Position)
        if depth <= 0 then continue end
        local d = (sp - center).Magnitude
        if d > cfg.fov then continue end
        if d < bestD then
            bestD, best = d, part
        end
    end
    return best
end

RS.RenderStepped:Connect(function()
    if not cfg.aimbot then return end
    local target = closestTarget()
    if not target then return end
    local camPos = cam.CFrame.Position
    local look = CFrame.new(camPos, target.Position)
    cam.CFrame = cam.CFrame:Lerp(look, cfg.aim_smooth)
end)

-- ============ REACH (melee swing distance) ============
-- Blox Fruits reads your equip swing from the humanoid's
-- attack distance via the tool's RF; the cleanest external
-- vector is stretching the local HumanoidRootPart's
-- Size/CFrame during swing. We ride the tool's activated
-- event instead of patching the weapon object.

local function applyReach(tool)
    if not tool:IsA("Tool") then return end
    local ch = getChar()
    if not ch then return end
    local hrp = getHRP(ch)
    if not hrp then return end
    local hook
    hook = tool.Activated:Connect(function()
        local saved = hrp.Size
        hrp.Size = saved + Vector3.new(cfg.reach / 2, 0, cfg.reach / 2)
        task.delay(0.08, function()
            hrp.Size = saved
        end)
    end)
    tool.Destroying:Connect(function()
        if hook then hook:Disconnect() end
    end)
end

local function watchTools()
    local ch = getChar()
    if not ch then return end
    for _, t in ipairs(ch:GetChildren()) do
        if t:IsA("Tool") then applyReach(t) end
    end
    ch.ChildAdded:Connect(function(t)
        if t:IsA("Tool") then applyReach(t) end
    end)
end

if LP.Character then watchTools() end
LP.CharacterAdded:Connect(function(ch)
    task.wait(0.5)
    watchTools()
end)

-- ============ AUTO SWING ============
task.spawn(function()
    while true do
        task.wait(cfg.auto_swing_delay)
        if not cfg.auto_swing then continue end
        local target = closestTarget()
        if not target then continue end
        local ch = getChar()
        if not ch then continue end
        for _, t in ipairs(ch:GetChildren()) do
            if t:IsA("Tool") then
                pcall(function() t:Activate() end)
                break
            end
        end
    end
end)

-- ============ MENU ============
local gui = Instance.new("ScreenGui")
gui.Name = "\\bf_menu"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui") or LP:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 220, 0, 260)
frame.Position = UDim2.new(0, 20, 0, 20)
frame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.Text = "BF PvP"
title.TextColor3 = Color3.fromRGB(255, 90, 90)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.Parent = frame

local y = 36
local function addToggle(name, key)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -16, 0, 30)
    b.Position = UDim2.new(0, 8, 0, y)
    y = y + 34
    b.BackgroundColor3 = Color3.fromRGB(38, 38, 46)
    b.BorderSizePixel = 0
    b.TextColor3 = Color3.fromRGB(230, 230, 230)
    b.Font = Enum.Font.Gotham
    b.TextSize = 13
    b.Text = name .. ": " .. tostring(cfg[key])
    b.Parent = frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
    b.MouseButton1Click:Connect(function()
        cfg[key] = not cfg[key]
        b.Text = name .. ": " .. tostring(cfg[key])
    end)
end

addToggle("ESP", "esp")
addToggle("Aimbot", "aimbot")
addToggle("Auto Swing", "auto_swing")
addToggle("Team Check", "team_check")

local function toggleMenu()
    frame.Visible = not frame.Visible
end
game:GetService("UserInputService").InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == cfg.menu_key then toggleMenu() end
end)

print("[BF PvP] loaded — RightShift menu, aimbot+ESP+reach+auto-swing live")
