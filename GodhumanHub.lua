-- ╔══════════════════════════════════════════════════════════════════════════════╗
-- ║                        GODHUMAN HUB v2.0 — FULL UD                         ║
-- ║               Blox Fruits Update 31 · North Dragon · Anti-Detection         ║
-- ║     Namecall Hook · Anti-Kick · Property Spoof · Humanized Movement         ║
-- ╚══════════════════════════════════════════════════════════════════════════════╝

--// Services
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local VIM = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

--// Nuke old
if game.CoreGui:FindFirstChild("GodhumanHub") then
    game.CoreGui:FindFirstChild("GodhumanHub"):Destroy()
end
pcall(function()
    if gethui and gethui():FindFirstChild("GodhumanHub") then
        gethui():FindFirstChild("GodhumanHub"):Destroy()
    end
end)

-- ╔══════════════════════════════════════════════════════════════════════════════╗
-- ║                      ANTI-DETECTION LAYER                                   ║
-- ╚══════════════════════════════════════════════════════════════════════════════╝

-- ═══════════════════════════════════════
-- 1. NAMECALL HOOK
-- ═══════════════════════════════════════
local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall
local oldIndex = mt.__index
local oldNewIndex = mt.__newindex

setreadonly(mt, false)

local blockedRemotes = {
    "anti", "anticheat", "detect", "kick", "ban", "check",
    "verify", "security", "exploit", "cheat", "validation",
    "integrity", "monitor", "report", "flag", "log",
    "analytics", "telemetry",
}

local function isBlockedRemote(name)
    local lower = name:lower()
    for _, b in blockedRemotes do
        if lower:find(b) then return true end
    end
    return false
end

mt.__namecall = newcclosure(function(self, ...)
    local method = getnamecallmethod()
    local args = {...}

    -- Anti-Kick
    if method == "Kick" then return nil end

    -- Block anti-cheat remotes
    if method == "FireServer" or method == "InvokeServer" then
        if typeof(self) == "Instance" then
            if self:IsA("RemoteEvent") or self:IsA("RemoteFunction") then
                if isBlockedRemote(self.Name) then
                    if method == "InvokeServer" then return true end
                    return nil
                end
            end
        end
    end

    return oldNamecall(self, ...)
end)

-- ═══════════════════════════════════════
-- 2. INDEX HOOK — spoof WalkSpeed/JumpPower reads
-- ═══════════════════════════════════════
mt.__index = newcclosure(function(self, key)
    if not checkcaller() then
        if typeof(self) == "Instance" and self:IsA("Humanoid") then
            if key == "WalkSpeed" then return 16 end
            if key == "JumpPower" then return 50 end
        end
    end
    return oldIndex(self, key)
end)

-- ═══════════════════════════════════════
-- 3. NEWINDEX HOOK — block speed resets
-- ═══════════════════════════════════════
mt.__newindex = newcclosure(function(self, key, value)
    if not checkcaller() then
        if typeof(self) == "Instance" and self:IsA("Humanoid") then
            if key == "WalkSpeed" or key == "JumpPower" then
                return
            end
        end
    end
    return oldNewIndex(self, key, value)
end)

setreadonly(mt, true)

-- ═══════════════════════════════════════
-- 4. ANTI-TELEPORT
-- ═══════════════════════════════════════
pcall(function()
    local TS = game:GetService("TeleportService")
    local oldTP = TS.Teleport
    TS.Teleport = function(self, placeId, ...)
        if not checkcaller() and placeId ~= game.PlaceId then
            warn("[Godhuman] Blocked forced teleport to:", placeId)
            return nil
        end
        return oldTP(self, placeId, ...)
    end
end)

-- ═══════════════════════════════════════
-- 5. GUI PROTECTION
-- ═══════════════════════════════════════
local function ProtectGui(gui)
    if syn and syn.protect_gui then
        syn.protect_gui(gui)
        gui.Parent = game.CoreGui
        return
    end
    if gethui then
        gui.Parent = gethui()
        return
    end
    gui.Name = "GoogleAnalytics_" .. math.random(100000, 999999)
    gui.Parent = game.CoreGui
end

-- ═══════════════════════════════════════
-- 6. HUMANIZED TWEEN
-- ═══════════════════════════════════════
local _activeTween = nil

local function HumanTween(targetCFrame, speed)
    local rp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not rp then return end
    if _activeTween then _activeTween:Cancel() end

    local dist = (rp.Position - targetCFrame.Position).Magnitude
    local jSpeed = speed * (0.85 + math.random() * 0.3)
    local duration = math.max(dist / jSpeed, 0.1)

    local jX = (math.random() - 0.5) * 1
    local jZ = (math.random() - 0.5) * 1
    local jTarget = targetCFrame * CFrame.new(jX, 0, jZ)

    _activeTween = TweenService:Create(
        rp,
        TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
        {CFrame = jTarget}
    )
    _activeTween:Play()
    _activeTween.Completed:Wait()
    _activeTween = nil
end

local function CancelHumanTween()
    if _activeTween then _activeTween:Cancel(); _activeTween = nil end
end

-- ═══════════════════════════════════════
-- 7. HUMANIZED ATTACK
-- ═══════════════════════════════════════
local function HumanAttack()
    task.wait(0.03 + math.random() * 0.05)
    VIM:SendMouseButtonEvent(0, 0, 0, true, game, 0)
    task.wait(0.04 + math.random() * 0.06)
    VIM:SendMouseButtonEvent(0, 0, 0, false, game, 0)
    task.wait(0.1 + math.random() * 0.2)
