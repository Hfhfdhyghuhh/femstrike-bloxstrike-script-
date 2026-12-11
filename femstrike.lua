
if getgenv().FEMSTRIKE_LOADED then pcall(function() getgenv().FEMSTRIKE_CLEANUP() end) task.wait(0.6) end
getgenv().FEMSTRIKE_LOADED = true

local Players, Workspace, Lighting = game:GetService("Players"), game:GetService("Workspace"), game:GetService("Lighting")
local RunService, UIS, VIM = game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("VirtualInputManager")
local Tween, HS, Camera = game:GetService("TweenService"), game:GetService("HttpService"), Workspace.CurrentCamera
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local PINK, LAV = Color3.fromRGB(255,140,200), Color3.fromRGB(200,150,255)

-- === INTRO (Защищенный) ===
task.spawn(function()
    local ok, err = pcall(function()
        local g = Instance.new("ScreenGui"); g.Name = "FSIntro"; g.IgnoreGuiInset = true; g.DisplayOrder = 9999
        pcall(function() g.Parent = game:GetService("CoreGui") end)
        if not g.Parent then g.Parent = LP:WaitForChild("PlayerGui") end
        local bg = Instance.new("Frame", g); bg.Size = UDim2.fromScale(1,1); bg.BackgroundColor3 = Color3.fromRGB(10,5,15); bg.BackgroundTransparency = 1; bg.BorderSizePixel = 0
        local t = Instance.new("TextLabel", bg); t.Size = UDim2.fromOffset(400,100); t.Position = UDim2.new(0.5,0,0.5,-50); t.AnchorPoint = Vector2.new(0.5,0.5); t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBlack; t.Text = "✿ femstrike ✿"; t.TextColor3 = PINK; t.TextSize = 56; t.TextTransparency = 1; t.TextStrokeTransparency = 1; t.TextStrokeColor3 = LAV
        local s = Instance.new("TextLabel", bg); s.Size = UDim2.fromOffset(400,30); s.Position = UDim2.new(0.5,0,0.5,20); s.AnchorPoint = Vector2.new(0.5,0.5); s.BackgroundTransparency = 1; s.Font = Enum.Font.Gotham; s.Text = "astolfo's blessing ♡"; s.TextColor3 = LAV; s.TextSize = 22; s.TextTransparency = 1
        local fi = TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        Tween:Create(bg, fi, {BackgroundTransparency = 0}):Play(); Tween:Create(t, fi, {TextTransparency = 0, TextStrokeTransparency = 0.5}):Play(); Tween:Create(s, fi, {TextTransparency = 0}):Play()
        task.wait(2)
        local fo = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        Tween:Create(bg, fo, {BackgroundTransparency = 1}):Play(); Tween:Create(t, fo, {TextTransparency = 1, TextStrokeTransparency = 1}):Play(); Tween:Create(s, fo, {TextTransparency = 1}):Play()
        task.wait(0.6); g:Destroy()
    end)
    if not ok then warn("Intro error: "..tostring(err)) end
end)

-- === ДАННЫЕ СКИНОВ ===
local FEMBOY_SKINS = {
    {name = "Deagle", icon = "rbxassetid://1256827905", skins = {{Name = "♡ Pastel Pink", TextureId = "rbxassetid://7385476997"},{Name = "♡ Cyber Neon", TextureId = "rbxassetid://7321974555"}}},
    {name = "AK", icon = "rbxassetid://1256827306", skins = {{Name = "♡ Bubblegum", TextureId = "rbxassetid://7385476997"},{Name = "♡ Toxic Femboy", TextureId = "rbxassetid://7321974555"}}},
    {name = "M4A1", icon = "rbxassetid://1256827746", skins = {{Name = "♡ Cotton Candy", TextureId = "rbxassetid://7385476997"},{Name = "♡ Sakura", TextureId = "rbxassetid://6917290191"}}},
    {name = "Revolver", icon = "rbxassetid://1256828582", skins = {{Name = "♡ Rose Gold", TextureId = "rbxassetid://7385476997"}}},
    {name = "AWP", icon = "rbxassetid://1256826783", skins = {{Name = "♡ Pink Dragon", TextureId = "rbxassetid://7385476997"}}},
    {name = "Knives", icon = "rbxassetid://1256829215", skins = {{Name = "♡ Chrome Pink", TextureId = "rbxassetid://7385476997"}}}
}

