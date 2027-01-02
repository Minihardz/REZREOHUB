-- ==========================================================
-- REZERO HUB | Truck Mods + No Traffic Hit (Standalone)
-- Compatible: Mobile & PC Executors
-- ==========================================================

if not game:IsLoaded() then
    pcall(function() game.Loaded:Wait() end)
end

-- Cleanup previous instance if re-executed
if type(_G.__REZERO_TRUCK_STOP) == "function" then
    pcall(_G.__REZERO_TRUCK_STOP)
    task.wait(0.05)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local lp = Players.LocalPlayer

-- ==========================================================
-- STATE & CONFIG
-- ==========================================================
local Alive = true
local Conns = {}
local Cfg = {
    NoTrafficHit = true,
    ModsEnabled = true,
    MaxSpeedKmh = 260,
    MaxReverseKmh = 45,
    TorqueMult = 2.0,
    SuperGrip = true,
    SuperBrakes = true,
    AntiFlip = true,
    NoOverheat = true,
    FastShift = true,
}

local function track(conn)
    if conn then table.insert(Conns, conn) end
    return conn
end

-- ==========================================================
-- 1. NO TRAFFIC HIT (3-LAYER)
-- ==========================================================
local function applyRoadGhost(truck)
    if not truck or not truck:IsA("Model") then return end
    if truck:GetAttribute("OwnerUserId") == lp.UserId then
        pcall(function()
            truck:SetAttribute("RoadGhost", Cfg.NoTrafficHit and true or nil)
        end)
    end
end

local function refreshAllTrucksGhost()
    local tf = Workspace:FindFirstChild("Trucks")
    if not tf then return end
    for _, t in ipairs(tf:GetChildren()) do
        applyRoadGhost(t)
    end
end

local function disableWreckCollision(obj)
    if not Cfg.NoTrafficHit then return end
    if obj:IsA("BasePart") then
        obj.CanCollide = false
    else
        for _, p in ipairs(obj:GetDescendants()) do
            if p:IsA("BasePart") then
                p.CanCollide = false
            end
        end
    end
end

task.spawn(function()
    local tf = Workspace:WaitForChild("Trucks", 15)
    if tf and Alive then
        refreshAllTrucksGhost()
        track(tf.ChildAdded:Connect(function(t)
            task.wait(0.15)
            if Alive then applyRoadGhost(t) end
        end))
    end
end)

task.spawn(function()
    local wf = Workspace:FindFirstChild("TrafficWrecks") or Workspace:WaitForChild("TrafficWrecks", 15)
    if wf and Alive then
        for _, w in ipairs(wf:GetChildren()) do
            disableWreckCollision(w)
        end
        track(wf.DescendantAdded:Connect(function(d)
            if Alive and Cfg.NoTrafficHit and d:IsA("BasePart") then
                d.CanCollide = false
            end
        end))
    end
end)

-- Layer 2: Block TrafficHit / TrafficRest remotes
if not _G.__REZERO_TRAFFIC_HOOKED then
    local okHook = pcall(function()
        if typeof(hookmetamethod) == "function" and typeof(getnamecallmethod) == "function" then
            local wrap = typeof(newcclosure) == "function" and newcclosure or function(f) return f end
            local oldNamecall
            oldNamecall = hookmetamethod(game, "__namecall", wrap(function(self, ...)
                if _G.__REZERO_NO_TRAFFIC_HIT and (typeof(checkcaller) ~= "function" or not checkcaller()) then
                    local method = getnamecallmethod()
                    if method == "FireServer" and typeof(self) == "Instance" then
                        local n = self.Name
                        if n == "TrafficHit" or n == "TrafficRest" then
                            return nil
                        end
                    end
                end
                return oldNamecall(self, ...)
            end))
            _G.__REZERO_TRAFFIC_HOOKED = true
        end
    end)
    if not okHook then
        warn("[REZERO] hookmetamethod not supported on this executor (Layer 1 RoadGhost still active)")
    end
end
_G.__REZERO_NO_TRAFFIC_HIT = Cfg.NoTrafficHit

