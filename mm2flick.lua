-- MM2 Flick Trainer | Arceus X Android
-- Targets NPC models only (never player characters).
-- Generic detector: NPC must have a Humanoid and a descendant named like "knife".
-- No mouse1click, no virtual mouse, no input-mode switching.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")

local lp = Players.LocalPlayer
if not lp then return end

local old = CoreGui:FindFirstChild("MM2FlickTrainer")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MM2FlickTrainer"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = CoreGui

local speed = 65
local espEnabled = true
local distanceEnabled = true
local menuOpen = true
local highlights = {}
local labels = {}
local currentTween

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local toggle = make("TextButton", {
    Name = "OpenButton",
    Size = UDim2.fromOffset(44, 44),
    Position = UDim2.new(0, 18, 0.45, 0),
    BackgroundColor3 = Color3.fromRGB(30, 32, 40),
    Text = "F",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 20,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = true
}, gui)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, toggle)

local panel = make("Frame", {
    Name = "Panel",
    Size = UDim2.fromOffset(245, 220),
    Position = UDim2.new(0, 70, 0.40, 0),
    BackgroundColor3 = Color3.fromRGB(24, 26, 32),
    BorderSizePixel = 0,
    Visible = true
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, panel)
make("UIStroke", {Color = Color3.fromRGB(70, 74, 88), Transparency = 0.25}, panel)

local header = make("Frame", {
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundTransparency = 1
}, panel)
make("TextLabel", {
    Size = UDim2.new(1, -48, 1, 0),
    Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1,
    Text = "MM2 FLICK",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 14,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, header)
local close = make("TextButton", {
    Size = UDim2.fromOffset(32, 30),
    Position = UDim2.new(1, -36, 0, 4),
    BackgroundColor3 = Color3.fromRGB(55, 58, 68),
    Text = "×",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 20,
    Font = Enum.Font.GothamBold
}, header)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, close)

local speedText = make("TextLabel", {
    Size = UDim2.new(1, -24, 0, 24),
    Position = UDim2.fromOffset(12, 48),
    BackgroundTransparency = 1,
    Text = "Flick speed: 65",
    TextColor3 = Color3.fromRGB(235,235,240),
    TextSize = 13,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left
}, panel)

local bar = make("Frame", {
    Size = UDim2.new(1, -24, 0, 8),
    Position = UDim2.fromOffset(12, 78),
    BackgroundColor3 = Color3.fromRGB(62, 65, 76),
    BorderSizePixel = 0
}, panel)
make("UICorner", {CornerRadius = UDim.new(1,0)}, bar)
local fill = make("Frame", {
    Size = UDim2.new(0.65, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(100, 170, 255),
    BorderSizePixel = 0
}, bar)
make("UICorner", {CornerRadius = UDim.new(1,0)}, fill)
local knob = make("TextButton", {
    Size = UDim2.fromOffset(20,20),
    Position = UDim2.new(0.65, -10, 0.5, -10),
    BackgroundColor3 = Color3.new(1,1,1),
    Text = "",
    AutoButtonColor = false
}, bar)
make("UICorner", {CornerRadius = UDim.new(1,0)}, knob)

local function addToggle(text, y, getter, setter)
    local b = make("TextButton", {
        Size = UDim2.new(1, -24, 0, 34),
        Position = UDim2.fromOffset(12, y),
        BackgroundColor3 = Color3.fromRGB(42, 45, 55),
        TextColor3 = Color3.new(1,1,1),
        TextSize = 13,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0,8)}, b)
    local function refresh()
        b.Text = "   " .. text .. ": " .. (getter() and "ON" or "OFF")
    end
    b.Activated:Connect(function()
        setter(not getter())
        refresh()
    end)
    refresh()
end

addToggle("Bot ESP", 112, function() return espEnabled end, function(v) espEnabled = v end)
addToggle("Distance", 154, function() return distanceEnabled end, function(v) distanceEnabled = v end)

local hint = make("TextLabel", {
    Size = UDim2.new(1, -24, 0, 25),
    Position = UDim2.fromOffset(12, 190),
    BackgroundTransparency = 1,
    Text = "Tap the screen to flick at knife NPC",
    TextColor3 = Color3.fromRGB(165,170,185),
    TextSize = 10,
    Font = Enum.Font.Gotham,
    TextWrapped = true
}, panel)

local function setSpeedFromX(x)
    local alpha = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
    speed = math.floor(1 + alpha * 99)
    fill.Size = UDim2.new(alpha, 0, 1, 0)
    knob.Position = UDim2.new(alpha, -10, 0.5, -10)
    speedText.Text = "Flick speed: " .. speed
end

local draggingSpeed = false
knob.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingSpeed = true
    end
end)
bar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingSpeed = true
        setSpeedFromX(input.Position.X)
    end