-- === КОНФИГ ===
local C = {
    Silent=false, SilentFOV=200, SilentPredict=0.14,
    Aimbot=false, AimFOV=150, AimSmooth=0.20, AimPart="Head",
    Trigger=false, TriggerDelay=0.05,
    NoRecoil=true, NoSpread=true, FastReload=true,
    HitboxExpand=false, HitboxSize=5, Fullbright=false, AntiAFK=true, ThirdPerson=false,
    FOVCircle=true,
    ESP=false, ESPBox=true, ESPBoxColor=PINK, ESPBoxThickness=1.5, ESPName=true, ESPDistance=true, ESPHealth=true, ESPSkeleton=true,
    HandColorEnabled=false, HandColor=PINK, WeaponColorEnabled=false, WeaponColor=LAV,
    HudScale=1,
}
local Binds = { Silent=Enum.KeyCode.Q, Aimbot=nil, ESP=Enum.KeyCode.E }

-- === ЯДРО ===
local fovCircle, lastTrigger, origNamecall, origIndex
local espCache = {}
local hasDrawing = pcall(function() return Drawing.new("Text") end)
local handApplied, weaponApplied = false, false
local origHandColors, origWeaponColors = {}, {}
local activeConnections = {}

local function center2d() return Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2) end
local function isEnemy(pl)
    if pl==LP or not pl.Character then return false end
    if C.ESPTeamCheck and pl.Team and pl.Team==LP.Team then return false end
    local hum = pl.Character:FindFirstChildOfClass("Humanoid")
    return hum and hum.Health>0
end
local function getTarget(partName, fov)
    local c, cd = nil, math.huge; local ce = center2d()
    for _, pl in ipairs(Players:GetPlayers()) do
        if isEnemy(pl) then
            local part = pl.Character:FindFirstChild(partName)
            if part then
                local sp, on = Camera:WorldToViewportPoint(part.Position)
                if on and sp.Z > 0 then
                    local d = (Vector2.new(sp.X, sp.Y)-ce).Magnitude
                    if d<fov and d<cd then cd=d; c={pl=pl, part=part} end
                end
            end
        end
    end
    return c
end
local function predictPos(tgt, t) local v = tgt.part.AssemblyLinearVelocity or Vector3.new(0,0,0); return tgt.part.Position + v*t end

-- Хук сайлента
local function installSilentHook()
    if getgenv().fs_silent then return end
    pcall(function()
        local mt = getrawmetatable(game); origNamecall, origIndex = mt.__namecall, mt.__index; setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local m = getnamecallmethod()
            if C.Silent and (m=="FireServer" or m=="Raycast") then
                local tgt = getTarget("Head", C.SilentFOV)
                if tgt then
                    local dir = (predictPos(tgt, C.SilentPredict)-Camera.CFrame.Position).Unit*5000
                    local args = {...}
                    for i, v in pairs(args) do if typeof(v)=="Vector3" and i==2 then args[i]=dir end end
                    return origNamecall(self, unpack(args))
                end
            end
            return origNamecall(self, ...)
        end)
        setreadonly(mt, true); getgenv().fs_silent = true
    end)
end
local function uninstallSilentHook()
    if not getgenv().fs_silent then return end
    pcall(function() local mt = getrawmetatable(game); setreadonly(mt, false); if origNamecall then mt.__namecall = origNamecall end; setreadonly(mt, true); getgenv().fs_silent = false end)
end

-- Очистка ESP при выходе игрока
table.insert(activeConnections, Players.PlayerRemoving:Connect(function(pl)
    if espCache[pl] then
        for _, d in pairs(espCache[pl]) do if typeof(d)=="userdata" then pcall(function() d:Remove() end) end end
        espCache[pl] = nil
    end
end))

