-- ============================================================
-- [destroyerr666 Advanced Code Creator]
-- MOON v20 — ENGLISH KEY + UNIVERSAL SILENT AIM + THIN HP BAR
-- PART 1/2 — Key Check + Services + GUI + UI Helpers
-- ============================================================

-- ======================== KEY CHECK (ENGLISH) ========================
do
    local KEY_SERVER = "https://utkubaba43.pythonanywhere.com/verify"
    local GET_KEY_URL = "https://lootdest.org/s?YbYybyxQ"

    local _Players = game:GetService("Players")
    local _LP = _Players.LocalPlayer
    local _Http = game:GetService("HttpService")
    local _UIS = game:GetService("UserInputService")
    local _isMobile = _UIS.TouchEnabled

    local _hwid = "unknown"
    if gethwid then
        pcall(function()
            _hwid = gethwid()
        end)
    end

    local function requestVerify(key)
        local body = _Http:JSONEncode({
            key = key,
            user_id = _LP.UserId,
            username = _LP.Name,
            hwid = _hwid,
        })

        local req = syn and syn.request or http_request or request
        if req then
            local ok, res = pcall(function()
                return req({
                    Url = KEY_SERVER,
                    Method = "POST",
                    Body = body,
                    Headers = {
                        ["Content-Type"] = "application/json"
                    },
                })
            end)
            if ok and res then
                local ok2, parsed = pcall(function()
                    return _Http:JSONDecode(res.Body)
                end)
                if ok2 and parsed then
                    return parsed
                end
            end
        end

        local qs = string.format(
            "?key=%s&user_id=%d&username=%s&hwid=%s",
            _Http:UrlEncode(key),
            _LP.UserId,
            _Http:UrlEncode(_LP.Name),
            _Http:UrlEncode(_hwid)
        )
        local ok, body2 = pcall(function()
            return game:HttpGet(KEY_SERVER .. qs)
        end)
        if ok and body2 then
            local ok2, parsed = pcall(function()
                return _Http:JSONDecode(body2)
            end)
            if ok2 and parsed then
                return parsed
            end
        end

        return nil
    end

    local auto = requestVerify("")
    if auto and auto.ok then
        -- Admin or keyless — continue
    else
        local guiParent = (gethui and gethui()) or game:GetService("CoreGui")

        local gui = Instance.new("ScreenGui")
        gui.Name = "MoonKeyPrompt"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.Parent = guiParent

        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0, 320, 0, 250)
        frame.Position = UDim2.new(0.5, -160, 0.5, -125)
        frame.BackgroundColor3 = Color3.fromRGB(28, 24, 21)
        frame.BorderSizePixel = 0
        frame.Parent = gui
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(245, 124, 0)
        stroke.Thickness = 2
        stroke.Parent = frame

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, 0, 0, 40)
        title.BackgroundTransparency = 1
        title.Text = "🌙 MOON — KEY REQUIRED"
        title.TextColor3 = Color3.fromRGB(245, 124, 0)
        title.TextSize = 16
        title.Font = Enum.Font.GothamBold
        title.Parent = frame

        local info = Instance.new("TextLabel")
        info.Size = UDim2.new(1, -20, 0, 20)
        info.Position = UDim2.new(0, 10, 0, 42)
        info.BackgroundTransparency = 1
        info.Text = "Press GET KEY → paste link in browser → get key"
        info.TextColor3 = Color3.fromRGB(200, 190, 180)
        info.TextSize = 10
        info.Font = Enum.Font.Gotham
        info.Parent = frame

        local input = Instance.new("TextBox")
        input.Size = UDim2.new(1, -20, 0, 38)
        input.Position = UDim2.new(0, 10, 0, 66)
        input.BackgroundColor3 = Color3.fromRGB(42, 36, 32)
        input.PlaceholderText = "PASTE KEY HERE"
        input.Text = ""
        input.TextColor3 = Color3.fromRGB(255, 255, 255)
        input.PlaceholderColor3 = Color3.fromRGB(120, 110, 100)
        input.TextSize = 12
        input.Font = Enum.Font.GothamBold
        input.ClearTextOnFocus = false
        input.Parent = frame
        Instance.new("UICorner", input).CornerRadius = UDim.new(0, 6)

        local status = Instance.new("TextLabel")
        status.Size = UDim2.new(1, -20, 0, 30)
        status.Position = UDim2.new(0, 10, 0, 108)
        status.BackgroundTransparency = 1
        status.Text = ""
        status.TextColor3 = Color3.fromRGB(255, 80, 80)
        status.TextSize = 10
        status.Font = Enum.Font.Gotham
        status.TextWrapped = true
        status.Parent = frame

        local getKeyBtn = Instance.new("TextButton")
        getKeyBtn.Size = UDim2.new(0.5, -15, 0, 42)
        getKeyBtn.Position = UDim2.new(0, 10, 0, 145)
        getKeyBtn.BackgroundColor3 = Color3.fromRGB(60, 50, 40)
        getKeyBtn.Text = "🔑 GET KEY (COPY)"
        getKeyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        getKeyBtn.TextSize = 11
        getKeyBtn.Font = Enum.Font.GothamBold
        getKeyBtn.AutoButtonColor = false
        getKeyBtn.Parent = frame
        Instance.new("UICorner", getKeyBtn).CornerRadius = UDim.new(0, 8)

        local gkStroke = Instance.new("UIStroke")
        gkStroke.Color = Color3.fromRGB(245, 124, 0)
        gkStroke.Thickness = 1
        gkStroke.Transparency = 0.4
        gkStroke.Parent = getKeyBtn

        local submit = Instance.new("TextButton")
        submit.Size = UDim2.new(0.5, -15, 0, 42)
        submit.Position = UDim2.new(0.5, 5, 0, 145)
        submit.BackgroundColor3 = Color3.fromRGB(245, 124, 0)
        submit.Text = "VERIFY"
        submit.TextColor3 = Color3.fromRGB(255, 255, 255)
        submit.TextSize = 12
        submit.Font = Enum.Font.GothamBold
        submit.AutoButtonColor = false
        submit.Parent = frame
        Instance.new("UICorner", submit).CornerRadius = UDim.new(0, 8)

        local urlBox = Instance.new("TextBox")
        urlBox.Size = UDim2.new(1, -20, 0, 26)
        urlBox.Position = UDim2.new(0, 10, 0, 200)
        urlBox.BackgroundColor3 = Color3.fromRGB(20, 18, 16)
        urlBox.Text = GET_KEY_URL
        urlBox.TextColor3 = Color3.fromRGB(160, 150, 140)
        urlBox.TextSize = 9
        urlBox.Font = Enum.Font.Gotham
        urlBox.TextEditable = false
        urlBox.ClearTextOnFocus = false
        urlBox.Parent = frame
        Instance.new("UICorner", urlBox).CornerRadius = UDim.new(0, 4)

        getKeyBtn.MouseButton1Click:Connect(function()
            local copied = pcall(function()
                if setclipboard then
                    setclipboard(GET_KEY_URL)
                elseif toclipboard then
                    toclipboard(GET_KEY_URL)
                elseif syn and syn.setclipboard then
                    syn.setclipboard(GET_KEY_URL)
                end
            end)
            if copied then
                status.Text = "Link copied! Paste in browser to get key."
                status.TextColor3 = Color3.fromRGB(100, 255, 100)
            else
                status.Text = "Auto-copy failed — copy the text below manually."
                status.TextColor3 = Color3.fromRGB(255, 200, 60)
            end
        end)

        if _isMobile then
            task.wait(0.3)
            input:CaptureFocus()
        end

        local done = false

        submit.MouseButton1Click:Connect(function()
            if done then
                return
            end
            local key = input.Text:gsub("%s", ""):upper()
            if #key < 4 then
                status.Text = "Key too short"
                status.TextColor3 = Color3.fromRGB(255, 80, 80)
                return
            end
            status.Text = "Verifying..."
            status.TextColor3 = Color3.fromRGB(220, 200, 100)
            input:ReleaseFocus()

            local parsed = requestVerify(key)
            if not parsed then
                status.Text = "Connection failed"
                status.TextColor3 = Color3.fromRGB(255, 80, 80)
                return
            end
            if parsed.ok then
                done = true
                status.Text = parsed.admin and "✓ ADMIN" or "✓ VERIFIED"
                status.TextColor3 = Color3.fromRGB(100, 255, 100)
                task.wait(0.4)
                gui:Destroy()
            else
                status.Text = parsed.error or "Invalid key"
                status.TextColor3 = Color3.fromRGB(255, 80, 80)
            end
        end)

        while not done do
            task.wait(0.1)
        end
    end
end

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
    local ok, hui = pcall(function()
        return gethui()
    end)
    if ok and hui then
        return hui
    end
    return game:GetService("CoreGui")
end

local hasDrawing = false
if Drawing then
    hasDrawing = pcall(function()
        local t = Drawing.new("Line")
        t:Remove()
    end)
end