end

-- ═══════════════════════════════════════
-- 8. SAFE REMOTE FIRE
-- ═══════════════════════════════════════
local function SafeFireServer(remote, ...)
    task.wait(0.05 + math.random() * 0.15)
    pcall(function() remote:FireServer(...) end)
end

local function SafeInvokeServer(remote, ...)
    task.wait(0.05 + math.random() * 0.15)
    local ok, result = pcall(function() return remote:InvokeServer(...) end)
    if ok then return result end
    return nil
end

print("[Godhuman] Anti-detection layer loaded ✓")

-- ╔══════════════════════════════════════════════════════════════════════════════╗
-- ║                              STATE                                          ║
-- ╚══════════════════════════════════════════════════════════════════════════════╝

local State = {
    -- Farm
    AutoFarm = false,
    AutoQuest = false,
    AutoBoss = false,
    AutoRaid = false,
    AutoMastery = false,
    AutoSeaEvent = false,
    AutoChest = false,
    AutoBerry = false,
    AutoFlower = false,
    FruitSniper = false,
    InstantKill = false,

    -- Player / Stats
    AutoStatsMelee = true,
    AutoStatsSword = false,
    AutoStatsGun = false,
    AutoStatsBloxFruit = true,
    AutoStatsDefense = true,
    StatsPointsEach = 10,

    -- ESP
    ESPPlayer = false,
    ESPFruit = false,
    ESPChest = false,
    ESPBerry = false,
    ESPFlower = false,
    ESPIsland = false,
    ESPSeaEvent = false,
    ESPGear = false,
    ESPLegendarySword = false,
    ESPHakiColor = false,
    ESPAdvancedDealer = false,

    -- Movement
    Speed = 16,
    JumpPower = 50,
    Fly = false,
    Noclip = false,
    InfiniteJump = false,

    -- PvP
    AutoBounty = false,
    AutoPvP = false,
    KillAura = false,

    -- Dragon
    NorthDragonFarm = false,
    AutoShardFarm = false,
    AutoSkillTree = false,
    AutoEquipNorth = false,

    -- Misc
    AntiAFK = true,
    TweenSpeed = 150,
    FarmDelay = 0.3,
}

-- ╔══════════════════════════════════════════════════════════════════════════════╗
-- ║                              GUI BUILD                                      ║
-- ╚══════════════════════════════════════════════════════════════════════════════╝

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GodhumanHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ProtectGui(ScreenGui) -- PROTECTED

local C = {
    bg = Color3.fromRGB(18, 18, 22),
    sidebar = Color3.fromRGB(22, 22, 28),
    sidebarActive = Color3.fromRGB(35, 35, 45),
    card = Color3.fromRGB(26, 26, 32),
    cardHeader = Color3.fromRGB(32, 32, 40),
    toggleOn = Color3.fromRGB(80, 200, 120),
    toggleOff = Color3.fromRGB(55, 55, 65),
    toggleKnob = Color3.fromRGB(255, 255, 255),
    text = Color3.fromRGB(220, 220, 230),
    textDim = Color3.fromRGB(130, 130, 145),
    accent = Color3.fromRGB(120, 90, 255),
    border = Color3.fromRGB(40, 40, 50),
    tabActive = Color3.fromRGB(100, 80, 220),
    slider = Color3.fromRGB(100, 80, 220),
    sliderBg = Color3.fromRGB(40, 40, 50),
}

-- Main window
local MainFrame = Instance.new("Frame")
MainFrame.Name = "Main"
MainFrame.Size = UDim2.new(0, 820, 0, 520)
MainFrame.Position = UDim2.new(0.5, -410, 0.5, -260)
MainFrame.BackgroundColor3 = C.bg
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)
local ms = Instance.new("UIStroke", MainFrame)
ms.Color = C.border; ms.Thickness = 1

-- ═══════════ SIDEBAR ═══════════
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 170, 1, 0)
Sidebar.BackgroundColor3 = C.sidebar
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame

local LogoFrame = Instance.new("Frame")
LogoFrame.Size = UDim2.new(1, 0, 0, 70)
LogoFrame.BackgroundTransparency = 1
LogoFrame.Parent = Sidebar

local LogoIcon = Instance.new("TextLabel")
LogoIcon.Size = UDim2.new(0, 44, 0, 44)
LogoIcon.Position = UDim2.new(0.5, -22, 0, 10)
LogoIcon.BackgroundColor3 = C.accent
LogoIcon.Text = "G"
LogoIcon.TextColor3 = Color3.fromRGB(255, 255, 255)
LogoIcon.TextSize = 24
LogoIcon.Font = Enum.Font.GothamBold
LogoIcon.Parent = LogoFrame
Instance.new("UICorner", LogoIcon).CornerRadius = UDim.new(0, 10)

local LogoSub = Instance.new("TextLabel")
LogoSub.Size = UDim2.new(1, 0, 0, 14)
LogoSub.Position = UDim2.new(0, 0, 0, 55)
LogoSub.BackgroundTransparency = 1
LogoSub.Text = "Godhuman Hub"
LogoSub.TextColor3 = C.textDim
LogoSub.TextSize = 11
LogoSub.Font = Enum.Font.Gotham
LogoSub.Parent = LogoFrame

-- Nav items
local sidebarButtons = {}
local currentPage = nil

