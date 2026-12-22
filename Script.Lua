-- ============================================================
-- [destroyerr666 Advanced Code Creator]
-- MOON v14 — 360 SPIN + ESP VISIBILITY COLORS + OPTIMIZED
-- ============================================================

-- ======================== SERVICES ========================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local LocalPlayer = Players.LocalPlayer

-- ======================== INIT ========================
local function getGuiParent()
    local ok, hui = pcall(function() return gethui() end)
    if ok and hui then return hui end
    return game:GetService("CoreGui")
end

local hasDrawing = false
if Drawing then
    hasDrawing = pcall(function() local t = Drawing.new("Line"); t:Remove() end)
end

local hasFileIO = (type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function")
local hasHook = (type(hookmetamethod) == "function" and type(getnamecallmethod) == "function")
local hasCheckCaller = (type(checkcaller) == "function")
local hasNewcclosure = (type(newcclosure) == "function")
local hasMouse1Click = (type(mouse1click) == "function")
local wrap = hasNewcclosure and newcclosure or function(f) return f end

-- ======================== CONFIG ========================
local Config = {
    ESP = {
        Enabled = false, Highlight = true, Name = true, Distance = true, Health = true,
        TeamCheck = false, MaxDistance = 500,
        HighlightColor = Color3.fromRGB(130, 80, 255),
        OutlineColor = Color3.fromRGB(200, 160, 255),
        HealthBorderColor = Color3.fromRGB(15, 15, 20),
        VisibilityCheck = false,
        VisibleColor = Color3.fromRGB(0, 255, 100),
        NotVisibleColor = Color3.fromRGB(255, 60, 60),
    },
    Aimbot = {
        Enabled = false, FOV = 400, FOVShape = "Circle", Smoothness = 0.15,
        AimMode = "Always", TargetPart = "Head",
        TeamCheck = false, WallCheck = false, MaxDistance = 500,
        FOVColor = Color3.fromRGB(130, 80, 255),
    },
    SilentAim = {
        Enabled = false, Mode = "On Shoot", RayMethod = "Auto",
        FOV = 400, TargetPart = "Head",
        TeamCheck = false, WallCheck = false, MaxDistance = 500,
        AutoFireDelay = 0.15, HitChance = 100,
        Prediction = false, PredictionAmount = 0.165,
        FOVColor = Color3.fromRGB(0, 200, 255),
    },
    Extra = {
        AntiAFK = false,
        Spin = false,
        SpinSpeed = 720,
        ESPKeybind = Enum.KeyCode.RightShift,
        AimbotKeybind = Enum.KeyCode.LeftAlt,
        SilentKeybind = Enum.KeyCode.RightControl,
        SpinKeybind = Enum.KeyCode.X,
    },
    Menu = { Position = UDim2.new(0, 20, 0, 100), Size = UDim2.new(0, 430, 0, 500) }
}

local PRESET_COLORS = {
    { name = "Purple", color = Color3.fromRGB(130, 80, 255) },
    { name = "Red", color = Color3.fromRGB(255, 60, 60) },
    { name = "Cyan", color = Color3.fromRGB(0, 200, 255) },
    { name = "Green", color = Color3.fromRGB(0, 255, 100) },
    { name = "Yellow", color = Color3.fromRGB(255, 220, 0) },
    { name = "Pink", color = Color3.fromRGB(255, 100, 200) },
    { name = "White", color = Color3.fromRGB(255, 255, 255) },
    { name = "Orange", color = Color3.fromRGB(255, 150, 50) },
}

-- ======================== PERFORMANCE ========================
local ESP_UPDATE_INTERVAL = 1 / 8
local AIMBOT_TARGET_INTERVAL = 1 / 20
local SILENT_CACHE_INTERVAL = 1 / 20
local FOV_INTERVAL = 1 / 30
local VIS_CHECK_INTERVAL = 0.2           -- 5 Hz LOS check
local AUTO_FIRE_CHECK = 0.05
local FOV_REFERENCE_HEIGHT = 1080

-- ======================== CLEANUP ========================
pcall(function()
    local gp = getGuiParent()
    local old = gp:FindFirstChild("MoonAimbotMenu")
    if old then old:Destroy() end
end)

-- ======================== GUI ========================
local guiParent = getGuiParent()

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MoonAimbotMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = guiParent

local Orb = Instance.new("Frame")
Orb.Size = UDim2.new(0, 280, 0, 280)
Orb.Position = UDim2.new(0.5, -140, 0.5, -140)
Orb.BackgroundColor3 = Color3.fromRGB(130, 80, 255)
Orb.BackgroundTransparency = 0.82
Orb.BorderSizePixel = 0
Orb.ZIndex = 0
Orb.Parent = ScreenGui
Instance.new("UICorner", Orb).CornerRadius = UDim.new(1, 0)

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = Config.Menu.Size
MainFrame.Position = Config.Menu.Position
MainFrame.BackgroundColor3 = Color3.fromRGB(16, 14, 26)
MainFrame.BackgroundTransparency = 0.12
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 16)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(130, 80, 255)
MainStroke.Thickness = 1.2
MainStroke.Transparency = 0.55
MainStroke.Parent = MainFrame

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 44)
TitleBar.BackgroundTransparency = 1
TitleBar.Parent = MainFrame

local TitleIcon = Instance.new("TextLabel")
TitleIcon.Size = UDim2.new(0, 26, 0, 26)
TitleIcon.Position = UDim2.new(0, 12, 0.5, -13)
TitleIcon.BackgroundTransparency = 1
TitleIcon.Text = "🌙"
TitleIcon.TextSize = 18
TitleIcon.Parent = TitleBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -100, 1, 0)
TitleLabel.Position = UDim2.new(0, 42, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "MOON v14"
TitleLabel.TextColor3 = Color3.fromRGB(235, 225, 255)
TitleLabel.TextSize = 15
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -38, 0.5, -14)
CloseBtn.BackgroundColor3 = Color3.fromRGB(40, 35, 60)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(230, 220, 255)
CloseBtn.TextSize = 13
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.AutoButtonColor = false
CloseBtn.Parent = TitleBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)

-- SIDEBAR
local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 108, 1, -56)
Sidebar.Position = UDim2.new(0, 8, 0, 48)
Sidebar.BackgroundColor3 = Color3.fromRGB(22, 20, 34)
Sidebar.BackgroundTransparency = 0.35
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 12)

local SidebarStroke = Instance.new("UIStroke")
SidebarStroke.Color = Color3.fromRGB(130, 80, 255)
SidebarStroke.Thickness = 1
SidebarStroke.Transparency = 0.7
SidebarStroke.Parent = Sidebar

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding = UDim.new(0, 4)
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
SidebarLayout.VerticalAlignment = Enum.VerticalAlignment.Top
SidebarLayout.Parent = Sidebar

local SidebarPadding = Instance.new("UIPadding")
SidebarPadding.PaddingTop = UDim.new(0, 8)
SidebarPadding.PaddingLeft = UDim.new(0, 6)
SidebarPadding.PaddingRight = UDim.new(0, 6)
SidebarPadding.Parent = Sidebar

-- CONTENT AREA
local ContentArea = Instance.new("Frame")
ContentArea.Name = "ContentArea"
ContentArea.Size = UDim2.new(1, -128, 1, -56)
ContentArea.Position = UDim2.new(0, 120, 0, 48)
ContentArea.BackgroundColor3 = Color3.fromRGB(22, 20, 34)
ContentArea.BackgroundTransparency = 0.5
ContentArea.BorderSizePixel = 0
ContentArea.Parent = MainFrame
Instance.new("UICorner", ContentArea).CornerRadius = UDim.new(0, 12)

local ContentStroke = Instance.new("UIStroke")
ContentStroke.Color = Color3.fromRGB(130, 80, 255)
ContentStroke.Thickness = 1
ContentStroke.Transparency = 0.75
ContentStroke.Parent = ContentArea