local function updateEsp()
    for _, pl in ipairs(Players:GetPlayers()) do
        if C.ESP and isEnemy(pl) and pl.Character then
            if not espCache[pl] then
                local t = {}
                t.box=Drawing.new("Square"); t.name=Drawing.new("Text"); t.dist=Drawing.new("Text"); t.hpBg=Drawing.new("Line"); t.hpFg=Drawing.new("Line"); t.skel={} for i=1,6 do t.skel[i]=Drawing.new("Line") end
                espCache[pl] = t
            end
            local data = espCache[pl]
            local hum = pl.Character:FindFirstChildOfClass("Humanoid"); local head = pl.Character:FindFirstChild("Head"); local hrp = pl.Character:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and head and hrp then
                local hSP, on1 = Camera:WorldToViewportPoint(head.Position+Vector3.new(0,1,0))
                local fSP, on2 = Camera:WorldToViewportPoint(hrp.Position-Vector3.new(0,2.5,0))
                if on1 and on2 and hSP.Z > 0 and fSP.Z > 0 then
                    local h=math.abs(fSP.Y-hSP.Y); local w=h*0.55
                    data.box.Visible=C.ESPBox
                    if C.ESPBox then data.box.Thickness=C.ESPBoxThickness; data.box.Color=C.ESPBoxColor; data.box.Size=Vector2.new(w,h); data.box.Position=Vector2.new(hSP.X-w/2, hSP.Y) end
                    data.name.Visible=C.ESPName
                    if C.ESPName then data.name.Color=Color3.new(1,1,1); data.name.Size=14; data.name.Center=true; data.name.Outline=true; data.name.Text=pl.Name; data.name.Position=Vector2.new(hSP.X, hSP.Y-30) end
                    local distM = math.floor((Camera.CFrame.Position-hrp.Position).Magnitude)
                    data.dist.Visible = C.ESPDistance
                    if data.dist.Visible then data.dist.Color=PINK; data.dist.Size=11; data.dist.Center=true; data.dist.Outline=true; data.dist.Text=tostring(distM).."m"; data.dist.Position=Vector2.new(hSP.X, hSP.Y-16) end
                    if C.ESPHealth then
                        local hp = hum.Health/hum.MaxHealth; local hbX = hSP.X-w/2-7
                        data.hpBg.Visible=true; data.hpFg.Visible=true; data.hpBg.Thickness=3; data.hpBg.Color=Color3.new(0,0,0); data.hpBg.From=Vector2.new(hbX, hSP.Y+h); data.hpBg.To=Vector2.new(hbX, hSP.Y)
                        data.hpFg.Thickness=3; data.hpFg.Color=PINK; data.hpFg.From=Vector2.new(hbX, hSP.Y+h); data.hpFg.To=Vector2.new(hbX, hSP.Y+h*(1-hp))
                    else data.hpBg.Visible=false; data.hpFg.Visible=false end
                    if C.ESPSkeleton then
                        local function gS(p) if not p then return nil end local s, o = Camera:WorldToViewportPoint(p.Position) return (o and s.Z > 0) and Vector2.new(s.X, s.Y) or nil end
                        local hS=gS(head); local uT=gS(pl.Character:FindFirstChild("UpperTorso") or pl.Character:FindFirstChild("Torso")); local lT=gS(pl.Character:FindFirstChild("LowerTorso") or pl.Character:FindFirstChild("Torso")); local lA=gS(pl.Character:FindFirstChild("LeftUpperArm") or pl.Character:FindFirstChild("Left Arm")); local rA=gS(pl.Character:FindFirstChild("RightUpperArm") or pl.Character:FindFirstChild("Right Arm")); local lL=gS(pl.Character:FindFirstChild("LeftUpperLeg") or pl.Character:FindFirstChild("Left Leg")); local rL=gS(pl.Character:FindFirstChild("RightUpperLeg") or pl.Character:FindFirstChild("Right Leg"))
                        local lines = {{hS,uT},{uT,lT},{uT,lA},{uT,rA},{lT,lL},{lT,rL}}
                        for i, ln in ipairs(data.skel) do if lines[i] and lines[i][1] and lines[i][2] then ln.From=lines[i][1]; ln.To=lines[i][2]; ln.Color=LAV; ln.Thickness=1.2; ln.Visible=true else ln.Visible=false end end
                    else for i=1,6 do data.skel[i].Visible=false end end
                else
                    data.box.Visible=false; data.name.Visible=false; data.dist.Visible=false; data.hpBg.Visible=false; data.hpFg.Visible=false; for i=1,6 do data.skel[i].Visible=false end
                end
            end
        elseif espCache[pl] then
            for _, d in pairs(espCache[pl]) do if typeof(d)=="userdata" then pcall(function() d:Remove() end) end end
            espCache[pl] = nil
        end
    end
