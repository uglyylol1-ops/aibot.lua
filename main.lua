-- MM2 AI PRO | Pulse-inspired compact UI
-- Local-only interface. Main contains one feature: ping monitor.
-- AI Chat uses offline preset replies; no external AI service is connected.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local player = Players.LocalPlayer
if not player then return end

local playerGui = player:WaitForChild("PlayerGui")
local previous = playerGui:FindFirstChild("MM2_AI_PRO")
if previous then previous:Destroy() end

local COLORS = {
    bg = Color3.fromRGB(14, 16, 25),
    panel = Color3.fromRGB(23, 26, 39),
    panel2 = Color3.fromRGB(32, 36, 53),
    text = Color3.fromRGB(238, 240, 250),
    muted = Color3.fromRGB(151, 158, 180),
    accent = Color3.fromRGB(139, 92, 246),
    good = Color3.fromRGB(92, 210, 145),
    warn = Color3.fromRGB(245, 190, 85),
    bad = Color3.fromRGB(245, 105, 115)
}
local accent = COLORS.accent
local transparency = 0
local scale = 1
local visible = true
local currentTab = "Main"
local selectedRole = "Не выбрана"

local gui = Instance.new("ScreenGui")
gui.Name = "MM2_AI_PRO"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Window"
main.Size = UDim2.fromOffset(430, 390)
main.Position = UDim2.new(0.5, -215, 0.5, -195)
main.BackgroundColor3 = COLORS.bg
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)
local stroke = Instance.new("UIStroke", main)
stroke.Color = accent
stroke.Thickness = 1.4

local uiScale = Instance.new("UIScale", main)
uiScale.Scale = scale

local function corner(obj, radius)
    Instance.new("UICorner", obj).CornerRadius = UDim.new(0, radius or 8)
end

local function label(parent, text, size, pos, fontSize, color)
    local item = Instance.new("TextLabel")
    item.BackgroundTransparency = 1
    item.Size = size
    item.Position = pos
    item.Font = Enum.Font.Gotham
    item.Text = text
    item.TextSize = fontSize or 13
    item.TextColor3 = color or COLORS.text
    item.TextWrapped = true
    item.TextXAlignment = Enum.TextXAlignment.Left
    item.Parent = parent
    return item
end

local function button(parent, text, size, pos, callback)
    local item = Instance.new("TextButton")
    item.Size = size
    item.Position = pos
    item.BackgroundColor3 = COLORS.panel2
    item.TextColor3 = COLORS.text
    item.Text = text
    item.TextSize = 12
    item.Font = Enum.Font.GothamSemibold
    item.AutoButtonColor = true
    item.Parent = parent
    corner(item, 8)
    item.Activated:Connect(callback)
    return item
end

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 52)
header.BackgroundColor3 = COLORS.panel
header.BorderSizePixel = 0
header.Parent = main
corner(header, 14)
label(header, "PULSE  /  MM2 AI PRO", UDim2.new(1, -90, 1, 0), UDim2.fromOffset(16, 0), 16, accent).Font = Enum.Font.GothamBold
local close = button(header, "×", UDim2.fromOffset(34, 32), UDim2.new(1, -46, 0, 10), function()
    gui:Destroy()
end)
close.BackgroundColor3 = Color3.fromRGB(105, 48, 60)

local tabs = Instance.new("Frame")
tabs.Size = UDim2.new(1, -24, 0, 38)
tabs.Position = UDim2.fromOffset(12, 62)
tabs.BackgroundTransparency = 1
tabs.Parent = main

local pages = {}
local tabButtons = {}
local function createPage(name)
    local page = Instance.new("Frame")
    page.Name = name
    page.Size = UDim2.new(1, -24, 1, -116)
    page.Position = UDim2.fromOffset(12, 108)
    page.BackgroundColor3 = COLORS.panel
    page.BorderSizePixel = 0
    page.Visible = false
    page.Parent = main
    corner(page, 10)
    pages[name] = page
    return page
end

local function showTab(name)
    currentTab = name
    for pageName, page in pairs(pages) do page.Visible = (pageName == name) end
    for tabName, tab in pairs(tabButtons) do
        tab.BackgroundColor3 = tabName == name and accent or COLORS.panel2
    end
end

local function addTab(name, x, width)
    local tab = button(tabs, name, UDim2.fromOffset(width, 34), UDim2.fromOffset(x, 0), function()
        showTab(name)
    end)
    tabButtons[name] = tab
end

addTab("Main", 0, 125)
addTab("AI Chat", 132, 125)
addTab("Settings", 264, 130)

