
if getgenv().FEMSTRIKE_LOADED then pcall(function() getgenv().FEMSTRIKE_CLEANUP() end) task.wait(0.5) end
getgenv().FEMSTRIKE_LOADED = true

local Players, Workspace, Lighting = game:GetService("Players"), game:GetService("Workspace"), game:GetService("Lighting")
local RunService, UIS, VIM = game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("VirtualInputManager")
local Tween, Camera, SoundService = game:GetService("TweenService"), Workspace.CurrentCamera, game:GetService("SoundService")
local RS, HS = game:GetService("ReplicatedStorage"), game:GetService("HttpService")
local LP = Players.LocalPlayer

-- Тема (Фембойская, уникальная)
local THEME = {
    bg = Color3.fromRGB(15, 12, 18),
    panel = Color3.fromRGB(22, 18, 26),
    item = Color3.fromRGB(32, 25, 38),
    accent = Color3.fromRGB(255, 120, 180), -- Розовый
    accent2 = Color3.fromRGB(190, 130, 255), -- Лавандовый
    text = Color3.fromRGB(255, 255, 255),
    dim = Color3.fromRGB(150, 140, 160)
}

-- Конфигурация
local C = {
    -- Visuals
    ESP = false, Box = true, Name = true, Weapon = true, Health = true, Skeleton = true, Tracer = false, Chams = false,
    -- Legit
    Silent = false, SilentFOV = 150, SilentHitbox = "Head",
    Smooth = 0.2, AimFOV = 120, Trigger = false, TriggerDelay = 0.05,
    -- Rage
    NoRecoil = true, NoSpread = true, RapidFire = false,
    -- Misc
    Bhop = false, AutoStrafe = false, AntiAFK = true,
    HitSound = "None", HitSoundID = ""
}