local hasFileIO = (type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function")
local hasHook = (type(hookmetamethod) == "function" and type(getnamecallmethod) == "function")
local hasCheckCaller = (type(checkcaller) == "function")
local hasNewcclosure = (type(newcclosure) == "function")
local hasMouse1Click = (type(mouse1click) == "function")
local hasMouse1Press = (type(mouse1press) == "function" and type(mouse1release) == "function")
local hasTap = (type(tap) == "function") or (type(syn) == "table" and type(syn.tap) == "function")
local wrap = hasNewcclosure and newcclosure or function(f) return f end

-- ======================== CONFIG ========================
local Config = {
    ESP = {
        Enabled = false,
        Box = true,
        Highlight = false,
        Name = true,
        Distance = true,
        Health = true,
        Tracer = false,
        TeamCheck = false,
        MaxDistance = 500,
        HighlightColor = Color3.fromRGB(130, 80, 255),
        OutlineColor = Color3.fromRGB(200, 160, 255),
        HealthBorderColor = Color3.fromRGB(15, 15, 20),
        BoxColor = Color3.fromRGB(255, 80, 80),
        VisibilityCheck = false,
        VisibleColor = Color3.fromRGB(0, 255, 100),
        NotVisibleColor = Color3.fromRGB(255, 60, 60),
    },
    Aimbot = {
        Enabled = false,
        FOV = 400,
        FOVShape = "Circle",
        Smoothness = 0.15,
        AimMode = "Always",
        TargetPart = "Head",
        TeamCheck = false,
        WallCheck = false,
        MaxDistance = 500,
        FOVColor = Color3.fromRGB(255, 120, 30),
    },
    SilentAim = {
        Enabled = false,
        Mode = "On Shoot",
        RayMethod = "Auto",
        FOV = 400,
        TargetPart = "Head",
        TeamCheck = false,
        WallCheck = false,
        MaxDistance = 500,
        AutoFireDelay = 0.15,
        HitChance = 100,
        Prediction = false,
        PredictionAmount = 0.165,
        FOVColor = Color3.fromRGB(0, 200, 255),
        CFrameHook = false,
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
    Menu = {
        Position = UDim2.new(0, 20, 0, 100),
        Size = UDim2.new(0, 520, 0, 380),
    },
}

local PRESET_COLORS = {
    { name = "Orange", color = Color3.fromRGB(255, 120, 30) },
    { name = "Purple", color = Color3.fromRGB(130, 80, 255) },
    { name = "Red", color = Color3.fromRGB(255, 60, 60) },
    { name = "Cyan", color = Color3.fromRGB(0, 200, 255) },
    { name = "Green", color = Color3.fromRGB(0, 255, 100) },
    { name = "Yellow", color = Color3.fromRGB(255, 220, 0) },
    { name = "Pink", color = Color3.fromRGB(255, 100, 200) },
    { name = "White", color = Color3.fromRGB(255, 255, 255) },
}

-- ======================== PERFORMANCE ========================
local ESP_UPDATE_INTERVAL = 1 / 20
local AIMBOT_TARGET_INTERVAL = 1 / 20
local SILENT_CACHE_INTERVAL = 1 / 20
local FOV_INTERVAL = 1 / 30
local VIS_CHECK_INTERVAL = 0.2
local AUTO_FIRE_CHECK = 0.05
local FOV_REFERENCE_HEIGHT = 1080

-- ======================== THEME ========================
local Theme = {
    Bg = Color3.fromRGB(28, 24, 21),
    Panel = Color3.fromRGB(36, 31, 27),
    Row = Color3.fromRGB(42, 36, 32),
    Accent = Color3.fromRGB(245, 124, 0),
    AccentDim = Color3.fromRGB(120, 62, 10),
    Text = Color3.fromRGB(238, 232, 226),
    SubText = Color3.fromRGB(165, 155, 145),
    Border = Color3.fromRGB(72, 62, 54),
    Off = Color3.fromRGB(58, 50, 44),
}

-- ======================== CLEANUP ========================
pcall(function()
    local gp = getGuiParent()
    local old = gp:FindFirstChild("MoonAimbotMenu")
    if old then
        old:Destroy()
    end
end)

-- ======================== GUI ========================
local guiParent = getGuiParent()

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MoonAimbotMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = guiParent

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = Config.Menu.Size
MainFrame.Position = Config.Menu.Position
MainFrame.BackgroundColor3 = Theme.Bg
MainFrame.BackgroundTransparency = 0.04
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Theme.Border
MainStroke.Thickness = 1
MainStroke.Transparency = 0.35
MainStroke.Parent = MainFrame

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 38)
TitleBar.BackgroundTransparency = 1
TitleBar.Parent = MainFrame

local HubTitle = Instance.new("TextLabel")
HubTitle.Size = UDim2.new(0, 120, 1, 0)
HubTitle.Position = UDim2.new(0, 14, 0, 0)
HubTitle.BackgroundTransparency = 1
HubTitle.Text = "Angel Hub"
HubTitle.TextColor3 = Theme.Text
HubTitle.TextSize = 14
HubTitle.Font = Enum.Font.GothamBold
HubTitle.TextXAlignment = Enum.TextXAlignment.Left
HubTitle.Parent = TitleBar

local SearchFrame = Instance.new("Frame")
SearchFrame.Size = UDim2.new(0, 190, 0, 24)
SearchFrame.Position = UDim2.new(0.5, -60, 0.5, -12)
SearchFrame.BackgroundColor3 = Theme.Panel
SearchFrame.BorderSizePixel = 0
SearchFrame.Parent = TitleBar
Instance.new("UICorner", SearchFrame).CornerRadius = UDim.new(0, 5)

local SearchStroke = Instance.new("UIStroke")
SearchStroke.Color = Theme.Border
SearchStroke.Thickness = 1
SearchStroke.Transparency = 0.4
SearchStroke.Parent = SearchFrame

local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(1, -20, 1, 0)
SearchBox.Position = UDim2.new(0, 18, 0, 0)
SearchBox.BackgroundTransparency = 1
SearchBox.PlaceholderText = "Search"
SearchBox.Text = ""
SearchBox.TextColor3 = Theme.Text
SearchBox.PlaceholderColor3 = Theme.SubText
SearchBox.TextSize = 11
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextXAlignment = Enum.TextXAlignment.Left
SearchBox.ClearTextOnFocus = false
SearchBox.Parent = SearchFrame

local SearchIcon = Instance.new("TextLabel")
SearchIcon.Size = UDim2.new(0, 16, 0, 16)
SearchIcon.Position = UDim2.new(0, 4, 0.5, -8)
SearchIcon.BackgroundTransparency = 1
SearchIcon.Text = "🔍"
SearchIcon.TextSize = 10
SearchIcon.TextColor3 = Theme.SubText
SearchIcon.Parent = SearchFrame

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 22, 0, 22)
MinBtn.Position = UDim2.new(1, -56, 0.5, -11)
MinBtn.BackgroundColor3 = Theme.Panel
MinBtn.Text = "—"
MinBtn.TextColor3 = Theme.Text
MinBtn.TextSize = 12
MinBtn.Font = Enum.Font.GothamBold
MinBtn.AutoButtonColor = false
MinBtn.Parent = TitleBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 4)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 22, 0, 22)
CloseBtn.Position = UDim2.new(1, -30, 0.5, -11)
CloseBtn.BackgroundColor3 = Theme.Panel
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Theme.Text
CloseBtn.TextSize = 11
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.AutoButtonColor = false
CloseBtn.Parent = TitleBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 4)

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 108, 1, -46)
Sidebar.Position = UDim2.new(0, 8, 0, 40)
Sidebar.BackgroundColor3 = Theme.Panel
Sidebar.BackgroundTransparency = 0.25
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 6)

local SidebarStroke = Instance.new("UIStroke")
SidebarStroke.Color = Theme.Border
SidebarStroke.Thickness = 1
SidebarStroke.Transparency = 0.5
SidebarStroke.Parent = Sidebar

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding = UDim.new(0, 3)
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Parent = Sidebar

local SidebarPad = Instance.new("UIPadding")
SidebarPad.PaddingTop = UDim.new(0, 6)
SidebarPad.PaddingLeft = UDim.new(0, 4)
SidebarPad.PaddingRight = UDim.new(0, 4)
SidebarPad.Parent = Sidebar

local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -124, 1, -46)
ContentArea.Position = UDim2.new(0, 116, 0, 40)
ContentArea.BackgroundColor3 = Theme.Bg
ContentArea.BackgroundTransparency = 0.2
ContentArea.BorderSizePixel = 0
ContentArea.Parent = MainFrame
Instance.new("UICorner", ContentArea).CornerRadius = UDim.new(0, 6)

local ContentStroke = Instance.new("UIStroke")
ContentStroke.Color = Theme.Border
ContentStroke.Thickness = 1
ContentStroke.Transparency = 0.55
ContentStroke.Parent = ContentArea

-- ======================== TABS ========================
local tabs = {}
local allSearchableFrames = {}

