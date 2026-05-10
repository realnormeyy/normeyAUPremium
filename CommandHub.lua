-- ╔══════════════════════════════════════════╗
-- ║         normeyAU Premium v1.0            ║
-- ║     Modern Soft UI Command Script        ║
-- ╚══════════════════════════════════════════╝

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = workspace.CurrentCamera

-- ══════════════════════════════════════════
--               STATE
-- ══════════════════════════════════════════

local State = {
    infiniteYield  = false,
    espEnabled     = false,
    noclip         = false,
    speedEnabled   = false,
    flyEnabled     = false,
    fullbright     = false,
    infiniteJump   = false,
    antiAFK        = false,
    prefix         = ";",
    walkSpeed      = 16,
    jumpPower      = 50,
    flySpeed       = 50,
}

local ESPObjects = {}
local flyBodyVelocity, flyBodyGyro

-- ══════════════════════════════════════════
--               UI BUILDER
-- ══════════════════════════════════════════

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "normeyAU_Premium"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = (gethui and gethui()) or game.CoreGui

-- Soft pastel palette
local Colors = {
    bg         = Color3.fromRGB(20, 20, 30),
    panel      = Color3.fromRGB(30, 30, 45),
    card       = Color3.fromRGB(38, 38, 58),
    accent     = Color3.fromRGB(140, 120, 255),
    accentSoft = Color3.fromRGB(100, 85, 200),
    text       = Color3.fromRGB(225, 220, 255),
    subtext    = Color3.fromRGB(150, 145, 185),
    success    = Color3.fromRGB(100, 220, 160),
    danger     = Color3.fromRGB(255, 110, 120),
    inputBg    = Color3.fromRGB(25, 25, 38),
    border     = Color3.fromRGB(60, 55, 90),
}

local function makeTween(obj, props, duration, style, dir)
    local info = TweenInfo.new(duration or 0.25, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out)
    return TweenService:Create(obj, info, props)
end

local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 12)
    c.Parent = parent
    return c
end

local function stroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or Colors.border
    s.Thickness = thickness or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function label(parent, text, size, color, weight)
    local l = Instance.new("TextLabel")
    l.Text = text
    l.TextSize = size or 14
    l.TextColor3 = color or Colors.text
    l.Font = weight or Enum.Font.GothamMedium
    l.BackgroundTransparency = 1
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Size = UDim2.new(1, 0, 0, size and size + 6 or 20)
    l.Parent = parent
    return l
end

-- ── Main Frame ─────────────────────────────
local MainFrame = Instance.new("Frame")
MainFrame.Name = "Main"
MainFrame.Size = UDim2.new(0, 480, 0, 540)
MainFrame.Position = UDim2.new(0.5, -240, 0.5, -270)
MainFrame.BackgroundColor3 = Colors.bg
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
corner(MainFrame, 18)
stroke(MainFrame, Colors.border, 1.5)

-- Glow shadow
local Shadow = Instance.new("ImageLabel")
Shadow.Image = "rbxassetid://6014261993"
Shadow.ImageColor3 = Colors.accent
Shadow.ImageTransparency = 0.75
Shadow.ScaleType = Enum.ScaleType.Slice
Shadow.SliceCenter = Rect.new(49,49,450,450)
Shadow.Size = UDim2.new(1, 40, 1, 40)
Shadow.Position = UDim2.new(0, -20, 0, -20)
Shadow.BackgroundTransparency = 1
Shadow.ZIndex = 0
Shadow.Parent = MainFrame

-- ── Sidebar ────────────────────────────────
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 140, 1, 0)
Sidebar.BackgroundColor3 = Colors.panel
Sidebar.BorderSizePixel = 0
Sidebar.ZIndex = 2
Sidebar.Parent = MainFrame

local SideList = Instance.new("UIListLayout")
SideList.Padding = UDim.new(0, 4)
SideList.HorizontalAlignment = Enum.HorizontalAlignment.Center
SideList.Parent = Sidebar

local SidePad = Instance.new("UIPadding")
SidePad.PaddingTop = UDim.new(0, 12)
SidePad.PaddingLeft = UDim.new(0, 8)
SidePad.PaddingRight = UDim.new(0, 8)
SidePad.Parent = Sidebar

-- Logo area
local LogoFrame = Instance.new("Frame")
LogoFrame.Size = UDim2.new(1, 0, 0, 54)
LogoFrame.BackgroundTransparency = 1
LogoFrame.Parent = Sidebar

