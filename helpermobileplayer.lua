-- helpermobileplayer.lua
-- Arceus X Android | MM2 / MMV
-- Captures screen taps while Shift Lock is active and attempts to issue
-- a mouse click at the viewport center. Executor input APIs vary; test in a
-- private server first. While active, the transparent overlay captures taps,
-- including taps on mobile controls.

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

-- Transparent full-screen touch catcher. It is enabled only while Shift Lock
-- is detected. This is the closest available client-side approximation;
-- Roblox does not expose a universal API to rewrite the original touch event.
local catcher = Instance.new("TextButton")
catcher.Name = "TouchCatcher"
catcher.Size = UDim2.fromScale(1, 1)
catcher.Position = UDim2.fromScale(0, 0)
catcher.BackgroundTransparency = 1
catcher.Text = ""
catcher.AutoButtonColor = false
catcher.Visible = true
catcher.Active = false
catcher.Selectable = false
catcher.ZIndex = 1
catcher.Parent = gui

gui.Parent = CoreGui

task.delay(3, function()
    if notice and notice.Parent then
        notice:Destroy()
    end
end)

local clickBusy = false
local function clickCenter()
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

catcher.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        clickCenter()
    end
end)

local lastShiftLock = nil
task.spawn(function()
    while gui.Parent do
        local enabled = UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
        catcher.Active = enabled

        if enabled ~= lastShiftLock then
            lastShiftLock = enabled
            print("[helpermobileplayer] Shift Lock: " .. (enabled and "ON" or "OFF"))
        end

        task.wait(0.12)
    end
end)

print("[helpermobileplayer] Loaded for MM2/MMV. Shift Lock detection active.")
print("[helpermobileplayer] Note: while Shift Lock is on, the overlay captures screen taps.")