-- ==========================================================
-- 2. VEHICLE MODS ENGINE (TruckConfig + EngineTemp + Damage)
-- ==========================================================
local Shared = ReplicatedStorage:WaitForChild("Shared", 15)
local VehicleFolder = Shared and Shared:WaitForChild("Vehicle", 15)
local okTC, TruckConfig = pcall(function() return require(VehicleFolder:WaitForChild("TruckConfig", 10)) end)
local okET, EngineTemp = pcall(function() return require(VehicleFolder:WaitForChild("EngineTemperature", 10)) end)
local okVD, VehicleDamage = pcall(function() return require(Shared:WaitForChild("VehicleDamageConfig", 10)) end)

local OriginalTrucks = {}
local OrigEnginePower = (okET and type(EngineTemp) == "table") and EngineTemp.power or nil
local OrigDamagePower = (okVD and type(VehicleDamage) == "table") and VehicleDamage.power or nil

local function deepCopy(t)
    if type(t) ~= "table" then return t end
    local copy = {}
    for k, v in pairs(t) do
        copy[k] = deepCopy(v)
    end
    return copy
end

-- Backup original stats once
if okTC and type(TruckConfig) == "table" and type(TruckConfig.TRUCKS) == "table" then
    for id, data in pairs(TruckConfig.TRUCKS) do
        OriginalTrucks[id] = {
            maxSpeedKmh = data.maxSpeedKmh,
            maxReverseKmh = data.maxReverseKmh,
            coolingEfficiency = data.coolingEfficiency,
            rollLimitDeg = data.rollLimitDeg,
            torqueCurve = data.engine and deepCopy(data.engine.torqueCurve) or nil,
            gripLong = data.tires and data.tires.gripLong or nil,
            gripLat = data.tires and data.tires.gripLat or nil,
            slideGrip = data.tires and data.tires.slideGrip or nil,
            handbrakeGrip = data.tires and data.tires.handbrakeGrip or nil,
            maxDecelG = data.brakes and data.brakes.maxDecelG or nil,
            handbrakeDecelG = data.brakes and data.brakes.handbrakeDecelG or nil,
            shiftTime = data.gearbox and data.gearbox.shiftTime or nil,
            minGearTime = data.gearbox and data.gearbox.minGearTime or nil,
            cdA = data.aero and data.aero.cdA or nil,
        }
    end
end