local LogoIcon = Instance.new("TextLabel")
LogoIcon.Text = "normeyAU"
LogoIcon.TextSize = 15
LogoIcon.TextColor3 = Colors.accent
LogoIcon.Font = Enum.Font.TimesNewRoman
LogoIcon.BackgroundTransparency = 1
LogoIcon.Size = UDim2.new(1, 0, 0, 22)
LogoIcon.TextXAlignment = Enum.TextXAlignment.Center
LogoIcon.Parent = LogoFrame

local LogoBadge = Instance.new("TextLabel")
LogoBadge.Text = "Premium"
LogoBadge.TextSize = 11
LogoBadge.TextColor3 = Color3.fromRGB(255, 210, 100)
LogoBadge.Font = Enum.Font.TimesNewRoman
LogoBadge.BackgroundTransparency = 1
LogoBadge.Size = UDim2.new(1, 0, 0, 16)
LogoBadge.Position = UDim2.new(0, 0, 0, 22)
LogoBadge.TextXAlignment = Enum.TextXAlignment.Center
LogoBadge.Parent = LogoFrame

local LogoText = Instance.new("TextLabel")
LogoText.Text = "v1.0"
LogoText.TextSize = 10
LogoText.TextColor3 = Colors.subtext
LogoText.Font = Enum.Font.Gotham
LogoText.BackgroundTransparency = 1
LogoText.Size = UDim2.new(1, 0, 0, 16)
LogoText.Position = UDim2.new(0, 0, 0, 30)
LogoText.TextXAlignment = Enum.TextXAlignment.Center
LogoText.Parent = LogoFrame

-- ── Content Area ───────────────────────────
local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -140, 1, 0)
ContentArea.Position = UDim2.new(0, 140, 0, 0)
ContentArea.BackgroundTransparency = 1
ContentArea.ClipsDescendants = true
ContentArea.Parent = MainFrame

-- Title bar
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 50)
TitleBar.BackgroundColor3 = Colors.panel
TitleBar.BorderSizePixel = 0
TitleBar.Parent = ContentArea

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Text = "Command Console"
TitleLabel.TextSize = 15
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextColor3 = Colors.text
TitleLabel.BackgroundTransparency = 1
TitleLabel.Size = UDim2.new(1, -60, 1, 0)
TitleLabel.Position = UDim2.new(0, 16, 0, 0)
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

-- Close / minimise buttons
local function makeHeaderBtn(text, xOff, color)
    local btn = Instance.new("TextButton")
    btn.Text = text
    btn.TextSize = 14
    btn.Font = Enum.Font.GothamBold
    btn.TextColor3 = color
    btn.BackgroundColor3 = Colors.card
    btn.Size = UDim2.new(0, 26, 0, 26)
    btn.Position = UDim2.new(1, xOff, 0.5, -13)
    btn.BorderSizePixel = 0
    btn.Parent = TitleBar
    corner(btn, 8)
    return btn
end

local CloseBtn = makeHeaderBtn("✕", -36, Colors.danger)
local MinBtn   = makeHeaderBtn("−", -68, Colors.subtext)

-- ── Scroll area for output log ─────────────
local LogScroll = Instance.new("ScrollingFrame")
LogScroll.Size = UDim2.new(1, -16, 1, -160)
LogScroll.Position = UDim2.new(0, 8, 0, 58)
LogScroll.BackgroundColor3 = Colors.inputBg
LogScroll.BorderSizePixel = 0
LogScroll.ScrollBarThickness = 3
LogScroll.ScrollBarImageColor3 = Colors.accent
LogScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
LogScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
LogScroll.Parent = ContentArea
corner(LogScroll, 10)
stroke(LogScroll, Colors.border, 1)

local LogList = Instance.new("UIListLayout")
LogList.Padding = UDim.new(0, 3)
LogList.Parent = LogScroll

local LogPad = Instance.new("UIPadding")
LogPad.PaddingTop = UDim.new(0, 6)
LogPad.PaddingLeft = UDim.new(0, 8)
LogPad.PaddingRight = UDim.new(0, 8)
LogPad.Parent = LogScroll

