-- MM2 AI PRO | Arceus X / Luau
-- Converted from the original README.lua HTML interface.
-- UI + role strategies + local canned chat. No gameplay automation.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
if not player then return end

local playerGui = player:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("MM2_AI_PRO")
if oldGui then oldGui:Destroy() end

local currentGame = "MM2"
local currentRole = ""

local strategies = {
    Sheriff = "Следи за движениями игроков, сохраняй дистанцию и тренируй точность.",
    Murderer = "Используй укрытия, планируй маршруты и выбирай безопасные моменты для атаки.",
    Innocent = "Избегай тупиков, следи за окружением и заранее планируй пути отхода."
}

local gui = Instance.new("ScreenGui")
gui.Name = "MM2_AI_PRO"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(350, 510)
main.Position = UDim2.new(0.5, -175, 0.5, -255)
main.BackgroundColor3 = Color3.fromRGB(9, 11, 18)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

local outline = Instance.new("UIStroke")
outline.Color = Color3.fromRGB(118, 85, 232)
outline.Thickness = 1.5
outline.Parent = main

local function makeLabel(text, y, height, size)
    local obj = Instance.new("TextLabel")
    obj.Size = UDim2.new(1, -24, 0, height)
    obj.Position = UDim2.fromOffset(12, y)
    obj.BackgroundTransparency = 1
    obj.Text = text
    obj.TextColor3 = Color3.fromRGB(235, 235, 245)
    obj.TextSize = size or 14
    obj.Font = Enum.Font.Gotham
    obj.TextWrapped = true
    obj.TextXAlignment = Enum.TextXAlignment.Left
    obj.Parent = main
    return obj
end

local function makeButton(text, x, y, width, callback)
    local obj = Instance.new("TextButton")
    obj.Size = UDim2.fromOffset(width, 36)
    obj.Position = UDim2.fromOffset(x, y)
    obj.BackgroundColor3 = Color3.fromRGB(118, 85, 232)
    obj.TextColor3 = Color3.new(1, 1, 1)
    obj.Text = text
    obj.TextSize = 12
    obj.Font = Enum.Font.GothamBold
    obj.AutoButtonColor = true
    obj.Parent = main
    Instance.new("UICorner", obj).CornerRadius = UDim.new(0, 8)
    obj.Activated:Connect(callback)
    return obj
end

-- Dragging works with mouse and touch.
local dragging = false
local dragInput
local dragStart
local startPosition

main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

main.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

local title = makeLabel("MM2 AI PRO", 8, 32, 23)
title.TextColor3 = Color3.fromRGB(167, 139, 250)
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Center

makeButton("X", 310, 8, 28, function()
    gui:Destroy()
end).BackgroundColor3 = Color3.fromRGB(180, 55, 65)

local gameLabel = makeLabel("Текущая игра: MM2", 45, 22)
makeLabel("🎮 ВЫБОР ИГРЫ", 72, 22)

local roleLabel = makeLabel("Роль: не выбрана", 174, 22)
local strategyLabel = makeLabel("Выбери игру и роль.", 258, 55)

local function updateStrategy()
    if currentRole ~= "" then
        strategyLabel.Text = currentGame .. ": " .. strategies[currentRole]
    else
        strategyLabel.Text = "Сначала выбери роль."
    end
end

makeButton("Murder Mystery 2", 12, 98, 157, function()
    currentGame = "MM2"
    gameLabel.Text = "Текущая игра: MM2"
    updateStrategy()
end)

makeButton("Murder Mystery V", 181, 98, 157, function()
    currentGame = "MMV"
    gameLabel.Text = "Текущая игра: MMV"
    updateStrategy()
end)

makeLabel("👤 ВЫБОР РОЛИ", 145, 22)

makeButton("Sheriff", 12, 202, 100, function()
    currentRole = "Sheriff"
    roleLabel.Text = "Роль: Sheriff"
    updateStrategy()
end)

makeButton("Murderer", 125, 202, 100, function()
    currentRole = "Murderer"
    roleLabel.Text = "Роль: Murderer"
    updateStrategy()
end)

makeButton("Innocent", 238, 202, 100, function()
    currentRole = "Innocent"
    roleLabel.Text = "Роль: Innocent"
    updateStrategy()
end)

makeLabel("🧠 AI STRATEGY", 235, 22)
makeLabel("💬 AI CHAT", 315, 22)

local chat = Instance.new("ScrollingFrame")
chat.Name = "Chat"
chat.Size = UDim2.new(1, -24, 0, 78)
chat.Position = UDim2.fromOffset(12, 340)
chat.BackgroundColor3 = Color3.fromRGB(21, 25, 39)
chat.BorderSizePixel = 0
chat.ScrollBarThickness = 3
chat.AutomaticCanvasSize = Enum.AutomaticSize.Y
chat.CanvasSize = UDim2.new(0, 0, 0, 0)
chat.Parent = main
Instance.new("UICorner", chat).CornerRadius = UDim.new(0, 8)

local chatLayout = Instance.new("UIListLayout")
chatLayout.Padding = UDim.new(0, 5)
chatLayout.Parent = chat

local function addMessage(text)
    local msg = Instance.new("TextLabel")
    msg.Size = UDim2.new(1, -8, 0, 34)
    msg.BackgroundColor3 = Color3.fromRGB(37, 43, 61)
    msg.TextColor3 = Color3.new(1, 1, 1)
    msg.Text = text
    msg.TextSize = 11
    msg.Font = Enum.Font.Gotham
    msg.TextWrapped = true
    msg.Parent = chat
    Instance.new("UICorner", msg).CornerRadius = UDim.new(0, 6)
    task.defer(function()
        chat.CanvasPosition = Vector2.new(0, chat.AbsoluteCanvasSize.Y)
    end)
end

addMessage("AI: Привет! Я готов помочь с MM2 и MMV.")

local messageBox = Instance.new("TextBox")
messageBox.Size = UDim2.fromOffset(220, 32)
messageBox.Position = UDim2.fromOffset(12, 435)
messageBox.BackgroundColor3 = Color3.fromRGB(21, 25, 39)
messageBox.TextColor3 = Color3.new(1, 1, 1)
messageBox.PlaceholderColor3 = Color3.fromRGB(145, 150, 170)
messageBox.PlaceholderText = "Спроси что-нибудь..."
messageBox.Text = ""
messageBox.TextSize = 12
messageBox.Font = Enum.Font.Gotham
messageBox.ClearTextOnFocus = false
messageBox.Parent = main
Instance.new("UICorner", messageBox).CornerRadius = UDim.new(0, 7)

local function sendMessage()
    local message = messageBox.Text:match("^%s*(.-)%s*$")
    if message == "" then return end

    addMessage("Ты: " .. message)

    local answer
    if currentRole ~= "" then
        answer = "Для " .. currentGame .. " за " .. currentRole .. ": " .. strategies[currentRole]
    else
        answer = "Выбери роль, и я подскажу стратегию."
    end

    addMessage("AI: " .. answer)
    messageBox.Text = ""
end

makeButton("Отправить", 240, 433, 98, sendMessage)

messageBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then sendMessage() end
end)

print("MM2 AI PRO loaded successfully!")
