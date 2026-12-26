-- helpermobileplayer.lua
-- Arceus X Android | MM2 / MMV
-- Safe mobile version: never intercepts or replaces touch input.
-- Native Roblox controls (Shift Lock, joystick, camera, hotbar, tools)
-- remain fully under Roblox/game control.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
if not player then
    warn("[helpermobileplayer] LocalPlayer unavailable")
    return
end

-- Remove an earlier copy of this notification GUI.
pcall(function()
    local old = CoreGui:FindFirstChild("HelperMobilePlayerGui")
    if old then
        old:Destroy()
    end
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

-- Intentionally no TouchStarted hook, overlay, simulated click,
-- MouseBehavior override, or mobile-control interception.
print("[helpermobileplayer] Safe mobile mode loaded.")
print("[helpermobileplayer] Native Shift Lock, joystick, camera and hotbar are untouched.")