-- MAIN: the only feature is a local ping/latency monitor.
local home = createPage("Main")
label(home, "NETWORK STATUS", UDim2.new(1, -28, 0, 24), UDim2.fromOffset(14, 14), 11, COLORS.muted).Font = Enum.Font.GothamBold
local pingValue = label(home, "…", UDim2.new(1, -28, 0, 62), UDim2.fromOffset(14, 43), 34, COLORS.text)
pingValue.Font = Enum.Font.GothamBold
local pingState = label(home, "Получение данных сети…", UDim2.new(1, -28, 0, 24), UDim2.fromOffset(14, 106), 13, COLORS.muted)
local pingHint = label(home, "Монитор показывает задержку соединения Roblox. Он не меняет и не ускоряет интернет.", UDim2.new(1, -28, 0, 54), UDim2.fromOffset(14, 148), 12, COLORS.muted)

-- AI CHAT: offline canned helper, no network calls.
local chatPage = createPage("AI Chat")
label(chatPage, "MM2 ASSISTANT", UDim2.new(1, -24, 0, 24), UDim2.fromOffset(12, 10), 12, accent).Font = Enum.Font.GothamBold
local roleText = label(chatPage, "Текущая роль: " .. selectedRole, UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 34), 11, COLORS.muted)
local roleButtons = Instance.new("Frame")
roleButtons.Size = UDim2.new(1, -24, 0, 32)
roleButtons.Position = UDim2.fromOffset(12, 58)
roleButtons.BackgroundTransparency = 1
roleButtons.Parent = chatPage

local function setRole(role)
    selectedRole = role
    roleText.Text = "Текущая роль: " .. role
end
button(roleButtons, "Sheriff", UDim2.fromOffset(94, 30), UDim2.fromOffset(0, 0), function() setRole("Sheriff") end)
button(roleButtons, "Murderer", UDim2.fromOffset(94, 30), UDim2.fromOffset(100, 0), function() setRole("Murderer") end)
button(roleButtons, "Innocent", UDim2.fromOffset(94, 30), UDim2.fromOffset(200, 0), function() setRole("Innocent") end)

local chatLog = Instance.new("ScrollingFrame")
chatLog.Size = UDim2.new(1, -24, 0, 125)
chatLog.Position = UDim2.fromOffset(12, 98)
chatLog.BackgroundColor3 = COLORS.bg
chatLog.BorderSizePixel = 0
chatLog.ScrollBarThickness = 3
chatLog.AutomaticCanvasSize = Enum.AutomaticSize.Y
chatLog.CanvasSize = UDim2.new()
chatLog.Parent = chatPage
corner(chatLog, 7)
local logLayout = Instance.new("UIListLayout", chatLog)
logLayout.Padding = UDim.new(0, 4)

local function addChat(text)
    local line = Instance.new("TextLabel")
    line.Size = UDim2.new(1, -10, 0, 34)
    line.BackgroundColor3 = COLORS.panel2
    line.TextColor3 = COLORS.text
    line.Font = Enum.Font.Gotham
    line.TextSize = 11
    line.TextWrapped = true
    line.TextXAlignment = Enum.TextXAlignment.Left
    line.Text = "  " .. text
    line.Parent = chatLog
    corner(line, 5)
    task.defer(function() chatLog.CanvasPosition = Vector2.new(0, chatLog.AbsoluteCanvasSize.Y) end)
    local messages = {}
    for _, child in ipairs(chatLog:GetChildren()) do
        if child:IsA("TextLabel") then table.insert(messages, child) end
    end
    if #messages > 18 then messages[1]:Destroy() end
end
addChat("AI: Привет! Выбери роль и задай вопрос. (Автономный режим)")

local input = Instance.new("TextBox")
input.Size = UDim2.new(1, -112, 0, 32)
input.Position = UDim2.fromOffset(12, 230)
input.BackgroundColor3 = COLORS.bg
input.TextColor3 = COLORS.text
input.PlaceholderColor3 = COLORS.muted
input.PlaceholderText = "Напиши вопрос…"
input.Text = ""
input.TextSize = 12
input.Font = Enum.Font.Gotham
input.ClearTextOnFocus = false
input.Parent = chatPage
corner(input, 7)
local function sendChat()
    local msg = input.Text:match("^%s*(.-)%s*$")
    if msg == "" then return end
    addChat("Ты: " .. msg)
    local lower = string.lower(msg)
    local answer
    if lower:find("пинг") or lower:find("лаг") then
        answer = "При высоком пинге избегай резких выводов по движениям игроков. Этот чат работает локально."
    elseif selectedRole == "Sheriff" then
        answer = "За Sheriff: держи дистанцию, наблюдай за игроками и не стреляй наугад."
    elseif selectedRole == "Murderer" then
        answer = "За Murderer: используй укрытия и продумывай маршрут отхода."
    elseif selectedRole == "Innocent" then
        answer = "За Innocent: избегай тупиков и следи за окружением."
    else
        answer = "Выбери роль Sheriff, Murderer или Innocent — тогда дам подсказку."
    end
    addChat("AI: " .. answer)
    input.Text = ""
