-- femstrike.lua — Full Skin Changer (Intro + Ribbon Minimize & Close)
if getgenv().FEMSTRIKE_LOADED then pcall(function() getgenv().FEMSTRIKE_CLEANUP() end) task.wait(0.6) end
getgenv().FEMSTRIKE_LOADED = true

local Players, Workspace, Lighting = game:GetService("Players"), game:GetService("Workspace"), game:GetService("Lighting")
local RunService, UIS, VIM = game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("VirtualInputManager")
local Tween, HS, Camera = game:GetService("TweenService"), game:GetService("HttpService"), Workspace.CurrentCamera
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local PINK, LAV = Color3.fromRGB(255,140,200), Color3.fromRGB(200,150,255)

-- === FEMSTRIKE INTRO ===
task.spawn(function()
    local introGui = Instance.new("ScreenGui")
    introGui.Name = "FemstrikeIntro"
    introGui.IgnoreGuiInset = true
    introGui.DisplayOrder = 9999
    pcall(function() introGui.Parent = game:GetService("CoreGui") end)
    if not introGui.Parent then introGui.Parent = LP:WaitForChild("PlayerGui") end

    local bg = Instance.new("Frame")
    bg.Size = UDim2.fromScale(1, 1)
    bg.BackgroundColor3 = Color3.fromRGB(10, 5, 15)
    bg.BackgroundTransparency = 1
    bg.BorderSizePixel = 0
    bg.Parent = introGui

    -- Астольфо (замени ID, если хочешь другого)
    local femboyImg = Instance.new("ImageLabel")
    femboyImg.Size = UDim2.fromOffset(300, 300)
    femboyImg.Position = UDim2.new(0.5, 120, 0.5, 0)
    femboyImg.AnchorPoint = Vector2.new(0.5, 0.5)
    femboyImg.BackgroundTransparency = 1
    femboyImg.Image = "rbxassetid://182590938" 
    femboyImg.ImageTransparency = 1
    femboyImg.Parent = bg

    local title = Instance.new("TextLabel")
    title.Size = UDim2.fromOffset(400, 100)
    title.Position = UDim2.new(0.5, -120, 0.5, -20)
    title.AnchorPoint = Vector2.new(0.5, 0.5)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBlack
    title.Text = "✿ femstrike ✿"
    title.TextColor3 = PINK
    title.TextSize = 48
    title.TextTransparency = 1
    title.TextStrokeTransparency = 1
    title.TextStrokeColor3 = LAV
    title.Parent = bg

    local subtitle = Instance.new("TextLabel")
    subtitle.Size = UDim2.fromOffset(400, 30)
    subtitle.Position = UDim2.new(0.5, -120, 0.5, 40)
    subtitle.AnchorPoint = Vector2.new(0.5, 0.5)
    subtitle.BackgroundTransparency = 1
    subtitle.Font = Enum.Font.Gotham
    subtitle.Text = "astolfo's blessing ♡"
    subtitle.TextColor3 = LAV
    subtitle.TextSize = 18
    subtitle.TextTransparency = 1
    subtitle.Parent = bg

    local fadeInfo = TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    Tween:Create(bg, fadeInfo, {BackgroundTransparency = 0}):Play()
    Tween:Create(femboyImg, fadeInfo, {ImageTransparency = 0}):Play()
    Tween:Create(title, fadeInfo, {TextTransparency = 0, TextStrokeTransparency = 0.5}):Play()
    Tween:Create(subtitle, fadeInfo, {TextTransparency = 0}):Play()

    task.wait(2.5) -- Держим интро

    local fadeOutInfo = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    Tween:Create(bg, fadeOutInfo, {BackgroundTransparency = 1}):Play()
    Tween:Create(femboyImg, fadeOutInfo, {ImageTransparency = 1}):Play()
    Tween:Create(title, fadeOutInfo, {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
    Tween:Create(subtitle, fadeOutInfo, {TextTransparency = 1}):Play()

    task.wait(0.7)
    introGui:Destroy()
end)
-- === END INTRO ===

-- Вшитые фембой-скины
local FEMBOY_SKINS = {
    {name = "Deagle", skins = {
        {Name = "♡ Pastel Pink", TextureId = "rbxassetid://7385476997"},
        {Name = "♡ Cyber Neon", TextureId = "rbxassetid://7321974555"},
        {Name = "♡ Kitty Camo", TextureId = "rbxassetid://6917290191"}
    }},
    {name = "AK", skins = {
        {Name = "♡ Bubblegum", TextureId = "rbxassetid://7385476997"},
        {Name = "♡ Toxic Femboy", TextureId = "rbxassetid://7321974555"},
        {Name = "♡ Astolfo", TextureId = "rbxassetid://6917290191"}
    }},
    {name = "M4A1", skins = {
        {Name = "♡ Cotton Candy", TextureId = "rbxassetid://7385476997"},
        {Name = "♡ Purple Haze", TextureId = "rbxassetid://7321974555"},
        {Name = "♡ Sakura", TextureId = "rbxassetid://6917290191"}
    }},
    {name = "Revolver", skins = {
        {Name = "♡ Rose Gold", TextureId = "rbxassetid://7385476997"},
        {Name = "♡ Dark Femboy", TextureId = "rbxassetid://7321974555"}
    }},
    {name = "AWP", skins = {
        {Name = "♡ Pink Dragon", TextureId = "rbxassetid://7385476997"},
        {Name = "♡ Neon Dream", TextureId = "rbxassetid://7321974555"}
    }},
    {name = "Knives", skins = {
        {Name = "♡ Chrome Pink", TextureId = "rbxassetid://7385476997"},
        {Name = "♡ Glowstick", TextureId = "rbxassetid://7321974555"}
    }}
}

local C = {
    Silent=false, SilentFOV=200, SilentPredict=0.14, SilentHitPart="Head",
    Aimbot=false, AimFOV=150, AimSmooth=0.20, AimPart="Head", AimPredict=0.10,
    Trigger=false, TriggerDelay=0.05,
    NoRecoil=true, NoSpread=true, FastReload=true,
    HitboxExpand=false, HitboxSize=5,
    Fullbright=false, AntiAFK=true, ThirdPerson=false,
    FOVCircle=true,
    ESP=false, ESPBox=true, ESPBoxColor=PINK, ESPBoxThickness=1.5, ESPBoxFilled=false,
    ESPName=true, ESPNameShowDistance=true,
    ESPHealth=true, ESPHealthPos="Left",
    ESPSkeleton=true, ESPSkeletonColor=LAV,
    ESPTracer=false, ESPTracerStyle="Bottom",
    ESPDistance=true, ESPTeamCheck=true,
    ESPMaxDistance=500,
    Radar=false, RadarRange=150,
    HandColorEnabled=false, HandColor=Color3.fromRGB(255,140,200),
    WeaponColorEnabled=false, WeaponColor=Color3.fromRGB(200,150,255),
    SkinChangerEnabled=false,
    Accent=PINK, HudOpacity=0.05, HudScale=1,
}

local Binds = { Silent=Enum.KeyCode.Q, Aimbot=nil, ESP=Enum.KeyCode.E, Trigger=Enum.KeyCode.F, Hitbox=Enum.KeyCode.H, Radar=Enum.KeyCode.R }
local Presets = {
    Legit = { Silent=false, SilentFOV=100, Aimbot=true, AimFOV=35, AimSmooth=0.75, ESP=true, ESPBox=false, ESPName=true, ESPHealth=false, ESPDistance=false, ESPSkeleton=false, Trigger=false, NoRecoil=false, NoSpread=false, FastReload=false, HitboxExpand=false, HitboxSize=3, FOVCircle=false, Fullbright=false, ThirdPerson=false, Radar=false },
    Balanced = { Silent=true, SilentFOV=130, Aimbot=true, AimFOV=90, AimSmooth=0.30, ESP=true, ESPBox=true, ESPName=true, ESPHealth=true, ESPDistance=true, ESPSkeleton=true, Trigger=false, NoRecoil=true, NoSpread=true, FastReload=true, HitboxExpand=false, HitboxSize=4, FOVCircle=true, Fullbright=false, ThirdPerson=false, Radar=false },
    Rage = { Silent=true, SilentFOV=360, Aimbot=true, AimFOV=360, AimSmooth=0.05, ESP=true, ESPBox=true, ESPName=true, ESPHealth=true, ESPDistance=true, ESPSkeleton=true, ESPTracer=true, Trigger=true, NoRecoil=true, NoSpread=true, FastReload=true, HitboxExpand=true, HitboxSize=8, FOVCircle=true, Fullbright=true, ThirdPerson=false, Radar=true },
    Sniper = { Silent=true, SilentFOV=80, Aimbot=true, AimFOV=60, AimSmooth=0.15, ESP=true, ESPBox=true, ESPName=false, ESPHealth=false, ESPDistance=true, ESPSkeleton=false, ESPTracer=true, Trigger=true, NoRecoil=true, NoSpread=true, FastReload=true, HitboxExpand=true, HitboxSize=3, FOVCircle=true, Fullbright=false, ThirdPerson=false, Radar=true },
}

local fovCircle, lastTrigger, origNamecall, origIndex
local espCache, activeConnections = {}, {}
local hasDrawing = pcall(function() return Drawing.new("Text") end)
local fullbrightActive = false
local savedA, savedO, savedB
local listeningBind = nil
local uiRefs = { toggles = {}, sliders = {}, binds = {} }
local previewRefs = nil
local currentPreset = "Custom"
local radarDots = {}
local origHandColors, origWeaponColors = {}, {}
local handApplied, weaponApplied = false, false
local applySkinTexturesFunc = nil
local currentSkinsTab = nil
local currentWeaponFilter = nil
local currentFps, currentPing = 60, 0

local function safeCall(fn, ...) local ok, err = pcall(fn, ...) if not ok then pcall(function() warn("[femstrike] "..tostring(err)) end) end return ok end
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
local function predictPos(tgt, t)
    local v = tgt.part.AssemblyLinearVelocity or Vector3.new(0,0,0)
    return tgt.part.Position + v*t
end

-- Silent Hook
local silentHookActive = false
local function installSilentHook()
    if silentHookActive then return end
    pcall(function()
        local mt = getrawmetatable(game)
        origNamecall, origIndex = mt.__namecall, mt.__index
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local m = getnamecallmethod()
            if C.Silent and (m=="FireServer" or m=="InvokeServer" or m=="Raycast" or m=="FindPartOnRay") then
                local tgt = getTarget(C.SilentHitPart, C.SilentFOV)
                if tgt then
                    local dir = (predictPos(tgt, C.SilentPredict)-Camera.CFrame.Position).Unit*5000
                    local args = {...}
                    for i, v in pairs(args) do if typeof(v)=="Vector3" and i==2 then args[i]=dir end end
                    return origNamecall(self, unpack(args))
                end
            end
            return origNamecall(self, ...)
        end)
        mt.__index = newcclosure(function(self, key)
            if C.Silent and (self==LP:GetMouse() or tostring(self)=="Mouse") then
                local tgt = getTarget(C.SilentHitPart, C.SilentFOV)
                if tgt then
                    if key=="Hit" then return CFrame.new(predictPos(tgt, C.SilentPredict))
                    elseif key=="Target" then return tgt.part end
                end
            end
            return origIndex(self, key)
        end)
        setreadonly(mt, true); silentHookActive = true
    end)
end
local function uninstallSilentHook()
    if not silentHookActive then return end
    pcall(function()
        local mt = getrawmetatable(game)
        setreadonly(mt, false)
        if origNamecall then mt.__namecall = origNamecall end
        if origIndex then mt.__index = origIndex end
        setreadonly(mt, true); silentHookActive = false
    end)
end

local function updateHitboxes()
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl~=LP and pl.Character then
            local hrp = pl.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                if C.HitboxExpand then pcall(function() hrp.Size=Vector3.new(C.HitboxSize,C.HitboxSize,C.HitboxSize); hrp.Transparency=0.65 end)
                else pcall(function() if hrp.Size.X~=2 or hrp.Size.Y~=2 then hrp.Size=Vector3.new(2,2,1); hrp.Transparency=1 end end) end
            end
        end
    end
end

local function clearEsp(pl)
    if espCache[pl] then
        for _, d in pairs(espCache[pl]) do
            if hasDrawing and typeof(d)=="userdata" then pcall(function() d:Remove() end)
            elseif typeof(d)=="Instance" then pcall(function() d:Destroy() end) end
        end
        espCache[pl] = nil
    end
end

local function ensureEsp(pl)
    if pl==LP or espCache[pl] then return end
    local t = {}
    if hasDrawing then
        t.box=Drawing.new("Square"); t.name=Drawing.new("Text"); t.dist=Drawing.new("Text")
        t.hpBg=Drawing.new("Line"); t.hpFg=Drawing.new("Line"); t.tracer=Drawing.new("Line")
        t.skel={} for i=1,6 do t.skel[i]=Drawing.new("Line") end
    else
        local hl = Instance.new("Highlight"); hl.FillColor=C.ESPBoxColor; hl.FillTransparency=0.5
        hl.OutlineColor=Color3.new(1,1,1); hl.Parent=pl.Character; t.highlight=hl
        if pl.Character:FindFirstChild("Head") then
            local bg=Instance.new("BillboardGui"); bg.Size=UDim2.fromOffset(120,55); bg.StudsOffset=Vector3.new(0,3,0)
            bg.AlwaysOnTop=true; bg.Parent=pl.Character.Head
            local txt=Instance.new("TextLabel"); txt.Size=UDim2.fromScale(1,1); txt.BackgroundTransparency=1
            txt.TextColor3=C.ESPBoxColor; txt.TextStrokeTransparency=0; txt.Font=Enum.Font.GothamBold; txt.TextSize=14; txt.Parent=bg
            t.billboard=bg; t.text=txt
        end
    end
    espCache[pl] = t
end

local function updateEsp()
    for _, pl in ipairs(Players:GetPlayers()) do
        if C.ESP and isEnemy(pl) and pl.Character then ensureEsp(pl) else clearEsp(pl) end
        local data = espCache[pl]
        if not data or not pl.Character then continue end
        local hum = pl.Character:FindFirstChildOfClass("Humanoid")
        local head = pl.Character:FindFirstChild("Head")
        local hrp = pl.Character:FindFirstChild("HumanoidRootPart")
        if not hum or hum.Health<=0 or not head or not hrp or (Camera.CFrame.Position-hrp.Position).Magnitude > C.ESPMaxDistance then
            if hasDrawing then
                data.box.Visible=false; data.name.Visible=false; data.dist.Visible=false
                data.hpBg.Visible=false; data.hpFg.Visible=false; data.tracer.Visible=false
                for i=1,6 do data.skel[i].Visible=false end
            elseif data.highlight then data.highlight.Enabled=false; if data.billboard then data.billboard.Enabled=false end end
            continue
        end
        local hSP, on1 = Camera:WorldToViewportPoint(head.Position+Vector3.new(0,1,0))
        local fSP, on2 = Camera:WorldToViewportPoint(hrp.Position-Vector3.new(0,2.5,0))
        if hasDrawing then
            if on1 and on2 and hSP.Z > 0 and fSP.Z > 0 then
                local h=math.abs(fSP.Y-hSP.Y); local w=h*0.55
                data.box.Visible=C.ESPBox
                if C.ESPBox then
                    data.box.Thickness=C.ESPBoxThickness; data.box.Color=C.ESPBoxColor; data.box.Filled=C.ESPBoxFilled
                    data.box.Transparency = C.ESPBoxFilled and 0.6 or 1
                    data.box.Size=Vector2.new(w,h); data.box.Position=Vector2.new(hSP.X-w/2, hSP.Y)
                end
                data.name.Visible=C.ESPName
                if C.ESPName then
                    data.name.Color=Color3.new(1,1,1); data.name.Size=14; data.name.Center=true; data.name.Outline=true
                    data.name.Text="♡ "..pl.Name; data.name.Position=Vector2.new(hSP.X, hSP.Y-30)
                end
                local distM = math.floor((Camera.CFrame.Position-hrp.Position).Magnitude)
                data.dist.Visible = C.ESPDistance and C.ESPNameShowDistance
                if data.dist.Visible then
                    data.dist.Color=Color3.fromRGB(255,220,240); data.dist.Size=11; data.dist.Center=true; data.dist.Outline=true
                    data.dist.Text="✿ "..tostring(distM).."m"; data.dist.Position=Vector2.new(hSP.X, hSP.Y-16)
                end
                if C.ESPHealth then
                    local hp = hum.Health/hum.MaxHealth
                    local hbX = (C.ESPHealthPos=="Left") and (hSP.X-w/2-7) or (hSP.X+w/2+7)
                    data.hpBg.Visible=true; data.hpFg.Visible=true
                    data.hpBg.Thickness=4; data.hpBg.Color=Color3.fromRGB(40,25,40)
                    data.hpBg.From=Vector2.new(hbX, hSP.Y+h); data.hpBg.To=Vector2.new(hbX, hSP.Y)
                    data.hpFg.Thickness=4
                    if hp>0.6 then data.hpFg.Color=Color3.fromRGB(255,150,200)
                    elseif hp>0.3 then data.hpFg.Color=Color3.fromRGB(255,200,140)
                    else data.hpFg.Color=Color3.fromRGB(255,100,150) end
                    data.hpFg.From=Vector2.new(hbX, hSP.Y+h); data.hpFg.To=Vector2.new(hbX, hSP.Y+h*(1-hp))
                else data.hpBg.Visible=false; data.hpFg.Visible=false end
                if C.ESPSkeleton then
                    local function gS(p) if not p then return nil end local s, o = Camera:WorldToViewportPoint(p.Position) return (o and s.Z > 0) and Vector2.new(s.X, s.Y) or nil end
                    local hS=gS(head); local uT=gS(pl.Character:FindFirstChild("UpperTorso") or pl.Character:FindFirstChild("Torso"))
                    local lT=gS(pl.Character:FindFirstChild("LowerTorso") or pl.Character:FindFirstChild("Torso"))
                    local lA=gS(pl.Character:FindFirstChild("LeftUpperArm") or pl.Character:FindFirstChild("Left Arm"))
                    local rA=gS(pl.Character:FindFirstChild("RightUpperArm") or pl.Character:FindFirstChild("Right Arm"))
                    local lL=gS(pl.Character:FindFirstChild("LeftUpperLeg") or pl.Character:FindFirstChild("Left Leg"))
                    local rL=gS(pl.Character:FindFirstChild("RightUpperLeg") or pl.Character:FindFirstChild("Right Leg"))
                    local lines = {{hS,uT},{uT,lT},{uT,lA},{uT,rA},{lT,lL},{lT,rL}}
                    for i, ln in ipairs(data.skel) do
                        if lines[i] and lines[i][1] and lines[i][2] then
                            ln.From=lines[i][1]; ln.To=lines[i][2]; ln.Color=C.ESPSkeletonColor; ln.Thickness=1.2; ln.Visible=true
                        else ln.Visible=false end
                    end
                else for i=1,6 do data.skel[i].Visible=false end end
                if C.ESPTracer then
                    local o = (C.ESPTracerStyle=="Bottom") and Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y) or Vector2.new(Camera.ViewportSize.X/2, 0)
                    data.tracer.From=o; data.tracer.To=Vector2.new(hSP.X, hSP.Y); data.tracer.Color=C.ESPBoxColor; data.tracer.Thickness=1; data.tracer.Visible=true
                else data.tracer.Visible=false end
            else
                data.box.Visible=false; data.name.Visible=false; data.dist.Visible=false
                data.hpBg.Visible=false; data.hpFg.Visible=false; data.tracer.Visible=false
                for i=1,6 do data.skel[i].Visible=false end
            end
        else
            if data.highlight then data.highlight.Enabled=true; data.highlight.FillColor=C.ESPBoxColor end
            if data.billboard and data.text then
                data.billboard.Enabled=true
                local dist = math.floor((Camera.CFrame.Position-hrp.Position).Magnitude)
                data.text.Text = "♡ "..pl.Name..(C.ESPDistance and (" ✿ "..dist.."m") or "")
                data.text.TextColor3 = C.ESPBoxColor
            end
        end
    end