-- TABS
local tabs = {}
local function createTab(tabName, icon, order)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 38)
    button.BackgroundColor3 = Color3.fromRGB(30, 28, 44)
    button.BackgroundTransparency = 0.35
    button.Text = icon .. "  " .. tabName
    button.TextColor3 = Color3.fromRGB(180, 170, 210)
    button.TextSize = 11
    button.Font = Enum.Font.GothamBold
    button.AutoButtonColor = false
    button.LayoutOrder = order
    button.Parent = Sidebar
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)

    local content = Instance.new("ScrollingFrame")
    content.Size = UDim2.new(1, -16, 1, -16)
    content.Position = UDim2.new(0, 8, 0, 8)
    content.BackgroundTransparency = 1
    content.BorderSizePixel = 0
    content.ScrollBarThickness = 3
    content.ScrollBarImageColor3 = Color3.fromRGB(130, 80, 255)
    content.CanvasSize = UDim2.new(0, 0, 0, 0)
    content.AutomaticCanvasSize = Enum.AutomaticSize.Y
    content.Visible = false
    content.Parent = ContentArea

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 6)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = content

    tabs[tabName] = { button = button, content = content }

    button.MouseButton1Click:Connect(function()
        for _, t in pairs(tabs) do
            t.content.Visible = false
            t.button.BackgroundColor3 = Color3.fromRGB(30, 28, 44)
            t.button.TextColor3 = Color3.fromRGB(180, 170, 210)
        end
        content.Visible = true
        button.BackgroundColor3 = Color3.fromRGB(130, 80, 255)
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
    end)
    return content
end

local aimbotTab = createTab("Aimbot", "🎯", 1)
local silentTab = createTab("Silent", "🎯", 2)
local espTab = createTab("ESP", "👁", 3)
local colorTab = createTab("Renk", "🎨", 4)
local settingsTab = createTab("Config", "⚙", 5)
local infoTab = createTab("Info", "ℹ", 6)

tabs["Aimbot"].content.Visible = true
tabs["Aimbot"].button.BackgroundColor3 = Color3.fromRGB(130, 80, 255)
tabs["Aimbot"].button.TextColor3 = Color3.fromRGB(255, 255, 255)

-- TOGGLE BTN
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 96, 0, 36)
ToggleBtn.Position = UDim2.new(0.5, -48, 0, 40)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(22, 20, 34)
ToggleBtn.BackgroundTransparency = 0.08
ToggleBtn.Text = "🌙 MENU"
ToggleBtn.TextColor3 = Color3.fromRGB(200, 170, 255)
ToggleBtn.TextSize = 13
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.BorderSizePixel = 0
ToggleBtn.AutoButtonColor = false
ToggleBtn.Visible = false
ToggleBtn.Parent = ScreenGui
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = Color3.fromRGB(130, 80, 255)
ToggleStroke.Thickness = 1.2
ToggleStroke.Transparency = 0.5
ToggleStroke.Parent = ToggleBtn

-- FPS/MS
local InfoPanel = Instance.new("Frame")
InfoPanel.Size = UDim2.new(0, 180, 0, 30)
InfoPanel.Position = UDim2.new(1, -190, 0, 10)
InfoPanel.BackgroundColor3 = Color3.fromRGB(16, 14, 26)
InfoPanel.BackgroundTransparency = 0.25
InfoPanel.BorderSizePixel = 0
InfoPanel.Parent = ScreenGui
Instance.new("UICorner", InfoPanel).CornerRadius = UDim.new(0, 8)

local InfoLabel = Instance.new("TextLabel")
InfoLabel.Size = UDim2.new(1, -10, 1, 0)
InfoLabel.Position = UDim2.new(0, 5, 0, 0)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Text = "FPS: -- | MS: --"
InfoLabel.TextColor3 = Color3.fromRGB(200, 170, 255)
InfoLabel.TextSize = 13
InfoLabel.Font = Enum.Font.GothamBold
InfoLabel.TextXAlignment = Enum.TextXAlignment.Center
InfoLabel.Parent = InfoPanel

-- ======================== UI HELPERS ========================
local toggleSetters = {}
local sliderSetters = {}
local dropdownSetters = {}
local colorSetters = {}

local function MakeSection(parent, text)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, 26)
    Frame.BackgroundTransparency = 1
    Frame.LayoutOrder = #parent:GetChildren()
    Frame.Parent = parent

    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.new(0, 3, 1, -6)
    Bar.Position = UDim2.new(0, 4, 0, 3)
    Bar.BackgroundColor3 = Color3.fromRGB(130, 80, 255)
    Bar.BorderSizePixel = 0
    Bar.Parent = Frame
    Instance.new("UICorner", Bar).CornerRadius = UDim.new(1, 0)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -16, 1, 0)
    Label.Position = UDim2.new(0, 14, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(150, 120, 240)
    Label.TextSize = 11
    Label.Font = Enum.Font.GothamBold
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame
    return Frame
end

local function MakeItem(parent, name, description, default, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, description and 52 or 32)
    Frame.BackgroundColor3 = Color3.fromRGB(22, 20, 34)
    Frame.BackgroundTransparency = 0.35
    Frame.BorderSizePixel = 0
    Frame.Parent = parent
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 8)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -50, 0, 20)
    Label.Position = UDim2.new(0, 12, 0, 6)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(225, 220, 240)
    Label.TextSize = 12
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    if description then
        local desc = Instance.new("TextLabel")
        desc.Size = UDim2.new(1, -50, 0, 16)
        desc.Position = UDim2.new(0, 12, 0, 28)
        desc.BackgroundTransparency = 1
        desc.Text = description
        desc.TextColor3 = Color3.fromRGB(130, 125, 160)
        desc.TextSize = 9
        desc.Font = Enum.Font.Gotham
        desc.TextXAlignment = Enum.TextXAlignment.Left
        desc.TextWrapped = true
        desc.Parent = Frame
    end

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0, 34, 0, 18)
    Btn.Position = UDim2.new(1, -42, 0, 7)
    Btn.BackgroundColor3 = default and Color3.fromRGB(130, 80, 255) or Color3.fromRGB(48, 44, 66)
    Btn.Text = ""
    Btn.AutoButtonColor = false
    Btn.Parent = Frame
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(1, 0)

    local Dot = Instance.new("Frame")
    Dot.Size = UDim2.new(0, 14, 0, 14)
    Dot.Position = default and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
    Dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Dot.BorderSizePixel = 0
    Dot.Parent = Btn
    Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

    local state = default
    local function refresh()
        Btn.BackgroundColor3 = state and Color3.fromRGB(130, 80, 255) or Color3.fromRGB(48, 44, 66)
        Dot.Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
    end
    local function setState(newState)
        state = newState
        refresh()
        if callback then callback(state) end
    end
    toggleSetters[name] = setState
    Btn.MouseButton1Click:Connect(function() setState(not state) end)
    return Frame
end

