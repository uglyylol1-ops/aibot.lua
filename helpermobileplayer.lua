-- helpermobileplayer.lua
-- Arceus X / Roblox mobile helper
-- This version shows a startup notification and detects Shift Lock state.
-- It does NOT redirect physical touch input: Roblox/executor APIs do not
-- provide a reliable cross-executor way to cancel a real touch and replace it.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
if not player then
    warn("[helpermobileplayer] LocalPlayer unavailable.")
    return
end

-- Remove an old copy of this notification if the script is re-executed.
pcall(function()
    local old = CoreGui:FindFirstChild("HelperMobilePlayerNotice")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "HelperMobilePlayerNotice"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true

local label = Instance.new("TextLabel")
label.Name = "Notice"
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.new(0.5, 0, 0.08, 0)
label.Size = UDim2.new(0, 220, 0, 42)
label.BackgroundColor3 = Color3.fromRGB(28, 28, 32)
label.BackgroundTransparency = 0.12
label.BorderSizePixel = 0
label.Text = "helpermobileplayer запущен"
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.TextSize = 15
label.Font = Enum.Font.GothamSemibold
label.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = label

gui.Parent = CoreGui

task.delay(3, function()
    if gui and gui.Parent then
        gui:Destroy()
    end
end)

-- Shift Lock state can be observed on many clients through MouseBehavior.
-- This is detection only; it does not intercept or rewrite screen touches.
local lastState = nil
task.spawn(function()
    while task.wait(0.15) do
        local enabled = UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
        if enabled ~= lastState then
            lastState = enabled
            print("[helpermobileplayer] Shift Lock: " .. (enabled and "ON" or "OFF"))
        end
    end
end)

print("[helpermobileplayer] Loaded. Shift Lock detection active.")
print("[helpermobileplayer] Touch-to-center redirection is not implemented.")