end

local function applyHandColor()
    local char = LP.Character; if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and (part.Name:lower():find("arm") or part.Name:lower():find("hand")) then
            if origHandColors[part] == nil then origHandColors[part] = part.Color end
            pcall(function() part.Color = C.HandColor end)
        end
    end
    handApplied = true
end
local function restoreHandColor()
    for part, col in pairs(origHandColors) do if part and part.Parent then pcall(function() part.Color = col end) end end
    origHandColors = {}; handApplied = false
end
local function applyWeaponColor()
    local char = LP.Character; if not char then return end
    local tool = char:FindFirstChildOfClass("Tool"); if not tool then return end
    for _, part in ipairs(tool:GetDescendants()) do
        if part:IsA("BasePart") then
            if origWeaponColors[part] == nil then origWeaponColors[part] = part.Color end
            pcall(function() part.Color = C.WeaponColor end)
        end
    end
    weaponApplied = true
end
local function restoreWeaponColor()
    for part, col in pairs(origWeaponColors) do if part and part.Parent then pcall(function() part.Color = col end) end end
    origWeaponColors = {}; weaponApplied = false
end

local function safeGetGC()
    if not getgc then return nil end
    local ok, r = pcall(getgc)
    if ok and type(r) == "table" then return r end
    ok, r = pcall(getgc, true)
    if ok and type(r) == "table" then return r end
    return nil