local navItems = {
    {icon = "⚔", name = "Farm"},
    {icon = "📜", name = "Quests"},
    {icon = "⚡", name = "Events"},
    {icon = "🐉", name = "Dragon"},
    {icon = "👤", name = "Player"},
    {icon = "🎯", name = "PvP"},
    {icon = "📍", name = "Teleport"},
    {icon = "⚙", name = "Settings"},
}

local NavScroll = Instance.new("ScrollingFrame")
NavScroll.Size = UDim2.new(1, 0, 1, -130)
NavScroll.Position = UDim2.new(0, 0, 0, 75)
NavScroll.BackgroundTransparency = 1
NavScroll.ScrollBarThickness = 0
NavScroll.CanvasSize = UDim2.new(0, 0, 0, #navItems * 52)
NavScroll.Parent = Sidebar

local navLayout = Instance.new("UIListLayout", NavScroll)
navLayout.SortOrder = Enum.SortOrder.LayoutOrder
navLayout.Padding = UDim.new(0, 4)

for i, nav in navItems do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -16, 0, 44)
    btn.BackgroundColor3 = C.sidebar
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.LayoutOrder = i
    btn.AutoButtonColor = false
    btn.Parent = NavScroll
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local icon = Instance.new("TextLabel")
    icon.Size = UDim2.new(0, 30, 1, 0)
    icon.Position = UDim2.new(0, 10, 0, 0)
    icon.BackgroundTransparency = 1
    icon.Text = nav.icon
    icon.TextSize = 18
    icon.Font = Enum.Font.Gotham
    icon.Parent = btn

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -50, 1, 0)
    label.Position = UDim2.new(0, 42, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = nav.name
    label.TextColor3 = C.textDim
    label.TextSize = 14
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = btn

    sidebarButtons[nav.name] = {btn = btn, label = label}
end

-- Player info
local PlayerInfo = Instance.new("Frame")
PlayerInfo.Size = UDim2.new(1, -16, 0, 55)
PlayerInfo.Position = UDim2.new(0, 8, 1, -60)
PlayerInfo.BackgroundColor3 = C.card
PlayerInfo.BorderSizePixel = 0
PlayerInfo.Parent = Sidebar
Instance.new("UICorner", PlayerInfo).CornerRadius = UDim.new(0, 8)

local pName = Instance.new("TextLabel")
pName.Size = UDim2.new(1, -10, 0, 20)
pName.Position = UDim2.new(0, 10, 0, 8)
pName.BackgroundTransparency = 1
pName.Text = player.Name
pName.TextColor3 = C.text
pName.TextSize = 13
pName.Font = Enum.Font.GothamBold
pName.TextXAlignment = Enum.TextXAlignment.Left
pName.Parent = PlayerInfo

local pSub = Instance.new("TextLabel")
pSub.Size = UDim2.new(1, -10, 0, 16)
pSub.Position = UDim2.new(0, 10, 0, 28)
pSub.BackgroundTransparency = 1
pSub.Text = "Godhuman Hub v2.0"
pSub.TextColor3 = C.accent
pSub.TextSize = 11
pSub.Font = Enum.Font.Gotham
pSub.TextXAlignment = Enum.TextXAlignment.Left
pSub.Parent = PlayerInfo

-- ═══════════ CONTENT AREA ═══════════
local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -170, 1, 0)
ContentArea.Position = UDim2.new(0, 170, 0, 0)
ContentArea.BackgroundColor3 = C.bg
ContentArea.BorderSizePixel = 0
ContentArea.Parent = MainFrame

-- Header
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 100)
Header.BackgroundTransparency = 1
Header.Parent = ContentArea

local PageTitle = Instance.new("TextLabel")
PageTitle.Size = UDim2.new(0, 300, 0, 30)
PageTitle.Position = UDim2.new(0, 25, 0, 12)
PageTitle.BackgroundTransparency = 1
PageTitle.Text = "Farm"
PageTitle.TextColor3 = C.text
PageTitle.TextSize = 20
PageTitle.Font = Enum.Font.GothamBold
PageTitle.TextXAlignment = Enum.TextXAlignment.Left
PageTitle.Parent = Header

local PageSub = Instance.new("TextLabel")
PageSub.Size = UDim2.new(0, 400, 0, 18)
PageSub.Position = UDim2.new(0, 25, 0, 38)
PageSub.BackgroundTransparency = 1
PageSub.Text = ""
PageSub.TextColor3 = C.textDim
PageSub.TextSize = 12
PageSub.Font = Enum.Font.Gotham
PageSub.TextXAlignment = Enum.TextXAlignment.Left
PageSub.Parent = Header

-- Search
local SearchFrame = Instance.new("Frame")
SearchFrame.Size = UDim2.new(0, 220, 0, 32)
SearchFrame.Position = UDim2.new(1, -260, 0, 14)
SearchFrame.BackgroundColor3 = C.card
SearchFrame.BorderSizePixel = 0
SearchFrame.Parent = Header
Instance.new("UICorner", SearchFrame).CornerRadius = UDim.new(0, 8)

local sIcon = Instance.new("TextLabel")
sIcon.Size = UDim2.new(0, 30, 1, 0)
sIcon.Position = UDim2.new(0, 4, 0, 0)
sIcon.BackgroundTransparency = 1
sIcon.Text = "🔍"
sIcon.TextSize = 14
sIcon.Parent = SearchFrame