end

-- === UI (Auto-scale for phone) ===
local gui = Instance.new("ScreenGui"); gui.Name="femstrike_UI"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=true; gui.DisplayOrder=999; gui.Parent = LP:WaitForChild("PlayerGui")

local P = {
    bg = Color3.fromRGB(15, 12, 18),
    panel = Color3.fromRGB(25, 20, 28),
    item = Color3.fromRGB(35, 28, 40),
    accent = PINK,
    text = Color3.fromRGB(255, 255, 255),
    dim = Color3.fromRGB(180, 160, 170)
}

local main = Instance.new("Frame", gui)
main.Size = UDim2.fromOffset(480, 580)
main.Position = UDim2.fromOffset(50, 50)
main.BackgroundColor3 = P.bg
main.BorderSizePixel = 0
main.ClipsDescendants = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local stroke = Instance.new("UIStroke", main); stroke.Color = PINK; stroke.Thickness = 1.5; stroke.Transparency = 0.4

-- Автоматический скейл под мобилки, чтобы меню не улетало за экран
local uiScale = Instance.new("UIScale", main)
local vps = Camera.ViewportSize
local autoScale = 1
if vps.Y < 600 then autoScale = 0.75 elseif vps.Y < 800 then autoScale = 0.85 end
uiScale.Scale = autoScale * C.HudScale

-- Header
local header = Instance.new("Frame", main); header.Size = UDim2.new(1,0,0,50); header.BackgroundColor3 = P.bg; header.BorderSizePixel = 0
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)
local title = Instance.new("TextLabel", header); title.Size = UDim2.new(1,-100,1,0); title.Position = UDim2.fromOffset(20,0); title.BackgroundTransparency = 1; title.Text = "FEMSTRIKE"; title.TextColor3 = PINK; title.Font = Enum.Font.GothamBlack; title.TextSize = 20; title.TextXAlignment = Enum.TextXAlignment.Left
local minBtn = Instance.new("TextButton", header); minBtn.Size = UDim2.fromOffset(30,30); minBtn.Position = UDim2.new(1,-70,0.5,-15); minBtn.BackgroundColor3 = P.item; minBtn.Text = "-"; minBtn.TextColor3 = PINK; minBtn.Font = Enum.Font.GothamBlack; minBtn.TextSize = 20; Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)
local closeBtn = Instance.new("TextButton", header); closeBtn.Size = UDim2.fromOffset(30,30); closeBtn.Position = UDim2.new(1,-35,0.5,-15); closeBtn.BackgroundColor3 = P.item; closeBtn.Text = "X"; closeBtn.TextColor3 = PINK; closeBtn.Font = Enum.Font.GothamBlack; closeBtn.TextSize = 14; Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

-- Resize Grip
local grip = Instance.new("TextButton", main); grip.Size = UDim2.fromOffset(24,24); grip.Position = UDim2.new(1,-24,1,-24); grip.BackgroundColor3 = PINK; grip.Text = ""; grip.ZIndex = 10; Instance.new("UICorner", grip).CornerRadius = UDim.new(0, 12)
local gripStart, startScale = nil, nil
grip.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then gripStart = Vector2.new(i.Position.X, i.Position.Y); startScale = uiScale.Scale end end)
UIS.InputChanged:Connect(function(i) if gripStart and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then local delta = (Vector2.new(i.Position.X, i.Position.Y) - gripStart).Magnitude; uiScale.Scale = math.clamp(startScale + delta/500, 0.5, 1.5); C.HudScale = uiScale.Scale end end)
UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then gripStart = nil end end)