end
local function findApplySkinTextures()
    if applySkinTexturesFunc then return applySkinTexturesFunc end
    if not debug or type(debug.getinfo) ~= "function" then return nil end
    local gc = safeGetGC()
    if not gc then return nil end
    pcall(function()
        for _, obj in next, gc do
            if type(obj) == "function" then
                local ok, info = pcall(debug.getinfo, obj)
                if ok and info and info.name == "ApplySkinTextures" then
                    applySkinTexturesFunc = obj
                    return
                end
            end
        end
    end)
    return applySkinTexturesFunc
end
local function findCurrentWeapon()
    local char = LP.Character
    if char then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then return tool end
    end
    local cam = Workspace.CurrentCamera
    if cam then
        for _, child in ipairs(cam:GetChildren()) do
            if child:IsA("Model") then return child end
        end
    end
    return nil
end
local function applySkinToCurrentWeapon(skinData)
    local func = findApplySkinTextures()
    if not func then return false, "ApplySkinTextures not found" end
    local weapon = findCurrentWeapon()
    if not weapon then return false, "Equip a gun first" end
    local textureObj
    if skinData.TextureId then
        textureObj = Instance.new("Texture")
        textureObj.Texture = skinData.TextureId
    elseif skinData.Object then
        textureObj = skinData.Object.Camera and skinData.Object.Camera["Factory New"] or skinData.Object
    end
    if not textureObj then return false, "Invalid texture data" end
    local ok, err = pcall(func, weapon, textureObj)
    if not ok then return false, tostring(err) end
    return true
end
local function getSkinsData()
    local skinsData = {}
    local skinsFolder = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Skins")
    if skinsFolder then
        for _, child in ipairs(skinsFolder:GetChildren()) do
            if child:IsA("Folder") or #child:GetChildren() > 0 then
                local skins = {}
                for _, skinChild in ipairs(child:GetChildren()) do table.insert(skins, {Name = skinChild.Name, Object = skinChild}) end
                if #skins > 0 then table.insert(skinsData, { name = child.Name, skins = skins }) end
            end
        end
    end
    for _, femData in ipairs(FEMBOY_SKINS) do
        local found = false
        for _, gameData in ipairs(skinsData) do
            local gName = string.lower(gameData.name)
            local fName = string.lower(femData.name)
            if gName:find(fName) or fName:find(gName) then
                for _, fSkin in ipairs(femData.skins) do table.insert(gameData.skins, { Name = fSkin.Name, TextureId = fSkin.TextureId }) end
                found = true; break
            end
        end
        if not found then table.insert(skinsData, femData) end
    end
    return skinsData
end

local function installAntiAFK()
    pcall(function()
        local v = game:GetService("VirtualUser")
        table.insert(activeConnections, LP.Idled:Connect(function() pcall(function() v:CaptureController(); v:ClickButton2(Vector2.new()) end) end))
    end)
end
local function applyFullbright(s)
    if s then
        if not fullbrightActive then
            savedA=Lighting.Ambient; savedO=Lighting.OutdoorAmbient; savedB=Lighting.Brightness
            Lighting.Ambient=Color3.fromRGB(255,255,255); Lighting.OutdoorAmbient=Color3.fromRGB(255,255,255); Lighting.Brightness=3
            fullbrightActive=true
        end
    else
        if fullbrightActive and savedA then
            Lighting.Ambient=savedA; Lighting.OutdoorAmbient=savedO or Color3.fromRGB(128,128,128); Lighting.Brightness=savedB or 1
            fullbrightActive=false
        end
    end
end
local function applyThirdPerson(s)
    pcall(function()
        if s then LP.CameraMode=Enum.CameraMode.Classic; pcall(function() LP.CameraMaxZoomDistance=50 end)
        else LP.CameraMode=Enum.CameraMode.LockFirstPerson end
    end)
end

local CONFIG_PATH = "femstrike_custom.json"
local function fileSupported() return typeof(writefile)=="function" and typeof(readfile)=="function" and typeof(isfile)=="function" end
local function saveCustomConfig()
    safeCall(function()
        local data = { Config = {}, Binds = {} }
        for k, v in pairs(C) do if typeof(v) == "Color3" then data.Config[k] = {__c = {v.R, v.G, v.B}} else data.Config[k] = v end end
        for k, v in pairs(Binds) do data.Binds[k] = v and v.Name or nil end
        local json = HS:JSONEncode(data)
        if fileSupported() then writefile(CONFIG_PATH, json) end
        getgenv().FEMSTRIKE_SAVED = data
    end)
end
local function loadCustomConfig()
    local data = nil
    safeCall(function()
        if fileSupported() and isfile(CONFIG_PATH) then data = HS:JSONDecode(readfile(CONFIG_PATH))
        elseif getgenv().FEMSTRIKE_SAVED then data = getgenv().FEMSTRIKE_SAVED end
    end)
    if not data then return false end
    safeCall(function()
        if data.Config then for k, v in pairs(data.Config) do
            if type(v)=="table" and v.__c then C[k] = Color3.new(v.__c[1], v.__c[2], v.__c[3]) else C[k] = v end
        end end
        if data.Binds then for k, v in pairs(data.Binds) do if v and Enum.KeyCode[v] then Binds[k] = Enum.KeyCode[v] end end end
    end)
    return true
end
local function applyPreset(name)
    local p = Presets[name]; if not p then return end
    for k, v in pairs(p) do C[k] = v end
    currentPreset = name
    if C.Silent and not silentHookActive then installSilentHook() end
    if not C.Silent and silentHookActive then uninstallSilentHook() end
    applyFullbright(C.Fullbright); applyThirdPerson(C.ThirdPerson); refreshAllUI()
end

local P = { bg=Color3.fromRGB(25,12,30), panel=Color3.fromRGB(42,22,48), panel2=Color3.fromRGB(55,30,62),
    text=Color3.fromRGB(255,235,245), dim=Color3.fromRGB(200,160,185), off=Color3.fromRGB(60,40,65), pink=PINK, lav=LAV }

local gui = Instance.new("ScreenGui")
gui.Name="femstrike_GUI"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=true; gui.DisplayOrder=999
gui.Parent = LP:WaitForChild("PlayerGui")

local vps = Camera.ViewportSize
local autoScale = 1
if vps.X<360 then autoScale=0.72 elseif vps.X<420 then autoScale=0.82 elseif vps.X<500 then autoScale=0.92 end

local main = Instance.new("Frame", gui)
main.Name="MainFrame"; main.Size=UDim2.fromOffset(360,520); main.Position=UDim2.fromOffset(30,70)
main.BackgroundColor3=P.bg; main.BackgroundTransparency=C.HudOpacity
main.BorderSizePixel=0; main.Active=true; main.ClipsDescendants=true
Instance.new("UICorner", main).CornerRadius=UDim.new(0,16)
local bgGrad = Instance.new("UIGradient", main)
bgGrad.Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(40,20,45)),ColorSequenceKeypoint.new(1,Color3.fromRGB(20,10,28))})
bgGrad.Rotation = 45
local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color=P.pink; mainStroke.Thickness=1.8; mainStroke.Transparency=0.2
local sg = Instance.new("UIGradient", mainStroke)
sg.Color = ColorSequence.new({ColorSequenceKeypoint.new(0,P.pink),ColorSequenceKeypoint.new(1,P.lav)})
sg.Rotation = 45
local uiScaleObj = Instance.new("UIScale", main); uiScaleObj.Scale = autoScale * C.HudScale

local header = Instance.new("Frame", main)
header.Size=UDim2.new(1,0,0,52); header.BackgroundColor3=P.panel; header.BorderSizePixel=0; header.Active=true
header.Parent=main; Instance.new("UICorner", header).CornerRadius=UDim.new(0,16)

local heartIcon = Instance.new("TextLabel", header)
heartIcon.Size=UDim2.fromOffset(24,24); heartIcon.Position=UDim2.fromOffset(12,14)
heartIcon.BackgroundTransparency=1; heartIcon.Text="♡"; heartIcon.TextColor3=P.pink
heartIcon.Font=Enum.Font.GothamBlack; heartIcon.TextSize=20
task.spawn(function() while gui.Parent do
    Tween:Create(heartIcon, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {TextSize=24}):Play(); task.wait(0.8)
end end)