end)
UIS.InputChanged:Connect(function(input)
    if draggingSpeed and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        setSpeedFromX(input.Position.X)
    end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingSpeed = false
    end
end)

toggle.Activated:Connect(function()
    menuOpen = not menuOpen
    panel.Visible = menuOpen
end)
close.Activated:Connect(function()
    menuOpen = false
    panel.Visible = false
end)

-- Drag the floating opener so it can be moved out of the way.
local draggingButton, dragStart, startPos
toggle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingButton = true
        dragStart = input.Position
        startPos = toggle.Position
    end
end)
UIS.InputChanged:Connect(function(input)
    if draggingButton and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        toggle.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingButton = false
    end
end)

local function isPlayerCharacter(model)
    return Players:GetPlayerFromCharacter(model) ~= nil
end

local function hasKnife(model)
    for _, obj in ipairs(model:GetDescendants()) do
        local n = string.lower(obj.Name)
        if string.find(n, "knife", 1, true) then
            if obj:IsA("Tool") or obj:IsA("Model") or obj:IsA("BasePart") then
                return true
            end
        end
    end
    return false
end

local function getAimPart(model)
    return model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
end

local function getBotTargets()
    local found = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and not isPlayerCharacter(obj) then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local part = getAimPart(obj)
            if hum and hum.Health > 0 and part and hasKnife(obj) then
                table.insert(found, {model = obj, humanoid = hum, part = part})
            end
        end
    end
    return found
end

local function updateESP(targets)
    local alive = {}
    for _, target in ipairs(targets) do
        local model = target.model
        alive[model] = true
        if espEnabled then
            if not highlights[model] then
                local h = Instance.new("Highlight")
                h.Name = "MM2FlickBotHighlight"
                h.FillColor = Color3.fromRGB(255, 70, 70)
                h.OutlineColor = Color3.new(1,1,1)
                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                h.Parent = model
                highlights[model] = h
            end
            if distanceEnabled then
                if not labels[model] then
                    local bb = Instance.new("BillboardGui")
                    bb.Name = "MM2FlickDistance"
                    bb.Size = UDim2.fromOffset(120, 24)
                    bb.StudsOffset = Vector3.new(0, 3, 0)
                    bb.AlwaysOnTop = true
                    bb.Adornee = target.part
                    bb.Parent = gui
                    local t = make("TextLabel", {
                        Size = UDim2.fromScale(1,1),
                        BackgroundTransparency = 1,
                        TextColor3 = Color3.new(1,1,1),
                        TextStrokeTransparency = 0.25,
                        TextSize = 12,
                        Font = Enum.Font.GothamBold
                    }, bb)
                    labels[model] = {gui = bb, text = t}
                end
                local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                if root then
                    labels[model].text.Text = tostring(math.floor((root.Position - target.part.Position).Magnitude)) .. " studs"
                end
            elseif labels[model] then
                labels[model].gui:Destroy()
                labels[model] = nil
            end
        end
    end
    for model, h in pairs(highlights) do
        if not alive[model] or not espEnabled then
            h:Destroy()
            highlights[model] = nil
        end
    end
    for model, entry in pairs(labels) do
        if not alive[model] or not distanceEnabled or not espEnabled then
            entry.gui:Destroy()
            labels[model] = nil
        end
    end
end

local function chooseTarget(targets, camera)
    local best, bestAngle
    local look = camera.CFrame.LookVector
    for _, target in ipairs(targets) do
        local direction = (target.part.Position - camera.CFrame.Position).Unit
        local angle = math.acos(math.clamp(look:Dot(direction), -1, 1))
        if not bestAngle or angle < bestAngle then
            best, bestAngle = target, angle
        end
    end
    return best
end

local lastScan = 0
local cachedTargets = {}
RunService.Heartbeat:Connect(function()
    if os.clock() - lastScan > 0.35 then
        lastScan = os.clock()
        cachedTargets = getBotTargets()
        updateESP(cachedTargets)
    end
end)

local function flick()
    local camera = Workspace.CurrentCamera
    if not camera then return end
    local target = chooseTarget(cachedTargets, camera)
    if not target then
        warn("[MM2 Flick] No NPC with a knife detected. The game may use a different bot model/weapon name.")
        return
    end
    local origin = camera.CFrame.Position
    local destination = target.part.Position
    local goal = CFrame.lookAt(origin, destination)
    if currentTween then currentTween:Cancel() end
    local duration = 0.36 - ((speed - 1) / 99) * 0.345
    currentTween = TweenService:Create(camera, TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {CFrame = goal})
    currentTween:Play()
end

UIS.TouchTap:Connect(function(_, gameProcessed)
    if gameProcessed then return end
    flick()
end)

print("[MM2 Flick] Loaded. NPC-only knife detector active; tap the game screen to flick.")
print("[MM2 Flick] Generic detector may need adapting if this game's bots do not expose a Humanoid/Knife descendant.")
