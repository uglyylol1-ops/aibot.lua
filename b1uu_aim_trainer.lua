-- B1UU AI Companion: text chat + basic movement commands only.
-- No aimbot, flick, ESP, target lock, or microphone.
-- Full generative AI needs an OpenAI-compatible proxy URL in CONFIG.AI_ENDPOINT.
-- Keep API secrets on your proxy; never commit private keys to GitHub.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer
if not player then return end

local CONFIG = {AI_ENDPOINT = "", AI_MODEL = "gpt-4o-mini", HISTORY_LIMIT = 18}
local old = CoreGui:FindFirstChild("B1uuAICompanion")
if old then old:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "B1uuAICompanion"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = CoreGui

local function make(class, props, parent)
    local o = Instance.new(class)
    for k,v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end
local camera = workspace.CurrentCamera
local panel
local function fitPanel()
    local v = camera and camera.ViewportSize or Vector2.new(360, 700)
    local w = math.max(260, math.min(360, v.X - 24))
    local h = math.max(260, math.min(390, v.Y - 100))
    panel.Size = UDim2.fromOffset(w, h)
    panel.Position = UDim2.new(0.5, -w/2, 0.5, -h/2)
end
panel = make("Frame",{Size=UDim2.fromOffset(320,360),Position=UDim2.new(0.5,-160,0.5,-180),BackgroundColor3=Color3.fromRGB(23,26,34),BorderSizePixel=0,Active=true},gui)
fitPanel()
if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(fitPanel) end
make("UICorner",{CornerRadius=UDim.new(0,12)},panel)
make("UIStroke",{Color=Color3.fromRGB(75,85,105),Transparency=.25},panel)

-- Drag the chat window with touch or mouse using its header.
local dragBar = make("Frame",{Size=UDim2.new(1,-48,0,42),Position=UDim2.fromOffset(0,0),BackgroundTransparency=1,Active=true,ZIndex=4},panel)
local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
dragBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = panel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
dragBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y)
    end
end)
make("TextLabel",{Size=UDim2.new(1,-50,0,36),Position=UDim2.fromOffset(12,0),BackgroundTransparency=1,Text="AI COMPANION · B1UU",TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left},panel)
local close=make("TextButton",{Size=UDim2.fromOffset(30,28),Position=UDim2.new(1,-36,0,4),Text="×",TextSize=19,TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(55,60,72)},panel)
make("UICorner",{CornerRadius=UDim.new(0,7)},close)
local status=make("TextLabel",{Size=UDim2.new(1,-24,0,18),Position=UDim2.fromOffset(12,36),BackgroundTransparency=1,Text="Text chat · microphone off",TextColor3=Color3.fromRGB(150,205,170),Font=Enum.Font.Gotham,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left},panel)
local log=make("ScrollingFrame",{Size=UDim2.new(1,-20,1,-110),Position=UDim2.fromOffset(10,58),BackgroundColor3=Color3.fromRGB(30,34,44),BorderSizePixel=0,ScrollBarThickness=4,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()},panel)
make("UICorner",{CornerRadius=UDim.new(0,8)},log)
make("UIPadding",{PaddingTop=UDim.new(0,7),PaddingBottom=UDim.new(0,7),PaddingLeft=UDim.new(0,7),PaddingRight=UDim.new(0,7)},log)
make("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},log)
local box=make("TextBox",{Size=UDim2.new(1,-82,0,40),Position=UDim2.new(0,10,1,-48),BackgroundColor3=Color3.fromRGB(42,47,59),Text="",PlaceholderText="Напиши сообщение...",PlaceholderColor3=Color3.fromRGB(155,160,172),TextColor3=Color3.new(1,1,1),Font=Enum.Font.Gotham,TextSize=14,ClearTextOnFocus=false,TextEditable=true,MultiLine=false,Active=true,ZIndex=5},panel)
make("UICorner",{CornerRadius=UDim.new(0,8)},box)
local send=make("TextButton",{Size=UDim2.fromOffset(62,40),Position=UDim2.new(1,-72,1,-48),BackgroundColor3=Color3.fromRGB(75,112,180),Text="SEND",TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextSize=11,Active=true,ZIndex=5},panel)
make("UICorner",{CornerRadius=UDim.new(0,8)},send)
local reopen=make("TextButton",{Size=UDim2.fromOffset(46,46),Position=UDim2.new(0,16,0.72,0),BackgroundColor3=Color3.fromRGB(47,67,100),Text="AI",TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextSize=14,Visible=false},gui)
make("UICorner",{CornerRadius=UDim.new(1,0)},reopen)
close.Activated:Connect(function() panel.Visible=false reopen.Visible=true end)
reopen.Activated:Connect(function() panel.Visible=true reopen.Visible=false end)

local history={{role="system",content="Ты дружелюбный русскоязычный игровой напарник пользователя в Roblox MM2 Aim Trainer 2 от b1uu. Общайся естественно, разнообразно, помни контекст. Пользователь пишет текстом, микрофон не использовать. Не утверждай, что выполнил игровое действие, если оно не выполнено."}}
local busy=false
local humanoid,root
local moveDirection = Vector3.zero
local RunService = game:GetService("RunService")
RunService.Heartbeat:Connect(function()
    if moveDirection.Magnitude > 0 and humanoid and humanoid.Parent then humanoid:Move(moveDirection, false) end
end)
local function character()
    local c=player.Character
    humanoid=c and c:FindFirstChildOfClass("Humanoid")
    root=c and c:FindFirstChild("HumanoidRootPart")
end
character()
player.CharacterAdded:Connect(function() task.wait(1) character() end)

local function say(who,msg,err)
    local b=make("TextLabel",{Size=UDim2.new(1,-2,0,24),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=who=="Ты" and Color3.fromRGB(43,58,80) or Color3.fromRGB(43,48,60),BorderSizePixel=0,Text=who..": "..tostring(msg),TextColor3=err and Color3.fromRGB(255,160,160) or Color3.fromRGB(238,240,246),Font=Enum.Font.Gotham,TextSize=12,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},log)
    make("UICorner",{CornerRadius=UDim.new(0,7)},b)
    make("UIPadding",{PaddingTop=UDim.new(0,7),PaddingBottom=UDim.new(0,7),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)},b)
    task.defer(function() log.CanvasPosition=Vector2.new(0,math.max(0,log.AbsoluteCanvasSize.Y)) end)