local function createTab(tabName, icon, order)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 28)
    button.BackgroundColor3 = Theme.Row
    button.BackgroundTransparency = 0.3
    button.Text = " " .. icon .. "  " .. tabName
    button.TextColor3 = Theme.SubText
    button.TextSize = 11
    button.Font = Enum.Font.GothamMedium
    button.TextXAlignment = Enum.TextXAlignment.Left
    button.AutoButtonColor = false
    button.LayoutOrder = order
    button.Parent = Sidebar
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 4)

    local content = Instance.new("ScrollingFrame")
    content.Size = UDim2.new(1, -12, 1, -12)
    content.Position = UDim2.new(0, 6, 0, 6)
    content.BackgroundTransparency = 1
    content.BorderSizePixel = 0
    content.ScrollBarThickness = 3
    content.ScrollBarImageColor3 = Theme.Accent
    content.CanvasSize = UDim2.new(0, 0, 0, 0)
    content.AutomaticCanvasSize = Enum.AutomaticSize.Y
    content.Visible = false
    content.Parent = ContentArea

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 4)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = content

    tabs[tabName] = { button = button, content = content }

    button.MouseButton1Click:Connect(function()
        for _, t in pairs(tabs) do
            t.content.Visible = false
            t.button.BackgroundColor3 = Theme.Row
            t.button.BackgroundTransparency = 0.3
            t.button.TextColor3 = Theme.SubText
        end
        content.Visible = true
        button.BackgroundColor3 = Theme.AccentDim
        button.BackgroundTransparency = 0.2
        button.TextColor3 = Theme.Accent
    end)

    return content
end

local combatTab = createTab("Combat", "⚔", 1)
local visualsTab = createTab("Visuals", "👁", 2)
local miscTab = createTab("Misc", "⚙", 3)
local colorTab = createTab("Colors", "🎨", 4)
local settingsTab = createTab("Settings", "💾", 5)
local infoTab = createTab("Info", "ℹ", 6)

tabs["Combat"].content.Visible = true
tabs["Combat"].button.BackgroundColor3 = Theme.AccentDim
tabs["Combat"].button.TextColor3 = Theme.Accent

-- ======================== TOGGLE BTN ========================
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 96, 0, 34)
ToggleBtn.Position = UDim2.new(0.5, -48, 0, 40)
ToggleBtn.BackgroundColor3 = Theme.Bg
ToggleBtn.BackgroundTransparency = 0.05
ToggleBtn.Text = "🌙 MENU"
ToggleBtn.TextColor3 = Theme.Accent
ToggleBtn.TextSize = 13
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.BorderSizePixel = 0
ToggleBtn.AutoButtonColor = false
ToggleBtn.Visible = false
ToggleBtn.Parent = ScreenGui
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 6)

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = Theme.Accent
ToggleStroke.Thickness = 1
ToggleStroke.Transparency = 0.4
ToggleStroke.Parent = ToggleBtn

-- ======================== FPS / MS ========================
local InfoPanel = Instance.new("Frame")
InfoPanel.Size = UDim2.new(0, 170, 0, 26)
InfoPanel.Position = UDim2.new(1, -180, 0, 10)
InfoPanel.BackgroundColor3 = Theme.Bg
InfoPanel.BackgroundTransparency = 0.2
InfoPanel.BorderSizePixel = 0
InfoPanel.Parent = ScreenGui
Instance.new("UICorner", InfoPanel).CornerRadius = UDim.new(0, 6)

local InfoLabel = Instance.new("TextLabel")
InfoLabel.Size = UDim2.new(1, -8, 1, 0)
InfoLabel.Position = UDim2.new(0, 4, 0, 0)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Text = "FPS: -- | MS: --"
InfoLabel.TextColor3 = Theme.Accent
InfoLabel.TextSize = 12
InfoLabel.Font = Enum.Font.GothamBold
InfoLabel.TextXAlignment = Enum.TextXAlignment.Center
InfoLabel.Parent = InfoPanel

-- ======================== UI HELPERS ========================
local toggleSetters = {}
local sliderSetters = {}
local dropdownSetters = {}
local colorSetters = {}

local function MakeSection(parent, text)
    local S = Instance.new("TextLabel")
    S.Size = UDim2.new(1, 0, 0, 20)
    S.BackgroundTransparency = 1
    S.Text = "  " .. text
    S.TextColor3 = Theme.SubText
    S.TextSize = 10
    S.Font = Enum.Font.GothamBold
    S.TextXAlignment = Enum.TextXAlignment.Left
    S.LayoutOrder = #parent:GetChildren()
    S.Parent = parent
    return S
end

local function MakeItem(parent, name, description, default, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, 26)
    Frame.BackgroundColor3 = Theme.Row
    Frame.BackgroundTransparency = 0.35
    Frame.BorderSizePixel = 0
    Frame.Parent = parent
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 4)
    Frame.Name = "Ctrl_" .. name

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -55, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Theme.Text
    Label.TextSize = 11
    Label.Font = Enum.Font.GothamMedium
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0, 30, 0, 14)
    Btn.Position = UDim2.new(1, -38, 0.5, -7)
    Btn.BackgroundColor3 = default and Theme.Accent or Theme.Off
    Btn.Text = ""
    Btn.AutoButtonColor = false
    Btn.Parent = Frame
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(1, 0)

    local Dot = Instance.new("Frame")
    Dot.Size = UDim2.new(0, 10, 0, 10)
    Dot.Position = default and UDim2.new(1, -12, 0.5, -5) or UDim2.new(0, 2, 0.5, -5)
    Dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Dot.BorderSizePixel = 0
    Dot.Parent = Btn
    Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

    local state = default

    local function refresh()
        Btn.BackgroundColor3 = state and Theme.Accent or Theme.Off
        Dot.Position = state and UDim2.new(1, -12, 0.5, -5) or UDim2.new(0, 2, 0.5, -5)
    end

    local function setState(newState)
        state = newState
        refresh()
        if callback then
            callback(state)
        end
    end

    toggleSetters[name] = setState
    Btn.MouseButton1Click:Connect(function()
        setState(not state)
    end)

    table.insert(allSearchableFrames, { frame = Frame, name = name:lower(), tab = parent })
    return Frame
end

local function MakeSlider(parent, name, description, min, max, default, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, 34)
    Frame.BackgroundColor3 = Theme.Row
    Frame.BackgroundTransparency = 0.35
    Frame.BorderSizePixel = 0
    Frame.Parent = parent
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 4)
    Frame.Name = "Ctrl_" .. name

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.6, -10, 0, 16)
    Label.Position = UDim2.new(0, 10, 0, 2)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Theme.Text
    Label.TextSize = 11
    Label.Font = Enum.Font.GothamMedium
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local ValueLbl = Instance.new("TextLabel")
    ValueLbl.Size = UDim2.new(0.4, -10, 0, 16)
    ValueLbl.Position = UDim2.new(0.6, 0, 0, 2)
    ValueLbl.BackgroundTransparency = 1
    ValueLbl.Text = tostring(default)
    ValueLbl.TextColor3 = Theme.Accent
    ValueLbl.TextSize = 10
    ValueLbl.Font = Enum.Font.GothamBold
    ValueLbl.TextXAlignment = Enum.TextXAlignment.Right
    ValueLbl.Parent = Frame

    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.new(1, -20, 0, 4)
    Bar.Position = UDim2.new(0, 10, 0, 24)
    Bar.BackgroundColor3 = Theme.Off
    Bar.BorderSizePixel = 0
    Bar.Parent = Frame
    Instance.new("UICorner", Bar).CornerRadius = UDim.new(1, 0)

    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    Fill.BackgroundColor3 = Theme.Accent
    Fill.BorderSizePixel = 0
    Fill.Parent = Bar
    Instance.new("UICorner", Fill).CornerRadius = UDim.new(1, 0)

    local dragging = false

    local function setValByValue(value)
        local rel = math.clamp((value - min) / (max - min), 0, 1)
        Fill.Size = UDim2.new(rel, 0, 1, 0)
        ValueLbl.Text = tostring(value)
        if callback then
            callback(value)
        end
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

    table.insert(allSearchableFrames, { frame = Frame, name = name:lower(), tab = parent })
    return Frame
end