local sBox = Instance.new("TextBox")
sBox.Size = UDim2.new(1, -38, 1, 0)
sBox.Position = UDim2.new(0, 34, 0, 0)
sBox.BackgroundTransparency = 1
sBox.PlaceholderText = "Search controls"
sBox.PlaceholderColor3 = C.textDim
sBox.TextColor3 = C.text
sBox.TextSize = 13
sBox.Font = Enum.Font.Gotham
sBox.TextXAlignment = Enum.TextXAlignment.Left
sBox.ClearTextOnFocus = false
sBox.Parent = SearchFrame

-- Minimize btn
local fsBtn = Instance.new("TextButton")
fsBtn.Size = UDim2.new(0, 32, 0, 32)
fsBtn.Position = UDim2.new(1, -32, 0, 14)
fsBtn.BackgroundColor3 = C.card
fsBtn.Text = "⛶"
fsBtn.TextColor3 = C.textDim
fsBtn.TextSize = 16
fsBtn.Font = Enum.Font.Gotham
fsBtn.BorderSizePixel = 0
fsBtn.Parent = Header
Instance.new("UICorner", fsBtn).CornerRadius = UDim.new(0, 8)

-- Tab bar
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -20, 0, 32)
TabBar.Position = UDim2.new(0, 15, 0, 65)
TabBar.BackgroundTransparency = 1
TabBar.Parent = Header
Instance.new("UIListLayout", TabBar).FillDirection = Enum.FillDirection.Horizontal

-- Page scroll
local PageScroll = Instance.new("ScrollingFrame")
PageScroll.Size = UDim2.new(1, -20, 1, -110)
PageScroll.Position = UDim2.new(0, 10, 0, 105)
PageScroll.BackgroundTransparency = 1
PageScroll.ScrollBarThickness = 3
PageScroll.ScrollBarImageColor3 = C.accent
PageScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
PageScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
PageScroll.Parent = ContentArea

-- ╔══════════════════════════════════════════════════════════════════════════════╗
-- ║                         COMPONENT BUILDERS                                  ║
-- ╚══════════════════════════════════════════════════════════════════════════════╝

local function makeCard(parent, title, order)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(0.48, 0, 0, 40)
    card.BackgroundColor3 = C.card
    card.BorderSizePixel = 0
    card.LayoutOrder = order or 0
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
    local st = Instance.new("UIStroke", card)
    st.Color = C.border; st.Thickness = 1

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 36)
    header.BackgroundTransparency = 1
    header.Parent = card

    local hT = Instance.new("TextLabel")
    hT.Size = UDim2.new(1, -20, 1, 0)
    hT.Position = UDim2.new(0, 14, 0, 0)
    hT.BackgroundTransparency = 1
    hT.Text = title
    hT.TextColor3 = C.text
    hT.TextSize = 14
    hT.Font = Enum.Font.GothamBold
    hT.TextXAlignment = Enum.TextXAlignment.Left
    hT.Parent = header

    local list = Instance.new("Frame")
    list.Size = UDim2.new(1, -16, 0, 0)
    list.Position = UDim2.new(0, 8, 0, 36)
    list.BackgroundTransparency = 1
    list.AutomaticSize = Enum.AutomaticSize.Y
    list.Parent = card
    local ll = Instance.new("UIListLayout", list)
    ll.SortOrder = Enum.SortOrder.LayoutOrder
    ll.Padding = UDim.new(0, 2)

    local pad = Instance.new("Frame")
    pad.Size = UDim2.new(1, 0, 0, 8)
    pad.BackgroundTransparency = 1
    pad.LayoutOrder = 9999
    pad.Parent = list

    return list
end

local function makeToggle(parent, label, stateKey, order)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 34)
    row.BackgroundTransparency = 1
    row.LayoutOrder = order or 0
    row.Parent = parent

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.Position = UDim2.new(0, 6, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = C.text
    lbl.TextSize = 13
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local track = Instance.new("TextButton")
    track.Size = UDim2.new(0, 42, 0, 22)
    track.Position = UDim2.new(1, -50, 0.5, -11)
    track.BorderSizePixel = 0
    track.Text = ""
    track.AutoButtonColor = false
    track.Parent = row
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.Position = UDim2.new(0, 2, 0.5, -9)
    knob.BackgroundColor3 = C.toggleKnob
    knob.BorderSizePixel = 0
    knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local function upd()
        local on = State[stateKey]
        track.BackgroundColor3 = on and C.toggleOn or C.toggleOff
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = on and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
        }):Play()
    end

    track.MouseButton1Click:Connect(function()
        State[stateKey] = not State[stateKey]
        upd()
    end)
    upd()
end

