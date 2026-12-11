
if getgenv().FEMSTRIKE_LOADED then pcall(function() getgenv().FEMSTRIKE_CLEANUP() end) task.wait(0.6) end
getgenv().FEMSTRIKE_LOADED = true

local Players, Workspace, Lighting = game:GetService("Players"), game:GetService("Workspace"), game:GetService("Lighting")
local RunService, UIS, VIM = game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("VirtualInputManager")
local Tween, HS, Camera = game:GetService("TweenService"), game:GetService("HttpService"), Workspace.CurrentCamera
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local PINK, LAV = Color3.fromRGB(255,140,200), Color3.fromRGB(200,150,255)

-- === INTRO (оставил, он работает) ===
task.spawn(function()
    local g = Instance.new("ScreenGui"); g.Name = "FSIntro"; g.IgnoreGuiInset = true; g.DisplayOrder = 9999
    pcall(function() g.Parent = game:GetService("CoreGui") end)
    if not g.Parent then g.Parent = LP:WaitForChild("PlayerGui") end
    local bg = Instance.new("Frame", g); bg.Size = UDim2.fromScale(1,1); bg.BackgroundColor3 = Color3.fromRGB(10,5,15); bg.BackgroundTransparency = 1
    local t = Instance.new("TextLabel", bg); t.Size = UDim2.fromOffset(400,100); t.Position = UDim2.new(0.5,0,0.5,-150); t.AnchorPoint = Vector2.new(0.5,0.5); t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBlack; t.Text = "✿ femstrike ✿"; t.TextColor3 = PINK; t.TextSize = 56; t.TextTransparency = 1
    local s = Instance.new("TextLabel", bg); s.Size = UDim2.fromOffset(400,30); s.Position = UDim2.new(0.5,0,0.5,130); s.AnchorPoint = Vector2.new(0.5,0.5); s.BackgroundTransparency = 1; s.Font = Enum.Font.Gotham; s.Text = "astolfo's blessing ♡"; s.TextColor3 = LAV; s.TextSize = 22; s.TextTransparency = 1
    local fi = TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    Tween:Create(bg, fi, {BackgroundTransparency = 0}):Play(); Tween:Create(t, fi, {TextTransparency = 0}):Play(); Tween:Create(s, fi, {TextTransparency = 0}):Play()
    task.wait(2.2)
    local fo = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    Tween:Create(bg, fo, {BackgroundTransparency = 1}):Play(); Tween:Create(t, fo, {TextTransparency = 1}):Play(); Tween:Create(s, fo, {TextTransparency = 1}):Play()
    task.wait(0.6); g:Destroy()
end)

-- === ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ===
local function safeCall(fn, ...) local ok, err = pcall(fn, ...) if not ok then warn("[femstrike]", err) end return ok end

-- === СОЗДАНИЕ 3D АВАТАРА ===
local function createAvatarViewport(parent)
    local vp = Instance.new("ViewportFrame")
    vp.Size = UDim2.new(1, 0, 1, 0)
    vp.BackgroundTransparency = 1
    vp.Ambient = Color3.fromRGB(255, 255, 255)
    vp.LightColor = Color3.fromRGB(255, 255, 255)
    vp.Parent = parent

    local cam = Instance.new("Camera")
    cam.FieldOfView = 30
    cam.Parent = vp
    vp.CurrentCamera = cam

    local function updateAvatar()
        for _, c in ipairs(vp:GetChildren()) do if c:IsA("Model") then c:Destroy() end end
        local char = LP.Character
        if not char then return end
        local clone = char:Clone()
        clone.Archivable = true
        clone.Parent = vp
        clone:SetPrimaryPartCFrame(CFrame.new(0, -1.5, -6))
        -- Убираем скрипты и лишнее
        for _, obj in ipairs(clone:GetDescendants()) do
            if obj:IsA("Script") or obj:IsA("LocalScript") or obj:IsA("Humanoid") then obj:Destroy() end
        end
        cam.CFrame = CFrame.new(Vector3.new(0, 2, 8), Vector3.new(0, 0, 0))
    end

    updateAvatar()
    LP.CharacterAdded:Connect(function() task.wait(1); updateAvatar() end)
    return vp
end

-- === НАСТРОЙКИ ===
local C = {
    Silent=false, SilentFOV=200, Aimbot=false, AimFOV=150, AimSmooth=0.20, AimPart="Head",
    ESP=false, ESPBox=true, ESPName=true, ESPDistance=true, ESPHealth=true, ESPSkeleton=true, ESPTeamCheck=true,
    HandColorEnabled=false, HandColor=PINK, WeaponColorEnabled=false, WeaponColor=LAV,
    Radar=false, RadarSize=280, HudScale=1, HudOpacity=0.05,
}
local Binds = { Silent=Enum.KeyCode.Q, Aimbot=nil, ESP=Enum.KeyCode.E }

