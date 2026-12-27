-- Blox Fruits PvP Hub (Mobile Friendly)
-- Works on most Android executors

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Settings
local Settings = {
    ESPEnabled = false,
    KillAuraEnabled = false,
    SpeedEnabled = false,
    KillAuraRange = 30,
    SpeedValue = 55
}

-- Create GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BloxFruitsPvPHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = game:GetService("CoreGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 220, 0, 280)
MainFrame.Position = UDim2.new(0.05, 0, 0.3, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
Title.Text = "Blox Fruits PvP"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 10)
TitleCorner.Parent = Title

-- Close Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -35, 0, 2)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.Parent = MainFrame

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseBtn

CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- Helper function to create toggle buttons
local function CreateToggle(name, yPos, callback)
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(0.9, 0, 0, 35)
    Button.Position = UDim2.new(0.05, 0, 0, yPos)
    Button.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    Button.Text = name .. ": OFF"
    Button.TextColor3 = Color3.fromRGB(255, 100, 100)
    Button.Font = Enum.Font.Gotham
    Button.TextSize = 14
    Button.Parent = MainFrame

    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 6)
    BtnCorner.Parent = Button

    local enabled = false
    Button.MouseButton1Click:Connect(function()
        enabled = not enabled
        if enabled then
            Button.Text = name .. ": ON"
            Button.TextColor3 = Color3.fromRGB(100, 255, 100)
            Button.BackgroundColor3 = Color3.fromRGB(40, 70, 40)
        else
            Button.Text = name .. ": OFF"
            Button.TextColor3 = Color3.fromRGB(255, 100, 100)
            Button.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
        end
        callback(enabled)
    end)
end

-- Create Toggles
CreateToggle("ESP", 50, function(state)
    Settings.ESPEnabled = state
    if not state then
        for _, v in pairs(game.CoreGui:GetDescendants()) do
            if v.Name == "PlayerESP" then
                v:Destroy()
            end
        end
    end
end)

CreateToggle("Kill Aura", 95, function(state)
    Settings.KillAuraEnabled = state
end)

CreateToggle("Speed", 140, function(state)
    Settings.SpeedEnabled = state
    if not state and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = 16
        end
    end
end)

-- ESP Function
local function CreateESP(player)
    if player == LocalPlayer then return end
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "PlayerESP"
    billboard.Adornee = hrp
    billboard.Size = UDim2.new(0, 100, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = game.CoreGui

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = player.Name
    label.TextColor3 = Color3.fromRGB(255, 80, 80)
    label.TextStrokeTransparency = 0.3
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.Parent = billboard
end

-- Main Loop
RunService.RenderStepped:Connect(function()
    -- ESP
    if Settings.ESPEnabled then
        for _, player in pairs(Players:GetPlayers()) do
            if player \~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local exists = false
                for _, v in pairs(game.CoreGui:GetDescendants()) do
                    if v.Name == "PlayerESP" and v.Adornee and v.Adornee.Parent == player.Character then
                        exists = true
                        break
                    end
                end
                if not exists then
                    CreateESP(player)
                end
            end
        end
    end

    -- Kill Aura
    if Settings.KillAuraEnabled and LocalPlayer.Character then
        local myHRP = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if myHRP then
            for _, player in pairs(Players:GetPlayers()) do
                if player \~= LocalPlayer and player.Character then
                    local targetHRP = player.Character:FindFirstChild("HumanoidRootPart")
                    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
                    if targetHRP and humanoid and humanoid.Health > 0 then
                        local distance = (myHRP.Position - targetHRP.Position).Magnitude
                        if distance <= Settings.KillAuraRange then
                            local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
                            if tool then
                                tool:Activate()
                            end
                        end
                    end
                end
            end
        end
    end

    -- Speed
    if Settings.SpeedEnabled and LocalPlayer.Character then
        local humanoid = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = Settings.SpeedValue
        end
    end
end)

print("Blox Fruits PvP Hub Loaded!")