local title = Instance.new("TextLabel", header)
title.Size=UDim2.new(1,-140,0,26); title.Position=UDim2.fromOffset(40,6); title.BackgroundTransparency=1
title.Text="✿ femstrike ✿"; title.TextColor3=P.pink; title.Font=Enum.Font.GothamBlack; title.TextSize=18; title.TextXAlignment=Enum.TextXAlignment.Left

local subtitle = Instance.new("TextLabel", header)
subtitle.Size=UDim2.new(1,-140,0,16); subtitle.Position=UDim2.fromOffset(40,30); subtitle.BackgroundTransparency=1
subtitle.Text="astolfo's blessing ♡ · "..currentPreset; subtitle.TextColor3=P.dim; subtitle.Font=Enum.Font.Gotham; subtitle.TextSize=10; subtitle.TextXAlignment=Enum.TextXAlignment.Left
_G.FEM_updSub = function() subtitle.Text = "astolfo's blessing ♡ · "..currentPreset end

-- Кнопки управления (Свернуть и Закрыть)
local minBtn = Instance.new("TextButton", header)
minBtn.Size=UDim2.fromOffset(30,30); minBtn.Position=UDim2.new(1,-74,0.5,-15); minBtn.BackgroundColor3=P.panel2
minBtn.Text="-"; minBtn.TextColor3=P.pink; minBtn.Font=Enum.Font.GothamBlack; minBtn.TextSize=20; minBtn.BorderSizePixel=0
Instance.new("UICorner", minBtn).CornerRadius=UDim.new(1,0)

local closeBtn = Instance.new("TextButton", header)
closeBtn.Size=UDim2.fromOffset(30,30); closeBtn.Position=UDim2.new(1,-38,0.5,-15); closeBtn.BackgroundColor3=P.panel2
closeBtn.Text="✕"; closeBtn.TextColor3=P.pink; closeBtn.Font=Enum.Font.GothamBlack; closeBtn.TextSize=16; closeBtn.BorderSizePixel=0
Instance.new("UICorner", closeBtn).CornerRadius=UDim.new(1,0)

-- Полоска (Ribbon) сверху экрана
local ribbon = Instance.new("TextButton", gui)
ribbon.Size = UDim2.fromOffset(320, 36)
ribbon.Position = UDim2.new(0.5, -160, 0, 10)
ribbon.BackgroundColor3 = P.bg
ribbon.BackgroundTransparency = 0.05
ribbon.Text = ""
ribbon.AutoButtonColor = false
ribbon.Visible = false
ribbon.Active = true

Instance.new("UICorner", ribbon).CornerRadius = UDim.new(1, 0)
local rStroke = Instance.new("UIStroke", ribbon)
rStroke.Color = P.pink
rStroke.Thickness = 1.5
rStroke.Transparency = 0.2

local rTitle = Instance.new("TextLabel", ribbon)
rTitle.Size = UDim2.new(0.5, 0, 1, 0); rTitle.Position = UDim2.new(0, 15, 0, 0)
rTitle.BackgroundTransparency = 1
rTitle.Text = "✿ femstrike ✿"
rTitle.TextColor3 = P.pink
rTitle.Font = Enum.Font.GothamBlack
rTitle.TextSize = 14
rTitle.TextXAlignment = Enum.TextXAlignment.Left

local rStats = Instance.new("TextLabel", ribbon)
rStats.Size = UDim2.new(0.5, -15, 1, 0); rStats.Position = UDim2.new(0.5, 0, 0, 0)
rStats.BackgroundTransparency = 1
rStats.Text = "60 fps | 20 ms"
rStats.TextColor3 = P.dim
rStats.Font = Enum.Font.Code
rStats.TextSize = 13
rStats.TextXAlignment = Enum.TextXAlignment.Right

-- Перетаскивание для полоски
local rDragStart, rStartPos, rDragging = nil, nil, false
ribbon.InputBegan:Connect(function(i) 
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then 
        rDragging=true; rDragStart=i.Position; rStartPos=ribbon.Position 
    end 
end)
UIS.InputChanged:Connect(function(i) 
    if rDragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
        local d = i.Position - rDragStart
        ribbon.Position = UDim2.new(rStartPos.X.Scale, rStartPos.X.Offset+d.X, rStartPos.Y.Scale, rStartPos.Y.Offset+d.Y)
    end 
end)
UIS.InputEnded:Connect(function(i) 
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then rDragging=false end 
end)

-- Логика кнопок
minBtn.MouseButton1Click:Connect(function()
    main.Visible = false
    ribbon.Visible = true
end)

ribbon.MouseButton1Click:Connect(function()
    if not rDragging then 
        main.Visible = true
        ribbon.Visible = false
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    if getgenv().FEMSTRIKE_CLEANUP then getgenv().FEMSTRIKE_CLEANUP() end
end)

local dragStart, startPos, dragging = nil, nil, false
local function setupDrag(frame, dragArea)
    dragArea.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true; dragStart=i.Position; startPos=frame.Position end end)
    UIS.InputChanged:Connect(function(i) if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
        local d = i.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset+d.X, startPos.Y.Scale, startPos.Y.Offset+d.Y)
    end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end end)
end
setupDrag(main, header)

local radarContainer = Instance.new("Frame", gui)
radarContainer.Name = "RadarContainer"
radarContainer.Size = UDim2.fromOffset(170, 170)
radarContainer.Position = UDim2.new(1, -190, 1, -200)
radarContainer.BackgroundColor3 = Color3.fromRGB(15, 10, 22)
radarContainer.BackgroundTransparency = 0.25
radarContainer.BorderSizePixel = 0
radarContainer.Visible = false
Instance.new("UICorner", radarContainer).CornerRadius = UDim.new(1, 0)
local radarStroke = Instance.new("UIStroke", radarContainer)
radarStroke.Color = PINK; radarStroke.Thickness = 2; radarStroke.Transparency = 0.3

local radarTitle = Instance.new("TextLabel", radarContainer)
radarTitle.Size = UDim2.new(1, 0, 0, 18); radarTitle.Position = UDim2.fromOffset(0, -20)
radarTitle.BackgroundTransparency = 1; radarTitle.Text = "✿ radar"; radarTitle.TextColor3 = PINK
radarTitle.Font = Enum.Font.GothamBlack; radarTitle.TextSize = 11

local radarScan = Instance.new("Frame", radarContainer)
radarScan.Size = UDim2.fromOffset(2, 85); radarScan.Position = UDim2.new(0.5, -1, 0.5, -85)
radarScan.BackgroundColor3 = PINK; radarScan.BorderSizePixel = 0; radarScan.BackgroundTransparency = 0.6
radarScan.AnchorPoint = Vector2.new(0.5, 1)
radarScan.ZIndex = 2

local selfDot = Instance.new("Frame", radarContainer)
selfDot.Size = UDim2.fromOffset(10, 10); selfDot.Position = UDim2.new(0.5, -5, 0.5, -5)
selfDot.BackgroundColor3 = PINK; selfDot.BorderSizePixel = 0; selfDot.ZIndex = 3
Instance.new("UICorner", selfDot).CornerRadius = UDim.new(1,0)

local function updateRadar()
    if not C.Radar then return end
    radarContainer.Visible = true
    local char = LP.Character; if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    local myPos = hrp.Position
    local camLook = Camera.CFrame.LookVector
    local camAngle = math.atan2(camLook.X, camLook.Z)
    local radarRange = C.RadarRange
    local radarSize = 170
    local radarRadius = 80
    local centerPx = radarSize / 2
    local seen = {}
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and isEnemy(pl) and pl.Character then
            local ehrp = pl.Character:FindFirstChild("HumanoidRootPart")
            if ehrp then
                seen[pl] = true
                local dx = ehrp.Position.X - myPos.X
                local dz = ehrp.Position.Z - myPos.Z
                local dist = math.sqrt(dx*dx + dz*dz)
                local angle = math.atan2(dx, dz)
                local relAngle = angle - camAngle
                local px = centerPx + (dist / radarRange) * radarRadius * math.sin(relAngle)
                local py = centerPx - (dist / radarRange) * radarRadius * math.cos(relAngle)
                if not radarDots[pl] then
                    local dot = Instance.new("Frame", radarContainer)
                    dot.Size = UDim2.fromOffset(8, 8); dot.BorderSizePixel = 0
                    dot.BackgroundColor3 = Color3.fromRGB(255, 100, 140); dot.ZIndex = 2
                    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
                    radarDots[pl] = dot
                end
                local dot = radarDots[pl]
                local cx, cy = px - centerPx, py - centerPx
                if math.sqrt(cx*cx + cy*cy) <= radarRadius then
                    dot.Visible = true; dot.Position = UDim2.fromOffset(px - 4, py - 4)
                else dot.Visible = false end
            end
        end
    end
    for pl, dot in pairs(radarDots) do if not seen[pl] then dot.Visible = false end end
end

local tabBar = Instance.new("Frame", main)
tabBar.Size=UDim2.new(1,-20,0,36); tabBar.Position=UDim2.fromOffset(10,58); tabBar.BackgroundColor3=P.panel
tabBar.BorderSizePixel=0; Instance.new("UICorner", tabBar).CornerRadius=UDim.new(0,10)

local scroll = Instance.new("ScrollingFrame", main)
scroll.Size=UDim2.new(1,-20,1,-114); scroll.Position=UDim2.fromOffset(10,102)
scroll.BackgroundTransparency=1; scroll.ScrollBarThickness=3; scroll.ScrollBarImageColor3=P.pink
scroll.CanvasSize=UDim2.new(0,0,0,0); scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y