-- === UI ===
local gui = Instance.new("ScreenGui")
gui.Name = "femstrike_GUI"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.DisplayOrder = 999
gui.Parent = LP:WaitForChild("PlayerGui")

local P = { bg=Color3.fromRGB(25,12,30), panel=Color3.fromRGB(42,22,48), panel2=Color3.fromRGB(55,30,62), text=Color3.fromRGB(255,235,245), dim=Color3.fromRGB(200,160,185), off=Color3.fromRGB(60,40,65), pink=PINK, lav=LAV }

local main = Instance.new("Frame", gui)
main.Size = UDim2.fromOffset(480, 580)
main.Position = UDim2.fromOffset(50, 60)
main.BackgroundColor3 = P.bg; main.BackgroundTransparency = 0.05
main.BorderSizePixel = 0; main.ClipsDescendants = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 16)
local stroke = Instance.new("UIStroke", main); stroke.Color = PINK; stroke.Thickness = 1.8; stroke.Transparency = 0.2
local uiScale = Instance.new("UIScale", main); uiScale.Scale = 1

-- Header
local header = Instance.new("Frame", main); header.Size = UDim2.new(1,0,0,60); header.BackgroundColor3 = P.panel; header.BorderSizePixel = 0
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 16)
local title = Instance.new("TextLabel", header); title.Size = UDim2.new(1,-160,0,30); title.Position = UDim2.fromOffset(20,8); title.BackgroundTransparency = 1; title.Text = "✿ femstrike ✿"; title.TextColor3 = PINK; title.Font = Enum.Font.GothamBlack; title.TextSize = 22; title.TextXAlignment = Enum.TextXAlignment.Left
local sub = Instance.new("TextLabel", header); sub.Size = UDim2.new(1,-160,0,20); sub.Position = UDim2.fromOffset(20,34); sub.BackgroundTransparency = 1; sub.Text = "astolfo's blessing ♡"; sub.TextColor3 = P.dim; sub.Font = Enum.Font.Gotham; sub.TextSize = 12; sub.TextXAlignment = Enum.TextXAlignment.Left

-- Кнопки управления
local minBtn = Instance.new("TextButton", header); minBtn.Size = UDim2.fromOffset(34,34); minBtn.Position = UDim2.new(1,-84,0.5,-17); minBtn.BackgroundColor3 = P.panel2; minBtn.Text = "-"; minBtn.TextColor3 = PINK; minBtn.Font = Enum.Font.GothamBlack; minBtn.TextSize = 22
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(1,0)

local closeBtn = Instance.new("TextButton", header); closeBtn.Size = UDim2.fromOffset(34,34); closeBtn.Position = UDim2.new(1,-44,0.5,-17); closeBtn.BackgroundColor3 = P.panel2; closeBtn.Text = "✕"; closeBtn.TextColor3 = PINK; closeBtn.Font = Enum.Font.GothamBlack; closeBtn.TextSize = 18
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(1,0)

-- Контент (сюда кидаем превью и настройки)
local scroll = Instance.new("ScrollingFrame", main); scroll.Size = UDim2.new(1,-20,1,-130); scroll.Position = UDim2.fromOffset(10,70); scroll.BackgroundTransparency = 1; scroll.ScrollBarThickness = 3; scroll.ScrollBarImageColor3 = PINK; scroll.CanvasSize = UDim2.new(0,0,0,0); scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y

-- === 3D ПРЕВЬЮ ===
local previewFrame = Instance.new("Frame", scroll)
previewFrame.Size = UDim2.new(1,0,0,320)
previewFrame.Position = UDim2.fromOffset(0,0)
previewFrame.BackgroundColor3 = Color3.fromRGB(15,10,20)
previewFrame.BorderSizePixel = 0
previewFrame.ClipsDescendants = true
Instance.new("UICorner", previewFrame).CornerRadius = UDim.new(0,12)

local vp = createAvatarViewport(previewFrame)

-- Рамка ESP поверх аватара (для превью)
local espBox = Instance.new("Frame", previewFrame)
espBox.Size = UDim2.fromOffset(160, 260)
espBox.Position = UDim2.fromOffset(160, 30)
espBox.BackgroundTransparency = 1
espBox.ZIndex = 5
local espStroke = Instance.new("UIStroke", espBox); espStroke.Color = PINK; espStroke.Thickness = 1.5