-- Tabs
local tabBar = Instance.new("Frame", main); tabBar.Size = UDim2.new(1,-20,0,36); tabBar.Position = UDim2.fromOffset(10,55); tabBar.BackgroundColor3 = P.panel; tabBar.BorderSizePixel = 0; Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 8)
local scroll = Instance.new("ScrollingFrame", main); scroll.Size = UDim2.new(1,-20,1,-105); scroll.Position = UDim2.fromOffset(10,95); scroll.BackgroundTransparency = 1; scroll.ScrollBarThickness = 2; scroll.ScrollBarImageColor3 = PINK; scroll.CanvasSize = UDim2.new(0,0,0,0); scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y

local function clearUI()
    for _, child in ipairs(scroll:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
end

-- Element Creators
local function makeToggle(text, y, get, set)
    local f = Instance.new("Frame", scroll); f.Size = UDim2.new(1,0,0,40); f.Position = UDim2.fromOffset(0,y); f.BackgroundColor3 = P.item; Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
    local l = Instance.new("TextLabel", f); l.Size = UDim2.new(1,-60,1,0); l.Position = UDim2.fromOffset(12,0); l.BackgroundTransparency = 1; l.Text = text; l.TextColor3 = P.text; l.Font = Enum.Font.Gotham; l.TextSize = 14; l.TextXAlignment = Enum.TextXAlignment.Left
    local b = Instance.new("TextButton", f); b.Size = UDim2.fromOffset(40,20); b.Position = UDim2.new(1,-52,0.5,-10); b.BackgroundColor3 = get() and PINK or P.panel; b.Text = ""; Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
    local d = Instance.new("Frame", b); d.Size = UDim2.fromOffset(16,16); d.Position = get() and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8); d.BackgroundColor3 = Color3.new(1,1,1); Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
    b.MouseButton1Click:Connect(function() local ns = not get(); set(ns); b.BackgroundColor3 = ns and PINK or P.panel; d.Position = ns and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8) end)
end

local function makeSlider(text, y, min, max, get, set)
    local f = Instance.new("Frame", scroll); f.Size = UDim2.new(1,0,0,50); f.Position = UDim2.fromOffset(0,y); f.BackgroundColor3 = P.item; Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
    local l = Instance.new("TextLabel", f); l.Size = UDim2.new(1,-20,0,20); l.Position = UDim2.fromOffset(12,5); l.BackgroundTransparency = 1; l.Text = text..": "..math.floor(get()); l.TextColor3 = P.text; l.Font = Enum.Font.Gotham; l.TextSize = 13; l.TextXAlignment = Enum.TextXAlignment.Left
    local t = Instance.new("Frame", f); t.Size = UDim2.new(1,-24,0,4); t.Position = UDim2.fromOffset(12,30); t.BackgroundColor3 = P.panel; Instance.new("UICorner", t).CornerRadius = UDim.new(1, 0)
    local fill = Instance.new("Frame", t); local pct = (get()-min)/(max-min); fill.Size = UDim2.new(pct,0,1,0); fill.BackgroundColor3 = PINK; Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
    local hb = Instance.new("TextButton", f); hb.Size = UDim2.new(1,0,0,30); hb.Position = UDim2.fromOffset(0,20); hb.BackgroundTransparency = 1; hb.Text = ""
    local drag = false
    local function upd(i) local rx = math.clamp((i.Position.X - t.AbsolutePosition.X)/t.AbsoluteSize.X, 0, 1); fill.Size = UDim2.new(rx,0,1,0); local v = math.floor(min + rx*(max-min)); set(v); l.Text = text..": "..v end
    hb.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true; upd(i) end end)
    UIS.InputChanged:Connect(function(i) if drag and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then upd(i) end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end end)