local function clearTab()
    if previewRefs then previewRefs.active = false end
    for _, ch in ipairs(scroll:GetChildren()) do if ch:IsA("GuiObject") then ch:Destroy() end end
    uiRefs = { toggles = {}, sliders = {}, binds = {} }
    previewRefs = nil
    scroll.CanvasPosition = Vector2.new(0, 0)
end

local function createToggle(text, yPos, getState, setState, bindKey, cb)
    local btn = Instance.new("TextButton", scroll)
    btn.Size=UDim2.new(1,0,0,40); btn.Position=UDim2.fromOffset(0,yPos); btn.BackgroundColor3=P.panel
    btn.BorderSizePixel=0; btn.Text=""; btn.AutoButtonColor=false
    Instance.new("UICorner", btn).CornerRadius=UDim.new(0,10)
    local lbl = Instance.new("TextLabel", btn)
    lbl.Size=UDim2.new(0.5,0,1,0); lbl.Position=UDim2.fromOffset(14,0); lbl.BackgroundTransparency=1
    lbl.Text="♡ "..text; lbl.TextColor3=P.text; lbl.Font=Enum.Font.GothamBold; lbl.TextSize=12; lbl.TextXAlignment=Enum.TextXAlignment.Left
    if bindKey then
        local bb = Instance.new("TextButton", btn)
        bb.Size=UDim2.fromOffset(46,24); bb.Position=UDim2.new(1,-110,0.5,-12); bb.BackgroundColor3=P.off
        bb.Text = Binds[bindKey] and Binds[bindKey].Name or "—"; bb.TextColor3=P.text
        bb.Font=Enum.Font.GothamBold; bb.TextSize=10; bb.BorderSizePixel=0
        Instance.new("UICorner", bb).CornerRadius=UDim.new(0,6)
        uiRefs.binds[bindKey] = bb
        bb.MouseButton1Click:Connect(function() listeningBind = bindKey; bb.Text = "..."; bb.BackgroundColor3 = P.pink end)
    end
    local ind = Instance.new("Frame", btn)
    ind.Size=UDim2.fromOffset(42,22); ind.Position=UDim2.new(1,-54,0.5,-11)
    ind.BackgroundColor3 = getState() and P.pink or P.off; ind.BorderSizePixel=0
    Instance.new("UICorner", ind).CornerRadius=UDim.new(1,0)
    local dot = Instance.new("Frame", ind)
    dot.Size=UDim2.fromOffset(16,16)
    dot.Position = getState() and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8)
    dot.BackgroundColor3=Color3.new(1,1,1); Instance.new("UICorner", dot).CornerRadius=UDim.new(1,0)
    table.insert(uiRefs.toggles, {ind=ind, dot=dot, get=getState})
    btn.MouseButton1Click:Connect(function()
        local ns = not getState(); setState(ns)
        Tween:Create(ind, TweenInfo.new(0.15), {BackgroundColor3=ns and P.pink or P.off}):Play()
        Tween:Create(dot, TweenInfo.new(0.15), {Position=ns and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8)}):Play()
        if cb then safeCall(cb, ns) end
    end)
end

local function createSlider(text, yPos, min, max, getVal, setVal, cb)
    local fr = Instance.new("Frame", scroll)
    fr.Size=UDim2.new(1,0,0,50); fr.Position=UDim2.fromOffset(0,yPos); fr.BackgroundColor3=P.panel
    fr.BorderSizePixel=0; Instance.new("UICorner", fr).CornerRadius=UDim.new(0,10)
    local lbl = Instance.new("TextLabel", fr)
    lbl.Size=UDim2.new(1,-20,0,20); lbl.Position=UDim2.fromOffset(14,6); lbl.BackgroundTransparency=1
    lbl.Text="✿ "..text..": "..tostring(math.floor(getVal())); lbl.TextColor3=P.text
    lbl.Font=Enum.Font.GothamBold; lbl.TextSize=11; lbl.TextXAlignment=Enum.TextXAlignment.Left
    local trk = Instance.new("Frame", fr)
    trk.Size=UDim2.new(1,-28,0,5); trk.Position=UDim2.fromOffset(14,32); trk.BackgroundColor3=P.off; trk.BorderSizePixel=0
    Instance.new("UICorner", trk).CornerRadius=UDim.new(1,0)
    local fil = Instance.new("Frame", trk)
    local rel = math.clamp((getVal()-min)/(max-min), 0, 1)
    fil.Size=UDim2.new(rel,0,1,0); fil.BackgroundColor3=P.pink; fil.BorderSizePixel=0
    Instance.new("UICorner", fil).CornerRadius=UDim.new(1,0)
    local hb = Instance.new("TextButton", fr)
    hb.Size=UDim2.new(1,0,0,34); hb.Position=UDim2.fromOffset(0,20); hb.BackgroundTransparency=1; hb.Text=""
    table.insert(uiRefs.sliders, {fill=fil, label=lbl, get=getVal, min=min, max=max, prefix=text})
    local drg = false
    local function upd(i)
        local rx = math.clamp((i.Position.X - trk.AbsolutePosition.X)/trk.AbsoluteSize.X, 0, 1)
        fil.Size = UDim2.new(rx,0,1,0)
        local v = min + rx*(max-min); setVal(v); lbl.Text = "✿ "..text..": "..tostring(math.floor(v))
        if cb then safeCall(cb) end
    end
    hb.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drg=true; upd(i) end end)
    UIS.InputChanged:Connect(function(i) if drg and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then upd(i) end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drg=false end end)
end

local function createButton(text, yPos, onClick, color)
    local b = Instance.new("TextButton", scroll)
    b.Size=UDim2.new(1,0,0,38); b.Position=UDim2.fromOffset(0,yPos); b.BackgroundColor3=color or P.panel
    b.BorderSizePixel=0; b.Text=text; b.TextColor3=P.text; b.Font=Enum.Font.GothamBold; b.TextSize=13; b.AutoButtonColor=false
    Instance.new("UICorner", b).CornerRadius=UDim.new(0,10)
    b.MouseButton1Click:Connect(function() safeCall(onClick) end)
end

local function createHeader(text, yPos)
    local lbl = Instance.new("TextLabel", scroll)
    lbl.Size=UDim2.new(1,0,0,22); lbl.Position=UDim2.fromOffset(0,yPos); lbl.BackgroundTransparency=1
    lbl.Text="♡ "..text.." ♡"; lbl.TextColor3=P.lav; lbl.Font=Enum.Font.GothamBlack; lbl.TextSize=10
    lbl.TextXAlignment=Enum.TextXAlignment.Left
end

local function createColorPicker(title, yPos, colorKey, cb)
    local base = C[colorKey]
    local r, g, b = math.floor(base.R*255), math.floor(base.G*255), math.floor(base.B*255)
    local container = Instance.new("Frame", scroll)
    container.Size = UDim2.new(1, 0, 0, 132)
    container.Position = UDim2.fromOffset(0, yPos)
    container.BackgroundColor3 = P.panel; container.BorderSizePixel = 0
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 10)
    local ttl = Instance.new("TextLabel", container)
    ttl.Size = UDim2.new(1, -70, 0, 22); ttl.Position = UDim2.fromOffset(14, 6)
    ttl.BackgroundTransparency = 1; ttl.Text = "✿ " .. title
    ttl.TextColor3 = P.text; ttl.Font = Enum.Font.GothamBold; ttl.TextSize = 12
    ttl.TextXAlignment = Enum.TextXAlignment.Left
    local preview = Instance.new("Frame", container)
    preview.Size = UDim2.fromOffset(40, 40); preview.Position = UDim2.new(1, -54, 0, 6)
    preview.BackgroundColor3 = base; preview.BorderSizePixel = 0
    Instance.new("UICorner", preview).CornerRadius = UDim.new(0, 8)
    local ps = Instance.new("UIStroke", preview); ps.Color = Color3.new(1,1,1); ps.Thickness = 1.5
    local function updColor()
        local col = Color3.fromRGB(r, g, b)
        C[colorKey] = col; preview.BackgroundColor3 = col
        if cb then safeCall(cb) end
    end
    local channels = {
        { name="R", val=r, y=32, color=Color3.fromRGB(255,90,90), set=function(v) r=v end },
        { name="G", val=g, y=64, color=Color3.fromRGB(90,255,90), set=function(v) g=v end },
        { name="B", val=b, y=96, color=Color3.fromRGB(90,140,255), set=function(v) b=v end },
    }
    for _, ch in ipairs(channels) do
        local row = Instance.new("Frame", container)
        row.Size = UDim2.new(1, -20, 0, 26); row.Position = UDim2.fromOffset(10, ch.y)
        row.BackgroundTransparency = 1
        local lbl = Instance.new("TextLabel", row)
        lbl.Size = UDim2.fromOffset(18, 20); lbl.BackgroundTransparency = 1
        lbl.Text = ch.name; lbl.TextColor3 = ch.color; lbl.Font = Enum.Font.GothamBlack; lbl.TextSize = 12
        local vlbl = Instance.new("TextLabel", row)
        vlbl.Size = UDim2.fromOffset(34, 20); vlbl.Position = UDim2.new(1, -36, 0, 0)
        vlbl.BackgroundTransparency = 1; vlbl.Text = tostring(ch.val)
        vlbl.TextColor3 = P.text; vlbl.Font = Enum.Font.Gotham; vlbl.TextSize = 10
        local track = Instance.new("Frame", row)
        track.Size = UDim2.new(1, -70, 0, 5); track.Position = UDim2.fromOffset(24, 8)
        track.BackgroundColor3 = P.off; track.BorderSizePixel = 0
        Instance.new("UICorner", track).CornerRadius = UDim.new(1,0)
        local fill = Instance.new("Frame", track)
        fill.Size = UDim2.new(ch.val/255, 0, 1, 0); fill.BackgroundColor3 = ch.color; fill.BorderSizePixel = 0
        Instance.new("UICorner", fill).CornerRadius = UDim.new(1,0)
        local hb = Instance.new("TextButton", row)
        hb.Size = UDim2.new(1, -70, 0, 20); hb.Position = UDim2.fromOffset(24, 0)
        hb.BackgroundTransparency = 1; hb.Text = ""
        local drg = false
        local function upd(i)
            local rx = math.clamp((i.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
            local v = math.floor(rx * 255); ch.set(v)
            fill.Size = UDim2.new(rx, 0, 1, 0); vlbl.Text = tostring(v); updColor()
        end
        hb.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drg=true; upd(i) end end)
        UIS.InputChanged:Connect(function(i) if drg and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then upd(i) end end)
        UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drg=false end end)
    end
    return container