local function MakeDropdown(parent, name, description, options, default, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, 28)
    Frame.BackgroundColor3 = Theme.Row
    Frame.BackgroundTransparency = 0.35
    Frame.BorderSizePixel = 0
    Frame.Parent = parent
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 4)
    Frame.Name = "Ctrl_" .. name

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -100, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Theme.Text
    Label.TextSize = 11
    Label.Font = Enum.Font.GothamMedium
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0, 82, 0, 18)
    Btn.Position = UDim2.new(1, -88, 0.5, -9)
    Btn.BackgroundColor3 = Theme.Panel
    Btn.Text = default .. " ▾"
    Btn.TextColor3 = Theme.Text
    Btn.TextSize = 10
    Btn.Font = Enum.Font.GothamBold
    Btn.AutoButtonColor = false
    Btn.Parent = Frame
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 4)

    local bStroke = Instance.new("UIStroke")
    bStroke.Color = Theme.Border
    bStroke.Thickness = 1
    bStroke.Parent = Btn

    local idx = 1
    for i, opt in ipairs(options) do
        if opt == default then
            idx = i
            break
        end
    end

    local function setByValue(value)
        for i, opt in ipairs(options) do
            if opt == value then
                idx = i
                Btn.Text = value .. " ▾"
                if callback then
                    callback(value)
                end
                break
            end
        end
    end

    dropdownSetters[name] = setByValue

    Btn.MouseButton1Click:Connect(function()
        idx = (idx % #options) + 1
        Btn.Text = options[idx] .. " ▾"
        if callback then
            callback(options[idx])
        end
    end)

    table.insert(allSearchableFrames, { frame = Frame, name = name:lower(), tab = parent })
    return Frame
end

local function MakeColorPicker(parent, name, defaultColor, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, 46)
    Frame.BackgroundColor3 = Theme.Row
    Frame.BackgroundTransparency = 0.35
    Frame.BorderSizePixel = 0
    Frame.Parent = parent
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 4)
    Frame.Name = "Ctrl_" .. name

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -80, 0, 18)
    Label.Position = UDim2.new(0, 10, 0, 4)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Theme.Text
    Label.TextSize = 11
    Label.Font = Enum.Font.GothamMedium
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local currentColor = defaultColor

    local hexBox = Instance.new("TextBox")
    hexBox.Size = UDim2.new(0, 60, 0, 16)
    hexBox.Position = UDim2.new(1, -68, 0, 4)
    hexBox.BackgroundColor3 = Theme.Panel
    hexBox.Text = "#" .. defaultColor:ToHex()
    hexBox.TextColor3 = Theme.Accent
    hexBox.TextSize = 9
    hexBox.Font = Enum.Font.GothamBold
    hexBox.ClearTextOnFocus = false
    hexBox.Parent = Frame
    Instance.new("UICorner", hexBox).CornerRadius = UDim.new(0, 3)

    local colorRow = Instance.new("Frame")
    colorRow.Size = UDim2.new(1, -20, 0, 18)
    colorRow.Position = UDim2.new(0, 10, 0, 22)
    colorRow.BackgroundTransparency = 1
    colorRow.Parent = Frame

    local rowLayout = Instance.new("UIListLayout")
    rowLayout.FillDirection = Enum.FillDirection.Horizontal
    rowLayout.Padding = UDim.new(0, 4)
    rowLayout.Parent = colorRow

    local function applyColor(c)
        currentColor = c
        hexBox.Text = "#" .. c:ToHex()
        if callback then
            callback(c)
        end
    end

    for _, preset in ipairs(PRESET_COLORS) do
        local swatch = Instance.new("TextButton")
        swatch.Size = UDim2.new(0, 15, 0, 15)
        swatch.BackgroundColor3 = preset.color
        swatch.Text = ""
        swatch.AutoButtonColor = false
        swatch.Parent = colorRow
        Instance.new("UICorner", swatch).CornerRadius = UDim.new(1, 0)
        swatch.MouseButton1Click:Connect(function()
            applyColor(preset.color)
        end)
    end

    hexBox.FocusLost:Connect(function()
        local hex = hexBox.Text:gsub("#", "")
        if #hex == 6 and hex:match("^%x+$") then
            local ok, c = pcall(function()
                return Color3.fromHex(hex)
            end)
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
    table.insert(allSearchableFrames, { frame = Frame, name = name:lower(), tab = parent })
    return Frame
end

local function MakeButton(parent, text, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 26)
    Btn.BackgroundColor3 = Theme.Panel
    Btn.Text = text
    Btn.TextColor3 = Theme.Text
    Btn.TextSize = 11
    Btn.Font = Enum.Font.GothamBold
    Btn.AutoButtonColor = false
    Btn.LayoutOrder = #parent:GetChildren()
    Btn.Parent = parent
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 4)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Theme.Border
    stroke.Thickness = 1
    stroke.Parent = Btn

    Btn.MouseButton1Click:Connect(function()
        Btn.BackgroundColor3 = Theme.Accent
        task.wait(0.12)
        Btn.BackgroundColor3 = Theme.Panel
        callback()
    end)

    table.insert(allSearchableFrames, { frame = Btn, name = text:lower(), tab = parent })
    return Btn
end

-- ======================== KEYBIND ========================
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
    Frame.Size = UDim2.new(1, 0, 0, 26)
    Frame.BackgroundColor3 = Theme.Row
    Frame.BackgroundTransparency = 0.35
    Frame.BorderSizePixel = 0
    Frame.Parent = parent
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 4)
    Frame.Name = "Ctrl_" .. name

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -90, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Theme.Text
    Label.TextSize = 11
    Label.Font = Enum.Font.GothamMedium
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0, 72, 0, 18)
    Btn.Position = UDim2.new(1, -78, 0.5, -9)
    Btn.BackgroundColor3 = Theme.Panel
    Btn.Text = defaultKey.Name
    Btn.TextColor3 = Theme.Accent
    Btn.TextSize = 10
    Btn.Font = Enum.Font.GothamBold
    Btn.AutoButtonColor = false
    Btn.Parent = Frame
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 4)

    Btn.MouseButton1Click:Connect(function()
        Btn.Text = "..."
        capturingKeybind = {
            callback = function(kc)
                Btn.Text = kc.Name
                callback(kc)
            end
        }
    end)

    table.insert(allSearchableFrames, { frame = Frame, name = name:lower(), tab = parent })
    return Btn
end

-- ======================== SEARCH FILTER ========================
SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
    local q = SearchBox.Text:lower():gsub("%s+", "")
    if q == "" then
        for _, item in ipairs(allSearchableFrames) do
            item.frame.Visible = true
        end
        return
    end

    local firstMatchTab = nil
    for _, item in ipairs(allSearchableFrames) do
        local match = item.name:find(q, 1, true) ~= nil
        item.frame.Visible = match
        if match and not firstMatchTab then
            for tabName, tabData in pairs(tabs) do
                if tabData.content == item.tab then
                    firstMatchTab = tabName
                    break
                end
            end
        end
    end

    if firstMatchTab then
        tabs[firstMatchTab].button.MouseButton1Click:Fire()
    end
end)

-- ======================== TAB CONTENT ========================
MakeSection(combatTab, "Combat / Aimbot")

MakeItem(combatTab, "Aimbot Enabled", "", Config.Aimbot.Enabled, function(v)
    Config.Aimbot.Enabled = v
end)

MakeSlider(combatTab, "FOV Radius", "", 20, 1500, Config.Aimbot.FOV, function(v)
    Config.Aimbot.FOV = v
end)

MakeSlider(combatTab, "Smoothness %", "", 1, 100, math.floor(Config.Aimbot.Smoothness * 100), function(v)
    Config.Aimbot.Smoothness = v / 100
end)

MakeDropdown(combatTab, "Aim Mode", "", { "Always", "Hold RMB" }, Config.Aimbot.AimMode, function(v)
    Config.Aimbot.AimMode = v
end)

MakeDropdown(combatTab, "Aim Part", "", { "Head", "Torso", "Closest" }, Config.Aimbot.TargetPart, function(v)
    Config.Aimbot.TargetPart = v
end)

MakeDropdown(combatTab, "FOV Shape", "", { "Circle", "Square" }, Config.Aimbot.FOVShape, function(v)
    Config.Aimbot.FOVShape = v
end)

MakeItem(combatTab, "Team Check", "", Config.Aimbot.TeamCheck, function(v)
    Config.Aimbot.TeamCheck = v
end)

MakeItem(combatTab, "Wall Check", "", Config.Aimbot.WallCheck, function(v)
    Config.Aimbot.WallCheck = v
end)

MakeSlider(combatTab, "Max Distance", "", 100, 5000, Config.Aimbot.MaxDistance, function(v)
    Config.Aimbot.MaxDistance = v
end)

MakeSection(combatTab, "Combat / Silent Aim")

MakeItem(combatTab, "Silent Aim Enabled", "", Config.SilentAim.Enabled, function(v)
    Config.SilentAim.Enabled = v
end)

MakeDropdown(combatTab, "Silent Mode", "", { "On Shoot", "Auto" }, Config.SilentAim.Mode, function(v)
    Config.SilentAim.Mode = v
end)

MakeDropdown(combatTab, "Ray Method", "", {
    "Auto",
    "Raycast",
    "FindPartOnRay",
    "FindPartOnRayWithIgnoreList",
    "FindPartOnRayWithWhitelist",
    "Spherecast",
    "Blockcast",
    "Mouse.Hit",
    "ViewportPointToRay",
    "ScreenPointToRay",
}, Config.SilentAim.RayMethod, function(v)
    Config.SilentAim.RayMethod = v
end)

MakeDropdown(combatTab, "Silent Part", "", { "Head", "Torso", "Closest" }, Config.SilentAim.TargetPart, function(v)
    Config.SilentAim.TargetPart = v
end)

MakeSlider(combatTab, "Silent FOV", "", 20, 1500, Config.SilentAim.FOV, function(v)
    Config.SilentAim.FOV = v
end)

MakeItem(combatTab, "Silent Team Check", "", Config.SilentAim.TeamCheck, function(v)
    Config.SilentAim.TeamCheck = v
end)