local function MakeSlider(parent, name, description, min, max, default, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, description and 62 or 44)
    Frame.BackgroundColor3 = Color3.fromRGB(22, 20, 34)
    Frame.BackgroundTransparency = 0.35
    Frame.BorderSizePixel = 0
    Frame.Parent = parent
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 8)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -20, 0, 18)
    Label.Position = UDim2.new(0, 12, 0, 4)
    Label.BackgroundTransparency = 1
    Label.Text = name .. ": " .. tostring(default)
    Label.TextColor3 = Color3.fromRGB(225, 220, 240)
    Label.TextSize = 11
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.new(1, -24, 0, 5)
    Bar.Position = UDim2.new(0, 12, 0, 26)
    Bar.BackgroundColor3 = Color3.fromRGB(48, 44, 66)
    Bar.BorderSizePixel = 0
    Bar.Parent = Frame
    Instance.new("UICorner", Bar).CornerRadius = UDim.new(1, 0)

    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    Fill.BackgroundColor3 = Color3.fromRGB(130, 80, 255)
    Fill.BorderSizePixel = 0
    Fill.Parent = Bar
    Instance.new("UICorner", Fill).CornerRadius = UDim.new(1, 0)

    if description then
        local desc = Instance.new("TextLabel")
        desc.Size = UDim2.new(1, -24, 0, 14)
        desc.Position = UDim2.new(0, 12, 0, 36)
        desc.BackgroundTransparency = 1
        desc.Text = description
        desc.TextColor3 = Color3.fromRGB(130, 125, 160)
        desc.TextSize = 9
        desc.Font = Enum.Font.Gotham
        desc.TextXAlignment = Enum.TextXAlignment.Left
        desc.Parent = Frame
    end

    local dragging = false
    local function setValByValue(value)
        local rel = math.clamp((value - min) / (max - min), 0, 1)
        Fill.Size = UDim2.new(rel, 0, 1, 0)
        Label.Text = name .. ": " .. tostring(value)
        if callback then callback(value) end
    end
    local function setVal(x)
        local rel = math.clamp((x - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)
        local value = math.floor(min + (max - min) * rel + 0.5)
        setValByValue(value)
    end
    sliderSetters[name] = setValByValue

    Bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setVal(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setVal(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    return Frame
end

local function MakeDropdown(parent, name, description, options, default, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, description and 52 or 36)
    Frame.BackgroundColor3 = Color3.fromRGB(22, 20, 34)
    Frame.BackgroundTransparency = 0.35
    Frame.BorderSizePixel = 0
    Frame.Parent = parent
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 8)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -100, 0, 20)
    Label.Position = UDim2.new(0, 12, 0, 6)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(225, 220, 240)
    Label.TextSize = 12
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    if description then
        local desc = Instance.new("TextLabel")
        desc.Size = UDim2.new(1, -100, 0, 16)
        desc.Position = UDim2.new(0, 12, 0, 30)
        desc.BackgroundTransparency = 1
        desc.Text = description
        desc.TextColor3 = Color3.fromRGB(130, 125, 160)
        desc.TextSize = 9
        desc.Font = Enum.Font.Gotham
        desc.TextXAlignment = Enum.TextXAlignment.Left
        desc.TextWrapped = true
        desc.Parent = Frame
    end

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0, 86, 0, 22)
    Btn.Position = UDim2.new(1, -92, 0, 7)
    Btn.BackgroundColor3 = Color3.fromRGB(130, 80, 255)
    Btn.Text = default
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.TextSize = 11
    Btn.Font = Enum.Font.GothamBold
    Btn.AutoButtonColor = false
    Btn.Parent = Frame
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)

    local idx = 1
    for i, opt in ipairs(options) do
        if opt == default then idx = i break end
    end
    local function setByValue(value)
        for i, opt in ipairs(options) do
            if opt == value then
                idx = i
                Btn.Text = value
                if callback then callback(value) end
                break
            end
        end
    end
    dropdownSetters[name] = setByValue

    Btn.MouseButton1Click:Connect(function()
        idx = (idx % #options) + 1
        Btn.Text = options[idx]
        if callback then callback(options[idx]) end
    end)
    return Frame
end

-- COLOR PICKER (with hex input)
local function MakeColorPicker(parent, name, defaultColor, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, 54)
    Frame.BackgroundColor3 = Color3.fromRGB(22, 20, 34)
    Frame.BackgroundTransparency = 0.35
    Frame.BorderSizePixel = 0
    Frame.Parent = parent
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 8)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -80, 0, 18)
    Label.Position = UDim2.new(0, 12, 0, 4)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(225, 220, 240)
    Label.TextSize = 11
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local currentColor = defaultColor

    -- Hex input
    local hexBox = Instance.new("TextBox")
    hexBox.Size = UDim2.new(0, 62, 0, 18)
    hexBox.Position = UDim2.new(1, -74, 0, 3)
    hexBox.BackgroundColor3 = Color3.fromRGB(30, 28, 44)
    hexBox.Text = "#" .. defaultColor:ToHex()
    hexBox.TextColor3 = Color3.fromRGB(220, 220, 240)
    hexBox.TextSize = 10
    hexBox.Font = Enum.Font.GothamBold
    hexBox.ClearTextOnFocus = false
    hexBox.Parent = Frame
    Instance.new("UICorner", hexBox).CornerRadius = UDim.new(0, 4)

    local colorRow = Instance.new("Frame")
    colorRow.Size = UDim2.new(1, -24, 0, 20)
    colorRow.Position = UDim2.new(0, 12, 0, 26)
    colorRow.BackgroundTransparency = 1
    colorRow.Parent = Frame

    local rowLayout = Instance.new("UIListLayout")
    rowLayout.FillDirection = Enum.FillDirection.Horizontal
    rowLayout.Padding = UDim.new(0, 4)
    rowLayout.Parent = colorRow

    local function applyColor(c)
        currentColor = c
        hexBox.Text = "#" .. c:ToHex()
        if callback then callback(c) end
    end

    for _, preset in ipairs(PRESET_COLORS) do
        local swatch = Instance.new("TextButton")
        swatch.Size = UDim2.new(0, 16, 0, 16)
        swatch.BackgroundColor3 = preset.color
        swatch.Text = ""
        swatch.AutoButtonColor = false
        swatch.Parent = colorRow
        Instance.new("UICorner", swatch).CornerRadius = UDim.new(1, 0)
        swatch.MouseButton1Click:Connect(function() applyColor(preset.color) end)
    end

    hexBox.FocusLost:Connect(function()
        local hex = hexBox.Text:gsub("#", "")
        if #hex == 6 and hex:match("^%x+$") then
            local ok, c = pcall(function() return Color3.fromHex(hex) end)
            if ok then
                applyColor(c)
            else
                hexBox.Text = "#" .. currentColor:ToHex()
            end
        else
            hexBox.Text = "#" .. currentColor:ToHex()
        end
    end)

    colorSetters[name] = applyColor
    return Frame
end

local function MakeButton(parent, text, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 32)
    Btn.BackgroundColor3 = Color3.fromRGB(48, 40, 90)
    Btn.Text = text
    Btn.TextColor3 = Color3.fromRGB(235, 225, 255)
    Btn.TextSize = 12
    Btn.Font = Enum.Font.GothamBold
    Btn.AutoButtonColor = false
    Btn.LayoutOrder = #parent:GetChildren()
    Btn.Parent = parent
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)
    Btn.MouseButton1Click:Connect(function()
        Btn.BackgroundColor3 = Color3.fromRGB(130, 80, 255)
        task.wait(0.15)
        Btn.BackgroundColor3 = Color3.fromRGB(48, 40, 90)
        callback()
    end)
    return Btn
end

-- KEYBIND
local capturingKeybind = nil
UserInputService.InputBegan:Connect(function(input)
    if capturingKeybind and input.UserInputType == Enum.UserInputType.Keyboard then
        local cb = capturingKeybind.callback
        capturingKeybind = nil
        cb(input.KeyCode)
    end
end)

local function MakeKeybind(parent, name, defaultKey, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, 36)
    Frame.BackgroundColor3 = Color3.fromRGB(22, 20, 34)
    Frame.BackgroundTransparency = 0.35
    Frame.BorderSizePixel = 0
    Frame.Parent = parent
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 8)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -100, 1, 0)
    Label.Position = UDim2.new(0, 12, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(225, 220, 240)
    Label.TextSize = 12
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0, 86, 0, 22)
    Btn.Position = UDim2.new(1, -92, 0.5, -11)
    Btn.BackgroundColor3 = Color3.fromRGB(70, 55, 120)
    Btn.Text = defaultKey.Name
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.TextSize = 11
    Btn.Font = Enum.Font.GothamBold
    Btn.AutoButtonColor = false
    Btn.Parent = Frame
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)

    Btn.MouseButton1Click:Connect(function()
        Btn.Text = "Press..."
        Btn.BackgroundColor3 = Color3.fromRGB(180, 60, 180)
        capturingKeybind = {
            callback = function(kc)
                Btn.Text = kc.Name
                Btn.BackgroundColor3 = Color3.fromRGB(70, 55, 120)
                callback(kc)
            end
        }
    end)
    return Btn
end

-- ======================== TAB CONTENT ========================
MakeSection(aimbotTab, "CAMERA AIMBOT")
MakeItem(aimbotTab, "Aimbot Enabled", "Kamerayı hedefe yumuşakça döndürür", Config.Aimbot.Enabled, function(v) Config.Aimbot.Enabled = v end)
MakeSlider(aimbotTab, "FOV", "Kamera aimbot hedef arama yarıçapı", 20, 1500, Config.Aimbot.FOV, function(v) Config.Aimbot.FOV = v end)
MakeSlider(aimbotTab, "Smoothness %", "Kamera dönüş hızı (düşük=hızlı)", 1, 100, math.floor(Config.Aimbot.Smoothness * 100), function(v) Config.Aimbot.Smoothness = v / 100 end)
MakeDropdown(aimbotTab, "Aim Mode", "Her zaman veya sağ tıkta çalış", {"Always", "Hold RMB"}, Config.Aimbot.AimMode, function(v) Config.Aimbot.AimMode = v end)
MakeDropdown(aimbotTab, "Target Part", "Nişan alınacak vücut bölgesi", {"Head", "Torso", "Closest"}, Config.Aimbot.TargetPart, function(v) Config.Aimbot.TargetPart = v end)
MakeDropdown(aimbotTab, "FOV Shape", "Görsel FOV çerçeve şekli", {"Circle", "Square"}, Config.Aimbot.FOVShape, function(v) Config.Aimbot.FOVShape = v end)
MakeItem(aimbotTab, "Team Check", "Aynı takımdakileri hedef almaz", Config.Aimbot.TeamCheck, function(v) Config.Aimbot.TeamCheck = v end)
MakeItem(aimbotTab, "Wall Check", "Duvar arkasındakileri görmez", Config.Aimbot.WallCheck, function(v) Config.Aimbot.WallCheck = v end)
MakeSlider(aimbotTab, "Max Distance", "Hedef arama maksimum mesafe", 100, 5000, Config.Aimbot.MaxDistance, function(v) Config.Aimbot.MaxDistance = v end)

