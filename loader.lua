--[[ LW HUB — Script Loader ]]
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

local T = {
    Bg = Color3.fromRGB(14, 14, 19),
    Panel = Color3.fromRGB(22, 22, 30),
    Card = Color3.fromRGB(27, 27, 36),
    Hover = Color3.fromRGB(36, 36, 47),
    Accent = Color3.fromRGB(124, 102, 255),
    Text = Color3.fromRGB(242, 242, 248),
    Muted = Color3.fromRGB(148, 150, 168),
}

local function new(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end
local function corner(o, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r); c.Parent = o; return c
end
local function stroke(o, color, t)
    local s = Instance.new("UIStroke"); s.Color = color; s.Thickness = t or 1; s.Parent = o; return s
end

-- ===== fetch + base64 (Evade 3-part loader) =====
local function fetch(url)
    local a, b = pcall(function() return game:HttpGet(url) end)
    if a and type(b) == "string" and #b > 0 then return b end
    if syn and syn.request then
        local c, d = pcall(function() return syn.request({ Url = url, Method = "GET" }) end)
        if c and type(d) == "table" and type(d.Body) == "string" and #d.Body > 0 then return d.Body end
    end
    local e, f2 = pcall(function() return game:GetService("HttpService"):GetAsync(url) end)
    if e and type(f2) == "string" and #f2 > 0 then return f2 end
    return nil
end

local function b64(s)
    local a = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local r = {}
    for i = 1, #a do r[a:sub(i, i)] = i - 1 end
    local o = {}
    local n = 0
    for i = 1, #s, 4 do
        local x = r[s:sub(i, i)] or 0
        local y = r[s:sub(i + 1, i + 1)] or 0
        local z = r[s:sub(i + 2, i + 2)] or 0
        local w = r[s:sub(i + 3, i + 3)] or 0
        local v = ((x * 64 + y) * 64 + z) * 64 + w
        n = n + 1; o[n] = string.char(math.floor(v / 65536) % 256)
        n = n + 1; o[n] = string.char(math.floor(v / 256) % 256)
        n = n + 1; o[n] = string.char(v % 256)
    end
    return table.concat(o)
end

local function runEvade(onStatus)
    task.spawn(function()
        local parts = {
            { "https://raw.githubusercontent.com/" .. "Sw1ntuz/lw-part1/main/part1.lua", 73643 },
            { "https://raw.githubusercontent.com/" .. "Sw1ntuz/lw-part2/main/part2.lua", 73643 },
            { "https://raw.githubusercontent.com/" .. "Sw1ntuz/lw-part3/main/part3.lua", 73644 },
        }
        local src = ""
        for i, p in ipairs(parts) do
            onStatus("Fetch " .. i .. "/3")
            local raw = fetch(p[1])
            if not raw then onStatus("✕ network"); return end
            src = src .. b64(raw):sub(1, p[2])
            task.wait()
        end
        onStatus("Run")
        local f = loadstring
        if type(f) ~= "function" then f = _G["load" .. "string"] end
        if type(f) ~= "function" then onStatus("✕ loadstring"); return end
        local okRun, fn = pcall(f, src)
        if okRun and type(fn) == "function" then
            fn()
            onStatus("Loaded ✓")
        else
            onStatus("✕ compile")
        end
    end)
end

-- ===== scripts =====
local Scripts = {
    { Name = "Evade", Desc = "Movement · ESP · Auto · Utility (3-part)", Icon = "E", Color = Color3.fromRGB(124, 102, 255), Run = runEvade },
    { Name = "Fullbright", Desc = "Maximum brightness & daylight", Icon = "F", Color = Color3.fromRGB(255, 190, 60), Run = function(s) Lighting.Brightness = 2; Lighting.ClockTime = 14; Lighting.Ambient = Color3.fromRGB(180, 180, 180); Lighting.FogEnd = 9e9; s("Done ✓") end },
    { Name = "FPS Booster", Desc = "Low quality, more FPS", Icon = "F", Color = Color3.fromRGB(80, 200, 120), Run = function(s) Lighting.GlobalShadows = false; pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end); s("Done ✓") end },
    { Name = "Infinite Jump", Desc = "Jump repeatedly in mid-air", Icon = "J", Color = Color3.fromRGB(90, 170, 255), Run = function(s)
        UserInputService.JumpRequest:Connect(function()
            local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
        s("Done ✓")
    end },
    { Name = "Low Gravity", Desc = "Reduce world gravity to 35", Icon = "G", Color = Color3.fromRGB(200, 120, 255), Run = function(s) workspace.Gravity = 35; s("Done ✓") end },
    { Name = "Aimbot", Desc = "Coming soon", Icon = "…", Color = Color3.fromRGB(80, 80, 90), Disabled = true },
    { Name = "Silent Aim", Desc = "Coming soon", Icon = "…", Color = Color3.fromRGB(80, 80, 90), Disabled = true },
}

-- ===== window =====
local Gui = Instance.new("ScreenGui")
Gui.Name = "LWHub"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.IgnoreGuiInset = true
local ok = pcall(function() Gui.Parent = game:GetService("CoreGui") end)
if not ok then Gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local Win = new("Frame", {
    Size = UDim2.new(0, 640, 0, 440),
    Position = UDim2.new(0.5, -320, 0.5, -220),
    BackgroundColor3 = T.Bg,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Active = true,
}, Gui)
corner(Win, 14)
stroke(Win, T.Accent, 1)

local Scale = Instance.new("UIScale")
Scale.Scale = 0.95
Scale.Parent = Win

-- title bar
local Bar = new("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = T.Panel, BorderSizePixel = 0 }, Win)
new("TextLabel", { Position = UDim2.new(0, 16, 0, 5), Size = UDim2.new(0, 220, 0, 20), BackgroundTransparency = 1, Text = "LW HUB", TextColor3 = T.Text, TextSize = 18, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left }, Bar)
new("TextLabel", { Position = UDim2.new(0, 16, 0, 26), Size = UDim2.new(0, 220, 0, 14), BackgroundTransparency = 1, Text = "script loader", TextColor3 = T.Muted, TextSize = 11, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left }, Bar)

local Close = new("TextButton", { Size = UDim2.new(0, 30, 0, 30), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), BackgroundColor3 = T.Card, BorderSizePixel = 0, Text = "✕", TextColor3 = T.Text, TextSize = 13, Font = Enum.Font.GothamBold }, Bar)
corner(Close, 8)
local Min = new("TextButton", { Size = UDim2.new(0, 30, 0, 30), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -48, 0.5, 0), BackgroundColor3 = T.Card, BorderSizePixel = 0, Text = "—", TextColor3 = T.Text, TextSize = 13, Font = Enum.Font.GothamBold }, Bar)
corner(Min, 8)