end

-- Скины с иконками
local function buildSkinsTab()
    local container = Instance.new("ScrollingFrame", scroll); container.Size = UDim2.new(1,0,1,0); container.BackgroundTransparency = 1; container.ScrollBarThickness = 0; container.CanvasSize = UDim2.new(0,0,0,0); container.AutomaticCanvasSize = Enum.AutomaticSize.Y
    
    local listLayout = Instance.new("UIListLayout", container); listLayout.Padding = UDim.new(0, 5)
    
    for _, weapon in ipairs(FEMBOY_SKINS) do
        local wFrame = Instance.new("Frame", container); wFrame.Size = UDim2.new(1,0,0,60); wFrame.BackgroundColor3 = P.item; wFrame.AutomaticSize = Enum.AutomaticSize.Y; Instance.new("UICorner", wFrame).CornerRadius = UDim.new(0, 8)
        local wLayout = Instance.new("UIListLayout", wFrame); wLayout.Padding = UDim.new(0, 2)
        
        local headerFrame = Instance.new("Frame", wFrame); headerFrame.Size = UDim2.new(1,0,0,60); headerFrame.BackgroundTransparency = 1
        
        local icon = Instance.new("ImageLabel", headerFrame); icon.Size = UDim2.fromOffset(40,40); icon.Position = UDim2.fromOffset(10,10); icon.BackgroundTransparency = 1; icon.Image = weapon.icon
        local wName = Instance.new("TextLabel", headerFrame); wName.Size = UDim2.new(1,-60,1,0); wName.Position = UDim2.fromOffset(60,0); wName.BackgroundTransparency = 1; wName.Text = weapon.name; wName.TextColor3 = P.text; wName.Font = Enum.Font.GothamBold; wName.TextSize = 16; wName.TextXAlignment = Enum.TextXAlignment.Left
        
        local sList = Instance.new("Frame", wFrame); sList.Size = UDim2.new(1,0,0,0); sList.BackgroundTransparency = 1; sList.AutomaticSize = Enum.AutomaticSize.Y; sList.Visible = false
        local sLayout = Instance.new("UIListLayout", sList); sLayout.Padding = UDim.new(0, 2)
        
        for _, skin in ipairs(weapon.skins) do
            local sBtn = Instance.new("TextButton", sList); sBtn.Size = UDim2.new(1,-20,0,32); sBtn.BackgroundColor3 = P.panel; sBtn.Text = "  "..skin.Name; sBtn.TextColor3 = PINK; sBtn.Font = Enum.Font.Gotham; sBtn.TextSize = 13; sBtn.TextXAlignment = Enum.TextXAlignment.Left; Instance.new("UICorner", sBtn).CornerRadius = UDim.new(0, 6)
            sBtn.MouseButton1Click:Connect(function() 
                local func = nil
                if getgc then for _, obj in next, getgc(true) do if type(obj)=="function" then local ok, info = pcall(debug.getinfo, obj); if ok and info and info.name=="ApplySkinTextures" then func=obj; break end end end end
                if func then
                    local cam = Workspace.CurrentCamera
                    local tool = LP.Character and LP.Character:FindFirstChildOfClass("Tool") or cam:FindFirstChildOfClass("Model")
                    if tool then local tex = Instance.new("Texture"); tex.Texture = skin.TextureId; pcall(func, tool, tex); sBtn.BackgroundColor3 = PINK; sBtn.TextColor3 = Color3.new(1,1,1); task.delay(0.5, function() sBtn.BackgroundColor3 = P.panel; sBtn.TextColor3 = PINK end) end
                end
            end)
        end
        
        local toggleList = Instance.new("TextButton", headerFrame); toggleList.Size = UDim2.fromOffset(30,30); toggleList.Position = UDim2.new(1,-40,0.5,-15); toggleList.BackgroundColor3 = P.panel; toggleList.Text = "+"; toggleList.TextColor3 = PINK; toggleList.Font = Enum.Font.GothamBlack; toggleList.TextSize = 18; Instance.new("UICorner", toggleList).CornerRadius = UDim.new(0, 6)
        toggleList.MouseButton1Click:Connect(function()
            sList.Visible = not sList.Visible
            toggleList.Text = sList.Visible and "-" or "+"
        end)
    end