local function makeSlider(parent, label, stateKey, min, max, order)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 44)
    row.BackgroundTransparency = 1
    row.LayoutOrder = order or 0
    row.Parent = parent

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.5, 0, 0, 20)
    lbl.Position = UDim2.new(0, 6, 0, 2)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = C.text
    lbl.TextSize = 13
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local valBox = Instance.new("TextBox")
    valBox.Size = UDim2.new(0, 44, 0, 22)
    valBox.Position = UDim2.new(1, -50, 0, 1)
    valBox.BackgroundColor3 = C.cardHeader
    valBox.TextColor3 = C.text
    valBox.TextSize = 12
    valBox.Font = Enum.Font.GothamBold
    valBox.Text = tostring(State[stateKey])
    valBox.BorderSizePixel = 0
    valBox.ClearTextOnFocus = true
    valBox.Parent = row
    Instance.new("UICorner", valBox).CornerRadius = UDim.new(0, 6)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -16, 0, 6)
    bar.Position = UDim2.new(0, 8, 0, 30)
    bar.BackgroundColor3 = C.sliderBg
    bar.BorderSizePixel = 0
    bar.Parent = row
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(math.clamp((State[stateKey] - min) / (max - min), 0, 1), 0, 1, 0)
    fill.BackgroundColor3 = C.slider
    fill.BorderSizePixel = 0
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local kn = Instance.new("Frame")
    kn.Size = UDim2.new(0, 14, 0, 14)
    kn.Position = UDim2.new(1, -7, 0.5, -7)
    kn.BackgroundColor3 = C.toggleKnob
    kn.BorderSizePixel = 0
    kn.ZIndex = 2
    kn.Parent = fill
    Instance.new("UICorner", kn).CornerRadius = UDim.new(1, 0)

    local sliding = false
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then sliding = true end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then sliding = false end
    end)
    UIS.InputChanged:Connect(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local rel = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            local val = math.floor(min + (max - min) * rel)
            State[stateKey] = val
            fill.Size = UDim2.new(rel, 0, 1, 0)
            valBox.Text = tostring(val)
        end
    end)

    valBox.FocusLost:Connect(function()
        local n = tonumber(valBox.Text)
        if n then
            n = math.clamp(math.floor(n), min, max)
            State[stateKey] = n
            fill.Size = UDim2.new((n - min) / (max - min), 0, 1, 0)
            valBox.Text = tostring(n)
        else
            valBox.Text = tostring(State[stateKey])
        end
    end)
end

local function makeTab(parent, name, order, active)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 0, 1, 0)
    btn.AutomaticSize = Enum.AutomaticSize.X
    btn.BackgroundColor3 = active and C.tabActive or Color3.fromRGB(0, 0, 0)
    btn.BackgroundTransparency = active and 0 or 1
    btn.Text = "  " .. name .. "  "
    btn.TextColor3 = active and Color3.fromRGB(255, 255, 255) or C.textDim
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    btn.LayoutOrder = order
    btn.AutoButtonColor = false
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    local pd = Instance.new("UIPadding", btn)
    pd.PaddingLeft = UDim.new(0, 10)
    pd.PaddingRight = UDim.new(0, 10)
end

-- ╔══════════════════════════════════════════════════════════════════════════════╗
-- ║                           PAGE BUILDER                                      ║
-- ╚══════════════════════════════════════════════════════════════════════════════╝

local function clearContent()
    for _, c in PageScroll:GetChildren() do if c:IsA("GuiObject") then c:Destroy() end end
    for _, t in TabBar:GetChildren() do if t:IsA("TextButton") then t:Destroy() end end
end

local function twoCol()
    local wrapper = Instance.new("Frame")
    wrapper.Size = UDim2.new(1, 0, 0, 0)
    wrapper.AutomaticSize = Enum.AutomaticSize.Y
    wrapper.BackgroundTransparency = 1
    wrapper.Parent = PageScroll

    local left = Instance.new("Frame")
    left.Size = UDim2.new(0.48, 0, 0, 0)
    left.AutomaticSize = Enum.AutomaticSize.Y
    left.BackgroundTransparency = 1
    left.Parent = wrapper
    Instance.new("UIListLayout", left).Padding = UDim.new(0, 10)

    local right = Instance.new("Frame")
    right.Size = UDim2.new(0.48, 0, 0, 0)
    right.Position = UDim2.new(0.52, 0, 0, 0)
    right.AutomaticSize = Enum.AutomaticSize.Y
    right.BackgroundTransparency = 1
    right.Parent = wrapper
    Instance.new("UIListLayout", right).Padding = UDim.new(0, 10)

    return left, right
end