end

local function gameCommand(text)
    local s=string.lower(text)
    character()
    if s=="стоп" or s=="остановись" then
        moveDirection = Vector3.zero
        if humanoid then humanoid:Move(Vector3.zero,false) end
        return "Остановился."
    elseif s=="вперёд" or s=="вперед" or s=="иди вперёд" or s=="иди вперед" then
        if humanoid and root then moveDirection = root.CFrame.LookVector return "Двигаюсь вперёд." end
        return "Не вижу персонажа."
    elseif s=="назад" then
        if humanoid and root then moveDirection = -root.CFrame.LookVector return "Двигаюсь назад." end
        return "Не вижу персонажа."
    elseif s=="налево" then
        if humanoid and root then moveDirection = -root.CFrame.RightVector return "Двигаюсь налево." end
        return "Не вижу персонажа."
    elseif s=="направо" then
        if humanoid and root then moveDirection = root.CFrame.RightVector return "Двигаюсь направо." end
        return "Не вижу персонажа."
    elseif s=="прыгай" or s=="прыгни" then
        if humanoid then moveDirection = Vector3.zero humanoid.Jump=true return "Прыгаю." end
        return "Не вижу персонажа."
    end
    return nil
end

local function ask(text)
    if CONFIG.AI_ENDPOINT=="" then
        say("ИИ","Интерфейс чата готов, но свободные ответы пока не подключены: нужен адрес ИИ-сервера в CONFIG.AI_ENDPOINT. Базовые команды движения уже работают. Это не шаблонный ИИ — подключение модели ещё требуется.",true)
        return
    end
    if type(request)~="function" then say("ИИ","В этом executor нет HTTP request-функции.",true) return end
    table.insert(history,{role="user",content=text})
    while #history>CONFIG.HISTORY_LIMIT+1 do table.remove(history,2) end
    busy=true status.Text="ИИ отвечает..."
    task.spawn(function()
        local ok,res=pcall(function()
            return request({Url=CONFIG.AI_ENDPOINT,Method="POST",Headers={["Content-Type"]="application/json"},Body=HttpService:JSONEncode({model=CONFIG.AI_MODEL,messages=history,temperature=.85})})
        end)
        local answer
        if ok and res and res.Body then
            local parsedOk,data=pcall(function() return HttpService:JSONDecode(res.Body) end)
            if parsedOk and data.choices and data.choices[1] and data.choices[1].message then answer=data.choices[1].message.content end
        end
        if answer then table.insert(history,{role="assistant",content=answer}) say("ИИ",answer)
        else say("ИИ","Не получилось получить ответ от ИИ-сервера. Проверь endpoint и формат OpenAI Chat Completions.",true) end
        busy=false status.Text="Text chat · microphone off"
    end)
end

local function submit()
    local text=box.Text
    if text=="" or busy then return end
    box.Text=""
    say("Ты",text)
    local result=gameCommand(text)
    if result then say("ИИ",result) else ask(text) end
end
send.Activated:Connect(submit)
box.FocusLost:Connect(function(enter) if enter then submit() end end)
say("ИИ","Я здесь. Пиши мне сообщения или команды: «вперёд», «назад», «налево», «направо», «прыгай», «стоп».")
print("[B1UU AI Companion] Chat UI loaded. Configure CONFIG.AI_ENDPOINT to connect a real AI model.")