end

local function buildPreview()
    local container = Instance.new("Frame", scroll)
    container.Size=UDim2.new(1,0,0,240); container.Position=UDim2.fromOffset(0,0)
    container.BackgroundColor3=Color3.fromRGB(15,10,20); container.BorderSizePixel=0; container.ClipsDescendants=true
    Instance.new("UICorner", container).CornerRadius=UDim.new(0,12)
    local cs = Instance.new("UIStroke", container); cs.Color=P.pink; cs.Thickness=1; cs.Transparency=0.5
    local cf = Instance.new("Frame", container); cf.Size=UDim2.fromScale(1,1); cf.BackgroundTransparency=1
    local hair = Instance.new("Frame", cf); hair.Size=UDim2.fromOffset(52,56); hair.Position=UDim2.fromOffset(124,20)
    hair.BackgroundColor3=Color3.fromRGB(255,160,195); hair.BorderSizePixel=0; hair.ZIndex=1
    Instance.new("UICorner", hair).CornerRadius=UDim.new(1,0)
    local hd = Instance.new("Frame", cf); hd.Size=UDim2.fromOffset(40,40); hd.Position=UDim2.fromOffset(130,28)
    hd.BackgroundColor3=Color3.fromRGB(255,225,210); hd.BorderSizePixel=0; hd.ZIndex=2
    Instance.new("UICorner", hd).CornerRadius=UDim.new(1,0)
    local torso = Instance.new("Frame", cf); torso.Size=UDim2.fromOffset(50,60); torso.Position=UDim2.fromOffset(125,68)
    torso.BackgroundColor3=Color3.fromRGB(255,250,255); torso.BorderSizePixel=0; torso.ZIndex=1
    Instance.new("UICorner", torso).CornerRadius=UDim.new(0,8)
    local la = Instance.new("Frame", cf); la.Size=UDim2.fromOffset(16,55); la.Position=UDim2.fromOffset(107,68)
    la.BackgroundColor3=Color3.fromRGB(255,250,255); la.BorderSizePixel=0; la.ZIndex=1
    Instance.new("UICorner", la).CornerRadius=UDim.new(0,6)
    local ra = la:Clone(); ra.Position=UDim2.fromOffset(177,68); ra.Parent=cf
    local ll = Instance.new("Frame", cf); ll.Size=UDim2.fromOffset(22,58); ll.Position=UDim2.fromOffset(127,130)
    ll.BackgroundColor3=Color3.fromRGB(255,160,195); ll.BorderSizePixel=0; ll.ZIndex=1
    Instance.new("UICorner", ll).CornerRadius=UDim.new(0,6)
    local rl = ll:Clone(); rl.Position=UDim2.fromOffset(151,130); rl.Parent=cf
    local box = Instance.new("Frame", container); box.BackgroundTransparency=1; box.BorderSizePixel=0; box.ZIndex=5
    local boxStroke = Instance.new("UIStroke", box); boxStroke.Thickness=1.5; boxStroke.Color=PINK
    local nameLbl = Instance.new("TextLabel", container); nameLbl.BackgroundTransparency=1
    nameLbl.Text="♡ Astolfo"; nameLbl.TextColor3=Color3.new(1,1,1); nameLbl.Font=Enum.Font.GothamBold
    nameLbl.TextSize=14; nameLbl.ZIndex=6
    local distLbl = Instance.new("TextLabel", container); distLbl.BackgroundTransparency=1
    distLbl.Text="✿ 25m"; distLbl.TextColor3=Color3.fromRGB(255,220,240); distLbl.Font=Enum.Font.Gotham
    distLbl.TextSize=11; distLbl.ZIndex=6
    local hpBg = Instance.new("Frame", container); hpBg.BackgroundColor3=Color3.fromRGB(40,25,40); hpBg.BorderSizePixel=0; hpBg.ZIndex=6
    local hpFg = Instance.new("Frame", container); hpFg.BackgroundColor3=Color3.fromRGB(255,150,200); hpFg.BorderSizePixel=0; hpFg.ZIndex=7
    local tracer = Instance.new("Frame", container); tracer.BackgroundColor3=PINK; tracer.BorderSizePixel=0; tracer.ZIndex=5
    local skel = {}; for i=1,6 do
        local s = Instance.new("Frame", container); s.BackgroundColor3=LAV; s.BorderSizePixel=0; s.ZIndex=8
        s.AnchorPoint=Vector2.new(0,0.5); skel[i]=s
    end
    local jt = {
        head=Vector2.new(150,28), neck=Vector2.new(150,68), chest=Vector2.new(150,98), hip=Vector2.new(150,128),
        lShoulder=Vector2.new(115,68), rShoulder=Vector2.new(185,68),
        lHip=Vector2.new(138,128), rHip=Vector2.new(162,128),
    }
    local lm = {
        {jt.head,jt.chest},{jt.chest,jt.hip},{jt.chest,jt.lShoulder},{jt.chest,jt.rShoulder},{jt.hip,jt.lHip},{jt.hip,jt.rHip},
    }
    local thisRefs = { active=true, container=container, box=box, boxStroke=boxStroke, name=nameLbl, dist=distLbl,
        hpBg=hpBg, hpFg=hpFg, tracer=tracer, skel=skel, lineMap=lm, character=cf,
        hair=hair, torso=torso, la=la, ra=ra, ll=ll, rl=rl }
    previewRefs = thisRefs
    
    task.spawn(function()
        while thisRefs.active and gui.Parent do
            local pr = thisRefs
            if pr and pr.active then
                local boxLeft, boxTop, boxW, boxH = 105, 20, 90, 168
                pr.box.Visible = C.ESP and C.ESPBox
                if pr.box.Visible then
                    pr.box.Position = UDim2.fromOffset(boxLeft, boxTop); pr.box.Size = UDim2.fromOffset(boxW, boxH)
                    pr.box.BackgroundTransparency = C.ESPBoxFilled and 0.6 or 1
                    pr.box.BackgroundColor3 = C.ESPBoxColor
                    pr.boxStroke.Color = C.ESPBoxColor; pr.boxStroke.Thickness = C.ESPBoxThickness; pr.boxStroke.Transparency = 0
                end
                pr.name.Visible = C.ESP and C.ESPName
                if pr.name.Visible then
                    pr.name.Size = UDim2.fromOffset(boxW+20, 18); pr.name.Position = UDim2.fromOffset(boxLeft-10, boxTop-22)
                end
                pr.dist.Visible = C.ESP and C.ESPDistance and C.ESPNameShowDistance
                if pr.dist.Visible then
                    pr.dist.Size = UDim2.fromOffset(boxW+20, 14); pr.dist.Position = UDim2.fromOffset(boxLeft-10, boxTop-8)
                end
                pr.hpBg.Visible = C.ESP and C.ESPHealth; pr.hpFg.Visible = C.ESP and C.ESPHealth
                if pr.hpBg.Visible then
                    local hpX = (C.ESPHealthPos=="Left") and (boxLeft-8) or (boxLeft+boxW+4)
                    pr.hpBg.Size=UDim2.fromOffset(4, boxH); pr.hpBg.Position=UDim2.fromOffset(hpX, boxTop)
                    pr.hpFg.Size=UDim2.fromOffset(4, boxH*0.6); pr.hpFg.Position=UDim2.fromOffset(hpX, boxTop+boxH*0.4)
                end
                pr.tracer.Visible = C.ESP and C.ESPTracer
                if pr.tracer.Visible then
                    local fromY = (C.ESPTracerStyle=="Bottom") and 240 or 0
                    local len = math.abs(boxTop - fromY)
                    pr.tracer.Size = UDim2.fromOffset(1.5, len)
                    pr.tracer.Position = UDim2.fromOffset(150, math.max(fromY, boxTop))
                    if fromY == 0 then pr.tracer.AnchorPoint = Vector2.new(0.5, 0)
                    else pr.tracer.AnchorPoint = Vector2.new(0.5, 1) end
                    pr.tracer.BackgroundColor3 = C.ESPBoxColor; pr.tracer.Rotation = 0
                end
                for i, line in ipairs(pr.skel) do
                    if C.ESP and C.ESPSkeleton and pr.lineMap[i] then
                        local a, b = pr.lineMap[i][1], pr.lineMap[i][2]
                        local dx, dy = b.X-a.X, b.Y-a.Y
                        local len = math.sqrt(dx*dx + dy*dy)
                        line.Visible = true; line.Position = UDim2.fromOffset(a.X, a.Y)
                        line.Size = UDim2.fromOffset(len, 1.5)
                        line.Rotation = math.deg(math.atan2(dy, dx))
                        line.BackgroundColor3 = C.ESPSkeletonColor
                    else line.Visible = false end
                end
                if pr.hair then pr.hair.BackgroundColor3 = C.HandColorEnabled and C.HandColor or Color3.fromRGB(255,160,195) end
                if pr.torso then pr.torso.BackgroundColor3 = C.WeaponColorEnabled and C.WeaponColor or Color3.fromRGB(255,250,255) end
                if pr.la then pr.la.BackgroundColor3 = C.HandColorEnabled and C.HandColor or Color3.fromRGB(255,250,255) end
                if pr.ra then pr.ra.BackgroundColor3 = C.HandColorEnabled and C.HandColor or Color3.fromRGB(255,250,255) end
                if pr.ll then pr.ll.BackgroundColor3 = C.HandColorEnabled and C.HandColor or Color3.fromRGB(255,160,195) end
                if pr.rl then pr.rl.BackgroundColor3 = C.HandColorEnabled and C.HandColor or Color3.fromRGB(255,160,195) end
            end
            task.wait(0.05)
        end
    end)
    return container