local function applyVehicleMods()
    _G.__REZERO_NO_TRAFFIC_HIT = Cfg.NoTrafficHit
    refreshAllTrucksGhost()

    -- Hook / restore EngineTemperature.power & VehicleDamageConfig.power
    if okET and type(EngineTemp) == "table" and OrigEnginePower then
        if Cfg.ModsEnabled and Cfg.NoOverheat then
            EngineTemp.power = function() return 1 end
        else
            EngineTemp.power = OrigEnginePower
        end
    end
    if okVD and type(VehicleDamage) == "table" and OrigDamagePower then
        if Cfg.ModsEnabled and Cfg.NoOverheat then
            VehicleDamage.power = function() return 1 end
        else
            VehicleDamage.power = OrigDamagePower
        end
    end

    if not (okTC and type(TruckConfig) == "table" and type(TruckConfig.TRUCKS) == "table") then
        return
    end

    for id, data in pairs(TruckConfig.TRUCKS) do
        local orig = OriginalTrucks[id]
        if orig then
            if not Cfg.ModsEnabled then
                -- Restore original stats
                data.maxSpeedKmh = orig.maxSpeedKmh
                data.maxReverseKmh = orig.maxReverseKmh
                data.coolingEfficiency = orig.coolingEfficiency
                data.rollLimitDeg = orig.rollLimitDeg
                if data.engine and orig.torqueCurve then
                    data.engine.torqueCurve = deepCopy(orig.torqueCurve)
                end
                if data.tires then
                    data.tires.gripLong = orig.gripLong
                    data.tires.gripLat = orig.gripLat
                    data.tires.slideGrip = orig.slideGrip
                    data.tires.handbrakeGrip = orig.handbrakeGrip
                end
                if data.brakes then
                    data.brakes.maxDecelG = orig.maxDecelG
                    data.brakes.handbrakeDecelG = orig.handbrakeDecelG
                end
                if data.gearbox then
                    data.gearbox.shiftTime = orig.shiftTime
                    data.gearbox.minGearTime = orig.minGearTime
                end
                if data.aero then
                    data.aero.cdA = orig.cdA
                end
            else
                -- Speed
                data.maxSpeedKmh = math.max(orig.maxSpeedKmh or 120, Cfg.MaxSpeedKmh)
                data.maxReverseKmh = math.max(orig.maxReverseKmh or 18, Cfg.MaxReverseKmh)

                -- Engine Torque
                if data.engine and orig.torqueCurve then
                    local newCurve = {}
                    for i, pt in ipairs(orig.torqueCurve) do
                        newCurve[i] = { pt[1], pt[2] * Cfg.TorqueMult }
                    end
                    data.engine.torqueCurve = newCurve
                end

                -- Cooling / No Overheat
                data.coolingEfficiency = Cfg.NoOverheat and 99 or orig.coolingEfficiency

                -- Anti-Flip
                data.rollLimitDeg = Cfg.AntiFlip and 8 or orig.rollLimitDeg

                -- Tires / Grip
                if data.tires then
                    if Cfg.SuperGrip then
                        data.tires.gripLong = math.max((orig.gripLong or 1) * 2.2, 2.4)
                        data.tires.gripLat = math.max((orig.gripLat or 1) * 2.2, 2.4)
                        data.tires.slideGrip = math.max((orig.slideGrip or 0.75) * 1.6, 1.4)
                        data.tires.handbrakeGrip = math.max((orig.handbrakeGrip or 0.5) * 1.8, 1.1)
                    else
                        data.tires.gripLong = orig.gripLong
                        data.tires.gripLat = orig.gripLat
                        data.tires.slideGrip = orig.slideGrip
                        data.tires.handbrakeGrip = orig.handbrakeGrip
                    end
                end

                -- Brakes
                if data.brakes then
                    if Cfg.SuperBrakes then
                        data.brakes.maxDecelG = math.max((orig.maxDecelG or 0.9) * 2.5, 2.4)
                        data.brakes.handbrakeDecelG = math.max((orig.handbrakeDecelG or 0.5) * 2.5, 1.6)
                    else
                        data.brakes.maxDecelG = orig.maxDecelG
                        data.brakes.handbrakeDecelG = orig.handbrakeDecelG
                    end
                end

                -- Fast Shift & Low Air Drag
                if data.gearbox then
                    data.gearbox.shiftTime = Cfg.FastShift and 0.04 or orig.shiftTime
                    data.gearbox.minGearTime = Cfg.FastShift and 0.15 or orig.minGearTime
                end
                if data.aero then
                    data.aero.cdA = Cfg.FastShift and math.min(orig.cdA or 4, 0.8) or orig.cdA
                end
            end
        end
    end
end

local function flipMyTruck()
    local tf = Workspace:FindFirstChild("Trucks")
    if not tf then return end
    for _, t in ipairs(tf:GetChildren()) do
        if t:IsA("Model") and t:GetAttribute("OwnerUserId") == lp.UserId then
            local ch = t:FindFirstChild("Chassis") or t.PrimaryPart
            if ch and ch:IsA("BasePart") then
                local pos = ch.Position + Vector3.new(0, 6, 0)
                local lv = ch.CFrame.LookVector
                local flat = Vector3.new(lv.X, 0, lv.Z)
                if flat.Magnitude < 0.05 then flat = Vector3.new(0, 0, -1) end
                ch.AssemblyLinearVelocity = Vector3.zero
                ch.AssemblyAngularVelocity = Vector3.zero
                ch.CFrame = CFrame.lookAt(pos, pos + flat.Unit)
            end
            break
        end
    end
end

applyVehicleMods()

-- ==========================================================
-- 3. COMPACT MOBILE + PC GUI
-- ==========================================================
local function getUiParent()
    local fn = (typeof(gethui) == "function" and gethui) or (typeof(get_hidden_gui) == "function" and get_hidden_gui)
    if fn then
        local ok, res = pcall(fn)
        if ok and typeof(res) == "Instance" then return res end
    end
    local okC, cg = pcall(function() return game:GetService("CoreGui") end)
    if okC and typeof(cg) == "Instance" then return cg end
    return lp:WaitForChild("PlayerGui")
