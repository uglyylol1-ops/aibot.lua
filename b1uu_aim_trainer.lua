-- b1uu Aim Trainer Assistant | standalone file
-- NPC-only aim assistant for Roblox client environments.
-- Does not target player characters and does not simulate mouse/keyboard clicks.
-- NOTE: The target game may use a custom NPC/target structure; see detector settings below.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then return end

local GUI_NAME = "B1uuAimAssistant"
local old = game:GetService("CoreGui"):FindFirstChild(GUI_NAME)
if old then old:Destroy() end

local Settings = {
    Enabled = false,
    AimPart = "Head", -- Head, HumanoidRootPart, UpperTorso
    MaxDistance = 1200,
    FieldOfView = 180,
    TurnTime = 0.08, -- lower = faster snap
    AimAtNearestToCrosshair = true,
    ShowESP = true,
    ScanInterval = 0.25,
}

local CoreGui = game:GetService("CoreGui")
local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 10000
gui.Parent = CoreGui

local function create(className, props, parent)
    local object = Instance.new(className)
    for key, value in pairs(props) do object[key] = value end
    object.Parent = parent
    return object
end

local panel = create("Frame", {
    Size = UDim2.fromOffset(250, 226),
    Position = UDim2.new(0, 16, 0.38, 0),
    BackgroundColor3 = Color3.fromRGB(24, 27, 35),
    BorderSizePixel = 0,
}, gui)
create("UICorner", {CornerRadius = UDim.new(0, 12)}, panel)
create("UIStroke", {Color = Color3.fromRGB(75, 85, 105), Transparency = 0.25}, panel)

