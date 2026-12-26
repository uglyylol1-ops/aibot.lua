-- helpermobileplayer.lua
-- Arceus X Android | MM2 / MMV
-- Touch catcher with protected mobile-control zones.
-- Executor click APIs and game UI layouts vary; tune exclusion zones if needed.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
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
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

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
notice.ZIndex = 20
notice.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = notice

local clickBusy = false
local function clickCenter()
    if clickBusy then return end
    clickBusy = true

    local camera = Workspace.CurrentCamera
    if camera then
        local viewport = camera.ViewportSize
        local x, y = math.floor(viewport.X / 2), math.floor(viewport.Y / 2)
        local ok, err = pcall(function()
            if type(mouse1click) ~= "function" then
                error("mouse1click is unavailable in this executor")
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

local function makeCatcher(name, xScale, yScale, wScale, hScale)
    local button = Instance.new("TextButton")
    button.Name = name
    button.AnchorPoint = Vector2.zero
    button.Position = UDim2.fromScale(xScale, yScale)
    button.Size = UDim2.fromScale(wScale, hScale)
    button.BackgroundTransparency = 1
    button.BorderSizePixel = 0
    button.Text = ""
    button.AutoButtonColor = false
    button.Active = true
    button.Selectable = false
    button.ZIndex = 5
    button.Parent = gui

    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            clickCenter()
        end
    end)
end

-- Catch most of the screen, but leave the mobile controls untouched:
-- bottom 24% = joystick, jump button and item hotbar.
-- right-side upper control zone = typical mobile Shift Lock button.
-- The top-right strip is also left clear for alternate Shift Lock layouts.
makeCatcher("CatchUpperLeft", 0, 0, 0.78, 0.76)
makeCatcher("CatchUpperRight", 0.78, 0, 0.22, 0.18)
makeCatcher("CatchMiddleLeft", 0, 0.18, 0.78, 0.58)
makeCatcher("CatchMiddleRight", 0.78, 0.18, 0.22, 0.34)

gui.Parent = CoreGui

task.delay(3, function()
    if notice and notice.Parent then
        notice:Destroy()
    end
end)

print("[helpermobileplayer] Loaded. Catch zones active.")
print("[helpermobileplayer] Bottom mobile controls/hotbar and right-side Shift Lock area are excluded.")
print("[helpermobileplayer] Note: touches inside catcher zones are intercepted; UI/game buttons there may not respond.")