-- === ЗАГРУЗОЧНЫЙ ЭКРАН ===
task.spawn(function()
    pcall(function()
        local gui = Instance.new("ScreenGui", LP:WaitForChild("PlayerGui"))
        gui.Name = "FS_Intro"; gui.IgnoreGuiInset = true; gui.DisplayOrder = 10000
        local bg = Instance.new("Frame", gui); bg.Size = UDim2.fromScale(1,1); bg.BackgroundColor3 = THEME.bg
        local text = Instance.new("TextLabel", bg); text.Size = UDim2.fromOffset(300,50); text.Position = UDim2.new(0.5,0,0.45,0); text.AnchorPoint = Vector2.new(0.5,0.5); text.BackgroundTransparency = 1; text.Text = "✿ femstrike ✿"; text.TextColor3 = THEME.accent; text.Font = Enum.Font.GothamBold; text.TextSize = 28
        local barBg = Instance.new("Frame", bg); barBg.Size = UDim2.fromOffset(300, 4); barBg.Position = UDim2.new(0.5,0,0.55,0); barBg.AnchorPoint = Vector2.new(0.5,0.5); barBg.BackgroundColor3 = THEME.panel; barBg.BorderSizePixel = 0
        local barFill = Instance.new("Frame", barBg); barFill.Size = UDim2.fromScale(0,1); barFill.BackgroundColor3 = THEME.accent; barFill.BorderSizePixel = 0
        Instance.new("UICorner", barBg).CornerRadius = UDim.new(1,0); Instance.new("UICorner", barFill).CornerRadius = UDim.new(1,0)
        Tween:Create(barFill, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.fromScale(1,1)}):Play()
        task.wait(1.6)
        Tween:Create(bg, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
        Tween:Create(text, TweenInfo.new(0.4), {TextTransparency = 1}):Play()
        Tween:Create(barBg, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
        Tween:Create(barFill, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
        task.wait(0.5); gui:Destroy()
    end)
end)

-- === ЗВУКИ ХИТСАУНДОВ ===
local hitSounds = {
    ["None"] = "",
    ["CS:GO Bell"] = "rbxassetid://7144936043",
    ["Minecraft Hit"] = "rbxassetid://5873243603",
    ["Anime Ping"] = "rbxassetid://131961136",
    ["Skeet"] = "rbxassetid://3471083895"
}
local hitSoundObj = Instance.new("Sound", SoundService); hitSoundObj.Volume = 0.5
local function playHitSound() if C.HitSound ~= "None" then hitSoundObj.SoundId = hitSounds[C.HitSound]; hitSoundObj:Play() end end

-- === ПЛАШКА С ИНФОЙ (Dynamic Island) ===
local infoGui = Instance.new("ScreenGui", LP:WaitForChild("PlayerGui")); infoGui.Name = "FS_Info"; infoGui.ResetOnSpawn = false; infoGui.IgnoreGuiInset = true
local island = Instance.new("Frame", infoGui); island.Size = UDim2.fromOffset(260, 36); island.Position = UDim2.new(1, -280, 0, 15); island.BackgroundColor3 = THEME.bg; island.BorderSizePixel = 0; Instance.new("UICorner", island).CornerRadius = UDim.new(1, 0)
local islStroke = Instance.new("UIStroke", island); islStroke.Color = THEME.panel; islStroke.Thickness = 2
local avatar = Instance.new("ImageLabel", island); avatar.Size = UDim2.fromOffset(28,28); avatar.Position = UDim2.fromOffset(4,4); avatar.BackgroundColor3 = THEME.panel; avatar.Image = "rbxthumb://type=AvatarHeadShot&id="..LP.UserId.."&w=150&h=150"; Instance.new("UICorner", avatar).CornerRadius = UDim.new(1,0)
local pTxt = Instance.new("TextLabel", island); pTxt.Size = UDim2.fromOffset(50,20); pTxt.Position = UDim2.fromOffset(40,8); pTxt.BackgroundTransparency = 1; pTxt.Text = "0 ms"; pTxt.TextColor3 = THEME.text; pTxt.Font = Enum.Font.GothamBold; pTxt.TextSize = 12
local fTxt = Instance.new("TextLabel", island); fTxt.Size = UDim2.fromOffset(50,20); fTxt.Position = UDim2.fromOffset(100,8); fTxt.BackgroundTransparency = 1; fTxt.Text = "0 fps"; fTxt.TextColor3 = THEME.text; fTxt.Font = Enum.Font.GothamBold; fTxt.TextSize = 12
local plTxt = Instance.new("TextLabel", island); plTxt.Size = UDim2.fromOffset(70,20); plTxt.Position = UDim2.fromOffset(160,8); plTxt.BackgroundTransparency = 1; plTxt.Text = "0 players"; plTxt.TextColor3 = THEME.text; plTxt.Font = Enum.Font.GothamBold; plTxt.TextSize = 12; plTxt.TextXAlignment = Enum.TextXAlignment.Right

-- === ЛОГИКА ESP ===
local espCache = {}
local function updateESP()
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") then
            local hum = pl.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and (not pl.Team or pl.Team ~= LP.Team) then
                if not espCache[pl] then
                    local t = {}
                    t.box=Drawing.new("Square"); t.name=Drawing.new("Text"); t.wpn=Drawing.new("Text"); t.hpBg=Drawing.new("Line"); t.hpFg=Drawing.new("Line"); t.trc=Drawing.new("Line"); t.skel={} 
                    for i=1,6 do t.skel[i]=Drawing.new("Line") end
                    espCache[pl] = t
                end
                local d = espCache[pl]
                local hrp = pl.Character.HumanoidRootPart; local head = pl.Character:FindFirstChild("Head")
                if head then
                    local hP, on = Camera:WorldToViewportPoint(head.Position + Vector3.new(0,0.5,0))
                    local fP = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0,2.5,0))
                    if on and hP.Z > 0 then
                        local h = math.abs(fP.Y - hP.Y); local w = h * 0.55
                        
                        d.box.Visible = C.ESP and C.Box
                        if d.box.Visible then d.box.Size = Vector2.new(w,h); d.box.Position = Vector2.new(hP.X-w/2, hP.Y); d.box.Color = THEME.accent; d.box.Thickness = 1.5 end
                        
                        d.name.Visible = C.ESP and C.Name
                        if d.name.Visible then d.name.Text = pl.Name; d.name.Color = THEME.text; d.name.Size = 14; d.name.Position = Vector2.new(hP.X, hP.Y-18); d.name.Center = true; d.name.Outline = true end
                        
                        local wpn = pl.Character:FindFirstChildOfClass("Tool")
                        d.wpn.Visible = C.ESP and C.Weapon
                        if d.wpn.Visible then d.wpn.Text = wpn and wpn.Name or "None"; d.wpn.Color = THEME.accent2; d.wpn.Size = 12; d.wpn.Position = Vector2.new(hP.X, fP.Y+2); d.wpn.Center = true; d.wpn.Outline = true end

                        if C.Health then
                            d.hpBg.Visible = true; d.hpFg.Visible = true
                            local hpPct = hum.Health / hum.MaxHealth
                            local hX = hP.X - w/2 - 5
                            d.hpBg.From = Vector2.new(hX, hP.Y); d.hpBg.To = Vector2.new(hX, fP.Y); d.hpBg.Color = Color3.new(0,0,0); d.hpBg.Thickness = 3
                            d.hpFg.From = Vector2.new(hX, fP.Y); d.hpFg.To = Vector2.new(hX, fP.Y - (fP.Y-hP.Y)*hpPct); d.hpFg.Color = THEME.accent; d.hpFg.Thickness = 3
                        else d.hpBg.Visible = false; d.hpFg.Visible = false end
                        
                        if C.Skeleton then
                            local function gS(p) if not p then return nil end local s, o = Camera:WorldToViewportPoint(p.Position) return (o and s.Z > 0) and Vector2.new(s.X, s.Y) or nil end
                            local hS=gS(head); local uT=gS(pl.Character:FindFirstChild("UpperTorso") or pl.Character:FindFirstChild("Torso")); local lT=gS(pl.Character:FindFirstChild("LowerTorso") or pl.Character:FindFirstChild("Torso")); local lA=gS(pl.Character:FindFirstChild("LeftUpperArm") or pl.Character:FindFirstChild("Left Arm")); local rA=gS(pl.Character:FindFirstChild("RightUpperArm") or pl.Character:FindFirstChild("Right Arm")); local lL=gS(pl.Character:FindFirstChild("LeftUpperLeg") or pl.Character:FindFirstChild("Left Leg")); local rL=gS(pl.Character:FindFirstChild("RightUpperLeg") or pl.Character:FindFirstChild("Right Leg"))
                            local lines = {{hS,uT},{uT,lT},{uT,lA},{uT,rA},{lT,lL},{lT,rL}}
                            for i, ln in ipairs(d.skel) do if lines[i] and lines[i][1] and lines[i][2] then ln.From=lines[i][1]; ln.To=lines[i][2]; ln.Color=THEME.accent2; ln.Thickness=1; ln.Visible=true else ln.Visible=false end end
                        else for i=1,6 do d.skel[i].Visible=false end end
                        
                        d.trc.Visible = C.ESP and C.Tracer
                        if d.trc.Visible then d.trc.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y); d.trc.To = Vector2.new(hP.X, hP.Y); d.trc.Color = THEME.accent; d.trc.Thickness = 1 end
                    else
                        for _, obj in pairs(d) do if type(obj) == "table" then for _, sub in pairs(obj) do sub.Visible = false end else obj.Visible = false end end
                    end
                end
            end
        elseif espCache[pl] then
            for _, d in pairs(espCache[pl]) do if type(d) == "table" then for _, sub in pairs(d) do sub:Remove() end else d:Remove() end end
            espCache[pl] = nil
        end
    end