MakeItem(combatTab, "Silent Wall Check", "", Config.SilentAim.WallCheck, function(v)
    Config.SilentAim.WallCheck = v
end)

MakeSlider(combatTab, "Silent Max Distance", "", 100, 5000, Config.SilentAim.MaxDistance, function(v)
    Config.SilentAim.MaxDistance = v
end)

MakeSlider(combatTab, "Auto Fire Delay", "", 100, 1000, math.floor(Config.SilentAim.AutoFireDelay * 1000), function(v)
    Config.SilentAim.AutoFireDelay = v / 1000
end)

MakeSlider(combatTab, "Hit Chance %", "", 0, 100, Config.SilentAim.HitChance, function(v)
    Config.SilentAim.HitChance = v
end)

MakeItem(combatTab, "Prediction", "", Config.SilentAim.Prediction, function(v)
    Config.SilentAim.Prediction = v
end)

MakeSlider(combatTab, "Prediction Amount", "", 0, 100, math.floor(Config.SilentAim.PredictionAmount * 100), function(v)
    Config.SilentAim.PredictionAmount = v / 100
end)

MakeItem(combatTab, "CFrame Hook (projectile)", "", Config.SilentAim.CFrameHook, function(v)
    Config.SilentAim.CFrameHook = v
end)

MakeSection(visualsTab, "Visuals / ESP (Photo Style)")

MakeItem(visualsTab, "ESP Enabled", "", Config.ESP.Enabled, function(v)
    Config.ESP.Enabled = v
end)

MakeItem(visualsTab, "Box", "", Config.ESP.Box, function(v)
    Config.ESP.Box = v
end)

MakeItem(visualsTab, "Highlight", "", Config.ESP.Highlight, function(v)
    Config.ESP.Highlight = v
end)

MakeItem(visualsTab, "Visibility Check", "", Config.ESP.VisibilityCheck, function(v)
    Config.ESP.VisibilityCheck = v
end)

MakeItem(visualsTab, "Name", "", Config.ESP.Name, function(v)
    Config.ESP.Name = v
end)

MakeItem(visualsTab, "Distance", "", Config.ESP.Distance, function(v)
    Config.ESP.Distance = v
end)

MakeItem(visualsTab, "Health Bar (thin)", "", Config.ESP.Health, function(v)
    Config.ESP.Health = v
end)

MakeItem(visualsTab, "Tracer", "", Config.ESP.Tracer, function(v)
    Config.ESP.Tracer = v
end)

MakeItem(visualsTab, "Team Check", "", Config.ESP.TeamCheck, function(v)
    Config.ESP.TeamCheck = v
end)

MakeSlider(visualsTab, "ESP Max Distance", "", 100, 5000, Config.ESP.MaxDistance, function(v)
    Config.ESP.MaxDistance = v
end)

MakeSection(miscTab, "Misc / 360 Spin")

MakeItem(miscTab, "Spin 360 Enabled", "", Config.Extra.Spin, function(v)
    Config.Extra.Spin = v
end)

MakeSlider(miscTab, "Spin Speed", "", 60, 2000, Config.Extra.SpinSpeed, function(v)
    Config.Extra.SpinSpeed = v
end)

MakeKeybind(miscTab, "Spin Keybind", Config.Extra.SpinKeybind, function(kc)
    Config.Extra.SpinKeybind = kc
end)

MakeItem(miscTab, "Anti-AFK", "", Config.Extra.AntiAFK, function(v)
    Config.Extra.AntiAFK = v
end)

MakeSection(colorTab, "Colors / FOV")

MakeColorPicker(colorTab, "Aimbot FOV", Config.Aimbot.FOVColor, function(c)
    Config.Aimbot.FOVColor = c
end)

MakeColorPicker(colorTab, "Silent FOV", Config.SilentAim.FOVColor, function(c)
    Config.SilentAim.FOVColor = c
end)

MakeSection(colorTab, "Colors / ESP")

MakeColorPicker(colorTab, "ESP Box Color", Config.ESP.BoxColor, function(c)
    Config.ESP.BoxColor = c
end)

MakeColorPicker(colorTab, "Highlight Fill", Config.ESP.HighlightColor, function(c)
    Config.ESP.HighlightColor = c
end)

MakeColorPicker(colorTab, "Highlight Outline", Config.ESP.OutlineColor, function(c)
    Config.ESP.OutlineColor = c
end)

MakeColorPicker(colorTab, "Visible Color", Config.ESP.VisibleColor, function(c)
    Config.ESP.VisibleColor = c
end)

MakeColorPicker(colorTab, "Not Visible Color", Config.ESP.NotVisibleColor, function(c)
    Config.ESP.NotVisibleColor = c
end)

MakeColorPicker(colorTab, "Health Border", Config.ESP.HealthBorderColor, function(c)
    Config.ESP.HealthBorderColor = c
end)

MakeSection(settingsTab, "Settings / Keybinds")

MakeKeybind(settingsTab, "ESP Toggle Key", Config.Extra.ESPKeybind, function(kc)
    Config.Extra.ESPKeybind = kc
end)

MakeKeybind(settingsTab, "Aimbot Toggle Key", Config.Extra.AimbotKeybind, function(kc)
    Config.Extra.AimbotKeybind = kc
end)

MakeKeybind(settingsTab, "Silent Toggle Key", Config.Extra.SilentKeybind, function(kc)
    Config.Extra.SilentKeybind = kc
end)

local selectedSlot = "Slot 1"
MakeSection(settingsTab, "Settings / Config (3 Slot)")

MakeDropdown(settingsTab, "Config Slot", "", { "Slot 1", "Slot 2", "Slot 3" }, "Slot 1", function(v)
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
                    if not ok then
                        Config[section][k] = v
                    end
                else
                    if Config[section][k] ~= nil then
                        Config[section][k] = v
                    end
                end
            end
        end
    end
end

MakeButton(settingsTab, "💾 Save Config", function()
    if not hasFileIO then
        return
    end
    local slotNum = string.match(selectedSlot, "%d+")
    pcall(function()
        writefile("moon_v20_slot" .. slotNum .. ".json", HttpService:JSONEncode(encodeConfig()))
    end)
end)

MakeButton(settingsTab, "📂 Load Config", function()
    if not hasFileIO then
        return
    end
    local slotNum = string.match(selectedSlot, "%d+")
    local fileName = "moon_v20_slot" .. slotNum .. ".json"
    if not isfile(fileName) then
        return
    end
    pcall(function()
        decodeConfig(HttpService:JSONDecode(readfile(fileName)))
    end)
end)

MakeSection(infoTab, "System / Info")

local sysLbl = Instance.new("TextLabel")
sysLbl.Size = UDim2.new(1, 0, 0, 140)
sysLbl.BackgroundColor3 = Theme.Row
sysLbl.BackgroundTransparency = 0.35
sysLbl.Text = "Moon v20 — Universal Silent Aim\n" ..
    "Drawing: " .. (hasDrawing and "✓" or "✗") .. "\n" ..
    "Hook: " .. (hasHook and "✓" or "✗") .. "\n" ..
    "checkcaller: " .. (hasCheckCaller and "✓" or "✗") .. "\n" ..
    "File I/O: " .. (hasFileIO and "✓" or "✗") .. "\n" ..
    "mouse1click: " .. (hasMouse1Click and "✓" or "✗")
sysLbl.TextColor3 = Theme.Text
sysLbl.TextSize = 11
sysLbl.Font = Enum.Font.Gotham
sysLbl.TextXAlignment = Enum.TextXAlignment.Left
sysLbl.TextWrapped = true
sysLbl.Parent = infoTab
Instance.new("UICorner", sysLbl).CornerRadius = UDim.new(0, 4)

-- ======================== DRAG ========================
local dragStart, startPos

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragStart = nil
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragStart and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

-- ======================== TOGGLE BTN DRAG ========================
local toggleDrag, toggleStartPos, toggleClickPos

ToggleBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        toggleClickPos = input.Position
        toggleStartPos = ToggleBtn.Position
        toggleDrag = input.Position
        ToggleBtn.BackgroundColor3 = Theme.AccentDim
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if toggleDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - toggleDrag
        ToggleBtn.Position = UDim2.new(
            toggleStartPos.X.Scale, toggleStartPos.X.Offset + delta.X,
            toggleStartPos.Y.Scale, toggleStartPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        ToggleBtn.BackgroundColor3 = Theme.Bg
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

MinBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    ToggleBtn.Visible = true
end)

CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    ToggleBtn.Visible = true
end)

-- ======================== HELPERS ========================
local function getCam()
    return Workspace.CurrentCamera
end

local function sameTeam(player, checkEnabled)
    if not checkEnabled then
        return false
    end
    if player.Team == nil or LocalPlayer.Team == nil then
        return false
    end
    return player.Team == LocalPlayer.Team
end

local function worldToScreen(pos, cam)
    local c = cam or getCam()
    if not c then
        return Vector2.zero, false
    end
    local screen, onScreen = c:WorldToViewportPoint(pos)
    return Vector2.new(screen.X, screen.Y), onScreen
