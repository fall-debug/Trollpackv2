-- TROLLPACK + PROTECT HUB v2.0 | By fall-debug
-- Repo: fall-debug/Trollpack/main/Trollpack.lua

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer

-- Bersihin UI lama kalau di-execute ulang
if CoreGui:FindFirstChild("TrollpackProtectUI") then
    CoreGui.TrollpackProtectUI:Destroy()
end

-- State & Connections
local SelectedTarget = nil
local ActiveMode = nil
local ProtectEnabled = true
local TrollConnections = {}
local ProtectConnections = {}

local function Notify(title, text)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = title,
            Text = text,
            Duration = 3
        })
    end)
end

-- Cari Player (Username / DisplayName)
local function FindPlayer(str)
    if not str or str == "" then return nil end
    str = str:lower()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            if plr.Name:lower():sub(1, #str) == str or plr.DisplayName:lower():sub(1, #str) == str then
                return plr
            end
        end
    end
    return nil
end

-- Hentikan Semua Mode Troll
local function StopAllTrolls()
    ActiveMode = nil
    for k, conn in pairs(TrollConnections) do
        if conn then conn:Disconnect() end
        TrollConnections[k] = nil
    end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if root then
        for _, v in ipairs(root:GetChildren()) do
            if v:IsA("BodyAngularVelocity") or v:IsA("BodyVelocity") or v:IsA("BodyPosition") then
                v:Destroy()
            end
        end
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end
    if hum then
        hum.Sit = false
        hum.PlatformStand = false
    end
end

-- Sistem Passive Protect (Anti-Fling + Anti-Void)
local function EnablePassiveProtect()
    for k, conn in pairs(ProtectConnections) do
        if conn then conn:Disconnect() end
        ProtectConnections[k] = nil
    end

    -- 1. Anti-Fling (Matikan collision player lain saat kita sedang tidak nge-fling)
    ProtectConnections["AntiFling"] = RunService.Stepped:Connect(function()
        if not ProtectEnabled or ActiveMode == "Fling" then return end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                for _, part in ipairs(plr.Character:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end
    end)

    -- 2. Anti-Void & Anti-Velocity Spike
    ProtectConnections["AntiVoid"] = RunService.Heartbeat:Connect(function()
        if not ProtectEnabled then return end
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            if root.Position.Y < -120 then
                root.AssemblyLinearVelocity = Vector3.zero
                root.CFrame = CFrame.new(0, 50, 0)
                Notify("PROTECT", "Anti-Void aktif! Dibalikin ke atas.")
            end
            if ActiveMode == nil and root.AssemblyLinearVelocity.Magnitude > 160 then
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
            end
        end
    end)
end

-- Full Reset ke Mode Protect Aman
local function TriggerProtectReset()
    StopAllTrolls()
    ProtectEnabled = true
    EnablePassiveProtect()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root then
        root.CFrame = root.CFrame + Vector3.new(0, 4, 0)
    end
    Notify("TROLL + PROTECT", "Protect Mode ON! Semua troll di-reset aman.")
end

-- Dukungan Chat Command /protect tetap aktif
LocalPlayer.Chatted:Connect(function(msg)
    if msg:lower() == "/protect" then
        TriggerProtectReset()
    end
end)

-- ==================== GUI SETUP ====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TrollpackProtectUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = CoreGui

-- Tombol Floating Toggle (TP)
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 46, 0, 46)
ToggleBtn.Position = UDim2.new(0, 14, 0.25, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(14, 18, 14)
ToggleBtn.Text = "TP"
ToggleBtn.TextColor3 = Color3.fromRGB(57, 255, 20)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 15
ToggleBtn.Active = true
ToggleBtn.Draggable = true
ToggleBtn.Parent = ScreenGui

local TCorner = Instance.new("UICorner")
TCorner.CornerRadius = UDim.new(1, 0)
TCorner.Parent = ToggleBtn

local TStroke = Instance.new("UIStroke")
TStroke.Color = Color3.fromRGB(57, 255, 20)
TStroke.Thickness = 2
TStroke.Parent = ToggleBtn

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 275, 0, 345)
MainFrame.Position = UDim2.new(0.5, -137, 0.5, -172)
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 15, 12)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MCorner = Instance.new("UICorner")
MCorner.CornerRadius = UDim.new(0, 10)
MCorner.Parent = MainFrame

local MStroke = Instance.new("UIStroke")
MStroke.Color = Color3.fromRGB(57, 255, 20)
MStroke.Thickness = 1.5
MStroke.Parent = MainFrame

ToggleBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