end
button(chatPage, "Send", UDim2.fromOffset(88, 32), UDim2.new(1, -100, 0, 230), sendChat)
input.FocusLost:Connect(function(enter) if enter then sendChat() end end)

-- SETTINGS
local settings = createPage("Settings")
label(settings, "APPEARANCE", UDim2.new(1, -24, 0, 22), UDim2.fromOffset(12, 12), 11, COLORS.muted).Font = Enum.Font.GothamBold
label(settings, "Акцентный цвет", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 42), 12)
local colors = {
    {name = "Violet", value = Color3.fromRGB(139, 92, 246)},
    {name = "Blue", value = Color3.fromRGB(65, 145, 245)},
    {name = "Mint", value = Color3.fromRGB(65, 190, 150)}
}
for i, entry in ipairs(colors) do
    local swatch = button(settings, entry.name, UDim2.fromOffset(94, 32), UDim2.fromOffset(12 + (i - 1) * 102, 68), function()
        accent = entry.value
        stroke.Color = accent
        for _, tab in pairs(tabButtons) do
            if tab.Text == currentTab then tab.BackgroundColor3 = accent end
        end
        for _, item in ipairs(header:GetChildren()) do
            if item:IsA("TextLabel") then item.TextColor3 = accent end
        end
    end)
    swatch.BackgroundColor3 = entry.value
end
label(settings, "Масштаб интерфейса", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 118), 12)
button(settings, "−", UDim2.fromOffset(44, 32), UDim2.fromOffset(12, 145), function()
    scale = math.max(0.8, scale - 0.1)
    uiScale.Scale = scale
end)
button(settings, "+", UDim2.fromOffset(44, 32), UDim2.fromOffset(64, 145), function()
    scale = math.min(1.2, scale + 0.1)
    uiScale.Scale = scale
end)
label(settings, "Прозрачность окна", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 192), 12)
button(settings, "−", UDim2.fromOffset(44, 32), UDim2.fromOffset(12, 219), function()
    transparency = math.max(0, transparency - 0.1)
    main.BackgroundTransparency = transparency
end)
button(settings, "+", UDim2.fromOffset(44, 32), UDim2.fromOffset(64, 219), function()
    transparency = math.min(0.5, transparency + 0.1)
    main.BackgroundTransparency = transparency
end)
label(settings, "Клавиша скрытия: RightControl", UDim2.new(1, -24, 0, 22), UDim2.fromOffset(12, 264), 11, COLORS.muted)

-- Drag window by header; supports touch and mouse.
local dragging, dragStart, startPos = false, nil, nil
header.InputBegan:Connect(function(inputObject)
    if inputObject.UserInputType == Enum.UserInputType.MouseButton1 or inputObject.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = inputObject.Position
        startPos = main.Position
        inputObject.Changed:Connect(function()
            if inputObject.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(inputObject)
    if dragging and (inputObject.UserInputType == Enum.UserInputType.MouseMovement or inputObject.UserInputType == Enum.UserInputType.Touch) then
        local delta = inputObject.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

UserInputService.InputBegan:Connect(function(inputObject, processed)
    if not processed and inputObject.KeyCode == Enum.KeyCode.RightControl then
        visible = not visible
        main.Visible = visible
    end
end)

local function readPing()
    local network = Stats:FindFirstChild("Network")
    local serverStats = network and network:FindFirstChild("ServerStatsItem")
    local dataPing = serverStats and serverStats:FindFirstChild("Data Ping")
    if dataPing then
        local raw = dataPing:GetValueString()
        local number = tonumber(raw:match("[%d%.]+"))
        return raw, number
    end
    return nil, nil
end

task.spawn(function()
    while gui.Parent do
        local ok, raw, number = pcall(readPing)
        if ok and raw then
            pingValue.Text = raw
            if number and number >= 180 then
                pingState.Text = "Высокая задержка"
                pingState.TextColor3 = COLORS.bad
            elseif number and number >= 90 then
                pingState.Text = "Средняя задержка"
                pingState.TextColor3 = COLORS.warn
            else
                pingState.Text = "Соединение активно"
                pingState.TextColor3 = COLORS.good
            end
        else
            pingValue.Text = "N/A"
            pingState.Text = "Данные пинга недоступны в этом executor"
            pingState.TextColor3 = COLORS.muted
        end
        task.wait(2)
    end
end)

showTab("Main")
print("MM2 AI PRO loaded. Toggle: RightControl")
