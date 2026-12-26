-- helpermobileplayer.lua
-- Arceus X Android | MM2 / MMV
-- Mobile-safe tap helper: no full-screen GUI overlays.
-- Native touch controls, camera dragging, Shift Lock, joystick, jump and hotbar
-- are not covered or blocked. A short tap outside protected control zones
-- triggers a simulated center click. Original game touch may also register.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
if not player then
    warn("[helpermobileplayer] LocalPlayer unavailable")
    return
end

pcall(function()
    local old = CoreGui:FindFirstChild("HelperMobilePlayerGui")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "HelperMobilePlayerGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100

local notice = Instance.new("TextLabel")
notice.Name = "Notice"
notice.AnchorPoint = Vector2.new(0.5, 0)
notice.Position = UDim2.new(0.5, 0, 0.06, 0)
notice.Size = UDim2.fromOffset(250, 42)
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

local function isProtected(position)
    local camera = Workspace.CurrentCamera
    if not camera then return true end

    local v = camera.ViewportSize
    -- Keep the entire lower band free for joystick, jump and item hotbar.
    if position.Y >= v.Y * 0.76 then
        return true
    end

    -- Keep likely Shift Lock / top-right mobile control area free.
    if position.X >= v.X * 0.78 and position.Y <= v.Y * 0.22 then
        return true
    end

    -- Avoid known control GUI objects by name, where detectable.
    local roots = {CoreGui}
    local playerGui = player:FindFirstChildOfClass("PlayerGui")
    if playerGui then table.insert(roots, playerGui) end

    for _, root in ipairs(roots) do
        for _, obj in ipairs(root:GetDescendants()) do
            if obj:IsA("GuiObject") and obj.Visible then
                local n = string.lower(obj.Name)
                local protectedName =
                    string.find(n, "shift", 1, true)
                    or string.find(n, "lock", 1, true)
                    or string.find(n, "jump", 1, true)
                    or string.find(n, "thumbstick", 1, true)
                    or string.find(n, "joystick", 1, true)
                    or string.find(n, "hotbar", 1, true)
                    or string.find(n, "backpack", 1, true)
                    or string.find(n, "inventory", 1, true)
                    or string.find(n, "slot", 1, true)
                    or string.find(n, "tool", 1, true)

                if protectedName then
                    local p, s = obj.AbsolutePosition, obj.AbsoluteSize
                    if position.X >= p.X and position.X <= p.X + s.X
                        and position.Y >= p.Y and position.Y <= p.Y + s.Y then
                        return true
                    end
                end
            end
        end
    end
    return false
end

local function clickCenter()
    local camera = Workspace.CurrentCamera
    if not camera then return end
    local v = camera.ViewportSize
    local ok, err = pcall(function()
        if type(mouse1click) ~= "function" then
            error("mouse1click is unavailable in this executor")
        end
        mouse1click(math.floor(v.X / 2), math.floor(v.Y / 2))
    end)
    if not ok then
        warn("[helpermobileplayer] Center click failed: " .. tostring(err))
    end
end

local activeTouches = {}
local function isShiftLockEnabled()
    -- Roblox reports an active mouse-lock state as LockCenter on clients
    -- that expose the standard Shift Lock state through UserInputService.
    return UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
end

UserInputService.TouchStarted:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    -- Do absolutely nothing unless Shift Lock is already enabled.
    -- The Shift Lock button itself is protected by isProtected().
    if not isShiftLockEnabled() then return end

    activeTouches[input] = {
        start = input.Position,
        protected = isProtected(input.Position),
        moved = false
    }

    input.Changed:Connect(function()
        local state = activeTouches[input]
        if not state then return end

        if input.UserInputState == Enum.UserInputState.Change then
            local delta = input.Position - state.start
            if delta.Magnitude > 14 then
                state.moved = true
            end
        elseif input.UserInputState == Enum.UserInputState.End then
            activeTouches[input] = nil
            if not state.protected and not state.moved then
                clickCenter()
            end
        end
    end)
end)

UserInputService.TouchEnded:Connect(function(input)
    activeTouches[input] = nil
end)

print("[helpermobileplayer] Mobile-safe tap helper loaded. Shift Lock required.")
print("[helpermobileplayer] Runs only while MouseBehavior is LockCenter; Shift Lock button zone is excluded.")
print("[helpermobileplayer] Short taps outside protected zones send a center click; original tap may also register.")
