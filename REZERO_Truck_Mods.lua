-- ==========================================================
-- REZERO HUB | Truck Mods v3
-- Features:
--   + Infinite Fuel (น้ำมันไม่มีหมด + ไม่ดับกลางทาง)
--   + Auto Take Best Jobs (รับเคสจ่ายสูงสุดเต็มคันอัตโนมัติ)
--   + TP to Delivery Bay (วาร์ปส่งของจุดปลายทาง / แท็กซี่)
--   + Auto Claim Timed Rewards (เก็บเงินรางวัลออนไลน์อัตโนมัติ)
--   + No Crash / Cargo Damage + Ghost Body + No Traffic Hit
--   + Full Vehicle Mods (Speed, Torque, Grip, Brakes, Anti-Flip, No Overheat, Fast Shift)
-- Compatible: Mobile & PC Executors
-- ==========================================================

if not game:IsLoaded() then
    pcall(function() game.Loaded:Wait() end)
end

if type(_G.__REZERO_TRUCK_STOP) == "function" then
    pcall(_G.__REZERO_TRUCK_STOP)
    task.wait(0.05)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local lp = Players.LocalPlayer

-- ==========================================================
-- STATE & CONFIG
-- ==========================================================
local Alive = true
local Conns = {}
local Cfg = {
    InfFuel = true,          -- น้ำมันไม่มีหมด
    AutoClaimRewards = true, -- เก็บรางวัลออนไลน์อัตโนมัติ
    NoCrashDamage = true,    -- ชนอะไรรถและของไม่พัง
    GhostBody = true,        -- ขับทะลุกำแพง/รั้ว
    NoTrafficHit = true,     -- ทะลุรถ AI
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
-- MODULE REFERENCES
-- ==========================================================
local Shared = ReplicatedStorage:WaitForChild("Shared", 15)
local VehicleFolder = Shared and Shared:WaitForChild("Vehicle", 15)
local JobsFolder = Shared and Shared:WaitForChild("Jobs", 15)
local Remotes = ReplicatedStorage:WaitForChild("Remotes", 15)

local okTC, TruckConfig = pcall(function() return require(VehicleFolder:WaitForChild("TruckConfig", 10)) end)
local okET, EngineTemp = pcall(function() return require(VehicleFolder:WaitForChild("EngineTemperature", 10)) end)
local okVD, VehicleDamage = pcall(function() return require(Shared:WaitForChild("VehicleDamageConfig", 10)) end)
local okCC, CargoConfig = pcall(function() return require(JobsFolder:WaitForChild("CargoConfig", 10)) end)
local okDP, Depots = pcall(function() return require(JobsFolder:WaitForChild("Depots", 10)) end)

local ps = lp:WaitForChild("PlayerScripts", 15)
local clientF = ps and ps:FindFirstChild("Client")
local okCS, ContractsState = pcall(function() return clientF and require(clientF:WaitForChild("ContractsState", 5)) end)
local okTRS, TimedRewardsState = pcall(function() return clientF and require(clientF:WaitForChild("TimedRewardsState", 5)) end)

-- ==========================================================
-- COLLISION & TRUCK HELPERS
-- ==========================================================
local OrigTruckCollide = setmetatable({}, { __mode = "k" })
local OrigWorldCollide = setmetatable({}, { __mode = "k" })

local function getMyTruck()
    local tf = Workspace:FindFirstChild("Trucks")
    if not tf then return nil end
    for _, t in ipairs(tf:GetChildren()) do
        if t:IsA("Model") and t:GetAttribute("OwnerUserId") == lp.UserId then
            return t
        end
    end
    return nil
end

local function setPartNoCollide(part, storeTbl, enableNoCollide)
    if not part or not part:IsA("BasePart") then return end
    if enableNoCollide then
        if storeTbl[part] == nil then
            storeTbl[part] = part.CanCollide
        end
        if part.CanCollide then
            part.CanCollide = false
        end
    else
        local orig = storeTbl[part]
        if orig ~= nil then
            part.CanCollide = orig
            storeTbl[part] = nil
        end
    end
end

local function applyModelNoCollide(model, storeTbl, enableNoCollide)
    if not model then return end
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("BasePart") then
            setPartNoCollide(d, storeTbl, enableNoCollide)
        end
    end
end

local function refillTruckFuelLocal(truck)
    if not truck or not Cfg.InfFuel then return end
    pcall(function()
        local tankL = tonumber(truck:GetAttribute("FuelTankL")) or 500
        if (tonumber(truck:GetAttribute("Fuel")) or 0) < 0.99 then
            truck:SetAttribute("Fuel", 1)
        end
        if (tonumber(truck:GetAttribute("FuelL")) or 0) < tankL then
            truck:SetAttribute("FuelL", tankL)
        end
        if Cfg.NoCrashDamage and (tonumber(truck:GetAttribute("VehicleCondition")) or 100) < 100 then
            truck:SetAttribute("VehicleCondition", 100)
        end
    end)
end

local function applyTruckProtections(truck)
    if not truck or not truck:IsA("Model") then return end
    local isMine = (truck:GetAttribute("OwnerUserId") == lp.UserId)
    if isMine then
        pcall(function()
            truck:SetAttribute("RoadGhost", (Cfg.NoTrafficHit or Cfg.NoCrashDamage) and true or nil)
        end)
        refillTruckFuelLocal(truck)
        applyModelNoCollide(truck, OrigTruckCollide, Cfg.NoCrashDamage and Cfg.GhostBody)
    else
        applyModelNoCollide(truck, OrigWorldCollide, Cfg.NoCrashDamage)
    end
end

local function refreshAllTrucks()
    local tf = Workspace:FindFirstChild("Trucks")
    if not tf then return end
    for _, t in ipairs(tf:GetChildren()) do
        applyTruckProtections(t)
    end
end

local function refreshRoadFurniture()
    local worldF = Workspace:FindFirstChild("World")
    local rf = worldF and worldF:FindFirstChild("RoadFurniture")
    if rf then
        applyModelNoCollide(rf, OrigWorldCollide, Cfg.NoCrashDamage)
    end
    local wf = Workspace:FindFirstChild("TrafficWrecks")
    if wf then
        applyModelNoCollide(wf, OrigWorldCollide, Cfg.NoTrafficHit or Cfg.NoCrashDamage)
    end
end

-- Watch Trucks, Wrecks, RoadFurniture
task.spawn(function()
    local tf = Workspace:WaitForChild("Trucks", 15)
    if tf and Alive then
        refreshAllTrucks()
        track(tf.ChildAdded:Connect(function(t)
            task.wait(0.2)
            if Alive then applyTruckProtections(t) end
        end))
        track(tf.DescendantAdded:Connect(function(d)
            if not Alive or not d:IsA("BasePart") then return end
            local m = d:FindFirstAncestorOfClass("Model")
            if m and m.Parent == tf then
                if m:GetAttribute("OwnerUserId") == lp.UserId then
                    if Cfg.NoCrashDamage and Cfg.GhostBody then
                        setPartNoCollide(d, OrigTruckCollide, true)
                    end
                elseif Cfg.NoCrashDamage then
                    setPartNoCollide(d, OrigWorldCollide, true)
                end
            end
        end))
    end
end)

task.spawn(function()
    local wf = Workspace:FindFirstChild("TrafficWrecks") or Workspace:WaitForChild("TrafficWrecks", 15)
    if wf and Alive then
        applyModelNoCollide(wf, OrigWorldCollide, Cfg.NoTrafficHit or Cfg.NoCrashDamage)
        track(wf.DescendantAdded:Connect(function(d)
            if Alive and (Cfg.NoTrafficHit or Cfg.NoCrashDamage) and d:IsA("BasePart") then
                setPartNoCollide(d, OrigWorldCollide, true)
            end
        end))
    end
end)

task.spawn(function()
    local worldF = Workspace:WaitForChild("World", 15)
    local rf = worldF and worldF:WaitForChild("RoadFurniture", 15)
    if rf and Alive then
        applyModelNoCollide(rf, OrigWorldCollide, Cfg.NoCrashDamage)
        track(rf.DescendantAdded:Connect(function(d)
            if Alive and Cfg.NoCrashDamage and d:IsA("BasePart") then
                setPartNoCollide(d, OrigWorldCollide, true)
            end
        end))
    end
end)

-- ==========================================================
-- NAMECALL HOOK: INFINITE FUEL + BLOCK CRASH/TRAFFIC REMOTES
-- ==========================================================
_G.__REZERO_INF_FUEL = Cfg.InfFuel
_G.__REZERO_NO_TRAFFIC_HIT = Cfg.NoTrafficHit
_G.__REZERO_NO_CRASH_DMG = Cfg.NoCrashDamage

if not _G.__REZERO_NAMECALL_V3 then
    pcall(function()
        if typeof(hookmetamethod) == "function" and typeof(getnamecallmethod) == "function" then
            local wrap = typeof(newcclosure) == "function" and newcclosure or function(f) return f end
            local oldNamecall
            oldNamecall = hookmetamethod(game, "__namecall", wrap(function(self, ...)
                if typeof(checkcaller) ~= "function" or not checkcaller() then
                    local method = getnamecallmethod()
                    if method == "FireServer" and typeof(self) == "Instance" then
                        local n = self.Name
                        if _G.__REZERO_NO_TRAFFIC_HIT and (n == "TrafficHit" or n == "TrafficRest") then
                            return nil
                        end
                        if _G.__REZERO_NO_CRASH_DMG and (n == "PropHit" or n == "TruckCrashDiag") then
                            return nil
                        end
                    elseif method == "GetAttribute" and typeof(self) == "Instance" and self:IsA("Model") then
                        local attr = select(1, ...)
                        if attr == "Fuel" or attr == "FuelL" or attr == "VehicleCondition" then
                            local parent = self.Parent
                            if parent and parent.Name == "Trucks" then
                                local owner = oldNamecall(self, "OwnerUserId")
                                if owner == lp.UserId then
                                    if _G.__REZERO_INF_FUEL and attr == "Fuel" then
                                        return 1
                                    elseif _G.__REZERO_INF_FUEL and attr == "FuelL" then
                                        return oldNamecall(self, "FuelTankL") or 500
                                    elseif _G.__REZERO_NO_CRASH_DMG and attr == "VehicleCondition" then
                                        return 100
                                    end
                                end
                            end
                        end
                    end
                end
                return oldNamecall(self, ...)
            end))
            _G.__REZERO_NAMECALL_V3 = true
        end
    end)
end

-- Heartbeat: Keep Fuel full locally + Anti-Sudden-Decel Guard
local lastSafeVel = nil
local lastVelTruck = nil
local lastFuelSync = 0

track(RunService.Heartbeat:Connect(function(dt)
    if not Alive then return end
    local truck = getMyTruck()
    if not truck then
        lastSafeVel = nil
        lastVelTruck = nil
        return
    end

    -- Local attribute refill fallback (works even if executor has no hookmetamethod)
    local now = os.clock()
    if now - lastFuelSync >= 0.25 then
        lastFuelSync = now
        refillTruckFuelLocal(truck)
    end

    if not Cfg.NoCrashDamage or dt <= 0 or dt > 0.25 then
        lastSafeVel = nil
        return
    end

    local ch = truck:FindFirstChild("Chassis") or truck.PrimaryPart
    if not ch or ch.Anchored then
        lastSafeVel = nil
        lastVelTruck = nil
        return
    end
    if lastVelTruck ~= truck then
        lastVelTruck = truck
        lastSafeVel = ch.AssemblyLinearVelocity
        return
    end

    local curV = ch.AssemblyLinearVelocity
    if lastSafeVel then
        local prevH = Vector3.new(lastSafeVel.X, 0, lastSafeVel.Z)
        local curH = Vector3.new(curV.X, 0, curV.Z)
        local drop = (curH - prevH).Magnitude
        local maxSafeDrop = math.max(18, 85 * dt)
        if prevH.Magnitude > 12 and drop > maxSafeDrop then
            local clampedH = prevH + (curH - prevH).Unit * maxSafeDrop
            ch.AssemblyLinearVelocity = Vector3.new(clampedH.X, math.clamp(curV.Y, -22, 18), clampedH.Z)
            curV = ch.AssemblyLinearVelocity
        end
        if lastSafeVel.Y < -28 and (curV.Y - lastSafeVel.Y) > 20 then
            ch.AssemblyLinearVelocity = Vector3.new(curV.X, lastSafeVel.Y + 14, curV.Z)
            curV = ch.AssemblyLinearVelocity
        end
    end
    lastSafeVel = curV
end))

-- ==========================================================
-- 2. FAST MONEY HELPERS (AUTO TIMED REWARDS + BEST JOBS + TP DELIVERY)
-- ==========================================================
local statusText = "Ready"
local statusLabel = nil
local function setStatus(msg)
    statusText = tostring(msg)
    if statusLabel and statusLabel.Parent then
        statusLabel.Text = "Status: " .. statusText
    end
end

-- Auto Claim Timed Rewards loop
task.spawn(function()
    while Alive do
        task.wait(3)
        if Alive and Cfg.AutoClaimRewards and okTRS and type(TimedRewardsState) == "table" then
            local claimRem = Remotes and Remotes:FindFirstChild("ClaimTimedReward")
            if claimRem then
                for tier = 1, 15 do
                    if not Alive or not Cfg.AutoClaimRewards then break end
                    local okR, isReady = pcall(TimedRewardsState.isReady, tier)
                    local okC, isClaimed = pcall(TimedRewardsState.isClaimed, tier)
                    if okR and isReady and okC and not isClaimed then
                        local okInv, res = pcall(function() return claimRem:InvokeServer(tier) end)
                        if okInv and type(res) == "table" and res.success then
                            pcall(TimedRewardsState.applyClaimResult, res)
                            setStatus("Claimed Timed Reward #" .. tier)
                        end
                        task.wait(0.4)
                    end
                end
            end
        end
    end
end)

-- Take highest paying contracts (fills truck capacity going to same destination)
local function takeBestContracts()
    if not (okCS and type(ContractsState) == "table") then
        setStatus("ContractsState not found")
        return
    end
    local jobTake = Remotes and Remotes:FindFirstChild("JobTake")
    if not jobTake then
        setStatus("JobTake remote not found")
        return
    end

    pcall(ContractsState.fetch)
    task.wait(0.35)

    local board = ContractsState.board
    if type(board) ~= "table" or #board == 0 then
        setStatus("No jobs on board (go to a depot first)")
        return
    end

    -- Group takeable jobs by destination town to maximize total payout per trip
    local byDest = {}
    for _, job in ipairs(board) do
        if type(job) == "table" and job.id and job.to then
            local okCan, can = pcall(ContractsState.canTake, job)
            if okCan and can then
                byDest[job.to] = byDest[job.to] or {}
                table.insert(byDest[job.to], job)
            end
        end
    end

    local cap = tonumber(ContractsState.capKg) or 0
    local curKg = tonumber(ContractsState.kg) or 0
    local bestDest, bestScore, bestList = nil, -1, nil

    for dest, list in pairs(byDest) do
        table.sort(list, function(a, b)
            return (tonumber(a.pay) or 0) > (tonumber(b.pay) or 0)
        end)
        local usedKg = curKg
        local sumPay = 0
        local picked = {}
        for _, j in ipairs(list) do
            local jkg = tonumber(j.kg) or 0
            if usedKg + jkg <= cap then
                usedKg = usedKg + jkg
                sumPay = sumPay + (tonumber(j.pay) or 0)
                table.insert(picked, j)
            end
        end
        if sumPay > bestScore and #picked > 0 then
            bestScore = sumPay
            bestDest = dest
            bestList = picked
        end
    end

    if not bestList or #bestList == 0 then
        setStatus("No fitting jobs available")
        return
    end

    local taken = 0
    for _, j in ipairs(bestList) do
        local okT = pcall(function() return jobTake:InvokeServer(j.id) end)
        if okT then taken = taken + 1 end
        task.wait(0.25)
    end
    pcall(ContractsState.fetch)
    setStatus(string.format("Took %d jobs -> %s ($%d)", taken, tostring(bestDest), math.floor(bestScore)))
end

-- Teleport truck to active delivery bay or taxi stop
local function tpToDelivery()
    local truck = getMyTruck()
    if not truck then
        setStatus("Spawn a truck first")
        return
    end
    local ch = truck:FindFirstChild("Chassis") or truck.PrimaryPart
    if not ch then
        setStatus("Truck Chassis not found")
        return
    end

    local targetCF = nil
    local label = ""

    if okCS and type(ContractsState) == "table" then
        -- Check active cargo contract
        local active = ContractsState.active
        if type(active) == "table" and active.to and okDP and type(Depots) == "table" then
            local bay = (type(ContractsState.dockBay) == "function" and ContractsState.dockBay()) or 1
            local okBay, cf = pcall(Depots.bayCFrame, active.to, bay)
            if okBay and typeof(cf) == "CFrame" then
                targetCF = cf * CFrame.new(0, 5, 0)
                label = tostring(active.to) .. " Bay #" .. tostring(bay)
            else
                local okDep, dcf = pcall(Depots.depotCFrame, active.to)
                if okDep and typeof(dcf) == "CFrame" then
                    targetCF = dcf * CFrame.new(0, 5, 0)
                    label = tostring(active.to)
                end
            end
        -- Check active taxi ride
        elseif type(ContractsState.ride) == "table" then
            local ride = ContractsState.ride
            local stop = (ride.phase == "dropoff") and ride.destination or ride.pickup
            if type(stop) == "table" and typeof(stop.position) == "Vector3" then
                targetCF = CFrame.new(stop.position + Vector3.new(0, 5, 0))
                label = "Taxi " .. tostring(ride.phase or "stop")
            end
        end
    end

    if not targetCF then
        setStatus("No active contract/taxi job")
        return
    end

    -- Stream destination area first so road floor is loaded before placing truck
    setStatus("Streaming " .. label .. "...")
    pcall(function() lp:RequestStreamAroundAsync(targetCF.Position, 3) end)
    task.wait(0.25)

    lastSafeVel = nil
    pcall(function()
        ch.AssemblyLinearVelocity = Vector3.zero
        ch.AssemblyAngularVelocity = Vector3.zero
        truck:PivotTo(targetCF)
        ch.AssemblyLinearVelocity = Vector3.zero
        ch.AssemblyAngularVelocity = Vector3.zero
    end)
    setStatus("TP -> " .. label .. " (Hold brake to unload)")
end

-- ==========================================================
-- 3. VEHICLE MODS ENGINE
-- ==========================================================
local OriginalTrucks = {}
local OrigEnginePower = (okET and type(EngineTemp) == "table") and EngineTemp.power or nil
local OrigDamagePower = (okVD and type(VehicleDamage) == "table") and VehicleDamage.power or nil
local OrigDamageImpact = (okVD and type(VehicleDamage) == "table") and VehicleDamage.impact or nil
local OrigDamageLoss = (okVD and type(VehicleDamage) == "table") and VehicleDamage.loss or nil
local OrigCargoLoss = (okCC and type(CargoConfig) == "table") and CargoConfig.impactLoss or nil

local function deepCopy(t)
    if type(t) ~= "table" then return t end
    local copy = {}
    for k, v in pairs(t) do copy[k] = deepCopy(v) end
    return copy
end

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
            fuelPerKm = data.fuel and data.fuel.perKm or nil,
            fuelTankL = data.fuel and data.fuel.tankL or nil,
        }
    end