MakeSection(silentTab, "SILENT AIM (PC)")
MakeItem(silentTab, "Silent Aim Enabled", "Mermiyi hedefe yönlendirir", Config.SilentAim.Enabled, function(v) Config.SilentAim.Enabled = v end)
MakeDropdown(silentTab, "Mode", "On Shoot: ateş et, mermi hedefe gider", {"On Shoot", "Auto"}, Config.SilentAim.Mode, function(v) Config.SilentAim.Mode = v end)
MakeDropdown(silentTab, "Ray Method", "Oyunun kullandığı raycast API", {"Auto", "Raycast", "FindPartOnRay", "FindPartOnRayWithIgnoreList", "FindPartOnRayWithWhitelist", "Mouse.Hit", "ViewportPointToRay"}, Config.SilentAim.RayMethod, function(v) Config.SilentAim.RayMethod = v end)
MakeDropdown(silentTab, "Target Part", "Merminin yönlendirileceği bölge", {"Head", "Torso", "Closest"}, Config.SilentAim.TargetPart, function(v) Config.SilentAim.TargetPart = v end)
MakeSlider(silentTab, "Silent FOV", "Hedef arama yarıçapı", 20, 1500, Config.SilentAim.FOV, function(v) Config.SilentAim.FOV = v end)
MakeItem(silentTab, "Team Check", "Takım arkadaşlarını atla", Config.SilentAim.TeamCheck, function(v) Config.SilentAim.TeamCheck = v end)
MakeItem(silentTab, "Wall Check", "Duvar arkasındakileri atla", Config.SilentAim.WallCheck, function(v) Config.SilentAim.WallCheck = v end)
MakeSlider(silentTab, "Max Distance", "Maksimum hedef mesafesi", 100, 5000, Config.SilentAim.MaxDistance, function(v) Config.SilentAim.MaxDistance = v end)
MakeSlider(silentTab, "Auto Fire Delay", "Auto modda atış aralığı (ms)", 100, 1000, math.floor(Config.SilentAim.AutoFireDelay * 1000), function(v) Config.SilentAim.AutoFireDelay = v / 1000 end)
MakeSlider(silentTab, "Hit Chance %", "İsabet olasılığı (100=her zaman)", 0, 100, Config.SilentAim.HitChance, function(v) Config.SilentAim.HitChance = v end)
MakeItem(silentTab, "Prediction", "Hareketli hedefe önceden nişan al", Config.SilentAim.Prediction, function(v) Config.SilentAim.Prediction = v end)
MakeSlider(silentTab, "Prediction Amount", "Prediction çarpanı x100", 0, 100, math.floor(Config.SilentAim.PredictionAmount * 100), function(v) Config.SilentAim.PredictionAmount = v / 100 end)

MakeSection(espTab, "ESP (HIGHLIGHT)")
MakeItem(espTab, "ESP Enabled", "Tüm ESP özelliklerini aç/kapat", Config.ESP.Enabled, function(v) Config.ESP.Enabled = v end)
MakeItem(espTab, "Highlight", "Karakterin etrafında renkli glow", Config.ESP.Highlight, function(v) Config.ESP.Highlight = v end)
MakeItem(espTab, "Visibility Check", "Duvar arkası kırmızı, görünür yeşil", Config.ESP.VisibilityCheck, function(v) Config.ESP.VisibilityCheck = v end)
MakeItem(espTab, "Name", "Oyuncu ismini göster", Config.ESP.Name, function(v) Config.ESP.Name = v end)
MakeItem(espTab, "Distance", "Oyuncuya olan mesafeyi göster", Config.ESP.Distance, function(v) Config.ESP.Distance = v end)
MakeItem(espTab, "Health Bar (side)", "Gövdenin yanında ince dikey can barı", Config.ESP.Health, function(v) Config.ESP.Health = v end)
MakeItem(espTab, "Team Check", "Takım arkadaşlarını gizle", Config.ESP.TeamCheck, function(v) Config.ESP.TeamCheck = v end)
MakeSlider(espTab, "Max Distance", "ESP gösterim mesafesi", 100, 5000, Config.ESP.MaxDistance, function(v) Config.ESP.MaxDistance = v end)

MakeSection(colorTab, "FOV RENKLERİ")
MakeColorPicker(colorTab, "Aimbot FOV", Config.Aimbot.FOVColor, function(c) Config.Aimbot.FOVColor = c end)
MakeColorPicker(colorTab, "Silent FOV", Config.SilentAim.FOVColor, function(c) Config.SilentAim.FOVColor = c end)

MakeSection(colorTab, "ESP RENKLERİ")
MakeColorPicker(colorTab, "Highlight Fill", Config.ESP.HighlightColor, function(c) Config.ESP.HighlightColor = c end)
MakeColorPicker(colorTab, "Highlight Outline", Config.ESP.OutlineColor, function(c) Config.ESP.OutlineColor = c end)
MakeColorPicker(colorTab, "Visible Color", Config.ESP.VisibleColor, function(c) Config.ESP.VisibleColor = c end)
MakeColorPicker(colorTab, "Not Visible Color", Config.ESP.NotVisibleColor, function(c) Config.ESP.NotVisibleColor = c end)
MakeColorPicker(colorTab, "Health Border", Config.ESP.HealthBorderColor, function(c) Config.ESP.HealthBorderColor = c end)

MakeSection(settingsTab, "360 SPIN")
MakeItem(settingsTab, "Spin 360 Enabled", "Karakteri kendi etrafında döndür (kamera sabit)", Config.Extra.Spin, function(v) Config.Extra.Spin = v end)
MakeSlider(settingsTab, "Spin Speed (deg/s)", "Saniyedeki dönüş açısı (720 = 2 tur/sn)", 60, 2000, Config.Extra.SpinSpeed, function(v) Config.Extra.SpinSpeed = v end)
MakeKeybind(settingsTab, "Spin Toggle Key", Config.Extra.SpinKeybind, function(kc) Config.Extra.SpinKeybind = kc end)

MakeSection(settingsTab, "KEYBINDS")
MakeKeybind(settingsTab, "ESP Toggle", Config.Extra.ESPKeybind, function(kc) Config.Extra.ESPKeybind = kc end)
MakeKeybind(settingsTab, "Aimbot Toggle", Config.Extra.AimbotKeybind, function(kc) Config.Extra.AimbotKeybind = kc end)
MakeKeybind(settingsTab, "Silent Toggle", Config.Extra.SilentKeybind, function(kc) Config.Extra.SilentKeybind = kc end)

MakeSection(settingsTab, "EXTRA")
MakeItem(settingsTab, "Anti-AFK", "20 dakikada bir input gönderir", Config.Extra.AntiAFK, function(v) Config.Extra.AntiAFK = v end)

-- ======================== CONFIG SAVE/LOAD ========================
local selectedSlot = "Slot 1"

MakeSection(settingsTab, "CONFIG (3 SLOT)")
MakeDropdown(settingsTab, "Config Slot", "Kayıt/yükleme için slot seç", {"Slot 1", "Slot 2", "Slot 3"}, "Slot 1", function(v)
    selectedSlot = v
end)

local function encodeConfig()
    local copy = {}
    for section, values in pairs(Config) do
        if type(values) == "table" and section ~= "Menu" then
            copy[section] = {}
            for k, v in pairs(values) do
                if typeof(v) == "Color3" then
                    copy[section][k] = { __type = "Color3", hex = v:ToHex() }
                elseif typeof(v) == "EnumItem" then
                    copy[section][k] = { __type = "EnumItem", name = v.Name }
                else
                    copy[section][k] = v
                end
            end
        end
    end
    return copy
end

local function decodeConfig(data)
    for section, values in pairs(data) do
        if type(values) == "table" and Config[section] then
            for k, v in pairs(values) do
                if type(v) == "table" and v.__type == "Color3" then
                    Config[section][k] = Color3.fromHex(v.hex)
                elseif type(v) == "table" and v.__type == "EnumItem" then
                    local ok = pcall(function()
                        Config[section][k] = Enum.KeyCode[v.name]
                    end)
                    if not ok then Config[section][k] = v end
                else
                    if Config[section][k] ~= nil then
                        Config[section][k] = v
                    end
                end
            end
        end
    end
end