-- ── Input bar ─────────────────────────────
local InputFrame = Instance.new("Frame")
InputFrame.Size = UDim2.new(1, -16, 0, 44)
InputFrame.Position = UDim2.new(0, 8, 1, -110)
InputFrame.BackgroundColor3 = Colors.inputBg
InputFrame.BorderSizePixel = 0
InputFrame.Parent = ContentArea
corner(InputFrame, 10)
stroke(InputFrame, Colors.border, 1)

local InputBox = Instance.new("TextBox")
InputBox.PlaceholderText = "  type a command…  e.g.  ;speed 50"
InputBox.PlaceholderColor3 = Colors.subtext
InputBox.Text = ""
InputBox.TextSize = 13
InputBox.Font = Enum.Font.Code
InputBox.TextColor3 = Colors.text
InputBox.BackgroundTransparency = 1
InputBox.Size = UDim2.new(1, -56, 1, 0)
InputBox.Position = UDim2.new(0, 8, 0, 0)
InputBox.TextXAlignment = Enum.TextXAlignment.Left
InputBox.ClearTextOnFocus = false
InputBox.Parent = InputFrame

local SendBtn = Instance.new("TextButton")
SendBtn.Text = "▶"
SendBtn.TextSize = 15
SendBtn.Font = Enum.Font.GothamBold
SendBtn.TextColor3 = Color3.fromRGB(255,255,255)
SendBtn.BackgroundColor3 = Colors.accent
SendBtn.Size = UDim2.new(0, 40, 0, 30)
SendBtn.Position = UDim2.new(1, -46, 0.5, -15)
SendBtn.BorderSizePixel = 0
SendBtn.Parent = InputFrame
corner(SendBtn, 8)

-- ── Help text ─────────────────────────────
local HelpLabel = Instance.new("TextLabel")
HelpLabel.Text = "Prefix: ;   |   type ;help for all commands"
HelpLabel.TextSize = 11
HelpLabel.Font = Enum.Font.Gotham
HelpLabel.TextColor3 = Colors.subtext
HelpLabel.BackgroundTransparency = 1
HelpLabel.Size = UDim2.new(1, -16, 0, 24)
HelpLabel.Position = UDim2.new(0, 8, 1, -58)
HelpLabel.TextXAlignment = Enum.TextXAlignment.Center
HelpLabel.Parent = ContentArea

-- Status bar
local StatusBar = Instance.new("Frame")
StatusBar.Size = UDim2.new(1, -16, 0, 28)
StatusBar.Position = UDim2.new(0, 8, 1, -32)
StatusBar.BackgroundColor3 = Colors.card
StatusBar.BorderSizePixel = 0
StatusBar.Parent = ContentArea
corner(StatusBar, 8)

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Text = "● Ready"
StatusLabel.TextSize = 11
StatusLabel.Font = Enum.Font.GothamMedium
StatusLabel.TextColor3 = Colors.success
StatusLabel.BackgroundTransparency = 1
StatusLabel.Size = UDim2.new(1, -8, 1, 0)
StatusLabel.Position = UDim2.new(0, 10, 0, 0)
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = StatusBar

-- ══════════════════════════════════════════
--               SIDEBAR TABS
-- ══════════════════════════════════════════

local Tabs = {"Console","Toggles","Info"}
local ActiveTab = "Console"
local TabButtons = {}
local Pages = {}

-- Pages (only Console is real scroll; others are frames)
Pages["Console"] = ContentArea  -- already built

local function makePage(name)
    local f = Instance.new("ScrollingFrame")
    f.Size = UDim2.new(1, -16, 1, -58)
    f.Position = UDim2.new(0, 8, 0, 58)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.ScrollBarThickness = 3
    f.ScrollBarImageColor3 = Colors.accent
    f.CanvasSize = UDim2.new(0,0,0,0)
    f.AutomaticCanvasSize = Enum.AutomaticSize.Y
    f.Visible = false
    f.Parent = ContentArea
    local ul = Instance.new("UIListLayout")
    ul.Padding = UDim.new(0, 6)
    ul.Parent = f
    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, 8)
    p.PaddingLeft = UDim.new(0, 2)
    p.PaddingRight = UDim.new(0, 2)
    p.Parent = f
    Pages[name] = f
    return f
end

local TogglesPage = makePage("Toggles")
local InfoPage    = makePage("Info")