end

local function applyAllSettings()
    _G.__REZERO_INF_FUEL = Cfg.InfFuel
    _G.__REZERO_NO_TRAFFIC_HIT = Cfg.NoTrafficHit
    _G.__REZERO_NO_CRASH_DMG = Cfg.NoCrashDamage
    refreshAllTrucks()
    refreshRoadFurniture()

    if okET and type(EngineTemp) == "table" and OrigEnginePower then
        EngineTemp.power = (Cfg.ModsEnabled and Cfg.NoOverheat) and (function() return 1 end) or OrigEnginePower
    end
    if okVD and type(VehicleDamage) == "table" then
        if OrigDamagePower then
            VehicleDamage.power = ((Cfg.ModsEnabled and Cfg.NoOverheat) or Cfg.NoCrashDamage) and (function() return 1 end) or OrigDamagePower
        end
        if OrigDamageImpact then
            VehicleDamage.impact = Cfg.NoCrashDamage and (function() return 0 end) or OrigDamageImpact
        end
        if OrigDamageLoss then
            VehicleDamage.loss = Cfg.NoCrashDamage and (function() return 0 end) or OrigDamageLoss
        end
    end
    if okCC and type(CargoConfig) == "table" and OrigCargoLoss then
        CargoConfig.impactLoss = Cfg.NoCrashDamage and (function() return 0 end) or OrigCargoLoss
    end

    if not (okTC and type(TruckConfig) == "table" and type(TruckConfig.TRUCKS) == "table") then
        return
    end

    for id, data in pairs(TruckConfig.TRUCKS) do
        local orig = OriginalTrucks[id]
        if orig then
            -- Fuel config
            if data.fuel then
                data.fuel.perKm = Cfg.InfFuel and 0 or orig.fuelPerKm
                data.fuel.tankL = Cfg.InfFuel and 99999 or orig.fuelTankL
            end

            if not Cfg.ModsEnabled then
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
                data.maxSpeedKmh = math.max(orig.maxSpeedKmh or 120, Cfg.MaxSpeedKmh)
                data.maxReverseKmh = math.max(orig.maxReverseKmh or 18, Cfg.MaxReverseKmh)

                if data.engine and orig.torqueCurve then
                    local newCurve = {}
                    for i, pt in ipairs(orig.torqueCurve) do
                        newCurve[i] = { pt[1], pt[2] * Cfg.TorqueMult }
                    end
                    data.engine.torqueCurve = newCurve
                end

                data.coolingEfficiency = Cfg.NoOverheat and 99 or orig.coolingEfficiency
                data.rollLimitDeg = Cfg.AntiFlip and 8 or orig.rollLimitDeg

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

                if data.brakes then
                    if Cfg.SuperBrakes then
                        data.brakes.maxDecelG = math.max((orig.maxDecelG or 0.9) * 2.5, 2.4)
                        data.brakes.handbrakeDecelG = math.max((orig.handbrakeDecelG or 0.5) * 2.5, 1.6)
                    else
                        data.brakes.maxDecelG = orig.maxDecelG
                        data.brakes.handbrakeDecelG = orig.handbrakeDecelG
                    end
                end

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
    local t = getMyTruck()
    if not t then return end
    local ch = t:FindFirstChild("Chassis") or t.PrimaryPart
    if ch and ch:IsA("BasePart") then
        local pos = ch.Position + Vector3.new(0, 6, 0)
        local lv = ch.CFrame.LookVector
        local flat = Vector3.new(lv.X, 0, lv.Z)
        if flat.Magnitude < 0.05 then flat = Vector3.new(0, 0, -1) end
        lastSafeVel = nil
        ch.AssemblyLinearVelocity = Vector3.zero
        ch.AssemblyAngularVelocity = Vector3.zero
        ch.CFrame = CFrame.lookAt(pos, pos + flat.Unit)
        setStatus("Flipped truck upright")
    end