local function syncAllUI()
    local syncToggle = {
        ["Aimbot Enabled"] = Config.Aimbot.Enabled,
        ["Silent Aim Enabled"] = Config.SilentAim.Enabled,
        ["ESP Enabled"] = Config.ESP.Enabled,
        ["Highlight"] = Config.ESP.Highlight,
        ["Visibility Check"] = Config.ESP.VisibilityCheck,
        ["Name"] = Config.ESP.Name,
        ["Distance"] = Config.ESP.Distance,
        ["Health Bar (side)"] = Config.ESP.Health,
        ["Prediction"] = Config.SilentAim.Prediction,
        ["Anti-AFK"] = Config.Extra.AntiAFK,
        ["Spin 360 Enabled"] = Config.Extra.Spin,
    }
    for name, val in pairs(syncToggle) do
        if toggleSetters[name] then toggleSetters[name](val) end
    end

    if sliderSetters["FOV"] then sliderSetters["FOV"](Config.Aimbot.FOV) end
    if sliderSetters["Smoothness %"] then sliderSetters["Smoothness %"](math.floor(Config.Aimbot.Smoothness * 100)) end
    if sliderSetters["Max Distance"] then sliderSetters["Max Distance"](Config.Aimbot.MaxDistance) end
    if sliderSetters["Silent FOV"] then sliderSetters["Silent FOV"](Config.SilentAim.FOV) end
    if sliderSetters["Hit Chance %"] then sliderSetters["Hit Chance %"](Config.SilentAim.HitChance) end
    if sliderSetters["Auto Fire Delay"] then sliderSetters["Auto Fire Delay"](math.floor(Config.SilentAim.AutoFireDelay * 1000)) end
    if sliderSetters["Prediction Amount"] then sliderSetters["Prediction Amount"](math.floor(Config.SilentAim.PredictionAmount * 100)) end
    if sliderSetters["Spin Speed (deg/s)"] then sliderSetters["Spin Speed (deg/s)"](Config.Extra.SpinSpeed) end

    if dropdownSetters["Aim Mode"] then dropdownSetters["Aim Mode"](Config.Aimbot.AimMode) end
    if dropdownSetters["Target Part"] then dropdownSetters["Target Part"](Config.Aimbot.TargetPart) end
    if dropdownSetters["FOV Shape"] then dropdownSetters["FOV Shape"](Config.Aimbot.FOVShape) end
    if dropdownSetters["Mode"] then dropdownSetters["Mode"](Config.SilentAim.Mode) end
    if dropdownSetters["Ray Method"] then dropdownSetters["Ray Method"](Config.SilentAim.RayMethod) end
end

MakeButton(settingsTab, "💾 Save Config", function()
    if not hasFileIO then warn("[Moon] writefile yok") return end
    local slotNum = string.match(selectedSlot, "%d+")
    local fileName = "moon_v14_slot" .. slotNum .. ".json"
    local ok, err = pcall(function()
        writefile(fileName, HttpService:JSONEncode(encodeConfig()))
    end)
    if ok then print("[Moon] Config saved: " .. fileName)
    else warn("[Moon] Save failed: " .. tostring(err)) end
end)

MakeButton(settingsTab, "📂 Load Config", function()
    if not hasFileIO then warn("[Moon] readfile yok") return end
    local slotNum = string.match(selectedSlot, "%d+")
    local fileName = "moon_v14_slot" .. slotNum .. ".json"
    if not isfile(fileName) then warn("[Moon] Dosya yok: " .. fileName) return end
    local ok, err = pcall(function()
        local data = HttpService:JSONDecode(readfile(fileName))
        decodeConfig(data)
        syncAllUI()
    end)
    if ok then print("[Moon] Config loaded: " .. fileName)
    else warn("[Moon] Load failed: " .. tostring(err)) end
end)

MakeSection(infoTab, "SYSTEM")
local sysLbl = Instance.new("TextLabel")
sysLbl.Size = UDim2.new(1, 0, 0, 150)
sysLbl.BackgroundColor3 = Color3.fromRGB(22, 20, 34)
sysLbl.BackgroundTransparency = 0.35
sysLbl.Text = "Moon v14 — Spin + Visibility\n" ..
    "Drawing: " .. (hasDrawing and "✓" or "✗") .. "\n" ..
    "Hook: " .. (hasHook and "✓" or "✗") .. "\n" ..
    "checkcaller: " .. (hasCheckCaller and "✓" or "✗") .. "\n" ..
    "File I/O: " .. (hasFileIO and "✓" or "✗") .. "\n" ..
    "mouse1click: " .. (hasMouse1Click and "✓" or "✗") .. "\n" ..
    "ESP: 8 FPS | LOS: 5 Hz | Silent: 20 Hz"
sysLbl.TextColor3 = Color3.fromRGB(200, 190, 220)
sysLbl.TextSize = 11
sysLbl.Font = Enum.Font.Gotham
sysLbl.TextXAlignment = Enum.TextXAlignment.Left
sysLbl.TextWrapped = true
sysLbl.Parent = infoTab
Instance.new("UICorner", sysLbl).CornerRadius = UDim.new(0, 8)

-- ======================== DRAG ========================
local dragStart, startPos
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragStart = nil end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragStart and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- TOGGLE BTN
local toggleDrag, toggleStartPos, toggleClickPos
ToggleBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        toggleClickPos = input.Position
        toggleStartPos = ToggleBtn.Position
        toggleDrag = input.Position
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(60, 40, 100)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if toggleDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - toggleDrag
        ToggleBtn.Position = UDim2.new(toggleStartPos.X.Scale, toggleStartPos.X.Offset + delta.X, toggleStartPos.Y.Scale, toggleStartPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(22, 20, 34)
        if toggleClickPos then
            local dist = (input.Position - toggleClickPos).Magnitude
            if dist < 10 then
                MainFrame.Visible = true
                ToggleBtn.Visible = false
            end
        end
        toggleDrag = nil
        toggleClickPos = nil
    end
end)

CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    ToggleBtn.Visible = true
end)

-- HELPERS
local function getCam() return Workspace.CurrentCamera end
local function sameTeam(player, checkEnabled)
    if not checkEnabled then return false end
    if player.Team == nil or LocalPlayer.Team == nil then return false end
    return player.Team == LocalPlayer.Team
end

local function worldToScreen(pos, cam)
    local c = cam or getCam()
    if not c then return Vector2.zero, false end
    local screen, onScreen = c:WorldToViewportPoint(pos)
    return Vector2.new(screen.X, screen.Y), onScreen
end

local function getFovRadius(fov)
    local cam = getCam()
    if not cam then return 0 end
    local minDim = math.min(cam.ViewportSize.X, cam.ViewportSize.Y)
    return (fov / 2) * (minDim / FOV_REFERENCE_HEIGHT)
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function hasLOS(char, targetPart)
    if not char or not targetPart then return false end
    local filter = { char }
    if LocalPlayer.Character then table.insert(filter, LocalPlayer.Character) end
    rayParams.FilterDescendantsInstances = filter
    local cam = getCam()
    if not cam then return false end
    return Workspace:Raycast(cam.CFrame.Position, targetPart.Position - cam.CFrame.Position, rayParams) == nil
end

local rmbHeld = false
UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then rmbHeld = true end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then rmbHeld = false end
end)

-- KEYBIND HANDLERS
UserInputService.InputBegan:Connect(function(input, processed)
    if processed or capturingKeybind then return end
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    if input.KeyCode == Config.Extra.ESPKeybind then
        local s = toggleSetters["ESP Enabled"]; if s then s(not Config.ESP.Enabled) end
    elseif input.KeyCode == Config.Extra.AimbotKeybind then
        local s = toggleSetters["Aimbot Enabled"]; if s then s(not Config.Aimbot.Enabled) end
    elseif input.KeyCode == Config.Extra.SilentKeybind then
        local s = toggleSetters["Silent Aim Enabled"]; if s then s(not Config.SilentAim.Enabled) end
    elseif input.KeyCode == Config.Extra.SpinKeybind then
        local s = toggleSetters["Spin 360 Enabled"]; if s then s(not Config.Extra.Spin) end
    end
end)

-- CHARACTER CACHE
local partsCache = {}

local function refreshParts(player)
    local char = player.Character
    if not char then partsCache[player] = nil return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hrp and head and hum then
        partsCache[player] = { hrp = hrp, head = head, hum = hum, char = char }
    else
        partsCache[player] = nil
    end
end

local function watchPlayer(player)
    if player == LocalPlayer then return end
    refreshParts(player)
    player.CharacterAdded:Connect(function()
        task.wait(0.3)
        refreshParts(player)
    end)
    player.CharacterRemoving:Connect(function()
        partsCache[player] = nil
    end)
