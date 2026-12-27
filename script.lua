-- 1dleryu PvP Script

-- Configuration
local config = {
    esp = true,
    aimbot = true,
    autoSwing = true,
    teamCheck = true,
    iconSize = 40,
}

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- LocalPlayer
local LP = Players.LocalPlayer
local char = LP.Character
local hrp = char:WaitForChild("HumanoidRootPart")

-- ESP
local espFolder = Instance.new("Folder")
espFolder.Name = "ESP"
espFolder.Parent = game.CoreGui

local function makeESP(plr)
    local box = Instance.new("BillboardGui")
    box.Name = plr.Name
    box.Size = UDim2.new(0, config.iconSize, 0, config.iconSize)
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
        box.Adornee = ch:FindFirstChild("HumanoidRootPart")
    end)
    if plr.Character then
        box.Adornee = plr.Character:FindFirstChild("HumanoidRootPart")
    end
end

for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= LP then makeESP(plr) end
end
Players.PlayerAdded:Connect(function(plr)
    if plr ~= LP then makeESP(plr) end
end)

-- Aimbot
local cam = game.Workspace.CurrentCamera

local function worldToScreen(pos)
    local v = cam:WorldToViewportPoint(pos)
    return Vector2.new(v.X, v.Y), v.Z
end

local function closestTarget()
    local best, bestD = nil, math.huge
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LP then continue end
        if config.teamCheck and plr.Team == LP.Team then continue end
        local ch = plr.Character
        if not ch then continue end
        local hrp = ch:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end
        local part = ch:FindFirstChild("Head") or hrp
        local sp, depth = worldToScreen(part.Position)
        if depth <= 0 then continue end
        local d = (sp - center).Magnitude
        if d < bestD then
            bestD, best = d, part
        end
    end
    return best
end

RunService.RenderStepped:Connect(function()
    if not config.aimbot then return end
    local target = closestTarget()
    if not target then return end
    local look = CFrame.new(cam.CFrame.Position, target.Position)
    cam.CFrame = look
end)

-- Auto Swing
local function applyAutoSwing(tool)
    if not tool:IsA("Tool") then return end
    local hook
    hook = tool.Activated:Connect(function()
        local target = closestTarget()
        if target then
            pcall(function() tool:Activate() end)
        end
    end)
    tool.Destroying:Connect(function()
        if hook then hook:Disconnect() end
    end)
end

local function watchTools()
    char = LP.Character
    if not char then return end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") then applyAutoSwing(t) end
    end
    char.ChildAdded:Connect(function(t)
        if t:IsA("Tool") then applyAutoSwing(t) end
    end)
end

if LP.Character then watchTools() end
LP.CharacterAdded:Connect(function(ch)
    task.wait(0.5)
    watchTools()
end)

-- UI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "1dleryuPvP"
screenGui.ResetOnSpawn = false
screenGui.Parent = game.CoreGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 300, 0, 200)
frame.Position = UDim2.new(0, 20, 0, 20)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BorderSizePixel = 0
frame.Parent = screenGui

local icon = Instance.new("ImageLabel")
icon.Size = UDim2.new(0, config.iconSize, 0, config.iconSize)
icon.Image = "rbxassetid://44833178" -- Lucid icon
icon.BackgroundTransparency = 1
icon.Parent = frame

local closeButton = Instance.new("ImageButton")
closeButton.Size = UDim2.new(0, 20, 0, 20)
closeButton.Position = UDim2.new(1, -20, 0, 0)
closeButton.Image = "rbxassetid://39263064" -- Close icon
closeButton.BackgroundTransparency = 1
closeButton.Parent = frame

local drag = false
local offset = Vector2.new()

UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        if frame:IsAncestorOf(input.Parent) then
            drag = true
            offset = input.Position - frame.Position
        end
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        if drag then
            frame.Position = UDim2.new(0, input.Position.X - offset.X, 0, input.Position.Y - offset.Y)
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        drag = false
    end
end)

closeButton.MouseButton1Click:Connect(function()
    frame.Visible = false
end)

icon.MouseButton1Click:Connect(function()
    frame.Visible = not frame.Visible
end)

local toggleButtons = {}
for i, feature in ipairs({"ESP", "Aimbot", "Auto Swing", "Team Check"}) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 30)
    button.Position = UDim2.new(0, 0, 0, (i - 1) * 30 + 50)
    button.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    button.BorderSizePixel = 0
    button.TextColor3 = Color3.fromRGB(230, 230, 230)
    button.Font = Enum.Font.Gotham
    button.TextSize = 13
    button.Text = feature .. ": " .. tostring(config[feature:lower()])
    button.Parent = frame
    table.insert(toggleButtons, button)

    button.MouseButton1Click:Connect(function()
        config[feature:lower()] = not config[feature:lower()]
        button.Text = feature .. ": " .. tostring(config[feature:lower()])
    end)
end

print("[1dleryu PvP] loaded")