end

applyAllSettings()

-- ==========================================================
-- 4. COMPACT MOBILE + PC GUI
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
main.Size = UDim2.fromOffset(286, 420)
main.Position = UDim2.new(0, 18, 0.5, -210)
main.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = Color3.fromRGB(56, 189, 248)
mainStroke.Thickness = 1.5
mainStroke.Transparency = 0.25

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 36)
header.BackgroundColor3 = Color3.fromRGB(25, 32, 46)
header.BorderSizePixel = 0
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -76, 1, 0)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "REZERO HUB | TRUCK v3"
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

local pill = Instance.new("TextButton")
pill.Size = UDim2.fromOffset(124, 32)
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

statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -16, 0, 20)
statusLabel.Position = UDim2.fromOffset(8, 38)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.Gotham
statusLabel.Text = "Status: Ready"
statusLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
statusLabel.TextSize = 11
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
statusLabel.Parent = main

local body = Instance.new("ScrollingFrame")
body.Size = UDim2.new(1, -16, 1, -66)
body.Position = UDim2.fromOffset(8, 60)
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
        applyAllSettings()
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
        applyAllSettings()
    end)
    plus.MouseButton1Click:Connect(function()
        Cfg[key] = math.clamp(math.floor((Cfg[key] + step) * 100 + 0.5) / 100, minV, maxV)
        render()
        applyAllSettings()
    end)