end

-- === ХУКИ (SILENT AIM) ===
local origNamecall
local function installSilent()
    if getgenv().fs_silent then return end
    pcall(function()
        local mt = getrawmetatable(game); origNamecall = mt.__namecall; setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            if C.Silent and getnamecallmethod() == "FireServer" then
                local args = {...}; local closest, dist = nil, C.SilentFOV
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LP and p.Character and (not p.Team or p.Team ~= LP.Team) then
                        local part = p.Character:FindFirstChild(C.SilentHitbox)
                        if part then
                            local sp, on = Camera:WorldToViewportPoint(part.Position)
                            if on then
                                local d = (Vector2.new(sp.X, sp.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
                                if d < dist then dist = d; closest = part end
                            end
                        end
                    end
                end
                if closest then
                    for i, v in pairs(args) do if typeof(v) == "Vector3" then args[i] = closest.Position end end
                    return origNamecall(self, unpack(args))
                end
            end
            return origNamecall(self, ...)
        end)
        setreadonly(mt, true); getgenv().fs_silent = true
    end)
end
local function uninstallSilent()
    if not getgenv().fs_silent then return end
    pcall(function() local mt = getrawmetatable(game); setreadonly(mt, false); mt.__namecall = origNamecall; setreadonly(mt, true); getgenv().fs_silent = false end)
end

-- === UI MAIN ===
local gui = Instance.new("ScreenGui", LP:WaitForChild("PlayerGui")); gui.Name = "FS_Main"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true
local main = Instance.new("Frame", gui); main.Size = UDim2.fromOffset(720, 480); main.Position = UDim2.new(0.5, -360, 0.5, -240); main.BackgroundColor3 = THEME.bg; main.BorderSizePixel = 0; main.ClipsDescendants = true; main.Visible = false
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10); local mStroke = Instance.new("UIStroke", main); mStroke.Color = THEME.panel; mStroke.Thickness = 2