end

local uiParent = getUiParent()
local oldGui = uiParent:FindFirstChild("REZERO_TruckModsUI")
if oldGui then pcall(function() oldGui:Destroy() end) end

local gui = Instance.new("ScreenGui")
gui.Name = "REZERO_TruckModsUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 200
gui.Parent = uiParent

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(270, 355)
main.Position = UDim2.new(0, 18, 0.5, -175)
main.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(56, 189, 248)
mainStroke.Thickness = 1.5
mainStroke.Transparency = 0.25
mainStroke.Parent = main

-- Header (Draggable)
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 36)
header.BackgroundColor3 = Color3.fromRGB(25, 32, 46)
header.BorderSizePixel = 0
header.Parent = main

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 12)
headerCorner.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -76, 1, 0)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "REZERO HUB | TRUCK"
title.TextColor3 = Color3.fromRGB(56, 189, 248)
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(26, 24)
minBtn.Position = UDim2.new(1, -60, 0.5, -12)
minBtn.BackgroundColor3 = Color3.fromRGB(40, 50, 70)
minBtn.Font = Enum.Font.GothamBold
minBtn.Text = "-"
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.TextSize = 16
minBtn.Parent = header
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(26, 24)
closeBtn.Position = UDim2.new(1, -30, 0.5, -12)
closeBtn.BackgroundColor3 = Color3.fromRGB(190, 50, 65)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.TextSize = 13
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

-- Floating restore button when minimized
local pill = Instance.new("TextButton")
pill.Size = UDim2.fromOffset(115, 32)
pill.Position = UDim2.new(0, 18, 0, 80)
pill.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
pill.Font = Enum.Font.GothamBold
pill.Text = "REZERO TRUCK"
pill.TextColor3 = Color3.fromRGB(56, 189, 248)
pill.TextSize = 12
pill.Visible = false
pill.Parent = gui
Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 8)
local pillStroke = Instance.new("UIStroke", pill)
pillStroke.Color = Color3.fromRGB(56, 189, 248)
pillStroke.Thickness = 1.5

-- Drag helper (Touch + Mouse)
local function makeDraggable(handle, target)
    local dragging, dragStart, startPos
    track(handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = inp.Position
            startPos = target.Position
        end
    end))
    track(UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
    track(UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end
makeDraggable(header, main)
makeDraggable(pill, pill)

-- Content List
local body = Instance.new("ScrollingFrame")
body.Size = UDim2.new(1, -16, 1, -46)
body.Position = UDim2.fromOffset(8, 42)
body.BackgroundTransparency = 1
body.BorderSizePixel = 0
body.ScrollBarThickness = 4
body.CanvasSize = UDim2.new(0, 0, 0, 0)
body.AutomaticCanvasSize = Enum.AutomaticSize.Y
body.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = body

local function addToggle(labelText, key)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, -4, 0, 30)
    row.BackgroundColor3 = Color3.fromRGB(28, 35, 50)
    row.Text = ""
    row.AutoButtonColor = false
    row.Parent = body
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -54, 1, 0)
    lbl.Position = UDim2.fromOffset(10, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamMedium
    lbl.Text = labelText
    lbl.TextColor3 = Color3.fromRGB(235, 240, 250)
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local badge = Instance.new("TextLabel")
    badge.Size = UDim2.fromOffset(40, 20)
    badge.Position = UDim2.new(1, -46, 0.5, -10)
    badge.Font = Enum.Font.GothamBold
    badge.TextSize = 11
    badge.TextColor3 = Color3.new(1, 1, 1)
    badge.Parent = row
    Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 5)

    local function render()
        local on = Cfg[key] == true
        badge.Text = on and "ON" or "OFF"
        badge.BackgroundColor3 = on and Color3.fromRGB(34, 197, 94) or Color3.fromRGB(100, 116, 139)
    end
    render()

    row.MouseButton1Click:Connect(function()
        Cfg[key] = not Cfg[key]
        render()
        applyVehicleMods()
    end)
end