-- sidebar tab buttons
local function makeTabBtn(name, icon)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 38)
    btn.BackgroundColor3 = Colors.card
    btn.BackgroundTransparency = 1
    btn.Text = icon .. "  " .. name
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamMedium
    btn.TextColor3 = Colors.subtext
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.BorderSizePixel = 0
    btn.Parent = Sidebar
    corner(btn, 9)
    TabButtons[name] = btn

    btn.MouseButton1Click:Connect(function()
        ActiveTab = name
        for n, b in pairs(TabButtons) do
            makeTween(b, {BackgroundTransparency = n==name and 0 or 1, TextColor3 = n==name and Colors.accent or Colors.subtext}):Play()
        end
        -- show/hide pages
        for n, pg in pairs(Pages) do
            if n == "Console" then
                local els = {LogScroll, InputFrame, HelpLabel, StatusBar, TitleBar}
                for _, e in ipairs(els) do e.Visible = (name == "Console") end
            else
                pg.Visible = (n == name)
            end
        end
        TitleLabel.Text = name == "Console" and "Command Console" or (name == "Toggles" and "Quick Toggles" or "Info & Credits")
    end)
    return btn
end

local spacer = Instance.new("Frame")
spacer.Size = UDim2.new(1,0,0,8)
spacer.BackgroundTransparency = 1
spacer.Parent = Sidebar

makeTabBtn("Console","⌘")
makeTabBtn("Toggles","⚡")
makeTabBtn("Info","ℹ")

-- activate Console by default
makeTween(TabButtons["Console"], {BackgroundTransparency = 0, TextColor3 = Colors.accent}):Play()

-- ══════════════════════════════════════════
--               LOGGING
-- ══════════════════════════════════════════

local function log(msg, color)
    local row = Instance.new("TextLabel")
    row.Text = "[" .. os.date("%H:%M:%S") .. "]  " .. msg
    row.TextSize = 12
    row.Font = Enum.Font.Code
    row.TextColor3 = color or Colors.text
    row.BackgroundTransparency = 1
    row.Size = UDim2.new(1, 0, 0, 18)
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.TextWrapped = true
    row.AutomaticSize = Enum.AutomaticSize.Y
    row.Parent = LogScroll
    -- scroll to bottom
    task.defer(function()
        LogScroll.CanvasPosition = Vector2.new(0, LogScroll.AbsoluteCanvasSize.Y)
    end)
    StatusLabel.Text = "● " .. msg
    StatusLabel.TextColor3 = color or Colors.success
end

log("CommandHub loaded. Type ;help for commands.", Colors.accent)

-- ══════════════════════════════════════════
--               TOGGLES PAGE
-- ══════════════════════════════════════════

local function makeToggleCard(parent, labelTxt, stateKey, callback)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 46)
    card.BackgroundColor3 = Colors.card
    card.BorderSizePixel = 0
    card.Parent = parent
    corner(card, 10)
    stroke(card, Colors.border, 1)

    local lbl = Instance.new("TextLabel")
    lbl.Text = labelTxt
    lbl.TextSize = 13
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextColor3 = Colors.text
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = card

    local pill = Instance.new("TextButton")
    pill.Size = UDim2.new(0, 44, 0, 22)
    pill.Position = UDim2.new(1, -56, 0.5, -11)
    pill.BackgroundColor3 = State[stateKey] and Colors.accent or Colors.border
    pill.Text = ""
    pill.BorderSizePixel = 0
    pill.Parent = card
    corner(pill, 11)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = State[stateKey] and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)
    knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
    knob.BorderSizePixel = 0
    knob.Parent = pill
    corner(knob, 8)

    pill.MouseButton1Click:Connect(function()
        State[stateKey] = not State[stateKey]
        local on = State[stateKey]
        makeTween(pill, {BackgroundColor3 = on and Colors.accent or Colors.border}):Play()
        makeTween(knob, {Position = on and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)}):Play()
        if callback then callback(on) end
        log(labelTxt .. ": " .. (on and "ON" or "OFF"), on and Colors.success or Colors.danger)
    end)
    return pill
end

makeToggleCard(TogglesPage, "Infinite Yield (Float)",   "infiniteYield",  nil)
makeToggleCard(TogglesPage, "ESP (Player Boxes)",        "espEnabled",     nil)
makeToggleCard(TogglesPage, "Noclip",                    "noclip",         nil)
makeToggleCard(TogglesPage, "Fly",                       "flyEnabled",     nil)
makeToggleCard(TogglesPage, "Infinite Jump",             "infiniteJump",   nil)
makeToggleCard(TogglesPage, "Fullbright",                "fullbright",     nil)
makeToggleCard(TogglesPage, "Anti-AFK",                  "antiAFK",        nil)