local function buildPage(name)
    clearContent()
    Instance.new("UIListLayout", PageScroll).Padding = UDim.new(0, 10)

    if name == "Farm" then
        PageTitle.Text = "Farm"
        PageSub.Text = "Auto farm, mob killing, chest collection"
        local L, R = twoCol()
        local c1 = makeCard(L, "Auto Farm", 1)
        makeToggle(c1, "Auto Farm Level", "AutoFarm", 1)
        makeToggle(c1, "Auto Quest", "AutoQuest", 2)
        makeToggle(c1, "Auto Boss", "AutoBoss", 3)
        makeToggle(c1, "Auto Mastery", "AutoMastery", 4)
        makeToggle(c1, "Auto Raid", "AutoRaid", 5)
        makeToggle(c1, "Instant Kill", "InstantKill", 6)
        makeSlider(c1, "Farm Delay", "FarmDelay", 0.1, 2, 7)
        local c2 = makeCard(R, "Collection", 1)
        makeToggle(c2, "Auto Chest", "AutoChest", 1)
        makeToggle(c2, "Auto Berry", "AutoBerry", 2)
        makeToggle(c2, "Auto Flower", "AutoFlower", 3)
        makeToggle(c2, "Fruit Sniper", "FruitSniper", 4)
        makeToggle(c2, "Auto Sea Event", "AutoSeaEvent", 5)

    elseif name == "Dragon" then
        PageTitle.Text = "Dragon"
        PageSub.Text = "North Dragon auto-unlock, mastery & shard farm"
        makeTab(TabBar, "🐉 North Dragon", 1, true)
        makeTab(TabBar, "Skill Tree", 2, false)
        local L, R = twoCol()
        local c1 = makeCard(L, "North Dragon Farm", 1)
        makeToggle(c1, "Auto Mastery → 400", "NorthDragonFarm", 1)
        makeToggle(c1, "Auto Shard Farm (Sea Events)", "AutoShardFarm", 2)
        makeSlider(c1, "Tween Speed", "TweenSpeed", 50, 300, 3)
        local c2 = makeCard(R, "Skill Tree & Equip", 1)
        makeToggle(c2, "Auto Unlock Skill Tree", "AutoSkillTree", 1)
        makeToggle(c2, "Auto Equip North Dragon", "AutoEquipNorth", 2)

    elseif name == "Player" then
        PageTitle.Text = "Player"
        PageSub.Text = "Stats, ESP, movement"
        makeTab(TabBar, "📊 Stats & ESP", 1, true)
        makeTab(TabBar, "🏃 Movement", 2, false)
        local L, R = twoCol()
        local c1 = makeCard(L, "ESP", 1)
        makeToggle(c1, "Player", "ESPPlayer", 1)
        makeToggle(c1, "Fruit", "ESPFruit", 2)
        makeToggle(c1, "Chest", "ESPChest", 3)
        makeToggle(c1, "Berry", "ESPBerry", 4)
        makeToggle(c1, "Flower", "ESPFlower", 5)
        makeToggle(c1, "Island", "ESPIsland", 6)
        makeToggle(c1, "Sea Event Island", "ESPSeaEvent", 7)
        makeToggle(c1, "Gear", "ESPGear", 8)
        makeToggle(c1, "Legendary Sword", "ESPLegendarySword", 9)
        makeToggle(c1, "Haki Color", "ESPHakiColor", 10)
        makeToggle(c1, "Advanced Dealer", "ESPAdvancedDealer", 11)
        local c2 = makeCard(R, "Auto Stats", 1)
        makeToggle(c2, "Melee", "AutoStatsMelee", 1)
        makeToggle(c2, "Sword", "AutoStatsSword", 2)
        makeToggle(c2, "Gun", "AutoStatsGun", 3)
        makeToggle(c2, "Blox Fruit", "AutoStatsBloxFruit", 4)
        makeToggle(c2, "Defense", "AutoStatsDefense", 5)
        makeSlider(c2, "Points Each Time", "StatsPointsEach", 1, 100, 6)

    elseif name == "PvP" then
        PageTitle.Text = "PvP"
        PageSub.Text = "Auto bounty, kill aura, combat"
        local L, R = twoCol()
        local c1 = makeCard(L, "Combat", 1)
        makeToggle(c1, "Auto Bounty Hunt", "AutoBounty", 1)
        makeToggle(c1, "Auto PvP", "AutoPvP", 2)
        makeToggle(c1, "Kill Aura", "KillAura", 3)

    elseif name == "Events" then
        PageTitle.Text = "Events"
        PageSub.Text = "Sea events, raids, special events"
        local L, R = twoCol()
        local c1 = makeCard(L, "Event Farm", 1)
        makeToggle(c1, "Auto Sea Event", "AutoSeaEvent", 1)
        makeToggle(c1, "Auto Raid", "AutoRaid", 2)

    elseif name == "Quests" then
        PageTitle.Text = "Quests"
        PageSub.Text = "Auto quest accept, complete & turn in"
        local L, R = twoCol()
        local c1 = makeCard(L, "Quest Automation", 1)
        makeToggle(c1, "Auto Quest", "AutoQuest", 1)
        makeToggle(c1, "Auto Boss Quest", "AutoBoss", 2)

    elseif name == "Teleport" then
        PageTitle.Text = "Teleport"
        PageSub.Text = "Island teleport (humanized tween)"
        local L, R = twoCol()
        local c1 = makeCard(L, "Islands", 1)
        local islands = {
            "Starter Island","Jungle","Pirate Village","Desert",
            "Frozen Village","Marine Fortress","Skylands","Prison",
            "Colosseum","Magma Village","Underwater City","Fountain City",
            "Mansion","Castle on the Sea","Port Town","Green Zone",
            "Graveyard","Snow Mountain","Hot and Cold","Cursed Ship",
            "Ice Castle","Forgotten Island","Sea of Treats","Tiki Outpost",
            "Hydra Island","Great Tree","Floating Turtle","Haunted Castle",
        }
        for i, island in islands do
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(1, 0, 0, 30)
            b.BackgroundColor3 = C.cardHeader
            b.Text = "  " .. island
            b.TextColor3 = C.text
            b.TextSize = 13
            b.Font = Enum.Font.Gotham
            b.TextXAlignment = Enum.TextXAlignment.Left
            b.BorderSizePixel = 0
            b.LayoutOrder = i
            b.Parent = c1
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
            b.MouseButton1Click:Connect(function()
                for _, obj in Workspace:GetDescendants() do
                    if obj:IsA("BasePart") and obj.Name:lower():find(island:lower():sub(1, 6)) then
                        HumanTween(CFrame.new(obj.Position + Vector3.new(0, 20, 0)), State.TweenSpeed)
                        break
                    end
                end
            end)
        end

    elseif name == "Settings" then
        PageTitle.Text = "Settings"
        PageSub.Text = "Movement, misc, hub settings"
        local L, R = twoCol()
        local c1 = makeCard(L, "Movement", 1)
        makeSlider(c1, "Walk Speed", "Speed", 16, 500, 1)
        makeSlider(c1, "Jump Power", "JumpPower", 50, 500, 2)
        makeToggle(c1, "Fly", "Fly", 3)
        makeToggle(c1, "Noclip", "Noclip", 4)
        makeToggle(c1, "Infinite Jump", "InfiniteJump", 5)
        local c2 = makeCard(R, "Misc", 1)
        makeToggle(c2, "Anti-AFK", "AntiAFK", 1)
        makeSlider(c2, "Tween Speed (studs/s)", "TweenSpeed", 50, 300, 2)
    end