end

local function addActionButton(labelText, color, cb)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -4, 0, 30)
    btn.BackgroundColor3 = color
    btn.Font = Enum.Font.GothamBold
    btn.Text = labelText
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextSize = 12
    btn.Parent = body
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
    btn.MouseButton1Click:Connect(function()
        task.spawn(cb)
    end)
end

-- Build Controls
addToggle("Infinite Fuel (น้ำมันไม่มีหมด)", "InfFuel")
addToggle("Auto Claim Rewards (รับเงินฟรี)", "AutoClaimRewards")
addActionButton("Take Best-Pay Jobs (รับเคสคุ้มสุด)", Color3.fromRGB(16, 185, 129), takeBestContracts)
addActionButton("TP to Delivery Bay (วาร์ปส่งของ)", Color3.fromRGB(14, 165, 233), tpToDelivery)
addToggle("No Crash / Cargo Damage", "NoCrashDamage")
addToggle("Ghost Body (ทะลุกำแพง/รั้ว)", "GhostBody")
addToggle("No Traffic Hit (ทะลุรถ AI)", "NoTrafficHit")
addToggle("Vehicle Mods (เปิด/ปิดทั้งหมด)", "ModsEnabled")
addStepper("Max Speed", "MaxSpeedKmh", 20, 120, 600, "%d")
addStepper("Torque (แรงบิด)", "TorqueMult", 0.5, 1.0, 6.0, "%.1fx")
addToggle("Super Grip (เกาะถนนหนึบ)", "SuperGrip")
addToggle("Super Brakes (เบรกสั่งได้)", "SuperBrakes")
addToggle("Anti-Flip (กันรถคว่ำ)", "AntiFlip")
addToggle("No Overheat + Full Power", "NoOverheat")
addToggle("Fast Shift + Low Drag", "FastShift")
addActionButton("Flip / Reset Truck (พลิกรถ)", Color3.fromRGB(37, 99, 235), flipMyTruck)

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
    Cfg.InfFuel = false
    Cfg.AutoClaimRewards = false
    Cfg.NoTrafficHit = false
    Cfg.NoCrashDamage = false
    Cfg.GhostBody = false
    Cfg.ModsEnabled = false
    pcall(applyAllSettings)
    for _, c in ipairs(Conns) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(Conns)
    if gui then pcall(function() gui:Destroy() end) end
end
_G.__REZERO_TRUCK_STOP = stopAll

closeBtn.MouseButton1Click:Connect(stopAll)

print("[REZERO HUB] Truck Mods v3 Loaded!")