end

for _, p in ipairs(Players:GetPlayers()) do watchPlayer(p) end
Players.PlayerAdded:Connect(watchPlayer)

-- ======================== 360 SPIN ========================
local spinAngle = 0
local spinActive = false
local spinHRP = nil
local spinHum = nil

local function updateSpinRefs()
    local char = LocalPlayer.Character
    if not char then spinHRP = nil spinHum = nil return end
    spinHRP = char:FindFirstChild("HumanoidRootPart")
    spinHum = char:FindFirstChildOfClass("Humanoid")
end

LocalPlayer.CharacterAdded:Connect(function() updateSpinRefs() end)
LocalPlayer.CharacterRemoving:Connect(function()
    spinHRP = nil; spinHum = nil; spinActive = false
end)
updateSpinRefs()

RunService.RenderStepped:Connect(function(dt)
    if not Config.Extra.Spin then
        if spinActive then
            spinActive = false
            spinAngle = 0
            if spinHum then spinHum.AutoRotate = true end
        end
        return
    end

    if not spinHRP or not spinHRP.Parent then
        updateSpinRefs()
        return
    end

    if not spinActive then
        spinActive = true
        if spinHum then spinHum.AutoRotate = false end
    end

    -- Save position, only rotate Y axis
    spinAngle = (spinAngle + math.rad(Config.Extra.SpinSpeed) * dt) % (2 * math.pi)
    spinHRP.CFrame = CFrame.new(spinHRP.Position) * CFrame.Angles(0, spinAngle, 0)
end)

-- ======================== OPTIMIZED ESP ========================
local ESPData = {}

local function cleanupESP(player)
    local d = ESPData[player]
    if not d then return end
    pcall(function() if d.hl then d.hl:Destroy() end end)
    pcall(function() if d.bb then d.bb:Destroy() end end)
    pcall(function() if d.healthGui then d.healthGui:Destroy() end end)
    ESPData[player] = nil
end

local function createESP(player, char, head, hrp, hum)
    local hl = Instance.new("Highlight")
    hl.Name = "MoonESP_HL"
    hl.Adornee = char
    hl.FillColor = Config.ESP.HighlightColor
    hl.FillTransparency = 0.65
    hl.OutlineColor = Config.ESP.OutlineColor
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Enabled = false
    hl.Parent = char

    local bb = Instance.new("BillboardGui")
    bb.Name = "MoonESP_BB"
    bb.Adornee = head
    bb.Size = UDim2.new(0, 160, 0, 42)
    bb.StudsOffset = Vector3.new(0, 3.2, 0)
    bb.AlwaysOnTop = true
    bb.MaxDistance = 1000
    bb.Enabled = false
    bb.Parent = head

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(1, 0, 0, 20)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = player.Name
    nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLbl.TextSize = 15
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextStrokeTransparency = 0.3
    nameLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    nameLbl.Parent = bb

    local distPill = Instance.new("Frame")
    distPill.Size = UDim2.new(0, 72, 0, 16)
    distPill.Position = UDim2.new(0.5, -36, 0, 22)
    distPill.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    distPill.BackgroundTransparency = 0.45
    distPill.BorderSizePixel = 0
    distPill.Parent = bb
    Instance.new("UICorner", distPill).CornerRadius = UDim.new(1, 0)

    local distLbl = Instance.new("TextLabel")
    distLbl.Size = UDim2.new(1, 0, 1, 0)
    distLbl.BackgroundTransparency = 1
    distLbl.Text = "0 studs"
    distLbl.TextColor3 = Color3.fromRGB(230, 225, 255)
    distLbl.TextSize = 10
    distLbl.Font = Enum.Font.GothamBold
    distLbl.TextStrokeTransparency = 0.5
    distLbl.Parent = distPill

    local healthGui = Instance.new("BillboardGui")
    healthGui.Name = "MoonESP_Health"
    healthGui.Adornee = hrp
    healthGui.Size = UDim2.new(0, 4, 0, 50)
    healthGui.StudsOffset = Vector3.new(1.4, 0, 0)
    healthGui.AlwaysOnTop = true
    healthGui.MaxDistance = 1000
    healthGui.Enabled = false
    healthGui.Parent = hrp

    local hOuter = Instance.new("Frame")
    hOuter.Size = UDim2.new(1, 0, 1, 0)
    hOuter.BackgroundColor3 = Config.ESP.HealthBorderColor
    hOuter.BackgroundTransparency = 0.15
    hOuter.BorderSizePixel = 0
    hOuter.Parent = healthGui
    Instance.new("UICorner", hOuter).CornerRadius = UDim.new(0.5, 0)

    local hBg = Instance.new("Frame")
    hBg.Size = UDim2.new(1, -2, 1, -2)
    hBg.Position = UDim2.new(0, 1, 0, 1)
    hBg.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    hBg.BackgroundTransparency = 0.1
    hBg.BorderSizePixel = 0
    hBg.Parent = hOuter
    Instance.new("UICorner", hBg).CornerRadius = UDim.new(0.5, 0)

    local hFill = Instance.new("Frame")
    hFill.Name = "Fill"
    hFill.AnchorPoint = Vector2.new(0, 1)
    hFill.Position = UDim2.new(0, 0, 1, 0)
    hFill.Size = UDim2.new(1, 0, 1, 0)
    hFill.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
    hFill.BorderSizePixel = 0
    hFill.Parent = hBg
    Instance.new("UICorner", hFill).CornerRadius = UDim.new(0.5, 0)

    ESPData[player] = {
        char = char, head = head, hrp = hrp, hum = hum,
        hl = hl, bb = bb, healthGui = healthGui, hOuter = hOuter,
        nameLbl = nameLbl, distLbl = distLbl, hBg = hBg, hFill = hFill,
        lastDist = -1, lastPct = -1, lastBarHeight = 0,
        lastVisCheck = 0, cachedVisible = false
    }

    hum.HealthChanged:Connect(function(hp)
        local d = ESPData[player]
        if not d or d.char ~= char then return end
        local pct = math.clamp(hp / math.max(hum.MaxHealth, 1), 0, 1)
        if math.abs(pct - d.lastPct) > 0.01 then
            d.lastPct = pct
            d.hFill.Size = UDim2.new(1, 0, pct, 0)
            d.hFill.BackgroundColor3 = Color3.fromHSV(pct * 0.33, 1, 1)
        end
    end)
end

local function attachESP(player)
    if player == LocalPlayer then return end
    local char = player.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not (head and hrp and hum) then return end
    local existing = ESPData[player]
    if existing and existing.char == char then return end
    if existing then cleanupESP(player) end
    createESP(player, char, head, hrp, hum)
end

local function watchPlayerESP(player)
    if player == LocalPlayer then return end
    if player.Character then attachESP(player) end
    player.CharacterAdded:Connect(function()
        task.wait(0.3)
        attachESP(player)
    end)
    player.CharacterRemoving:Connect(function()
        cleanupESP(player)
    end)
end

for _, p in ipairs(Players:GetPlayers()) do watchPlayerESP(p) end
Players.PlayerAdded:Connect(watchPlayerESP)