end

local function buildSkinsTab()
    local skinsData = getSkinsData()
    if #skinsData == 0 then
        local lbl = Instance.new("TextLabel", scroll)
        lbl.Size = UDim2.new(1, -20, 0, 80); lbl.Position = UDim2.fromOffset(10, 20)
        lbl.BackgroundColor3 = P.panel; lbl.BorderSizePixel = 0
        lbl.Text = "Не удалось загрузить скины.\nПапка ReplicatedStorage.Assets.Skins не найдена."
        lbl.TextColor3 = P.dim; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 13; lbl.TextWrapped = true
        Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 10)
        return
    end

    local weaponList = Instance.new("ScrollingFrame", scroll)
    weaponList.Size = UDim2.new(1, 0, 0, 90)
    weaponList.Position = UDim2.fromOffset(0, 0)
    weaponList.BackgroundColor3 = P.panel; weaponList.BorderSizePixel = 0
    weaponList.ScrollBarThickness = 3; weaponList.ScrollBarImageColor3 = P.pink
    weaponList.CanvasSize = UDim2.new(0, 0, 0, 0); weaponList.AutomaticCanvasSize = Enum.AutomaticSize.X
    weaponList.ScrollingDirection = Enum.ScrollingDirection.X
    Instance.new("UICorner", weaponList).CornerRadius = UDim.new(0, 10)

    local skinListContainer = Instance.new("ScrollingFrame", scroll)
    skinListContainer.Size = UDim2.new(1, 0, 1, -100)
    skinListContainer.Position = UDim2.fromOffset(0, 100)
    skinListContainer.BackgroundTransparency = 1
    skinListContainer.ScrollBarThickness = 3; skinListContainer.ScrollBarImageColor3 = P.pink
    skinListContainer.CanvasSize = UDim2.new(0, 0, 0, 0); skinListContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y

    local weaponButtons = {}
    
    local function refreshSkinList(categoryName)
        for _, ch in ipairs(skinListContainer:GetChildren()) do
            if ch:IsA("GuiObject") then ch:Destroy() end
        end
        
        local weaponData = nil
        for _, d in ipairs(skinsData) do
            if d.name == categoryName then weaponData = d; break end
        end
        if not weaponData then return end
        
        local y = 0
        for _, skin in ipairs(weaponData.skins) do
            local btn = Instance.new("TextButton", skinListContainer)
            btn.Size = UDim2.new(1, -4, 0, 44); btn.Position = UDim2.fromOffset(0, y)
            btn.BackgroundColor3 = P.panel; btn.BorderSizePixel = 0
            btn.Text = "  " .. skin.Name
            btn.TextColor3 = P.text; btn.Font = Enum.Font.GothamBold; btn.TextSize = 13
            btn.TextXAlignment = Enum.TextXAlignment.Left; btn.AutoButtonColor = false
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
            btn.MouseButton1Click:Connect(function()
                if not C.SkinChangerEnabled then C.SkinChangerEnabled = true end
                local ok = applySkinToCurrentWeapon(skin)
                if ok then
                    btn.BackgroundColor3 = P.pink
                    task.delay(0.3, function() if btn and btn.Parent then btn.BackgroundColor3 = P.panel end end)
                end
            end)
            y = y + 48
        end
        skinListContainer.CanvasSize = UDim2.new(0, 0, 0, y)
    end

    for i, data in ipairs(skinsData) do
        local btn = Instance.new("TextButton", weaponList)
        btn.Size = UDim2.new(0, 100, 0, 80); btn.Position = UDim2.fromOffset((i-1)*104, 5)
        btn.BackgroundColor3 = P.panel; btn.BorderSizePixel = 0
        btn.Text = data.name; btn.TextColor3 = P.text; btn.Font = Enum.Font.GothamBold; btn.TextSize = 12
        btn.TextWrapped = true; btn.AutoButtonColor = false
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
        weaponButtons[data.name] = btn
        btn.MouseButton1Click:Connect(function()
            for _, b in pairs(weaponButtons) do b.BackgroundColor3 = P.panel end
            btn.BackgroundColor3 = P.pink
            currentWeaponFilter = data.name
            refreshSkinList(data.name)
        end)
    end

    if #skinsData > 0 then
        currentWeaponFilter = skinsData[1].name
        weaponButtons[currentWeaponFilter].BackgroundColor3 = P.pink
        refreshSkinList(currentWeaponFilter)
    end
end

local buildAimTab, buildVisualsTab, buildMiscTab, buildConfigTab

function buildAimTab()
    createToggle("Silent Aim", 0, function() return C.Silent end,
        function(v) C.Silent=v; currentPreset="Custom"; if v then installSilentHook() else uninstallSilentHook() end end, "Silent")
    createToggle("Aimbot (RMB/Mobile Toggle)", 44, function() return C.Aimbot end, function(v) C.Aimbot=v; currentPreset="Custom" end, "Aimbot")
    createToggle("Triggerbot", 88, function() return C.Trigger end, function(v) C.Trigger=v; currentPreset="Custom" end, "Trigger")
    createSlider("Silent FOV", 136, 20, 600, function() return C.SilentFOV end, function(v) C.SilentFOV=v; currentPreset="Custom" end)
    createSlider("Aim FOV", 194, 20, 600, function() return C.AimFOV end, function(v) C.AimFOV=v; currentPreset="Custom" end)
    createSlider("Aim Smooth", 252, 0.02, 1.0, function() return C.AimSmooth end, function(v) C.AimSmooth=v; currentPreset="Custom" end)
    createSlider("Prediction", 310, 0, 0.5, function() return C.SilentPredict end, function(v) C.SilentPredict=v; C.AimPredict=v; currentPreset="Custom" end)
    createSlider("Trigger Delay", 368, 0.01, 0.3, function() return C.TriggerDelay end, function(v) C.TriggerDelay=v; currentPreset="Custom" end)
end

function buildVisualsTab()
    buildPreview()
    local y = 250
    createHeader("RADAR", y); y = y + 26
    createToggle("Radar Hack", y, function() return C.Radar end, function(v) C.Radar=v; currentPreset="Custom"; radarContainer.Visible=v end, "Radar"); y = y + 44
    createSlider("Radar Range", y, 50, 500, function() return C.RadarRange end, function(v) C.RadarRange=v; currentPreset="Custom" end); y = y + 54
    createHeader("ESP", y); y = y + 26
    createToggle("ESP Master", y, function() return C.ESP end, function(v) C.ESP=v; currentPreset="Custom" end, "ESP"); y = y + 44
    createToggle("ESP Box", y, function() return C.ESPBox end, function(v) C.ESPBox=v; currentPreset="Custom" end); y = y + 44
    createToggle("Filled Box", y, function() return C.ESPBoxFilled end, function(v) C.ESPBoxFilled=v; currentPreset="Custom" end); y = y + 44
    createColorPicker("ESP Box Color", y, "ESPBoxColor", function() currentPreset="Custom" end); y = y + 138
    createSlider("Box Thickness", y, 0.5, 4, function() return C.ESPBoxThickness end, function(v) C.ESPBoxThickness=v; currentPreset="Custom" end); y = y + 54
    createToggle("ESP Name", y, function() return C.ESPName end, function(v) C.ESPName=v; currentPreset="Custom" end); y = y + 44
    createToggle("Name + Distance", y, function() return C.ESPNameShowDistance end, function(v) C.ESPNameShowDistance=v; currentPreset="Custom" end); y = y + 44
    createToggle("ESP Health", y, function() return C.ESPHealth end, function(v) C.ESPHealth=v; currentPreset="Custom" end); y = y + 44
    createButton("♡ HP Pos: "..C.ESPHealthPos, y, function()
        C.ESPHealthPos = (C.ESPHealthPos=="Left") and "Right" or "Left"; currentPreset="Custom"; clearTab(); buildVisualsTab()
    end, P.panel2); y = y + 44
    createToggle("ESP Skeleton", y, function() return C.ESPSkeleton end, function(v) C.ESPSkeleton=v; currentPreset="Custom" end); y = y + 44
    createColorPicker("Skeleton Color", y, "ESPSkeletonColor", function() currentPreset="Custom" end); y = y + 138
    createToggle("ESP Tracer", y, function() return C.ESPTracer end, function(v) C.ESPTracer=v; currentPreset="Custom" end); y = y + 44
    createButton("✿ Tracer: "..C.ESPTracerStyle, y, function()
        C.ESPTracerStyle = (C.ESPTracerStyle=="Bottom") and "Top" or "Bottom"; currentPreset="Custom"; clearTab(); buildVisualsTab()
    end, P.panel2); y = y + 44
    createToggle("FOV Circle", y, function() return C.FOVCircle end, function(v) C.FOVCircle=v; currentPreset="Custom" end); y = y + 44
    createHeader("HANDS + WEAPON COLOR", y); y = y + 26
    createToggle("Hand Color", y, function() return C.HandColorEnabled end, function(v)
        C.HandColorEnabled=v; currentPreset="Custom"
        if not v and handApplied then restoreHandColor() end
    end); y = y + 44
    createColorPicker("Hand RGB", y, "HandColor", function() currentPreset="Custom" end); y = y + 138
    createToggle("Weapon Color", y, function() return C.WeaponColorEnabled end, function(v)
        C.WeaponColorEnabled=v; currentPreset="Custom"
        if not v and weaponApplied then restoreWeaponColor() end
    end); y = y + 44
    createColorPicker("Weapon RGB", y, "WeaponColor", function() currentPreset="Custom" end); y = y + 138
end