end

local function getFovRadius(fov)
    local cam = getCam()
    if not cam then
        return 0
    end
    local minDim = math.min(cam.ViewportSize.X, cam.ViewportSize.Y)
    return (fov / 2) * (minDim / FOV_REFERENCE_HEIGHT)
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function hasLOS(char, targetPart)
    if not char or not targetPart then
        return false
    end
    local filter = { char }
    if LocalPlayer.Character then
        table.insert(filter, LocalPlayer.Character)
    end
    rayParams.FilterDescendantsInstances = filter
    local cam = getCam()
    if not cam then
        return false
    end
    return Workspace:Raycast(cam.CFrame.Position, targetPart.Position - cam.CFrame.Position, rayParams) == nil
end

local rmbHeld = false
UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        rmbHeld = true
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        rmbHeld = false
    end
end)

-- ======================== KEYBIND HANDLERS ========================
UserInputService.InputBegan:Connect(function(input, processed)
    if processed or capturingKeybind then
        return
    end
    if input.UserInputType ~= Enum.UserInputType.Keyboard then
        return
    end

    if input.KeyCode == Config.Extra.ESPKeybind then
        local s = toggleSetters["ESP Enabled"]
        if s then
            s(not Config.ESP.Enabled)
        end
    elseif input.KeyCode == Config.Extra.AimbotKeybind then
        local s = toggleSetters["Aimbot Enabled"]
        if s then
            s(not Config.Aimbot.Enabled)
        end
    elseif input.KeyCode == Config.Extra.SilentKeybind then
        local s = toggleSetters["Silent Aim Enabled"]
        if s then
            s(not Config.SilentAim.Enabled)
        end
    elseif input.KeyCode == Config.Extra.SpinKeybind then
        local s = toggleSetters["Spin 360 Enabled"]
        if s then
            s(not Config.Extra.Spin)
        end
    end
end)

-- ======================== CHARACTER CACHE ========================
local partsCache = {}

local function refreshParts(player)
    local char = player.Character
    if not char then
        partsCache[player] = nil
        return
    end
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
    if player == LocalPlayer then
        return
    end
    refreshParts(player)
    player.CharacterAdded:Connect(function()
        task.wait(0.3)
        refreshParts(player)
    end)
    player.CharacterRemoving:Connect(function()
        partsCache[player] = nil
    end)
end

for _, p in ipairs(Players:GetPlayers()) do
    watchPlayer(p)
end
Players.PlayerAdded:Connect(watchPlayer)

-- ======================== 360 SPIN ========================
local spinAngle = 0
local spinActive = false
local spinHRP = nil
local spinHum = nil

local function updateSpinRefs()
    local char = LocalPlayer.Character
    if not char then
        spinHRP = nil
        spinHum = nil
        return
    end
    spinHRP = char:FindFirstChild("HumanoidRootPart")
    spinHum = char:FindFirstChildOfClass("Humanoid")
end

LocalPlayer.CharacterAdded:Connect(function()
    updateSpinRefs()
end)
LocalPlayer.CharacterRemoving:Connect(function()
    spinHRP = nil
    spinHum = nil
    spinActive = false
end)
updateSpinRefs()

RunService.RenderStepped:Connect(function(dt)
    if not Config.Extra.Spin then
        if spinActive then
            spinActive = false
            spinAngle = 0
            if spinHum then
                spinHum.AutoRotate = true
            end
        end
        return
    end
    if not spinHRP or not spinHRP.Parent then
        updateSpinRefs()
        return
    end
    if not spinActive then
        spinActive = true
        if spinHum then
            spinHum.AutoRotate = false
        end
    end
    spinAngle = (spinAngle + math.rad(Config.Extra.SpinSpeed) * dt) % (2 * math.pi)
    spinHRP.CFrame = CFrame.new(spinHRP.Position) * CFrame.Angles(0, spinAngle, 0)
end)

-- ======================== PHOTO-STYLE ESP ========================
local ESPData = {}

local function hideESP(d)
    if d.hl then
        d.hl.Enabled = false
    end
    if d.box then
        d.box.Visible = false
    end
    if d.hBg then
        d.hBg.Visible = false
    end
    if d.hFill then
        d.hFill.Visible = false
    end
    if d.name then
        d.name.Visible = false
    end
    if d.bottomBg then
        d.bottomBg.Visible = false
    end
    if d.bottomBar then
        d.bottomBar.Visible = false
    end
    if d.tracer then
        d.tracer.Visible = false
    end
end

local function cleanupESP(player)
    local d = ESPData[player]
    if not d then
        return
    end
    if d.hl then
        pcall(function()
            d.hl:Destroy()
        end)
    end
    for _, key in ipairs({ "box", "hBg", "hFill", "name", "bottomBar", "bottomBg", "tracer" }) do
        if d[key] then
            pcall(function()
                d[key]:Remove()
            end)
        end
    end
    ESPData[player] = nil
end

local function createESP(player, char, head, hrp, hum)
    local d = {
        char = char,
        head = head,
        hrp = hrp,
        hum = hum,
        lastDist = -1,
        lastVisCheck = 0,
        cachedVisible = false,
    }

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
    d.hl = hl

    if hasDrawing then
        local box = Drawing.new("Square")
        box.Thickness = 1.5
        box.Filled = false
        box.Color = Config.ESP.BoxColor
        box.Transparency = 1
        box.Visible = false

        local hBg = Drawing.new("Square")
        hBg.Thickness = 1
        hBg.Filled = true
        hBg.Color = Color3.fromRGB(0, 0, 0)
        hBg.Transparency = 1
        hBg.Visible = false

        local hFill = Drawing.new("Square")
        hFill.Thickness = 1
        hFill.Filled = true
        hFill.Color = Color3.fromRGB(0, 230, 0)
        hFill.Transparency = 1
        hFill.Visible = false

        local name = Drawing.new("Text")
        name.Size = 14
        name.Center = true
        name.Outline = true
        name.OutlineColor = Color3.fromRGB(0, 0, 0)
        name.Color = Color3.fromRGB(255, 255, 255)
        name.Visible = false

        local bottomBg = Drawing.new("Square")
        bottomBg.Thickness = 1
        bottomBg.Filled = true
        bottomBg.Color = Color3.fromRGB(20, 20, 20)
        bottomBg.Transparency = 1
        bottomBg.Visible = false

        local bottomBar = Drawing.new("Square")
        bottomBar.Thickness = 1
        bottomBar.Filled = true
        bottomBar.Color = Color3.fromRGB(235, 235, 235)
        bottomBar.Transparency = 1
        bottomBar.Visible = false

        local tracer = Drawing.new("Line")
        tracer.Thickness = 1
        tracer.Color = Config.ESP.BoxColor
        tracer.Transparency = 0.6
        tracer.Visible = false

        d.box = box
        d.hBg = hBg
        d.hFill = hFill
        d.name = name
        d.bottomBg = bottomBg
        d.bottomBar = bottomBar
        d.tracer = tracer
    end

    ESPData[player] = d

    hum.HealthChanged:Connect(function(hp)
        local data = ESPData[player]
        if not data or data.char ~= char then
            return
        end
        data.pct = math.clamp(hp / math.max(hum.MaxHealth, 1), 0, 1)
    end)
    d.pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
end

local function attachESP(player)
    if player == LocalPlayer then
        return
    end
    local char = player.Character
    if not char then
        return
    end
    local head = char:FindFirstChild("Head")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not (head and hrp and hum) then
        return
    end
    local existing = ESPData[player]
    if existing and existing.char == char then
        return
    end
    if existing then
        cleanupESP(player)
    end
    createESP(player, char, head, hrp, hum)
end

local function watchPlayerESP(player)
    if player == LocalPlayer then
        return
    end
    if player.Character then
        attachESP(player)
    end
    player.CharacterAdded:Connect(function()
        task.wait(0.3)
        attachESP(player)
    end)
    player.CharacterRemoving:Connect(function()
        cleanupESP(player)
    end)
end

for _, p in ipairs(Players:GetPlayers()) do
    watchPlayerESP(p)
end
Players.PlayerAdded:Connect(watchPlayerESP)

