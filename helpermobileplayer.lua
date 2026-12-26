-- helpermobileplayer.lua
-- Arceus X Android | MM2 / MMV
-- Attempts center clicks while Shift Lock is active.
-- Standard bottom-left movement joystick and bottom-right jump area are left
-- uncovered so normal movement controls remain usable. Executor APIs vary.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
if not player then
    warn("[helpermobileplayer] LocalPlayer unavailable")
    return
end

-- Stop a previous copy.
pcall(function()
    local old = CoreGui:FindFirstChild("HelperMobilePlayerGui")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "HelperMobilePlayerGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 2147483647

local notice = Instance.new("TextLabel")
notice.Name = "Notice"
notice.AnchorPoint = Vector2.new(0.5, 0)
notice.Position = UDim2.new(0.5, 0, 0.08, 0)
notice.Size = UDim2.fromOffset(230, 42)
notice.BackgroundColor3 = Color3.fromRGB(28, 28, 32)
notice.BackgroundTransparency = 0.12
notice.BorderSizePixel = 0
notice.Text = "helpermobileplayer запущен"
notice.TextColor3 = Color3.new(1, 1, 1)
notice.TextSize = 15
notice.Font = Enum.Font.GothamSemibold
notice.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = notice

gui.Parent = CoreGui

task.delay(3, function()
    if notice and notice.Parent then
        notice:Destroy()
    end
end)

-- Use global touch input instead of an overlay. This avoids covering the
-- actual Roblox Shift Lock button and other game UI.
local clickCenter
local clickBusy = false

local function isControlAt(position)
    local playerGui = player:FindFirstChildOfClass("PlayerGui")
    local roots = {CoreGui}
    if playerGui then table.insert(roots, playerGui) end

    for _, root in ipairs(roots) do
        for _, obj in ipairs(root:GetDescendants()) do
            if obj:IsA("GuiObject") and obj.Visible then
                local name = string.lower(obj.Name)
                if string.find(name, "shift", 1, true)
                    or string.find(name, "lock", 1, true)
                    or string.find(name, "jump", 1, true)
                    or string.find(name, "thumbstick", 1, true)
                    or string.find(name, "joystick", 1, true)
                    or string.find(name, "hotbar", 1, true)
                    or string.find(name, "backpack", 1, true)
                    or string.find(name, "inventory", 1, true)
                    or string.find(name, "slot", 1, true)
                    or string.find(name, "tool", 1, true) then
                    local p, s = obj.AbsolutePosition, obj.AbsoluteSize
                    if position.X >= p.X and position.X <= p.X + s.X
                        and position.Y >= p.Y and position.Y <= p.Y + s.Y then
                        return true
                    end
                end
            end
        end
    end

    -- Safety zones for standard mobile movement controls.
    local camera = Workspace.CurrentCamera
    if camera then
        local v = camera.ViewportSize
        if position.X < v.X * 0.28 and position.Y > v.Y * 0.62 then
            return true
        end
        if position.X > v.X * 0.72 and position.Y > v.Y * 0.62 then
            return true
        end
        -- Keep the bottom item hotbar untouched (all slots across the screen).
        if position.Y >= v.Y * 0.82 then
            return true
        end
    end
    return false
end

clickCenter = function()
    if clickBusy then return end
    clickBusy = true

    local camera = Workspace.CurrentCamera
    if camera then
        local viewport = camera.ViewportSize
        local x = math.floor(viewport.X / 2)
        local y = math.floor(viewport.Y / 2)

        local ok, err = pcall(function()
            if type(mouse1click) ~= "function" then
                error("Arceus X mouse1click API unavailable")
            end
            mouse1click(x, y)
        end)

        if not ok then
            warn("[helpermobileplayer] Center click failed: " .. tostring(err))
        end
    end

    task.delay(0.12, function()
        clickBusy = false
    end)
end

local lastShiftLock = nil
task.spawn(function()
    while gui.Parent do
        local enabled = UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
        if enabled ~= lastShiftLock then
            lastShiftLock = enabled
            print("[helpermobileplayer] Shift Lock: " .. (enabled and "ON" or "OFF"))
        end
        task.wait(0.12)
    end
end)

UserInputService.TouchStarted:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then return end
    if isControlAt(input.Position) then return end
    clickCenter()
end)


print("[helpermobileplayer] Loaded for MM2/MMV. Shift Lock detection active.")
print("[helpermobileplayer] Shift Lock button and mobile control zones are excluded where detectable.")
print("[helpermobileplayer] Note: original touch may also register depending on the game/executor.")