-- === RIBBON (ИСПРАВЛЕНА) ===
local ribbon = Instance.new("TextButton", gui)
ribbon.Size = UDim2.fromOffset(360, 40)
ribbon.Position = UDim2.new(0.5, -180, 0, 10)
ribbon.BackgroundColor3 = P.bg
ribbon.BackgroundTransparency = 0.05
ribbon.Text = ""
ribbon.AutoButtonColor = false
ribbon.Visible = false
ribbon.Active = true
Instance.new("UICorner", ribbon).CornerRadius = UDim.new(1,0)
local rStroke = Instance.new("UIStroke", ribbon); rStroke.Color = PINK; rStroke.Thickness = 1.5; rStroke.Transparency = 0.2

local rTitle = Instance.new("TextLabel", ribbon); rTitle.Size = UDim2.new(0.5,0,1,0); rTitle.Position = UDim2.fromOffset(15,0); rTitle.BackgroundTransparency = 1; rTitle.Text = "✿ femstrike ✿"; rTitle.TextColor3 = PINK; rTitle.Font = Enum.Font.GothamBlack; rTitle.TextSize = 16; rTitle.TextXAlignment = Enum.TextXAlignment.Left
local rStats = Instance.new("TextLabel", ribbon); rStats.Size = UDim2.new(0.5,-15,1,0); rStats.Position = UDim2.new(0.5,0,0,0); rStats.BackgroundTransparency = 1; rStats.Text = "60 fps | 20 ms"; rStats.TextColor3 = P.dim; rStats.Font = Enum.Font.Code; rStats.TextSize = 14; rStats.TextXAlignment = Enum.TextXAlignment.Right

-- Логика ribbon: tap-to-open с защитой от drag
local rTouchStart, rDragging = nil, false
ribbon.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        rTouchStart = i.Position
        rDragging = false
    end
end)
ribbon.InputEnded:Connect(function(i)
    if (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1) and rTouchStart then
        local dist = (i.Position - rTouchStart).Magnitude
        if dist < 8 then -- тап, а не драг
            main.Visible = true
            ribbon.Visible = false
        end
        rTouchStart = nil
    end
end)
ribbon.InputChanged:Connect(function(i)
    if rTouchStart and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
        if (i.Position - rTouchStart).Magnitude > 8 then rDragging = true end
    end
end)

-- Кнопка "свернуть"
minBtn.MouseButton1Click:Connect(function()
    main.Visible = false
    ribbon.Visible = true
    ribbon.Position = UDim2.new(0.5, -180, 0, 10)
end)

-- Кнопка "закрыть"
closeBtn.MouseButton1Click:Connect(function()
    if getgenv().FEMSTRIKE_CLEANUP then getgenv().FEMSTRIKE_CLEANUP() end
end)

-- === УГОЛОК ДЛЯ РЕСАЙЗА (Corner Grip) ===
local resizeGrip = Instance.new("TextButton", main)
resizeGrip.Size = UDim2.fromOffset(24, 24)
resizeGrip.Position = UDim2.new(1, -24, 1, -24)
resizeGrip.BackgroundColor3 = PINK
resizeGrip.BackgroundTransparency = 0.4
resizeGrip.Text = "◢"
resizeGrip.TextColor3 = Color3.new(1,1,1)
resizeGrip.Font = Enum.Font.GothamBlack
resizeGrip.TextSize = 14
resizeGrip.ZIndex = 10
Instance.new("UICorner", resizeGrip).CornerRadius = UDim.new(0, 6)

local resizeStart, startSize, startScale = nil, nil, nil
resizeGrip.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        resizeStart = i.Position
        startSize = main.AbsoluteSize
        startScale = uiScale.Scale
    end
end)
UIS.InputChanged:Connect(function(i)
    if resizeStart and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = i.Position - resizeStart
        local newScale = math.clamp(startScale + delta.X / 500, 0.6, 1.6)
        uiScale.Scale = newScale
        C.HudScale = newScale
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        resizeStart = nil
    end
end)

-- === ЗАПУСК ===
safeCall(function()
    -- Твоя логика ESP, Aimbot и т.д. подключается сюда.
    -- В этом фрагменте я оставил только UI, чтобы было видно изменения.
end)

getgenv().FEMSTRIKE_CLEANUP = function()
    pcall(function() gui:Destroy() end)
end

print("[femstrike] loaded: 3D avatar, mobile resize, fixed ribbon.")