end

-- Tabs logic
local activeTab = "Visuals"
local tabs = {"Visuals", "Aim", "Skins", "Misc"}
local tabBtns = {}

local function refreshTab()
    for n, b in pairs(tabBtns) do b.BackgroundColor3 = (n==activeTab) and PINK or P.panel; b.TextColor3 = (n==activeTab) and Color3.new(1,1,1) or P.dim end
    clearUI()
    if activeTab=="Visuals" then
        makeToggle("ESP Box", 0, function() return C.ESP end, function(v) C.ESP=v end)
        makeToggle("Skeleton", 45, function() return C.ESPSkeleton end, function(v) C.ESPSkeleton=v end)
        makeToggle("Health Bar", 90, function() return C.ESPHealth end, function(v) C.ESPHealth=v end)
        makeToggle("FOV Circle", 135, function() return C.FOVCircle end, function(v) C.FOVCircle=v end)
        makeToggle("Fullbright", 180, function() return C.Fullbright end, function(v) C.Fullbright=v end)
    elseif activeTab=="Aim" then
        makeToggle("Silent Aim", 0, function() return C.Silent end, function(v) C.Silent=v; if v then installSilentHook() else uninstallSilentHook() end end)
        makeToggle("Aimbot", 45, function() return C.Aimbot end, function(v) C.Aimbot=v end)
        makeSlider("FOV", 90, 20, 400, function() return C.AimFOV end, function(v) C.AimFOV=v end)
        makeSlider("Smooth", 145, 0.05, 1, function() return C.AimSmooth end, function(v) C.AimSmooth=v end)
    elseif activeTab=="Skins" then
        buildSkinsTab()
    elseif activeTab=="Misc" then
        makeToggle("Hitbox Expander", 0, function() return C.HitboxExpand end, function(v) C.HitboxExpand=v end)
        makeSlider("Hitbox Size", 45, 2, 15, function() return C.HitboxSize end, function(v) C.HitboxSize=v end)
        makeToggle("No Recoil", 100, function() return C.NoRecoil end, function(v) C.NoRecoil=v end)
        makeToggle("No Spread", 145, function() return C.NoSpread end, function(v) C.NoSpread=v end)
    end
end

for i, name in ipairs(tabs) do
    local b = Instance.new("TextButton", tabBar); b.Size = UDim2.new(1/4,-4,1,-8); b.Position = UDim2.new((i-1)/4,2,0,4); b.BackgroundColor3 = P.panel; b.Text = name; b.TextColor3 = P.dim; b.Font = Enum.Font.GothamBold; b.TextSize = 13; b.AutoButtonColor = false; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    tabBtns[name] = b; b.MouseButton1Click:Connect(function() activeTab = name; refreshTab() end)
end
refreshTab()

-- Ribbon (Minimized)
local ribbon = Instance.new("TextButton", gui); ribbon.Size = UDim2.fromOffset(300, 36); ribbon.Position = UDim2.new(0.5, -150, 0, 20); ribbon.BackgroundColor3 = P.bg; ribbon.Text = ""; ribbon.Visible = false; ribbon.Active = true; Instance.new("UICorner", ribbon).CornerRadius = UDim.new(1, 0)
local rStroke = Instance.new("UIStroke", ribbon); rStroke.Color = PINK; rStroke.Thickness = 1.5; rStroke.Transparency = 0.2
local rTitle = Instance.new("TextLabel", ribbon); rTitle.Size = UDim2.new(0.5,0,1,0); rTitle.Position = UDim2.fromOffset(15,0); rTitle.BackgroundTransparency = 1; rTitle.Text = "✿ FEMSTRIKE ✿"; rTitle.TextColor3 = PINK; rTitle.Font = Enum.Font.GothamBlack; rTitle.TextSize = 15; rTitle.TextXAlignment = Enum.TextXAlignment.Left
local rStats = Instance.new("TextLabel", ribbon); rStats.Size = UDim2.new(0.5,-15,1,0); rStats.Position = UDim2.new(0.5,0,0,0); rStats.BackgroundTransparency = 1; rStats.Text = "60 FPS | 20 MS"; rStats.TextColor3 = P.dim; rStats.Font = Enum.Font.Code; rStats.TextSize = 13; rStats.TextXAlignment = Enum.TextXAlignment.Right