local function addStepper(labelText, key, step, minV, maxV, fmt)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -4, 0, 32)
    row.BackgroundColor3 = Color3.fromRGB(28, 35, 50)
    row.Parent = body
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -110, 1, 0)
    lbl.Position = UDim2.fromOffset(10, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextColor3 = Color3.fromRGB(235, 240, 250)
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local minus = Instance.new("TextButton")
    minus.Size = UDim2.fromOffset(26, 22)
    minus.Position = UDim2.new(1, -102, 0.5, -11)
    minus.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
    minus.Font = Enum.Font.GothamBold
    minus.Text = "-"
    minus.TextColor3 = Color3.new(1, 1, 1)
    minus.TextSize = 14
    minus.Parent = row
    Instance.new("UICorner", minus).CornerRadius = UDim.new(0, 5)

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.fromOffset(44, 22)
    valLbl.Position = UDim2.new(1, -74, 0.5, -11)
    valLbl.BackgroundTransparency = 1
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextColor3 = Color3.fromRGB(56, 189, 248)
    valLbl.TextSize = 12
    valLbl.Parent = row

    local plus = Instance.new("TextButton")
    plus.Size = UDim2.fromOffset(26, 22)
    plus.Position = UDim2.new(1, -30, 0.5, -11)
    plus.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
    plus.Font = Enum.Font.GothamBold
    plus.Text = "+"
    plus.TextColor3 = Color3.new(1, 1, 1)
    plus.TextSize = 14
    plus.Parent = row
    Instance.new("UICorner", plus).CornerRadius = UDim.new(0, 5)

    lbl.Text = labelText
    local function render()
        valLbl.Text = string.format(fmt, Cfg[key])
    end
    render()

    minus.MouseButton1Click:Connect(function()
        Cfg[key] = math.clamp(math.floor((Cfg[key] - step) * 100 + 0.5) / 100, minV, maxV)
        render()
        applyVehicleMods()
    end)
    plus.MouseButton1Click:Connect(function()
        Cfg[key] = math.clamp(math.floor((Cfg[key] + step) * 100 + 0.5) / 100, minV, maxV)
        render()
        applyVehicleMods()
    end)
end

-- Build Controls
addToggle("No Traffic Hit (ทะลุรถ AI)", "NoTrafficHit")
addToggle("Vehicle Mods (เปิด/ปิดทั้งหมด)", "ModsEnabled")
addStepper("Max Speed", "MaxSpeedKmh", 20, 120, 600, "%d")
addStepper("Torque (แรงบิด)", "TorqueMult", 0.5, 1.0, 6.0, "%.1fx")
addToggle("Super Grip (เกาะถนนหนึบ)", "SuperGrip")
addToggle("Super Brakes (เบรกสั่งได้)", "SuperBrakes")
addToggle("Anti-Flip (กันรถคว่ำ)", "AntiFlip")
addToggle("No Overheat + Full Power", "NoOverheat")
addToggle("Fast Shift + Low Drag", "FastShift")

local flipBtn = Instance.new("TextButton")
flipBtn.Size = UDim2.new(1, -4, 0, 30)
flipBtn.BackgroundColor3 = Color3.fromRGB(37, 99, 235)
flipBtn.Font = Enum.Font.GothamBold
flipBtn.Text = "Flip / Reset Truck (พลิกรถ)"
flipBtn.TextColor3 = Color3.new(1, 1, 1)
flipBtn.TextSize = 12
flipBtn.Parent = body
Instance.new("UICorner", flipBtn).CornerRadius = UDim.new(0, 7)
flipBtn.MouseButton1Click:Connect(flipMyTruck)

-- Minimize / Restore / Stop
minBtn.MouseButton1Click:Connect(function()
    main.Visible = false
    pill.Visible = true
end)
pill.MouseButton1Click:Connect(function()
    pill.Visible = false
    main.Visible = true
end)

local function stopAll()
    Alive = false
    Cfg.NoTrafficHit = false
    Cfg.ModsEnabled = false
    pcall(applyVehicleMods)
    for _, c in ipairs(Conns) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(Conns)
    if gui then pcall(function() gui:Destroy() end) end
end
_G.__REZERO_TRUCK_STOP = stopAll

closeBtn.MouseButton1Click:Connect(stopAll)

print("[REZERO HUB] Truck Mods + No Traffic Hit Loaded!")