end

-- ═══════════ SIDEBAR WIRING ═══════════
local function selectPage(name)
    currentPage = name
    for n, data in sidebarButtons do
        data.btn.BackgroundColor3 = (n == name) and C.sidebarActive or C.sidebar
        data.label.TextColor3 = (n == name) and C.text or C.textDim
    end
    buildPage(name)
end

for name, data in sidebarButtons do
    data.btn.MouseButton1Click:Connect(function() selectPage(name) end)
end

selectPage("Farm")

-- ═══════════ DRAGGABLE ═══════════
local dragging, dragStart, startPos
Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true; dragStart = input.Position; startPos = MainFrame.Position
    end
end)
Header.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local d = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)

local minimized = false
fsBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    MainFrame.Size = minimized and UDim2.new(0, 820, 0, 50) or UDim2.new(0, 820, 0, 520)
    ContentArea.Visible = not minimized
    Sidebar.Visible = not minimized
end)

-- ╔══════════════════════════════════════════════════════════════════════════════╗
-- ║                    CORE LOOPS — ALL HUMANIZED                               ║
-- ╚══════════════════════════════════════════════════════════════════════════════╝

local function getRP()
    local c = player.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function nearestMob(range)
    local rp = getRP()
    if not rp then return nil end
    local best, bestD = nil, range
    for _, m in Workspace:GetDescendants() do
        if m:IsA("Model") and m:FindFirstChild("HumanoidRootPart") and
           m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 and
           not Players:GetPlayerFromCharacter(m) then
            local d = (m.HumanoidRootPart.Position - rp.Position).Magnitude
            if d < bestD then best = m; bestD = d end
        end
    end
    return best
end

-- Auto Farm (humanized)
task.spawn(function()
    while true do
        if State.AutoFarm then
            local mob = nearestMob(300) or nearestMob(9999)
            if mob and mob:FindFirstChild("HumanoidRootPart") then
                HumanTween(mob.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3), State.TweenSpeed)
                HumanAttack()
            end
        end
        task.wait(State.FarmDelay + math.random() * 0.15)
    end
end)

-- North Dragon mastery farm (humanized)
task.spawn(function()
    while true do
        if State.NorthDragonFarm then
            local mob = nearestMob(300)
            if mob and mob:FindFirstChild("HumanoidRootPart") then
                HumanTween(mob.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3), State.TweenSpeed)
                HumanAttack()
            end
        end
        task.wait(0.3 + math.random() * 0.2)
    end
end)

-- Shard farm / sea events (humanized)
task.spawn(function()
    while true do
        if State.AutoShardFarm or State.AutoSeaEvent then
            for _, obj in Workspace:GetDescendants() do
                if obj:IsA("Model") then
                    local n = obj.Name:lower()
                    if n:find("sea") or n:find("hydra") or n:find("leviathan") or
                       n:find("beast") or n:find("terror") then
                        local t = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart")
                        if t then
                            HumanTween(CFrame.new(t.Position + Vector3.new(0, 15, 0)), State.TweenSpeed)
                            HumanAttack()
                        end
                        break
                    end
                end
            end
        end
        task.wait(0.5 + math.random() * 0.3)
    end
end)

-- Skill tree unlock (safe remote fire)
task.spawn(function()
    while true do
        if State.AutoSkillTree then
            pcall(function()
                local remotes = RS:FindFirstChild("Remotes") or RS
                for _, r in remotes:GetDescendants() do
                    if (r:IsA("RemoteFunction") or r:IsA("RemoteEvent")) then
                        local rn = r.Name:lower()
                        if rn:find("upgrade") or rn:find("skill") or rn:find("unlock") then
                            local skills = {"PointBlank","DragonBreath","DragonTalon","FireShower","HomingSoar","NorthDragon"}
                            for _, s in skills do
                                if r:IsA("RemoteEvent") then
                                    SafeFireServer(r, "Dragon", s)
                                else
                                    SafeInvokeServer(r, "Dragon", s)
                                end
                            end
                        end
                    end
                end
            end)
        end
        task.wait(5 + math.random() * 2)
    end
end)

-- Auto equip north dragon (safe remote)
task.spawn(function()
    while true do
        if State.AutoEquipNorth then
            pcall(function()
                local remotes = RS:FindFirstChild("Remotes") or RS
                for _, r in remotes:GetDescendants() do
                    if (r:IsA("RemoteFunction") or r:IsA("RemoteEvent")) then
                        local rn = r.Name:lower()
                        if rn:find("form") or rn:find("equip") or rn:find("transform") then
                            if r:IsA("RemoteEvent") then
                                SafeFireServer(r, "Dragon", "North")
                            else
                                SafeInvokeServer(r, "Dragon", "North")
                            end
                        end
                    end
                end
            end)
        end
        task.wait(3 + math.random() * 1)
    end
end)