local rStart = nil
ribbon.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then rStart = Vector2.new(i.Position.X, i.Position.Y) end end)
ribbon.InputEnded:Connect(function(i) if rStart and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1) then if (Vector2.new(i.Position.X, i.Position.Y) - rStart).Magnitude < 10 then main.Visible = true; ribbon.Visible = false end; rStart = nil end end)

minBtn.MouseButton1Click:Connect(function() main.Visible = false; ribbon.Visible = true end)
closeBtn.MouseButton1Click:Connect(function() if getgenv().FEMSTRIKE_CLEANUP then getgenv().FEMSTRIKE_CLEANUP() end end)

-- Dragging
local dStart, sPos, dState = nil, nil, false
header.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dState = true; dStart = i.Position; sPos = main.Position end end)
UIS.InputChanged:Connect(function(i) if dState and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then local delta = i.Position - dStart; main.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset+delta.X, sPos.Y.Scale, sPos.Y.Offset+delta.Y) end end)
UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dState = false end end)

-- Cleanup
getgenv().FEMSTRIKE_CLEANUP = function()
    if getgenv().fs_silent then uninstallSilentHook() end
    for pl in pairs(espCache) do for _, d in pairs(espCache[pl]) do if typeof(d)=="userdata" then pcall(function() d:Remove() end) end end end
    if fovCircle then pcall(function() fovCircle:Remove() end) end
    for _, c in ipairs(activeConnections) do pcall(function() c:Disconnect() end) end
    pcall(function() gui:Destroy() end)
end

-- Main Loop
local fpsCount, fpsTime = 0, tick()
table.insert(activeConnections, RunService.RenderStepped:Connect(function()
    if not gui.Parent then return end
    
    -- FPS
    fpsCount = fpsCount + 1
    if tick() - fpsTime >= 1 then rStats.Text = math.floor(fpsCount).." FPS | "..math.floor(LP:GetNetworkPing()*1000).." MS"; fpsCount = 0; fpsTime = tick() end
    
    -- ESP
    if C.ESP then updateEsp() end
    
    -- Aim
    if C.Aimbot and (UIS.TouchEnabled or UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)) then
        local t = getTarget("Head", C.AimFOV)
        if t then Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, predictPos(t, 0.1)), C.AimSmooth) end
    end
    
    -- FOV
    if C.FOVCircle then
        if not fovCircle then fovCircle = Drawing.new("Circle"); fovCircle.Thickness = 1.5; fovCircle.NumSides = 60; fovCircle.Transparency = 0.6 end
        fovCircle.Position = center2d(); fovCircle.Radius = C.AimFOV; fovCircle.Color = PINK; fovCircle.Visible = true
    elseif fovCircle then fovCircle.Visible = false end
end))

-- No Recoil / No Spread logic
table.insert(activeConnections, RunService.Heartbeat:Connect(function()
    if C.NoRecoil or C.NoSpread or C.FastReload then
        local ch = LP.Character
        if ch then local w = ch:FindFirstChildOfClass("Tool")
            if w and w:FindFirstChild("Stats") then
                local s = w.Stats
                if s:FindFirstChild("Recoil") and C.NoRecoil then s.Recoil.Value=0 end
                if s:FindFirstChild("Spread") and C.NoSpread then s.Spread.Value=0 end
                if s:FindFirstChild("ReloadTime") and C.FastReload then s.ReloadTime.Value=0.1 end
            end
        end
    end
end))