-- ══════════════════════════════════════════
--               INFO PAGE
-- ══════════════════════════════════════════

local function infoCard(parent, title, body)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1,0,0,0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = Colors.card
    card.BorderSizePixel = 0
    card.Parent = parent
    corner(card, 10)
    stroke(card, Colors.border,1)
    local p = Instance.new("UIPadding")
    p.PaddingTop=UDim.new(0,10) p.PaddingBottom=UDim.new(0,10)
    p.PaddingLeft=UDim.new(0,12) p.PaddingRight=UDim.new(0,12)
    p.Parent = card
    local ul = Instance.new("UIListLayout")
    ul.Padding = UDim.new(0,4)
    ul.Parent = card
    local t = label(card, title, 13, Colors.accent, Enum.Font.GothamBold)
    t.Size = UDim2.new(1,0,0,18)
    local b = label(card, body, 11, Colors.subtext)
    b.TextWrapped = true
    b.AutomaticSize = Enum.AutomaticSize.Y
    b.Size = UDim2.new(1,0,0,0)
end

infoCard(InfoPage,"normeyAU Premium v1.0","A modern soft-UI command script. Use the console or sidebar toggles.")
infoCard(InfoPage,"Prefix",         "Default prefix is  ;   Change with  ;prefix <char>")
infoCard(InfoPage,"Commands",
[[;help  — list all commands
;speed <n>  — set walk speed
;jump <n>   — set jump power
;fly / ;unfly
;noclip / ;clip
;esp / ;noesp
;inf  — toggle infinite yield
;infjump — toggle infinite jump
;fullbright / ;darkmode
;teleport <player>
;bring <player>
;kill <player>  (local)
;god  — local god mode
;reset
;antiafk
;prefix <char>
;time <0-24>]])
infoCard(InfoPage,"Tips","All toggles can be flipped from the Toggles tab too.")

-- ══════════════════════════════════════════
--               DRAGGING
-- ══════════════════════════════════════════

local dragging, dragStart, startPos
MainFrame.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = i.Position
        startPos = MainFrame.Position
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = i.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                        startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

-- ══════════════════════════════════════════
--               CLOSE / MINIMIZE
-- ══════════════════════════════════════════

local minimised = false
CloseBtn.MouseButton1Click:Connect(function()
    makeTween(MainFrame, {Size = UDim2.new(0,0,0,0), Position = UDim2.new(0.5,0,0.5,0)}, 0.3):Play()
    task.delay(0.35, function() ScreenGui:Destroy() end)
end)
MinBtn.MouseButton1Click:Connect(function()
    minimised = not minimised
    if minimised then
        makeTween(MainFrame, {Size = UDim2.new(0, 140, 0, 50)}, 0.3):Play()
    else
        makeTween(MainFrame, {Size = UDim2.new(0, 480, 0, 540)}, 0.3):Play()
    end
end)

-- ══════════════════════════════════════════
--               FEATURES
-- ══════════════════════════════════════════

-- ── ESP ────────────────────────────────────
local function createESP(player)
    if player == LocalPlayer then return end
    local bill = Instance.new("BillboardGui")
    bill.Name = "ESP_" .. player.Name
    bill.AlwaysOnTop = true
    bill.Size = UDim2.new(0, 80, 0, 26)
    bill.StudsOffset = Vector3.new(0, 3, 0)
    bill.Adornee = nil

    local box = Instance.new("Frame")
    box.Size = UDim2.new(1,0,1,0)
    box.BackgroundColor3 = Color3.fromRGB(0,0,0)
    box.BackgroundTransparency = 0.6
    box.BorderSizePixel = 0
    box.Parent = bill
    stroke(box, Colors.accent, 1.5)

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Text = player.Name
    nameLbl.TextSize = 11
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextColor3 = Colors.accent
    nameLbl.BackgroundTransparency = 1
    nameLbl.Size = UDim2.new(1,0,0.6,0)
    nameLbl.TextXAlignment = Enum.TextXAlignment.Center
    nameLbl.Parent = box

    local distLbl = Instance.new("TextLabel")
    distLbl.Name = "Dist"
    distLbl.Text = "?"
    distLbl.TextSize = 9
    distLbl.Font = Enum.Font.Gotham
    distLbl.TextColor3 = Colors.subtext
    distLbl.BackgroundTransparency = 1
    distLbl.Size = UDim2.new(1,0,0.4,0)
    distLbl.Position = UDim2.new(0,0,0.6,0)
    distLbl.TextXAlignment = Enum.TextXAlignment.Center
    distLbl.Parent = box

    ESPObjects[player] = bill

    local function attach()
        local char = player.Character
        if char then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then bill.Adornee = hrp bill.Parent = hrp end
        end
    end
    attach()
    player.CharacterAdded:Connect(attach)