-- Header
local Header = Instance.new("TextLabel")
Header.Size = UDim2.new(1, 0, 0, 34)
Header.BackgroundColor3 = Color3.fromRGB(18, 24, 18)
Header.Text = "  TROLL + PROTECT // fall-debug"
Header.TextColor3 = Color3.fromRGB(57, 255, 20)
Header.Font = Enum.Font.GothamBold
Header.TextSize = 13
Header.TextXAlignment = Enum.TextXAlignment.Left
Header.Parent = MainFrame

local HCorner = Instance.new("UICorner")
HCorner.CornerRadius = UDim.new(0, 10)
HCorner.Parent = Header

-- Input Target
local TargetBox = Instance.new("TextBox")
TargetBox.Size = UDim2.new(1, -20, 0, 32)
TargetBox.Position = UDim2.new(0, 10, 0, 42)
TargetBox.BackgroundColor3 = Color3.fromRGB(22, 28, 22)
TargetBox.PlaceholderText = "Ketik nama target..."
TargetBox.Text = ""
TargetBox.TextColor3 = Color3.fromRGB(255, 255, 255)
TargetBox.PlaceholderColor3 = Color3.fromRGB(130, 155, 130)
TargetBox.Font = Enum.Font.Gotham
TargetBox.TextSize = 13
TargetBox.ClearTextOnFocus = false
TargetBox.Parent = MainFrame

local BCorner = Instance.new("UICorner")
BCorner.CornerRadius = UDim.new(0, 6)
BCorner.Parent = TargetBox

-- Status Label
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -20, 0, 18)
StatusLabel.Position = UDim2.new(0, 10, 0, 78)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Target: Belum dipilih | Protect: ON"
StatusLabel.TextColor3 = Color3.fromRGB(170, 255, 170)
StatusLabel.Font = Enum.Font.GothamSemibold
StatusLabel.TextSize = 11
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = MainFrame

TargetBox:GetPropertyChangedSignal("Text"):Connect(function()
    local plr = FindPlayer(TargetBox.Text)
    SelectedTarget = plr
    if plr then
        StatusLabel.Text = "Target: " .. plr.DisplayName .. " (@" .. plr.Name .. ")"
        StatusLabel.TextColor3 = Color3.fromRGB(57, 255, 20)
    else
        StatusLabel.Text = "Target: Tidak ditemukan"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 95, 95)
    end
end)

-- Scrolling Container
local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -20, 1, -108)
Scroll.Position = UDim2.new(0, 10, 0, 100)
Scroll.BackgroundTransparency = 1
Scroll.ScrollBarThickness = 3
Scroll.CanvasSize = UDim2.new(0, 0, 0, 315)
Scroll.Parent = MainFrame

local ListLayout = Instance.new("UIListLayout")
ListLayout.Padding = UDim.new(0, 6)
ListLayout.Parent = Scroll

local AllToggleButtons = {}

local function ResetButtonLabels()
    for btn, defaultText in pairs(AllToggleButtons) do
        btn.Text = defaultText
        btn.BackgroundColor3 = Color3.fromRGB(20, 26, 20)
    end
end

local function AddButton(text, isToggle, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -6, 0, 33)
    btn.BackgroundColor3 = Color3.fromRGB(20, 26, 20)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(235, 255, 235)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = Scroll

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn

    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(45, 135, 45)
    s.Thickness = 1
    s.Parent = btn

    if isToggle then
        AllToggleButtons[btn] = text
    end

    btn.MouseButton1Click:Connect(function()
        callback(btn)
    end)
    return btn
end

-- 1. PROTECT MODE BUTTON (Tombol Utama Reset Aman)
local ProtectBtn = AddButton("PROTECT MODE: ON (Klik Reset Aman)", false, function(btn)
    ResetButtonLabels()
    TriggerProtectReset()
    btn.Text = "PROTECT MODE: ON (Aman)"
end)
ProtectBtn.BackgroundColor3 = Color3.fromRGB(18, 65, 28)

-- 2. Teleport ke Target
AddButton("Teleport ke Target", false, function()
    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local tRoot = SelectedTarget and SelectedTarget.Character and SelectedTarget.Character:FindFirstChild("HumanoidRootPart")
    if myRoot and tRoot then
        myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3)
    end
end)

-- 3. Headsit Target
AddButton("Headsit Target", true, function(btn)
    if ActiveMode == "Headsit" then
        StopAllTrolls()
        ResetButtonLabels()
        return
    end
    if not SelectedTarget then return end
    StopAllTrolls()
    ResetButtonLabels()
    ActiveMode = "Headsit"
    btn.Text = "Headsit: AKTIF [Stop]"
    btn.BackgroundColor3 = Color3.fromRGB(30, 80, 30)

    TrollConnections["Headsit"] = RunService.Heartbeat:Connect(function()
        local myChar = LocalPlayer.Character
        local tChar = SelectedTarget and SelectedTarget.Character
        if myChar and tChar and myChar:FindFirstChild("HumanoidRootPart") and tChar:FindFirstChild("Head") then
            local hum = myChar:FindFirstChildOfClass("Humanoid")
            if hum then hum.Sit = true end
            myChar.HumanoidRootPart.CFrame = tChar.Head.CFrame * CFrame.new(0, 1.6, 0.4)
            myChar.HumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
        else
            StopAllTrolls()
            ResetButtonLabels()
        end
    end)
end)