-- Fruit sniper (humanized)
task.spawn(function()
    while true do
        if State.FruitSniper then
            for _, obj in Workspace:GetDescendants() do
                if obj:IsA("Tool") and obj.Parent == Workspace then
                    local handle = obj:FindFirstChild("Handle")
                    if handle then
                        HumanTween(CFrame.new(handle.Position), State.TweenSpeed)
                        task.wait(0.2 + math.random() * 0.1)
                        pcall(function() humanoid:EquipTool(obj) end)
                        pcall(function()
                            local rp = getRP()
                            if rp and firetouchinterest then
                                firetouchinterest(rp, handle, 0)
                                task.wait(0.1)
                                firetouchinterest(rp, handle, 1)
                            end
                        end)
                    end
                end
            end
        end
        task.wait(1 + math.random() * 0.5)
    end
end)

-- Auto chest (humanized)
task.spawn(function()
    while true do
        if State.AutoChest then
            for _, obj in Workspace:GetDescendants() do
                if obj:IsA("Model") and obj.Name:lower():find("chest") then
                    local p = obj:FindFirstChildWhichIsA("BasePart")
                    if p then
                        HumanTween(CFrame.new(p.Position), State.TweenSpeed)
                        task.wait(0.3 + math.random() * 0.2)
                        pcall(function()
                            local rp = getRP()
                            if rp and firetouchinterest then
                                firetouchinterest(rp, p, 0)
                                task.wait(0.1)
                                firetouchinterest(rp, p, 1)
                            end
                        end)
                    end
                end
            end
        end
        task.wait(1 + math.random() * 0.5)
    end
end)

-- Auto stats (safe remote)
task.spawn(function()
    while true do
        pcall(function()
            local remotes = RS:FindFirstChild("Remotes") or RS
            for _, r in remotes:GetDescendants() do
                if r:IsA("RemoteEvent") and r.Name:lower():find("stat") then
                    local map = {
                        AutoStatsMelee = "Melee",
                        AutoStatsSword = "Sword",
                        AutoStatsGun = "Gun",
                        AutoStatsBloxFruit = "Blox Fruit",
                        AutoStatsDefense = "Defense",
                    }
                    for key, stat in map do
                        if State[key] then
                            for _ = 1, State.StatsPointsEach do
                                SafeFireServer(r, stat, 1)
                            end
                        end
                    end
                    break
                end
            end
        end)
        task.wait(2 + math.random() * 1)
    end
end)

-- ESP
local espParts = {}
local function clearESP()
    for _, v in espParts do pcall(function() v:Destroy() end) end
    espParts = {}
end

local function makeESP(part, text, color)
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 120, 0, 30)
    bb.AlwaysOnTop = true
    bb.Adornee = part
    bb.Parent = part
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = color
    lbl.TextSize = 14
    lbl.Font = Enum.Font.GothamBold
    lbl.TextStrokeTransparency = 0.5
    lbl.Parent = bb
    table.insert(espParts, bb)
end

task.spawn(function()
    while true do
        clearESP()
        pcall(function()
            if State.ESPPlayer then
                for _, p in Players:GetPlayers() do
                    if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                        makeESP(p.Character.HumanoidRootPart, p.Name, Color3.fromRGB(255, 80, 80))
                    end
                end
            end
            if State.ESPFruit then
                for _, obj in Workspace:GetDescendants() do
                    if obj:IsA("Tool") and obj.Parent == Workspace then
                        local h = obj:FindFirstChild("Handle")
                        if h then makeESP(h, "🍎 " .. obj.Name, Color3.fromRGB(255, 200, 50)) end
                    end
                end
            end
            if State.ESPChest then
                for _, obj in Workspace:GetDescendants() do
                    if obj:IsA("Model") and obj.Name:lower():find("chest") then
                        local p = obj:FindFirstChildWhichIsA("BasePart")
                        if p then makeESP(p, "📦 Chest", Color3.fromRGB(100, 200, 255)) end
                    end
                end
            end
        end)
        task.wait(3)
    end
end)

-- Noclip
RunService.Stepped:Connect(function()
    if State.Noclip then
        local c = player.Character
        if c then
            for _, p in c:GetDescendants() do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end
    end
end)

-- Walk speed / jump (applied through checkcaller so spoof still works)
RunService.Heartbeat:Connect(function()
    local c = player.Character
    if c and c:FindFirstChild("Humanoid") then
        if State.Speed ~= 16 then c.Humanoid.WalkSpeed = State.Speed end
        if State.JumpPower ~= 50 then c.Humanoid.JumpPower = State.JumpPower end
    end
end)

-- Infinite jump
UIS.JumpRequest:Connect(function()
    if State.InfiniteJump then
        local c = player.Character
        if c and c:FindFirstChild("Humanoid") then
            c.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

-- Anti-AFK
player.Idled:Connect(function()
    if State.AntiAFK then
        VIM:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
        task.wait(0.1)
        VIM:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
    end
end)

-- Respawn
player.CharacterAdded:Connect(function(c)
    character = c
    humanoid = c:WaitForChild("Humanoid")
    rootPart = c:WaitForChild("HumanoidRootPart")
end)

-- ═══════════ KEYBIND ═══════════
UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightControl then
        ScreenGui.Enabled = not ScreenGui.Enabled
    end
end)

-- ═══════════ BOOT ═══════════
print("[Godhuman Hub v2.0] Fully loaded.")
print("  ✓ Anti-detection: namecall hook, anti-kick, property spoof")
print("  ✓ Humanized: tween jitter, quad easing, attack randomization")
print("  ✓ Safe remotes: rate-limited, wrapped in pcall")
print("  ✓ GUI protected: syn.protect_gui / gethui / randomized name")
print("  ✓ RightControl to toggle GUI")