local uis = Instance.new("UIScale", main); local vp = Camera.ViewportSize; uis.Scale = vp.Y < 600 and 0.65 or (vp.Y < 800 and 0.85 or 1)

-- Topbar
local topbar = Instance.new("Frame", main); topbar.Size = UDim2.new(1,0,0,55); topbar.BackgroundColor3 = THEME.bg; topbar.BorderSizePixel = 0
local logo = Instance.new("TextLabel", topbar); logo.Size = UDim2.fromOffset(200,55); logo.Position = UDim2.fromOffset(20,0); logo.BackgroundTransparency = 1; logo.Text = "✿ femstrike"; logo.TextColor3 = THEME.accent; logo.Font = Enum.Font.GothamBlack; logo.TextSize = 22; logo.TextXAlignment = Enum.TextXAlignment.Left
local search = Instance.new("TextButton", topbar); search.Size = UDim2.fromOffset(200, 30); search.Position = UDim2.new(1, -310, 0, 12); search.BackgroundColor3 = THEME.panel; search.Text = "  🔍 Search..."; search.TextColor3 = THEME.dim; search.Font = Enum.Font.Gotham; search.TextSize = 13; search.TextXAlignment = Enum.TextXAlignment.Left; Instance.new("UICorner", search).CornerRadius = UDim.new(0, 6)
local freeBtn = Instance.new("TextButton", topbar); freeBtn.Size = UDim2.fromOffset(70, 30); freeBtn.Position = UDim2.new(1, -100, 0, 12); freeBtn.BackgroundColor3 = THEME.panel; freeBtn.Text = "👑 FREE"; freeBtn.TextColor3 = THEME.accent; freeBtn.Font = Enum.Font.GothamBold; Instance.new("UICorner", freeBtn).CornerRadius = UDim.new(0, 6)
local minBtn = Instance.new("TextButton", topbar); minBtn.Size = UDim2.fromOffset(30, 30); minBtn.Position = UDim2.new(1, -65, 0, 12); minBtn.BackgroundColor3 = THEME.panel; minBtn.Text = "-"; minBtn.TextColor3 = THEME.text; minBtn.Font = Enum.Font.GothamBold; minBtn.TextSize = 18; Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)
local closeBtn = Instance.new("TextButton", topbar); closeBtn.Size = UDim2.fromOffset(30, 30); closeBtn.Position = UDim2.new(1, -30, 0, 12); closeBtn.BackgroundColor3 = THEME.panel; closeBtn.Text = "X"; closeBtn.TextColor3 = THEME.text; closeBtn.Font = Enum.Font.GothamBold; closeBtn.TextSize = 14; Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

-- Sidebar
local sidebar = Instance.new("Frame", main); sidebar.Size = UDim2.fromOffset(160, 425); sidebar.Position = UDim2.fromOffset(0, 55); sidebar.BackgroundTransparency = 1
local sLayout = Instance.new("UIListLayout", sidebar); sLayout.Padding = UDim.new(0, 5); sLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

-- Content
local contentArea = Instance.new("Frame", main); contentArea.Size = UDim2.fromOffset(560, 425); contentArea.Position = UDim2.fromOffset(160, 55); contentArea.BackgroundTransparency = 1
local cScroll = Instance.new("ScrollingFrame", contentArea); cScroll.Size = UDim2.fromScale(1,1); cScroll.BackgroundTransparency = 1; cScroll.ScrollBarThickness = 2; cScroll.ScrollBarImageColor3 = THEME.accent; cScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y

local activeTab = "Visuals"
local tabBtns = {}
local function createSidebarBtn(name, iconText)
    local b = Instance.new("TextButton", sidebar); b.Size = UDim2.fromOffset(140, 40); b.BackgroundColor3 = THEME.panel; b.Text = ""; b.AutoButtonColor = false; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    local i = Instance.new("TextLabel", b); i.Size = UDim2.fromOffset(30,30); i.Position = UDim2.fromOffset(10,5); i.BackgroundTransparency = 1; i.Text = iconText; i.TextColor3 = THEME.text; i.Font = Enum.Font.GothamBold; i.TextSize = 16
    local t = Instance.new("TextLabel", b); t.Size = UDim2.new(1,-50,1,0); t.Position = UDim2.fromOffset(45,0); t.BackgroundTransparency = 1; t.Text = name; t.TextColor3 = THEME.dim; t.Font = Enum.Font.GothamBold; t.TextSize = 14; t.TextXAlignment = Enum.TextXAlignment.Left
    tabBtns[name] = {btn=b, txt=t, icon=i}
    b.MouseButton1Click:Connect(function() activeTab = name; refreshUI() end)
