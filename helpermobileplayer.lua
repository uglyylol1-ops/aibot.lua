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

-- Two transparent capture regions. The lower-left and lower-right corners
-- stay clear for the standard Roblox mobile joystick and jump button.
local catchers = {}
local clickCenter

local function makeCatcher(name, size, position)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = size
    button.Position = position
    button.BackgroundTransparency = 1
    button.Text = ""
    button.AutoButtonColor = false
    button.Visible = true
    button.Active = false
    button.Selectable = false
    button.ZIndex = 1
    button.Parent = gui
    table.insert(catchers, button)
    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            clickCenter()
        end
    end)
end

-- Most of the upper screen, plus a narrow central strip at the bottom.
makeCatcher("UpperTouchCatcher", UDim2.new(1, 0, 0.70, 0), UDim2.new(0, 0, 0, 0))
makeCatcher("CenterBottomTouchCatcher", UDim2.new(0.34, 0, 0.30, 0), UDim2.new(0.33, 0, 0.70, 0))

gui.Parent = CoreGui

task.delay(3, function()
    if notice and notice.Parent then
        notice:Destroy()
    end
end)

local clickBusy = false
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
        for _, catcher in ipairs(catchers) do
            catcher.Active = enabled
        end

        if enabled ~= lastShiftLock then
            lastShiftLock = enabled
            print("[helpermobileplayer] Shift Lock: " .. (enabled and "ON" or "OFF"))
        end

        task.wait(0.12)
    end
end)

print("[helpermobileplayer] Loaded for MM2/MMV. Shift Lock detection active.")
print("[helpermobileplayer] Shift Lock capture excludes bottom-left joystick and bottom-right jump area.")
print("[helpermobileplayer] Note: captured taps are simulated at screen center; original touch may also register.")