-- 4. Orbit Target
AddButton("Orbit Target", true, function(btn)
    if ActiveMode == "Orbit" then
        StopAllTrolls()
        ResetButtonLabels()
        return
    end
    if not SelectedTarget then return end
    StopAllTrolls()
    ResetButtonLabels()
    ActiveMode = "Orbit"
    btn.Text = "Orbit: AKTIF [Stop]"
    btn.BackgroundColor3 = Color3.fromRGB(30, 80, 30)
    local angle = 0

    TrollConnections["Orbit"] = RunService.Heartbeat:Connect(function(dt)
        local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local tRoot = SelectedTarget and SelectedTarget.Character and SelectedTarget.Character:FindFirstChild("HumanoidRootPart")
        if myRoot and tRoot then
            angle = angle + (dt * 11)
            local offset = Vector3.new(math.cos(angle) * 5, 0, math.sin(angle) * 5)
            myRoot.CFrame = CFrame.new(tRoot.Position + offset, tRoot.Position)
            myRoot.AssemblyLinearVelocity = Vector3.zero
        else
            StopAllTrolls()
            ResetButtonLabels()
        end
    end)
end)

-- 5. Attach / Nempel Punggung Target
AddButton("Attach Nempel Target", true, function(btn)
    if ActiveMode == "Attach" then
        StopAllTrolls()
        ResetButtonLabels()
        return
    end
    if not SelectedTarget then return end
    StopAllTrolls()
    ResetButtonLabels()
    ActiveMode = "Attach"
    btn.Text = "Attach: AKTIF [Stop]"
    btn.BackgroundColor3 = Color3.fromRGB(30, 80, 30)

    TrollConnections["Attach"] = RunService.Heartbeat:Connect(function()
        local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local tRoot = SelectedTarget and SelectedTarget.Character and SelectedTarget.Character:FindFirstChild("HumanoidRootPart")
        if myRoot and tRoot then
            myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 1.3)
            myRoot.AssemblyLinearVelocity = Vector3.zero
        else
            StopAllTrolls()
            ResetButtonLabels()
        end
    end)
end)

-- 6. Spin Fling Target
AddButton("Spin Fling Target", true, function(btn)
    if ActiveMode == "Fling" then
        StopAllTrolls()
        ResetButtonLabels()
        return
    end
    if not SelectedTarget then return end
    StopAllTrolls()
    ResetButtonLabels()
    ActiveMode = "Fling"
    btn.Text = "Spin Fling: AKTIF [Stop]"
    btn.BackgroundColor3 = Color3.fromRGB(90, 35, 35)

    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if myRoot then
        local bav = Instance.new("BodyAngularVelocity")
        bav.AngularVelocity = Vector3.new(0, 99999, 0)
        bav.MaxTorque = Vector3.new(0, math.huge, 0)
        bav.P = math.huge
        bav.Parent = myRoot
    end

    TrollConnections["Fling"] = RunService.Heartbeat:Connect(function()
        local myChar = LocalPlayer.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        local tRoot = SelectedTarget and SelectedTarget.Character and SelectedTarget.Character:FindFirstChild("HumanoidRootPart")
        if myRoot and tRoot then
            for _, part in ipairs(myChar:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
            myRoot.CFrame = tRoot.CFrame
        else
            StopAllTrolls()
            ResetButtonLabels()
        end
    end)
end)

-- 7. Crazy Spin Sendiri
AddButton("Crazy Spin Sendiri", true, function(btn)
    if ActiveMode == "Spin" then
        StopAllTrolls()
        ResetButtonLabels()
        return
    end
    StopAllTrolls()
    ResetButtonLabels()
    ActiveMode = "Spin"
    btn.Text = "Crazy Spin: AKTIF [Stop]"
    btn.BackgroundColor3 = Color3.fromRGB(30, 80, 30)

    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if myRoot then
        local bav = Instance.new("BodyAngularVelocity")
        bav.AngularVelocity = Vector3.new(0, 150, 0)
        bav.MaxTorque = Vector3.new(0, math.huge, 0)
        bav.Parent = myRoot
    end
end)

-- Jalankan Auto-Protect saat pertama kali load
EnablePassiveProtect()
Notify("TROLL + PROTECT UI", "Ready! Klik tombol TP atau ketik /protect buat reset.")