local espUpdateTimer = 0
RunService.Heartbeat:Connect(function(dt)
    espUpdateTimer = espUpdateTimer + dt
    if espUpdateTimer < ESP_UPDATE_INTERVAL then return end
    espUpdateTimer = 0
    local cam = getCam()
    if not cam then return end
    local camPos = cam.CFrame.Position
    local camLook = cam.CFrame.LookVector
    local now = tick()

    for player, d in pairs(ESPData) do
        if not d.char or not d.char.Parent then
            cleanupESP(player)
            continue
        end
        local visible = Config.ESP.Enabled
        if visible and sameTeam(player, Config.ESP.TeamCheck) then visible = false end

        local dist = 0
        local behindCam = false
        if visible then
            local hrp = d.hrp
            if hrp and hrp.Parent then
                local toPlayer = hrp.Position - camPos
                dist = toPlayer.Magnitude
                if dist > Config.ESP.MaxDistance then visible = false end
                if toPlayer:Dot(camLook) < 0 then behindCam = true end
            else
                visible = false
            end
        end

        if behindCam then
            if d.hl.Enabled then d.hl.Enabled = false end
            if d.bb.Enabled then d.bb.Enabled = false end
            if d.healthGui.Enabled then d.healthGui.Enabled = false end
            continue
        end

        local hlOn = visible and Config.ESP.Highlight
        if d.hl.Enabled ~= hlOn then d.hl.Enabled = hlOn end
        if hlOn then
            -- Visibility check (throttled)
            if Config.ESP.VisibilityCheck then
                if now - d.lastVisCheck >= VIS_CHECK_INTERVAL then
                    d.lastVisCheck = now
                    d.cachedVisible = hasLOS(d.char, d.head)
                end
                if d.cachedVisible then
                    d.hl.FillColor = Config.ESP.VisibleColor
                    d.hl.OutlineColor = Config.ESP.VisibleColor:Lerp(Color3.new(1, 1, 1), 0.4)
                else
                    d.hl.FillColor = Config.ESP.NotVisibleColor
                    d.hl.OutlineColor = Config.ESP.NotVisibleColor:Lerp(Color3.new(1, 1, 1), 0.4)
                end
            else
                d.hl.FillColor = Config.ESP.HighlightColor
                d.hl.OutlineColor = Config.ESP.OutlineColor
            end
        end

        local anyText = Config.ESP.Name or Config.ESP.Distance
        local bbOn = visible and anyText
        if d.bb.Enabled ~= bbOn then d.bb.Enabled = bbOn end
        local healthOn = visible and Config.ESP.Health
        if d.healthGui.Enabled ~= healthOn then d.healthGui.Enabled = healthOn end

        if visible then
            d.nameLbl.Visible = Config.ESP.Name
            if Config.ESP.Distance then
                local distInt = math.floor(dist)
                if distInt ~= d.lastDist then
                    d.lastDist = distInt
                    d.distLbl.Text = distInt .. " studs"
                end
                d.distLbl.Parent.Visible = true
            else
                d.distLbl.Parent.Visible = false
            end

            if Config.ESP.Health then
                local headScreen, headOn = worldToScreen(d.head.Position + Vector3.new(0, 0.5, 0), cam)
                local footScreen, footOn = worldToScreen(d.hrp.Position - Vector3.new(0, 3, 0), cam)
                if headOn and footOn then
                    local screenHeight = math.floor(math.abs(footScreen.Y - headScreen.Y))
                    if screenHeight > 4 and screenHeight ~= d.lastBarHeight then
                        d.lastBarHeight = screenHeight
                        d.healthGui.Size = UDim2.new(0, 4, 0, screenHeight)
                    end
                end
            end
        end
    end
end)

-- TARGET PICKER
local function pickTargetPart(data, center, mode, cam)
    if mode == "Head" then return data.head
    elseif mode == "Torso" then return data.hrp
    else
        local headScreen, headOn = worldToScreen(data.head.Position, cam)
        local hrpScreen, hrpOn = worldToScreen(data.hrp.Position, cam)
        if not headOn then return data.hrp end
        if not hrpOn then return data.head end
        return ((headScreen - center).Magnitude < (hrpScreen - center).Magnitude) and data.head or data.hrp
    end
end

-- AIMBOT
local currentAimTarget = nil
local function findBestAimTarget()
    local cam = getCam(); if not cam then return nil end
    local best, bestDist = nil, math.huge
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local fovRadius = getFovRadius(Config.Aimbot.FOV)
    local camPos = cam.CFrame.Position
    for player, data in pairs(partsCache) do
        if data.hum.Health <= 0 then continue end
        if sameTeam(player, Config.Aimbot.TeamCheck) then continue end
        local targetPart = pickTargetPart(data, center, Config.Aimbot.TargetPart, cam)
        if not targetPart then continue end
        if (camPos - targetPart.Position).Magnitude > Config.Aimbot.MaxDistance then continue end
        if Config.Aimbot.WallCheck and not hasLOS(data.char, targetPart) then continue end
        local screenPos, onScreen = worldToScreen(targetPart.Position, cam)
        if not onScreen then continue end
        local screenDist = (screenPos - center).Magnitude
        if screenDist <= fovRadius and screenDist < bestDist then
            best = targetPart; bestDist = screenDist
        end
    end
    return best
end

local aimbotTimer = 0
RunService:BindToRenderStep("MoonAimbotCam", Enum.RenderPriority.Camera.Value + 1, function(dt)
    if not Config.Aimbot.Enabled then currentAimTarget = nil return end
    if Config.Aimbot.AimMode == "Hold RMB" and not rmbHeld then currentAimTarget = nil return end
    aimbotTimer = aimbotTimer + dt
    if aimbotTimer >= AIMBOT_TARGET_INTERVAL then
        aimbotTimer = 0
        currentAimTarget = findBestAimTarget()
    end
    if not currentAimTarget or not currentAimTarget.Parent then currentAimTarget = nil return end
    local cam = getCam(); if not cam then return end
    cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, currentAimTarget.Position), Config.Aimbot.Smoothness)
end)

-- SILENT AIM
local function getSilentDirection(origin, pos)
    local dir = pos - origin
    if dir.Magnitude < 0.01 then return Vector3.new(0, 0, -1000) end
    return dir.Unit * 1000
end
local function calculateChance(percent)
    percent = math.floor(percent)
    return (math.floor(math.random() * 100) / 100) <= percent / 100
end

local silentScanning = false
local function getClosestSilentTarget()
    if silentScanning then return nil end
    silentScanning = true
    local cam = getCam(); if not cam then silentScanning = false return nil end
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local fovRadius = getFovRadius(Config.SilentAim.FOV)
    local camPos = cam.CFrame.Position
    local closest, closestDist = nil, math.huge

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if sameTeam(player, Config.SilentAim.TeamCheck) then continue end
        local char = player.Character; if not char then continue end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then continue end
        local targetPart
        if Config.SilentAim.TargetPart == "Head" then targetPart = char:FindFirstChild("Head")
        elseif Config.SilentAim.TargetPart == "Torso" then
            targetPart = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
        else targetPart = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart") end
        if not targetPart then continue end
        if (camPos - targetPart.Position).Magnitude > Config.SilentAim.MaxDistance then continue end
        if Config.SilentAim.WallCheck then
            local filter = { char }
            if LocalPlayer.Character then table.insert(filter, LocalPlayer.Character) end
            rayParams.FilterDescendantsInstances = filter
            if Workspace:Raycast(camPos, targetPart.Position - camPos, rayParams) ~= nil then continue end
        end
        local screenPos, onScreen = worldToScreen(targetPart.Position, cam)
        if not onScreen then continue end
        local screenDist = (screenPos - center).Magnitude
        if screenDist <= fovRadius and screenDist < closestDist then
            closest = targetPart; closestDist = screenDist
        end
    end
    silentScanning = false
    return closest
end

local function predictPart(part)
    if not part or not part.Parent then return nil end
    if not Config.SilentAim.Prediction then return part.Position end
    return part.Position + part.AssemblyLinearVelocity * Config.SilentAim.PredictionAmount
end

local cachedSilentTarget = nil
local silentCacheTimer = 0
RunService.Heartbeat:Connect(function(dt)
    if not Config.SilentAim.Enabled then cachedSilentTarget = nil; return end
    silentCacheTimer = silentCacheTimer + dt
    if silentCacheTimer < SILENT_CACHE_INTERVAL then return end
    silentCacheTimer = 0
    if cachedSilentTarget and not cachedSilentTarget.Parent then cachedSilentTarget = nil end
    cachedSilentTarget = getClosestSilentTarget()
end)

LocalPlayer.CharacterAdded:Connect(function()
    cachedSilentTarget = nil
    currentAimTarget = nil
    silentScanning = false
end)