local title = create("TextLabel", {
    Size = UDim2.new(1, -48, 0, 36),
    Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1,
    Text = "B1UU AIM ASSISTANT",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local close = create("TextButton", {
    Size = UDim2.fromOffset(30, 28),
    Position = UDim2.new(1, -36, 0, 4),
    BackgroundColor3 = Color3.fromRGB(55, 60, 72),
    Text = "×",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 19,
}, panel)
create("UICorner", {CornerRadius = UDim.new(0, 7)}, close)

local status = create("TextLabel", {
    Size = UDim2.new(1, -24, 0, 24),
    Position = UDim2.fromOffset(12, 42),
    BackgroundTransparency = 1,
    Text = "Status: OFF",
    TextColor3 = Color3.fromRGB(255, 160, 160),
    Font = Enum.Font.GothamMedium,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local targetLabel = create("TextLabel", {
    Size = UDim2.new(1, -24, 0, 24),
    Position = UDim2.fromOffset(12, 67),
    BackgroundTransparency = 1,
    Text = "Target: none",
    TextColor3 = Color3.fromRGB(205, 210, 222),
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local function makeButton(text, y, callback)
    local button = create("TextButton", {
        Size = UDim2.new(1, -24, 0, 32),
        Position = UDim2.fromOffset(12, y),
        BackgroundColor3 = Color3.fromRGB(48, 54, 67),
        Text = text,
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
    }, panel)
    create("UICorner", {CornerRadius = UDim.new(0, 8)}, button)
    button.Activated:Connect(callback)
    return button
end

local toggleButton
toggleButton = makeButton("Enable aim: OFF", 96, function()
    Settings.Enabled = not Settings.Enabled
    toggleButton.Text = "Enable aim: " .. (Settings.Enabled and "ON" or "OFF")
    status.Text = "Status: " .. (Settings.Enabled and "ON" or "OFF")
    status.TextColor3 = Settings.Enabled and Color3.fromRGB(130, 235, 160) or Color3.fromRGB(255, 160, 160)
end)

local speedButton
speedButton = makeButton("Flick speed: FAST", 134, function()
    if Settings.TurnTime <= 0.035 then
        Settings.TurnTime = 0.16
        speedButton.Text = "Flick speed: SLOW"
    elseif Settings.TurnTime <= 0.08 then
        Settings.TurnTime = 0.035
        speedButton.Text = "Flick speed: INSTANT"
    else
        Settings.TurnTime = 0.08
        speedButton.Text = "Flick speed: FAST"
    end
end)

local espButton
espButton = makeButton("NPC ESP: ON", 172, function()
    Settings.ShowESP = not Settings.ShowESP
    espButton.Text = "NPC ESP: " .. (Settings.ShowESP and "ON" or "OFF")
end)

local minimize = create("TextButton", {
    Size = UDim2.fromOffset(44, 44),
    Position = UDim2.new(0, 16, 0.38, 0),
    BackgroundColor3 = Color3.fromRGB(35, 42, 58),
    Text = "AI",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    Visible = false,
}, gui)
create("UICorner", {CornerRadius = UDim.new(1, 0)}, minimize)

close.Activated:Connect(function()
    panel.Visible = false
    minimize.Visible = true
end)
minimize.Activated:Connect(function()
    panel.Visible = true
    minimize.Visible = false
end)

-- Drag panel and floating reopen button.
local function makeDraggable(handle, object)
    local dragging, dragInput, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = object.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            object.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end
makeDraggable(title, panel)
makeDraggable(minimize, minimize)

local highlights = {}
local cachedTargets = {}
local lastScan = 0

local function isPlayerModel(model)
    return Players:GetPlayerFromCharacter(model) ~= nil
end

local function getAimPart(model)
    return model:FindFirstChild(Settings.AimPart)
        or model:FindFirstChild("Head")
        or model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("UpperTorso")
end

local function scanNPCs()
    local found = {}
    local character = LocalPlayer.Character
    for _, object in ipairs(Workspace:GetDescendants()) do
        if object:IsA("Model") and object ~= character and not isPlayerModel(object) then
            local humanoid = object:FindFirstChildOfClass("Humanoid")
            local part = getAimPart(object)
            if humanoid and humanoid.Health > 0 and part and part:IsA("BasePart") then
                local root = character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head"))
                if root and (root.Position - part.Position).Magnitude <= Settings.MaxDistance then
                    table.insert(found, {Model = object, Humanoid = humanoid, Part = part})
                end
            end
        end
    end
    return found
end

local function updateHighlights(targets)
    local present = {}
    for _, target in ipairs(targets) do
        local model = target.Model
        present[model] = true
        if Settings.ShowESP and not highlights[model] then
            local h = Instance.new("Highlight")
            h.Name = "B1uuNPCOutline"
            h.FillColor = Color3.fromRGB(255, 90, 90)
            h.OutlineColor = Color3.new(1, 1, 1)
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.Parent = model
            highlights[model] = h
        end
    end
    for model, h in pairs(highlights) do
        if not present[model] or not Settings.ShowESP then
            h:Destroy()
            highlights[model] = nil
        end
    end
end

local function chooseTarget(camera, targets)
    local viewport = camera.ViewportSize
    local center = Vector2.new(viewport.X / 2, viewport.Y / 2)
    local best, bestDistance
    for _, target in ipairs(targets) do
        local point, onScreen = camera:WorldToViewportPoint(target.Part.Position)
        if onScreen and point.Z > 0 then
            local screenDistance = (Vector2.new(point.X, point.Y) - center).Magnitude
            if screenDistance <= Settings.FieldOfView and (not bestDistance or screenDistance < bestDistance) then
                best = target
                bestDistance = screenDistance
            end
        end
    end
    return best
end

local activeTween
local lastAimedModel
local function aimAt(target)
    local camera = Workspace.CurrentCamera
    if not camera or not target or not target.Part.Parent then return end
    -- Only start a new flick when the selected NPC changes; don't restart a tween every frame.
    if lastAimedModel == target.Model then return end
    lastAimedModel = target.Model

    local origin = camera.CFrame.Position
    local destination = target.Part.Position
    local goal = CFrame.lookAt(origin, destination)

    if activeTween then activeTween:Cancel() activeTween = nil end
    if Settings.TurnTime <= 0.035 then
        camera.CFrame = goal
    else
        activeTween = TweenService:Create(camera, TweenInfo.new(Settings.TurnTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {CFrame = goal})
        activeTween:Play()
    end

    -- Turn the local avatar's body toward the NPC as well as adjusting the view.
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if root then
        local from = root.Position
        local to = Vector3.new(destination.X, from.Y, destination.Z)
        if (to - from).Magnitude > 0.01 then
            root.CFrame = CFrame.lookAt(from, to)
        end
    end
    targetLabel.Text = "Target: " .. target.Model.Name
end

-- Simple text command panel through the in-game chat input.
-- Commands: /ai on, /ai off, /ai speed fast|instant|slow, /ai esp on|off
local function handleCommand(message)
    local msg = string.lower(message)
    if msg == "/ai on" then
        Settings.Enabled = true
        toggleButton.Text = "Enable aim: ON"
        status.Text = "Status: ON"
        status.TextColor3 = Color3.fromRGB(130, 235, 160)
    elseif msg == "/ai off" then
        Settings.Enabled = false
        toggleButton.Text = "Enable aim: OFF"
        status.Text = "Status: OFF"
        status.TextColor3 = Color3.fromRGB(255, 160, 160)
    elseif msg == "/ai speed instant" then
        Settings.TurnTime = 0.02
        speedButton.Text = "Flick speed: INSTANT"
    elseif msg == "/ai speed fast" then
        Settings.TurnTime = 0.08
        speedButton.Text = "Flick speed: FAST"
    elseif msg == "/ai speed slow" then
        Settings.TurnTime = 0.16
        speedButton.Text = "Flick speed: SLOW"
    elseif msg == "/ai esp on" then
        Settings.ShowESP = true
        espButton.Text = "NPC ESP: ON"
    elseif msg == "/ai esp off" then
        Settings.ShowESP = false
        espButton.Text = "NPC ESP: OFF"
    end
end

for _, player in ipairs(Players:GetPlayers()) do
    player.Chatted:Connect(function(message)
        if player == LocalPlayer then handleCommand(message) end
    end)
end
Players.PlayerAdded:Connect(function(player)
    player.Chatted:Connect(function(message)
        if player == LocalPlayer then handleCommand(message) end
    end)
end)

RunService.Heartbeat:Connect(function()
    if os.clock() - lastScan >= Settings.ScanInterval then
        lastScan = os.clock()
        cachedTargets = scanNPCs()
        updateHighlights(cachedTargets)
    end
    if Settings.Enabled then
        local camera = Workspace.CurrentCamera
        if camera then
            local target = chooseTarget(camera, cachedTargets)
            if target then
                aimAt(target)
            else
                lastAimedModel = nil
                targetLabel.Text = "Target: none (no NPC in FOV)"
            end
        end
    else
        lastAimedModel = nil
    end
end)

print("[B1UU Aim Assistant] Loaded. NPC-only targeting. Chat commands: /ai on, /ai off, /ai speed fast|instant|slow, /ai esp on|off")