local espUpdateTimer = 0
RunService.Heartbeat:Connect(function(dt)
    espUpdateTimer = espUpdateTimer + dt
    if espUpdateTimer < ESP_UPDATE_INTERVAL then
        return
    end
    espUpdateTimer = 0

    local cam = getCam()
    if not cam then
        return
    end
    local camPos = cam.CFrame.Position
    local camLook = cam.CFrame.LookVector
    local now = tick()

    for player, d in pairs(ESPData) do
        if not d.char or not d.char.Parent then
            cleanupESP(player)
            continue
        end

        local visible = Config.ESP.Enabled
        if visible and sameTeam(player, Config.ESP.TeamCheck) then
            visible = false
        end

        local dist = 0
        local behindCam = false
        if visible then
            local hrp = d.hrp
            if hrp and hrp.Parent then
                local toPlayer = hrp.Position - camPos
                dist = toPlayer.Magnitude
                if dist > Config.ESP.MaxDistance then
                    visible = false
                end
                if toPlayer:Dot(camLook) < 0 then
                    behindCam = true
                end
            else
                visible = false
            end
        end

        if behindCam or not visible then
            hideESP(d)
            continue
        end

        if d.hl then
            local hlOn = Config.ESP.Highlight
            if d.hl.Enabled ~= hlOn then
                d.hl.Enabled = hlOn
            end
            if hlOn then
                d.hl.FillColor = Config.ESP.HighlightColor
                d.hl.OutlineColor = Config.ESP.OutlineColor
            end
        end

        local topPos, topOn = worldToScreen(d.head.Position + Vector3.new(0, 0.5, 0), cam)
        local botPos, botOn = worldToScreen(d.hrp.Position - Vector3.new(0, 2.8, 0), cam)

        if not (topOn and botOn) then
            hideESP(d)
            continue
        end

        local height = math.abs(botPos.Y - topPos.Y)
        local width = math.max(6, height * 0.55)
        local boxPos = Vector2.new(topPos.X - width / 2, topPos.Y)

        local visColor = Config.ESP.BoxColor
        if Config.ESP.VisibilityCheck then
            if now - d.lastVisCheck >= VIS_CHECK_INTERVAL then
                d.lastVisCheck = now
                d.cachedVisible = hasLOS(d.char, d.head)
            end
            if d.cachedVisible then
                visColor = Config.ESP.VisibleColor
            else
                visColor = Config.ESP.NotVisibleColor
            end
        end

        if hasDrawing and d.box then
            d.box.Visible = Config.ESP.Box
            if Config.ESP.Box then
                d.box.Color = visColor
                d.box.Size = Vector2.new(width, height)
                d.box.Position = boxPos
            end

            d.hBg.Visible = Config.ESP.Health
            d.hFill.Visible = Config.ESP.Health
            if Config.ESP.Health then
                local barW = 3
                local barX = boxPos.X - barW - 3
                local pct = math.clamp(d.pct or 1, 0, 1)
                d.hBg.Color = Config.ESP.HealthBorderColor
                d.hBg.Size = Vector2.new(barW + 1, height)
                d.hBg.Position = Vector2.new(barX - 1, boxPos.Y)
                d.hFill.Color = Color3.fromRGB(0, 220, 0)
                d.hFill.Size = Vector2.new(barW, height * pct)
                d.hFill.Position = Vector2.new(barX, boxPos.Y + height * (1 - pct))
            end

            d.name.Visible = Config.ESP.Name
            if Config.ESP.Name then
                d.name.Text = player.Name
                d.name.Position = Vector2.new(topPos.X, boxPos.Y - 16)
            end

            local bottomOn = Config.ESP.Distance
            d.bottomBg.Visible = bottomOn
            d.bottomBar.Visible = bottomOn
            if bottomOn then
                local bw = width * 1.15
                local bx = topPos.X - bw / 2
                local by = botPos.Y + 3
                d.bottomBg.Color = Color3.fromRGB(15, 15, 15)
                d.bottomBg.Size = Vector2.new(bw, 8)
                d.bottomBg.Position = Vector2.new(bx, by)
                d.bottomBar.Color = Color3.fromRGB(240, 240, 240)
                d.bottomBar.Size = Vector2.new(bw - 2, 6)
                d.bottomBar.Position = Vector2.new(bx + 1, by + 1)
            end

            d.tracer.Visible = Config.ESP.Tracer
            if d.tracer.Visible then
                d.tracer.Color = visColor
                d.tracer.From = Vector2.new(topPos.X, botPos.Y + 11)
                d.tracer.To = Vector2.new(topPos.X, cam.ViewportSize.Y)
            end
        end
    end
end)

-- ======================== TARGET PICKER ========================
local function pickTargetPart(data, center, mode, cam)
    if mode == "Head" then
        return data.head
    elseif mode == "Torso" then
        return data.hrp
    else
        local headScreen, headOn = worldToScreen(data.head.Position, cam)
        local hrpScreen, hrpOn = worldToScreen(data.hrp.Position, cam)
        if not headOn then
            return data.hrp
        end
        if not hrpOn then
            return data.head
        end
        return ((headScreen - center).Magnitude < (hrpScreen - center).Magnitude) and data.head or data.hrp
    end
end

-- ======================== AIMBOT ========================
local currentAimTarget = nil

local function findBestAimTarget()
    local cam = getCam()
    if not cam then
        return nil
    end
    local best, bestDist = nil, math.huge
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local fovRadius = getFovRadius(Config.Aimbot.FOV)
    local camPos = cam.CFrame.Position

    for player, data in pairs(partsCache) do
        if data.hum.Health <= 0 then
            continue
        end
        if sameTeam(player, Config.Aimbot.TeamCheck) then
            continue
        end
        local targetPart = pickTargetPart(data, center, Config.Aimbot.TargetPart, cam)
        if not targetPart then
            continue
        end
        if (camPos - targetPart.Position).Magnitude > Config.Aimbot.MaxDistance then
            continue
        end
        if Config.Aimbot.WallCheck and not hasLOS(data.char, targetPart) then
            continue
        end
        local screenPos, onScreen = worldToScreen(targetPart.Position, cam)
        if not onScreen then
            continue
        end
        local screenDist = (screenPos - center).Magnitude
        if screenDist <= fovRadius and screenDist < bestDist then
            best = targetPart
            bestDist = screenDist
        end
    end
    return best
end

local aimbotTimer = 0
RunService:BindToRenderStep("MoonAimbotCam", Enum.RenderPriority.Camera.Value + 1, function(dt)
    if not Config.Aimbot.Enabled then
        currentAimTarget = nil
        return
    end
    if Config.Aimbot.AimMode == "Hold RMB" and not rmbHeld then
        currentAimTarget = nil
        return
    end

    aimbotTimer = aimbotTimer + dt
    if aimbotTimer >= AIMBOT_TARGET_INTERVAL then
        aimbotTimer = 0
        currentAimTarget = findBestAimTarget()
    end

    if not currentAimTarget or not currentAimTarget.Parent then
        currentAimTarget = nil
        return
    end

    local cam = getCam()
    if not cam then
        return
    end

    cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, currentAimTarget.Position), Config.Aimbot.Smoothness)
end)

-- ======================== SILENT AIM (UNIVERSAL) ========================
local function getSilentDirection(origin, pos)
    local dir = pos - origin
    if dir.Magnitude < 0.01 then
        return Vector3.new(0, 0, -1000)
    end
    return dir.Unit * 1000
end

local function calculateChance(percent)
    percent = math.floor(percent)
    return (math.floor(math.random() * 100) / 100) <= percent / 100
end

local silentScanning = false

local function getClosestSilentTarget()
    if silentScanning then
        return nil
    end
    silentScanning = true

    local cam = getCam()
    if not cam then
        silentScanning = false
        return nil
    end

    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local fovRadius = getFovRadius(Config.SilentAim.FOV)
    local camPos = cam.CFrame.Position
    local closest, closestDist = nil, math.huge

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then
            continue
        end
        if sameTeam(player, Config.SilentAim.TeamCheck) then
            continue
        end
        local char = player.Character
        if not char then
            continue
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then
            continue
        end
        local targetPart
        if Config.SilentAim.TargetPart == "Head" then
            targetPart = char:FindFirstChild("Head")
        elseif Config.SilentAim.TargetPart == "Torso" then
            targetPart = char:FindFirstChild("HumanoidRootPart")
                or char:FindFirstChild("UpperTorso")
                or char:FindFirstChild("Torso")
        else
            targetPart = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
        end
        if not targetPart then
            continue
        end
        if (camPos - targetPart.Position).Magnitude > Config.SilentAim.MaxDistance then
            continue
        end
        if Config.SilentAim.WallCheck then
            local filter = { char }
            if LocalPlayer.Character then
                table.insert(filter, LocalPlayer.Character)
            end
            rayParams.FilterDescendantsInstances = filter
            if Workspace:Raycast(camPos, targetPart.Position - camPos, rayParams) ~= nil then
                continue
            end
        end
        local screenPos, onScreen = worldToScreen(targetPart.Position, cam)
        if not onScreen then
            continue
        end
        local screenDist = (screenPos - center).Magnitude
        if screenDist <= fovRadius and screenDist < closestDist then
            closest = targetPart
            closestDist = screenDist
        end
    end

    silentScanning = false
    return closest
end

local function predictPart(part)
    if not part or not part.Parent then
        return nil
    end
    if not Config.SilentAim.Prediction then
        return part.Position
    end
    return part.Position + part.AssemblyLinearVelocity * Config.SilentAim.PredictionAmount
end

local cachedSilentTarget = nil
local silentCacheTimer = 0