if hasHook then
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", wrap(function(self, ...)
        if not Config.SilentAim.Enabled then return oldNamecall(self, ...) end
        if hasCheckCaller and checkcaller() then return oldNamecall(self, ...) end
        local method = getnamecallmethod()
        local rm = Config.SilentAim.RayMethod
        local isAuto = (rm == "Auto")
        local cam = getCam()

        if self == Workspace then
            local shouldHook = false
            if method == "Raycast" and (isAuto or rm == "Raycast") then shouldHook = true
            elseif (method == "FindPartOnRay" or method == "findPartOnRay") and (isAuto or rm == "FindPartOnRay") then shouldHook = true
            elseif method == "FindPartOnRayWithIgnoreList" and (isAuto or rm == "FindPartOnRayWithIgnoreList") then shouldHook = true
            elseif method == "FindPartOnRayWithWhitelist" and (isAuto or rm == "FindPartOnRayWithWhitelist") then shouldHook = true
            end
            if not shouldHook then return oldNamecall(self, ...) end
            local target = cachedSilentTarget
            if not target or not target.Parent then return oldNamecall(self, ...) end
            local targetPos = predictPart(target)
            if not targetPos then return oldNamecall(self, ...) end
            if not calculateChance(Config.SilentAim.HitChance) then return oldNamecall(self, ...) end

            if method == "Raycast" then
                local origin, direction, params = ...
                if typeof(origin) == "Vector3" and typeof(direction) == "Vector3" then
                    return oldNamecall(self, origin, getSilentDirection(origin, targetPos), params)
                end
            elseif method == "FindPartOnRay" or method == "findPartOnRay" then
                local ray, ignore, terrain = ...
                if typeof(ray) == "Ray" then
                    return oldNamecall(self, Ray.new(ray.Origin, getSilentDirection(ray.Origin, targetPos)), ignore, terrain)
                end
            elseif method == "FindPartOnRayWithIgnoreList" then
                local ray, list, terrain, inc = ...
                if typeof(ray) == "Ray" then
                    return oldNamecall(self, Ray.new(ray.Origin, getSilentDirection(ray.Origin, targetPos)), list, terrain, inc)
                end
            elseif method == "FindPartOnRayWithWhitelist" then
                local ray, list, inc = ...
                if typeof(ray) == "Ray" then
                    return oldNamecall(self, Ray.new(ray.Origin, getSilentDirection(ray.Origin, targetPos)), list, inc)
                end
            end
            return oldNamecall(self, ...)

        elseif self == cam and cam then
            if method == "ViewportPointToRay" or method == "ScreenPointToRay" then
                local wantHook = isAuto or rm == "ViewportPointToRay"
                if wantHook then
                    local target = cachedSilentTarget
                    if target and target.Parent then
                        local targetPos = predictPart(target)
                        if targetPos and calculateChance(Config.SilentAim.HitChance) then
                            local camPos = cam.CFrame.Position
                            local dir = targetPos - camPos
                            if dir.Magnitude > 0.01 then
                                return Ray.new(camPos, dir.Unit * 1000)
                            end
                        end
                    end
                end
            end
            return oldNamecall(self, ...)
        end
        return oldNamecall(self, ...)
    end))
end

if hasHook then
    pcall(function()
        if not (getrawmetatable and setreadonly) then return end
        local mouse = LocalPlayer:GetMouse(); if not mouse then return end
        local mt = getrawmetatable(mouse); if not mt then return end
        local oldIndex = mt.__index
        setreadonly(mt, false)
        mt.__index = wrap(function(self, key)
            if self == mouse and Config.SilentAim.Enabled then
                local rm = Config.SilentAim.RayMethod
                if rm == "Mouse.Hit" or rm == "Auto" then
                    local target = cachedSilentTarget
                    if target and target.Parent then
                        local targetPos = predictPart(target)
                        if targetPos then
                            if key == "Target" or key == "target" then return target
                            elseif key == "Hit" or key == "hit" then return CFrame.new(targetPos)
                            elseif key == "UnitRay" then return Ray.new(mouse.Origin, (targetPos - mouse.Origin).Unit) end
                        end
                    end
                end
            end
            return oldIndex(self, key)
        end)
        setreadonly(mt, true)
    end)
end

local autoFireLast = 0
local function fireClick()
    if hasMouse1Click then
        if pcall(mouse1click) then return true end
    end
    return false
end

task.spawn(function()
    while true do
        task.wait(AUTO_FIRE_CHECK)
        if not Config.SilentAim.Enabled then continue end
        if Config.SilentAim.Mode ~= "Auto" then continue end
        local target = cachedSilentTarget
        if not target or not target.Parent then continue end
        local now = tick()
        if now - autoFireLast < Config.SilentAim.AutoFireDelay then continue end
        autoFireLast = now
        fireClick()
    end
end)

-- ======================== FOV VISUALS ========================
local FOV = {}
local FOV_timer = 0
if hasDrawing then
    FOV.aimGlow = Drawing.new("Circle")
    FOV.aimGlow.Thickness = 6; FOV.aimGlow.Filled = false; FOV.aimGlow.Transparency = 0.35; FOV.aimGlow.Visible = false
    FOV.aimCircle = Drawing.new("Circle")
    FOV.aimCircle.Thickness = 2; FOV.aimCircle.Filled = false; FOV.aimCircle.Transparency = 0.9; FOV.aimCircle.Visible = false
    FOV.aimSquare = Drawing.new("Square")
    FOV.aimSquare.Thickness = 2; FOV.aimSquare.Filled = false; FOV.aimSquare.Transparency = 0.9; FOV.aimSquare.Visible = false
    FOV.silentGlow = Drawing.new("Circle")
    FOV.silentGlow.Thickness = 6; FOV.silentGlow.Filled = false; FOV.silentGlow.Transparency = 0.35; FOV.silentGlow.Visible = false
    FOV.silentCircle = Drawing.new("Circle")
    FOV.silentCircle.Thickness = 2; FOV.silentCircle.Filled = false; FOV.silentCircle.Transparency = 0.9; FOV.silentCircle.Visible = false

    RunService.Heartbeat:Connect(function(dt)
        FOV_timer = FOV_timer + dt
        if FOV_timer < FOV_INTERVAL then return end
        FOV_timer = 0
        local cam = getCam(); if not cam then return end
        local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
        local aimOn = Config.Aimbot.Enabled and not (Config.Aimbot.AimMode == "Hold RMB" and not rmbHeld)
        local isCircle = Config.Aimbot.FOVShape == "Circle"
        FOV.aimGlow.Visible = aimOn and isCircle
        FOV.aimCircle.Visible = aimOn and isCircle
        FOV.aimSquare.Visible = aimOn and not isCircle
        if aimOn then
            local radius = getFovRadius(Config.Aimbot.FOV)
            local c = Config.Aimbot.FOVColor
            FOV.aimCircle.Color = c; FOV.aimGlow.Color = c; FOV.aimSquare.Color = c
            if isCircle then
                FOV.aimGlow.Position = center; FOV.aimGlow.Radius = radius
                FOV.aimCircle.Position = center; FOV.aimCircle.Radius = radius
            else
                local size = Vector2.new(radius * 2, radius * 2)
                FOV.aimSquare.Position = Vector2.new(center.X - radius, center.Y - radius)
                FOV.aimSquare.Size = size
            end
        end
        local silentOn = Config.SilentAim.Enabled
        FOV.silentGlow.Visible = silentOn
        FOV.silentCircle.Visible = silentOn
        if silentOn then
            local radius = getFovRadius(Config.SilentAim.FOV)
            local c = Config.SilentAim.FOVColor
            FOV.silentCircle.Color = c; FOV.silentGlow.Color = c
            FOV.silentGlow.Position = center; FOV.silentGlow.Radius = radius
            FOV.silentCircle.Position = center; FOV.silentCircle.Radius = radius
        end
    end)
end

-- FPS / MS
local frameCount = 0
local frameTimeAcc = 0
RunService.RenderStepped:Connect(function(dt)
    frameCount = frameCount + 1
    frameTimeAcc = frameTimeAcc + dt
    if frameTimeAcc >= 0.5 then
        local fps = math.floor(frameCount / frameTimeAcc + 0.5)
        frameCount = 0; frameTimeAcc = 0
        local ping = 0
        pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
        InfoLabel.Text = "FPS: " .. fps .. " | MS: " .. ping
        InfoLabel.TextColor3 = fps >= 50 and Color3.fromRGB(100, 255, 100)
            or fps >= 30 and Color3.fromRGB(255, 200, 60)
            or Color3.fromRGB(255, 80, 80)
    end
end)

-- ANTI-AFK
task.spawn(function()
    while true do
        task.wait(50)
        if Config.Extra.AntiAFK and VirtualUser then
            pcall(function() VirtualUser:CaptureController() end)
            pcall(function() VirtualUser:ClickButton2(Vector2.new()) end)
        end
    end
end)

-- CLEANUP
Players.PlayerRemoving:Connect(function(player)
    partsCache[player] = nil
    cleanupESP(player)
end)

-- BOOT
print("══════════════════════════════════════════════════════")
print("[destroyerr666 Advanced Code Creator]")
print("  MOON v14 — SPIN + ESP VISIBILITY + OPTIMIZED")
print("══════════════════════════════════════════════════════")
print("[Moon] Drawing: " .. (hasDrawing and "✓" or "✗") .. " | Hook: " .. (hasHook and "✓" or "✗"))
print("[Moon] FileIO: " .. (hasFileIO and "✓" or "✗"))
print("[Moon] Spin: AutoRotate=false + HRP.CFrame Y-rotation")
print("[Moon] ESP: 8 FPS | LOS: 5 Hz | Silent: 20 Hz")
print("══════════════════════════════════════════════════════")
print("[Moon] READY ✓")
print("══════════════════════════════════════════════════════")
-- ======================== SCRIPT SONU ========================