end

local function removeESP(player)
    if ESPObjects[player] then
        ESPObjects[player]:Destroy()
        ESPObjects[player] = nil
    end
end

local function toggleESP(on)
    State.espEnabled = on
    if on then
        for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
        Players.PlayerAdded:Connect(function(p)
            if State.espEnabled then createESP(p) end
        end)
    else
        for _, p in ipairs(Players:GetPlayers()) do removeESP(p) end
    end
end

-- ESP distance updater
RunService.Heartbeat:Connect(function()
    if not State.espEnabled then return end
    local lchar = LocalPlayer.Character
    local lhrp  = lchar and lchar:FindFirstChild("HumanoidRootPart")
    for player, bill in pairs(ESPObjects) do
        local char = player.Character
        local hrp  = char and char:FindFirstChild("HumanoidRootPart")
        if hrp and lhrp then
            local dist = math.floor((hrp.Position - lhrp.Position).Magnitude)
            bill.Frame.Dist.Text = dist .. " studs"
        end
    end
end)

-- ── Noclip ─────────────────────────────────
RunService.Stepped:Connect(function()
    if not State.noclip then return end
    local char = LocalPlayer.Character
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = false end
    end
end)

-- ── Infinite Yield ─────────────────────────
RunService.Heartbeat:Connect(function()
    if not State.infiniteYield then return end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then hrp.Velocity = Vector3.new(0,0,0) end
    local hum = char and char:FindFirstChild("Humanoid")
    if hum then hum.Sit = false end
end)

-- ── Infinite Jump ──────────────────────────
UserInputService.JumpRequest:Connect(function()
    if not State.infiniteJump then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.FloorMaterial == Enum.Material.Air then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- ── Fullbright ─────────────────────────────
local originalAmbient, originalBrightness
local function setFullbright(on)
    if on then
        originalAmbient    = Lighting.Ambient
        originalBrightness = Lighting.Brightness
        Lighting.Ambient    = Color3.fromRGB(178,178,178)
        Lighting.Brightness = 2
    else
        Lighting.Ambient    = originalAmbient    or Color3.fromRGB(70,70,70)
        Lighting.Brightness = originalBrightness or 1
    end
end

-- ── Anti-AFK ───────────────────────────────
local VirtualUser = game:GetService("VirtualUser")
Players.LocalPlayer.Idled:Connect(function()
    if State.antiAFK then VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end
end)

-- ── Fly ────────────────────────────────────
local function startFly()
    local char = LocalPlayer.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    if not (hrp and hum) then return end
    hum.PlatformStand = true

    flyBodyVelocity = Instance.new("BodyVelocity")
    flyBodyVelocity.Velocity = Vector3.new(0,0,0)
    flyBodyVelocity.MaxForce = Vector3.new(1e5,1e5,1e5)
    flyBodyVelocity.Parent = hrp

    flyBodyGyro = Instance.new("BodyGyro")
    flyBodyGyro.MaxTorque = Vector3.new(1e5,1e5,1e5)
    flyBodyGyro.P = 1e4
    flyBodyGyro.Parent = hrp

    RunService:BindToRenderStep("Fly", 350, function()
        if not State.flyEnabled then return end
        local dir = Vector3.new(0,0,0)
        local cf  = Camera.CFrame
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cf.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cf.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0,1,0) end
        flyBodyVelocity.Velocity = dir.Magnitude > 0 and dir.Unit * State.flySpeed or Vector3.new(0,0,0)
        flyBodyGyro.CFrame = cf
    end)
end

local function stopFly()
    RunService:UnbindFromRenderStep("Fly")
    if flyBodyVelocity then flyBodyVelocity:Destroy() flyBodyVelocity = nil end
    if flyBodyGyro then flyBodyGyro:Destroy() flyBodyGyro = nil end
    local char = LocalPlayer.Character
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.PlatformStand = false end
end