RunService.Heartbeat:Connect(function(dt)
    if not Config.SilentAim.Enabled then
        cachedSilentTarget = nil
        return
    end
    silentCacheTimer = silentCacheTimer + dt
    if silentCacheTimer < SILENT_CACHE_INTERVAL then
        return
    end
    silentCacheTimer = 0
    if cachedSilentTarget and not cachedSilentTarget.Parent then
        cachedSilentTarget = nil
    end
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
        if not Config.SilentAim.Enabled then
            return oldNamecall(self, ...)
        end
        if hasCheckCaller and checkcaller() then
            return oldNamecall(self, ...)
        end

        local method = getnamecallmethod()
        local rm = Config.SilentAim.RayMethod
        local isAuto = (rm == "Auto")
        local cam = getCam()

        if self == Workspace then
            local shouldHook = false
            if method == "Raycast" and (isAuto or rm == "Raycast") then
                shouldHook = true
            elseif (method == "FindPartOnRay" or method == "findPartOnRay") and (isAuto or rm == "FindPartOnRay") then
                shouldHook = true
            elseif method == "FindPartOnRayWithIgnoreList" and (isAuto or rm == "FindPartOnRayWithIgnoreList") then
                shouldHook = true
            elseif method == "FindPartOnRayWithWhitelist" and (isAuto or rm == "FindPartOnRayWithWhitelist") then
                shouldHook = true
            elseif method == "Spherecast" and (isAuto or rm == "Spherecast") then
                shouldHook = true
            elseif method == "Blockcast" and (isAuto or rm == "Blockcast") then
                shouldHook = true
            end
            if not shouldHook then
                return oldNamecall(self, ...)
            end

            local target = cachedSilentTarget
            if not target or not target.Parent then
                return oldNamecall(self, ...)
            end
            local targetPos = predictPart(target)
            if not targetPos then
                return oldNamecall(self, ...)
            end
            if not calculateChance(Config.SilentAim.HitChance) then
                return oldNamecall(self, ...)
            end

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
            elseif method == "Spherecast" then
                local origin, radius, direction, params = ...
                if typeof(origin) == "Vector3" and typeof(direction) == "Vector3" then
                    return oldNamecall(self, origin, radius, getSilentDirection(origin, targetPos), params)
                end
            elseif method == "Blockcast" then
                local cframe, size, direction, params = ...
                if typeof(cframe) == "CFrame" and typeof(direction) == "Vector3" then
                    return oldNamecall(self, cframe, size, getSilentDirection(cframe.Position, targetPos), params)
                end
            end
            return oldNamecall(self, ...)

        elseif self == cam and cam then
            if method == "ViewportPointToRay" or method == "ScreenPointToRay" then
                local wantHook = isAuto or rm == "ViewportPointToRay" or rm == "ScreenPointToRay"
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
        if not (getrawmetatable and setreadonly) then
            return
        end
        local mouse = LocalPlayer:GetMouse()
        if not mouse then
            return
        end
        local mt = getrawmetatable(mouse)
        if not mt then
            return
        end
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
                            if key == "Target" or key == "target" then
                                return target
                            elseif key == "Hit" or key == "hit" then
                                return CFrame.new(targetPos)
                            elseif key == "UnitRay" then
                                return Ray.new(mouse.Origin, (targetPos - mouse.Origin).Unit)
                            end
                        end
                    end
                end
            end
            return oldIndex(self, key)
        end)
        setreadonly(mt, true)
    end)
end

pcall(function()
    if not (getrawmetatable and setreadonly) then
        return
    end
    local cam = Workspace.CurrentCamera
    if not cam then
        return
    end
    local mt = getrawmetatable(cam)
    if not mt then
        return
    end
    local oldIndex = mt.__index
    setreadonly(mt, false)
    mt.__index = wrap(function(self, key)
        if self == cam and key == "CFrame" and Config.SilentAim.Enabled and Config.SilentAim.CFrameHook then
            local target = cachedSilentTarget
            if target and target.Parent then
                local tp = predictPart(target)
                if tp then
                    local oldCF = oldIndex(self, key)
                    return CFrame.new(oldCF.Position, tp)
                end
            end
        end
        return oldIndex(self, key)
    end)
    setreadonly(mt, true)
end)

local autoFireLast = 0

local function fireClick()
    if hasMouse1Click then
        if pcall(mouse1click) then
            return true
        end
    end
    if hasMouse1Press then
        if pcall(function()
            mouse1press()
            task.wait(0.03)
            mouse1release()
        end) then
            return true
        end
    end
    if hasTap then
        local cam = getCam()
        if cam then
            local cx, cy = cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2
            if type(tap) == "function" then
                if pcall(tap, cx, cy) then
                    return true
                end
            elseif syn and type(syn.tap) == "function" then
                if pcall(syn.tap, cx, cy) then
                    return true
                end
            end
        end
    end
    if VirtualUser then
        local cam = getCam()
        if cam then
            local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
            if pcall(function()
                VirtualUser:Button1Down(center)
                task.wait(0.03)
                VirtualUser:Button1Up(center)
            end) then
                return true
            end
        end
    end
    return false
end

task.spawn(function()
    while true do
        task.wait(AUTO_FIRE_CHECK)
        if not Config.SilentAim.Enabled then
            continue
        end
        if Config.SilentAim.Mode ~= "Auto" then
            continue
        end
        local target = cachedSilentTarget
        if not target or not target.Parent then
            continue
        end
        local now = tick()
        if now - autoFireLast < Config.SilentAim.AutoFireDelay then
            continue
        end
        autoFireLast = now
        fireClick()
    end
end)

-- ======================== FOV VISUALS ========================
local FOV = {}
local FOV_timer = 0

if hasDrawing then
    FOV.aimGlow = Drawing.new("Circle")
    FOV.aimGlow.Thickness = 6
    FOV.aimGlow.Filled = false
    FOV.aimGlow.Transparency = 0.35
    FOV.aimGlow.Visible = false

    FOV.aimCircle = Drawing.new("Circle")
    FOV.aimCircle.Thickness = 2
    FOV.aimCircle.Filled = false
    FOV.aimCircle.Transparency = 0.9
    FOV.aimCircle.Visible = false

    FOV.aimSquare = Drawing.new("Square")
    FOV.aimSquare.Thickness = 2
    FOV.aimSquare.Filled = false
    FOV.aimSquare.Transparency = 0.9
    FOV.aimSquare.Visible = false

    FOV.silentGlow = Drawing.new("Circle")
    FOV.silentGlow.Thickness = 6
    FOV.silentGlow.Filled = false
    FOV.silentGlow.Transparency = 0.35
    FOV.silentGlow.Visible = false

    FOV.silentCircle = Drawing.new("Circle")
    FOV.silentCircle.Thickness = 2
    FOV.silentCircle.Filled = false
    FOV.silentCircle.Transparency = 0.9
    FOV.silentCircle.Visible = false

    RunService.Heartbeat:Connect(function(dt)
        FOV_timer = FOV_timer + dt
        if FOV_timer < FOV_INTERVAL then
            return
        end
        FOV_timer = 0

        local cam = getCam()
        if not cam then
            return
        end
        local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)

        local aimOn = Config.Aimbot.Enabled and not (Config.Aimbot.AimMode == "Hold RMB" and not rmbHeld)
        local isCircle = Config.Aimbot.FOVShape == "Circle"

        FOV.aimGlow.Visible = aimOn and isCircle
        FOV.aimCircle.Visible = aimOn and isCircle
        FOV.aimSquare.Visible = aimOn and not isCircle

        if aimOn then
            local radius = getFovRadius(Config.Aimbot.FOV)
            local c = Config.Aimbot.FOVColor
            FOV.aimCircle.Color = c
            FOV.aimGlow.Color = c
            FOV.aimSquare.Color = c
            if isCircle then
                FOV.aimGlow.Position = center
                FOV.aimGlow.Radius = radius
                FOV.aimCircle.Position = center
                FOV.aimCircle.Radius = radius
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
            FOV.silentCircle.Color = c
            FOV.silentGlow.Color = c
            FOV.silentGlow.Position = center
            FOV.silentGlow.Radius = radius
            FOV.silentCircle.Position = center
            FOV.silentCircle.Radius = radius
        end
    end)
end

-- ======================== FPS / MS ========================
local frameCount = 0
local frameTimeAcc = 0

RunService.RenderStepped:Connect(function(dt)
    frameCount = frameCount + 1
    frameTimeAcc = frameTimeAcc + dt
    if frameTimeAcc >= 0.5 then
        local fps = math.floor(frameCount / frameTimeAcc + 0.5)
        frameCount = 0
        frameTimeAcc = 0
        local ping = 0
        pcall(function()
            ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        InfoLabel.Text = "FPS: " .. fps .. " | MS: " .. ping
    end
end)

-- ======================== ANTI-AFK ========================
task.spawn(function()
    while true do
        task.wait(50)
        if Config.Extra.AntiAFK and VirtualUser then
            pcall(function()
                VirtualUser:CaptureController()
            end)
            pcall(function()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end
    end
end)

-- ======================== CLEANUP ========================
Players.PlayerRemoving:Connect(function(player)
    partsCache[player] = nil
    cleanupESP(player)
end)

-- ======================== BOOT ========================
print("[destroyerr666 Advanced Code Creator] MOON v20 (UNIVERSAL SILENT AIM) READY ✓")
-- ======================== SCRIPT SONU ========================