end
createSidebarBtn("Legit", "⚡"); createSidebarBtn("Rage", "💀"); createSidebarBtn("Visuals", "👁"); createSidebarBtn("Inventory", "🛒"); createSidebarBtn("Misc", "⚙"); createSidebarBtn("Configs", "📁")

-- === UI HELPERS ===
local currentY = 10
local function addSection(text, col)
    local x = col == 1 and 10 or 285; local l = Instance.new("TextLabel", cScroll); l.Size = UDim2.fromOffset(265,20); l.Position = UDim2.fromOffset(x,currentY); l.BackgroundTransparency = 1; l.Text = "| "..text; l.TextColor3 = THEME.text; l.Font = Enum.Font.GothamBold; l.TextSize = 14; l.TextXAlignment = Enum.TextXAlignment.Left
end
local function addToggle(text, get, set, col)
    local x = col == 1 and 10 or 285; local f = Instance.new("Frame", cScroll); f.Size = UDim2.fromOffset(265,40); f.Position = UDim2.fromOffset(x, currentY); f.BackgroundColor3 = THEME.panel; Instance.new("UICorner", f).CornerRadius = UDim.new(0,8)
    local l = Instance.new("TextLabel", f); l.Size = UDim2.new(1,-60,1,0); l.Position = UDim2.fromOffset(15,0); l.BackgroundTransparency = 1; l.Text = text; l.TextColor3 = THEME.text; l.Font = Enum.Font.Gotham; l.TextSize = 13; l.TextXAlignment = Enum.TextXAlignment.Left
    local b = Instance.new("TextButton", f); b.Size = UDim2.fromOffset(40,20); b.Position = UDim2.new(1,-50,0.5,-10); b.BackgroundColor3 = get() and THEME.accent or THEME.item; b.Text = ""; Instance.new("UICorner", b).CornerRadius = UDim.new(1,0)
    local d = Instance.new("Frame", b); d.Size = UDim2.fromOffset(16,16); d.Position = get() and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8); d.BackgroundColor3 = Color3.new(1,1,1); Instance.new("UICorner", d).CornerRadius = UDim.new(1,0)
    b.MouseButton1Click:Connect(function() local ns = not get(); set(ns); Tween:Create(b, TweenInfo.new(0.15), {BackgroundColor3 = ns and THEME.accent or THEME.item}):Play(); Tween:Create(d, TweenInfo.new(0.15), {Position = ns and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8)}):Play() end)
end
local function addSlider(text, min, max, get, set, col)
    local x = col == 1 and 10 or 285; local f = Instance.new("Frame", cScroll); f.Size = UDim2.fromOffset(265,55); f.Position = UDim2.fromOffset(x, currentY); f.BackgroundColor3 = THEME.panel; Instance.new("UICorner", f).CornerRadius = UDim.new(0,8)
    local l = Instance.new("TextLabel", f); l.Size = UDim2.new(1,-100,0,20); l.Position = UDim2.fromOffset(15,5); l.BackgroundTransparency = 1; l.Text = text; l.TextColor3 = THEME.text; l.Font = Enum.Font.Gotham; l.TextSize = 13; l.TextXAlignment = Enum.TextXAlignment.Left
    local val = Instance.new("TextLabel", f); val.Size = UDim2.fromOffset(30,20); val.Position = UDim2.new(1,-50,0,5); val.BackgroundTransparency = 1; val.Text = math.floor(get()); val.TextColor3 = THEME.text; val.Font = Enum.Font.GothamBold
    local trk = Instance.new("Frame", f); trk.Size = UDim2.new(1,-30,0,4); trk.Position = UDim2.fromOffset(15,35); trk.BackgroundColor3 = THEME.item; Instance.new("UICorner", trk).CornerRadius = UDim.new(1,0)
    local fil = Instance.new("Frame", trk); local pct = (get()-min)/(max-min); fil.Size = UDim2.new(pct,0,1,0); fil.BackgroundColor3 = THEME.accent; Instance.new("UICorner", fil).CornerRadius = UDim.new(1,0)
    local hb = Instance.new("TextButton", f); hb.Size = UDim2.new(1,0,0,30); hb.Position = UDim2.fromOffset(0,25); hb.BackgroundTransparency = 1; hb.Text = ""
    local drag = false
    local function upd(i) local rx = math.clamp((i.Position.X - trk.AbsolutePosition.X)/trk.AbsoluteSize.X, 0, 1); fil.Size = UDim2.new(rx,0,1,0); local v = math.floor(min + rx*(max-min)); set(v); val.Text = v end
    hb.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true; upd(i) end end)
    UIS.InputChanged:Connect(function(i) if drag and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then upd(i) end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end end)