-- ══════════════════════════════════════════
--               COMMAND HANDLER
-- ══════════════════════════════════════════

local Commands = {}

local function getPlayer(name)
    name = name:lower()
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower():sub(1,#name) == name then return p end
    end
end

Commands["help"] = function(_)
    local list = {
        "── Movement ──",
        ";speed <n>      set walk speed",
        ";jump <n>       set jump power",
        ";fly            toggle fly (WASD + Space/Shift)",
        ";unfly          stop flying",
        ";noclip         toggle noclip",
        "── Player ──",
        ";inf            toggle infinite yield",
        ";infjump        toggle infinite jump",
        ";god            local god mode",
        ";ungod          remove god mode",
        ";reset          reset character",
        "── Visual ──",
        ";esp            toggle player ESP",
        ";noesp          disable ESP",
        ";fullbright     max lighting",
        ";darkmode       restore lighting",
        ";time <0-24>    set time of day",
        "── Utility ──",
        ";tp <player>    teleport to player",
        ";bring <player> bring player to you",
        ";antiafk        toggle anti-AFK",
        ";prefix <char>  change prefix",
        ";clear          clear log",
    }
    for _, l in ipairs(list) do log(l, l:sub(1,2)=="──" and Colors.accent or Colors.text) end
end

Commands["speed"] = function(args)
    local n = tonumber(args[1])
    if not n then log("Usage: ;speed <number>", Colors.danger) return end
    State.walkSpeed = n
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = n end
    log("Speed set to " .. n, Colors.success)
end

Commands["jump"] = function(args)
    local n = tonumber(args[1])
    if not n then log("Usage: ;jump <number>", Colors.danger) return end
    State.jumpPower = n
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.JumpPower = n end
    log("Jump power set to " .. n, Colors.success)
end

Commands["fly"] = function(_)
    State.flyEnabled = true
    startFly()
    log("Fly enabled — WASD to move, Space/Shift for up/down", Colors.success)
end

Commands["unfly"] = function(_)
    State.flyEnabled = false
    stopFly()
    log("Fly disabled", Colors.danger)
end

Commands["flyspeed"] = function(args)
    local n = tonumber(args[1])
    if not n then log("Usage: ;flyspeed <number>", Colors.danger) return end
    State.flySpeed = n
    log("Fly speed set to " .. n, Colors.success)
end

Commands["noclip"] = function(_)
    State.noclip = not State.noclip
    log("Noclip: " .. (State.noclip and "ON" or "OFF"), State.noclip and Colors.success or Colors.danger)
end

Commands["clip"] = function(_)
    State.noclip = false
    log("Noclip disabled", Colors.danger)
end

Commands["inf"] = function(_)
    State.infiniteYield = not State.infiniteYield
    log("Infinite Yield: " .. (State.infiniteYield and "ON" or "OFF"),
        State.infiniteYield and Colors.success or Colors.danger)
end

Commands["infjump"] = function(_)
    State.infiniteJump = not State.infiniteJump
    log("Infinite Jump: " .. (State.infiniteJump and "ON" or "OFF"),
        State.infiniteJump and Colors.success or Colors.danger)
end

Commands["god"] = function(_)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.MaxHealth = math.huge hum.Health = math.huge end
    log("God mode ON", Colors.success)
end

Commands["ungod"] = function(_)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.MaxHealth = 100 hum.Health = 100 end
    log("God mode OFF", Colors.danger)
end

Commands["reset"] = function(_)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.Health = 0 end
    log("Character reset", Colors.danger)
end

Commands["esp"] = function(_)
    toggleESP(true)
    log("ESP enabled", Colors.success)
end

Commands["noesp"] = function(_)
    toggleESP(false)
    log("ESP disabled", Colors.danger)
end

Commands["fullbright"] = function(_)
    State.fullbright = true
    setFullbright(true)
    log("Fullbright ON", Colors.success)
end

Commands["darkmode"] = function(_)
    State.fullbright = false
    setFullbright(false)
    log("Lighting restored", Colors.subtext)
end

Commands["time"] = function(args)
    local n = tonumber(args[1])
    if not n then log("Usage: ;time <0-24>", Colors.danger) return end
    Lighting.TimeOfDay = string.format("%02d:00:00", math.clamp(n, 0, 24))
    log("Time set to " .. n .. ":00", Colors.success)
end

Commands["tp"] = function(args)
    local target = getPlayer(args[1] or "")
    if not target then log("Player not found: " .. (args[1] or "?"), Colors.danger) return end
    local char  = LocalPlayer.Character
    local tchar = target.Character
    local hrp   = char   and char:FindFirstChild("HumanoidRootPart")
    local thrp  = tchar  and tchar:FindFirstChild("HumanoidRootPart")
    if hrp and thrp then
        hrp.CFrame = thrp.CFrame + Vector3.new(0,3,0)
        log("Teleported to " .. target.Name, Colors.success)
    else
        log("Cannot find target character", Colors.danger)
    end
end

Commands["bring"] = function(args)
    local target = getPlayer(args[1] or "")
    if not target then log("Player not found", Colors.danger) return end
    local char  = LocalPlayer.Character
    local tchar = target.Character
    local hrp   = char  and char:FindFirstChild("HumanoidRootPart")
    local thrp  = tchar and tchar:FindFirstChild("HumanoidRootPart")
    if hrp and thrp then
        thrp.CFrame = hrp.CFrame + Vector3.new(0,3,0)
        log("Brought " .. target.Name, Colors.success)
    else
        log("Cannot find target character", Colors.danger)
    end
end

Commands["antiafk"] = function(_)
    State.antiAFK = not State.antiAFK
    log("Anti-AFK: " .. (State.antiAFK and "ON" or "OFF"),
        State.antiAFK and Colors.success or Colors.danger)
end

Commands["prefix"] = function(args)
    if args[1] and #args[1] == 1 then
        State.prefix = args[1]
        HelpLabel.Text = "Prefix: " .. State.prefix .. "   |   type " .. State.prefix .. "help for all commands"
        log("Prefix changed to: " .. State.prefix, Colors.accent)
    else
        log("Usage: ;prefix <single char>", Colors.danger)
    end
end

Commands["clear"] = function(_)
    for _, c in ipairs(LogScroll:GetChildren()) do
        if c:IsA("TextLabel") then c:Destroy() end
    end
    log("Log cleared", Colors.subtext)
end

-- ── Execute command ─────────────────────────
local function runCommand(raw)
    raw = raw:match("^%s*(.-)%s*$")
    if raw == "" then return end
    if raw:sub(1,1) ~= State.prefix then
        log("Unknown input (missing prefix '" .. State.prefix .. "')", Colors.danger)
        return
    end
    local parts = {}
    for w in raw:sub(2):gmatch("%S+") do parts[#parts+1] = w end
    local cmd = (parts[1] or ""):lower()
    table.remove(parts,1)
    if Commands[cmd] then
        Commands[cmd](parts)
    else
        log("Unknown command: " .. cmd .. "  (type ;help)", Colors.danger)
    end
end

InputBox.FocusLost:Connect(function(enter)
    if enter then
        local txt = InputBox.Text
        InputBox.Text = ""
        runCommand(txt)
    end
end)

SendBtn.MouseButton1Click:Connect(function()
    local txt = InputBox.Text
    InputBox.Text = ""
    runCommand(txt)
end)

-- Hover glow on send button
SendBtn.MouseEnter:Connect(function()
    makeTween(SendBtn, {BackgroundColor3 = Colors.accentSoft}):Play()
end)
SendBtn.MouseLeave:Connect(function()
    makeTween(SendBtn, {BackgroundColor3 = Colors.accent}):Play()
end)

-- ══════════════════════════════════════════
--          KEYBIND: Insert = toggle GUI
-- ══════════════════════════════════════════
UserInputService.InputBegan:Connect(function(i, gpe)
    if gpe then return end
    if i.KeyCode == Enum.KeyCode.Insert then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

-- ══════════════════════════════════════════
--          Respawn: reapply settings
-- ══════════════════════════════════════════
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    local hum = char:WaitForChild("Humanoid", 5)
    if hum then
        hum.WalkSpeed = State.walkSpeed
        hum.JumpPower = State.jumpPower
    end
    if State.flyEnabled then startFly() end
    if State.fullbright then setFullbright(true) end
    log("Character respawned — settings reapplied", Colors.accent)
end)

log("Press [Insert] to toggle UI visibility.", Colors.subtext)
log("Ready. Type " .. State.prefix .. "help to list all commands.", Colors.success)