function buildMiscTab()
    createToggle("Hitbox Expander", 0, function() return C.HitboxExpand end, function(v) C.HitboxExpand=v; currentPreset="Custom" end, "Hitbox")
    createSlider("Hitbox Size", 48, 2, 12, function() return C.HitboxSize end, function(v) C.HitboxSize=v; currentPreset="Custom" end)
    createToggle("Anti-AFK", 106, function() return C.AntiAFK end, function(v) C.AntiAFK=v; currentPreset="Custom" end)
    createToggle("Third Person", 150, function() return C.ThirdPerson end, function(v) C.ThirdPerson=v; applyThirdPerson(v); currentPreset="Custom" end)
    createToggle("Fullbright", 194, function() return C.Fullbright end, function(v) C.Fullbright=v; applyFullbright(v); currentPreset="Custom" end)
end

function buildConfigTab()
    createHeader("PRESETS", 0)
    local y = 26
    local function mkP(name, x, ypos, col)
        local b = Instance.new("TextButton", scroll)
        b.Size=UDim2.fromOffset(140,38); b.Position=UDim2.fromOffset(x, ypos); b.BackgroundColor3=col
        b.BorderSizePixel=0; b.Text="♡ "..name; b.TextColor3=P.text; b.Font=Enum.Font.GothamBlack; b.TextSize=13
        b.AutoButtonColor=false; Instance.new("UICorner", b).CornerRadius=UDim.new(0,10)
        b.MouseButton1Click:Connect(function() safeCall(applyPreset, name) end)
    end
    mkP("Legit", 0, y, Color3.fromRGB(130,200,160))
    mkP("Balanced", 145, y, Color3.fromRGB(140,180,240))
    mkP("Rage", 0, y+44, Color3.fromRGB(240,140,170))
    mkP("Sniper", 145, y+44, Color3.fromRGB(200,160,255))
    createHeader("CUSTOM", y+90)
    createButton("✿ Save Current", y+116, function() saveCustomConfig(); if _G.FEM_updSub then _G.FEM_updSub() end end, Color3.fromRGB(130,200,160))
    createButton("♡ Load Saved", y+160, function() if loadCustomConfig() then currentPreset="Custom"; refreshAllUI(); if _G.FEM_updSub then _G.FEM_updSub() end end end, Color3.fromRGB(140,180,240))
    createButton("✿ Reset Balanced", y+204, function() applyPreset("Balanced") end, Color3.fromRGB(90,90,90))
end

function refreshAllUI()
    for _, r in ipairs(uiRefs.toggles) do
        local s = r.get()
        r.ind.BackgroundColor3 = s and P.pink or P.off
        r.dot.Position = s and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8)
    end
    for _, r in ipairs(uiRefs.sliders) do
        local v = r.get(); local rel = math.clamp((v-r.min)/(r.max-r.min), 0, 1)
        r.fill.Size = UDim2.new(rel,0,1,0)
        r.label.Text = "✿ "..r.prefix..": "..tostring(math.floor(v))
    end
    for k, b in pairs(uiRefs.binds) do b.Text = Binds[k] and Binds[k].Name or "—" end
    if _G.FEM_updSub then _G.FEM_updSub() end
end

local tabNames = {"Aim", "Visuals", "Skins", "Misc", "Config"}
local tabButtons = {}
local function switchTab(name)
    for tn, b in pairs(tabButtons) do
        local a = (tn==name)
        Tween:Create(b, TweenInfo.new(0.15), {BackgroundColor3=a and P.pink or P.off, TextColor3=a and Color3.new(1,1,1) or P.dim}):Play()
    end
    clearTab()
    if name=="Aim" then buildAimTab()
    elseif name=="Visuals" then buildVisualsTab()
    elseif name=="Skins" then buildSkinsTab()
    elseif name=="Misc" then buildMiscTab()
    elseif name=="Config" then buildConfigTab() end
end

for i, name in ipairs(tabNames) do
    local b = Instance.new("TextButton", tabBar)
    b.Size=UDim2.new(1/5,-4,1,-8); b.Position=UDim2.new((i-1)/5,2,0,4); b.BackgroundColor3=P.off
    b.Text=name; b.TextColor3=P.dim; b.Font=Enum.Font.GothamBold; b.TextSize=10; b.BorderSizePixel=0; b.AutoButtonColor=false
    Instance.new("UICorner", b).CornerRadius=UDim.new(0,8)
    tabButtons[name] = b
    b.MouseButton1Click:Connect(function() switchTab(name) end)
end

UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if UIS:GetFocusedTextBox() then return end
    if listeningBind then
        if input.KeyCode==Enum.KeyCode.Escape then Binds[listeningBind]=nil
        elseif input.KeyCode~=Enum.KeyCode.Unknown then Binds[listeningBind]=input.KeyCode end
        local k = listeningBind; listeningBind = nil
        if uiRefs.binds[k] then uiRefs.binds[k].Text=Binds[k] and Binds[k].Name or "—"; uiRefs.binds[k].BackgroundColor3=P.off end
        return
    end
    for action, kc in pairs(Binds) do
        if kc and input.KeyCode==kc then
            if action=="Silent" then
                C.Silent = not C.Silent
                if C.Silent and not silentHookActive then installSilentHook() end
                if not C.Silent and silentHookActive then uninstallSilentHook() end
            elseif action=="Aimbot" then C.Aimbot = not C.Aimbot
            elseif action=="ESP" then C.ESP = not C.ESP
            elseif action=="Trigger" then C.Trigger = not C.Trigger
            elseif action=="Hitbox" then C.HitboxExpand = not C.HitboxExpand
            elseif action=="Radar" then C.Radar = not C.Radar; radarContainer.Visible = C.Radar end
            refreshAllUI()
        end
    end
end)

local function fullCleanup()
    uninstallSilentHook(); applyFullbright(false); applyThirdPerson(false)
    for pl in pairs(espCache) do pcall(clearEsp, pl) end
    if handApplied then restoreHandColor() end
    if weaponApplied then restoreWeaponColor() end
    pcall(function() if gui then gui:Destroy() end end)
    for _, c in ipairs(activeConnections) do pcall(function() c:Disconnect() end) end
    if fovCircle then pcall(function() fovCircle:Remove() end); fovCircle = nil end
end
getgenv().FEMSTRIKE_CLEANUP = fullCleanup

local renderConn = RunService.RenderStepped:Connect(function()
    -- Update Ribbon Stats
    if ribbon.Visible then
        pcall(function() currentPing = math.floor(LP:GetNetworkPing() * 1000) end)
        rStats.Text = string.format("%d fps | %d ms", currentFps, currentPing)
    end

    safeCall(updateEsp); safeCall(updateHitboxes)
    if C.Radar then safeCall(updateRadar) elseif radarContainer.Visible then radarContainer.Visible = false end
    if C.FOVCircle and hasDrawing then
        if not fovCircle then fovCircle=Drawing.new("Circle"); fovCircle.Thickness=1.5; fovCircle.NumSides=60; fovCircle.Transparency=0.85 end
        fovCircle.Radius=math.max(C.SilentFOV, C.AimFOV); fovCircle.Position=center2d()
        fovCircle.Color=C.ESPBoxColor; fovCircle.Visible=true
    elseif fovCircle then fovCircle.Visible=false end
    
    local aimActive = C.Aimbot and (UIS.TouchEnabled or UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
    if aimActive then
        local t = getTarget(C.AimPart, C.AimFOV)
        if t then Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, predictPos(t, C.AimPredict)), C.AimSmooth) end
    end
    
    if C.Trigger then
        local now = tick()
        if now-lastTrigger > C.TriggerDelay then
            local m = UIS:GetMouseLocation(); local r = Camera:ViewportPointToRay(m.X, m.Y)
            local rp = RaycastParams.new(); rp.FilterDescendantsInstances={LP.Character}; rp.FilterType=Enum.RaycastFilterType.Exclude
            local res = Workspace:Raycast(r.Origin, r.Direction*2000, rp)
            if res and res.Instance then
                local pl = Players:GetPlayerFromCharacter(res.Instance.Parent)
                if pl and isEnemy(pl) then
                    pcall(function() VIM:SendMouseButtonEvent(m.X,m.Y,0,true,game,1); task.wait(0.01); VIM:SendMouseButtonEvent(m.X,m.Y,0,false,game,1) end)
                    lastTrigger = now
                end
            end
        end
    end
end)
table.insert(activeConnections, renderConn)

-- FPS Calculator
local fpsFrameCount = 0
local fpsLastTime = tick()
table.insert(activeConnections, RunService.Heartbeat:Connect(function()
    fpsFrameCount = fpsFrameCount + 1
    local now = tick()
    if now - fpsLastTime >= 1 then
        currentFps = fpsFrameCount
        fpsFrameCount = 0
        fpsLastTime = now
    end
end))

local hbConn = RunService.Heartbeat:Connect(function()
    if C.NoRecoil or C.NoSpread or C.FastReload then
        safeCall(function()
            local ch = LP.Character
            if ch then local w = ch:FindFirstChildOfClass("Tool")
                if w and w:FindFirstChild("Stats") then
                    local s = w.Stats
                    if s:FindFirstChild("Recoil") and C.NoRecoil then s.Recoil.Value=0 end
                    if s:FindFirstChild("Spread") and C.NoSpread then s.Spread.Value=0 end
                    if s:FindFirstChild("ReloadTime") and C.FastReload then s.ReloadTime.Value=0.1 end
                end
            end
        end)
    end
    if C.HandColorEnabled and not handApplied then safeCall(applyHandColor) 
    elseif not C.HandColorEnabled and handApplied then safeCall(restoreHandColor) end
    
    if C.WeaponColorEnabled and not weaponApplied then safeCall(applyWeaponColor) 
    elseif not C.WeaponColorEnabled and weaponApplied then safeCall(restoreWeaponColor) end
end)
table.insert(activeConnections, hbConn)

safeCall(installAntiAFK)
safeCall(loadCustomConfig)
switchTab("Skins")