end
local function addDropdown(title, options, default, col, callback)
    local x = col == 1 and 10 or 285; local f = Instance.new("Frame", cScroll); f.Size = UDim2.fromOffset(265,40); f.Position = UDim2.fromOffset(x, currentY); f.BackgroundColor3 = THEME.panel; Instance.new("UICorner", f).CornerRadius = UDim.new(0,8)
    local l = Instance.new("TextLabel", f); l.Size = UDim2.new(1,-110,1,0); l.Position = UDim2.fromOffset(15,0); l.BackgroundTransparency = 1; l.Text = title; l.TextColor3 = THEME.text; l.Font = Enum.Font.Gotham; l.TextSize = 13; l.TextXAlignment = Enum.TextXAlignment.Left
    local b = Instance.new("TextButton", f); b.Size = UDim2.fromOffset(100,26); b.Position = UDim2.new(1,-110,0.5,-13); b.BackgroundColor3 = THEME.item; b.Text = default.." ▼"; b.TextColor3 = THEME.text; b.Font = Enum.Font.GothamBold; b.TextSize = 12; Instance.new("UICorner", b).CornerRadius = UDim.new(0,6)
    local open = false; local list = Instance.new("Frame", f); list.Size = UDim2.new(1,0,0,0); list.Position = UDim2.new(0,0,1,5); list.BackgroundTransparency = 1; list.Visible = false; list.ZIndex = 10
    local lay = Instance.new("UIListLayout", list); lay.Padding = UDim.new(0,2)
    for _, opt in ipairs(options) do
        local ob = Instance.new("TextButton", list); ob.Size = UDim2.new(1,0,0,28); ob.BackgroundColor3 = THEME.item; ob.Text = opt; ob.TextColor3 = THEME.text; ob.Font = Enum.Font.Gotham; ob.ZIndex = 10; Instance.new("UICorner", ob).CornerRadius = UDim.new(0,6)
        ob.MouseButton1Click:Connect(function() b.Text = opt.." ▼"; open = false; list.Visible = false; f.Size = UDim2.new(0,265,0,40); if callback then callback(opt) end end)
    end
    b.MouseButton1Click:Connect(function() open = not open; list.Visible = open; f.Size = UDim2.new(0,265,0, open and (40 + #options*30) or 40) end)
    return f
end

-- === 3D ПРЕВЬЮ АВАТАРА ===
local function drawPreview()
    local previewFrame = Instance.new("Frame", cScroll); previewFrame.Size = UDim2.new(0.5, -15, 1, -10); previewFrame.Position = UDim2.new(0.5, 5, 0, 10); previewFrame.BackgroundColor3 = THEME.panel; previewFrame.ClipsDescendants = true; Instance.new("UICorner", previewFrame).CornerRadius = UDim.new(0,8)
    local vp = Instance.new("ViewportFrame", previewFrame); vp.Size = UDim2.fromScale(1,1); vp.BackgroundColor3 = THEME.panel; vp.Ambient = Color3.fromRGB(255,255,255); vp.LightColor = Color3.fromRGB(255,255,255)
    local cam = Instance.new("Camera"); cam.FieldOfView = 30; cam.Parent = vp; vp.CurrentCamera = cam
    local function updateChar()
        for _, c in ipairs(vp:GetChildren()) do if c:IsA("Model") then c:Destroy() end end
        if LP.Character then
            local clone = LP.Character:Clone(); clone.Parent = vp; clone:SetPrimaryPartCFrame(CFrame.new(0, -2, -6))
            for _, obj in ipairs(clone:GetDescendants()) do if obj:IsA("Script") or obj:IsA("LocalScript") or obj:IsA("Humanoid") then obj:Destroy() end end
            cam.CFrame = CFrame.new(Vector3.new(0, 2, 8), Vector3.new(0, 0, 0))
        end
    end
    updateChar(); LP.CharacterAdded:Connect(function() task.wait(1); updateChar() end)
    local pName = Instance.new("TextLabel", previewFrame); pName.Size = UDim2.new(1,0,0,20); pName.Position = UDim2.fromOffset(0,5); pName.BackgroundTransparency = 1; pName.Text = LP.Name; pName.TextColor3 = THEME.text; pName.Font = Enum.Font.GothamBold; pName.TextSize = 14
end

-- === ОТРИСОВКА ВКЛАДОК ===
function refreshUI()
    for n, data in pairs(tabBtns) do
        local on = (n == activeTab); data.btn.BackgroundColor3 = on and THEME.item or THEME.panel; data.txt.TextColor3 = on and THEME.text or THEME.dim; data.icon.TextColor3 = on and THEME.accent or THEME.dim
    end
    for _, ch in ipairs(cScroll:GetChildren()) do if ch:IsA("GuiObject") then ch:Destroy() end end
    currentY = 10
    
    if activeTab == "Visuals" then
        drawPreview()
        currentY = 10
        addSection("ESP General", 1)
        currentY = 35; addToggle("Enable ESP", function() return C.ESP end, function(v) C.ESP=v end, 1)
        currentY = 80; addToggle("Box", function() return C.Box end, function(v) C.Box=v end, 1)
        currentY = 125; addToggle("Name", function() return C.Name end, function(v) C.Name=v end, 1)
        currentY = 170; addToggle("Weapon", function() return C.Weapon end, function(v) C.Weapon=v end, 1)
        currentY = 215; addToggle("Health Bar", function() return C.Health end, function(v) C.Health=v end, 1)
        currentY = 260; addToggle("Skeleton", function() return C.Skeleton end, function(v) C.Skeleton=v end, 1)
        currentY = 305; addToggle("Tracer", function() return C.Tracer end, function(v) C.Tracer=v end, 1)
        currentY = 350; addToggle("Chams", function() return C.Chams end, function(v) C.Chams=v end, 1)
    elseif activeTab == "Legit" then
        addSection("Aimbot", 1); currentY = 35; addToggle("Silent Aim", function() return C.Silent end, function(v) C.Silent=v; if v then installSilent() else uninstallSilent() end end, 1)
        currentY = 80; addSlider("Aim Smooth", 0.05, 1, function() return C.Smooth end, function(v) C.Smooth=v end, 1)
        currentY = 135; addDropdown("Hitbox", {"Head", "Torso", "HumanoidRootPart"}, "Head", 1, function(v) C.SilentHitbox = v end)
        addSection("Triggerbot", 2); currentY = 35; addToggle("Triggerbot", function() return C.Trigger end, function(v) C.Trigger=v end, 2)
        currentY = 80; addSlider("Delay", 0.01, 0.5, function() return C.TriggerDelay end, function(v) C.TriggerDelay=v end, 2)
    elseif activeTab == "Rage" then
        addSection("Rage Mode", 1); currentY = 35; addToggle("No Recoil", function() return C.NoRecoil end, function(v) C.NoRecoil=v end, 1)
        currentY = 80; addToggle("No Spread", function() return C.NoSpread end, function(v) C.NoSpread=v end, 1)
        currentY = 125; addToggle("Rapid Fire", function() return C.RapidFire end, function(v) C.RapidFire=v end, 1)
    elseif activeTab == "Misc" then
        addSection("Movement", 1); currentY = 35; addToggle("Bhop", function() return C.Bhop end, function(v) C.Bhop=v end, 1)
        currentY = 80; addToggle("Auto Strafe", function() return C.AutoStrafe end, function(v) C.AutoStrafe=v end, 1)
        addSection("Sounds", 2); currentY = 35; addDropdown("Hit Sound", {"None", "CS:GO Bell", "Minecraft Hit", "Anime Ping", "Skeet"}, "None", 2, function(v) C.HitSound = v end)
    elseif activeTab == "Inventory" then
        addSection("Custom Skins", 1); currentY = 35; addDropdown("Select Weapon", {"AK-47", "M4A1", "AWP", "Desert Eagle", "USP-S", "M9 Bayonet"}, "None", 1)
        currentY = 80; addDropdown("Select Skin", {"Nebula_PATTERN_1", "Factory New", "Cyber Neon", "Pastel Pink"}, "None", 1)
        currentY = 125; addSlider("Float", 0.00, 1.00, function() return 0.03 end, function() end, 1)
    elseif activeTab == "Configs" then
        addSection("Configuration", 1); currentY = 35; addDropdown("Load Config", {"Default", "Legit", "Rage"}, "Default", 1)
        currentY = 80; addDropdown("Save Config", {"Slot 1", "Slot 2"}, "Slot 1", 1)
    end
end

-- === ПЛАВНОЕ СВОРАЧИВАНИЕ ===
local ribbon = Instance.new("TextButton", gui); ribbon.Size = UDim2.fromOffset(180, 34); ribbon.Position = UDim2.new(0, 20, 0, 15); ribbon.BackgroundColor3 = THEME.bg; ribbon.Text = ""; ribbon.Visible = false; Instance.new("UICorner", ribbon).CornerRadius = UDim.new(1,0)
local rStroke = Instance.new("UIStroke", ribbon); rStroke.Color = THEME.accent
local rTitle = Instance.new("TextLabel", ribbon); rTitle.Size = UDim2.fromScale(1,1); rTitle.BackgroundTransparency = 1; rTitle.Text = "✿ femstrike"; rTitle.TextColor3 = THEME.accent; rTitle.Font = Enum.Font.GothamBold; rTitle.TextSize = 14

minBtn.MouseButton1Click:Connect(function()
    Tween:Create(main, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.fromOffset(180, 34), Position = UDim2.new(0, 20, 0, 15), BackgroundTransparency = 1}):Play()
    task.wait(0.3); main.Visible = false; ribbon.Visible = true
end)
ribbon.MouseButton1Click:Connect(function()
    ribbon.Visible = false; main.Visible = true
    main.Size = UDim2.fromOffset(180, 34); main.Position = UDim2.new(0, 20, 0, 15); main.BackgroundTransparency = 1
    Tween:Create(main, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.fromOffset(720, 480), Position = UDim2.new(0.5, -360, 0.5, -240), BackgroundTransparency = 0}):Play()
end)
closeBtn.MouseButton1Click:Connect(function() if getgenv().FEMSTRIKE_CLEANUP then getgenv().FEMSTRIKE_CLEANUP() end end)

-- Drag Topbar
local rStart = nil
topbar.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then rStart = i.Position end end)
UIS.InputChanged:Connect(function(i) if rStart and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then local d = i.Position - rStart; main.Position = UDim2.new(main.Position.X.Scale, main.Position.X.Offset + d.X, main.Position.Y.Scale, main.Position.Y.Offset + d.Y); rStart = i.Position end end)
UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then rStart = nil end end)