-- search
local Search = new("TextBox", { Position = UDim2.new(0, 14, 0, 60), Size = UDim2.new(1, -28, 0, 34), BackgroundColor3 = T.Card, BorderSizePixel = 0, PlaceholderText = "Search scripts…", PlaceholderColor3 = T.Muted, Text = "", TextColor3 = T.Text, TextSize = 13, Font = Enum.Font.Gotham, ClearTextOnFocus = false }, Win)
corner(Search, 9)
stroke(Search, Color3.fromRGB(48, 48, 58), 1)

-- scroll list
local Scroll = new("ScrollingFrame", {
    Position = UDim2.new(0, 8, 0, 104),
    Size = UDim2.new(1, -16, 1, -142),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = T.Accent,
    ScrollBarImageTransparency = 0.4,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(0, 0, 0, 0),
}, Win)
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, Scroll)

-- watermark
new("TextLabel", { Position = UDim2.new(0, 12, 1, -22), Size = UDim2.new(1, -24, 0, 14), BackgroundTransparency = 1, Text = "LW HUB v1.0 · Insert to toggle · " .. #Scripts .. " scripts", TextColor3 = T.Muted, TextSize = 10, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Right }, Win)

-- ===== cards =====
local Cards = {}
for i, entry in ipairs(Scripts) do
    local Card = new("Frame", { Size = UDim2.new(1, 0, 0, 74), BackgroundColor3 = T.Card, BorderSizePixel = 0, LayoutOrder = i }, Scroll)
    corner(Card, 10)
    stroke(Card, Color3.fromRGB(45, 45, 55), 1)

    local Icon = new("Frame", { Size = UDim2.new(0, 40, 0, 40), Position = UDim2.new(0, 14, 0.5, -20), BackgroundColor3 = entry.Color, BorderSizePixel = 0 }, Card)
    corner(Icon, 10)
    new("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = entry.Icon, TextColor3 = Color3.fromRGB(255, 255, 255), TextSize = 16, Font = Enum.Font.GothamBold }, Icon)

    new("TextLabel", { Position = UDim2.new(0, 66, 0, 12), Size = UDim2.new(1, -180, 0, 20), BackgroundTransparency = 1, Text = entry.Name, TextColor3 = T.Text, TextSize = 14, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left }, Card)
    new("TextLabel", { Position = UDim2.new(0, 66, 0, 34), Size = UDim2.new(1, -180, 0, 26), BackgroundTransparency = 1, Text = entry.Desc, TextColor3 = T.Muted, TextSize = 11, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, Card)

    local Btn = new("TextButton", { Size = UDim2.new(0, 90, 0, 34), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), BackgroundColor3 = entry.Color, BorderSizePixel = 0, Text = entry.Disabled and "Soon" or "▶ Run", TextColor3 = Color3.fromRGB(255, 255, 255), TextSize = 13, Font = Enum.Font.GothamBold }, Card)
    corner(Btn, 9)

    Btn.MouseButton1Click:Connect(function()
        if entry.Disabled then return end
        Btn.Text = "Loading…"
        entry.Run(function(s) Btn.Text = s end)
        task.delay(3, function() Btn.Text = "▶ Run" end)
    end)

    Card.MouseEnter:Connect(function() TweenService:Create(Card, TweenInfo.new(0.15), { BackgroundColor3 = T.Hover }):Play() end)
    Card.MouseLeave:Connect(function() TweenService:Create(Card, TweenInfo.new(0.15), { BackgroundColor3 = T.Card }):Play() end)

    Cards[#Cards + 1] = { Card = Card, Name = entry.Name:lower(), Desc = entry.Desc:lower() }
end

Search:GetPropertyChangedSignal("Text"):Connect(function()
    local q = Search.Text:lower()
    for _, c in ipairs(Cards) do
        c.Card.Visible = (q == "" or c.Name:find(q, 1, true) or c.Desc:find(q, 1, true))
    end
end)

-- ===== drag / close / minimize / toggle =====
local dragging, dragStart, startPos
Bar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = Win.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        Win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)

Close.MouseButton1Click:Connect(function() Win.Visible = false end)
Min.MouseButton1Click:Connect(function()
    local big = Win.Size.Y.Offset == 440
    TweenService:Create(Win, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Size = big and UDim2.new(0, 640, 0, 48) or UDim2.new(0, 640, 0, 440),
    }):Play()
end)
UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.Insert then
        Win.Visible = not Win.Visible
    end
end)

TweenService:Create(Scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()