refreshUI()
main.Visible = true

-- Главный цикл
local fpsCount, fpsTime = 0, tick()
RunService.RenderStepped:Connect(function()
    if not gui.Parent then return end
    fpsCount = fpsCount + 1
    if tick() - fpsTime >= 1 then pTxt.Text = math.floor(LP:GetNetworkPing()*1000).." ms"; fTxt.Text = math.floor(fpsCount).." fps"; plTxt.Text = #Players:GetPlayers().." players"; fpsCount = 0; fpsTime = tick() end
    
    if C.ESP then updateESP() end
    
    if C.Bhop and UIS:IsKeyDown(Enum.KeyCode.Space) then
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h and h.FloorMaterial ~= Enum.Material.Air then h.Jump = true end
    end
    
    if C.NoRecoil or C.NoSpread then
        local ch = LP.Character; if ch then local w = ch:FindFirstChildOfClass("Tool"); if w and w:FindFirstChild("Stats") then local s = w.Stats; if s:FindFirstChild("Recoil") and C.NoRecoil then s.Recoil.Value=0 end; if s:FindFirstChild("Spread") and C.NoSpread then s.Spread.Value=0 end end end
    end
    
    if C.HitSound ~= "None" and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
        local m = UIS:GetMouseLocation(); local r = Camera:ViewportPointToRay(m.X, m.Y)
        local rp = RaycastParams.new(); rp.FilterDescendantsInstances={LP.Character}; rp.FilterType=Enum.RaycastFilterType.Exclude
        local res = Workspace:Raycast(r.Origin, r.Direction*2000, rp)
        if res and res.Instance and Players:GetPlayerFromCharacter(res.Instance.Parent) and not hitSoundObj.IsPlaying then playHitSound() end
    end
end)

getgenv().FEMSTRIKE_CLEANUP = function()
    if getgenv().fs_silent then uninstallSilent() end
    for pl in pairs(espCache) do for _, d in pairs(espCache[pl]) do if type(d)=="table" then for _, sub in pairs(d) do sub:Remove() end else d:Remove() end end end
    pcall(function() gui:Destroy() end); pcall(function() infoGui:Destroy() end)
end
