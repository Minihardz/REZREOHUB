-- ==========================================================
-- REZERO HUB | SUWANA (Keyless - Full Version)
-- GitHub: https://raw.githubusercontent.com/Minihardz/REZREOHUB/main/REZERO_HUB_Keyless.lua
-- ==========================================================
if not game:IsLoaded() then
pcall(function() game.Loaded:Wait() end)
end
do
local hadPrev = false
local seenStop = {}
local function callStop(fn)
if typeof(fn) == "function" and not seenStop[fn] then
seenStop[fn] = true
hadPrev = true
pcall(fn)
end
end
local okGe, ge = pcall(function() return typeof(getgenv) == "function" and getgenv() or nil end)
callStop(_G.__XYZ_SUWANA_STOP)
if okGe and type(ge) == "table" and ge ~= _G then callStop(ge.__XYZ_SUWANA_STOP) end
callStop(_G.__XYZHUB_SUWANA_SHUTDOWN)
if okGe and type(ge) == "table" and ge ~= _G then callStop(ge.__XYZHUB_SUWANA_SHUTDOWN) end
if hadPrev then task.wait(0.05) end
end
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local PathfindingService = game:GetService("PathfindingService")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local function gTag(t) return CollectionService:GetTagged(t) end
local TeleportService = game:GetService("TeleportService")
local Stats = game:GetService("Stats")
local LocalizationService = game:GetService("LocalizationService")
local MarketplaceService = game:GetService("MarketplaceService")
local lp = Players.LocalPlayer
if not lp then
local t0 = os.clock()
while not Players.LocalPlayer and os.clock() - t0 < 10 do
task.wait(0.05)
end
lp = Players.LocalPlayer
end
local S = {
alive = true,
conns = {},
threads = {},
cleanup = {},
guiRefs = {},
espFolder = nil,
mode = nil,
status = "กำลังโหลด 100%  -  พร้อมใช้งาน",
lang = "TH",
R = {},
State = {
status = "พร้อมใช้งาน",
money = 0,
eating = false,
bag = {},
bagCap = 50,
travelBusy = false,
travelCancel = false,
travelGoal = nil,
lastFarmPos = nil,
dayModePaused = false,
merchantPaused = false,
pretaDmg = {},
tigerSeen = {},
},
Inv = {
bag = {},
cap = 50,
at = 0,
},
ModeFns = {},
Fish = {
auto = {},
sell = {},
boat = {},
},
Croc = {
step = 0,
nextAt = 0,
moving = false,
reloadUntil = 0,
},
Aim = {
bound = false,
target = nil,
targetPos = nil,
},
MineFx = {
denyAt = 0,
fullAt = 0,
qty = 0,
full = false,
ores = {},
},
VUI = {},
XYZ = nil,
Cfg = {},
POIS = {},
}
do
local objIds = setmetatable({}, { __mode = "k" })
local nextObjId = 0
function S.getObjId(inst)
if inst == nil then return "nil" end
local id = objIds[inst]
if not id then
nextObjId = nextObjId + 1
id = tostring(nextObjId)
objIds[inst] = id
end
return id
end
end
function S.trackConn(c)
if c then table.insert(S.conns, c) end
return c
end
function S.spawnLoop(fn)
local lastErr = nil
local co = task.spawn(function()
while S.alive do
local ok, err = pcall(fn)
if not ok and S.alive then
local es = tostring(err)
S.State.lastLoopErr = es
if es ~= lastErr then
lastErr = es
warn("[REZERO HUB Loop Error]", es)
end
task.wait(0.5)
end
if not S.alive then break end
end
end)
table.insert(S.threads, co)
return co
end
local Exec = {}
S.Exec = Exec
do
local function getFn(name)
local ok, val = pcall(function()
local g = typeof(getgenv) == "function" and getgenv() or _G
local v = (type(g) == "table" and g[name]) or _G[name]
if typeof(v) == "function" then return v end
if typeof(getfenv) == "function" then
local okE, env = pcall(getfenv, 0)
if okE and type(env) == "table" and typeof(env[name]) == "function" then return env[name] end
end
return nil
end)
if ok and typeof(val) == "function" then return val end
return nil
end
Exec.getgenv = function()
local fn = typeof(getgenv) == "function" and getgenv
if fn then
local ok, res = pcall(fn)
if ok and type(res) == "table" then return res end
end
return _G
end
Exec.gethui = function()
local fn = getFn("gethui") or getFn("get_hidden_gui")
if fn then
local ok, res = pcall(fn)
if ok and typeof(res) == "Instance" then return res end
end
local okC, cg = pcall(function() return game:GetService("CoreGui") end)
if okC and typeof(cg) == "Instance" then
local okProbe = pcall(function() return cg.Name end)
if okProbe then return cg end
end
return lp and lp:FindFirstChildOfClass("PlayerGui")
end
Exec.getUiParent = function()
local hui = Exec.gethui()
if typeof(hui) == "Instance" then
if hui:IsA("ScreenGui") then
local par = hui.Parent
if typeof(par) == "Instance" and par:IsA("BasePlayerGui") then return par end
else
return hui
end
end
local okP, pg = pcall(function() return lp:WaitForChild("PlayerGui", 5) end)
if okP and typeof(pg) == "Instance" then return pg end
return typeof(hui) == "Instance" and hui or nil
end
Exec.attachGui = function(gui)
if typeof(gui) ~= "Instance" then return nil end
local huiFn = getFn("gethui") or getFn("get_hidden_gui")
local hui = nil
if huiFn then
local ok, res = pcall(huiFn)
if ok and typeof(res) == "Instance" then hui = res end
end
local okC, cg = pcall(function() return game:GetService("CoreGui") end)
if okC and typeof(cg) == "Instance" then
local okProbe = pcall(function() return cg.Name end)
if not okProbe then cg = nil end
else
cg = nil
end
local pg = lp and (lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5))
local cands = {}
if hui and not hui:IsA("ScreenGui") then table.insert(cands, hui) end
if cg then table.insert(cands, cg) end
if pg then table.insert(cands, pg) end
if hui then table.insert(cands, hui) end
for _, par in ipairs(cands) do
local okP = pcall(function() gui.Parent = par end)
if okP and gui.Parent == par then return par end
end
return nil
end
Exec.isfile = getFn("isfile")
Exec.readfile = getFn("readfile")
Exec.writefile = getFn("writefile")
Exec.isfolder = getFn("isfolder")
Exec.makefolder = getFn("makefolder")
function Exec.ensureFolder(path)
if Exec.makefolder and (not Exec.isfolder or not pcall(Exec.isfolder, path)) then
pcall(Exec.makefolder, path)
elseif Exec.makefolder and Exec.isfolder then
local ok, has = pcall(Exec.isfolder, path)
if ok and not has then pcall(Exec.makefolder, path) end
end
end
function Exec.readFileSafe(path)
if not Exec.readfile then return nil end
if Exec.isfile then
local okE, ex = pcall(Exec.isfile, path)
if not okE or not ex then return nil end
end
local ok, data = pcall(Exec.readfile, path)
if ok and type(data) == "string" then return data end
return nil
end
function Exec.writeFileSafe(path, data)
if not Exec.writefile then return false end
local dir = path:match("^(.+)/[^/]+$")
if dir then Exec.ensureFolder(dir) end
local ok = pcall(Exec.writefile, path, data)
return ok
end
Exec.fireproximityprompt = getFn("fireproximityprompt")
function Exec.triggerPrompt(prompt)
if not prompt or not prompt:IsA("ProximityPrompt") or not prompt.Parent then return false end
local hd = tonumber(prompt.HoldDuration) or 0
if hd <= 0 and Exec.fireproximityprompt then
local ok = pcall(Exec.fireproximityprompt, prompt)
if ok then return true end
end
if hd > 0 and hd < 0.4 and Exec.fireproximityprompt then
local ok = pcall(Exec.fireproximityprompt, prompt)
if ok then return true end
end
local okHold = pcall(function()
prompt:InputHoldBegin()
if hd > 0 then
local t0 = tick()
while prompt.Parent and prompt.Enabled and tick() - t0 < (hd + 0.25) do
task.wait(0.05)
end
else
task.wait(0.08)
end
prompt:InputHoldEnd()
end)
if okHold then return true end
if Exec.fireproximityprompt then
local ok = pcall(Exec.fireproximityprompt, prompt)
if ok then return true end
end
return false
end
local fnM1Down = getFn("mouse1press")
local fnM1Up = getFn("mouse1release")
local okVIM, VIM = pcall(function() return game:GetService("VirtualInputManager") end)
function Exec.mouse1(down)
local isTouchOnlyDev = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
if down then
if not isTouchOnlyDev and fnM1Down and pcall(fnM1Down) then return true end
if okVIM and VIM then
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(800, 600)
if isTouchOnlyDev then
pcall(function() VIM:SendTouchEvent(96, 0, true, vp.X * 0.5, vp.Y * 0.5, 0) end)
else
pcall(function() VIM:SendMouseButtonEvent(vp.X * 0.5, vp.Y * 0.5, 0, true, game, 1) end)
end
return true
end
else
if not isTouchOnlyDev and fnM1Up and pcall(fnM1Up) then return true end
if okVIM and VIM then
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(800, 600)
if isTouchOnlyDev then
pcall(function() VIM:SendTouchEvent(96, 2, false, vp.X * 0.5, vp.Y * 0.5, 0) end)
else
pcall(function() VIM:SendMouseButtonEvent(vp.X * 0.5, vp.Y * 0.5, 0, false, game, 1) end)
end
return true
end
end
return false
end
function Exec.vim()
if not okVIM or not VIM then
okVIM, VIM = pcall(function() return game:GetService("VirtualInputManager") end)
end
return (okVIM and VIM) or nil
end
Exec.getconnections = getFn("getconnections")
Exec.firesignal = getFn("firesignal")
Exec.newcclosure = getFn("newcclosure") or getFn("new_c_closure")
Exec.hookmetamethod = getFn("hookmetamethod") or (function()
local grm, sr = getFn("getrawmetatable"), getFn("setreadonly")
if not grm then return nil end
return function(obj, mm, fn)
local okM, mt = pcall(grm, obj)
if not okM or type(mt) ~= "table" or type(mt[mm]) ~= "function" then return nil end
local orig = mt[mm]
if sr then pcall(sr, mt, false) end
local okS = pcall(function() mt[mm] = fn end)
if sr then pcall(sr, mt, true) end
return okS and orig or nil
end
end)()
Exec.getnamecallmethod = getFn("getnamecallmethod")
Exec.setnamecallmethod = getFn("setnamecallmethod")
Exec.checkcaller = getFn("checkcaller")
Exec.setfpscap = getFn("setfpscap")
local function getNsFn(ns, key)
local g = Exec.getgenv()
local t = (type(g) == "table" and g[ns]) or _G[ns]
if type(t) ~= "table" and typeof(getfenv) == "function" then
local okE, env = pcall(getfenv, 0)
if okE and type(env) == "table" then t = env[ns] end
end
if type(t) == "table" and typeof(t[key]) == "function" then return t[key] end
return nil
end
Exec.newcclosure = Exec.newcclosure or getFn("newcclosure") or getFn("new_c_closure")
Exec.queueOnTeleport = getFn("queue_on_teleport") or getFn("queueonteleport") or getFn("queue_for_teleport") or getNsFn("syn", "queue_on_teleport") or getNsFn("fluxus", "queue_on_teleport")
Exec.request = getFn("request") or getFn("http_request") or getNsFn("http", "request") or getNsFn("syn", "request") or getNsFn("fluxus", "request")
Exec.getcustomasset = getFn("getcustomasset") or getFn("getsynasset")
function Exec.setclipboard(str)
local s = tostring(str or "")
local fn = getFn("setclipboard") or getFn("toclipboard") or getFn("set_clipboard") or getFn("writeclipboard") or getNsFn("syn", "write_clipboard")
if fn and pcall(fn, s) then return true end
local clipTbl = Exec.getgenv().Clipboard or _G.Clipboard
if type(clipTbl) == "table" and typeof(clipTbl.set) == "function" then
if pcall(clipTbl.set, s) then return true end
end
return false
end
local B64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
function Exec.b64Encode(data)
data = tostring(data or "")
local out = {}
for i = 1, #data, 3 do
local b1 = string.byte(data, i) or 0
local b2 = string.byte(data, i + 1)
local b3 = string.byte(data, i + 2)
local n = b1 * 65536 + (b2 or 0) * 256 + (b3 or 0)
out[#out + 1] = string.sub(B64_CHARS, math.floor(n / 262144) % 64 + 1, math.floor(n / 262144) % 64 + 1)
out[#out + 1] = string.sub(B64_CHARS, math.floor(n / 4096) % 64 + 1, math.floor(n / 4096) % 64 + 1)
out[#out + 1] = b2 and string.sub(B64_CHARS, math.floor(n / 64) % 64 + 1, math.floor(n / 64) % 64 + 1) or "="
out[#out + 1] = b3 and string.sub(B64_CHARS, n % 64 + 1, n % 64 + 1) or "="
end
return table.concat(out)
end
function Exec.b64Decode(s)
local lut = {}
for i = 1, #B64_CHARS do lut[string.sub(B64_CHARS, i, i)] = i - 1 end
s = tostring(s or ""):gsub("[^%w%+%/%=]", "")
local out = {}
for i = 1, #s, 4 do
local a = lut[string.sub(s, i, i)] or 0
local b = lut[string.sub(s, i + 1, i + 1)] or 0
local cch = string.sub(s, i + 2, i + 2)
local dch = string.sub(s, i + 3, i + 3)
local c = lut[cch] or 0
local d = lut[dch] or 0
out[#out + 1] = string.char(a * 4 + math.floor(b / 16))
if cch ~= "=" then out[#out + 1] = string.char((b % 16) * 16 + math.floor(c / 4)) end
if dch ~= "=" then out[#out + 1] = string.char((c % 4) * 64 + d) end
end
return table.concat(out)
end
function Exec.newDrawing(kind)
local drw = Exec.getgenv().Drawing or _G.Drawing
if type(drw) == "table" and typeof(drw.new) == "function" then
local ok, obj = pcall(drw.new, kind)
if ok and obj then return obj end
end
return nil
end
end
do
local DefaultOres = {
copper = true,
iron = true,
gold = false,
diamond = false,
emerald = false,
chad = true,
ruby = true,
sapphire = true,
leklai = true,
nagagem = true,
}
local DefaultUsedCodes = {
["RELEASE"] = true, ["SORRY"] = true, ["1KPLAYER"] = true, ["10KVISITS"] = true,
["BETAGAME"] = true, ["100KVISITS"] = true, ["SHUTDOWN"] = true, ["100KMONEY"] = true,
["UPDATE1"] = true, ["IMSORRYAIYA"] = true, ["SORRYSLOW"] = true, ["1000JOINS"] = true,
["SORRYX2"] = true, ["99REROLL"] = true, ["DEMONHORSE"] = true, ["ILOVEAIYA"] = true,
["SORRYAIYA2"] = true,
}
local Defaults = {
CrocFight = false,
HuntBoar = false,
HuntDeer = false,
HuntSnake = false,
HuntTiger = false,
HuntPreta = false,
HuntBosses = false,
HuntBoss_Garuda = false,
HuntBoss_TigerSpirit = false,
HuntBoss_NagaKing = false,
HuntBoss_BoneKing = false,
HuntBoss_Jaradee = false,
HuntBoss_Preta = false,
HuntUseHorse = true,
HuntPassiveSword = true,
BossSelect = "All",
BossWeapon = "Auto",
HopFindTiger = false,
HopFindGaruda = false,
HopFindAllBosses = false,
HopBossTarget = "All",
HopGarudaFallbackSaming = true,
HopGarudaMode = "StopOnFind",
HopDelaySec = 20,
HopAutoHuntBoss = true,
HopResume = "",
NagaFangAuto = false,
NagaScaleAuto = false,
NagaDropsAuto = false,
BossAlert = true,
TigerWatch = true,
CrocMove = true,
CrocBreak = true,
AutoReload = true,
CrocWeapon = "Auto",
CrocRadius = 15000,
CrocFleeHp = 35,
TitleDemonAuto = false,
TitleFarmFocus = "Auto",
TitleMonsterPool = "All",
TitleHuntBoss = true,
TitleUseHorse = true,
TitleDemonAutoEquip = true,
SpellChain = false,
InvisKeep = false,
AutoSpell = false,
AutoSpellAlways = false,
AutoSpellTransform = false,
AutoMeditate = false,
MeditateZone = "lv3",
AutoFish = false,
AutoFishCast = true,
AutoCastNet = false,
AutoNetPull = true,
BuyNetId = "CastNet_L3",
FishRod = "",
FishBoat = false,
FishBoatSpot = false,
FishBoatCustom = nil,
FishLockSpot = false,
FishLockSpotCF = nil,
FishSellAuto = false,
FishSellAt = 45,
FishSellReturn = true,
FishSellCommon = true,
FishSellRare = true,
FishSellEpic = true,
FishDropAuto = false,
FishDropCommonOnly = true,
FishDropMaxPrice = 0,
BuyRodTool = "FishingRod_Forest",
BuyWeaponItem = "BuyAmmo",
FarmMode = "Mine",
Mine = false,
MineSite = "cave",
RedZone = "all",
MinePreset = "balanced",
FastMineAnim = false,
MineSpeedPct = 100,
MineJitterMs = 120,
MineNodeDelayMs = 280,
MineSmoothTurn = true,
MineRandomBreak = true,
MineNaturalPick = true,
MineRareFirst = false,
MineRareFirstOrig = false,
MineWalkBetween = true,
MineAutoSprint = true,
PickTarget = 0,
AutoForge = false,
AvoidPlayers = true,
AvoidRadius = 35,
ResetWhenFull = false,
MineWatch = true,
MineWatchStill = 15,
MineWatchRecover = true,
MineWatchReset = false,
Ores = DefaultOres,
DayLoop = false,
DayTrap = false,
DayHerb = false,
DayGrave = false,
DayEle = false,
Trap = false,
Herb = false,
Herb_basil = true,
Herb_chili = true,
Herb_mushroom = true,
Herb_turmeric = true,
WoodLead = 0,
Grave = false,
GraveSkipCheap = false,
Elephant = false,
Wood = false,
WoodDelayMs = 400,
WoodJitterMs = 35,
Sweep = false,
SweepDelayMs = 450,
Rice = false,
RiceClaim = true,
RicePlant = true,
RiceHarvest = true,
RiceBuySeeds = true,
SeedBuy = 25,
RiceDelayMs = 250,
Delivery = false,
DeliveryMode = "bestPay",
Salt = false,
SaltAutoBoil = true,
Sugarcane = false,
Train = false,
TrainLine = "Auto",
TrainStrength = false,
TrainDurability = false,
TrainAgility = false,
TrainStamina = false,
TrainPromote = true,
TrainAutoSprint = true,
TrainQuest = true,
TrainRestAt = 60,
TrainRestTo = 8,
AutoBuyGear = false,
MoneyKeepK = 2,
BuyAmmoPacks = 2,
BuyTrapQty = 5,
BuyRiceQty = 15,
BuyWaterQty = 15,
FoodBuyQty = 15,
NoSell = {},
SellWhenFull = true,
AutoSell = false,
SellEvery = 90,
AutoDaily = false,
AutoLottery = false,
LotteryQty = 5,
UsedCodes = DefaultUsedCodes,
RedeemedCodes = {},
MerchantAuto = false,
MerchantThreshold = 1000000,
AmuletAuto = false,
AmuletSlot = 1,
AmuletStopTier = "Legendary",
NagaGachaAuto = false,
NagaGachaCount = 1,
NagaGachaRounds = 0,
NagaGachaStopMode = "BestMythic",
NagaGachaStopSpecial = true,
AutoEat = false,
AutoBuyFood = false,
WalkBoost = 16,
EatBelow = 70,
DrinkBelow = 60,
HorseRide = true,
HorseNoclip = false,
HorseSkin = "demon",
HorseSkinFxOnly = false,
TravelMode = "ride",
TweenSpeed = 40,
DragonWater = false,
AutoLoadSavedCfg = false,
RespawnBack = true,
HorseBoost = true,
HorseSpeed = 100,
HorseMinDist = 120,
PreferredSpawnTown = "suwanna",
AutoLogin = false,
AutoLoginKeepSide = false,
AutoLoginNearestBossTown = false,
FishHorseTween = false,
BoatBoost = true,
BoatSpeed = 135,
HideUsername = true,
NoRain = false,
WarpNearCheck = true,
AdminHop = true,
AntiAFK = true,
AntiAfkMinutes = 5,
UIScaleAuto = true,
UIScalePct = 100,
UILang = "TH",
BorderSpeed = 250,
AimOn = false,
BulletTrack = false,
AimPrediction = true,
AimPredScale = 100,
AimStickyLock = true,
AimIgnoreClan = true,
AimIgnoreList = {},
AimFactionFilter = "All",
ESPFactionTag = true,
AimWho = "All",
AimPlayers = true,
AimAnimals = true,
AimWhen = "Hold",
AimPart = "Head",
AimVis = false,
AimCircle = true,
AimFov = 150,
AimDist = 350,
AimSmooth = 0,
NoRecoil = false,
NoSpread = false,
InfStamina = false,
Sprint = false,
AutoSprintAlways = false,
WalkOnWater = false,
FakeName = true,
AutoFindMonk = false,
MonkAutoTalk = true,
MonkAutoTalkAll = true,
MonkAutoLearn = true,
MonkLearnLine = "naga",
MonkAlert = true,
FakeNameText = "REZERO HUB",
RainbowName = false,
RainbowBorder = true,
RainbowSpeed = 6,
Fullbright = false,
NoBlur = false,
CustomFOV = false,
ViewFOV = 80,
UnlockZoom = false,
MaxZoom = 120,
ESPDist = 400,
ESPHunt = false,
ESPDeer = false,
ESPSnake = false,
ESPTiger = false,
ESPCroc = false,
ESPBoss = false,
ESPGaruda = false,
ESPNagaFang = false,
ESPMonk = false,
ESPOre = false,
ESPHerb = false,
ESPTree = false,
ESPNpc = false,
ESPPlayer = false,
ESPPlayerDist = 1500,
BoostFPS = false,
ConfigVersion = 4,
MenuToggleKeyName = "RightShift",
}
local RUN_TOGGLES = {
"Mine", "Wood", "Rice", "Sweep", "Train", "AutoFish", "FishBoat", "AutoCastNet",
"Trap", "Herb", "Grave", "Elephant",
"Delivery", "Salt", "Sugarcane", "NagaFangAuto", "NagaScaleAuto", "NagaDropsAuto",
"HuntBoar", "HuntDeer", "HuntSnake", "HuntTiger", "CrocFight", "HuntPreta", "HuntBosses",
"HuntBoss_Garuda", "HuntBoss_TigerSpirit", "HuntBoss_NagaKing", "HuntBoss_BoneKing", "HuntBoss_Jaradee", "HuntBoss_Preta",
"TitleDemonAuto", "AutoFindMonk", "HopFindTiger", "HopFindGaruda", "HopFindAllBosses",
"TrainStrength", "TrainDurability", "TrainAgility", "TrainStamina",
}
local RUN_TOGGLE_SET = {}
for _, k in ipairs(RUN_TOGGLES) do RUN_TOGGLE_SET[k] = true end
local BOSS_TOGGLE_TO_KEY = {
HuntBoss_Garuda = "GarudaWorldBoss",
HuntBoss_TigerSpirit = "TigerSpiritBoss",
HuntBoss_NagaKing = "NagaKingBoss",
HuntBoss_BoneKing = "BoneKing",
HuntBoss_Jaradee = "JaradeeBoss",
HuntBoss_Preta = "PretaBoss",
}
S.BOSS_TOGGLE_TO_KEY = BOSS_TOGGLE_TO_KEY
function S.anyPerBossOn()
if not S.Cfg then return false end
for k in pairs(BOSS_TOGGLE_TO_KEY) do
if S.Cfg[k] == true then return true end
end
return false
end
function S.clearHuntToggles(keepBossToggles)
if not S.Cfg then return end
S.Cfg.HuntBoar, S.Cfg.HuntDeer, S.Cfg.HuntSnake, S.Cfg.CrocFight, S.Cfg.HuntTiger, S.Cfg.HuntPreta = false, false, false, false, false, false
if not keepBossToggles then
S.Cfg.HuntBosses = false
for k in pairs(BOSS_TOGGLE_TO_KEY) do S.Cfg[k] = false end
end
end
local function resetRunToggles()
for _, k in ipairs(RUN_TOGGLES) do S.Cfg[k] = false end
end
local ALL_ACTION_TOGGLES = {
"Mine", "Wood", "Rice", "Sweep", "Train", "AutoFish", "FishBoat", "AutoCastNet", "FishSellAuto",
"Trap", "Herb", "Grave", "Elephant",
"Delivery", "Salt", "Sugarcane", "NagaFangAuto", "NagaScaleAuto", "NagaDropsAuto",
"HuntBoar", "HuntDeer", "HuntSnake", "HuntTiger", "CrocFight", "HuntPreta", "HuntBosses",
"HuntBoss_Garuda", "HuntBoss_TigerSpirit", "HuntBoss_NagaKing", "HuntBoss_BoneKing", "HuntBoss_Jaradee", "HuntBoss_Preta",
"TitleDemonAuto", "AutoFindMonk", "HopFindTiger", "HopFindGaruda", "HopFindAllBosses",
"TrainStrength", "TrainDurability", "TrainAgility", "TrainStamina",
"SpellChain", "InvisKeep", "AutoMeditate",
"AutoEat", "AutoBuyFood", "AutoBuyGear", "AutoSell", "AutoDaily", "AutoLottery",
"AmuletAuto", "NagaGachaAuto", "MerchantAuto",
"AimOn", "BulletTrack", "AutoSprintAlways", "WalkOnWater", "AutoLogin",
}
function S.stopAllTasks()
S.mode = nil
for _, k in ipairs(ALL_ACTION_TOGGLES) do
S.Cfg[k] = false
end
S.Cfg.HopResume = ""
if S.State then
S.State.travelCancel = true
S.State.eating = false
S.State.buyingFood = false
S.State.hopAutoLogin = false
S.State.hopResetTimer = true
S.State.autoBossOneShot = nil
S.State.hopTpInFlight = false
S.State.hopPausedRuntime = false
end
if S.Travel and type(S.Travel.stop) == "function" then
pcall(S.Travel.stop, true)
end
if S.Fish and S.Fish.auto and type(S.Fish.auto.release) == "function" then
pcall(S.Fish.auto.release)
end
if S.Fish and S.Fish.boat and type(S.Fish.boat.keys) == "function" then
pcall(S.Fish.boat.keys)
end
if type(S.setCharSprint) == "function" then
pcall(S.setCharSprint, false)
end
pcall(function() Exec.mouse1(false) end)
S.save()
if S.VUI and type(S.VUI.setStatus) == "function" then
pcall(S.VUI.setStatus, "หยุดการทำงานทั้งหมดแล้ว (พร้อมสั่งงานใหม่)")
end
if S.VUI and type(S.VUI.refreshAll) == "function" then
pcall(S.VUI.refreshAll, true)
end
end
local function copyVal(v)
if type(v) ~= "table" then return v end
local copy = {}
for ik, iv in pairs(v) do copy[ik] = copyVal(iv) end
return copy
end
S.Defaults = Defaults
for k, v in pairs(Defaults) do S.Cfg[k] = copyVal(v) end
S.MineKeepOres = {
leklai = false, nagagem = false, sapphire = false, ruby = false, chad = false,
emerald = false, diamond = false, gold = false, iron = false, copper = false,
}
S.MinePresets = {
legit = { FastMineAnim = false, MineSpeedPct = 100, MineJitterMs = 200, MineNodeDelayMs = 520, MineSmoothTurn = true, MineRandomBreak = true, MineNaturalPick = true },
balanced = { FastMineAnim = false, MineSpeedPct = 100, MineJitterMs = 120, MineNodeDelayMs = 280, MineSmoothTurn = true, MineRandomBreak = true, MineNaturalPick = true },
fast = { FastMineAnim = true, MineSpeedPct = 135, MineJitterMs = 30, MineNodeDelayMs = 90, MineSmoothTurn = false, MineRandomBreak = false, MineNaturalPick = false },
}
function S.applyMinePreset(id)
local p = S.MinePresets[id]
S.Cfg.MinePreset = id
if p then
for k, v in pairs(p) do S.Cfg[k] = v end
end
S.save()
end
local function applyDecodedConfig(dec, skipPersonalCodes)
local applied = 0
if type(dec) ~= "table" then return 0 end
for k, v in pairs(dec) do
if k == "_KeepOres" and type(v) == "table" then
for okk, ov in pairs(v) do
if S.MineKeepOres[okk] ~= nil then S.MineKeepOres[okk] = (ov == true) end
end
elseif S.Defaults[k] ~= nil and not (skipPersonalCodes and (k == "UsedCodes" or k == "RedeemedCodes")) then
if type(S.Defaults[k]) == "table" and type(v) == "table" then
local dst = {}
if k == "NoSell" then
for _, item in ipairs(v) do table.insert(dst, item) end
for kk, vv in pairs(v) do if type(kk) == "string" then dst[kk] = vv end end
else
for dk, dv in pairs(S.Defaults[k]) do dst[dk] = dv end
for kk, vv in pairs(v) do dst[kk] = vv end
end
S.Cfg[k] = dst
applied = applied + 1
elseif type(v) == type(S.Defaults[k]) or k == "PickTarget" then
S.Cfg[k] = v
applied = applied + 1
end
end
end
return applied
end
local function applySideEffects()
if S.QoL then
if type(S.QoL.applyHorseSkin) == "function" then pcall(S.QoL.applyHorseSkin) end
if S.Cfg.BoostFPS == true and type(S.QoL.applySmoothMode) == "function" then
task.spawn(S.QoL.applySmoothMode, true)
end
if type(S.QoL.applyWorldVisuals) == "function" then pcall(S.QoL.applyWorldVisuals) end
if type(S.QoL.applyInfStamina) == "function" then pcall(S.QoL.applyInfStamina) end
if type(S.QoL.applyNameplate) == "function" then pcall(S.QoL.applyNameplate) end
end
if S.XYZ and type(S.XYZ.ApplyConfig) == "function" then
pcall(S.XYZ.ApplyConfig)
end
if S.VUI and type(S.VUI.refreshAll) == "function" then
pcall(S.VUI.refreshAll, true)
end
end
local CFG_PATH = "REZERO_HUB/suwana_cfg.json"
function S.save()
pcall(function()
local payload = {}
for k, v in pairs(S.Cfg) do payload[k] = v end
payload._KeepOres = S.MineKeepOres
payload._HopVisited = S.State.hopVisited
Exec.writeFileSafe(CFG_PATH, HttpService:JSONEncode(payload))
end)
end
function S.saveMenuSettings()
S.Cfg.AutoLoadSavedCfg = true
S.save()
if S.VUI and type(S.VUI.refreshAll) == "function" then
pcall(S.VUI.refreshAll, true)
end
return true
end
function S.load()
local raw = Exec.readFileSafe(CFG_PATH)
if not raw then return end
local ok, dec = pcall(function() return HttpService:JSONDecode(raw) end)
if not ok or type(dec) ~= "table" then return end
if dec.AutoLoadSavedCfg == true then
applyDecodedConfig(dec, false)
S.Cfg.AutoLoadSavedCfg = true
resetRunToggles()
end
local resumeHop = tostring(dec.HopResume or "")
if resumeHop == "tiger" or resumeHop == "garuda" or resumeHop == "both" or resumeHop == "all" or resumeHop:sub(1, 5) == "boss:" then
if resumeHop == "all" then
S.Cfg.HopFindAllBosses = true
S.Cfg.HopBossTarget = "All"
elseif resumeHop:sub(1, 5) == "boss:" then
S.Cfg.HopFindAllBosses = true
S.Cfg.HopBossTarget = resumeHop:sub(6)
elseif resumeHop == "tiger" then
S.Cfg.HopFindTiger = true
elseif resumeHop == "both" then
S.Cfg.HopFindTiger = true
S.Cfg.HopFindGaruda = true
else
S.Cfg.HopFindGaruda = true
end
if type(dec.HopBossTarget) == "string" and dec.HopBossTarget ~= "" then S.Cfg.HopBossTarget = dec.HopBossTarget end
if dec.HopGarudaFallbackSaming ~= nil then S.Cfg.HopGarudaFallbackSaming = (dec.HopGarudaFallbackSaming == true) end
if type(dec.HopGarudaMode) == "string" then S.Cfg.HopGarudaMode = dec.HopGarudaMode end
if tonumber(dec.HopDelaySec) then S.Cfg.HopDelaySec = math.clamp(tonumber(dec.HopDelaySec), 5, 60) end
if dec.HopAutoHuntBoss ~= nil then S.Cfg.HopAutoHuntBoss = (dec.HopAutoHuntBoss == true) end
if type(dec._HopVisited) == "table" then S.State.hopVisited = dec._HopVisited end
S.State.hopAutoLogin = true
dec.HopResume = ""
pcall(function() Exec.writeFileSafe(CFG_PATH, HttpService:JSONEncode(dec)) end)
end
end
function S.exportConfig()
local cfgOut = {}
for k, v in pairs(S.Cfg) do
if k ~= "UsedCodes" and k ~= "RedeemedCodes" then
cfgOut[k] = RUN_TOGGLE_SET[k] and false or copyVal(v)
end
end
local payload = {
v = 1,
hub = "REZEROHUB_SUWANA",
cfg = cfgOut,
keepOres = copyVal(S.MineKeepOres),
}
local ok, jsonStr = pcall(function() return HttpService:JSONEncode(payload) end)
if not ok or type(jsonStr) ~= "string" then return nil end
return "REZERO1:" .. Exec.b64Encode(jsonStr)
end
function S.importConfig(rawStr)
local s = tostring(rawStr or ""):gsub("^%s+", ""):gsub("%s+$", "")
if s == "" then return false, "กรุณาวางโค้ด Config ก่อน" end
local jsonStr = s
if string.sub(s, 1, 8) == "REZERO1:" or string.sub(s, 1, 8) == "XYZHUB1:" then
jsonStr = Exec.b64Decode(string.sub(s, 9))
end
local ok, dec = pcall(function() return HttpService:JSONDecode(jsonStr) end)
if not ok or type(dec) ~= "table" then
return false, "รูปแบบโค้ด Config ไม่ถูกต้อง"
end
if S.Travel and type(S.Travel.stop) == "function" then pcall(S.Travel.stop, true) end
local cfgTbl = (type(dec.cfg) == "table") and dec.cfg or dec
local oresTbl = (type(dec.keepOres) == "table") and dec.keepOres or dec._KeepOres
local count = applyDecodedConfig(cfgTbl, true)
if type(oresTbl) == "table" then
for okk, ov in pairs(oresTbl) do
if S.MineKeepOres[okk] ~= nil then S.MineKeepOres[okk] = (ov == true) end
end
end
if count == 0 then
return false, "ไม่พบค่าตั้งค่าที่ใช้งานได้ในโค้ดนี้"
end
resetRunToggles()
S.save()
applySideEffects()
return true, count
end
function S.resetConfig(preserveCodes)
if S.Travel and type(S.Travel.stop) == "function" then pcall(S.Travel.stop, true) end
local savedUsed = (preserveCodes ~= false) and copyVal(S.Cfg.UsedCodes) or nil
local savedRedeemed = (preserveCodes ~= false) and copyVal(S.Cfg.RedeemedCodes) or nil
for k, v in pairs(S.Defaults) do
S.Cfg[k] = copyVal(v)
end
if savedUsed then S.Cfg.UsedCodes = savedUsed end
if savedRedeemed then S.Cfg.RedeemedCodes = savedRedeemed end
for okk in pairs(S.MineKeepOres) do
S.MineKeepOres[okk] = false
end
resetRunToggles()
S.save()
if S.VUI and type(S.VUI.setStatus) == "function" then pcall(S.VUI.setStatus, "พร้อมใช้งาน") end
applySideEffects()
return true
end
S.load()
end
;(function()
local VUI = S.VUI
local uiParent = Exec.getUiParent()
local okCgV, cgV = pcall(function() return game:GetService("CoreGui") end)
local vuiContainers = {}
if typeof(uiParent) == "Instance" then table.insert(vuiContainers, uiParent) end
local pgV = lp and lp:FindFirstChildOfClass("PlayerGui")
if typeof(pgV) == "Instance" then table.insert(vuiContainers, pgV) end
local huiV = Exec.gethui()
if typeof(huiV) == "Instance" then table.insert(vuiContainers, huiV) end
if okCgV and typeof(cgV) == "Instance" then table.insert(vuiContainers, cgV) end
for _, container in ipairs(vuiContainers) do
if typeof(container) == "Instance" then
for _, gName in ipairs({
"XYZHubUI", "XYZFovOverlay", "XYZSuwanaESP",
}) do
while true do
local old = container:FindFirstChild(gName)
if not old then break end
pcall(function() old:Destroy() end)
if old.Parent then break end
end
end
end
end
VUI.refreshHooks = {}
function VUI.refreshAll(forceAll)
for _, fn in ipairs(VUI.refreshHooks) do
pcall(fn, forceAll)
end
end
function VUI.notify(msg, _dur, col)
if not S.alive then return end
if S.XYZ and type(S.XYZ.Notify) == "function" then
pcall(S.XYZ.Notify, "REZERO HUB", tostring(msg), col)
end
end
function VUI.setStatus(txt)
S.status = tostring(txt or "")
S.State.status = S.status
if type(VUI.onStatusChanged) == "function" then
pcall(VUI.onStatusChanged, S.status)
end
end
function VUI.setOpen(open)
if S.XYZ and type(S.XYZ.SetVisible) == "function" then
pcall(S.XYZ.SetVisible, open)
end
end
end)()
;(function()
local function findRemote(...)
local cur = ReplicatedStorage
for i = 1, select("#", ...) do
if not cur then return nil end
local seg = select(i, ...)
cur = cur:FindFirstChild(seg)
end
return cur
end
S.rem = findRemote
local R = S.R
R.Swing = findRemote("MiningSystem", "Remotes", "SwingRequest")
R.MineFx = findRemote("MiningSystem", "Remotes", "Fx")
R.WoodReq = findRemote("WoodcuttingSystem", "Remotes", "Request")
R.WoodEvt = findRemote("WoodcuttingSystem", "Remotes", "Event")
R.RiceAct = findRemote("RiceFarm", "Remotes", "Action")
R.RiceShop = findRemote("RiceFarm", "Remotes", "Shop")
R.RiceMenu = findRemote("RiceFarm", "Remotes", "PlotMenu")
R.FishAct = findRemote("Fishing", "Remotes", "Action")
R.TrapAct = findRemote("FishingExpansion", "Remotes", "TrapAction")
R.TrapSync = findRemote("FishingExpansion", "Remotes", "TrapSync")
R.NetAct = findRemote("FishingExpansion", "Remotes", "NetAction")
R.NetState = findRemote("FishingExpansion", "Remotes", "NetState")
R.SacredReq = findRemote("SacredScripture", "Remotes", "Request")
R.SacredEvt = findRemote("SacredScripture", "Remotes", "Event")
R.FishShopTrade = findRemote("FishShop", "Trade")
R.FishBuyer = findRemote("FishBuyer", "Trade")
R.RodShop = findRemote("FishingRodSystem", "Remotes", "Shop")
R.ItemTrade = findRemote("ItemBuyer", "Trade")
R.BagAct = findRemote("ThaiBag", "Remotes", "Action")
R.BagSync = findRemote("ThaiBag", "Remotes", "Sync")
R.GroceryBuy = findRemote("GrocerySalesman", "Buy")
R.GroceryPick = findRemote("GrocerySalesman", "BuyPickaxe")
R.ForgeUpgrade = findRemote("PickaxeForge", "Upgrade")
R.WeaponTrade = findRemote("WeaponShop", "Trade")
R.CultReq = findRemote("PhysicalCultivation", "Remotes", "Request")
R.CultEvt = findRemote("PhysicalCultivation", "Remotes", "Event")
R.Rewards = findRemote("PlayerRewards", "Remotes", "Request")
R.GetBalance = findRemote("MoneySystem", "GetBalance")
R.MoneyEvt = findRemote("MoneySystem", "MoneyChanged")
R.GunFire = findRemote("RevolverGun", "Fire")
R.GunReload = findRemote("RevolverGun", "Reload")
R.GunAim = findRemote("RevolverGun", "Aim")
R.GunShot = findRemote("RevolverGun", "Shot")
R.RangeFire = findRemote("RangedWeapons", "Remotes", "Fire")
R.RangeFireAuto = findRemote("RangedWeapons", "Remotes", "FireAuto")
R.RangeArrowHit = findRemote("RangedWeapons", "Remotes", "ArrowHit")
R.RangeReload = findRemote("RangedWeapons", "Remotes", "Reload")
R.RangeDraw = findRemote("RangedWeapons", "Remotes", "Draw")
R.RangeAim = findRemote("RangedWeapons", "Remotes", "Aim")
R.RangeShot = findRemote("RangedWeapons", "Remotes", "Shot")
R.SwordSlash = findRemote("SwordWeapon", "Slash")
R.TigerSword = findRemote("TigerRankSword", "Action")
R.PretaStruggle = findRemote("PretaBoss", "Remotes", "Struggle")
R.TempleSit = findRemote("TempleMeditationRemote")
R.MysterySit = findRemote("MysteryMeditation", "Action")
R.HorseReq = findRemote("HorseMarket", "Request")
R.HorseDismount = findRemote("HorseRide", "DismountRequest")
R.HorseThrottle = findRemote("HorseRide", "ThrottleState")
R.CombatInput = findRemote("Combat", "Remotes", "CombatInput")
R.SkillAct = findRemote("SkillHotbar", "Remotes", "Action")
R.BoatAct = findRemote("BoatSystem", "Remotes", "BoatAction")
R.EmInfo = findRemote("ElephantMission", "Remotes", "GetInfo")
R.EmRent = findRemote("ElephantMission", "Remotes", "Rent")
R.EmAct = findRemote("ElephantMission", "Remotes", "Action")
R.EmState = findRemote("ElephantMission", "Remotes", "State")
R.GraveReq = findRemote("GraveDigging", "Remotes", "Request")
R.GraveEvt = findRemote("GraveDigging", "Remotes", "Event")
R.SpawnSelect = findRemote("SpawnRemotes", "SpawnSelect")
R.DrownDmg = findRemote("DrownDamage")
R.AmuletReq = findRemote("AmuletSystem", "Remotes", "Request")
R.GachaSummon = findRemote("GachaShrine", "Summon")
R.GachaState = findRemote("GachaShrine", "GetState")
R.DeliveryAct = findRemote("ThaiDeliveryJob", "Remotes", "DeliveryAction")
R.DeliveryState = findRemote("ThaiDeliveryJob", "Remotes", "DeliveryState")
R.SaltEvent = findRemote("SaltFarm", "Event")
R.BuyBag = findRemote("GrocerySalesman", "BuyBag")
R.LottoBuy = findRemote("Lottery", "Remotes", "BuyTickets")
R.LottoState = findRemote("Lottery", "Remotes", "RequestState")
R.LottoSync = findRemote("Lottery", "Remotes", "Sync")
R.CookingRF = findRemote("Cooking", "CookRF")
R.NagaBossEvent = findRemote("NagaBoss", "Remotes", "Event")
R.TigerBossEvent = findRemote("TigerSpiritBoss", "Remotes", "Event")
R.TigerBossReq = findRemote("TigerSpiritBoss", "Remotes", "Request")
R.TitleReq = findRemote("TitleSystem", "Remotes", "TitleRequest")
R.TitlePush = findRemote("TitleSystem", "Remotes", "TitlePush")
R.MonkReq = findRemote("WanderingMonk", "Remotes", "Request")
R.MonkEvt = findRemote("WanderingMonk", "Remotes", "Event")
task.defer(function()
local mods = {
{ "FishDB", function() return ReplicatedStorage.Fishing.FishDB end },
{ "ItemDB", function() return ReplicatedStorage.ThaiBag.ItemDB end },
{ "SpellDB", function() return ReplicatedStorage.MagicSpells.SpellDB end },
{ "OreConfig", function() return ReplicatedStorage.MiningSystem.OreConfig end },
{ "AmuletData", function() return ReplicatedStorage.AmuletSystem.AmuletData end },
{ "AmuletConfig", function() return ReplicatedStorage.AmuletSystem.AmuletConfig end },
{ "GachaConfig", function() return ReplicatedStorage.GachaShrine.GachaConfig end },
{ "GraveConfig", function() return ReplicatedStorage.GraveDigging.GraveConfig end },
{ "RiceConfig", function() return ReplicatedStorage.RiceFarm.Config end },
{ "TrapConfig", function() return ReplicatedStorage.FishingExpansion.Config end },
{ "MapData", function() return ReplicatedStorage.MapSystem.MapData end },
{ "DeliveryCfg", function() return ReplicatedStorage.ThaiDeliveryJob.Config end },
{ "SaltCfg", function() return ReplicatedStorage.SaltFarm.SaltConfig end },
{ "LottoCfg", function() return ReplicatedStorage.Lottery.LotteryConfig end },
{ "BagCfg", function() return ReplicatedStorage.ThaiBag.BagConfig end },
{ "RodCfg", function() return ReplicatedStorage.FishingRodSystem.RodConfig end },
{ "WeaponCfg", function() return ReplicatedStorage.WeaponShop.ShopConfig end },
{ "NagaBossCfg", function() return ReplicatedStorage.NagaBoss.NagaBossConfig end },
{ "TigerBossCfg", function() return ReplicatedStorage.TigerSpiritBoss.Config end },
}
for i, m in ipairs(mods) do
if not S.alive then return end
pcall(function() S[m[1]] = require(m[2]()) end)
if i % 6 == 0 then task.wait() end
end
end)
S.GUNS = { Thompson = 100000, FlintlockMusket = 70000, SawedOffShotgun = 60000, Revolver = 50000, Bow = 15000 }
S.AMMO = {
Thompson = { "ThompsonLoaded", "ThompsonAmmo", "SMGLoaded", "SMGAmmo" },
FlintlockMusket = { "MusketLoaded", "MusketAmmo" },
SawedOffShotgun = { "ShotgunLoaded", "ShotgunAmmo" },
Revolver = { "RevolverLoaded", "RevolverAmmo" },
Bow = { "Arrows", "BowAmmo" },
}
S.pickLv = {
{ level = 1, model = "Lv1", tool = "Pickaxe", nameTh = "อีเต้อขุดแร่", power = 20, price = 300, unlock = " · ปลดล็อก เพชร, แร่ทองแดง, แร่เหล็ก, แร่ทองคำ, มรกต" },
{ level = 2, model = "Lv2", tool = "Pickaxe_Gold", nameTh = "อีเต้อทอง", power = 30, price = 2000, unlock = "" },
{ level = 3, model = "Lv3", tool = "Pickaxe_Ruby", nameTh = "อีเต้อทับทิม", power = 40, price = 5000, unlock = "" },
{ level = 4, model = "Lv4", tool = "Pickaxe_Diamond", nameTh = "อีเต้อเพชร", power = 55, price = 10000, unlock = " · ปลดล็อก ชาดผาแดง" },
{ level = 5, model = "Lv5", tool = "Pickaxe_Emerald", nameTh = "อีเต้อมรกต", power = 70, price = 20000, unlock = "" },
{ level = 6, model = "Lv6", tool = "Pickaxe_Obsidian", nameTh = "อีเต้อนิลกาฬ", power = 95, price = 35000, unlock = " · ปลดล็อก ทับทิมสยาม" },
{ level = 7, model = "Lv7", tool = "Pickaxe_Magma", nameTh = "อีเต้อเพลิงลาวา", power = 120, price = 55000, unlock = " · ปลดล็อก ไพลินจันท์" },
{ level = 8, model = "Lv8", tool = "Pickaxe_Thunder", nameTh = "อีเต้ออัสนี", power = 155, price = 85000, unlock = " · ปลดล็อก เหล็กไหล" },
{ level = 9, model = "Lv9", tool = "Pickaxe_Garuda", nameTh = "อีเต้อครุฑทอง", power = 200, price = 130000, unlock = "" },
{ level = 10, model = "Lv10", tool = "Pickaxe_Naga", nameTh = "อีเต้อพญานาค", power = 250, price = 200000, unlock = " · ปลดล็อก แก้วมณีนาคราช" },
}
S.rodDB = {
{ id = "FishingRod_Starter", nameTh = "เบ็ดไม้ไผ่มือใหม่", luck = 0.2, price = 5000, rank = 5000 },
{ id = "FishingRod_Select", nameTh = "เบ็ดไม้ไผ่คัดพิเศษ", luck = 0.7, price = 15000, rank = 15000 },
{ id = "FishingRod_Fiber", nameTh = "เบ็ดไฟเบอร์กลาส", luck = 1.5, price = 25000, rank = 25000 },
{ id = "FishingRod_Carbon", nameTh = "เบ็ดคาร์บอนทองคำ", luck = 2.5, price = 50000, rank = 50000 },
{ id = "FishingRod_Forest", nameTh = "เบ็ดป่าพงไพร", luck = 0.3, price = 80000, rank = 1080000 },
{ id = "FishingRod_Thunder", nameTh = "เบ็ดอัสนี", luck = 0.4, price = 95000, rank = 1095000 },
{ id = "FishingRod_Abyss", nameTh = "เบ็ดสมุทรลึก", luck = 0.5, price = 120000, rank = 1120000 },
{ id = "FishingRod_RoyalBamboo", nameTh = "เบ็ดไผ่ทองหลวง", luck = 0.6, price = 150000, rank = 1150000 },
{ id = "FishingRod_Moon", nameTh = "เบ็ดจันทรา", luck = 0.7, price = 200000, rank = 1200000 },
{ id = "FishingRod_Ember", nameTh = "เบ็ดลาวา", luck = 0.8, price = 250000, rank = 1250000 },
{ id = "FishingRod_Frost", nameTh = "เบ็ดน้ำแข็งสีคราม", luck = 0.9, price = 300000, rank = 1300000 },
{ id = "FishingRod_Garuda", nameTh = "เบ็ดครุฑทอง", luck = 1.0, price = 400000, rank = 1400000 },
{ id = "FishingRod_Lotus", nameTh = "เบ็ดดอกบัว", luck = 1.15, price = 500000, rank = 1500000 },
{ id = "FishingRod_Naga", nameTh = "เบ็ดพญานาค", luck = 1.3, price = 700000, rank = 1700000 },
}
S.rodRank = {}
for _, rd in ipairs(S.rodDB) do S.rodRank[rd.id] = rd.rank end
S.POI_Groups = {
{
cat = "ร้านอาคม (ราคา · ยศ)",
header = "ร้านอาคม · กดเพื่อไป (กดซ้ำ = ยกเลิก)",
items = {
{ name = "ครูอาคมพื้นฐาน · 2 อาคม", pos = Vector3.new(-187, 32, -344), path = { "อาคมพื้นฐาน" } },
{ name = "ครูอาคมระดับกลาง · ยศพัน+ · 3 อาคม", pos = Vector3.new(1399, 16, -323), path = { "อาคมระดับกลาง" } },
{ name = "ครูอาคมระดับสูง · ยศเจ้าพระยา+ · 3 อาคม", pos = Vector3.new(490, 4, -1434), path = { "อาคมระดับสูง" } },
{ name = "เกจิอาจารย์ (สักยันต์) · ยศหลวง+", pos = Vector3.new(1180, 61, -945), path = { "เกจิอาจารย์" } },
{ name = "แท่นอัญเชิญ · ภูเขานาคา (สุ่มม้า/ดาบ)", pos = Vector3.new(0, 780, -7480), path = { "SUWANA_Mystic_Summoning_Shrine" } },
},
},
{
cat = "เมือง (แผนที่ใหม่)",
header = "เมือง (แผนที่ใหม่) · กดซ้ำ = ยกเลิก",
items = {
{ name = "เมือง: เมืองหลวงโชขึ้นนิ", pos = Vector3.new(356, 60, -2299), poiId = "chokhuenni", path = { "SUWANA_TownMarkers", "TownMarker_chokhuenni" } },
{ name = "เมือง: เมืองหลัก Suwana", pos = Vector3.new(433, 60, -2143), poiId = "mainsuwana", path = { "SUWANA_TownMarkers", "TownMarker_mainsuwana" } },
{ name = "เมือง: เมืองสุวรรณ", pos = Vector3.new(-67, 60, -150), poiId = "suwanna", path = { "SUWANA_TownMarkers", "TownMarker_suwanna" } },
{ name = "เมือง: ไร่อ้อยปลายนา", pos = Vector3.new(-3146, 60, 7377), poiId = "farm", path = { "SUWANA_TownMarkers", "TownMarker_farm" } },
{ name = "เมือง: บ้านริมบึง", pos = Vector3.new(4736, 60, -691), poiId = "lake", path = { "SUWANA_TownMarkers", "TownMarker_lake" } },
{ name = "เมือง: หมู่บ้านพรานป่า", pos = Vector3.new(-4545, 60, 3531), poiId = "hunter", path = { "SUWANA_TownMarkers", "TownMarker_hunter" } },
{ name = "เมือง: น้ำตกตะวันตก", pos = Vector3.new(-4254, 60, -300), poiId = "waterfall", path = { "SUWANA_TownMarkers", "TownMarker_waterfall" } },
{ name = "เมือง: เหมืองผาแดง", pos = Vector3.new(-5244, 220, -3750), poiId = "mine", path = { "SUWANA_TownMarkers", "TownMarker_mine" } },
{ name = "เมือง: ทุ่งนาเกลือ", pos = Vector3.new(5000, 60, 3000), poiId = "salt", path = { "SUWANA_TownMarkers", "TownMarker_salt" } },
{ name = "เมือง: ท่าเรือปากน้ำ", pos = Vector3.new(0, 60, 11900), poiId = "port", path = { "SUWANA_TownMarkers", "TownMarker_port" } },
{ name = "เมือง: วัดดอยเมฆ", pos = Vector3.new(834, 483, -5306), poiId = "temple", path = { "SUWANA_TownMarkers", "TownMarker_temple" } },
{ name = "เมือง: ค่ายโจรป่าตะวันออก", pos = Vector3.new(3146, 60, 5630), poiId = "bandit", path = { "SUWANA_TownMarkers", "TownMarker_bandit" } },
{ name = "เมือง: เมืองร้างปล่องฟ้า", pos = Vector3.new(4815, 60, 7613), poiId = "crater", path = { "SUWANA_TownMarkers", "TownMarker_crater" } },
{ name = "เมือง: ป้อมด่านเหนือ", pos = Vector3.new(5943, 60, -6957), poiId = "fort", path = { "SUWANA_TownMarkers", "TownMarker_fort" } },
{ name = "เมือง: ยอดเขาพญานาค", pos = Vector3.new(0, 60, -7180), poiId = "peak", path = { "SUWANA_TownMarkers", "TownMarker_peak" } },
{ name = "เมือง: ถ้ำนาคราช", pos = Vector3.new(-6292, 60, -6782), poiId = "nagacave", path = { "SUWANA_TownMarkers", "TownMarker_nagacave" } },
},
},
{
cat = "ร้านค้า & บริการ",
header = "ร้านค้า & บริการ · กดซ้ำ = ยกเลิก",
items = {
{ name = "ร้านขายของชำ", pos = Vector3.new(287, 18, -246), poiId = "poi_grocery", path = { "ThaiGroceryShop_1800", "พ่อค้าร้านชำ" } },
{ name = "ร้านเสื้อผ้า", pos = Vector3.new(276, 18, -180), path = { "ThaiClothingShop_1800", "คนขายเสื้อผ้า" } },
{ name = "ร้านเบ็ดตกปลา", pos = Vector3.new(-220, 6, 195), poiId = "poi_fishshop", path = { "FishingShop", "เจ้าของร้านประมง" } },
{ name = "ร้านขายอาวุธ", pos = Vector3.new(-24, 21, 927), poiId = "poi_weapon", path = { "SiameseWeaponsShop_1800", "คนขายอาวุธ" } },
{ name = "ตลาดม้า", pos = Vector3.new(-236, 17, -193), poiId = "poi_horse", path = { "ThaiHorseMarket_1800", "คนขายม้า" } },
{ name = "คนขายเรือ / ท่าเรือใหญ่", pos = Vector3.new(-98, 4, 1316), path = { "คนขายเรือ" } },
{ name = "ร้านพระเครื่อง (เซียนพระ)", pos = Vector3.new(-1412, 2, -838), path = { "AmuletShop", "เซียนพระ" } },
{ name = "ร้านอาหารไม้", pos = Vector3.new(-32, 16, 667), path = { "WoodenRestaurant" } },
},
},
{
cat = "จุดรับซื้อ / ขายของ",
header = "จุดรับซื้อ / ขายของ · กดซ้ำ = ยกเลิก",
items = {
{ name = "คนรับขายของ", pos = Vector3.new(-133, 17, 902), poiId = "poi_itembuyer", path = { "คนรับขายของ" } },
{ name = "คนรับซื้อปลา", pos = Vector3.new(-85, 17, 1140), poiId = "poi_fishbuyer", path = { "คนรับซื้อปลา" } },
{ name = "ยุ้งฉาง", pos = Vector3.new(-895, 12, -195), poiId = "poi_granary", path = { "RiceFarm_1800", "Stations", "Station_granary" } },
{ name = "ครกสีข้าว / เตาหุงข้าว", pos = Vector3.new(-804, 12, -195), path = { "RiceFarm_1800", "Stations", "Station_mill" } },
},
},
{
cat = "จุดฟาร์ม / งาน",
header = "จุดฟาร์ม / งาน · กดซ้ำ = ยกเลิก",
items = {
{ name = "ถ้ำแร่ (ปากถ้ำ)", pos = Vector3.new(-963, 31, -871), poiId = "poi_mine", path = { "MiningCaveEntrance" } },
{ name = "ป่าสน (จุดที่ 1)", pos = Vector3.new(-95.6, 18.7, -863), poiId = "poi_wood_1" },
{ name = "ป่าสน (จุดที่ 2)", pos = Vector3.new(865.8, 5.3, 890.5), poiId = "poi_wood_2" },
{ name = "นาข้าว", pos = Vector3.new(-1032, 10, -220), poiId = "poi_rice", path = { "RiceFarm_1800", "Plots" } },
{ name = "ท่าตกปลา", pos = Vector3.new(-300.2, 6, 229.4), poiId = "poi_pier", path = { "FishingPier" } },
{ name = "ลานวัด (ที่วางไม้กวาด)", pos = Vector3.new(-132, 27, -317), poiId = "poi_sweep", path = { "WatThai_2470", "20_ที่วางไม้กวาด" } },
{ name = "หลุมศพโบราณ (สุสาน)", pos = Vector3.new(894, 15, -1018), poiId = "poi_graves", path = { "ThaiCemetery", "DigGraves" } },
{ name = "ป่าสมุนไพร (เก็บของป่า)", pos = Vector3.new(-12, 33, -980), path = { "MarkForest_DeepForest" } },
{ name = "คนดูแลช้าง (ค่ายช้าง)", pos = Vector3.new(-821, 17, 620), poiId = "poi_elephant", path = { "ElephantShop", "คนรับจ้างดูแลช้าง" } },
{ name = "ไร่อ้อย", pos = Vector3.new(-1118, 27, 1021), poiId = "poi_sugarcane", path = { "SugarcaneField_1800" } },
},
},
{
cat = "อาคม / สักยันต์ / ฝึกวิชา",
header = "อาคม / สักยันต์ / ฝึกวิชา · กดซ้ำ = ยกเลิก",
items = {
{ name = "แดนสมาธิ Lv.1", pos = Vector3.new(-1173, 216, -1026), path = { "MeditationZones", "แดนสมาธิ_Lv1" } },
{ name = "แดนสมาธิ Lv.3", pos = Vector3.new(1374, 106, -401), path = { "MeditationZones", "แดนสมาธิ_Lv3" } },
{ name = "โรงฝึกวิชากาย", pos = Vector3.new(229, 18, 940), poiId = "poi_cultivation", path = { "CultivationDojo_1800", "ครูฝึกวิชากาย" } },
},
},
{
cat = "สถานที่สำคัญ",
header = "สถานที่สำคัญ · กดซ้ำ = ยกเลิก",
items = {
{ name = "จุดเกิด / กลางเมือง", pos = Vector3.new(-67, 16, -150), path = { "SpawnLocation" } },
{ name = "วัดไทย (อุโบสถ)", pos = Vector3.new(-180, 24, -339), path = { "WatThai_2470" } },
{ name = "วัดไทย (อุโบสถ 2)", pos = Vector3.new(-141, 25, -280) },
{ name = "ลานเมืองหลวง / ป้ายอันดับโลก", pos = Vector3.new(-79, 15, 798), path = { "WorldLeaderboard" } },
{ name = "ป้ายค่าหัว (Bounty Board)", pos = Vector3.new(-1, 20, 898), path = { "BountyBoard" } },
{ name = "ศาลากลาง / ที่ว่าการ", pos = Vector3.new(95, 14, 796), path = { "SiameseGovernmentOffice_1800" } },
{ name = "โคลอสเซียม (จุดหาคู่ PVP)", pos = Vector3.new(876, 34, -53), path = { "ThaiColosseumArena" } },
},
},
{
cat = "จุดใหม่ในแผนที่ (ร้านสาขา/สถานีเกวียน)",
header = "จุดใหม่ในแผนที่ (ร้านสาขา/สถานีเกวียน) · กดซ้ำ = ยกเลิก",
items = {
{ name = "ร้านขายของชำ (หมู่บ้านพรานป่า)", pos = Vector3.new(-4465.9, 201.2, 3506.1), poiId = "poi_hv_grocery" },
{ name = "ร้านขายอาวุธ (หมู่บ้านพรานป่า)", pos = Vector3.new(-4510.8, 214.9, 3498.2), poiId = "poi_hv_weapon" },
{ name = "คนรับซื้อปลา (หมู่บ้านพรานป่า)", pos = Vector3.new(-4504.2, 176.8, 3562.3), poiId = "poi_hv_fishbuyer" },
{ name = "คนรับขายของ (หมู่บ้านพรานป่า)", pos = Vector3.new(-4602.2, 190.6, 3500.6), poiId = "poi_hv_itembuyer" },
{ name = "ร้านขายอาวุธ (ค่ายโจรป่าตะวันออก)", pos = Vector3.new(3123.6, 90.7, 5553.6), poiId = "poi_bandit_weapon" },
{ name = "ร้านขายอาวุธ (ป้อมด่านเหนือ)", pos = Vector3.new(5887.5, 458.9, -6990), poiId = "poi_fort_weapon" },
{ name = "ร้านขายของชำ (ท่าเรือปากน้ำ)", pos = Vector3.new(429.4, 17, 11413), poiId = "poi_port_grocery" },
{ name = "ร้านขายอาวุธ (ท่าเรือปากน้ำ)", pos = Vector3.new(421.6, 18.9, 11345), poiId = "poi_port_weapon" },
{ name = "ร้านเบ็ดตกปลา (ท่าเรือปากน้ำ)", pos = Vector3.new(410.3, 25.4, 11222), poiId = "poi_port_fishshop" },
{ name = "คนขายเรือ (ท่าเรือปากน้ำ)", pos = Vector3.new(370, 8, 11759.5), poiId = "poi_port_boat" },
{ name = "คนรับซื้อปลา (ท่าเรือปากน้ำ)", pos = Vector3.new(412.7, 16.8, 11444.5), poiId = "poi_port_fishbuyer" },
{ name = "คนรับขายของ (ท่าเรือปากน้ำ)", pos = Vector3.new(415.5, 22.6, 11288), poiId = "poi_port_itembuyer" },
{ name = "สถานีเกวียนประตูตะวันออก", pos = Vector3.new(1811, 31.5, -52.5), poiId = "poi_cart_suwanna_east" },
{ name = "สถานีเกวียนประตูตะวันตก", pos = Vector3.new(-1825.2, 32.9, -158.8), poiId = "poi_cart_suwanna_west" },
{ name = "สถานีเกวียนประตูเหนือ", pos = Vector3.new(-628.2, 40.8, -1775), poiId = "poi_cart_suwanna_north" },
{ name = "สถานีเกวียนไร่อ้อยปลายนา", pos = Vector3.new(-3105.5, 109.9, 7432.8), poiId = "poi_cart_farm" },
{ name = "สถานีเกวียนบ้านริมบึง", pos = Vector3.new(4627.6, 39.6, 97.4), poiId = "poi_cart_lake" },
{ name = "สถานีเกวียนหมู่บ้านพรานป่า", pos = Vector3.new(-4665.6, 132.1, 3189.8), poiId = "poi_cart_hunter" },
{ name = "สถานีเกวียนเหมืองผาแดง", pos = Vector3.new(-5136.1, 230.9, -3705.1),poiId = "poi_cart_mine" },
{ name = "สถานีเกวียนทุ่งนาเกลือ", pos = Vector3.new(4986.5, 29.9, 2901.1), poiId = "poi_cart_salt" },
{ name = "สถานีเกวียนท่าเรือปากน้ำ", pos = Vector3.new(717.7, 108.3, 11205.4), poiId = "poi_cart_port" },
{ name = "สถานีเกวียนวัดดอยเมฆ", pos = Vector3.new(834, 482.7, -5306.3), poiId = "poi_cart_temple" },
},
},
{
cat = "จุดอัปเดตใหม่ & บอส / NPC ใหม่",
header = "จุดอัปเดตใหม่ & บอส / NPC ใหม่ · กดซ้ำ = ยกเลิก",
items = {
{ name = "สถานีตำรวจ (Police Station)", pos = Vector3.new(66.0, 16.0, 796.0) },
{ name = "โรงตีเหล็กผาแดง (ตีบวกอีเต้อ)", pos = Vector3.new(-5429.0, 224.2, -3586.3), path = { "RedCliffForge" } },
{ name = "งานส่งของ (นายบุญมา)", pos = Vector3.new(-161.0, 16.9, -90.0), path = { "ThaiDeliveryJob", "นายบุญมา" } },
{ name = "พระธุดงค์ (Wandering Monk)", pos = Vector3.new(174.7, 17.6, -136.2), path = { "WanderingMonkNPC", "พระธุดงค์" } },
{ name = "ร้านอัญมณี (Gemstone Shop)", pos = Vector3.new(-158.0, 15.0, 890.0) },
{ name = "โรงงานไม้ (Timber Workshop)", pos = Vector3.new(-114.0, 15.0, 906.0) },
{ name = "ร้านค้าเหมืองผาแดง (BFFSHOP)", pos = Vector3.new(-5413.2, 223.8, -3747.8), path = { "BFFSHOP60" } },
{ name = "ศาลพระเก่า (เมืองร้างปล่องฟ้า)", pos = Vector3.new(4789.7, 15.9, 7807.5), path = { "ศาลพระเก่า" } },
{ name = "แท่นบูชาพญานาค (ถ้ำนาคราช)", pos = Vector3.new(-7027.7, 309.6, -6754.9), path = { "บูชาพญานาค" } },
{ name = "บอสราชาโครงกระดูก (Bone King)", pos = Vector3.new(4790.0, 60.0, 7550.0) },
{ name = "บอสจระเข้ยักษ์จระดี (Jaradee)", pos = Vector3.new(4340.0, 16.0, -965.0) },
{ name = "บอสพญานาค (ทางเข้าสนามบอส)", pos = Vector3.new(-6540.0, 246.0, -6262.0) },
{ name = "จุดครุฑ (ค่ายโจรป่าตะวันออก)", pos = Vector3.new(2558.5, 147.1, 5711.3), path = { "ครุฑ2" } },
{ name = "อาจารย์สายขาว (ร้านวิชาสายขาว)", pos = Vector3.new(56.0, 830.0, -7743.0), path = { "อาจารย์สายขาว" } },
{ name = "อาจารย์สายดำ (ร้านวิชาสายดำ)", pos = Vector3.new(3026.5, 102.5, 5650.0), path = { "อาจารย์สายดำ" } },
{ name = "เสือใบ (วิชาลับ Mastery Lv.5)", pos = Vector3.new(2977.6, 113.0, 5800.8), path = { "เสือใบ" } },
{ name = "ทั่งโบราณ ตีคัมภีร์ศักดิ์สิทธิ์ (ปล่องฟ้า)", pos = Vector3.new(5056.0, -5.0, 7508.0), path = { "AbandonedMeteorCity", "AncientForge", "Anvil_1", "AnvilFace" } },
},
},
}
function S.resolvePOI(item)
if item.poiId then
local folder = ReplicatedStorage:FindFirstChild("MapSystem")
local poiF = folder and folder:FindFirstChild("POI")
local v = poiF and poiF:FindFirstChild(item.poiId)
if v and v:IsA("Vector3Value") and v.Value.Magnitude > 1 then
return v.Value
end
end
if item.path then
local cur = workspace
for _, seg in ipairs(item.path) do
cur = cur and cur:FindFirstChild(seg)
end
if cur then
local p = cur:IsA("BasePart") and cur.Position or (cur:IsA("Model") and cur:GetPivot().Position)
if p and p.Magnitude > 1 then return p end
end
end
return item.pos
end
S.NoSellCatalog = {
{ id = "sacred_scripture", label = "คัมภีร์ศักดิ์สิทธิ์ (Sacred Scripture)" },
{ id = "naga_spirit", label = "วิญญาณพญานาค (Naga Spirit)" },
{ id = "garuda_spirit", label = "จิตวิญญาณพญาครุฑ (Garuda Spirit)" },
{ id = "tiger_spirit", label = "จิตวิญญาณเสือสมิง (Tiger Spirit)" },
{ id = "ghost_spirit", label = "วิญญาณผีร้าย (Ghost Spirit)" },
{ id = "naga_fang", label = "เขี้ยวพญานาค (Naga Fang)" },
{ id = "naga_scale", label = "เกล็ดพญานาค" },
{ id = "naga_claw", label = "เล็บพญานาค" },
{ id = "naga_crest", label = "เศษหงอนนาคราช" },
{ id = "naga_core", label = "แก่นเกล็ดนาคราช" },
{ id = "tiger_hide", label = "หนังเสือ" },
{ id = "tiger_meat", label = "เนื้อเสือ" },
{ id = "snake_leather", label = "หนังงู" },
{ id = "snake_meat", label = "เนื้องู" },
{ id = "ore_nagagem", label = "แก้วมณีนาคราช" },
{ id = "grave_royal_gold", label = "เครื่องประดับทองคำราชวงศ์ · 5000 Coins" },
{ id = "ore_leklai", label = "เหล็กไหล" },
{ id = "grave_gold_necklace", label = "สร้อยทองโบราณ · 2800 Coins" },
{ id = "grave_gold_bangle", label = "กำไลทองคำ · 1800 Coins" },
{ id = "grave_jade_ornament", label = "เครื่องประดับหยก · 1300 Coins" },
{ id = "ore_sapphire", label = "ไพลินจันท์" },
{ id = "grave_bronze_mirror", label = "กระจกสำริด · 950 Coins" },
{ id = "ore_ruby", label = "ทับทิมสยาม" },
{ id = "grave_silver_ring", label = "แหวนเงินโบราณ · 700 Coins" },
{ id = "ore_diamond", label = "เพชร · 500 Coins" },
{ id = "croc_leather", label = "หนังจระเข้" },
{ id = "grave_glass_necklace", label = "สร้อยลูกปัดแก้ว · 500 Coins" },
{ id = "ore_emerald", label = "มรกต · 450 Coins" },
{ id = "croc_meat", label = "เนื้อจระเข้" },
{ id = "grave_clay_jar", label = "ไหดินเผาโบราณ · 350 Coins" },
{ id = "boar_hide", label = "หนังหมูป่า" },
{ id = "boar_meat", label = "เนื้อหมูป่า" },
{ id = "grave_wood_comb", label = "หวีไม้โบราณ · 250 Coins" },
{ id = "deer_hide", label = "หนังกวาง" },
{ id = "ore_chad", label = "ชาดผาแดง" },
{ id = "dish_kaeng_lueang_buek", label = "แกงเหลืองปลาบึก · 200 Coins" },
{ id = "grave_bronze_bangle", label = "กำไลสำริด · 180 Coins" },
{ id = "deer_meat", label = "เนื้อกวาง" },
{ id = "grave_copper_coin", label = "เหรียญทองแดงเก่า · 120 Coins" },
{ id = "ore_gold", label = "แร่ทองคำ · 100 Coins" },
{ id = "grave_wood_beads", label = "ลูกปัดไม้ · 85 Coins" },
{ id = "dish_chuchee_pla_suea", label = "ฉู่ฉี่ปลาเสือตอ · 80 Coins" },
{ id = "dish_pad_ped_tiger", label = "ผัดเผ็ดเนื้อเสือ · 80 Coins" },
{ id = "krabi", label = "Golden Krabi" },
{ id = "chada", label = "Chada Crown" },
{ id = "grave_pottery_shard", label = "เศษหม้อดิน · 60 Coins" },
{ id = "ore_iron", label = "แร่เหล็ก · 50 Coins" },
{ id = "WhiteSalt", label = "เกลือขาว" },
{ id = "grave_old_bone", label = "กระดูกเก่า · 45 Coins" },
{ id = "dish_lai_pad_ped", label = "ปลาไหลผัดเผ็ด · 30 Coins" },
{ id = "tomyum", label = "Tom Yum Goong" },
{ id = "garland", label = "Jasmine Garland" },
{ id = "ore_copper", label = "แร่ทองแดง · 30 Coins" },
{ id = "takrut", label = "Protective Takrut" },
{ id = "dish_kaeng_pa_moo", label = "แกงป่าหมูป่า · 30 Coins" },
{ id = "kris", label = "Wavy-Blade Kris" },
{ id = "dish_tomyum_croc", label = "ต้มยำจระเข้ · 30 Coins" },
{ id = "grave_old_cloth", label = "เศษผ้าเก่า · 30 Coins" },
{ id = "dish_khua_kling_croc", label = "คั่วกลิ้งจระเข้ · 30 Coins" },
{ id = "dish_kaeng_lueang_pla", label = "แกงเหลืองปลา · 30 Coins" },
{ id = "wood", label = "ไม้สน · 20 Coins" },
{ id = "RawSalt", label = "เกลือดิบ" },
{ id = "rice_milled", label = "ข้าวสาร" },
{ id = "sticky", label = "Mango Sticky Rice" },
{ id = "dish_pla_phao_khamin", label = "ปลาเผาขมิ้น · 5 Coins" },
{ id = "staff", label = "Wooden Staff" },
{ id = "balm", label = "Herbal Balm" },
{ id = "dish_khao_tom_pla", label = "ข้าวต้มปลา · 5 Coins" },
{ id = "turmeric", label = "ขมิ้น" },
{ id = "dish_het_pad_prik", label = "เห็ดป่าผัดพริก · 5 Coins" },
{ id = "basil", label = "ใบกระเพรา" },
{ id = "pakhaoma", label = "Pakhaoma Cloth" },
{ id = "chili", label = "พริกขี้หนู" },
{ id = "coconut", label = "Coconut Water" },
{ id = "dish_kaprao_moo", label = "ข้าวกะเพราหมูป่า · 5 Coins" },
{ id = "mushroom", label = "เห็ดป่า" },
{ id = "rice", label = "Steamed Rice" },
{ id = "water", label = "Drinking Water" },
{ id = "rice_paddy", label = "ข้าวเปลือก" },
{ id = "rice_seed", label = "เมล็ดพันธุ์ข้าว" },
{ id = "fish_krai", label = "ปลาปลากราย" },
{ id = "fish_lai", label = "ปลาปลาไหลนา" },
{ id = "fish_buek", label = "ปลาปลาบึก" },
{ id = "fish_tiger", label = "ปลาปลาเสือตอ" },
{ id = "fish_golden", label = "ปลาปลาตะเพียนทอง" },
{ id = "fish_sawai", label = "ปลาปลาสวาย" },
{ id = "fish_thepa", label = "ปลาปลาเทพา" },
{ id = "fish_mo", label = "ปลาปลาหมอ" },
{ id = "fish_duk", label = "ปลาปลาดุก" },
{ id = "fish_soi", label = "ปลาปลาสร้อย" },
{ id = "fish_chon", label = "ปลาปลาช่อน" },
{ id = "fish_taphian", label = "ปลาปลาตะเพียน" },
{ id = "fish_tilapia", label = "ปลาปลานิล" },
}
end)()
;(function()
function S.char() return lp and lp.Character end
function S.hrp()
local c = lp and lp.Character
return c and c:FindFirstChild("HumanoidRootPart")
end
function S.hum()
local c = lp and lp.Character
return c and c:FindFirstChildOfClass("Humanoid")
end
function S.getMoney()
local m = tonumber(lp:GetAttribute("Money"))
if not m and S.R.GetBalance then
pcall(function()
local v = S.R.GetBalance:InvokeServer()
if type(v) == "number" then m = v end
end)
end
S.State.money = m or S.State.money or 0
return S.State.money
end
S.Inv.hotbar = S.Inv.hotbar or {}
S.Inv.fav = S.Inv.fav or {}
S.Inv.seq = S.Inv.seq or 0
if S.R.BagSync and S.R.BagSync:IsA("RemoteEvent") then
S.trackConn(S.R.BagSync.OnClientEvent:Connect(function(payload)
if type(payload) == "table" then
if type(payload.rev) == "number" and S.Inv.rev and payload.rev < S.Inv.rev then
return
end
if type(payload.rev) == "number" then S.Inv.rev = payload.rev end
S.Inv.bag = payload.slots or payload.bag or payload
if type(payload.hotbar) == "table" then S.Inv.hotbar = payload.hotbar end
S.Inv.fav = type(payload.fav) == "table" and payload.fav or {}
S.Inv.holdU = payload.holdU
S.Inv.cap = tonumber(payload.cap or payload.maxSlots) or tonumber(lp:GetAttribute("BagSlots")) or tonumber(lp:GetAttribute("BagCapacity")) or 50
S.Inv.at = tick()
S.Inv.seq = (S.Inv.seq or 0) + 1
end
end))
if S.R.BagAct then
task.spawn(function() pcall(function() S.R.BagAct:FireServer("ready") end) end)
end
end
function S.refreshInv(force)
if not force and tick() - S.Inv.at < 0.8 and next(S.Inv.bag) ~= nil then
return S.Inv.bag, S.Inv.cap
end
local cap = tonumber(lp:GetAttribute("BagSlots")) or tonumber(lp:GetAttribute("BagCapacity")) or 50
local raw = lp:GetAttribute("BagData") or lp:GetAttribute("ThaiBag")
if type(raw) == "string" and #raw > 1 then
local ok, dec = pcall(function() return HttpService:JSONDecode(raw) end)
if ok and type(dec) == "table" then
S.Inv.bag = dec.slots or dec.bag or dec
if type(dec.hotbar) == "table" then S.Inv.hotbar = dec.hotbar end
if type(dec.fav) == "table" then S.Inv.fav = dec.fav end
if dec.holdU ~= nil then S.Inv.holdU = dec.holdU end
S.Inv.cap = cap
S.Inv.at = tick()
S.Inv.seq = (S.Inv.seq or 0) + 1
return S.Inv.bag, S.Inv.cap
end
end
if S.R.BagAct and (force or next(S.Inv.bag) == nil) then
local beforeSeq = S.Inv.seq or 0
pcall(function() S.R.BagAct:FireServer("ready") end)
local waitStart = tick()
while S.alive and (S.Inv.seq or 0) == beforeSeq and tick() - waitStart < 0.6 do
task.wait(0.05)
end
end
S.Inv.cap = cap
return S.Inv.bag, S.Inv.cap or cap
end
function S.bagCount(itemId)
local bag = S.refreshInv()
local n = 0
for _, slot in pairs(bag) do
if type(slot) == "table" and tostring(slot.id) == itemId then
n = n + (tonumber(slot.q or slot.qty or slot.count) or 1)
end
end
return n
end
function S.bagFind(itemId)
local bag, cap = S.refreshInv()
for i = 1, cap do
local slot = bag[i] or bag[tostring(i)]
if type(slot) == "table" and tostring(slot.id) == itemId then
return i, slot
end
end
for idx, slot in pairs(bag) do
if type(slot) == "table" and tostring(slot.id) == itemId then
return tonumber(idx) or idx, slot
end
end
return nil
end
function S.bagUsed()
local bag, cap = S.refreshInv()
local u = 0
for i = 1, cap do
local slot = bag[i] or bag[tostring(i)]
if type(slot) == "table" and slot.id then u = u + 1 end
end
return u, cap
end
function S.bagFull()
local u, cap = S.bagUsed()
return u >= cap
end
function S.hasTool(toolName)
local c = S.char()
local bp = lp:FindFirstChildOfClass("Backpack")
if (c and c:FindFirstChild(toolName)) or (bp and bp:FindFirstChild(toolName)) then return true end
local attr = lp:GetAttribute("ThaiBagTool_" .. toolName)
if attr == true or (type(attr) == "number" and attr > 0) then return true end
if S.bagFind("tool_" .. toolName) or S.bagFind(toolName) then return true end
return false
end
S._lastBagActAt = S._lastBagActAt or 0
function S.unequipTool()
local h = S.hum()
if h then pcall(function() h:UnequipTools() end) end
if S.R.BagAct then
S._lastBagActAt = os.clock()
pcall(function() S.R.BagAct:FireServer("unequip", "hand") end)
end
end
local function getLiveInvTable()
if S._invClientTbl and type(rawget(S._invClientTbl, "bag")) == "table" then
return S._invClientTbl
end
if type(filtergc) == "function" then
local okG, tbl = pcall(filtergc, "table", { Keys = { "bag", "hotbar" } }, true)
if okG and type(tbl) == "table" and type(rawget(tbl, "bag")) == "table" then
S._invClientTbl = tbl
return tbl
end
end
return nil
end
function S.equipBagItem(toolName)
local c = S.char()
local h = S.hum()
if not c or not h or h.Health <= 0 then return nil end
local cur = c:FindFirstChildOfClass("Tool")
if cur and cur.Name == toolName then return cur end
local bp = lp:FindFirstChildOfClass("Backpack")
local t = bp and bp:FindFirstChild(toolName)
if t then
pcall(function() h:EquipTool(t) end)
task.wait(0.08)
cur = c:FindFirstChild(toolName)
if cur then return cur end
end
if S.R.BagAct then
local targetId = "tool_" .. toolName
local idx, slot = S.bagFind(targetId)
if not idx then idx, slot = S.bagFind(toolName) end
if not idx then
local liveInv = getLiveInvTable()
if liveInv and type(liveInv.bag) == "table" then
for k, v in pairs(liveInv.bag) do
if type(v) == "table" and (v.id == targetId or v.id == toolName) then
idx, slot = k, v
break
end
end
end
end
local function waitBagCooldown()
local gap = os.clock() - (S._lastBagActAt or 0)
if gap < 0.56 then task.wait(0.56 - gap) end
c = S.char()
h = S.hum()
if not c or not h or h.Health <= 0 then return false end
return true
end
if idx and slot then
local cap = S.Inv.cap or 50
local nIdx = tonumber(idx)
if nIdx and nIdx > cap then
if not waitBagCooldown() then return nil end
local hs = (nIdx >= 71 and nIdx <= 75) and (nIdx - 70) or math.clamp(nIdx - cap, 1, 5)
S._lastBagActAt = os.clock()
pcall(function() S.R.BagAct:FireServer("hot", hs) end)
for _ = 1, 10 do
task.wait(0.05)
local eq = c:FindFirstChild(toolName)
if eq then return eq end
end
end
if not waitBagCooldown() then return nil end
if c:FindFirstChild(toolName) then return c:FindFirstChild(toolName) end
S._lastBagActAt = os.clock()
pcall(function() S.R.BagAct:FireServer("equip", idx, slot.id) end)
for _ = 1, 14 do
task.wait(0.05)
local eq = c:FindFirstChild(toolName)
if eq then return eq end
end
end
local liveInv = getLiveInvTable()
local hotTbl = (liveInv and type(liveInv.hotbar) == "table") and liveInv.hotbar or S.Inv.hotbar
for hs = 1, 5 do
local hEntry = hotTbl[hs] or hotTbl[tostring(hs)]
local hid = type(hEntry) == "table" and tostring(hEntry.id or "") or tostring(hEntry or "")
if hid == targetId or hid == toolName then
if not waitBagCooldown() then return nil end
S._lastBagActAt = os.clock()
pcall(function() S.R.BagAct:FireServer("hot", hs) end)
for _ = 1, 10 do
task.wait(0.05)
local eq = c:FindFirstChild(toolName)
if eq then return eq end
end
end
end
end
return nil
end
function S.useBagItem(itemId)
if not S.R.BagAct then return false end
local idx, slot = S.bagFind(itemId)
if not idx then
S.refreshInv(true)
idx, slot = S.bagFind(itemId)
end
if idx and slot then
pcall(function() S.R.BagAct:FireServer("use", idx, slot.id) end)
return true
end
return false
end
function S.bestPickLevel()
local attrLv = tonumber(lp:GetAttribute("PickaxeLevel")) or 0
local bestLv, bestTool = attrLv, (S.pickLv[attrLv] and S.pickLv[attrLv].tool or "Pickaxe")
for i = #S.pickLv, 1, -1 do
local p = S.pickLv[i]
if S.hasTool(p.tool) then
if i > bestLv then bestLv, bestTool = i, p.tool end
break
end
end
return bestLv, bestTool
end
function S.bestRod()
local choice = S.Cfg.FishRod
if choice and choice ~= "" and S.hasTool(choice) then
return choice
end
local best, bestR = nil, -1
for _, rd in ipairs(S.rodDB) do
if S.hasTool(rd.id) and rd.rank > bestR then
bestR = rd.rank
best = rd.id
end
end
if not best then
local c, bp = S.char(), lp:FindFirstChildOfClass("Backpack")
for _, cont in ipairs({ c, bp }) do
if cont then
for _, t in ipairs(cont:GetChildren()) do
if t:IsA("Tool") and t.Name:find("FishingRod") then return t.Name end
end
end
end
end
return best
end
local FARM_KEYS = {
Mine = true, Wood = true, Rice = true, Sweep = true,
Trap = true, Herb = true, Grave = true, Elephant = true,
Train = true, DayLoop = true,
Delivery = true, Salt = true, Sugarcane = true,
}
local MODE_LABELS = {
Mine = "ขุดแร่",
Wood = "ตัดไม้สน",
Rice = "ทำนาข้าว",
Sweep = "กวาดลานวัด",
Trap = "ไซดักปลา",
Herb = "เก็บสมุนไพร",
Grave = "ขุดหลุมศพ",
Elephant = "ดูแลช้าง",
Train = "ฝึกวิชากาย",
DayLoop = "ฟาร์มวนทั้งวัน",
Delivery = "ส่งของ (นายบุญมา)",
Salt = "ทำนาเกลือ",
Sugarcane = "ตัดอ้อย",
}
function S.setMode(key, on)
if S.Travel and S.Travel.stop then S.Travel.stop(true) end
if not on then
if S.Cfg[key] ~= nil then S.Cfg[key] = false end
if S.mode == key then
S.mode = nil
S.VUI.setStatus("พร้อมใช้งาน")
end
if S.QoL and type(S.QoL.applyInfStamina) == "function" then pcall(S.QoL.applyInfStamina) end
S.VUI.refreshAll()
S.save()
return
end
for k in pairs(FARM_KEYS) do
if k ~= key then S.Cfg[k] = false end
end
S.Cfg.NagaFangAuto = false
S.Cfg.NagaScaleAuto = false
S.Cfg.NagaDropsAuto = false
S.Cfg.AutoFish = false
S.Cfg.FishBoat = false
S.Cfg.AutoCastNet = false
S.Cfg.TitleDemonAuto = false
S.Cfg.AutoFindMonk = false
if S.clearHuntToggles then S.clearHuntToggles(false) end
S.Cfg[key] = true
S.mode = key
S.State.travelCancel = false
if S.QoL and type(S.QoL.applyInfStamina) == "function" then pcall(S.QoL.applyInfStamina) end
S.VUI.setStatus("เริ่มทำงาน: " .. (MODE_LABELS[key] or tostring(key)))
S.VUI.refreshAll()
S.save()
end
end)()
;(function()
local Travel = {}
S.Travel = Travel
local travelSeq = 0
local activeRideDir = nil
local activeRideDirUntil = 0
local activeWalkTarget = nil
local activeWalkUntil = 0
local tweenHorseSyncPos = nil
local cachedRideState = nil
local shouldBypassRideLimit = nil
local noclipWaterRC = RaycastParams.new()
noclipWaterRC.FilterType = Enum.RaycastFilterType.Include
noclipWaterRC.FilterDescendantsInstances = { workspace.Terrain }
noclipWaterRC.IgnoreWater = false
local function probeWaterSurfaceY(pos)
if not pos then return nil end
local sy = math.max(pos.Y + 8, 16)
local h = workspace:Raycast(Vector3.new(pos.X, sy, pos.Z), Vector3.new(0, -56, 0), noclipWaterRC)
if h and h.Material == Enum.Material.Water then
return h.Position.Y
end
return nil
end
local function probeOpenWaterY(pos)
local wY = probeWaterSurfaceY(pos)
if not wY then return nil end
local rcDry = RaycastParams.new()
rcDry.FilterType = Enum.RaycastFilterType.Exclude
rcDry.RespectCanCollide = true
rcDry.IgnoreWater = true
local hm = Travel.isMounted and Travel.isMounted()
rcDry.FilterDescendantsInstances = hm and { S.char(), hm } or (S.char() and { S.char() } or {})
local sy = math.max(pos.Y + 4, wY + 26)
local dHit = workspace:Raycast(Vector3.new(pos.X, sy, pos.Z), Vector3.new(0, -(sy - wY + 6), 0), rcDry)
if dHit and dHit.Instance and dHit.Position.Y >= wY - 0.65 and (dHit.Normal.Y >= 0.45 or dHit.Instance:IsA("BasePart")) then
return nil
end
return wY
end
function Travel.shouldAvoidCrocs()
if S.Cfg.CrocFight == true or (S.anyHuntOn and S.anyHuntOn()) then return false end
return true
end
function Travel.findNearestCroc(pos, maxDist)
if not pos then return nil, math.huge end
local lim = maxDist or 52
local bestP, bestD = nil, lim
local seen = {}
local function scanM(m)
if not m or seen[m] then return end
seen[m] = true
if m:GetAttribute("Dead") == true or tostring(m:GetAttribute("State") or "") == "Dead" then return end
local hp = tonumber(m:GetAttribute("HP")) or tonumber(m:GetAttribute("Health"))
local ch = m:FindFirstChildOfClass("Humanoid")
if (hp ~= nil and hp <= 0) or (ch and ch.Health <= 0) then return end
if ch == nil and hp == nil and not (m:FindFirstChild("CrocRoot") or m:FindFirstChildOfClass("AnimationController")) then return end
local cr = m:FindFirstChild("CrocRoot") or m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
if cr and cr:IsA("BasePart") and cr.Position.Y >= -55 then
local d = (cr.Position - pos).Magnitude
if d < bestD then bestD = d; bestP = cr.Position end
end
end
local cf = workspace:FindFirstChild("Crocodiles")
if cf then
for _, m in ipairs(cf:GetChildren()) do
if m:IsA("Model") then scanM(m) end
end
end
for _, m in ipairs(gTag("Crocodile")) do
if m:IsA("Model") then scanM(m) end
end
return bestP, bestD
end
local lastRideHookTryAt = 0
local hookedRideMoveVec = setmetatable({}, { __mode = "k" })
local hookedRideLimit = setmetatable({}, { __mode = "k" })
local controlsHookObj, origControlsGetMove = nil, nil
local function ensureControlsMoveHook()
if controlsHookObj and origControlsGetMove and type(controlsHookObj.GetMoveVector) == "function" then
return true
end
local ps = lp and lp:FindFirstChild("PlayerScripts")
local pm = ps and ps:FindFirstChild("PlayerModule")
if not pm then return false end
local okC, ctrl = pcall(function() return require(pm):GetControls() end)
if not okC or type(ctrl) ~= "table" or type(ctrl.GetMoveVector) ~= "function" then
return false
end
controlsHookObj = ctrl
origControlsGetMove = ctrl.GetMoveVector
ctrl.GetMoveVector = function(self, ...)
if S.alive and Travel.isMounted() then
if tweenHorseSyncPos then
return Vector3.zero
elseif activeRideDir and activeRideDir.Magnitude > 0.05 and (activeRideDirUntil == 0 or tick() <= activeRideDirUntil) then
local cam = workspace.CurrentCamera
if cam then
local lk = cam.CFrame.LookVector
local fwd = Vector3.new(lk.X, 0, lk.Z)
if fwd.Magnitude < 0.05 then
local up = cam.CFrame.UpVector
fwd = Vector3.new(up.X, 0, up.Z)
end
local rt = cam.CFrame.RightVector
local rgt = Vector3.new(rt.X, 0, rt.Z)
if fwd.Magnitude > 0.01 and rgt.Magnitude > 0.01 then
local fU, rU = fwd.Unit, rgt.Unit
local v = Vector3.new(activeRideDir:Dot(rU), 0, -activeRideDir:Dot(fU))
return (v.Magnitude > 1) and v.Unit or v
end
end
end
end
return origControlsGetMove(self, ...)
end
return true
end
table.insert(S.cleanup, function()
if controlsHookObj and origControlsGetMove then
pcall(function() controlsHookObj.GetMoveVector = origControlsGetMove end)
controlsHookObj, origControlsGetMove = nil, nil
end
end)
local function ensureRideHook()
local ctrlHooked = ensureControlsMoveHook()
local fnHook = typeof(hookfunction) == "function" and hookfunction or nil
local fnConns = Exec.getconnections or (typeof(getconnections) == "function" and getconnections or nil)
if not fnHook or not fnConns or type(debug) ~= "table" or type(debug.getupvalues) ~= "function" then
return ctrlHooked
end
local stepFns = {}
local okC, conns = pcall(fnConns, RunService.PreSimulation)
if okC and type(conns) == "table" then
for _, conn in ipairs(conns) do
if conn and type(conn.Function) == "function" then
table.insert(stepFns, conn.Function)
end
end
end
local hum = S.hum()
if hum then
local okS, sConns = pcall(fnConns, hum.Seated)
if okS and type(sConns) == "table" then
for _, conn in ipairs(sConns) do
local fn = conn and conn.Function
if type(fn) == "function" then
local okU, uvs = pcall(debug.getupvalues, fn)
if okU and type(uvs) == "table" then
for _, uv in pairs(uvs) do
if type(uv) == "function" and debug.info and debug.info(uv, "n") == "startRide" then
local okU2, uvs2 = pcall(debug.getupvalues, uv)
if okU2 and type(uvs2) == "table" then
for _, uv2 in pairs(uvs2) do
if type(uv2) == "function" and debug.info(uv2, "n") == "stepRide" then
table.insert(stepFns, uv2)
end
end
end
end
end
end
end
end
end
end
for _, fn in ipairs(stepFns) do
local okU, uvs = pcall(debug.getupvalues, fn)
if okU and type(uvs) == "table" then
local hasRideTbl = false
local moveFn, limitFn = nil, nil
for idx, uv in pairs(uvs) do
if type(uv) == "table" and rawget(uv, "horse") and rawget(uv, "velocity") then
hasRideTbl = true
cachedRideState = uv
elseif type(uv) == "function" and debug.info then
local okI, nm = pcall(debug.info, uv, "n")
if okI and nm == "getMoveVector" then moveFn = uv
elseif okI and nm == "limitByObstacles" then limitFn = uv end
elseif idx == 4 and type(uv) == "function" and not moveFn then
moveFn = uv
elseif idx == 9 and type(uv) == "function" and not limitFn then
limitFn = uv
end
end
if moveFn and (hasRideTbl or limitFn) then
if not hookedRideMoveVec[moveFn] then
local origFn
local okH, resH = pcall(fnHook, moveFn, function(...)
if S.alive then
if tweenHorseSyncPos then
return Vector3.zero
elseif activeRideDir and activeRideDir.Magnitude > 0.05 and (activeRideDirUntil == 0 or tick() <= activeRideDirUntil) then
return activeRideDir
end
end
return origFn(...)
end)
if okH and typeof(resH) == "function" then
origFn = resH
hookedRideMoveVec[moveFn] = true
end
end
if limitFn and not hookedRideLimit[limitFn] then
local origLim
local okL, resL = pcall(fnHook, limitFn, function(rs, vel, dt, decel, ...)
if S.alive and shouldBypassRideLimit and shouldBypassRideLimit(rs, vel) then
return vel, false
end
return origLim(rs, vel, dt, decel, ...)
end)
if okL and typeof(resL) == "function" then
origLim = resL
hookedRideLimit[limitFn] = true
end
end
if hookedRideMoveVec[moveFn] then
return true
end
end
end
end
return ctrlHooked
end
function Travel.getRideState()
if cachedRideState and type(cachedRideState) == "table" and cachedRideState.horse and cachedRideState.horse.Parent then
return cachedRideState
end
local fnConns = Exec.getconnections or (typeof(getconnections) == "function" and getconnections or nil)
if fnConns and type(debug) == "table" and type(debug.getupvalues) == "function" then
local okC, conns = pcall(fnConns, RunService.PreSimulation)
if okC and type(conns) == "table" then
for _, conn in ipairs(conns) do
if conn and type(conn.Function) == "function" then
local okU, uvs = pcall(debug.getupvalues, conn.Function)
if okU and type(uvs) == "table" then
for _, uv in pairs(uvs) do
if type(uv) == "table" and rawget(uv, "horse") and rawget(uv, "velocity") then
cachedRideState = uv
return uv
end
end
end
end
end
end
end
return nil
end
function Travel.stop(silent)
travelSeq = travelSeq + 1
S.State.travelCancel = true
S.State.travelBusy = false
S.State.travelGoal = nil
activeRideDir = nil
activeWalkTarget = nil
activeWalkUntil = 0
tweenHorseSyncPos = nil
local h, r = S.hum(), S.hrp()
if h then
pcall(function() h:Move(Vector3.zero, false) end)
if r then pcall(function() h:MoveTo(r.Position) end) end
end
if not silent then
S.VUI.setStatus("หยุดเดินทาง")
end
end
function Travel.setRideDir(dirVec, maxDur)
if dirVec and typeof(dirVec) == "Vector3" and Vector3.new(dirVec.X, 0, dirVec.Z).Magnitude > 0.05 then
ensureRideHook()
activeRideDir = Vector3.new(dirVec.X, 0, dirVec.Z).Unit
activeRideDirUntil = tick() + (tonumber(maxDur) or 0.45)
if S.R and S.R.HorseThrottle then pcall(function() S.R.HorseThrottle:FireServer(true) end) end
else
activeRideDir = nil
activeRideDirUntil = 0
end
end
function Travel.getMyHorse()
local active = tostring(lp:GetAttribute("HorseActive") or "")
if active ~= "" then
local direct = workspace:FindFirstChild("Horse_" .. active .. "_" .. tostring(lp.UserId))
if direct and direct:IsA("Model") then return direct end
end
for _, m in ipairs(CollectionService:GetTagged("RideableHorse")) do
if m:IsA("Model") and m:IsDescendantOf(workspace) then
if m:GetAttribute("OwnerUserId") == lp.UserId or m.Name:find("_" .. tostring(lp.UserId)) then
return m
end
end
end
for _, m in ipairs(workspace:GetChildren()) do
if m:IsA("Model") and (m.Name:find("^Horse_") or m.Name == "ม้านิลมังกร") then
if m:GetAttribute("OwnerUserId") == lp.UserId or m.Name:find("_" .. tostring(lp.UserId)) then
return m
end
end
end
return nil
end
function Travel.isMounted()
local h = S.hum()
if not h or not h.SeatPart then return nil end
local seat = h.SeatPart
local m = seat:FindFirstAncestorOfClass("Model")
if m and m:IsDescendantOf(workspace) and (CollectionService:HasTag(m, "RideableHorse") or m.Name:find("^Horse_") or m.Name == "ม้านิลมังกร") then
return m, seat
end
return nil
end
function Travel.dismountHorse()
local m = Travel.isMounted()
local c = S.char()
local ph = c and tostring(c:GetAttribute("HorseMountPhase") or "") or ""
local function tapMobileDismountBtn(allowVimFallback)
local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
local hintGui = pg and pg:FindFirstChild("HorseRideHint")
local btn = hintGui and hintGui:FindFirstChild("DismountButton", true)
if btn and btn.Visible then
if Exec.firesignal then
pcall(Exec.firesignal, btn.Activated)
pcall(Exec.firesignal, btn.MouseButton1Click)
end
if Exec.getconnections then
for _, sig in ipairs({ btn.Activated, btn.MouseButton1Click }) do
local okC, conns = pcall(Exec.getconnections, sig)
if okC and type(conns) == "table" then
for _, conn in ipairs(conns) do pcall(function() conn:Fire() end) end
end
end
end
if allowVimFallback then
pcall(function()
local vSvc = VIM or game:GetService("VirtualInputManager")
local sz = btn.AbsoluteSize
if vSvc and sz.X > 4 and sz.Y > 4 then
local ap = btn.AbsolutePosition
local insetY = 0
if not hintGui.IgnoreGuiInset then
local okG, tl = pcall(function() return game:GetService("GuiService"):GetGuiInset() end)
insetY = (okG and tl and tl.Y) or 36
end
local cx = math.floor(ap.X + sz.X * 0.5)
local cy = math.floor(ap.Y + sz.Y * 0.5 + insetY)
if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
vSvc:SendTouchEvent(95, 0, true, cx, cy, 0)
task.wait(0.03)
vSvc:SendTouchEvent(95, 2, false, cx, cy, 0)
else
vSvc:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
task.wait(0.03)
vSvc:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
end
end
end)
end
end
end
if m or ph == "Ride" or ph == "Mount" or (c and c:GetAttribute("HorseDismountPending") == true) then
if S.R.HorseThrottle then pcall(function() S.R.HorseThrottle:FireServer(false) end) end
if S.R.HorseDismount then pcall(function() S.R.HorseDismount:FireServer() end) end
tapMobileDismountBtn(false)
for step = 1, 24 do
task.wait(0.1)
if (step == 5 or step == 12) and Travel.isMounted() then
if S.R.HorseDismount then pcall(function() S.R.HorseDismount:FireServer() end) end
tapMobileDismountBtn(true)
end
c = S.char()
ph = c and tostring(c:GetAttribute("HorseMountPhase") or "") or ""
local pend = c and c:GetAttribute("HorseDismountPending") == true
if not Travel.isMounted() and ph == "" and not pend then break end
end
local h = S.hum()
if h then
pcall(function()
h:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
if h.JumpPower <= 1 then h.JumpPower = 50 end
if h.JumpHeight <= 0.5 then h.JumpHeight = 7.2 end
end)
if Travel.isMounted() or h.Sit then
pcall(function()
h.Sit = false
h.Jump = true
end)
task.wait(0.15)
end
end
end
end
function Travel.isInsideMiningCaveFloor(pos)
if not pos or pos.Y >= 58 then return false end
if Travel.isInAmuletCave and Travel.isInAmuletCave(pos) then return false end
if not (pos.X <= -970 and pos.X >= -1460 and pos.Z <= -840 and pos.Z >= -1260) then return false end
if pos.Y < 32 then return true end
local rcRoof = RaycastParams.new()
rcRoof.FilterType = Enum.RaycastFilterType.Include
rcRoof.FilterDescendantsInstances = { workspace.Terrain }
rcRoof.IgnoreWater = true
return workspace:Raycast(pos + Vector3.new(0, 2.5, 0), Vector3.new(0, 52, 0), rcRoof) ~= nil
end
function Travel.isInMiningCavePos(pos)
if not pos or pos.Y >= 95 then return false end
if Travel.isInAmuletCave and Travel.isInAmuletCave(pos) then return false end
if Travel.isInsideMiningCaveFloor(pos) then return true end
local inBox = (pos.X <= -968 and pos.X >= -1460 and pos.Z <= -840 and pos.Z >= -1260)
local atMouth = (Vector3.new(pos.X + 966, 0, pos.Z + 872).Magnitude < 55)
return inBox or atMouth
end
function Travel.isInRedCliffPos(pos)
if not pos then return false end
return pos.X <= -5060 and pos.X >= -5900 and pos.Z <= -3350 and pos.Z >= -4000
end
function Travel.isInNoHorseZone(pos)
if not pos then return false end
if Travel.isInAmuletCave and Travel.isInAmuletCave(pos) then return true end
if Travel.isInMiningCave and Travel.isInMiningCave(pos) then return true end
if Travel.isInMiningCavePos(pos) then return true end
if Travel.isInRedCliffPos(pos) then return true end
return false
end
local FALLBACK_CARRIAGE_STATIONS = {
Vector3.new(-5136.1, 230.9, -3705.1),
Vector3.new(1811, 31.5, -52.5),
Vector3.new(-1825.2, 32.9, -158.8),
Vector3.new(-628.2, 40.8, -1775),
Vector3.new(-3105.5, 109.9, 7432.8),
Vector3.new(4627.6, 39.6, 97.4),
Vector3.new(-4665.6, 132.1, 3189.8),
Vector3.new(4986.5, 29.9, 2901.1),
Vector3.new(717.7, 108.3, 11205.4),
Vector3.new(834, 482.7, -5306.3),
}
local cachedCarriageStations, cachedCarriageAt = nil, 0
function Travel.getCarriageStations()
if cachedCarriageStations and tick() - cachedCarriageAt < 8 then
return cachedCarriageStations
end
local list = {}
local folder = workspace:FindFirstChild("SUWANA_CarriageStations")
if folder then
for _, st in ipairs(folder:GetChildren()) do
local okP, piv = pcall(function() return st:GetPivot().Position end)
if okP and typeof(piv) == "Vector3" then
table.insert(list, piv)
end
end
end
if #list == 0 then
list = FALLBACK_CARRIAGE_STATIONS
end
cachedCarriageStations = list
cachedCarriageAt = tick()
return list
end
function Travel.isNearCarriageStation(pos, padRad)
if not pos then return false, nil end
local lim = tonumber(padRad) or 36
for _, stPos in ipairs(Travel.getCarriageStations()) do
local flatD = Vector3.new(pos.X - stPos.X, 0, pos.Z - stPos.Z).Magnitude
if flatD <= lim and math.abs(pos.Y - stPos.Y) < 40 then
return true, stPos
end
end
return false, nil
end
local function hasSolidRoofAbove(pt, chkRC)
for _, off in ipairs({ Vector3.zero, Vector3.new(4, 0, 0), Vector3.new(-4, 0, 0), Vector3.new(0, 0, 4), Vector3.new(0, 0, -4) }) do
local rh = workspace:Raycast(pt + off + Vector3.new(0, 2.5, 0), Vector3.new(0, 62, 0), chkRC)
if rh and rh.Instance and rh.Instance.CanCollide and not rh.Instance:IsA("Terrain") then
local rn = rh.Instance.Name:lower()
local pn = rh.Instance.Parent and rh.Instance.Parent.Name:lower() or ""
if not (rn:find("tree", 1, true) or rn:find("leaf", 1, true) or rn:find("leaves", 1, true) or rn:find("pine", 1, true) or rn:find("branch", 1, true) or pn:find("tree", 1, true) or pn:find("pine", 1, true)) then
return true
end
end
end
return false
end
function Travel.ensureOpenMountSpot(goalHintPos)
local r, h = S.hrp(), S.hum()
if not r or not h or h.Health <= 0 then return true end
if Travel.isInNoHorseZone(r.Position) then return false end
local chkRC = RaycastParams.new()
chkRC.FilterType = Enum.RaycastFilterType.Exclude
chkRC.IgnoreWater = true
chkRC.RespectCanCollide = true
local exc = {}
if S.char() then table.insert(exc, S.char()) end
local myH = Travel.getMyHorse()
if myH then table.insert(exc, myH) end
chkRC.FilterDescendantsInstances = exc
local inSuwannaSafeHouse = (r.Position.X >= -114 and r.Position.X <= -82 and r.Position.Z >= -142 and r.Position.Z <= -106 and r.Position.Y < 36)
if inSuwannaSafeHouse then
if Travel.isMounted() then Travel.dismountHorse() end
S.VUI.setStatus("เดินออกจากบ้านพักไปถนนใหญ่ก่อนเรียกม้า...")
local exitWps = { Vector3.new(-92, 18, -125), Vector3.new(-78, 16, -125), Vector3.new(-67, 15, -146) }
for _, ep in ipairs(exitWps) do
if not S.alive or S.State.travelCancel then break end
Travel.walkTo(ep, 4.0, nil, 4.5, true)
end
r, h = S.hrp(), S.hum()
if not r or not h or h.Health <= 0 then return true end
end
local isIndoors = hasSolidRoofAbove(r.Position, chkRC)
local nearSt, stPos = Travel.isNearCarriageStation(r.Position, 36)
local closeHits = 0
local bestOpenDir, bestOpenDist, bestStepDist = nil, -1, 24
local goalFlat = goalHintPos and Vector3.new(goalHintPos.X - r.Position.X, 0, goalHintPos.Z - r.Position.Z) or Vector3.new(1, 0, 0)
local goalUnit = (goalFlat.Magnitude > 1) and goalFlat.Unit or Vector3.new(1, 0, 0)
for deg = 0, 330, 30 do
local ang = math.rad(deg)
local d = Vector3.new(math.cos(ang), 0, math.sin(ang))
local hr = workspace:Raycast(r.Position + Vector3.new(0, 1.5, 0), d * 26, chkRC)
local clr = (hr and hr.Instance and hr.Instance.CanCollide and hr.Normal.Y < 0.6) and hr.Distance or 26
if deg % 45 == 0 and clr < 9.0 then closeHits = closeHits + 1 end
for _, tryDist in ipairs(nearSt and { 38, 52 } or { 24, 36, 50 }) do
local safeDist = math.min(tryDist, math.max(10, clr - 3))
local candPt = r.Position + d * safeDist
local roofCand = hasSolidRoofAbove(candPt, chkRC)
local sc = clr + safeDist * 0.25 + d:Dot(goalUnit) * 4
if nearSt and stPos then
local awaySt = Vector3.new(candPt.X - stPos.X, 0, candPt.Z - stPos.Z)
if awaySt.Magnitude >= 36 then sc = sc + 14 end
end
if not roofCand then sc = sc + 28 end
if sc > bestOpenDist then bestOpenDist = sc; bestOpenDir = d; bestStepDist = safeDist end
end
end
if not isIndoors and not nearSt and closeHits < 4 then return true end
if Travel.isMounted() then Travel.dismountHorse() end
local escDir = bestOpenDir or goalUnit
local escPt = r.Position + escDir * bestStepDist
local escGY = Travel.groundY(escPt, r.Position.Y, r.Position.Y, false)
escPt = Vector3.new(escPt.X, escGY + 2.5, escPt.Z)
S.VUI.setStatus("เดินออกที่โล่งก่อนเรียกม้า...")
local okEsc = Travel.walkTo(escPt, 5, nil, 5.5, true)
if not okEsc and S.alive and not S.State.travelCancel then
local rCur = S.hrp()
if rCur then
local pOut = PathfindingService:CreatePath({ AgentRadius = 2.0, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 6 })
local tgt = goalHintPos or (rCur.Position + goalUnit * 45)
local okP = pcall(function() pOut:ComputeAsync(rCur.Position, Vector3.new(tgt.X, Travel.groundY(tgt, rCur.Position.Y, rCur.Position.Y, false), tgt.Z)) end)
if okP and pOut.Status == Enum.PathStatus.Success then
local wpsOut = pOut:GetWaypoints()
if #wpsOut >= 2 then
local exitWp = wpsOut[math.min(#wpsOut, 10)].Position
Travel.walkTo(exitWp, 4.5, nil, 9.0, true)
end
end
end
end
return true
end
function Travel.mountHorse(forceMount)
if forceMount then S.State.travelCancel = false end
if not forceMount and not S.Cfg.HorseRide then return nil end
local c = S.char()
local mounted = Travel.isMounted()
if mounted and c and tostring(c:GetAttribute("HorseMountPhase") or "Ride") == "Ride" then
return mounted
end
local r, h = S.hrp(), S.hum()
if not r or not h or h.Health <= 0 then return nil end
if Travel.isInNoHorseZone(r.Position) then return nil end
if S.Cfg.Mine and S.Cfg.MineSite ~= "redcliff" and (Vector3.new(r.Position.X + 966, 0, r.Position.Z + 872).Magnitude < 85 and r.Position.Y < 95) then
return nil
end
Travel.ensureOpenMountSpot(S.State.travelGoalPos)
r, h = S.hrp(), S.hum()
if not r or not h or h.Health <= 0 or Travel.isInNoHorseZone(r.Position) then return nil end
local horse = Travel.getMyHorse()
for _ = 1, 20 do
local st = tostring(lp:GetAttribute("HorseState") or "")
if st ~= "Dismissing" and st ~= "Summoning" then break end
task.wait(0.15)
end
horse = Travel.getMyHorse()
if horse and r then
local hRoot = horse:FindFirstChild("HumanoidRootPart") or horse.PrimaryPart
local seatChk = horse:FindFirstChild("RiderSeat", true) or horse:FindFirstChildWhichIsA("VehicleSeat", true)
local pivOk, pivPos = pcall(function() return horse:GetPivot().Position end)
local hPosNow = (hRoot and hRoot.Position) or (pivOk and pivPos)
local hDist = hPosNow and (hPosNow - r.Position).Magnitude or 9999
local wallBetween = false
if hPosNow and hDist > 8 and hDist <= 32 then
local wRC = RaycastParams.new()
wRC.FilterType = Enum.RaycastFilterType.Exclude
wRC.IgnoreWater = true
wRC.RespectCanCollide = true
wRC.FilterDescendantsInstances = { S.char(), horse }
local wHit = workspace:Raycast(r.Position + Vector3.new(0, 1.5, 0), hPosNow - r.Position, wRC)
if wHit and wHit.Instance and not wHit.Instance:IsA("Terrain") then wallBetween = true end
end
if (not hRoot or not seatChk or hDist > 16 or (hPosNow and math.abs(hPosNow.Y - r.Position.Y) > 6.5) or wallBetween) and S.R.HorseReq then
pcall(function() S.R.HorseReq:InvokeServer("Toggle") end)
for _ = 1, 24 do
task.wait(0.15)
local st = tostring(lp:GetAttribute("HorseState") or "")
if not Travel.getMyHorse() and st ~= "Dismissing" then break end
end
horse = nil
end
end
if not horse and S.R.HorseReq then
S.VUI.setStatus("เรียกม้า")
pcall(function() S.R.HorseReq:InvokeServer("Toggle") end)
for _ = 1, 35 do
task.wait(0.15)
horse = Travel.getMyHorse()
if horse and (horse:FindFirstChild("HumanoidRootPart") or horse.PrimaryPart) and (horse:FindFirstChild("RiderSeat", true) or horse:FindFirstChildWhichIsA("VehicleSeat", true)) and tostring(lp:GetAttribute("HorseState") or "Ready") == "Ready" then
break
end
end
end
if not horse then return nil end
local rsPre = Travel.getRideState and Travel.getRideState()
if rsPre and rsPre.groundParams then
pcall(function() rsPre.groundParams.IgnoreWater = not (S.Cfg.DragonWater == true) end)
end
r, h = S.hrp(), S.hum()
local hRoot = horse:FindFirstChild("HumanoidRootPart") or horse.PrimaryPart
local seat = horse:FindFirstChild("RiderSeat", true) or horse:FindFirstChildWhichIsA("VehicleSeat", true)
if r and h and hRoot and seat then
local prompt = hRoot:FindFirstChild("RidePrompt") or horse:FindFirstChildWhichIsA("ProximityPrompt", true)
local tWait = tick()
local lastMPos, lastMT = r.Position, tick()
while S.alive and not S.State.travelCancel and tick() - tWait < 5.0 do
r = S.hrp()
if not r or not hRoot.Parent or h.Health <= 0 then break end
local d = (r.Position - hRoot.Position).Magnitude
if d > 10 then
if Travel.stepHorseEnhancements then
Travel.stepHorseEnhancements(horse, r.Position, r.Position.Y - 3, true, hRoot.Position - r.Position)
end
h:MoveTo(hRoot.Position)
if (r.Position - lastMPos).Magnitude > 0.8 then
lastMPos, lastMT = r.Position, tick()
elseif tick() - lastMT >= 0.42 then
lastMT = tick()
pcall(function() h.Jump = true end)
end
end
if prompt and prompt.Enabled and d <= 13 then
break
end
task.wait(0.1)
end
if prompt and r and hRoot.Parent then
for _ = 1, 2 do
if not S.alive or S.State.travelCancel then break end
r = S.hrp()
if r and (r.Position - hRoot.Position).Magnitude > 13 then
local tw = tick()
while S.alive and r and (r.Position - hRoot.Position).Magnitude > 10 and tick() - tw < 2.2 do
h:MoveTo(hRoot.Position); task.wait(0.1); r = S.hrp()
end
end
if prompt.Enabled then
Exec.triggerPrompt(prompt)
end
local mountedOk = false
for _ = 1, 22 do
task.wait(0.1)
c = S.char()
local ph = c and tostring(c:GetAttribute("HorseMountPhase") or "") or ""
if Travel.isMounted() and ph == "Ride" then
mountedOk = true
break
end
end
if mountedOk then break end
task.wait(0.2)
end
end
end
c = S.char()
local finalMounted = Travel.isMounted()
local finalPhase = c and tostring(c:GetAttribute("HorseMountPhase") or "") or ""
if not finalMounted or finalPhase ~= "Ride" then
return nil
end
local rsPost = Travel.getRideState and Travel.getRideState()
if rsPost then
if rsPost.groundParams then
pcall(function() rsPost.groundParams.IgnoreWater = not (S.Cfg.DragonWater == true) end)
end
if S.Cfg.InfStamina and type(rsPost.maxStamina) == "number" then
rsPost.exhausted = false
rsPost.stamina = rsPost.maxStamina
end
end
if S.QoL and S.QoL.applyHorseSkin then pcall(S.QoL.applyHorseSkin) end
return finalMounted
end
function Travel.playersNearby(pos, rad)
if not S.Cfg.WarpNearCheck then return false end
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= lp and pl.Character then
local r = pl.Character:FindFirstChild("HumanoidRootPart")
if r and (r.Position - pos).Magnitude <= (rad or 300) then
return true, pl.Name
end
end
end
return false
end
function Travel.nearestTown(pos)
local towns = {
{ id = "suwanna", name = "เมืองสุวรรณ", pos = Vector3.new(-67, 16, -150) },
{ id = "mainsuwana", name = "เมืองหลัก Suwana", pos = Vector3.new(433, 60, -2143) },
{ id = "chokhuenni", name = "เมืองหลวงโชขึ้นนิ", pos = Vector3.new(356, 60, -2299) },
{ id = "farm", name = "ไร่อ้อยปลายนา", pos = Vector3.new(-3146, 60, 7377) },
{ id = "lake", name = "บ้านริมบึง", pos = Vector3.new(4736, 60, -691) },
{ id = "hunter", name = "หมู่บ้านพรานป่า", pos = Vector3.new(-4545, 60, 3531) },
{ id = "mine", name = "เหมืองผาแดง", pos = Vector3.new(-5244, 220, -3750) },
{ id = "salt", name = "ทุ่งนาเกลือ", pos = Vector3.new(5000, 60, 3000) },
{ id = "port", name = "ท่าเรือปากน้ำ", pos = Vector3.new(0, 60, 11900) },
{ id = "temple", name = "วัดดอยเมฆ", pos = Vector3.new(834, 483, -5306) },
{ id = "bandit", name = "ค่ายโจรป่าตะวันออก", pos = Vector3.new(3146, 60, 5630) },
{ id = "fort", name = "ป้อมด่านเหนือ", pos = Vector3.new(5943, 60, -6957) },
}
local best, bestD = towns[1], math.huge
for _, t in ipairs(towns) do
local d = (t.pos - pos).Magnitude
if d < bestD then bestD = d; best = t end
end
return best
end
local navCache = nil
local CITY_OBSTACLE_FOLDERS = {
"CityHouses", "SuwanaTown1800_เมืองปากน้ำ", "ScalesTown_Royal1800",
"ThaiHouse_04_Blender", "ThaiWoodenHousePack", "HouseRentalSystem",
"SUWANA_SafeHouses", "ThaiGroceryShop_1800", "ThaiClothingShop_1800",
"SiameseWeaponsShop_1800", "SiameseGovernmentOffice_1800", "ThaiHorseMarket_1800",
"WatThai_2470", "WoodenRestaurant", "Old_Wooden_Fence", "SUWANA_RoadStructures",
"ElephantShop", "CultivationDojo_1800", "BountyBoard", "WorldLeaderboard", "CityLanterns",
"FishingShop", "ThaiDeliveryJob",
"HunterVillage", "BanRimBueng_Lv10_20", "SaltTradingTown_ทุ่งนาเกลือ", "BanditFortress_EasternForest", "ShopBranches",
}
local function isDynCitySkipName(nm, topY, botY)
local l = nm:lower()
for _, kw in ipairs({ "road", "bridge", "brigde", "ground", "terrain", "grass", "leaf", "leaves", "foliage", "bush", "carpet", "mat", "rug" }) do
if l:find(kw, 1, true) then return true end
end
if (l:find("floor", 1, true) or l:find("platform", 1, true)) and topY and botY and topY < 18.0 and botY < 17.5 then
return true
end
return false
end
local function getNavGrid()
if navCache then return navCache end
local md = S.MapData
if not md or type(md.Terrain) ~= "table" or not md.Bounds then return nil end
local rows = #md.Terrain
local cols = #tostring(md.Terrain[1] or "")
if rows == 0 or cols == 0 then return nil end
local cs = tonumber(md.CellSize) or 16
local x0 = tonumber(md.Bounds.X0) or -1024
local z0 = tonumber(md.Bounds.Z0) or -1024
local baseCost = {}
local cost = {}
local water = {}
local roadMask = {}
for r = 1, rows do
local line = tostring(md.Terrain[r])
for c = 1, cols do
local idx = (r - 1) * cols + c
local ch = line:sub(c, c)
if ch == "R" then
baseCost[idx] = 0.38
cost[idx] = 0.38
water[idx] = false
roadMask[idx] = true
elseif ch == "W" then
baseCost[idx] = 2.1
cost[idx] = 2.1
water[idx] = true
roadMask[idx] = false
else
baseCost[idx] = 1.35
cost[idx] = 1.35
water[idx] = false
roadMask[idx] = false
end
end
end
local function paintSeg(seg, segCost)
local sx = tonumber(seg[1]) or 0
local sz = tonumber(seg[2]) or 0
local len = tonumber(seg[3]) or 16
local w = tonumber(seg[4]) or 16
local yaw = math.rad(tonumber(seg[5]) or 0)
local fwd = Vector2.new(math.sin(yaw), math.cos(yaw))
local right = Vector2.new(fwd.Y, -fwd.X)
local steps = math.max(1, math.ceil(len / (cs * 0.5)))
local wSteps = math.max(0, math.floor((w * 0.5) / cs))
for s = -steps, steps do
local t = (s / steps) * (len * 0.5)
for k = -wSteps, wSteps do
local wx = sx + fwd.X * t + right.X * (k * cs * 0.6)
local wz = sz + fwd.Y * t + right.Y * (k * cs * 0.6)
local gc = math.floor((wx - x0) / cs) + 1
local gr = math.floor((wz - z0) / cs) + 1
if gc >= 1 and gc <= cols and gr >= 1 and gr <= rows then
local idx = (gr - 1) * cols + gc
baseCost[idx] = math.min(baseCost[idx], segCost)
cost[idx] = baseCost[idx]
water[idx] = false
roadMask[idx] = true
end
end
end
end
for _, rd in ipairs(md.Roads or {}) do paintSeg(rd, 0.36) end
for _, br in ipairs(md.Bridges or {}) do paintSeg(br, 0.42) end
navCache = { rows = rows, cols = cols, cs = cs, x0 = x0, z0 = z0, baseCost = baseCost, cost = cost, water = water, roadMask = roadMask, dynAt = 0, dynSig = 0 }
return navCache
end
local function refreshDynCityGrid(g)
if not g then return end
local now = os.clock()
local sig = 0
for _, fn in ipairs(CITY_OBSTACLE_FOLDERS) do
local f = workspace:FindFirstChild(fn)
if f then sig = sig + #f:GetChildren() end
end
if g.dynAt > 0 and ((now - g.dynAt) < 3.0 or (sig == g.dynSig and (now - g.dynAt) < 45.0)) then return end
g.dynAt = now
g.dynSig = sig
local rows, cols, cs, x0, z0 = g.rows, g.cols, g.cs, g.x0, g.z0
local maxX, maxZ = x0 + cols * cs, z0 + rows * cs
local baseCost, cost, roadMask = g.baseCost, g.cost, g.roadMask
for i = 1, rows * cols do cost[i] = baseCost[i] end
local wallCells = {}
for _, fn in ipairs(CITY_OBSTACLE_FOLDERS) do
local f = workspace:FindFirstChild(fn)
if f then
for _, d in ipairs(f:GetDescendants()) do
if d:IsA("BasePart") and d.CanCollide and d.Transparency < 0.70 then
local cf, sz = d.CFrame, d.Size
local rV, uV, lV = cf.RightVector, cf.UpVector, cf.LookVector
local hy = 0.5 * (math.abs(rV.Y) * sz.X + math.abs(uV.Y) * sz.Y + math.abs(lV.Y) * sz.Z)
local topY, botY = cf.Position.Y + hy, cf.Position.Y - hy
local p = cf.Position
if not isDynCitySkipName(d.Name, topY, botY) and topY >= 10.5 and botY <= 40 and ((hy * 2) >= 1.15 or botY >= 18.0) and p.X >= x0 and p.X <= maxX and p.Z >= z0 and p.Z <= maxZ then
local hx = 0.5 * (math.abs(rV.X) * sz.X + math.abs(uV.X) * sz.Y + math.abs(lV.X) * sz.Z) + 4.2
local hz = 0.5 * (math.abs(rV.Z) * sz.X + math.abs(uV.Z) * sz.Y + math.abs(lV.Z) * sz.Z) + 4.2
local cMin = math.clamp(math.floor((p.X - hx - x0) / cs) + 1, 1, cols)
local cMax = math.clamp(math.floor((p.X + hx - x0) / cs) + 1, 1, cols)
local rMin = math.clamp(math.floor((p.Z - hz - z0) / cs) + 1, 1, rows)
local rMax = math.clamp(math.floor((p.Z + hz - z0) / cs) + 1, 1, rows)
for gr = rMin, rMax do
for gc = cMin, cMax do
local idx = (gr - 1) * cols + gc
if not roadMask[idx] then
cost[idx] = 450
wallCells[idx] = true
end
end
end
end
end
end
end
end
for idx in pairs(wallCells) do
local gr = math.floor((idx - 1) / cols) + 1
local gc = idx - (gr - 1) * cols
for dr = -1, 1 do
for dc = -1, 1 do
local nr, nc = gr + dr, gc + dc
if nr >= 1 and nr <= rows and nc >= 1 and nc <= cols then
local ni = (nr - 1) * cols + nc
if not roadMask[ni] and not wallCells[ni] then
cost[ni] = math.max(cost[ni], 5.5)
end
end
end
end
end
g.wallCells = wallCells
end
local function worldToCell(g, pos)
local c = math.clamp(math.floor((pos.X - g.x0) / g.cs) + 1, 1, g.cols)
local r = math.clamp(math.floor((pos.Z - g.z0) / g.cs) + 1, 1, g.rows)
return c, r
end
local function cellToWorld(g, c, r, y)
return Vector3.new(g.x0 + (c - 0.5) * g.cs, y or 20, g.z0 + (r - 0.5) * g.cs)
end
local function inMapBounds(g, pos)
local maxX = g.x0 + g.cols * g.cs
local maxZ = g.z0 + g.rows * g.cs
return pos.X >= g.x0 and pos.X <= maxX and pos.Z >= g.z0 and pos.Z <= maxZ
end
local function findGridAStar(fromPos, toPos, allowWater, blockedSet)
local g = getNavGrid()
if not g then return { toPos } end
refreshDynCityGrid(g)
local inFrom, inTo = inMapBounds(g, fromPos), inMapBounds(g, toPos)
if not inFrom and not inTo then
return { toPos }
end
local effFrom, effTo = fromPos, toPos
local appendFinal = false
if inFrom and not inTo then
local minX, maxX = g.x0 + g.cs * 2, g.x0 + (g.cols - 2) * g.cs
local minZ, maxZ = g.z0 + g.cs * 2, g.z0 + (g.rows - 2) * g.cs
local dx, dz = toPos.X - fromPos.X, toPos.Z - fromPos.Z
local tx = dx > 1 and ((maxX - fromPos.X) / dx) or (dx < -1 and ((minX - fromPos.X) / dx) or 1)
local tz = dz > 1 and ((maxZ - fromPos.Z) / dz) or (dz < -1 and ((minZ - fromPos.Z) / dz) or 1)
local tExit = math.clamp(math.min(tx, tz), 0.01, 1)
effTo = Vector3.new(math.clamp(fromPos.X + dx * tExit, minX, maxX), toPos.Y, math.clamp(fromPos.Z + dz * tExit, minZ, maxZ))
appendFinal = true
elseif not inFrom and inTo then
local minX, maxX = g.x0 + g.cs * 2, g.x0 + (g.cols - 2) * g.cs
local minZ, maxZ = g.z0 + g.cs * 2, g.z0 + (g.rows - 2) * g.cs
local dx, dz = toPos.X - fromPos.X, toPos.Z - fromPos.Z
local tx = dx > 1 and ((minX - fromPos.X) / dx) or (dx < -1 and ((maxX - fromPos.X) / dx) or 0)
local tz = dz > 1 and ((minZ - fromPos.Z) / dz) or (dz < -1 and ((maxZ - fromPos.Z) / dz) or 0)
local tEnter = math.clamp(math.max(tx, tz), 0, 0.99)
effFrom = Vector3.new(math.clamp(fromPos.X + dx * tEnter, minX, maxX), fromPos.Y, math.clamp(fromPos.Z + dz * tEnter, minZ, maxZ))
end
local sc, sr = worldToCell(g, effFrom)
local tc, tr = worldToCell(g, effTo)
if appendFinal and blockedSet and blockedSet[(tr - 1) * g.cols + tc] then
for off = 1, 16 do
for _, sgn in ipairs({ 1, -1 }) do
local nc = math.clamp(tc + off * sgn, 2, g.cols - 1)
local nr = math.clamp(tr + off * sgn, 2, g.rows - 1)
if not blockedSet[(tr - 1) * g.cols + nc] and g.cost[(tr - 1) * g.cols + nc] < 2.5 then tc = nc; break end
if not blockedSet[(nr - 1) * g.cols + tc] and g.cost[(nr - 1) * g.cols + tc] < 2.5 then tr = nr; break end
end
if not blockedSet[(tr - 1) * g.cols + tc] then break end
end
end
local startIdx = (sr - 1) * g.cols + sc
local goalIdx = (tr - 1) * g.cols + tc
if startIdx == goalIdx then return { toPos } end
local heap, fScore, gScore, came = {}, {}, {}, {}
local closed = {}
local function hPush(idx, prio)
table.insert(heap, { i = idx, p = prio })
local k = #heap
while k > 1 do
local par = math.floor(k / 2)
if heap[par].p <= heap[k].p then break end
heap[par], heap[k] = heap[k], heap[par]
k = par
end
end
local function hPop()
local top = heap[1]
local n = #heap
heap[1] = heap[n]
heap[n] = nil
n = n - 1
local k = 1
while true do
local l, r2, sm = k * 2, k * 2 + 1, k
if l <= n and heap[l].p < heap[sm].p then sm = l end
if r2 <= n and heap[r2].p < heap[sm].p then sm = r2 end
if sm == k then break end
heap[k], heap[sm] = heap[sm], heap[k]
k = sm
end
return top
end
gScore[startIdx] = 0
fScore[startIdx] = math.abs(tc - sc) + math.abs(tr - sr)
hPush(startIdx, fScore[startIdx])
local dirs = { {1,0,1}, {-1,0,1}, {0,1,1}, {0,-1,1}, {1,1,1.414}, {-1,1,1.414}, {1,-1,1.414}, {-1,-1,1.414} }
local iters = 0
local found = false
while #heap > 0 and iters < 6500 do
iters = iters + 1
local cur = hPop().i
if cur == goalIdx then found = true; break end
if not closed[cur] then
closed[cur] = true
local cr = math.floor((cur - 1) / g.cols) + 1
local cc = cur - (cr - 1) * g.cols
for _, d in ipairs(dirs) do
local nc, nr = cc + d[1], cr + d[2]
if nc >= 1 and nc <= g.cols and nr >= 1 and nr <= g.rows then
local ni = (nr - 1) * g.cols + nc
if not closed[ni] and (not blockedSet or not blockedSet[ni]) then
if allowWater or not g.water[ni] or ni == goalIdx or ni == startIdx then
local ng = gScore[cur] + d[3] * g.cost[ni]
if not gScore[ni] or ng < gScore[ni] then
came[ni] = cur
gScore[ni] = ng
local h = math.sqrt((tc - nc)^2 + (tr - nr)^2)
fScore[ni] = ng + h * 0.78
hPush(ni, fScore[ni])
end
end
end
end
end
end
end
if not found then return nil end
local rev = {}
local cur = goalIdx
while cur and cur ~= startIdx do
local cr = math.floor((cur - 1) / g.cols) + 1
local cc = cur - (cr - 1) * g.cols
table.insert(rev, cellToWorld(g, cc, cr, toPos.Y))
cur = came[cur]
end
local function isGridLineClear(g, p1, p2, allowWater)
local dx, dz = p2.X - p1.X, p2.Z - p1.Z
local dist = math.sqrt(dx * dx + dz * dz)
if dist < 4 then return true end
local steps = math.max(2, math.ceil(dist / 8))
local wCells = g.wallCells
for s = 1, steps - 1 do
local t = s / steps
local wx, wz = p1.X + dx * t, p1.Z + dz * t
local gc = math.clamp(math.floor((wx - g.x0) / g.cs) + 1, 1, g.cols)
local gr = math.clamp(math.floor((wz - g.z0) / g.cs) + 1, 1, g.rows)
local idx = (gr - 1) * g.cols + gc
if wCells and wCells[idx] then return false end
if not allowWater and g.water[idx] then return false end
end
return true
end
local pts = {}
for i = #rev, 1, -1 do
local p = rev[i]
if i == #rev or i == 1 then
table.insert(pts, p)
else
local prevP = pts[#pts]
local nextP = rev[i - 1]
local d1 = Vector2.new(p.X - prevP.X, p.Z - prevP.Z)
local d2 = Vector2.new(nextP.X - p.X, nextP.Z - p.Z)
local keep = false
if not isGridLineClear(g, prevP, nextP, allowWater) then
keep = true
elseif d1.Magnitude >= 22 then
keep = true
elseif d1.Magnitude > 0.1 and d2.Magnitude > 0.1 then
if d1.Unit:Dot(d2.Unit) < 0.975 then keep = true end
end
if keep then
table.insert(pts, p)
end
end
end
if appendFinal then
table.insert(pts, toPos)
elseif #pts > 0 then
pts[#pts] = toPos
else
table.insert(pts, toPos)
end
return pts
end
local cachedRoadGraph = nil
local function buildWorldRoadGraph()
if cachedRoadGraph ~= nil then return cachedRoadGraph end
local okM, mod = pcall(function()
local ms = ReplicatedStorage:FindFirstChild("MapSystem")
return ms and ms:FindFirstChild("MapRoads")
end)
if not okM or not mod then cachedRoadGraph = false return false end
local okR, roads = pcall(require, mod)
if not okR or type(roads) ~= "table" then cachedRoadGraph = false return false end
local nodes = {}
local buckets = {}
local function addNode(x, z, forceNew)
if not forceNew then
local bx, bz = math.floor(x / 38 + 0.5), math.floor(z / 38 + 0.5)
for ox = -1, 1 do
for oz = -1, 1 do
local bk = buckets[(bx + ox) .. ":" .. (bz + oz)]
if bk then
for _, nid in ipairs(bk) do
local n = nodes[nid]
if ((n.x - x) ^ 2 + (n.z - z) ^ 2) <= 38 ^ 2 then
return nid
end
end
end
end
end
end
local nid = #nodes + 1
nodes[nid] = { x = x, z = z, adj = {} }
local bx, bz = math.floor(x / 38 + 0.5), math.floor(z / 38 + 0.5)
local key = bx .. ":" .. bz
buckets[key] = buckets[key] or {}
table.insert(buckets[key], nid)
return nid
end
local function link(a, b)
if not a or not b or a == b then return end
local d = math.sqrt((nodes[a].x - nodes[b].x) ^ 2 + (nodes[a].z - nodes[b].z) ^ 2)
nodes[a].adj[b] = math.min(nodes[a].adj[b] or 1e9, d)
nodes[b].adj[a] = math.min(nodes[b].adj[a] or 1e9, d)
end
for _, road in ipairs(roads) do
if type(road) == "table" and type(road.pts) == "table" and #road.pts >= 2 then
local prevId = nil
local lastKept = nil
for idx, pt in ipairs(road.pts) do
local px, pz = tonumber(pt[1] or pt.X), tonumber(pt[2] or pt.Z)
if px and pz then
local isEnd = (idx == 1 or idx == #road.pts)
local keep = isEnd or not lastKept or ((px - lastKept.x) ^ 2 + (pz - lastKept.z) ^ 2) >= (14 ^ 2)
if keep then
local nid = addNode(px, pz, not isEnd)
if prevId then link(prevId, nid) end
prevId = nid
lastKept = { x = px, z = pz }
end
end
end
end
end
cachedRoadGraph = (#nodes > 0) and nodes or false
return cachedRoadGraph
end
local function findWorldRoadWps(fromPos, toPos, avoidMine)
local directDist = Vector3.new(toPos.X - fromPos.X, 0, toPos.Z - fromPos.Z).Magnitude
if directDist <= 220 then return nil end
local graph = buildWorldRoadGraph()
if not graph or #graph < 2 then return nil end
local g = getNavGrid()
local outBounds = not g or not inMapBounds(g, fromPos) or not inMapBounds(g, toPos)
local needRoad = outBounds or directDist > 420
if not needRoad then
local trc = RaycastParams.new()
trc.FilterType = Enum.RaycastFilterType.Include
trc.FilterDescendantsInstances = { workspace.Terrain }
trc.IgnoreWater = false
local samples = math.clamp(math.floor(directDist / 50), 4, 24)
local prevY = fromPos.Y
for s = 1, samples - 1 do
local alpha = s / samples
local sx = fromPos.X + (toPos.X - fromPos.X) * alpha
local sz = fromPos.Z + (toPos.Z - fromPos.Z) * alpha
local rh = workspace:Raycast(Vector3.new(sx, math.max(prevY + 120, 260), sz), Vector3.new(0, -450, 0), trc)
if rh then
if rh.Material == Enum.Material.Water or rh.Normal.Y < 0.54 or math.abs(rh.Position.Y - prevY) > 18 then
needRoad = true
break
end
prevY = rh.Position.Y
end
end
end
if not needRoad then return nil end
local function topNear(pos)
local list = {}
for i, n in ipairs(graph) do
local dx, dz = n.x - pos.X, n.z - pos.Z
local d = math.sqrt(dx * dx + dz * dz)
if d <= 1250 then
table.insert(list, { id = i, d = d })
end
end
table.sort(list, function(a, b) return a.d < b.d end)
return list
end
local startList = topNear(fromPos)
local goalList = topNear(toPos)
if #startList == 0 or #goalList == 0 then return nil end
local goalCost = {}
for k = 1, math.min(3, #goalList) do
goalCost[goalList[k].id] = goalList[k].d
end
local nCount = #graph
local distArr, prevArr, visArr = {}, {}, {}
for i = 1, nCount do distArr[i] = 1e9 end
for k = 1, math.min(3, #startList) do
local s = startList[k]
distArr[s.id] = s.d
prevArr[s.id] = 0
end
local bestGoalId, bestTotal = nil, 1e9
for _ = 1, nCount do
local u, bd = nil, 1e9
for i = 1, nCount do
if not visArr[i] and distArr[i] < bd then
bd = distArr[i]
u = i
end
end
if not u or bd >= bestTotal then break end
visArr[u] = true
if goalCost[u] then
local tot = bd + goalCost[u]
if tot < bestTotal then
bestTotal = tot
bestGoalId = u
end
end
for nb, w in pairs(graph[u].adj) do
if not visArr[nb] then
local alt = bd + w
if avoidMine and ((graph[nb].x + 1180) ^ 2 + (graph[nb].z + 1020) ^ 2) < (165 ^ 2) then
alt = alt + 5000
end
if alt < distArr[nb] then
distArr[nb] = alt
prevArr[nb] = u
end
end
end
end
if not bestGoalId or bestTotal > directDist * 2.25 + 650 then return nil end
local chain = {}
local cur = bestGoalId
while cur and cur > 0 do
table.insert(chain, graph[cur])
cur = prevArr[cur]
end
local pts = {}
for i = #chain, 1, -1 do
local nd = chain[i]
local wp = Vector3.new(nd.x, Travel.groundY(Vector3.new(nd.x, fromPos.Y, nd.z), fromPos.Y, fromPos.Y, false), nd.z)
if #pts == 0 then
local vFrom = Vector3.new(wp.X - fromPos.X, 0, wp.Z - fromPos.Z)
local vGoal = Vector3.new(toPos.X - fromPos.X, 0, toPos.Z - fromPos.Z)
if vFrom.Magnitude > 28 or (vGoal.Magnitude > 1 and vFrom.Unit:Dot(vGoal.Unit) > -0.25) then
table.insert(pts, wp)
end
else
table.insert(pts, wp)
end
end
table.insert(pts, toPos)
if #pts < 2 then return nil end
return pts
end
local groundRC = RaycastParams.new()
groundRC.FilterType = Enum.RaycastFilterType.Exclude
groundRC.RespectCanCollide = true
local function buildExclude()
local exc = {}
if lp.Character then table.insert(exc, lp.Character) end
local h = Travel.getMyHorse()
if h then table.insert(exc, h) end
return exc
end
local WALKABLE_KW = { "terrain", "road", "bridge", "brigde", "pier", "dock", "floor", "ground", "path", "stair", "ramp", "harbor", "port", "platform" }
local IGNORE_KW = {
"tree", "pine", "foliage", "leaf", "leaves", "needle", "trunk", "branch", "bush", "shrub",
"roof", "house", "hut", "wall", "fence", "lantern", "lamp", "decor", "rock", "boulder",
"sign", "board", "stall", "rack", "cart", "carriage", "horse", "boat", "ore", "forage",
"herb", "boar", "tiger", "croc", "deer", "zombie", "preta", "bone", "jaradee", "npc", "shop",
}
local IGNORE_TAGS = {
"PineTree", "PerfFix_StaticPine", "ForagePlant", "MiningOre", "OreNode", "MiningNode",
"RedCliffOre", "RideableHorse", "PlayerBoat", "WildBoar", "ForestTiger", "Crocodile",
"PretaBoss", "GraveGhost", "WereTiger", "BoneKing", "JaradeeBoss", "ThaiElephant",
}
local function isWalkableName(str)
local l = str:lower()
for _, kw in ipairs(WALKABLE_KW) do
if l:find(kw, 1, true) then return true end
end
return false
end
local function isNonGroundHit(inst)
if not inst or inst:IsA("Terrain") then return false end
if not inst.CanCollide or inst.Transparency >= 0.92 then return true end
if isWalkableName(inst.Name) then return false end
local lName = inst.Name:lower()
for _, kw in ipairs(IGNORE_KW) do
if lName:find(kw, 1, true) then return true end
end
local cur = inst.Parent
local depth = 0
while cur and cur ~= workspace and depth < 8 do
depth = depth + 1
if cur:IsA("Model") then
if cur:FindFirstChildOfClass("Humanoid") or cur:FindFirstChildOfClass("AnimationController") then
return true
end
for _, tag in ipairs(IGNORE_TAGS) do
if CollectionService:HasTag(cur, tag) then return true end
end
end
if isWalkableName(cur.Name) then return false end
local cn = cur.Name:lower()
for _, kw in ipairs(IGNORE_KW) do
if cn:find(kw, 1, true) then return true end
end
cur = cur.Parent
end
return false
end
local function probeGroundAt(xzPos, startY, spanY, exc, ignoreWater)
groundRC.FilterDescendantsInstances = exc
groundRC.IgnoreWater = ignoreWater
local curY = startY
local left = spanY
for _ = 1, 8 do
if left <= 1 then break end
local res = workspace:Raycast(Vector3.new(xzPos.X, curY, xzPos.Z), Vector3.new(0, -left, 0), groundRC)
if not res then break end
local isW = (res.Material == Enum.Material.Water)
local isTerr = res.Instance and res.Instance:IsA("Terrain")
if res.Instance and not isW and ((not isTerr and res.Normal.Y < 0.45) or isNonGroundHit(res.Instance)) then
if not isTerr then
table.insert(exc, res.Instance)
end
local drop = (curY - res.Position.Y) + 0.15
curY = res.Position.Y - 0.15
left = left - drop
else
return res.Position.Y, isW, res.Instance
end
end
return nil, false, nil
end
function Travel.groundY(xzPos, fallbackY, maxRefY, isNearGoal)
local exc = buildExclude()
local huntWater = (S.Cfg.WalkOnWater == true) or (Travel.isMounted() ~= nil and S.Cfg.DragonWater == true)
local ignoreWater = not ((S.Cfg.DragonWater == true) or huntWater)
local ref = tonumber(maxRefY or fallbackY) or 60
groundRC.FilterDescendantsInstances = exc
groundRC.IgnoreWater = true
local ceilHit = workspace:Raycast(Vector3.new(xzPos.X, ref + 2, xzPos.Z), Vector3.new(0, 45, 0), groundRC)
local realCeil = ceilHit and ceilHit.Distance >= 8
local ceilCap = realCeil and (ceilHit.Position.Y - 1.5) or math.huge
local upList = isNearGoal and { 5, 14, 45 } or { 6, 18, 60 }
for _, up in ipairs(upList) do
local baseSY = ref + up
if not ignoreWater and ref < 6 and not realCeil then
baseSY = math.max(baseSY, 6)
end
local sY = math.min(baseSY, ceilCap)
if sY > ref - 2 then
local y, isW, inst = probeGroundAt(xzPos, sY, (sY - ref) + 85, exc, ignoreWater)
if y then
if y <= ref + 7.5 or (inst and inst:IsA("Terrain")) or isNearGoal then
return y, isW
end
end
end
end
local hiStart = realCeil and ceilCap or (ref + 160)
local hiY, hiW = probeGroundAt(xzPos, hiStart, 420, exc, ignoreWater)
if hiY then return hiY, hiW end
return (isNearGoal and fallbackY or ref or fallbackY or 18), false
end
function Travel.findRoadPath(fromPos, toPos, allowWater)
return findGridAStar(fromPos, toPos, allowWater == true, nil)
end
local noclipOrig = {}
local noclipOverlap = OverlapParams.new()
noclipOverlap.FilterType = Enum.RaycastFilterType.Exclude
local noclipFloorRC = RaycastParams.new()
noclipFloorRC.FilterType = Enum.RaycastFilterType.Exclude
noclipFloorRC.IgnoreWater = true
local noclipTerrRC = RaycastParams.new()
noclipTerrRC.FilterType = Enum.RaycastFilterType.Include
noclipTerrRC.FilterDescendantsInstances = { workspace.Terrain }
noclipTerrRC.IgnoreWater = true
local lastNoclipScanAt, lastNoclipScanPos = 0, nil
local lastStreamAheadAt = 0
local manStallPos, manStallT, manLastJumpAt = nil, 0, 0
function Travel.restoreHorseNoclip()
for part, orig in pairs(noclipOrig) do
if part and part.Parent and part:IsA("BasePart") then
pcall(function() part.CanCollide = orig end)
end
end
table.clear(noclipOrig)
lastNoclipScanPos = nil
end
local function isWalkableRailOrPost(inst)
local ln = inst.Name:lower()
return ln:find("rail", 1, true) or ln:find("post", 1, true) or ln:find("pillar", 1, true)
or ln:find("gate", 1, true) or ln:find("arch", 1, true) or ln:find("pole", 1, true)
end
local function isHorseNoclipObstacle(inst, horseModel, groundY, standInst)
if not inst or not inst:IsA("BasePart") or inst:IsA("Terrain") then return false end
if inst == standInst or inst.Name == "XYZWaterPlatform" or inst.Name == "WaterSurface" then return false end
local c = S.char()
if (c and inst:IsDescendantOf(c)) or (horseModel and inst:IsDescendantOf(horseModel)) then return false end
local cf = inst.CFrame
local sz = inst.Size
local rV, uV, lV = cf.RightVector, cf.UpVector, cf.LookVector
local halfY = 0.5 * (math.abs(rV.Y) * sz.X + math.abs(uV.Y) * sz.Y + math.abs(lV.Y) * sz.Z)
local topY = cf.Position.Y + halfY
local botY = cf.Position.Y - halfY
if topY <= (groundY + 0.65) or botY > (groundY + 9.2) then
return false
end
if isWalkableName(inst.Name) then
return false
end
local walkAnc, nonGroundAnc = false, isNonGroundHit(inst)
local cur = inst.Parent
local depth = 0
while cur and cur ~= workspace and depth < 6 do
depth = depth + 1
if isWalkableName(cur.Name) then walkAnc = true; break end
cur = cur.Parent
end
if walkAnc and not nonGroundAnc and not isWalkableRailOrPost(inst) then
if halfY * 2 <= 2.8 or (topY <= groundY + 2.4) then
return false
end
end
if math.max(sz.X, sz.Y, sz.Z) >= 24 and halfY * 2 >= 6 and math.min(sz.X, sz.Z) >= 5 then
return false
end
if nonGroundAnc then return math.max(sz.X, sz.Y, sz.Z) < 24 end
if halfY * 2 >= 0.75 and (math.max(sz.X, sz.Y, sz.Z) < 20 or math.min(sz.X, sz.Z) < 4.5) then
return true
end
return false
end
shouldBypassRideLimit = function(rs, vel)
local hmNow = Travel.isMounted()
if not hmNow or typeof(vel) ~= "Vector3" or vel.Magnitude <= 0.5 then return false end
local allowAuto = (S.Cfg.HorseNoclip == true)
if not allowAuto then return false end
local hRootNow = hmNow:FindFirstChild("HumanoidRootPart") or hmNow.PrimaryPart
if not hRootNow then return false end
local dirV = Vector3.new(vel.X, 0, vel.Z)
if dirV.Magnitude <= 0.5 then return false end
local uDir = dirV.Unit
local rightU = Vector3.new(-uDir.Z, 0, uDir.X)
local rH = (rs and tonumber(rs.rideHeight)) or 4.54
local hPos = hRootNow.Position
local baseG = (rs and tonumber(rs.groundY)) or (hPos.Y - rH)
local waterNow = probeWaterSurfaceY(hPos)
if waterNow and baseG < waterNow then baseG = waterNow end
local blockRC = RaycastParams.new()
blockRC.FilterType = Enum.RaycastFilterType.Exclude
blockRC.FilterDescendantsInstances = { S.char(), hmNow }
blockRC.IgnoreWater = true
blockRC.RespectCanCollide = true
local hasMassiveWall = false
local hasSheerCliff = false
for _, yOff in ipairs({ 1.4, 2.8 }) do
for _, lat in ipairs({ 0, -1.15, 1.15 }) do
local orig = Vector3.new(hPos.X + rightU.X * lat, baseG + yOff, hPos.Z + rightU.Z * lat)
local hit = workspace:Raycast(orig, uDir * 5.6, blockRC)
if hit and hit.Instance and hit.Instance.CanCollide then
if hit.Instance:IsA("Terrain") then
local stepCheck = workspace:Raycast(Vector3.new(hPos.X + uDir.X * 5.8, hPos.Y + 14, hPos.Z + uDir.Z * 5.8), Vector3.new(0, -32, 0), noclipTerrRC)
if not stepCheck or (stepCheck.Position.Y - baseG) > 10.5 or (hit.Normal.Y < 0.34 and (stepCheck.Position.Y - baseG) > 6.5 and not waterNow) then
hasSheerCliff = true
end
else
local inst = hit.Instance
if isHorseNoclipObstacle(inst, hmNow, baseG, nil) then
if noclipOrig[inst] == nil then
noclipOrig[inst] = true
pcall(function() inst.CanCollide = false end)
end
elseif not isWalkableName(inst.Name) and inst.Name ~= "XYZWaterPlatform" and inst.Name ~= "WaterSurface" then
local sz = inst.Size
if math.max(sz.X, sz.Y, sz.Z) >= 22 and math.min(sz.X, sz.Y, sz.Z) >= 5 then
hasMassiveWall = true
end
end
end
end
end
end
return (not hasMassiveWall) and (not hasSheerCliff)
end
function Travel.stepHorseEnhancements(horseModel, centerPos, groundYHint, forceNoclip, lookDir)
if not (horseModel and horseModel.Parent) then
if next(noclipOrig) ~= nil then Travel.restoreHorseNoclip() end
return
end
local fFlat = typeof(lookDir) == "Vector3" and Vector3.new(lookDir.X, 0, lookDir.Z) or Vector3.new(horseModel:GetPivot().LookVector.X, 0, horseModel:GetPivot().LookVector.Z)
fFlat = (fFlat.Magnitude > 0.05) and fFlat.Unit or Vector3.new(0, 0, -1)
local travelActive = (S.State.travelBusy == true) or (activeRideDir ~= nil)
local rsEnh = Travel.getRideState and Travel.getRideState()
if rsEnh and rsEnh.groundParams then
local wantFloat = (S.Cfg.DragonWater == true) or (horseModel:GetAttribute("WaterWalk") == true)
pcall(function()
rsEnh.groundParams.IgnoreWater = not wantFloat
end)
end
local mountedNow = Travel.isMounted()
local doNoclip = (S.Cfg.HorseNoclip == true) and (mountedNow ~= nil or S.State.travelBusy)
if not doNoclip then
if next(noclipOrig) ~= nil then Travel.restoreHorseNoclip() end
return
end
local now = os.clock()
local movedFast = lastNoclipScanPos and ((centerPos - lastNoclipScanPos).Magnitude >= 3.5)
if not movedFast and (now - lastNoclipScanAt < 0.04) then return end
lastNoclipScanAt = now
lastNoclipScanPos = centerPos
local c = S.char()
noclipFloorRC.FilterDescendantsInstances = { c, horseModel }
local standRay = workspace:Raycast(centerPos + Vector3.new(0, 1.5, 0), Vector3.new(0, -14, 0), noclipFloorRC)
local standInst = (standRay and standRay.Instance and not standRay.Instance:IsA("Terrain")) and standRay.Instance or nil
local gY = (standRay and standRay.Position.Y) or tonumber(groundYHint) or (centerPos.Y - 4.2)
for part, orig in pairs(noclipOrig) do
if (not part) or (not part.Parent) or ((part.Position - centerPos).Magnitude > 44) or part == standInst then
if part and part.Parent and part:IsA("BasePart") then
pcall(function() part.CanCollide = orig end)
end
noclipOrig[part] = nil
end
end
noclipOverlap.FilterDescendantsInstances = { c, horseModel }
local function clearSphere(sPos, rad)
local okO, parts = pcall(function() return workspace:GetPartBoundsInRadius(sPos, rad, noclipOverlap) end)
if okO and type(parts) == "table" then
for _, p in ipairs(parts) do
if noclipOrig[p] == nil and p.CanCollide == true and isHorseNoclipObstacle(p, horseModel, gY, standInst) then
noclipOrig[p] = true
p.CanCollide = false
end
end
end
end
clearSphere(centerPos + Vector3.new(0, 1.5, 0), 18)
clearSphere(centerPos + fFlat * 16 + Vector3.new(0, 1.5, 0), 22)
end
table.insert(S.cleanup, Travel.restoreHorseNoclip)
S.trackConn(RunService.PreSimulation:Connect(function(dt)
if not S.alive then return end
if activeRideDir and activeRideDirUntil > 0 and tick() > activeRideDirUntil then
activeRideDir = nil
activeRideDirUntil = 0
end
local hm = Travel.isMounted()
if not hm then
tweenHorseSyncPos = nil
manStallPos = nil
if next(noclipOrig) ~= nil then Travel.restoreHorseNoclip() end
return
end
local rs = Travel.getRideState()
if tweenHorseSyncPos then
local syncP = tweenHorseSyncPos
local curGY = syncP.Y - 4.5
if rs then
local rH = tonumber(rs.rideHeight) or 4.54
curGY = syncP.Y - rH
rs.groundY = curGY
rs.safePos = syncP
rs.fallV = 0
rs.vyFeed = 0
rs.speed = 0
if rs.velocity and rs.velocity.Parent then
rs.velocity.VectorVelocity = Vector3.zero
end
end
Travel.stepHorseEnhancements(hm, syncP, curGY, true, hm:GetPivot().LookVector)
return
end
local hRoot = hm:FindFirstChild("HumanoidRootPart") or hm.PrimaryPart
local hPos = hRoot and hRoot.Position or hm:GetPivot().Position
local hLook = hRoot and hRoot.CFrame.LookVector or hm:GetPivot().LookVector
local now = os.clock()
if (not rs or S.Cfg.HorseNoclip == true or S.State.travelBusy or activeRideDir) and (now - lastRideHookTryAt >= 0.45) then
lastRideHookTryAt = now
ensureRideHook()
rs = Travel.getRideState()
end
local rH = (rs and tonumber(rs.rideHeight)) or 4.54
local curGY = (rs and tonumber(rs.groundY)) or (hPos.Y - rH)
Travel.stepHorseEnhancements(hm, hPos, curGY, false, hLook)
if rs then
local travelActive = (S.State.travelBusy == true) or (activeRideDir ~= nil)
local fVecPre = activeRideDir or Vector3.new(hLook.X, 0, hLook.Z)
local fUnitPre = (fVecPre.Magnitude > 0.05) and fVecPre.Unit or Vector3.new(0, 0, -1)
local waterNowY = probeWaterSurfaceY(hPos)
local aheadWaterY = travelActive and probeWaterSurfaceY(hPos + fUnitPre * 5.5) or nil
local wantWaterFloat = (S.Cfg.DragonWater == true) or (hm:GetAttribute("WaterWalk") == true)
if rs.groundParams then
local wantIgnore = not wantWaterFloat
if rs.groundParams.IgnoreWater ~= wantIgnore then
rs.groundParams.IgnoreWater = wantIgnore
end
end
if wantWaterFloat and waterNowY and curGY < waterNowY - 0.15 then
local liftW = math.min(waterNowY, curGY + math.max(dt, 0.016) * 28)
rs.groundY = math.max(rs.groundY or curGY, liftW)
curGY = rs.groundY
end
if S.Cfg.InfStamina or travelActive or (S.isAutoInfStamOn and S.isAutoInfStamOn()) then
rs.exhausted = false
if type(rs.maxStamina) == "number" then rs.stamina = rs.maxStamina end
end
if travelActive or S.Cfg.Sprint or (S.isAutoSprintOn and S.isAutoSprintOn()) then
local hWalk = S.hum()
if hWalk and hWalk.WalkSpeed < 26 then hWalk.WalkSpeed = 26 end
end
local spd = tonumber(rs.speed) or 0
local hMult = math.clamp((rs.horse and tonumber(rs.horse:GetAttribute("SpeedMultiplier"))) or 1.2, 0.8, 2.5)
local cfgPct = math.clamp((tonumber(S.Cfg.HorseSpeed) or 100) / 100, 0.65, 1.30)
if travelActive and activeRideDir and rs.velocity and rs.velocity.Parent then
local maxCruise = math.clamp(46 * hMult * cfgPct, 42, 65)
local reqSpd = math.clamp(activeRideDir.Magnitude * maxCruise, 24, maxCruise)
local curV = rs.velocity.VectorVelocity
local flatV = Vector3.new(curV.X, 0, curV.Z)
if flatV.Magnitude > reqSpd + 1 then
local capped = flatV.Unit * reqSpd
rs.velocity.VectorVelocity = Vector3.new(capped.X, curV.Y, capped.Z)
end
elseif S.Cfg.HorseBoost and (tonumber(S.Cfg.HorseSpeed) or 100) > 100 and spd > 4 and rs.velocity and rs.velocity.Parent then
local boostMul = math.clamp((tonumber(S.Cfg.HorseSpeed) or 100) / 100, 1.0, 1.30)
local maxMan = math.clamp(46 * hMult * boostMul, 46, 68)
local curV = rs.velocity.VectorVelocity
local flatV = Vector3.new(curV.X, 0, curV.Z)
if flatV.Magnitude > 2 then
local scaled = flatV * boostMul
if scaled.Magnitude > maxMan then scaled = scaled.Unit * maxMan end
rs.velocity.VectorVelocity = Vector3.new(scaled.X, curV.Y, scaled.Z)
end
end
local wantMove = (spd > 4) or (activeRideDir ~= nil)
if wantMove and (S.Cfg.HorseNoclip == true) then
local fDir = fUnitPre
for _, probeD in ipairs({ 2.6, 4.8, 7.2 }) do
local tr = workspace:Raycast(Vector3.new(hPos.X + fDir.X * probeD, math.max(hPos.Y + 12, curGY + 14), hPos.Z + fDir.Z * probeD), Vector3.new(0, -28, 0), noclipTerrRC)
if tr and tr.Position.Y > curGY + 0.45 and tr.Position.Y <= curGY + 9.5 then
local maxLift = math.min(tr.Position.Y, curGY + math.max(dt, 0.016) * 26)
rs.groundY = math.max(rs.groundY or curGY, maxLift)
break
end
end
if not manStallPos then
manStallPos, manStallT = hPos, now
elseif now - manStallT >= 0.35 then
local movedXZ = Vector3.new(hPos.X - manStallPos.X, 0, hPos.Z - manStallPos.Z).Magnitude
manStallPos, manStallT = hPos, now
if movedXZ < 1.0 and (spd > 4 or activeRideDir ~= nil) and (now - manLastJumpAt >= 0.90) then
manLastJumpAt = now
local h = S.hum()
if h then pcall(function() h.Jump = true end) end
end
end
else
manStallPos = nil
end
if spd > 18 and (now - lastStreamAheadAt >= 1.2) then
lastStreamAheadAt = now
local fU = Vector3.new(hLook.X, 0, hLook.Z)
if fU.Magnitude > 0.05 then
local sp = hPos + fU.Unit * 140
task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(sp, 1.5) end) end)
end
end
end
end))
S.trackConn(RunService.RenderStepped:Connect(function()
if not S.alive or S.State.travelCancel or not activeWalkTarget then return end
if os.clock() > activeWalkUntil then
activeWalkTarget = nil
return
end
local hw = S.hum()
local rw = S.hrp()
if not hw or not rw or hw.Health <= 0 or hw.SeatPart then return end
local flat = Vector3.new(activeWalkTarget.X - rw.Position.X, 0, activeWalkTarget.Z - rw.Position.Z)
if flat.Magnitude > 0.35 then
hw:Move(flat.Unit, false)
end
end))
function Travel.walkStep(destPos, durSec)
if not S.alive or S.State.travelCancel or not destPos then return end
local h = S.hum()
if not h or h.Health <= 0 or h.SeatPart then return end
activeWalkTarget = destPos
activeWalkUntil = os.clock() + (tonumber(durSec) or 0.25)
pcall(function() h:MoveTo(destPos) end)
end
function Travel.isInAmuletCave(p)
if not p or p.Y >= 40 then return false end
return p.X >= -1455 and p.X <= -1388 and p.Z >= -868 and p.Z <= -785
end
function Travel.isInMiningCave(p)
if not p or p.Y >= 95 or Travel.isInAmuletCave(p) then return false end
return p.X <= -968 and p.X >= -1460 and p.Z <= -840 and p.Z >= -1260
end
function Travel.walkTo(goalPos, stopDist, checkStop, maxTimeSec, keepSeq)
local function clearWalkCtrl()
if keepSeq then return end
activeWalkTarget = nil
activeWalkUntil = 0
local hc = S.hum()
if hc and not hc.SeatPart then pcall(function() hc:Move(Vector3.zero, false) end) end
end
local okWalk, walkRes = pcall(function()
local r, h = S.hrp(), S.hum()
if not r or not h or h.Health <= 0 then return false end
stopDist = stopDist or 5
if (r.Position - goalPos).Magnitude <= stopDist then return true end
if not keepSeq then
travelSeq = travelSeq + 1
S.State.travelCancel = false
end
local mySeq = travelSeq
local deadlineTick = maxTimeSec and (tick() + maxTimeSec) or nil
Travel.dismountHorse()
h = S.hum()
if h then
pcall(function()
h:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
if h.JumpPower < 45 then h.JumpPower = 50 end
if h.JumpHeight < 6 then h.JumpHeight = 7.2 end
end)
end
r = S.hrp()
if not r then return false end
local inCaveWalk = Travel.isInMiningCavePos(r.Position) or Travel.isInMiningCavePos(goalPos)
or Travel.isInRedCliffPos(r.Position) or Travel.isInRedCliffPos(goalPos)
or Travel.isInAmuletCave(r.Position) or Travel.isInAmuletCave(goalPos)
local function computeSegWps(fromP, toP)
local d = (fromP - toP).Magnitude
local straightLim = inCaveWalk and 14 or 28
if d < straightLim and math.abs(fromP.Y - toP.Y) < 2.2 then
local rcP = RaycastParams.new()
rcP.FilterType = Enum.RaycastFilterType.Exclude
rcP.RespectCanCollide = true
rcP.FilterDescendantsInstances = { S.char() }
local deltaFlat = Vector3.new(toP.X - fromP.X, 0, toP.Z - fromP.Z)
if deltaFlat.Magnitude > 1 then
local rayLen = math.max(1, deltaFlat.Magnitude - 2.0)
local dirU = deltaFlat.Unit
local rightU = Vector3.new(-dirU.Z, 0, dirU.X)
local hitShin = workspace:Raycast(fromP + Vector3.new(0, -1.0, 0), dirU * rayLen, rcP)
local hitTorso = workspace:Raycast(fromP + Vector3.new(0, 1.5, 0), dirU * rayLen, rcP)
local hitL = workspace:Raycast(fromP + Vector3.new(0, 0.3, 0) - rightU * 1.05, dirU * rayLen, rcP)
local hitR = workspace:Raycast(fromP + Vector3.new(0, 0.3, 0) + rightU * 1.05, dirU * rayLen, rcP)
local function clearHit(hRes, maxEnd)
return not hRes or not hRes.Instance or not hRes.Instance.CanCollide or hRes.Distance > maxEnd
end
if clearHit(hitShin, rayLen) and clearHit(hitTorso, d - 3.0) and clearHit(hitL, rayLen) and clearHit(hitR, rayLen) then
return { { Position = fromP, Action = Enum.PathWaypointAction.Walk }, { Position = toP, Action = Enum.PathWaypointAction.Walk } }
end
end
end
local path = PathfindingService:CreatePath({ AgentRadius = inCaveWalk and 1.6 or 2.0, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = inCaveWalk and 4 or 6 })
local ok = pcall(function() path:ComputeAsync(fromP, toP) end)
if ok and path.Status == Enum.PathStatus.Success then
local p = path:GetWaypoints()
if p and #p >= 2 then return p end
end
return { { Position = fromP, Action = Enum.PathWaypointAction.Walk }, { Position = toP, Action = Enum.PathWaypointAction.Walk } }
end
local initFlat = Vector3.new(goalPos.X - r.Position.X, 0, goalPos.Z - r.Position.Z).Magnitude
local roadPts = (initFlat > 90 and not inCaveWalk) and findGridAStar(r.Position, goalPos, false, nil) or { goalPos }
if not roadPts or #roadPts == 0 then roadPts = { goalPos } end
for rIdx = 1, #roadPts do
if not S.alive or mySeq ~= travelSeq or S.State.travelCancel or (checkStop and checkStop()) or (deadlineTick and tick() >= deadlineTick) then
return false
end
r = S.hrp(); h = S.hum()
if not r or not h or h.Health <= 0 then return false end
local segGoal = roadPts[rIdx]
local isFinal = (rIdx == #roadPts)
local segReach = isFinal and stopDist or 18
if Vector3.new(r.Position.X - segGoal.X, 0, r.Position.Z - segGoal.Z).Magnitude <= segReach and (not isFinal or math.abs(r.Position.Y - segGoal.Y) < 8) then
continue
end
local replanAttempt = 0
while S.alive and mySeq == travelSeq and not S.State.travelCancel and (not checkStop or not checkStop()) and (not deadlineTick or tick() < deadlineTick) do
r = S.hrp(); h = S.hum()
if not r or h.Health <= 0 then return false end
if Vector3.new(r.Position.X - segGoal.X, 0, r.Position.Z - segGoal.Z).Magnitude <= segReach and (not isFinal or math.abs(r.Position.Y - segGoal.Y) < 8) then
break
end
local wps = computeSegWps(r.Position, segGoal)
local needReplan = false
for i = 2, #wps do
if not S.alive or mySeq ~= travelSeq or S.State.travelCancel or (checkStop and checkStop()) or (deadlineTick and tick() >= deadlineTick) then return false end
local wp = wps[i]
if wp.Action == Enum.PathWaypointAction.Jump then h.Jump = true end
r = S.hrp()
if not r or h.Health <= 0 then return false end
local wpStartDist = (Vector3.new(wp.Position.X, 0, wp.Position.Z) - Vector3.new(r.Position.X, 0, r.Position.Z)).Magnitude
local wpTimeout = math.max(4.5, (wpStartDist / 11) + 2.5)
local wpReach = (isFinal and i == #wps) and math.min(stopDist, 3.8) or 5.5
activeWalkTarget = wp.Position
activeWalkUntil = math.huge
h:MoveTo(wp.Position)
local t0 = tick()
local lastMoveAt = t0
local lastP, lastPT, stalls = r.Position, tick(), 0
local jumpWinPos, jumpWinT = r.Position, tick()
local lastJumpPulseT, lastBestWpDist = 0, wpStartDist
local function pulseWalkJump()
local jt = tick()
if jt - lastJumpPulseT < 0.14 then return end
local rcC = RaycastParams.new()
rcC.FilterType = Enum.RaycastFilterType.Exclude
rcC.RespectCanCollide = true
rcC.IgnoreWater = true
rcC.FilterDescendantsInstances = { S.char() }
local tightCeiling = workspace:Raycast(r.Position + Vector3.new(0, 1.5, 0), Vector3.new(0, 3.6, 0), rcC)
if tightCeiling then return end
lastJumpPulseT = jt
pcall(function()
h:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
if h.JumpPower < 45 then h.JumpPower = 50 end
if h.JumpHeight < 6 then h.JumpHeight = 7.2 end
h.Jump = true
end)
end
while S.alive and mySeq == travelSeq and not S.State.travelCancel and (not checkStop or not checkStop()) and (not deadlineTick or tick() < deadlineTick) do
r = S.hrp()
if not r or h.Health <= 0 then return false end
local flatWp = Vector3.new(r.Position.X - wp.Position.X, 0, r.Position.Z - wp.Position.Z).Magnitude
local flatGoal = Vector3.new(r.Position.X - goalPos.X, 0, r.Position.Z - goalPos.Z).Magnitude
if (flatWp <= wpReach and math.abs(r.Position.Y - wp.Position.Y) < 8)
or (flatGoal <= stopDist and math.abs(r.Position.Y - goalPos.Y) < 8) then
break
end
local now = tick()
activeWalkTarget = wp.Position
activeWalkUntil = math.huge
if now - lastMoveAt > 0.45 then
h:MoveTo(wp.Position)
lastMoveAt = now
end
if flatWp < lastBestWpDist - 0.5 then
lastBestWpDist = flatWp
lastP = r.Position; lastPT = now; stalls = 0
end
local wantClimb = (wp.Position.Y > r.Position.Y + 0.35) or (goalPos.Y > r.Position.Y + 0.7)
local movedWin = Vector3.new(r.Position.X - jumpWinPos.X, 0, r.Position.Z - jumpWinPos.Z).Magnitude
local slowWin = (now - jumpWinT >= (inCaveWalk and 0.36 or 0.42)) and (movedWin < (inCaveWalk and 0.75 or 0.65))
if now - jumpWinT >= 0.40 then
jumpWinPos = r.Position
jumpWinT = now
end
local fDir = Vector3.new(wp.Position.X - r.Position.X, 0, wp.Position.Z - r.Position.Z)
local slopeOrLipAhead = false
if fDir.Magnitude > 0.35 then
local rcL = RaycastParams.new()
rcL.FilterType = Enum.RaycastFilterType.Exclude
rcL.RespectCanCollide = true
rcL.IgnoreWater = true
rcL.FilterDescendantsInstances = { S.char() }
local fU = fDir.Unit
local sideU = Vector3.new(-fU.Z, 0, fU.X)
for _, yOff in ipairs({ -1.8, -0.8, 0.4 }) do
for _, lat in ipairs({ 0, -0.95, 0.95 }) do
local hitL = workspace:Raycast(r.Position + Vector3.new(0, yOff, 0) + sideU * lat, fU * 4.5, rcL)
if hitL and hitL.Instance and hitL.Instance.CanCollide and hitL.Normal.Y < 0.86 then
slopeOrLipAhead = true
break
end
end
if slopeOrLipAhead then break end
end
end
if wantClimb or slopeOrLipAhead or slowWin then
pulseWalkJump()
end
local dodgingCroc = false
if Travel.shouldAvoidCrocs() then
local cPos, cDist = Travel.findNearestCroc(r.Position, 64)
if cPos then
dodgingCroc = true
h.WalkSpeed = math.max(h.WalkSpeed, 26)
local away = Vector3.new(r.Position.X - cPos.X, 0, r.Position.Z - cPos.Z)
local awayU = away.Magnitude > 0.2 and away.Unit or Vector3.new(0, 0, 1)
local toWp = Vector3.new(wp.Position.X - r.Position.X, 0, wp.Position.Z - r.Position.Z)
local perp = Vector3.new(-awayU.Z, 0, awayU.X)
if toWp.Magnitude > 0.5 and perp:Dot(toWp.Unit) < 0 then perp = -perp end
local escDir = (cDist < 38) and (awayU * 0.78 + perp * 0.62).Unit or (perp * 0.75 + awayU * 0.45).Unit
local rcEsc = RaycastParams.new()
rcEsc.FilterType = Enum.RaycastFilterType.Exclude
rcEsc.RespectCanCollide = true
rcEsc.IgnoreWater = true
rcEsc.FilterDescendantsInstances = { S.char() }
local hEsc = workspace:Raycast(r.Position + Vector3.new(0, 1.5, 0), escDir * 14, rcEsc)
if hEsc and hEsc.Instance and hEsc.Instance.CanCollide and hEsc.Normal.Y < 0.6 then
local altDir = (cDist < 38) and (awayU * 0.78 - perp * 0.62).Unit or (-perp * 0.75 + awayU * 0.45).Unit
escDir = altDir
end
local escDest = r.Position + escDir * 28
activeWalkTarget = escDest
activeWalkUntil = math.huge
h:MoveTo(escDest)
lastMoveAt = now
if cDist < 28 then pulseWalkJump() end
end
end
if Vector3.new(r.Position.X - lastP.X, 0, r.Position.Z - lastP.Z).Magnitude > 1.10 and flatWp < lastBestWpDist + 0.5 then
lastP = r.Position; lastPT = now; stalls = 0
elseif not dodgingCroc and now - lastPT > (inCaveWalk and 0.70 or 0.75) then
stalls = stalls + 1
pulseWalkJump()
h:MoveTo(wp.Position)
if stalls >= 2 then
local toD = Vector3.new(wp.Position.X - r.Position.X, 0, wp.Position.Z - r.Position.Z)
if toD.Magnitude > 0.8 then
local rcS = RaycastParams.new()
rcS.FilterType = Enum.RaycastFilterType.Exclude
rcS.RespectCanCollide = true
rcS.IgnoreWater = true
rcS.FilterDescendantsInstances = { S.char() }
local baseA = math.atan2(toD.Z, toD.X)
local sgn = (replanAttempt % 2 == 0) and 1 or -1
local stepped = false
for _, deg in ipairs({ 50 * sgn, -50 * sgn, 85 * sgn, -85 * sgn, 120 * sgn, -120 * sgn }) do
local ang = baseA + math.rad(deg)
local dv = Vector3.new(math.cos(ang), 0, math.sin(ang))
local hit = workspace:Raycast(r.Position + Vector3.new(0, 2.5, 0), dv * 8, rcS)
if not hit or not hit.Instance or not hit.Instance.CanCollide or hit.Distance > 5.5 then
local sideGoal = r.Position + dv * 7.5
activeWalkTarget = sideGoal
activeWalkUntil = math.huge
h:MoveTo(sideGoal)
for _ = 1, 3 do
pulseWalkJump()
task.wait(0.14)
end
stepped = true
break
end
end
if not stepped then
local backDir = -toD.Unit
local backGoal = r.Position + backDir * 6
activeWalkTarget = backGoal
activeWalkUntil = math.huge
h:MoveTo(backGoal)
pulseWalkJump()
task.wait(0.30)
end
end
lastPT = tick()
if replanAttempt < 4 then
replanAttempt += 1
needReplan = true
break
end
else
lastPT = tick()
end
end
if now - t0 > wpTimeout then
replanAttempt += 1
needReplan = true
break
end
task.wait(0.06)
end
if needReplan then break end
end
if not needReplan or replanAttempt >= 5 then break end
end
end
r = S.hrp()
if r and (r.Position - goalPos).Magnitude > stopDist and not S.State.travelCancel and (not deadlineTick or tick() < deadlineTick) then
activeWalkTarget = goalPos
activeWalkUntil = math.huge
h:MoveTo(goalPos)
local t0 = tick()
local lastMoveAt = t0
local tailLastP, tailLastT, tailJumpT = r.Position, t0, 0
while S.alive and not S.State.travelCancel and tick() - t0 < 4.5 and (not deadlineTick or tick() < deadlineTick) do
r = S.hrp()
if not r or (r.Position - goalPos).Magnitude <= stopDist then break end
local now = tick()
activeWalkTarget = goalPos
activeWalkUntil = math.huge
if now - lastMoveAt > 1.5 then
h:MoveTo(goalPos)
lastMoveAt = now
end
if now - tailLastT >= 0.22 then
local movedTail = Vector3.new(r.Position.X - tailLastP.X, 0, r.Position.Z - tailLastP.Z).Magnitude
tailLastP, tailLastT = r.Position, now
if (movedTail < 1.1 or goalPos.Y > r.Position.Y + 0.5) and now - tailJumpT >= 0.14 then
tailJumpT = now
pcall(function() h.Jump = true end)
end
end
task.wait(0.06)
end
end
return r and (r.Position - goalPos).Magnitude <= (stopDist + 4)
end)
clearWalkCtrl()
return okWalk and walkRes == true
end
function Travel.tweenTo(goalPos, stopDist, labelName, checkStop, opts)
local dismountAtGoal = type(opts) == "table" and opts.dismountAtGoal == true
local keepMounted = type(opts) == "table" and opts.keepMounted == true
local forceHorseTween = type(opts) == "table" and opts.forceHorseTween == true
local r = S.hrp()
if not r then return false end
stopDist = stopDist or 6
local dist = (r.Position - goalPos).Magnitude
if dist <= stopDist then return true end
travelSeq = travelSeq + 1
local mySeq = travelSeq
S.State.travelCancel = false
S.State.travelBusy = true
S.State.travelGoal = labelName or "เป้าหมาย"
S.VUI.setStatus("เดินทาง: " .. S.State.travelGoal .. string.format(" (%.0f m)", dist))
do
local function walkSpine(pts, segLimit)
for _, sp in ipairs(pts) do
if not S.alive or S.State.travelCancel or (checkStop and checkStop()) then return false end
local rr = S.hrp()
if rr and (rr.Position - sp).Magnitude > 9 then
Travel.walkTo(sp, 8, checkStop, segLimit or 18)
end
end
return true
end
local CAVE_OUTSIDE_POS = Vector3.new(-900, 33, -800)
local CAVE_MOUTH_TOP = Vector3.new(-962, 48, -873)
local preInMine = Travel.isInsideMiningCaveFloor(r.Position) or Travel.isInMiningCavePos(r.Position)
local preGoalInMine = Travel.isInMiningCavePos(goalPos)
if preInMine and preGoalInMine then
Travel.dismountHorse()
S.State.travelBusy = false
return Travel.walkTo(goalPos, stopDist, checkStop, 48)
end
if preInMine and not preGoalInMine then
Travel.dismountHorse()
S.VUI.setStatus("เดินออกจากถ้ำแร่ (ไม่ใช้ม้า)...")
Travel.walkTo(CAVE_OUTSIDE_POS, 12, checkStop, 55)
r = S.hrp()
if r and Travel.isInMiningCavePos(r.Position) and S.alive and not S.State.travelCancel and (not checkStop or not checkStop()) then
Travel.walkTo(CAVE_MOUTH_TOP, 10, checkStop, 22)
Travel.walkTo(CAVE_OUTSIDE_POS, 12, checkStop, 35)
r = S.hrp()
end
if not r or not S.alive or S.State.travelCancel or (checkStop and checkStop()) then
S.State.travelBusy = false
return false
end
if Travel.isMounted() then Travel.dismountHorse() end
mySeq = travelSeq
end
if preGoalInMine and not preInMine then
if (r.Position - CAVE_OUTSIDE_POS).Magnitude > 26 then
S.State.travelBusy = false
local reachedMouth = Travel.tweenTo(CAVE_OUTSIDE_POS, 14, "หน้าถ้ำแร่", checkStop, { dismountAtGoal = true })
if not reachedMouth or not S.alive or S.State.travelCancel or (checkStop and checkStop()) then
return false
end
end
Travel.dismountHorse()
return Travel.walkTo(goalPos, stopDist, checkStop, 55)
end
local AMULET_OUTSIDE = Vector3.new(-1390, 8, -735)
local AMULET_TRIGGER = Vector3.new(-1433, 2, -791)
local preInAmulet = Travel.isInAmuletCave(r.Position)
local preGoalInAmulet = Travel.isInAmuletCave(goalPos)
if preInAmulet and preGoalInAmulet then
Travel.dismountHorse()
S.State.travelBusy = false
return Travel.walkTo(goalPos, stopDist, checkStop, 35)
end
if preInAmulet and not preGoalInAmulet then
Travel.dismountHorse()
S.VUI.setStatus("เดินออกจากถ้ำลับน้ำตก (เซียนพระ)...")
if (r.Position - AMULET_TRIGGER).Magnitude > 14 then
Travel.walkTo(AMULET_TRIGGER, 10, checkStop, 30)
end
Travel.walkTo(AMULET_OUTSIDE, 14, checkStop, 35)
r = S.hrp()
if not r or not S.alive or S.State.travelCancel or (checkStop and checkStop()) then
S.State.travelBusy = false
return false
end
mySeq = travelSeq
end
if preGoalInAmulet and not preInAmulet then
if (r.Position - AMULET_OUTSIDE).Magnitude > 28 then
S.State.travelBusy = false
local okA = Travel.tweenTo(AMULET_OUTSIDE, 14, "หน้าถ้ำลับน้ำตก (เซียนพระ)", checkStop, { dismountAtGoal = true })
if not okA or not S.alive or S.State.travelCancel or (checkStop and checkStop()) then
return false
end
end
Travel.dismountHorse()
S.VUI.setStatus("เดินเข้าถ้ำลับหลังน้ำตกไปหาเซียนพระ...")
Travel.walkTo(AMULET_TRIGGER, 10, checkStop, 35)
return Travel.walkTo(goalPos, stopDist, checkStop, 40)
end
local preInRedArea = Travel.isInRedCliffPos(r.Position)
local preGoalInRedArea = Travel.isInRedCliffPos(goalPos)
local preInRedCave = (preInRedArea and r.Position.X < -5465 and r.Position.Y < 275)
local preGoalInRedCave = (preGoalInRedArea and goalPos.X < -5465 and goalPos.Y < 275)
local RED_SAFE_BYPASS = Vector3.new(-5135, 220, -3640)
local RED_OPEN_ROAD = Vector3.new(-5010, 222, -3640)
if preInRedCave and preGoalInRedCave then
Travel.dismountHorse()
S.State.travelBusy = false
return Travel.walkTo(goalPos, stopDist, checkStop, 35)
end
if preInRedArea and not preGoalInRedArea then
Travel.dismountHorse()
S.VUI.setStatus("เดินออกนอกเขตเหมืองผาแดง (เลี่ยงจุดขึ้นเกวียน)...")
local redExit = {}
if preInRedCave then
if r.Position.Y < 210 or r.Position.X < -5545 then
table.insert(redExit, Vector3.new(-5545, 210, -3615))
end
table.insert(redExit, Vector3.new(-5495, 221, -3614))
table.insert(redExit, Vector3.new(-5452, 221, -3614))
end
if r.Position.X < -5335 then
table.insert(redExit, Vector3.new(-5330, 220, -3690))
end
if r.Position.X < -5245 then
table.insert(redExit, Vector3.new(-5244, 220, -3750))
end
table.insert(redExit, RED_SAFE_BYPASS)
table.insert(redExit, RED_OPEN_ROAD)
walkSpine(redExit, 22)
r = S.hrp()
if not r or not S.alive or S.State.travelCancel or (checkStop and checkStop()) then
S.State.travelBusy = false
return false
end
mySeq = travelSeq
elseif preInRedCave and not preGoalInRedCave then
Travel.dismountHorse()
S.VUI.setStatus("ปีนออกจากถ้ำเหมืองผาแดง...")
local redExit = {}
if r.Position.Y < 210 or r.Position.X < -5545 then
table.insert(redExit, Vector3.new(-5545, 210, -3615))
end
table.insert(redExit, Vector3.new(-5495, 221, -3614))
table.insert(redExit, Vector3.new(-5452, 221, -3614))
walkSpine(redExit, 18)
r = S.hrp()
if not r or not S.alive or S.State.travelCancel or (checkStop and checkStop()) then
S.State.travelBusy = false
return false
end
mySeq = travelSeq
elseif preGoalInRedArea and not preInRedArea then
if (r.Position - RED_OPEN_ROAD).Magnitude > 35 then
S.State.travelBusy = false
local okOuter = Travel.tweenTo(RED_OPEN_ROAD, 16, "ทางเข้าเหมืองผาแดง", checkStop, { dismountAtGoal = true })
if not okOuter or not S.alive or S.State.travelCancel or (checkStop and checkStop()) then
return false
end
end
Travel.dismountHorse()
local redEnter = { RED_SAFE_BYPASS, Vector3.new(-5244, 220, -3750) }
if preGoalInRedCave then
table.insert(redEnter, Vector3.new(-5330, 220, -3690))
table.insert(redEnter, Vector3.new(-5452, 221, -3614))
table.insert(redEnter, Vector3.new(-5495, 221, -3614))
end
walkSpine(redEnter, 22)
return Travel.walkTo(goalPos, stopDist, checkStop, 35)
end
if preGoalInRedCave and not preInRedCave then
local redPortal = Vector3.new(-5452, 221, -3614)
if (r.Position - redPortal).Magnitude > 28 then
S.State.travelBusy = false
local okP = Travel.tweenTo(redPortal, 12, "ปากถ้ำเหมืองผาแดง", checkStop, { dismountAtGoal = true, noHorse = true })
if not okP or not S.alive or S.State.travelCancel or (checkStop and checkStop()) then
return false
end
end
Travel.dismountHorse()
walkSpine({ Vector3.new(-5495, 221, -3614) }, 16)
return Travel.walkTo(goalPos, stopDist, checkStop, 35)
end
local preInWat = (r.Position.X >= -232 and r.Position.X <= -112 and r.Position.Z >= -425 and r.Position.Z <= -248 and r.Position.Y >= 20 and r.Position.Y < 85)
local preGoalInWat = (goalPos.X >= -232 and goalPos.X <= -112 and goalPos.Z >= -425 and goalPos.Z <= -248 and goalPos.Y >= 20 and goalPos.Y < 85)
local watStairTop = Vector3.new(-116, 27, -289)
local watOutGate = Vector3.new(-86, 16, -268)
if preInWat and preGoalInWat then
S.State.travelBusy = false
return Travel.walkTo(goalPos, stopDist, checkStop, 28)
end
if preInWat and not preGoalInWat then
S.VUI.setStatus("เดินออกจากวัดไทย...")
Travel.walkTo(watStairTop, 6, checkStop, 12)
Travel.walkTo(watOutGate, 8, checkStop, 12)
r = S.hrp()
if not r or not S.alive or S.State.travelCancel or (checkStop and checkStop()) then
S.State.travelBusy = false
return false
end
mySeq = travelSeq
end
if preGoalInWat and not preInWat then
if (r.Position - watOutGate).Magnitude > 28 then
S.State.travelBusy = false
local okW = Travel.tweenTo(watOutGate, 10, "หน้าวัดไทย", checkStop, { dismountAtGoal = true })
if not okW or not S.alive or S.State.travelCancel or (checkStop and checkStop()) then
return false
end
end
Travel.dismountHorse()
Travel.walkTo(watStairTop, 6, checkStop, 12)
return Travel.walkTo(goalPos, stopDist, checkStop, 25)
end
end
r = S.hrp()
if not r then S.State.travelBusy = false; return false end
S.State.travelGoalPos = goalPos
local noHorse = type(opts) == "table" and opts.noHorse == true
if Travel.isInNoHorseZone(r.Position) or Travel.isInNoHorseZone(goalPos) then
noHorse = true
if Travel.isMounted() then Travel.dismountHorse() end
end
dist = (r.Position - goalPos).Magnitude
local useHorse = (not noHorse) and (forceHorseTween or keepMounted or S.Cfg.HorseRide) and dist >= ((forceHorseTween or keepMounted) and 22 or (tonumber(S.Cfg.HorseMinDist) or 120))
if useHorse and not forceHorseTween then
Travel.ensureOpenMountSpot(goalPos)
r = S.hrp()
if not r or not S.alive or S.State.travelCancel or (checkStop and checkStop()) then
S.State.travelBusy = false
return false
end
dist = (r.Position - goalPos).Magnitude
useHorse = (not noHorse) and (forceHorseTween or keepMounted or S.Cfg.HorseRide) and dist >= ((forceHorseTween or keepMounted) and 22 or (tonumber(S.Cfg.HorseMinDist) or 120))
end
local horseModel
if useHorse then
horseModel = Travel.mountHorse(forceHorseTween or keepMounted)
end
if not S.alive or mySeq ~= travelSeq or S.State.travelCancel then
S.State.travelBusy = false
return false
end
local isRideMode = (not forceHorseTween) and (S.Cfg.TravelMode == "ride" and horseModel ~= nil)
local horseMult = math.clamp((horseModel and tonumber(horseModel:GetAttribute("SpeedMultiplier"))) or 1.2, 0.8, 2.5)
local safeHorseMax = math.clamp(46 * horseMult, 42, 62)
local speed = horseModel and math.clamp(tonumber(S.Cfg.TweenSpeed) or 46, 26, safeHorseMax) or math.clamp(tonumber(S.Cfg.WalkBoost) or 26, 16, 26)
if isRideMode then
speed = math.clamp(46 * horseMult * ((tonumber(S.Cfg.HorseSpeed) or 100) / 100), 34, 65)
end
S.VUI.setStatus("คำนวณเส้นทาง...")
local blocked = {}
local huntWater = (S.Cfg.WalkOnWater == true)
local allowWater = forceHorseTween or (horseModel == nil and huntWater) or (S.Cfg.DragonWater == true)
local lastStreamAt = 0
local wps = { goalPos }
local MINE_CENTER = Vector3.new(-1180, 10, -1020)
local MINE_MOUTH = Vector3.new(-963, 31, -871)
local MINE_TUNNEL = Vector3.new(-998, 29, -885)
local MINE_APRON = Vector3.new(-900, 33, -800)
local goalInMine = Travel.isInMiningCavePos(goalPos)
local startInMine = Travel.isInMiningCavePos(r.Position)
local avoidMine = (not goalInMine and not startInMine)
do
local gNav = getNavGrid()
if gNav then
local avoidWat = not (
(r.Position.X >= -252 and r.Position.X <= -94 and r.Position.Z >= -435 and r.Position.Z <= -238)
or (goalPos.X >= -252 and goalPos.X <= -94 and goalPos.Z >= -435 and goalPos.Z <= -238)
)
local cStations = Travel.getCarriageStations()
for gr = 1, gNav.rows do
for gc = 1, gNav.cols do
local wx = gNav.x0 + (gc - 0.5) * gNav.cs
local wz = gNav.z0 + (gr - 0.5) * gNav.cs
if avoidMine and ((wx - MINE_CENTER.X) ^ 2 + (wz - MINE_CENTER.Z) ^ 2) < (155 ^ 2) then
blocked[(gr - 1) * gNav.cols + gc] = true
elseif avoidWat and wx >= -256 and wx <= -92 and wz >= -438 and wz <= -236 then
blocked[(gr - 1) * gNav.cols + gc] = true
else
for _, stPos in ipairs(cStations) do
if Vector3.new(goalPos.X - stPos.X, 0, goalPos.Z - stPos.Z).Magnitude > 30
and ((wx - stPos.X) ^ 2 + (wz - stPos.Z) ^ 2) < (34 ^ 2) then
blocked[(gr - 1) * gNav.cols + gc] = true
break
end
end
end
end
end
end
end
local wpList = nil
if not startInMine and not goalInMine then
wpList = findWorldRoadWps(r.Position, goalPos, avoidMine)
end
if goalInMine and not startInMine then
wpList = {}
if Vector3.new(r.Position.X - MINE_MOUTH.X, 0, r.Position.Z - MINE_MOUTH.Z).Magnitude > 95 then
table.insert(wpList, MINE_APRON)
end
if Vector3.new(goalPos.X - MINE_MOUTH.X, 0, goalPos.Z - MINE_MOUTH.Z).Magnitude > 22 then
table.insert(wpList, MINE_MOUTH)
end
if goalPos.X < -990 then table.insert(wpList, MINE_TUNNEL) end
table.insert(wpList, goalPos)
elseif startInMine and not goalInMine then
wpList = {}
if r.Position.X < -1005 then table.insert(wpList, MINE_TUNNEL) end
if Vector3.new(r.Position.X - MINE_MOUTH.X, 0, r.Position.Z - MINE_MOUTH.Z).Magnitude > 18 then
table.insert(wpList, MINE_MOUTH)
end
table.insert(wpList, MINE_APRON)
table.insert(wpList, goalPos)
elseif avoidMine then
local ax, az = r.Position.X, r.Position.Z
local bx, bz = goalPos.X, goalPos.Z
local abx, abz = bx - ax, bz - az
local ab2 = abx * abx + abz * abz
if ab2 > 1 then
local t = math.clamp(((MINE_CENTER.X - ax) * abx + (MINE_CENTER.Z - az) * abz) / ab2, 0, 1)
local cx, cz = ax + abx * t, az + abz * t
if t > 0.001 and t < 0.999 and ((cx - MINE_CENTER.X) ^ 2 + (cz - MINE_CENTER.Z) ^ 2) < (185 ^ 2) and ((ax > -990 and bx < -1020) or (ax < -1020 and bx > -990)) then
wpList = {}
if bx < ax then
if ax > -900 and az > -850 then table.insert(wpList, Vector3.new(-870, 32, -735)) end
table.insert(wpList, Vector3.new(-1060, 56, -730))
if bx < -1230 then table.insert(wpList, Vector3.new(-1265, 45, -720)) end
if bx < -1480 then table.insert(wpList, Vector3.new(-1510, 12, -720)) end
else
if ax < -1480 then table.insert(wpList, Vector3.new(-1510, 12, -720)) end
if ax < -1230 then table.insert(wpList, Vector3.new(-1265, 45, -720)) end
table.insert(wpList, Vector3.new(-1060, 56, -730))
if bx > -900 and bz > -850 then table.insert(wpList, Vector3.new(-870, 32, -735)) end
end
table.insert(wpList, goalPos)
end
end
end
local obsRC = RaycastParams.new()
obsRC.FilterType = Enum.RaycastFilterType.Exclude
obsRC.RespectCanCollide = true
obsRC.IgnoreWater = true
obsRC.FilterDescendantsInstances = buildExclude()
local preRideH = isRideMode and 4.54 or (horseModel and 2.0) or 3.1
local function isTownClutter(inst, baseG)
if not inst or inst:IsA("Terrain") then return false end
if noclipOrig[inst] == true then return true end
if not inst.CanCollide or inst.Transparency >= 0.65 then return true end
if horseModel and S.Cfg.HorseNoclip == true and isHorseNoclipObstacle(inst, horseModel, baseG, nil) then return true end
local cf = inst.CFrame
local sz = inst.Size
local halfY = 0.5 * (math.abs(cf.RightVector.Y) * sz.X + math.abs(cf.UpVector.Y) * sz.Y + math.abs(cf.LookVector.Y) * sz.Z)
local topY = cf.Position.Y + halfY
if baseG and topY <= (baseG + 1.8) then return true end
if not baseG and sz.Y <= 1.8 then return true end
if math.max(sz.X, sz.Z) < 0.8 and sz.Y < 8 then return true end
local ln = inst.Name:lower()
for _, kw in ipairs({ "leaf", "leaves", "needle", "foliage", "grass", "herb", "flower", "plant", "bush", "bund", "bundslope", "rice", "paddy", "furrow", "cell_" }) do
if ln:find(kw, 1, true) then return true end
end
local m = inst:FindFirstAncestorOfClass("Model")
if m and (m:FindFirstChildOfClass("Humanoid") or CollectionService:HasTag(m, "RideableHorse")) then return true end
return false
end
local function rayBlocked(originPos, dirVec, range)
local flatDir = Vector3.new(dirVec.X, 0, dirVec.Z)
if flatDir.Magnitude < 0.05 then return nil end
local uDir = flatDir.Unit
local sideDir = Vector3.new(-uDir.Z, 0, uDir.X)
local bestHit = nil
local baseG = originPos.Y - preRideH
for _, gOff in ipairs({ 1.5, 3.0, 4.3, 5.6, 6.8 }) do
for _, lat in ipairs({ 0, -2.6, 2.6 }) do
local origin = Vector3.new(originPos.X, baseG + gOff, originPos.Z) + sideDir * lat
local rh = workspace:Raycast(origin, uDir * range, obsRC)
if rh and rh.Instance and rh.Instance.CanCollide and not rh.Instance:IsA("Terrain") and (rh.Normal.Y < 0.58 or gOff >= 4.2) and not isTownClutter(rh.Instance, baseG) then
local rn = rh.Instance.Name:lower()
local pn = rh.Instance.Parent and rh.Instance.Parent.Name:lower() or ""
if gOff >= 5.0 and (rn:find("tree", 1, true) or rn:find("pine", 1, true) or rn:find("branch", 1, true) or rn:find("canopy", 1, true) or pn:find("tree", 1, true) or pn:find("pine", 1, true)) then
continue
end
if gOff < 6.5 and not rh.Instance:IsA("Terrain") then
local fnL = rh.Instance:GetFullName():lower()
local inHouseF = fnL:find("cityhouses", 1, true) or fnL:find("thaihouse", 1, true) or fnL:find("thaiwoodenhouse", 1, true) or fnL:find("safehouses", 1, true) or fnL:find("old_wooden_fence", 1, true) or fnL:find("huntervillage", 1, true) or fnL:find("banrimbueng", 1, true) or fnL:find("shopbranches", 1, true) or fnL:find("banditfortress", 1, true)
local isFenceOrWall = rn:find("fence", 1, true) or rn:find("plank", 1, true) or rn:find("wall", 1, true) or rn:find("post", 1, true) or pn:find("fence", 1, true) or (inHouseF and rh.Position.Y > baseG + 1.8)
if not isFenceOrWall and (isWalkableName(rn) or rh.Instance:GetAttribute("HorseFloor") ~= nil) then
local sp = workspace:Raycast(rh.Position + uDir * 0.8 + Vector3.new(0, 3.6, 0), Vector3.new(0, -5.0, 0), obsRC)
if sp and sp.Position.Y <= baseG + 1.8 then continue end
elseif not isFenceOrWall then
local sp = workspace:Raycast(rh.Position + uDir * 0.8 + Vector3.new(0, 2.5, 0), Vector3.new(0, -4.0, 0), obsRC)
if sp and sp.Position.Y <= baseG + 1.05 then continue end
end
end
if not bestHit or rh.Distance < bestHit.Distance then bestHit = rh end
end
end
end
return bestHit
end
local function isSlopeBlocked(originPos, dirVec, checkDist)
local flatDir = Vector3.new(dirVec.X, 0, dirVec.Z)
if flatDir.Magnitude < 0.05 then return nil end
local uDir = flatDir.Unit
local maxD = math.min(checkDist or 26, 30)
local probeRC = RaycastParams.new()
probeRC.FilterType = Enum.RaycastFilterType.Include
probeRC.FilterDescendantsInstances = { workspace.Terrain }
probeRC.IgnoreWater = true
local baseG = originPos.Y - preRideH
local baseHit = workspace:Raycast(Vector3.new(originPos.X, originPos.Y + 6, originPos.Z), Vector3.new(0, -18, 0), probeRC)
if baseHit then baseG = baseHit.Position.Y end
local prevY = baseG
local prevD = 0
for _, d in ipairs({ 3, 6, 12, 18, 24, maxD }) do
if d <= maxD + 0.5 then
local p = Vector3.new(originPos.X + uDir.X * d, math.max(prevY + 26, originPos.Y + 26), originPos.Z + uDir.Z * d)
local rh = workspace:Raycast(p, Vector3.new(0, -68, 0), probeRC)
if rh then
local stepRise = rh.Position.Y - prevY
local stepLen = math.max(d - prevD, 1)
if rh.Normal.Y < 0.40 and rh.Position.Y > prevY + 1.8 then
return { Distance = d, Normal = rh.Normal, Position = rh.Position, Instance = rh.Instance }
end
if stepRise > stepLen * 1.15 or (rh.Position.Y - baseG) > math.max(18.0, d * 0.85) then
return { Distance = d, Normal = Vector3.new(-uDir.X, 0.35, -uDir.Z).Unit, Position = rh.Position, Instance = rh.Instance }
end
prevY = rh.Position.Y
prevD = d
end
end
end
return nil
end
local function advanceWpsFrom(pos, list, reachR)
if type(list) ~= "table" or #list <= 1 then return 1 end
local rr = reachR or 20
local bestIdx, bestD = 1, math.huge
for i = 1, #list do
local cw = list[i]
local d = Vector3.new(cw.X - pos.X, 0, cw.Z - pos.Z).Magnitude
if d < bestD then bestD = d; bestIdx = i end
end
local idx = bestIdx
while idx < #list do
local cw, nw = list[idx], list[idx + 1]
local dc = Vector3.new(cw.X - pos.X, 0, cw.Z - pos.Z)
local seg = Vector3.new(nw.X - cw.X, 0, nw.Z - cw.Z)
if dc.Magnitude <= rr or (seg.Magnitude > 1 and Vector3.new(pos.X - cw.X, 0, pos.Z - cw.Z):Dot(seg.Unit) > 0 and Vector3.new(nw.X - pos.X, 0, nw.Z - pos.Z).Magnitude < Vector3.new(nw.X - cw.X, 0, nw.Z - cw.Z).Magnitude + 6) then
idx = idx + 1
else
break
end
end
return idx
end
local gridTarget = (wpList and wpList[1]) or goalPos
local gCheck = getNavGrid()
if gCheck and not (goalInMine and startInMine) then
local segTargets = wpList or { goalPos }
local builtWps = {}
local segFrom = r.Position
for _, segTo in ipairs(segTargets) do
if inMapBounds(gCheck, segFrom) or inMapBounds(gCheck, segTo) then
local candWps = findGridAStar(segFrom, segTo, allowWater, blocked)
if candWps and #candWps > 0 then
local pathLen = 0
local prev = segFrom
for _, pt in ipairs(candWps) do
pathLen = pathLen + Vector3.new(pt.X - prev.X, 0, pt.Z - prev.Z).Magnitude
prev = pt
end
local refDist = Vector3.new(segTo.X - segFrom.X, 0, segTo.Z - segFrom.Z).Magnitude
if pathLen <= refDist * 2.5 + 200 then
for _, pt in ipairs(candWps) do table.insert(builtWps, pt) end
else
table.insert(builtWps, segTo)
end
else
table.insert(builtWps, segTo)
end
else
table.insert(builtWps, segTo)
end
segFrom = segTo
end
if #builtWps > 0 then wps = builtWps end
elseif wpList then
wps = wpList
end
local wpIdx = advanceWpsFrom(r.Position, wps, isRideMode and 34 or 22)
local curPos = (horseModel and horseModel.Parent) and horseModel:GetPivot().Position or r.Position
local gy0 = Travel.groundY(curPos, curPos.Y, curPos.Y, true)
local rideH = (horseModel and math.clamp(curPos.Y - gy0, 1.1, 2.5)) or 3.1
preRideH = isRideMode and 4.54 or rideH
local lastRep, pulls, lastRemountAt = tick(), 0, 0
local cliffClimbUntil = 0
local smoothLook = Vector3.new(r.CFrame.LookVector.X, 0, r.CFrame.LookVector.Z)
if smoothLook.Magnitude < 0.05 then smoothLook = Vector3.new(0, 0, -1) else smoothLook = smoothLook.Unit end
local bestGoalDist, lastImproveT = (goalPos - curPos).Magnitude, tick()
local terrRC = RaycastParams.new()
terrRC.FilterType = Enum.RaycastFilterType.Include
terrRC.FilterDescendantsInstances = { workspace.Terrain }
terrRC.IgnoreWater = true
local lastProgT, lastProgPos = tick(), curPos
local pullbackCooldownUntil = 0
local bypassDir, bypassUntil, bypassSign = nil, 0, 1
local unmountSince, stuckCount, footRecoveries = 0, 0, 0
local function pickOpenFanDir(originPos, wantDir, probeDist, preferSign, angList)
local baseAng = math.atan2(wantDir.Z, wantDir.X)
local signA = preferSign or bypassSign or 1
local bestD, bestScore, bestSign = nil, -1e9, signA
local passes = angList and { { angs = angList, dist = probeDist } } or {
{ angs = { 28, 56, 86, 118, 148 }, dist = probeDist },
{ angs = { 35, 65, 95, 125, 150, 168 }, dist = math.max(probeDist, 32) },
}
for _, pass in ipairs(passes) do
for _, deg in ipairs(pass.angs) do
for _, sg in ipairs({ signA, -signA }) do
local ang = baseAng + math.rad(deg * sg)
local d = Vector3.new(math.cos(ang), 0, math.sin(ang))
local hitObs = rayBlocked(originPos, d, pass.dist)
local hitSlope = isSlopeBlocked(originPos, d, math.min(pass.dist, 28))
local clr = pass.dist
if hitObs and hitObs.Distance < clr then clr = hitObs.Distance end
if hitSlope and hitSlope.Distance < clr then clr = hitSlope.Distance end
if clr >= 6.0 then
local endPos = originPos + d * math.min(clr, 18)
local endGY = Travel.groundY(endPos, originPos.Y, originPos.Y, false)
local climbPen = math.max(0, endGY - (originPos.Y - preRideH) - 3) * 0.25
local waterPen = (not allowWater and (probeOpenWaterY(endPos) or probeOpenWaterY(originPos + d * math.min(clr, 32)))) and 85 or 0
local crocPen = 0
if Travel.shouldAvoidCrocs() then
local cpF, cdF = Travel.findNearestCroc(endPos, 72)
if cpF then crocPen = 140 - cdF end
end
local sc = clr + d:Dot(wantDir) * 10 + (sg == signA and 2.5 or 0) - climbPen - waterPen - crocPen
if sc > bestScore then bestScore = sc; bestD = d; bestSign = sg end
end
end
if bestD and bestScore >= pass.dist * 0.85 then break end
end
if bestD then break end
end
return bestD, bestSign
end
local function pickMountainSkirtPoint(originPos, goalDir, wallNorm)
local baseDir = (goalDir and goalDir.Magnitude > 0.05) and Vector3.new(goalDir.X, 0, goalDir.Z).Unit or Vector3.new(0, 0, -1)
local nFlat = wallNorm and Vector3.new(wallNorm.X, 0, wallNorm.Z) or nil
if nFlat and nFlat.Magnitude > 0.05 then nFlat = nFlat.Unit else nFlat = nil end
local bestPt, bestScore = nil, -1e9
for _, radDist in ipairs({ 34, 58 }) do
for deg = 0, 330, 30 do
local ang = math.atan2(baseDir.Z, baseDir.X) + math.rad(deg)
local d = Vector3.new(math.cos(ang), 0, math.sin(ang))
local h1 = rayBlocked(originPos, d, math.min(radDist, 32))
local h2 = isSlopeBlocked(originPos, d, math.min(radDist, 28))
if not h1 and not h2 then
local cand = originPos + d * radDist
local rh = workspace:Raycast(Vector3.new(cand.X, originPos.Y + 28, cand.Z), Vector3.new(0, -68, 0), terrRC)
if not rh or rh.Normal.Y >= 0.57 then
local gy = rh and rh.Position.Y or Travel.groundY(cand, originPos.Y, originPos.Y, false)
if math.abs(gy - (originPos.Y - preRideH)) <= 18 then
local sc = d:Dot(baseDir) * 14 + (nFlat and d:Dot(nFlat) * 10 or 0) + (radDist * 0.15) - math.max(0, gy - originPos.Y) * 0.4
if sc > bestScore then
bestScore = sc
bestPt = Vector3.new(cand.X, gy + 2, cand.Z)
end
end
end
end
end
end
return bestPt
end
local function slideAlongNormal(wantDir, hitNorm)
local nf = Vector3.new(hitNorm.X, 0, hitNorm.Z)
if nf.Magnitude < 0.05 then return nil end
nf = nf.Unit
local tA = Vector3.new(-nf.Z, 0, nf.X)
local tB = -tA
return (tA:Dot(wantDir) >= tB:Dot(wantDir)) and tA or tB, nf
end
local rideHooked = false
local vimUsed = false
local vimSvc = nil
local lastHookRetry = 0
local horseStallCount = 0
if isRideMode then
rideHooked = ensureRideHook()
lastHookRetry = tick()
if not rideHooked then
pcall(function() vimSvc = game:GetService("VirtualInputManager") end)
end
end
if horseModel and S.R.HorseThrottle then
pcall(function() S.R.HorseThrottle:FireServer(true) end)
end
local function restoreRideCtrl()
activeRideDir = nil
activeWalkTarget = nil
activeWalkUntil = 0
tweenHorseSyncPos = nil
Travel.restoreHorseNoclip()
if vimUsed and vimSvc then
pcall(function() vimSvc:SendKeyEvent(false, Enum.KeyCode.W, false, game) end)
vimUsed = false
end
if horseModel and S.R.HorseThrottle then pcall(function() S.R.HorseThrottle:FireServer(false) end) end
end
local lastHorseJumpAt = 0
local horseStallRefPos = (horseModel and horseModel.Parent) and horseModel:GetPivot().Position or r.Position
local horseStallRefT = tick()
local lastWpTrack = wpIdx
while S.alive and mySeq == travelSeq and not S.State.travelCancel and (not checkStop or not checkStop()) do
local dt = RunService.Heartbeat:Wait()
r = S.hrp()
local h = S.hum()
if not r or not h or h.Health <= 0 then
restoreRideCtrl()
S.State.travelBusy = false
return false
end
if horseModel and not Travel.isMounted() then
if unmountSince == 0 then
unmountSince = tick()
elseif tick() - unmountSince >= 0.70 then
unmountSince = 0
if (not noHorse) and (not Travel.isInNoHorseZone(r.Position)) and (keepMounted or S.Cfg.HorseRide) and tick() - lastRemountAt > 4 then
lastRemountAt = tick()
local _, overW = Travel.groundY(r.Position, r.Position.Y, r.Position.Y)
local hasWW = (horseModel:GetAttribute("WaterWalk") == true) or huntWater
if keepMounted or not overW or hasWW then
local preMSeq = travelSeq
horseModel = Travel.mountHorse(keepMounted)
if not S.State.travelCancel and (not checkStop or not checkStop()) and travelSeq >= preMSeq then mySeq = travelSeq end
else
horseModel = nil
end
elseif noHorse or Travel.isInNoHorseZone(r.Position) or (not keepMounted and not S.Cfg.HorseRide) then
horseModel = nil
end
curPos = (horseModel and horseModel.Parent) and horseModel:GetPivot().Position or r.Position
local gNow = Travel.groundY(curPos, curPos.Y, curPos.Y)
rideH = (horseModel and math.clamp(curPos.Y - gNow, 1.1, 2.4)) or 3.1
end
else
unmountSince = 0
end
local actualPos = (horseModel and horseModel.Parent) and horseModel:GetPivot().Position or r.Position
if (actualPos - curPos).Magnitude > 32 then
pulls = pulls + 1
curPos = actualPos
speed = math.max(30, speed * 0.82)
pullbackCooldownUntil = tick() + 0.35
local g = getNavGrid()
if g and inMapBounds(g, curPos) then
local bc, br = worldToCell(g, curPos)
blocked[(br - 1) * g.cols + bc] = true
wps = findGridAStar(curPos, gridTarget or goalPos, allowWater, blocked) or { goalPos }
if wpList then
for i = 2, #wpList do table.insert(wps, wpList[i]) end
end
wpIdx = advanceWpsFrom(curPos, wps, isRideMode and 34 or 22)
end
if pulls >= 4 and (goalPos - curPos).Magnitude <= 30 then
break
end
end
local flatGoal = Vector3.new(goalPos.X - curPos.X, 0, goalPos.Z - curPos.Z)
if flatGoal.Magnitude < bestGoalDist - 2 then
if flatGoal.Magnitude < bestGoalDist - 40 then
footRecoveries = 0
stuckCount = 0
end
bestGoalDist = flatGoal.Magnitude
lastImproveT = tick()
elseif tick() - lastImproveT > 3.2 and flatGoal.Magnitude <= stopDist + 4 then
if (dismountAtGoal or not keepMounted) and horseModel and Travel.isMounted() then
restoreRideCtrl()
Travel.dismountHorse()
horseModel = nil
isRideMode = false
end
break
elseif not dismountAtGoal and not keepMounted and horseModel and not isRideMode and flatGoal.Magnitude <= 65 and tick() - lastImproveT > 3.5 then
restoreRideCtrl()
Travel.dismountHorse()
horseModel = nil
isRideMode = false
break
end
if not keepMounted and (horseModel ~= nil) and flatGoal.Magnitude <= (isRideMode and math.max(stopDist + 24, 34) or math.max(stopDist + 10, 18)) then
local _, curOverW = Travel.groundY(curPos, curPos.Y, curPos.Y)
if (not curOverW and not allowWater) or flatGoal.Magnitude <= 16 then
restoreRideCtrl()
Travel.dismountHorse()
horseModel = nil
isRideMode = false
curPos = (S.hrp() and S.hrp().Position) or curPos
rideH = 3.1
end
end
if flatGoal.Magnitude <= stopDist and (math.abs(goalPos.Y - curPos.Y) <= 8 or flatGoal.Magnitude <= 6) then
if dismountAtGoal and Travel.isMounted() then
restoreRideCtrl()
Travel.dismountHorse()
end
break
end
local curWp = wps[wpIdx] or goalPos
local wpDelta = Vector3.new(curWp.X - curPos.X, 0, curWp.Z - curPos.Z)
local function calcWpReach(idx, delta)
if not isRideMode then return 16 end
if idx < #wps then
local nxt = wps[idx + 1]
local seg = Vector3.new(nxt.X - curWp.X, 0, nxt.Z - curWp.Z)
if delta.Magnitude > 1 and seg.Magnitude > 1 then
local rDot = delta.Unit:Dot(seg.Unit)
if rDot < 0.78 then return 11 end
end
return 22
end
return math.max(stopDist, 18)
end
local wpReach = calcWpReach(wpIdx, wpDelta)
while wpIdx < #wps do
local nxtWp = wps[wpIdx + 1]
local seg = Vector3.new(nxtWp.X - curWp.X, 0, nxtWp.Z - curWp.Z)
local pastSeg = false
if seg.Magnitude > 1 then
local segU = seg.Unit
local turnKeep = (wpDelta.Magnitude > 1) and wpDelta.Unit:Dot(segU) or 1
if turnKeep >= 0.68 or wpDelta.Magnitude < 22 then
local progAlong = Vector3.new(curPos.X - curWp.X, 0, curPos.Z - curWp.Z):Dot(segU)
local toNxt = Vector3.new(nxtWp.X - curPos.X, 0, nxtWp.Z - curPos.Z).Magnitude
pastSeg = (progAlong >= -1.5 and wpDelta.Magnitude < 45) or (toNxt + 8 < wpDelta.Magnitude and wpDelta.Magnitude < 65)
end
end
if wpDelta.Magnitude <= wpReach or pastSeg then
wpIdx = wpIdx + 1
curWp = wps[wpIdx] or goalPos
wpDelta = Vector3.new(curWp.X - curPos.X, 0, curWp.Z - curPos.Z)
wpReach = calcWpReach(wpIdx, wpDelta)
if wpIdx > lastWpTrack then
lastWpTrack = wpIdx
lastImproveT = tick()
end
else
break
end
end
local stepDir = wpDelta.Magnitude > 0.1 and wpDelta.Unit or Vector3.zero
local rawStepDir = stepDir
local crocDodgingNow = false
if Travel.shouldAvoidCrocs() and flatGoal.Magnitude > stopDist + 6 then
local cPos, cDist = Travel.findNearestCroc(curPos, 82)
if cPos then
crocDodgingNow = true
local gCroc = getNavGrid()
if gCroc and inMapBounds(gCroc, cPos) and (not S.State._lastCrocReplan or tick() - S.State._lastCrocReplan > 2.2) then
S.State._lastCrocReplan = tick()
local cc0, cr0 = worldToCell(gCroc, cPos)
for dr = -4, 4 do
for dc = -4, 4 do
local nc, nr = cc0 + dc, cr0 + dr
if nc >= 1 and nc <= gCroc.cols and nr >= 1 and nr <= gCroc.rows then
blocked[(nr - 1) * gCroc.cols + nc] = true
end
end
end
local newCrocWps = findGridAStar(curPos, gridTarget or goalPos, false, blocked)
if newCrocWps and #newCrocWps > 0 then
wps = newCrocWps
if wpList then
for i = 2, #wpList do table.insert(wps, wpList[i]) end
end
wpIdx = advanceWpsFrom(curPos, wps, isRideMode and 28 or 18)
end
end
local away = Vector3.new(curPos.X - cPos.X, 0, curPos.Z - cPos.Z)
local awayU = away.Magnitude > 0.2 and away.Unit or Vector3.new(0, 0, 1)
local perp = Vector3.new(-awayU.Z, 0, awayU.X)
if rawStepDir.Magnitude > 0.1 and perp:Dot(rawStepDir) < 0 then perp = -perp end
local dodgeA = (cDist < 48) and (awayU * 0.80 + perp * 0.60).Unit or (perp * 0.72 + awayU * 0.50 + rawStepDir * 0.20).Unit
local dodgeB = (cDist < 48) and (awayU * 0.80 - perp * 0.60).Unit or (-perp * 0.72 + awayU * 0.50 + rawStepDir * 0.20).Unit
local function isDryClear(dv)
return (not rayBlocked(curPos, dv, 22)) and (not isSlopeBlocked(curPos, dv, 20)) and (allowWater or not probeOpenWaterY(curPos + dv * 18))
end
local dodge = dodgeA
if not isDryClear(dodgeA) then
if isDryClear(dodgeB) then
dodge = dodgeB
elseif isDryClear(awayU) then
dodge = awayU
elseif not rayBlocked(curPos, awayU, 16) then
dodge = awayU
end
end
if dodge.Magnitude > 0.05 then
stepDir = dodge
bypassDir = dodge; bypassUntil = tick() + 1.25
end
h.WalkSpeed = math.max(h.WalkSpeed, 26)
if cDist < 30 and not isRideMode then pcall(function() h.Jump = true end) end
end
end
if S.Cfg.AvoidPlayers and flatGoal.Magnitude > 220 and stepDir.Magnitude > 0.05 then
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= lp and pl.Character then
local pr = pl.Character:FindFirstChild("HumanoidRootPart")
if pr then
local off = Vector3.new(curPos.X - pr.Position.X, 0, curPos.Z - pr.Position.Z)
if off.Magnitude > 0.1 and off.Magnitude < 32 then
local combined = stepDir + off.Unit * 0.45
if combined.Magnitude > 0.05 and combined.Unit:Dot(rawStepDir) >= 0.35 then
stepDir = combined.Unit
end
end
end
end
end
end
if isRideMode and horseModel and horseModel.Parent then
tweenHorseSyncPos = nil
h.WalkSpeed = math.max(h.WalkSpeed, 26)
if not rideHooked and tick() - lastHookRetry >= 0.35 then
lastHookRetry = tick()
rideHooked = ensureRideHook()
if rideHooked and vimUsed and vimSvc then
vimUsed = false
pcall(function() vimSvc:SendKeyEvent(false, Enum.KeyCode.W, false, game) end)
end
end
local curGY = Travel.groundY(curPos, curPos.Y, curPos.Y, false)
Travel.stepHorseEnhancements(horseModel, curPos, curGY, false, stepDir)
if tick() - lastStreamAt >= 1.2 and flatGoal.Magnitude > 120 and stepDir.Magnitude > 0.05 then
lastStreamAt = tick()
local streamPt = curPos + stepDir * math.min(220, flatGoal.Magnitude)
task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(streamPt, 1.5) end) end)
end
obsRC.FilterDescendantsInstances = buildExclude()
if not crocDodgingNow and tick() < bypassUntil and bypassDir then
local antiCircleFail = (rawStepDir.Magnitude > 0.05 and bypassDir:Dot(rawStepDir) < -0.15 and flatGoal.Magnitude > bestGoalDist + 14)
if antiCircleFail or (rawStepDir.Magnitude > 0.05 and not rayBlocked(curPos, rawStepDir, 30) and not isSlopeBlocked(curPos, rawStepDir, 28) and (allowWater or not (probeOpenWaterY(curPos + rawStepDir * 14) and probeOpenWaterY(curPos + rawStepDir * 36)))) then
bypassDir = nil; bypassUntil = 0
elseif not rayBlocked(curPos, bypassDir, 16) and not isSlopeBlocked(curPos, bypassDir, 16) then
stepDir = bypassDir
else
bypassDir = nil; bypassUntil = 0
end
end
if stepDir.Magnitude > 0.05 then
local blkR = rayBlocked(curPos, stepDir, 30) or isSlopeBlocked(curPos, stepDir, 28)
if not blkR and not allowWater and not probeOpenWaterY(curPos) then
local wNear = probeOpenWaterY(curPos + stepDir * 14)
local wFar = wNear and probeOpenWaterY(curPos + stepDir * 38) or nil
if wNear and wFar then
local dryDir, drySgn = pickOpenFanDir(curPos, rawStepDir.Magnitude > 0.05 and rawStepDir or stepDir, 32, bypassSign, { 35, 65, 95, 125 })
if dryDir and not probeOpenWaterY(curPos + dryDir * 24) then
bypassSign = drySgn; stepDir = dryDir
bypassDir = dryDir; bypassUntil = tick() + 0.55
end
elseif wNear then
local dryDir, drySgn = pickOpenFanDir(curPos, rawStepDir.Magnitude > 0.05 and rawStepDir or stepDir, 24, bypassSign, { 28, 52 })
if dryDir and not probeOpenWaterY(curPos + dryDir * 16) then
bypassSign = drySgn; stepDir = dryDir
bypassDir = dryDir; bypassUntil = tick() + 0.45
end
end
end
if blkR then
local fDir, fSgn = pickOpenFanDir(curPos, rawStepDir.Magnitude > 0.05 and rawStepDir or stepDir, 28, bypassSign)
if fDir and (blkR.Distance > 5.5 or (not rayBlocked(curPos, fDir, 16) and not isSlopeBlocked(curPos, fDir, 16))) then
bypassSign = fSgn; stepDir = fDir
bypassDir = fDir; bypassUntil = tick() + 0.80
else
local tang, nf = slideAlongNormal(stepDir, blkR.Normal)
if tang and not rayBlocked(curPos, tang, 14) and not isSlopeBlocked(curPos, tang, 14) then
stepDir = (tang + nf * 0.35).Unit
bypassDir = stepDir; bypassUntil = tick() + 0.45
elseif fDir then
bypassSign = fSgn; stepDir = fDir
bypassDir = fDir; bypassUntil = tick() + 0.80
end
end
end
end
if stepDir.Magnitude > 0.05 and flatGoal.Magnitude > stopDist then
if tick() - horseStallRefT >= 0.60 then
local movedXZ = Vector3.new(curPos.X - horseStallRefPos.X, 0, curPos.Z - horseStallRefPos.Z).Magnitude
horseStallRefPos = curPos
horseStallRefT = tick()
if movedXZ < 2.0 then
horseStallCount = horseStallCount + 1
local escaped = false
pcall(function()
local nearObs = workspace:GetPartBoundsInRadius(curPos + Vector3.new(0, 2.5, 0), 8.5, obsRC)
local pushSum = Vector3.zero
local baseG = curPos.Y - rideH
for _, op in ipairs(nearObs) do
if op:IsA("BasePart") and op.CanCollide and not op:IsA("Terrain")
and not isWalkableName(op.Name) and not isTownClutter(op, baseG)
and op.Size.X < 45 and op.Size.Z < 45
and (op.Position.Y + op.Size.Y * 0.5) > (baseG + 1.4)
and (op.Position.Y - op.Size.Y * 0.5) < (curPos.Y + 5.5) then
local dXZ = Vector3.new(curPos.X - op.Position.X, 0, curPos.Z - op.Position.Z)
if dXZ.Magnitude > 0.05 then
pushSum = pushSum + dXZ.Unit
end
end
end
if pushSum.Magnitude > 0.1 then
local outN = pushSum.Unit
local tang = Vector3.new(-outN.Z * bypassSign, 0, outN.X * bypassSign)
local cand = (outN * 0.58 + tang * 0.81)
if cand.Magnitude > 0.05 then
stepDir = cand.Unit
bypassDir = stepDir
bypassUntil = tick() + 0.70
escaped = true
end
end
end)
if not escaped then
local toTarget = Vector3.new(curWp.X - curPos.X, 0, curWp.Z - curPos.Z)
local segBase = (toTarget.Magnitude > 0.1) and toTarget.Unit or stepDir
local fDir, fSgn = pickOpenFanDir(curPos, segBase, 24, bypassSign)
if fDir then
bypassSign = fSgn; stepDir = fDir
bypassDir = fDir; bypassUntil = tick() + 1.15
else
bypassSign = -bypassSign
local sideB = Vector3.new(-segBase.Z * bypassSign, 0, segBase.X * bypassSign)
stepDir = sideB
bypassDir = stepDir; bypassUntil = tick() + 0.65
end
end
if tick() - lastHorseJumpAt >= 0.42 then
lastHorseJumpAt = tick()
pcall(function() h.Jump = true end)
end
if (horseStallCount == 1 or horseStallCount == 2) and flatGoal.Magnitude > stopDist + 12 then
local segT = (Vector3.new(curWp.X - curPos.X, 0, curWp.Z - curPos.Z).Magnitude <= 120) and curWp or (curPos + flatGoal.Unit * 110)
local sGy = Travel.groundY(segT, curPos.Y, curPos.Y, false)
local detPath = PathfindingService:CreatePath({ AgentRadius = 3.2, AgentHeight = 6, AgentCanJump = true, WaypointSpacing = 8 })
local okDP = pcall(function() detPath:ComputeAsync(curPos, Vector3.new(segT.X, sGy, segT.Z)) end)
if okDP and detPath.Status == Enum.PathStatus.Success then
local dpts = detPath:GetWaypoints()
if #dpts >= 2 then
local newWps = {}
for wi = 2, #dpts do table.insert(newWps, dpts[wi].Position) end
for wi = wpIdx, #wps do table.insert(newWps, wps[wi]) end
wps = newWps; wpIdx = 1
bypassDir = nil; bypassUntil = 0
end
end
end
if (horseStallCount >= 3 or tick() - lastProgT >= 3.2) and flatGoal.Magnitude > stopDist + 10 then
horseStallCount = 0
bypassDir = nil; bypassUntil = 0
local curOverWater = probeOpenWaterY(curPos) ~= nil
if footRecoveries < 4 and not curOverWater then
footRecoveries = footRecoveries + 1
restoreRideCtrl()
Travel.dismountHorse()
horseModel = nil
isRideMode = false
local myPos = S.hrp() and S.hrp().Position or curPos
local toWp = Vector3.new(curWp.X - myPos.X, 0, curWp.Z - myPos.Z)
local segU = (toWp.Magnitude > 1) and toWp.Unit or flatGoal.Unit
local mBlk = isSlopeBlocked(myPos, segU, 22) or rayBlocked(myPos, segU, 20)
local skirtPt = mBlk and pickMountainSkirtPoint(myPos, segU, mBlk.Normal) or nil
local segTarget = skirtPt
if not segTarget then
segTarget = myPos + segU * math.min(toWp.Magnitude > 20 and toWp.Magnitude or flatGoal.Magnitude, 75)
local segGy = Travel.groundY(segTarget, myPos.Y, myPos.Y, false)
segTarget = Vector3.new(segTarget.X, segGy, segTarget.Z)
else
local newWps = { skirtPt }
for wi = wpIdx, #wps do table.insert(newWps, wps[wi]) end
wps = newWps; wpIdx = 1
end
S.VUI.setStatus("ม้าติดสิ่งกีดขวาง — เดินอ้อมก่อนขี่ต่อ...")
local path = PathfindingService:CreatePath({ AgentRadius = 2.0, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 6 })
local okP = pcall(function() path:ComputeAsync(myPos, segTarget) end)
if okP and path.Status == Enum.PathStatus.Success then
local pwps = path:GetWaypoints()
if #pwps > 1 then
Travel.walkTo(pwps[math.min(#pwps, 14)].Position, 4, checkStop, 12, true)
end
else
Travel.walkTo(segTarget, 6, checkStop, 10, true)
end
local curPosRec = (S.hrp() and S.hrp().Position) or curPos
if (not noHorse) and S.Cfg.HorseRide and not Travel.isInNoHorseZone(curPosRec) and not Travel.isInNoHorseZone(goalPos) and Vector3.new(goalPos.X - curPosRec.X, 0, goalPos.Z - curPosRec.Z).Magnitude > 40 then
horseModel = Travel.mountHorse(keepMounted)
isRideMode = (S.Cfg.TravelMode == "ride" and horseModel ~= nil)
rideHooked = isRideMode and ensureRideHook() or false
end
curPos = (horseModel and horseModel.Parent) and horseModel:GetPivot().Position or (S.hrp() and S.hrp().Position) or curPos
wpIdx = advanceWpsFrom(curPos, wps, isRideMode and 42 or 22)
horseStallRefPos = curPos; horseStallRefT = tick()
lastImproveT = tick(); lastProgT = tick(); lastProgPos = curPos
else
restoreRideCtrl()
isRideMode = false
lastImproveT = tick(); lastProgT = tick(); lastProgPos = curPos
end
end
else
horseStallCount = 0
end
elseif tick() - lastHorseJumpAt >= 0.45 then
local aheadHit = workspace:Raycast(curPos + Vector3.new(0, 1.6, 0), stepDir * 6.5, terrRC)
if (aheadHit and aheadHit.Normal and aheadHit.Normal.Y < 0.76) or (S.Cfg.HorseNoclip ~= true and rayBlocked(curPos, stepDir, 5.5) ~= nil) then
lastHorseJumpAt = tick()
pcall(function() h.Jump = true end)
end
end
end
if not isRideMode or not horseModel or not horseModel.Parent then
activeRideDir = nil
curPos = (S.hrp() and S.hrp().Position) or curPos
elseif stepDir.Magnitude > 0.05 then
local uStep = Vector3.new(stepDir.X, 0, stepDir.Z).Unit
local rsRide = Travel.getRideState()
local headV = (rsRide and typeof(rsRide.heading) == "Vector3" and rsRide.heading) or horseModel:GetPivot().LookVector
local flatH = Vector3.new(headV.X, 0, headV.Z)
local turnDot = (flatH.Magnitude > 0.05) and flatH.Unit:Dot(uStep) or 1
local roadSharpDot = 1
if wpIdx < #wps and wpDelta.Magnitude < 26 then
local nxtWp = wps[wpIdx + 1]
local segN = Vector3.new(nxtWp.X - curWp.X, 0, nxtWp.Z - curWp.Z)
if segN.Magnitude > 1 then
roadSharpDot = uStep:Dot(segN.Unit)
end
end
local thrScale = 1.0
if flatGoal.Magnitude < 42 then
thrScale = math.clamp(flatGoal.Magnitude / 42, 0.36, 0.96)
elseif turnDot < 0.15 then
thrScale = 0.55
elseif turnDot < 0.60 then
thrScale = math.clamp(0.58 + turnDot * 0.65, 0.62, 0.96)
elseif roadSharpDot < 0.45 and wpDelta.Magnitude < 26 then
thrScale = math.clamp(0.60 + math.max(roadSharpDot, -0.2) * 0.45, 0.60, 0.85)
end
if rideHooked then
activeRideDir = uStep * thrScale
else
activeRideDir = nil
pcall(function() h:Move(uStep, false) end)
end
else
activeRideDir = nil
if vimUsed and vimSvc then
vimUsed = false
pcall(function() vimSvc:SendKeyEvent(false, Enum.KeyCode.W, false, game) end)
end
pcall(function() h:Move(Vector3.zero, false) end)
end
if horseModel and horseModel.Parent then
curPos = horseModel:GetPivot().Position
end
elseif tick() >= pullbackCooldownUntil then
if horseModel and horseModel.Parent then
tweenHorseSyncPos = curPos
local curGY = Travel.groundY(curPos, curPos.Y, curPos.Y, false)
Travel.stepHorseEnhancements(horseModel, curPos, curGY, false, stepDir)
else
tweenHorseSyncPos = nil
end
local moveAmt = math.min(speed * math.min(dt, 0.05), math.max(wpDelta.Magnitude, 0.5))
local climbingTerr = tick() < cliffClimbUntil
obsRC.FilterDescendantsInstances = buildExclude()
if not (horseModel and S.Cfg.HorseNoclip == true) then
if tick() < bypassUntil and bypassDir then
if not rayBlocked(curPos, bypassDir, moveAmt + 3.2) then
stepDir = bypassDir
else
bypassDir = nil; bypassUntil = 0
end
end
if stepDir.Magnitude > 0.05 and moveAmt > 0.05 then
local blkHit = rayBlocked(curPos, stepDir, moveAmt + 3.8)
if blkHit then
if blkHit.Instance:IsA("Terrain") then
if workspace:Raycast(curPos + Vector3.new(0, 4, 0), Vector3.new(0, 260, 0), terrRC) == nil then
cliffClimbUntil = tick() + 3.0
climbingTerr = true
end
else
local tang, nf = slideAlongNormal(stepDir, blkHit.Normal)
if tang and not rayBlocked(curPos, tang, math.max(5.0, moveAmt + 3.0)) then
local pushOut = (blkHit.Distance < 2.8) and (nf * 0.45) or Vector3.zero
local slideVec = tang + pushOut
stepDir = slideVec.Magnitude > 0.05 and slideVec.Unit or tang
bypassDir = stepDir; bypassUntil = tick() + 0.95
else
local fDir, fSgn = pickOpenFanDir(curPos, stepDir, 16, bypassSign)
if fDir then
bypassSign = fSgn; stepDir = fDir
bypassDir = fDir; bypassUntil = tick() + 1.25
elseif tang then
stepDir = tang
moveAmt = moveAmt * 0.45
else
moveAmt = math.max(0, blkHit.Distance - 2.0)
end
end
end
end
end
end
local nextXZ = curPos + stepDir * moveAmt
local nearG = flatGoal.Magnitude < 35
local refY = nearG and goalPos.Y or curPos.Y
local gy, isW = Travel.groundY(nextXZ, goalPos.Y, refY, nearG)
if not nearG and nextXZ.X >= -1420 and nextXZ.X <= -780 and nextXZ.Z >= -360 and nextXZ.Z <= 90 and gy < 10.3 and gy > 5.0 then
gy = 10.3
end
if (forceHorseTween or huntWater) and isW then
gy = math.max(gy, 0.35)
end
if dismountAtGoal and isW and goalPos.Y >= 4 and flatGoal.Magnitude < 95 then
gy = math.max(gy, goalPos.Y - 1.2)
end
if isW and not allowWater then
allowWater = true
end
if forceHorseTween and tick() - lastStreamAt >= 1.5 and flatGoal.Magnitude > 140 then
lastStreamAt = tick()
local streamPt = curPos + stepDir * math.min(260, flatGoal.Magnitude)
task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(streamPt, 2) end) end)
end
local curGroundY = curPos.Y - rideH
local climbNeed = gy - curGroundY
local targetY = gy + rideH
local stepDt = math.min(dt, 0.05)
local maxClimb = math.clamp(speed * stepDt * 0.85, 0.25, 2.5)
local maxDrop = math.clamp(speed * stepDt * 1.15, 0.32, 3.2)
if not nearG and ((moveAmt > 0.2 and climbNeed / moveAmt > 1.35 and climbNeed > 4.2) or climbingTerr) and curPos.Y < gy + 16 then
if workspace:Raycast(curPos + Vector3.new(0, 4, 0), Vector3.new(0, 260, 0), terrRC) == nil then
local terrFace = stepDir.Magnitude > 0.05 and workspace:Raycast(curPos + Vector3.new(0, maxClimb + 1.4, 0), stepDir * (moveAmt + 2.6), terrRC) or nil
if terrFace and gy > curGroundY + 2.5 then
local climbStepY = math.clamp(speed * stepDt * 0.72, 0.22, 2.2)
local safeHoriz = math.max(moveAmt * 0.25, math.min(terrFace.Distance - 1.6, moveAmt * 0.45))
nextXZ = curPos + stepDir * safeHoriz
targetY = curPos.Y + climbStepY
elseif targetY > curPos.Y + maxClimb then
targetY = curPos.Y + maxClimb
end
elseif targetY > curPos.Y + maxClimb then
targetY = curPos.Y + maxClimb
end
elseif targetY > curPos.Y + maxClimb then
local climbRatio = math.clamp(maxClimb / math.max(targetY - curPos.Y, 0.01), 0.25, 1)
nextXZ = curPos + stepDir * (moveAmt * climbRatio)
gy = Travel.groundY(nextXZ, goalPos.Y, curPos.Y, nearG)
targetY = math.min(gy + rideH, curPos.Y + maxClimb)
end
if targetY < curPos.Y - maxDrop then
targetY = curPos.Y - maxDrop
end
local nextY = targetY
local nextPos = Vector3.new(nextXZ.X, nextY, nextXZ.Z)
if stepDir.Magnitude > 0.05 and (nextPos - curPos).Magnitude > 0.08 then
local flatStep = Vector3.new(stepDir.X, 0, stepDir.Z)
if flatStep.Magnitude > 0.05 then
smoothLook = smoothLook:Lerp(flatStep.Unit, math.min(1, math.max(dt, 0.016) * 10)).Unit
end
end
local look = nextPos + smoothLook
local cf = CFrame.lookAt(nextPos, Vector3.new(look.X, nextPos.Y, look.Z))
if horseModel and horseModel.Parent then
tweenHorseSyncPos = nextPos
pcall(function()
horseModel:PivotTo(cf)
local hr = horseModel:FindFirstChild("HumanoidRootPart")
if hr then hr.AssemblyLinearVelocity = Vector3.zero end
end)
curPos = nextPos
else
if not (S.Cfg.AutoFish or S.Cfg.FishBoat or S.Cfg.AutoCastNet) and (S.Cfg.Sprint or S.Cfg.AutoSprintAlways) and type(S.setCharSprint) == "function" then
pcall(S.setCharSprint, true)
end
pcall(function() h:MoveTo(Vector3.new(nextPos.X, r.Position.Y, nextPos.Z)) end)
if stepDir.Magnitude > 0.05 and rayBlocked(curPos, stepDir, 4.5) then
pcall(function() h.Jump = true end)
end
curPos = r.Position
end
end
if tick() - lastRep >= 0.4 then
lastRep = tick()
local modeTag = isRideMode and "ขี่ม้า · เหลือ " or (horseModel and "ทวีนม้า · เหลือ " or "เดิน/วิ่ง · เหลือ ")
S.VUI.setStatus(modeTag .. string.format("%.0f", flatGoal.Magnitude))
end
if (curPos - lastProgPos).Magnitude > 3.5 then
lastProgPos = curPos
lastProgT = tick()
elseif tick() - lastProgT > 2.4 then
local flatDir = Vector3.new(curWp.X - curPos.X, 0, curWp.Z - curPos.Z)
if flatDir.Magnitude > 1 and workspace:Raycast(curPos + Vector3.new(0, 4, 0), Vector3.new(0, 260, 0), terrRC) == nil then
local fU = flatDir.Unit
if workspace:Raycast(curPos + Vector3.new(0, 2.2, 0), fU * 14, terrRC) or Travel.groundY(curPos + fU * 12, curPos.Y, curPos.Y + 35, false) > curPos.Y + 3 then
cliffClimbUntil = tick() + 4.5
end
end
end
if (tick() - lastProgT > 5.8) or (tick() - lastImproveT > 6.5) then
stuckCount = stuckCount + 1
cliffClimbUntil = 0
if isRideMode and horseModel and horseModel.Parent and (stuckCount >= 3 or footRecoveries >= 3) then
restoreRideCtrl()
isRideMode = false
bypassDir = nil; bypassUntil = 0
lastImproveT = tick(); lastProgT = tick(); lastProgPos = curPos
elseif footRecoveries < 4 then
footRecoveries = footRecoveries + 1
if horseModel then
restoreRideCtrl()
Travel.dismountHorse()
horseModel = nil
isRideMode = false
end
local myPos = S.hrp() and S.hrp().Position or curPos
local mBlk = isSlopeBlocked(myPos, flatGoal, 24) or rayBlocked(myPos, flatGoal, 20)
local skirtPt = mBlk and pickMountainSkirtPoint(myPos, flatGoal, mBlk.Normal) or nil
local segTarget = skirtPt
if not segTarget then
segTarget = (flatGoal.Magnitude > 140) and (myPos + flatGoal.Unit * 120) or goalPos
local segGy = Travel.groundY(segTarget, myPos.Y, myPos.Y, false)
segTarget = Vector3.new(segTarget.X, segGy, segTarget.Z)
else
local newWps = { skirtPt }
for wi = wpIdx, #wps do table.insert(newWps, wps[wi]) end
wps = newWps; wpIdx = 1
end
local path = PathfindingService:CreatePath({ AgentRadius = 2.0, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 6 })
local okP = pcall(function() path:ComputeAsync(myPos, segTarget) end)
if okP and path.Status == Enum.PathStatus.Success then
local pwps = path:GetWaypoints()
if #pwps > 1 then
Travel.walkTo(pwps[math.min(#pwps, 12)].Position, 4, checkStop, 15, true)
end
elseif not S.State.travelCancel and (not checkStop or not checkStop()) then
if S.Cfg.HorseRide then
pcall(Travel.walkTo, myPos + Vector3.new(stepDir.Z, 0, -stepDir.X) * 18, 4, checkStop, 12, true)
end
end
if S.State.travelCancel or (checkStop and checkStop()) then break end
local curPosRec = (S.hrp() and S.hrp().Position) or curPos
if (not noHorse) and S.Cfg.HorseRide and not Travel.isInNoHorseZone(curPosRec) and not Travel.isInNoHorseZone(goalPos) and Vector3.new(goalPos.X - curPosRec.X, 0, goalPos.Z - curPosRec.Z).Magnitude > 40 then
horseModel = Travel.mountHorse(keepMounted)
isRideMode = (S.Cfg.TravelMode == "ride" and horseModel ~= nil)
end
curPos = (horseModel and horseModel.Parent) and horseModel:GetPivot().Position or (S.hrp() and S.hrp().Position) or curPos
lastImproveT = tick()
lastProgT = tick()
lastProgPos = curPos
else
break
end
end
end
restoreRideCtrl()
S.State.travelBusy = false
if mySeq ~= travelSeq then return false end
if not keepMounted and Travel.isMounted() then Travel.dismountHorse() end
local finalR = S.hrp()
if finalR and not keepMounted then
local fFlat = Vector3.new(finalR.Position.X - goalPos.X, 0, finalR.Position.Z - goalPos.Z).Magnitude
if fFlat > stopDist and fFlat <= 45 and not S.State.travelCancel then
Travel.walkTo(goalPos, stopDist, checkStop, 10)
finalR = S.hrp()
end
end
local ok = false
if finalR then
local fDist = (finalR.Position - goalPos).Magnitude
local fFlat = Vector3.new(finalR.Position.X - goalPos.X, 0, finalR.Position.Z - goalPos.Z).Magnitude
ok = (fDist <= (stopDist + 22)) or (fFlat <= (stopDist + 14))
end
if ok then S.VUI.setStatus("ถึงแล้ว: " .. (S.State.travelGoal or "")) end
return ok
end
function Travel.goTo(goalPos, stopDist, labelName, checkStop, opts)
local r = S.hrp()
if not r then return false end
stopDist = stopDist or 6
S.State.travelCancel = false
local dist = (r.Position - goalPos).Magnitude
if dist <= stopDist then return true end
local keepMounted = type(opts) == "table" and opts.keepMounted == true
local minHorse = tonumber(S.Cfg.HorseMinDist) or 120
local dismountAfter = (type(opts) == "table" and opts.dismountAtGoal == true)
if not keepMounted and ((dist < 22) or (dist < minHorse and not Travel.isMounted())) and math.abs(r.Position.Y - goalPos.Y) < 22 then
if dismountAfter and Travel.isMounted() then Travel.dismountHorse() end
return Travel.walkTo(goalPos, stopDist, checkStop)
end
return Travel.tweenTo(goalPos, stopDist, labelName, checkStop, opts)
end
end)()
;(function()
local Eco = {}
S.Eco = Eco
local ORE_KEEP_MAP = {
ore_leklai = "leklai",
ore_nagagem = "nagagem",
ore_sapphire = "sapphire",
ore_ruby = "ruby",
ore_chad = "chad",
ore_emerald = "emerald",
ore_diamond = "diamond",
ore_gold = "gold",
ore_iron = "iron",
ore_copper = "copper",
}
function Eco.isNoSell(id)
id = tostring(id or "")
local oreKey = ORE_KEEP_MAP[id]
if oreKey and S.MineKeepOres[oreKey] then return true end
for k, v in pairs(S.Cfg.NoSell or {}) do
if v == id or (k == id and v == true) then return true end
end
if id:find("^tool_") or id:find("^spell_") or id:find("^naga_") or id:find("^amulet_")
or id == "rice" or id == "water" or id == "sticky" or id == "fishtrap" or id == "rice_seed"
or id == "sugarcane" or id == "bone_sacred" or id == "ghost_spirit"
or id == "garuda_spirit" or id == "tiger_spirit" or id == "sacred_scripture" then
return true
end
if S.ItemDB and S.ItemDB.Items and S.ItemDB.Items[id] and S.ItemDB.Items[id].noSell == true then
return true
end
if S.Cfg.GraveSkipCheap and S.ItemDB and S.ItemDB.Items and S.ItemDB.Items[id] then
local pr = tonumber(S.ItemDB.Items[id].sellPrice or S.ItemDB.Items[id].price) or 0
if pr > 0 and pr < 100 and id:find("^grave_") then return true end
end
return false
end
function Eco.nearestItemBuyerPos()
local r = S.hrp()
local myPos = r and r.Position
local candidates = {
Vector3.new(-133, 17, 902),
Vector3.new(-4602.2, 190.6, 3500.6),
Vector3.new(415.5, 22.6, 11288),
}
local best, bestD = candidates[1], math.huge
for _, p in ipairs(candidates) do
local d = myPos and (p - myPos).Magnitude or 0
if d < bestD then bestD = d; best = p end
end
return best
end
function S.doSell(manual)
if Eco.selling then return 0 end
Eco.selling = true
local soldCount = 0
pcall(function()
local backPos = S.hrp() and S.hrp().Position
local bag = S.refreshInv(true)
local toSell = {}
for _, slot in pairs(bag) do
if type(slot) == "table" and slot.id and not tostring(slot.id):find("^fish_") then
local id = tostring(slot.id)
if not Eco.isNoSell(id) then
toSell[id] = (toSell[id] or 0) + (tonumber(slot.q or slot.qty or slot.count) or 1)
end
end
end
if next(toSell) == nil then
if manual then S.VUI.notify("ไม่มีของที่ขายได้ในย่าม", 2.5) end
return
end
local rPreSell = S.hrp()
if rPreSell and S.Travel.isInMiningCavePos and S.Travel.isInMiningCavePos(rPreSell.Position) then
if S.Travel.isMounted() then S.Travel.dismountHorse() end
S.VUI.setStatus("เดินออกจากถ้ำแร่ไปเรียกม้าขายของ...")
S.Travel.walkTo(Vector3.new(-900, 33, -800), 12, nil, 55)
end
local buyerPos = Eco.nearestItemBuyerPos()
S.VUI.setStatus("กำลังเดินทางไปขายของ...")
if not S.Travel.goTo(buyerPos, 10, "คนรับขายของ", nil, { dismountAtGoal = true }) then return end
if S.Travel.isMounted and S.Travel.isMounted() then pcall(S.Travel.dismountHorse) end
task.wait(0.25)
if not S.R.ItemTrade then S.R.ItemTrade = S.rem("ItemBuyer", "Trade") end
for id, q in pairs(toSell) do
if not S.alive then break end
if S.R.ItemTrade then
local ok, res = pcall(function() return S.R.ItemTrade:InvokeServer("Sell", id, q) end)
if ok and res ~= false then soldCount = soldCount + q end
task.wait(0.12)
end
end
S.refreshInv(true)
if S.Cfg.Mine then
local mineOutside = (S.Cfg.MineSite == "redcliff") and Vector3.new(-5010, 222, -3640) or Vector3.new(-900, 33, -800)
S.Travel.goTo(mineOutside, 14, (S.Cfg.MineSite == "redcliff") and "หน้าเหมืองผาแดง" or "หน้าถ้ำแร่", function() return not S.Cfg.Mine end, { dismountAtGoal = true })
elseif S.Cfg.RespawnBack and S.State.lastFarmPos then
local h = S.hum()
if h and not manual then
S.Travel.goTo(S.State.lastFarmPos, 14, "กลับจุดฟาร์ม", nil, { dismountAtGoal = (S.Travel.isInNoHorseZone and S.Travel.isInNoHorseZone(S.State.lastFarmPos)) })
end
elseif S.Cfg.FishSellReturn and backPos and not S.Cfg.ResetWhenFull then
S.Travel.goTo(backPos, 14, "กลับจุดเดิม", nil, { dismountAtGoal = (S.Travel.isInNoHorseZone and S.Travel.isInNoHorseZone(backPos)) })
end
end)
Eco.selling = false
if soldCount > 0 then
S.VUI.notify("ขายของแล้ว " .. tostring(soldCount) .. " ชิ้น", 3)
end
return soldCount
end
function S.buyTool(targetLv, allowWalk)
local target = tonumber(targetLv) or tonumber(S.Cfg.PickTarget) or 0
if target == 0 then return false end
local curLv = S.bestPickLevel()
local money = S.getMoney()
local keepMoney = (tonumber(S.Cfg.MoneyKeepK) or 0) * 1000
local wantLv = (target == -1) and 10 or math.min(target, 10)
if curLv >= wantLv then return true end
local nextLv = curLv + 1
local info = S.pickLv[nextLv]
if not info or money - keepMoney < info.price then return false end
if allowWalk then
local grocPos = Vector3.new(287, 18, -246)
local r = S.hrp()
if r and (r.Position - grocPos).Magnitude > 18 then
S.VUI.setStatus("เดินไปซื้อ " .. info.nameTh .. "...")
S.Travel.goTo(grocPos, 10, "ร้านขายของชำ", nil, { dismountAtGoal = true })
end
if S.Travel.isMounted and S.Travel.isMounted() then pcall(S.Travel.dismountHorse) end
end
if not S.R.GroceryPick then S.R.GroceryPick = S.rem("GrocerySalesman", "BuyPickaxe") end
if S.R.GroceryPick then
local ok, res = pcall(function() return S.R.GroceryPick:InvokeServer(nextLv) end)
if ok and res ~= false then
S.VUI.notify("ซื้อ " .. info.nameTh .. " (Lv." .. nextLv .. ") สำเร็จ!", 3.5)
S.refreshInv(true)
return true
end
end
return false
end
function Eco.tryForgePickaxe(manual)
local forgeModel = workspace:FindFirstChild("RedCliffForge")
local okF, fPiv = pcall(function() return forgeModel and forgeModel:GetPivot().Position end)
local forgePos = (okF and typeof(fPiv) == "Vector3") and fPiv or Vector3.new(-5432, 221, -3588)
local r = S.hrp()
if not r then return false end
if (r.Position - forgePos).Magnitude > 12 then
if not manual then return false end
S.VUI.setStatus("เดินทางไปโรงตีเหล็กผาแดง...")
if not S.Travel.goTo(forgePos, 10, "โรงตีเหล็กผาแดง", nil, { dismountAtGoal = true }) then return false end
end
if S.Travel.isMounted and S.Travel.isMounted() then pcall(S.Travel.dismountHorse) end
if not S.R.ForgeUpgrade then S.R.ForgeUpgrade = S.rem("PickaxeForge", "Upgrade") end
if not S.R.ForgeUpgrade then return false end
local curForge = tonumber(lp:GetAttribute("ForgeLevel") or lp:GetAttribute("PickaxeForgeLevel")) or 0
if curForge >= 5 then
if manual then S.VUI.notify("ตีบวกอีเต้อเต็ม Lv.5 แล้ว!", 3) end
return false
end
local ok, res, msg = pcall(function() return S.R.ForgeUpgrade:InvokeServer(curForge + 1) end)
if ok and res == true then
S.VUI.notify("ตีบวกอีเต้อเป็น Lv." .. tostring(curForge + 1) .. " สำเร็จ!", 3.5)
return true
elseif manual then
S.VUI.notify("ตีบวกยังไม่พร้อม: " .. tostring(msg or res or "แร่/เงินไม่พอ"), 3)
end
return false
end
function Eco.buyFood(manual)
local wantRice = tonumber(S.Cfg.BuyRiceQty) or tonumber(S.Cfg.FoodBuyQty) or 15
local wantWater = tonumber(S.Cfg.BuyWaterQty) or tonumber(S.Cfg.FoodBuyQty) or 15
local needR = math.max(0, wantRice - S.bagCount("rice"))
local needW = math.max(0, wantWater - S.bagCount("water"))
if needR == 0 and needW == 0 then
if manual then S.VUI.notify("ข้าว/น้ำมีครบตามจำนวนแล้ว", 2.5) end
return
end
local grocPos = Vector3.new(287, 18, -246)
local r = S.hrp()
if r and (r.Position - grocPos).Magnitude > 4000 then
local branch = Vector3.new(-4465.9, 201.2, 3506.1)
if (r.Position - branch).Magnitude < (r.Position - grocPos).Magnitude then grocPos = branch end
end
if S.Travel and type(S.Travel.stop) == "function" then pcall(S.Travel.stop, true) end
if not S.Travel.goTo(grocPos, 10, "ร้านขายของชำ (ซื้อข้าว/น้ำ)", nil, { dismountAtGoal = true }) then return end
if S.Travel.isMounted and S.Travel.isMounted() then pcall(S.Travel.dismountHorse) end
if not S.R.GroceryBuy then S.R.GroceryBuy = S.rem("GrocerySalesman", "Buy") end
if S.R.GroceryBuy then
if needR > 0 then pcall(function() S.R.GroceryBuy:InvokeServer("rice", needR) end); task.wait(0.15) end
if needW > 0 then pcall(function() S.R.GroceryBuy:InvokeServer("water", needW) end); task.wait(0.15) end
end
S.refreshInv(true)
if manual then S.VUI.notify("ซื้อข้าว/น้ำเรียบร้อย", 3) end
end
function Eco.buyBagNext()
if not S.R.BuyBag then S.R.BuyBag = S.rem("GrocerySalesman", "BuyBag") end
if not S.R.BuyBag then S.VUI.notify("ไม่พบระบบซื้อย่าม", 2.5); return false end
local grocPos = Vector3.new(287, 18, -246)
local r = S.hrp()
if r and (r.Position - grocPos).Magnitude > 18 then
S.VUI.setStatus("เดินทางไปร้านชำเพื่ออัปเกรดย่าม...")
if not S.Travel.goTo(grocPos, 10, "ร้านขายของชำ", nil, { dismountAtGoal = true }) then return false end
end
if S.Travel.isMounted and S.Travel.isMounted() then pcall(S.Travel.dismountHorse) end
local _, cap = S.bagUsed()
local bagCfg = S.BagCfg
local nextLv = 1
if bagCfg and type(bagCfg.Levels) == "table" then
local base = tonumber(bagCfg.BaseSlots) or 25
for _, lv in ipairs(bagCfg.Levels) do
if cap >= base + (tonumber(lv.slots) or 0) then
nextLv = math.max(nextLv, (tonumber(lv.level) or 0) + 1)
end
end
if nextLv > (tonumber(bagCfg.MaxLevel) or 5) then
S.VUI.notify("ย่ามของคุณอัปเกรดเต็มขั้นสูงสุดแล้ว!", 3)
return false
end
else
nextLv = math.clamp((tonumber(lp:GetAttribute("BagLevel")) or 0) + 1, 1, 5)
end
local ok, res, msg = pcall(function() return S.R.BuyBag:InvokeServer(nextLv) end)
if ok and res == true then
S.refreshInv(true)
S.VUI.notify("อัปเกรดย่าม Lv." .. tostring(nextLv) .. " สำเร็จ!", 3.5)
return true
end
S.VUI.notify("อัปเกรดย่ามไม่สำเร็จ: " .. tostring(msg or res or "เงินไม่พอ/ซื้อแล้ว"), 3)
return false
end
function Eco.buyWeapon(tradeAction)
if not S.R.WeaponTrade then S.R.WeaponTrade = S.rem("WeaponShop", "Trade") end
if not S.R.WeaponTrade then S.VUI.notify("ไม่พบร้านอาวุธ", 2.5); return false end
local shopPos = Vector3.new(-24, 20, 927)
local r = S.hrp()
if r then
local cands = { shopPos, Vector3.new(-4510.8, 214.9, 3498.2), Vector3.new(3123.6, 90.7, 5553.6), Vector3.new(421.6, 18.9, 11345) }
for _, p in ipairs(cands) do
if (r.Position - p).Magnitude < (r.Position - shopPos).Magnitude then shopPos = p end
end
if (r.Position - shopPos).Magnitude > 18 then
S.VUI.setStatus("เดินทางไปร้านอาวุธ...")
if not S.Travel.goTo(shopPos, 10, "ร้านขายอาวุธ") then return false end
end
end
local ok, res, msg = pcall(function() return S.R.WeaponTrade:InvokeServer(tostring(tradeAction or "BuyAmmo")) end)
if ok and res == true then
S.refreshInv(true)
S.VUI.notify("ซื้อสำเร็จ: " .. tostring(msg or tradeAction), 3)
return true
end
S.VUI.notify("ซื้อไม่สำเร็จ: " .. tostring(msg or res or "เงินไม่พอ/มีแล้ว"), 3)
return false
end
function Eco.buyRod(toolName)
if not S.R.RodShop then S.R.RodShop = S.rem("FishingRodSystem", "Remotes", "Shop") end
if not S.R.RodShop then S.VUI.notify("ไม่พบร้านเบ็ดตกปลา", 2.5); return false end
local name = tostring(toolName or S.Cfg.BuyRodTool or "FishingRod_Forest")
local shopPos = Vector3.new(-221, 6, 195)
local r = S.hrp()
if r then
local branch = Vector3.new(410.3, 25.4, 11222)
if (r.Position - branch).Magnitude < (r.Position - shopPos).Magnitude then shopPos = branch end
if (r.Position - shopPos).Magnitude > 18 then
S.VUI.setStatus("เดินทางไปร้านเบ็ดตกปลา...")
if not S.Travel.goTo(shopPos, 10, "ร้านเบ็ดตกปลา", nil, { dismountAtGoal = true }) then return false end
end
if S.Travel.isMounted and S.Travel.isMounted() then pcall(S.Travel.dismountHorse) end
end
local ok, res, msg = pcall(function() return S.R.RodShop:InvokeServer("BuyRod", name) end)
if ok and res == true then
S.refreshInv(true)
S.VUI.notify("ซื้อเบ็ด " .. name .. " สำเร็จ!", 3.5)
return true
end
S.VUI.notify("ซื้อเบ็ดไม่สำเร็จ: " .. tostring(msg or res or "เงินไม่พอ/มีแล้ว"), 3)
return false
end
function Eco.buyNet(netId)
if not S.R.FishShopTrade then S.R.FishShopTrade = S.rem("FishShop", "Trade") end
if not S.R.FishShopTrade then S.VUI.notify("ไม่พบร้านขายแหจับปลา", 2.5); return false end
local id = tostring(netId or S.Cfg.BuyNetId or "CastNet_L3")
local shopPos = Vector3.new(-220, 6, 195)
local r = S.hrp()
if r then
local branch = Vector3.new(410.3, 25.4, 11222)
if (r.Position - branch).Magnitude < (r.Position - shopPos).Magnitude then shopPos = branch end
if (r.Position - shopPos).Magnitude > 18 then
S.VUI.setStatus("เดินทางไปร้านประมง (ซื้อแห)...")
if not S.Travel.goTo(shopPos, 10, "ร้านประมง") then return false end
end
end
local ok, res, msg = pcall(function() return S.R.FishShopTrade:InvokeServer("BuyNet", id) end)
if ok and res == true then
S.refreshInv(true)
S.VUI.notify("ซื้อแห " .. id .. " สำเร็จ!", 3.5)
return true
end
S.VUI.notify("ซื้อแหไม่สำเร็จ: " .. tostring(msg or res or "เงินไม่พอ/มีแล้ว"), 3)
return false
end
function Eco.getSacredSummary()
if lp:GetAttribute("HasSacredScripture") == true then
return "มีคัมภีร์ศักดิ์สิทธิ์แล้ว ✅"
end
local nagaS = S.bagCount("naga_spirit")
local garudaS = S.bagCount("garuda_spirit")
local tigerS = S.bagCount("tiger_spirit")
local frags = 0
for i = 1, 5 do
if (tonumber(lp:GetAttribute("NagaFrag_" .. i)) or 0) > 0 then frags = frags + 1 end
end
return string.format("วิญญาณ นาค %d/1 · ครุฑ %d/1 · สมิง %d/1 | ชิ้นส่วนนาค %d/5", nagaS, garudaS, tigerS, frags)
end
function Eco.craftSacredScripture()
if not S.R.SacredReq then S.R.SacredReq = S.rem("SacredScripture", "Remotes", "Request") end
if lp:GetAttribute("HasSacredScripture") == true then
S.VUI.notify("คุณมีคัมภีร์ศักดิ์สิทธิ์แล้ว!", 3)
return true
end
local anvilPos = Vector3.new(5056.0, -5.0, 7508.0)
local amc = workspace:FindFirstChild("AbandonedMeteorCity")
local face = amc and amc:FindFirstChild("AncientForge") and amc.AncientForge:FindFirstChild("Anvil_1") and amc.AncientForge.Anvil_1:FindFirstChild("AnvilFace")
if face and face:IsA("BasePart") then anvilPos = face.Position end
S.VUI.setStatus("เดินทางไปทั่งโบราณ (เมืองร้างปล่องฟ้า)...")
if not S.Travel.goTo(anvilPos, 8, "ทั่งโบราณ (คัมภีร์ศักดิ์สิทธิ์)", nil, { dismountAtGoal = true }) then
return false
end
task.wait(0.35)
local pr = face and face:FindFirstChildWhichIsA("ProximityPrompt", true)
if not pr then
amc = workspace:FindFirstChild("AbandonedMeteorCity")
face = amc and amc:FindFirstChild("AncientForge") and amc.AncientForge:FindFirstChild("Anvil_1") and amc.AncientForge.Anvil_1:FindFirstChild("AnvilFace")
pr = face and face:FindFirstChildWhichIsA("ProximityPrompt", true)
end
if pr and pr.Enabled then pcall(Exec.triggerPrompt, pr); task.wait(0.25) end
if S.R.SacredReq then
pcall(function() S.R.SacredReq:FireServer("craft", "sacred_scripture") end)
task.wait(0.6)
S.refreshInv(true)
if lp:GetAttribute("HasSacredScripture") == true then
S.VUI.notify("ตีคัมภีร์ศักดิ์สิทธิ์สำเร็จ!", 4)
return true
end
S.VUI.notify("ส่งคำสั่งตีคัมภีร์แล้ว (ต้องมีวิญญาณครบ 3 + ตราปราบบอสครบ 3)", 4)
end
return false
end
function S.ensureTool(toolName, itemCost)
if S.hasTool(toolName) then return true end
if not S.Cfg.AutoBuyGear then return false end
local keep = (tonumber(S.Cfg.MoneyKeepK) or 0) * 1000
if S.getMoney() - keep < (itemCost or 500) then return false end
if toolName == "Shovel" or toolName == "Axe" then
if S.Travel.goTo(Vector3.new(287, 18, -246), 10, "ซื้อ " .. toolName) then
if S.R.GroceryBuy then
pcall(function() S.R.GroceryBuy:InvokeServer("tool_" .. toolName, 1) end)
task.wait(0.25)
S.refreshInv(true)
end
end
elseif toolName == "FishTrap" then
if S.Travel.goTo(Vector3.new(-220, 6, 195), 10, "ซื้อไซดักปลา") then
if S.R.FishShopTrade then
local qty = math.clamp(tonumber(S.Cfg.BuyTrapQty) or 5, 1, 5)
pcall(function() S.R.FishShopTrade:InvokeServer("BuyTrap", qty) end)
task.wait(0.25)
S.refreshInv(true)
end
end
end
return S.hasTool(toolName)
end
function Eco.claimAllRewards(manual)
if not S.R.Rewards then S.R.Rewards = S.rem("PlayerRewards", "Remotes", "Request") end
if not S.R.Rewards then return end
local ok, res = pcall(function() return S.R.Rewards:InvokeServer("get") end)
if not ok or type(res) ~= "table" or type(res.state) ~= "table" then return end
local st = res.state
local got = 0
if type(st.daily) == "table" and st.daily.canClaim then
local o1, r1 = pcall(function() return S.R.Rewards:InvokeServer("claimDaily") end)
if o1 and type(r1) == "table" and r1.ok then got = got + 1 end
end
if type(st.tasks) == "table" and type(st.tasks.list) == "table" then
for _, tk in ipairs(st.tasks.list) do
if tk.state == "ready" then
local o2, r2 = pcall(function() return S.R.Rewards:InvokeServer("claimTask", tk.id) end)
if o2 and type(r2) == "table" and r2.ok then got = got + 1 end
task.wait(0.15)
end
end
end
if manual then
S.VUI.notify(got > 0 and ("รับรางวัลแล้ว " .. got .. " รายการ") or "ยังไม่มีรางวัลที่รับได้ตอนนี้", 3)
end
end
local MERCH_PATH = "REZERO_HUB/merchant_invest.json"
Eco.merchantState = { investedAt = 0, rounds = 0, statusLbl = nil }
do
local raw = Exec.readFileSafe(MERCH_PATH)
if raw then
local ok, dec = pcall(function() return HttpService:JSONDecode(raw) end)
if ok and type(dec) == "table" then
Eco.merchantState.investedAt = tonumber(dec.investedAt) or 0
Eco.merchantState.rounds = tonumber(dec.rounds) or 0
end
end
end
local function saveMerchant()
Exec.writeFileSafe(MERCH_PATH, HttpService:JSONEncode({
investedAt = Eco.merchantState.investedAt,
rounds = Eco.merchantState.rounds,
}))
end
function Eco.doMerchantVisit()
local mPos = Vector3.new(-236, 17, -193)
local prevMode = S.mode
if prevMode then S.setMode(prevMode, false) end
S.VUI.setStatus("กำลังเดินทางไปหาพ่อค้าเร่ (ตลาดม้า)...")
if not S.Travel.goTo(mPos, 10, "พ่อค้าเร่ ตลาดม้า") then
if prevMode then S.setMode(prevMode, true) end
return false
end
task.wait(0.5)
local prompt = nil
local tqp = workspace:FindFirstChild("TitleQuestPoints")
local pub = tqp and tqp:FindFirstChild("Public")
local merch = pub and pub:FindFirstChild("Merchant")
if merch then prompt = merch:FindFirstChildWhichIsA("ProximityPrompt", true) end
if not prompt then
for _, d in ipairs(workspace:GetDescendants()) do
if d:IsA("ProximityPrompt") and d.Enabled and d.Parent and d.Parent:IsA("BasePart") then
if (d.Parent.Position - mPos).Magnitude < 160 then
local info = (d.Parent.Name .. " " .. d.ObjectText .. " " .. d.ActionText):lower()
if info:find("พ่อค้า") or info:find("merchant") or info:find("ลงทุน") then
prompt = d
break
end
end
end
end
end
if prompt then
Exec.triggerPrompt(prompt)
Eco.merchantState.investedAt = os.time()
Eco.merchantState.rounds = Eco.merchantState.rounds + 1
saveMerchant()
S.VUI.notify("คุย/ลงทุนพ่อค้าเร่เรียบร้อย!", 3.5)
else
S.VUI.notify("ยังไม่พบตัวพ่อค้าเร่ในจุด (อาจยังไม่เกิดหรือกำลังคูลดาวน์)", 3)
end
task.wait(0.4)
if prevMode then S.setMode(prevMode, true) end
return prompt ~= nil
end
task.delay(3, function()
if not S.alive or not S.R.Rewards then return end
local codes = {
"RELEASE", "SORRY", "1KPLAYER", "10KVISITS", "BETAGAME", "100KVISITS",
"SHUTDOWN", "100KMONEY", "UPDATE1", "IMSORRYAIYA", "SORRYSLOW",
"1000JOINS", "SORRYX2", "99REROLL", "DEMONHORSE", "ILOVEAIYA", "SORRYAIYA2",
}
S.Cfg.RedeemedCodes = type(S.Cfg.RedeemedCodes) == "table" and S.Cfg.RedeemedCodes or {}
for _, code in ipairs(codes) do
if not S.alive then break end
if not S.Cfg.RedeemedCodes[code] then
local ok = pcall(function() return S.R.Rewards:InvokeServer("redeem", code) end)
if ok then S.Cfg.RedeemedCodes[code] = true end
task.wait(0.15)
end
end
S.save()
end)
S.spawnLoop(function()
task.wait(2)
if S.Cfg.AutoDaily then pcall(Eco.claimAllRewards, false) end
task.wait(28)
end)
local FOOD_EAT_IDS = {
"dish_khao_tom_pla", "dish_kaprao_moo", "dish_tomyum_croc", "dish_kaeng_lueang_buek",
"dish_pad_ped_tiger", "dish_pla_phao_khamin", "dish_kaeng_pa_moo", "dish_lai_pad_ped",
"dish_khua_kling_croc", "dish_het_pad_prik", "dish_chuchee_pla_suea", "dish_kaeng_lueang_pla",
"tomyum", "sticky", "rice",
}
local DRINK_IDS = { "coconut", "water", "tomyum", "dish_tomyum_croc", "dish_khao_tom_pla" }
local function useFirstAvailable(idList)
if next(S.Inv.bag) == nil or tick() - (S.Inv.at or 0) > 8 then S.refreshInv(true) end
for _, id in ipairs(idList) do
local idx = S.bagFind(id)
if idx and S.useBagItem(id) then return true, id end
end
return false, nil
end
local function hasAnyBagId(idList)
for _, id in ipairs(idList) do
if S.bagCount(id) > 0 then return true end
end
return false
end
local function standFromMeditation()
local c = S.char()
if c and c:GetAttribute("TempleMeditating") == true then
for _, rem in ipairs({ S.R.MysterySit, S.R.TempleSit }) do
if rem then pcall(function() rem:FireServer("Stand") end) end
end
task.wait(0.25)
end
end
local lastFoodBuyAttempt = 0
local function tryConsumeNeed(idList, attrA, attrB)
local before = tonumber(lp:GetAttribute(attrA) or lp:GetAttribute(attrB)) or 100
local c = S.char()
if not c then return false end
local cs = c:GetAttribute("CombatState")
if cs ~= nil and cs ~= "Idle" then return false end
if not hasAnyBagId(idList) then return false end
standFromMeditation()
local okU, usedId = useFirstAvailable(idList)
if not okU then return false end
task.wait(0.55)
local after = tonumber(lp:GetAttribute(attrA) or lp:GetAttribute(attrB)) or before
if after <= before then
S.unequipTool()
task.wait(0.12)
if S.useBagItem(usedId) then
task.wait(0.55)
end
end
return true
end
S.spawnLoop(function()
task.wait(0.8)
local staleEatSec = S.State.buyingFood and 70 or 10
if S.State.eating and tick() - (S.State.eatingAt or 0) > staleEatSec then
S.State.eating = false
S.State.buyingFood = false
end
if not S.Cfg.AutoEat then
S.State.eating = false
S.State.buyingFood = false
return
end
if S.State.eating then return end
local hunger = tonumber(lp:GetAttribute("Hunger") or lp:GetAttribute("Food")) or 100
local thirst = tonumber(lp:GetAttribute("Thirst") or lp:GetAttribute("Water")) or 100
local needEat = hunger <= (tonumber(S.Cfg.EatBelow) or 70)
local needDrink = thirst <= (tonumber(S.Cfg.DrinkBelow) or 60)
if not (needEat or needDrink) then return end
local hasFoodBag = needEat and hasAnyBagId(FOOD_EAT_IDS)
local hasDrinkBag = needDrink and hasAnyBagId(DRINK_IDS)
local canBuyNow = S.Cfg.AutoBuyFood and tick() - lastFoodBuyAttempt > 35 and not S.bagFull() and S.getMoney() >= 500 and ((needEat and not hasFoodBag) or (needDrink and not hasDrinkBag))
if not (hasFoodBag or hasDrinkBag or canBuyNow) then return end
S.State.eating = true
S.State.eatingAt = tick()
pcall(function()
if next(S.Inv.bag) == nil then S.refreshInv(true) end
if needEat and hasAnyBagId(FOOD_EAT_IDS) then
if tryConsumeNeed(FOOD_EAT_IDS, "Hunger", "Food") then
task.wait(0.6)
end
end
if needDrink and S.Cfg.AutoEat and hasAnyBagId(DRINK_IDS) then
if tryConsumeNeed(DRINK_IDS, "Thirst", "Water") then
task.wait(0.6)
end
end
if S.Cfg.AutoBuyFood and tick() - lastFoodBuyAttempt > 35 and not S.bagFull() and S.getMoney() >= 500 then
local noFood = needEat and not hasAnyBagId(FOOD_EAT_IDS)
local noDrink = needDrink and not hasAnyBagId(DRINK_IDS)
if noFood or noDrink then
lastFoodBuyAttempt = tick()
local waitBusy = tick()
while S.alive and S.Cfg.AutoEat and (Eco.selling or (S.Fish and S.Fish.sell and S.Fish.sell.busy)) and tick() - waitBusy < 12 do
task.wait(0.25)
end
if S.Fish and S.Fish.auto and type(S.Fish.auto.release) == "function" then
pcall(S.Fish.auto.release)
end
S.State.buyingFood = true
S.State.eatingAt = tick()
Eco.buyFood(false)
S.State.buyingFood = false
if S.mode or S.Cfg.AutoMeditate then S.State.travelCancel = false end
if needEat and hasAnyBagId(FOOD_EAT_IDS) then tryConsumeNeed(FOOD_EAT_IDS, "Hunger", "Food"); task.wait(0.4) end
if needDrink and hasAnyBagId(DRINK_IDS) then tryConsumeNeed(DRINK_IDS, "Thirst", "Water"); task.wait(0.4) end
end
end
end)
S.State.buyingFood = false
S.State.eating = false
if S.mode or S.Cfg.AutoMeditate then S.State.travelCancel = false end
end)
local lastTimedSell = 0
S.spawnLoop(function()
task.wait(2)
if S.Cfg.AutoSell and not S.Cfg.FishBoat and not Eco.selling then
local iv = math.clamp(tonumber(S.Cfg.SellEvery) or 90, 20, 900)
if tick() - lastTimedSell >= iv then
lastTimedSell = tick()
S.doSell(false)
end
end
end)
S.spawnLoop(function()
task.wait(3)
local st = Eco.merchantState
if S.Cfg.MerchantAuto then
local rem = st.investedAt > 0 and (3600 - (os.time() - st.investedAt)) or 0
if st.investedAt > 0 and rem <= 0 then
Eco.doMerchantVisit()
elseif st.investedAt == 0 and S.getMoney() >= (tonumber(S.Cfg.MerchantThreshold) or 1000000) then
Eco.doMerchantVisit()
end
end
end)
end)()
;(function()
local Gacha = {}
S.Gacha = Gacha
local TIER_ORDER = {
Common = 1,
Uncommon = 2,
Rare = 3,
Epic = 4,
Legendary = 5,
Mythical = 6,
}
local NAGA_PRICES = { [1] = 50000, [3] = 150000, [10] = 500000 }
Gacha.amuletState = { rolls = 0, lastName = "-", lastTier = "-", pityLeft = 100 }
Gacha.nagaState = { rolls = 0, batchDone = 0, lastReward = "-", pity = 0, owned = {} }
local function getAmuletNpcPos()
local ash = workspace:FindFirstChild("AmuletShop")
if ash then
local npc = ash:FindFirstChild("เซียนพระ", true)
if npc then
local ok, cf = pcall(function() return npc:GetPivot() end)
if ok and cf then return cf.Position end
end
end
return Vector3.new(-1408, 1.5, -845.4)
end
local function getAmuletStandPos(npcPos)
if (npcPos - Vector3.new(-1408, 1.5, -845.4)).Magnitude < 25 then
return Vector3.new(-1412, 2, -838)
end
return npcPos
end
local function getNagaShrinePos()
local shr = workspace:FindFirstChild("SUWANA_Mystic_Summoning_Shrine")
if shr then
local tbl = shr:FindFirstChild("Table", true)
if tbl and tbl:IsA("BasePart") then return tbl.Position end
local ok, cf = pcall(function() return shr:GetPivot() end)
if ok and cf then return cf.Position + Vector3.new(0, 4, 4) end
end
return Vector3.new(0, 788, -7476)
end
function Gacha.rollAmuletOnce(manual)
if not S.R.AmuletReq then S.R.AmuletReq = S.rem("AmuletSystem", "Remotes", "Request") end
if not S.R.AmuletReq then
if manual then S.VUI.notify("ไม่พบระบบสุ่มพระเครื่องในเกม", 3) end
return false, "no_remote"
end
local r = S.hrp()
if not r then return false, "no_char" end
local npcPos = getAmuletNpcPos()
local standPos = getAmuletStandPos(npcPos)
if (r.Position - npcPos).Magnitude > 14 then
if S.Travel.isMounted and S.Travel.isMounted() and S.Travel.isInAmuletCave and S.Travel.isInAmuletCave(r.Position) then
S.Travel.dismountHorse()
end
S.VUI.setStatus("สุ่มพระเครื่อง: เดินทางไปร้านเซียนพระ...")
local okGo = S.Travel.goTo(standPos, 4.5, "ร้านพระเครื่อง (เซียนพระ)", function()
return (not manual) and (not S.Cfg.AmuletAuto)
end, { dismountAtGoal = true })
if not okGo then
if manual then S.VUI.notify("เดินทางไปร้านเซียนพระไม่สำเร็จ กรุณาลองอีกครั้ง", 3) end
return false, "travel_failed"
end
r = S.hrp()
if r and (r.Position - npcPos).Magnitude > 17.5 then
S.Travel.walkTo(standPos, 3.0, function() return (not manual) and (not S.Cfg.AmuletAuto) end, 12)
r = S.hrp()
end
if not r or (r.Position - npcPos).Magnitude > 17.5 then
if manual then S.VUI.notify("ยังเข้าไม่ถึงตัวเซียนพระ (ถ้ำลับน้ำตก)", 3) end
return false, "too_far"
end
end
local slot = math.clamp(tonumber(S.Cfg.AmuletSlot) or 1, 1, 3)
local okSt, stOk, stData = pcall(function() return S.R.AmuletReq:InvokeServer("GetState") end)
if okSt and stOk == true and type(stData) == "table" then
Gacha.amuletState.pityLeft = tonumber(stData.pityLeft) or Gacha.amuletState.pityLeft
local price = tonumber(stData.price) or (S.AmuletConfig and tonumber(S.AmuletConfig.RollPrice)) or 7000
local money = tonumber(stData.money) or S.getMoney()
if type(stData.unlocked) == "table" and stData.unlocked[slot] == false then
S.Cfg.AmuletAuto = false
S.VUI.notify("สุ่มพระเครื่อง: ช่อง " .. tostring(slot) .. " ยังไม่ปลดล็อก!", 4)
S.VUI.refreshAll()
return false, "slot_locked"
end
if money < price then
S.Cfg.AmuletAuto = false
S.VUI.notify("สุ่มพระเครื่อง: เงินไม่พอ (ต้องใช้ " .. tostring(price) .. ")", 4)
S.VUI.refreshAll()
return false, "no_money"
end
end
S.VUI.setStatus("สุ่มพระเครื่อง: กำลังเสี่ยงพระช่อง " .. tostring(slot) .. "...")
local okR, rollOk, res = pcall(function() return S.R.AmuletReq:InvokeServer("Roll", slot) end)
if not okR or rollOk ~= true or type(res) ~= "table" then
local msg = tostring(res or "ล้มเหลว")
if manual then S.VUI.notify("สุ่มพระไม่สำเร็จ: " .. msg, 3) end
return false, msg
end
local amId = tostring(res.id or "")
local amInfo = (S.AmuletData and S.AmuletData.ById and S.AmuletData.ById[amId]) or nil
local amName = (amInfo and (amInfo.name or amInfo.th)) or amId
local amTier = (amInfo and amInfo.tier) or "Common"
Gacha.amuletState.rolls = Gacha.amuletState.rolls + 1
Gacha.amuletState.lastName = amName
Gacha.amuletState.lastTier = amTier
if type(res.state) == "table" and res.state.pityLeft ~= nil then
Gacha.amuletState.pityLeft = tonumber(res.state.pityLeft) or Gacha.amuletState.pityLeft
end
S.VUI.setStatus(string.format("สุ่มพระ #%d: %s [%s] (Pity %d)", Gacha.amuletState.rolls, amName, amTier, Gacha.amuletState.pityLeft))
local stopTier = tostring(S.Cfg.AmuletStopTier or "Legendary")
local stopOrd = TIER_ORDER[stopTier]
local gotOrd = TIER_ORDER[amTier] or 1
if (not manual) and stopOrd and gotOrd >= stopOrd then
S.Cfg.AmuletAuto = false
S.VUI.notify("สุ่มพระได้ " .. amName .. " (" .. amTier .. ") — หยุดอัตโนมัติแล้ว!", 5)
S.VUI.refreshAll()
elseif manual or gotOrd >= 4 then
S.VUI.notify("ได้พระเครื่อง: " .. amName .. " [" .. amTier .. "]", 3.5)
end
return true, res
end
function Gacha.summonNagaOnce(manual)
if not S.R.GachaSummon then S.R.GachaSummon = S.rem("GachaShrine", "Summon") end
if not S.R.GachaState then S.R.GachaState = S.rem("GachaShrine", "GetState") end
if not S.R.GachaSummon then
if manual then S.VUI.notify("ไม่พบระบบสุ่มของภูเขานาคา (GachaShrine)", 3) end
return false, "no_remote"
end
local r = S.hrp()
if not r then return false, "no_char" end
local shrinePos = getNagaShrinePos()
if (r.Position - shrinePos).Magnitude > 38 then
S.VUI.setStatus("ภูเขานาคา: เดินทางไปแท่นอัญเชิญ...")
local okGo = S.Travel.goTo(shrinePos, 12, "ภูเขานาคา (แท่นอัญเชิญ)", function()
return (not manual) and (not S.Cfg.NagaGachaAuto)
end, { dismountAtGoal = true })
if not okGo then return false, "travel_failed" end
r = S.hrp()
if not r or (r.Position - shrinePos).Magnitude > 44 then return false, "too_far" end
end
local count = tonumber(S.Cfg.NagaGachaCount) or 1
if count ~= 1 and count ~= 3 and count ~= 10 then count = 1 end
local price = (S.GachaConfig and S.GachaConfig.Prices and tonumber(S.GachaConfig.Prices[count])) or NAGA_PRICES[count] or 50000
if S.getMoney() < price then
S.Cfg.NagaGachaAuto = false
S.VUI.notify("ภูเขานาคา: เงินไม่พอ (ต้องใช้ " .. tostring(price) .. ")", 4)
S.VUI.refreshAll()
return false, "no_money"
end
if S.R.GachaState then
local okGS, gs = pcall(function() return S.R.GachaState:InvokeServer() end)
if okGS and type(gs) == "table" then
if gs.ready == false then
if manual then S.VUI.notify("แท่นอัญเชิญยังไม่พร้อมใช้งาน", 3) end
return false, "not_ready"
end
Gacha.nagaState.pity = tonumber(gs.pity) or Gacha.nagaState.pity
if type(gs.owned) == "table" then Gacha.nagaState.owned = gs.owned end
end
end
S.VUI.setStatus("ภูเขานาคา: กำลังอัญเชิญ x" .. tostring(count) .. "...")
local guid = HttpService:GenerateGUID(false)
local okS, res = pcall(function() return S.R.GachaSummon:InvokeServer(count, guid) end)
if not okS or type(res) ~= "table" or res.ok == false or res.error then
local errMsg = (type(res) == "table" and tostring(res.error or res.message or res.reason)) or tostring(res or "ล้มเหลว")
if manual then S.VUI.notify("สุ่มภูเขานาคาไม่สำเร็จ: " .. errMsg, 3) end
return false, errMsg
end
local list = res.results or res.rewards or res.items
if type(list) ~= "table" then
list = res.id and { { id = res.id } } or {}
end
local gotSpecialName, gotMythicName = nil, nil
local lastName = "-"
for _, item in ipairs(list) do
local id = type(item) == "table" and tostring(item.id or "") or tostring(item)
local info = (S.GachaConfig and S.GachaConfig.ById and S.GachaConfig.ById[id]) or nil
local label = (info and (info.nameTh or info.nameEn)) or id
lastName = label
if info and info.special == true then
gotSpecialName = label
Gacha.nagaState.owned = Gacha.nagaState.owned or {}
Gacha.nagaState.owned[id] = true
if tostring(info.rarity or "") == "Mythic" or id == "ManinMangkorn" then
gotMythicName = label
end
end
end
Gacha.nagaState.rolls = Gacha.nagaState.rolls + math.max(1, #list)
if not manual then
Gacha.nagaState.batchDone = (tonumber(Gacha.nagaState.batchDone) or 0) + 1
end
Gacha.nagaState.lastReward = gotMythicName or gotSpecialName or lastName
if res.pity ~= nil then Gacha.nagaState.pity = tonumber(res.pity) or Gacha.nagaState.pity end
local roundsLim = tonumber(S.Cfg.NagaGachaRounds) or 0
local roundStr = (not manual and roundsLim > 0) and string.format(" (รอบ %d/%d)", Gacha.nagaState.batchDone, roundsLim) or ""
S.VUI.setStatus(string.format("ภูเขานาคา #%d%s: %s (Pity %d/100)", Gacha.nagaState.rolls, roundStr, Gacha.nagaState.lastReward, Gacha.nagaState.pity))
local stopMode = tostring(S.Cfg.NagaGachaStopMode or "BestMythic")
if S.Cfg.NagaGachaStopSpecial == false then stopMode = "Never" end
local shouldStopRare = false
if stopMode == "BestMythic" then
shouldStopRare = (gotMythicName ~= nil)
elseif stopMode == "BothSpecial" then
local ow = Gacha.nagaState.owned or {}
shouldStopRare = (ow.ManinMangkorn == true and ow.SueaYotSword == true and gotSpecialName ~= nil)
elseif stopMode == "AnySpecial" then
shouldStopRare = (gotSpecialName ~= nil)
end
if gotMythicName or gotSpecialName then
local hitLabel = gotMythicName or gotSpecialName
S.VUI.notify("ภูเขานาคา: ได้ของแรร์ " .. hitLabel .. (gotMythicName and " [Mythic ดีที่สุด!]" or "") .. "!", 6)
if (not manual) and shouldStopRare then
S.Cfg.NagaGachaAuto = false
S.VUI.notify("ได้ของแรร์เป้าหมาย (" .. hitLabel .. ") — หยุดสุ่มอัตโนมัติแล้ว!", 5)
S.VUI.refreshAll()
return true, res
end
elseif manual then
S.VUI.notify("สุ่มภูเขานาคา (x" .. tostring(count) .. "): " .. lastName, 3.5)
end
if (not manual) and S.Cfg.NagaGachaAuto and roundsLim > 0 and Gacha.nagaState.batchDone >= roundsLim then
S.Cfg.NagaGachaAuto = false
S.VUI.notify(string.format("ภูเขานาคา: สุ่มครบ %d รอบแล้ว (ยังไม่ได้ของแรร์ที่ดีที่สุด)", roundsLim), 5)
S.VUI.refreshAll()
end
return true, res
end
S.spawnLoop(function()
task.wait(0.4)
if S.Cfg.AmuletAuto then
local ok = Gacha.rollAmuletOnce(false)
local cd = (S.AmuletConfig and tonumber(S.AmuletConfig.RollCooldown)) or 3.2
task.wait(ok and (cd + 0.2) or 1.5)
elseif S.Cfg.NagaGachaAuto then
local ok = Gacha.summonNagaOnce(false)
task.wait(ok and 1.6 or 1.8)
end
end)
end)()
;(function()
local Lotto = {}
S.Lottery = Lotto
Lotto.state = nil
Lotto.lastFetchedAt = 0
Lotto.boughtRound = 0
if S.R.LottoSync and S.R.LottoSync:IsA("RemoteEvent") then
S.trackConn(S.R.LottoSync.OnClientEvent:Connect(function(data)
if type(data) == "table" and data.ready == true then
Lotto.state = data
Lotto.lastFetchedAt = os.clock()
end
end))
end
function Lotto.refresh(force)
if not S.R.LottoState then S.R.LottoState = S.rem("Lottery", "Remotes", "RequestState") end
if not S.R.LottoState then return nil end
if not force and Lotto.state and (os.clock() - Lotto.lastFetchedAt) < 12 then
return Lotto.state
end
local ok, res = pcall(function() return S.R.LottoState:InvokeServer() end)
if ok and type(res) == "table" and res.ready == true then
Lotto.state = res
Lotto.lastFetchedAt = os.clock()
end
return Lotto.state
end
function Lotto.getSummary()
local st = Lotto.state
if not st then return "กดอัปเดตหรือเปิดดูข้อมูลงวดล่าสุด" end
local owned = type(st.tickets) == "table" and #st.tickets or 0
local iv = tonumber(st.interval) or (S.LottoCfg and tonumber(S.LottoCfg.DrawInterval)) or 900
local nowS = (tonumber(st.serverNow) or os.time()) + math.floor(os.clock() - (Lotto.lastFetchedAt or os.clock()))
local rem = math.max(0, iv - (nowS % iv))
local lastW = (type(st.recent) == "table" and st.recent[1] and tostring(st.recent[1].n or "-")) or "-"
return string.format("งวด #%s (%02d:%02d) · มี %d ใบ · ล่าสุด %s · ชนะ %s",
tostring(st.round or "-"), rem // 60, rem % 60, owned, lastW, tostring(st.totalWon or 0))
end
function Lotto.buyTickets(qty, manual)
if not S.R.LottoBuy then S.R.LottoBuy = S.rem("Lottery", "Remotes", "BuyTickets") end
if not S.R.LottoBuy then
if manual then S.VUI.notify("ไม่พบระบบหวยในเกม", 3) end
return false
end
local st = Lotto.refresh(true)
local maxPer = (S.LottoCfg and tonumber(S.LottoCfg.MaxPerPurchase)) or 20
local maxRound = (S.LottoCfg and tonumber(S.LottoCfg.MaxTicketsPerRound)) or 100
local price = (S.LottoCfg and tonumber(S.LottoCfg.TicketPrice)) or 2000
local lockSec = (S.LottoCfg and tonumber(S.LottoCfg.LockSeconds)) or 8
local owned = (st and type(st.tickets) == "table") and #st.tickets or 0
if st and st.serverNow then
local iv = tonumber(st.interval) or 900
local rem = iv - ((tonumber(st.serverNow) or os.time()) % iv)
if rem <= lockSec then
if manual then S.VUI.notify("ใกล้เวลาออกรางวัล หวยปิดรับชั่วคราว", 3) end
return false
end
end
local canBuy = math.min(math.clamp(tonumber(qty) or 5, 1, maxPer), math.max(0, maxRound - owned))
if canBuy <= 0 then
if manual then S.VUI.notify("งวดนี้ซื้อครบ " .. maxRound .. " ใบแล้ว!", 3) end
return false
end
local keep = (tonumber(S.Cfg.MoneyKeepK) or 0) * 1000
if S.getMoney() - keep < canBuy * price then
if manual then S.VUI.notify("เงินไม่พอ (ต้องใช้ " .. tostring(canBuy * price) .. ")", 3) end
return false
end
local batch = {}
local used = {}
for i = 1, canBuy do
local num
repeat
num = string.format("%05d%05d", math.random(0, 99999), math.random(0, 99999))
until not used[num]
used[num] = true
table.insert(batch, num)
end
local ok, res = pcall(function() return S.R.LottoBuy:InvokeServer(batch) end)
Lotto.refresh(true)
if ok and type(res) == "table" and res.ok then
Lotto.boughtRound = tonumber(st and st.round) or Lotto.boughtRound
S.VUI.notify("ซื้อหวย " .. tostring(#batch) .. " ใบ สำเร็จ!", 3.5)
return true
end
if manual then
S.VUI.notify("ซื้อหวยไม่สำเร็จ: " .. tostring((type(res) == "table" and res.msg) or res or "error"), 3)
end
return false
end
S.spawnLoop(function()
task.wait(8)
local st = Lotto.refresh(false)
if S.Cfg.AutoLottery and st and st.round then
local curRound = tonumber(st.round) or 0
local owned = type(st.tickets) == "table" and #st.tickets or 0
if curRound > 0 and curRound ~= Lotto.boughtRound and owned == 0 then
Lotto.buyTickets(tonumber(S.Cfg.LotteryQty) or 5, false)
end
end
end)
end)()
;(function()
local Fish = S.Fish
local FishSell = Fish.sell
local AutoFish = Fish.auto
local tickFish = os.clock
local function remFish(...)
local o = ReplicatedStorage
for _, n in ipairs({ ... }) do
o = o and o:FindFirstChild(n)
if not o then return nil end
end
return o
end
local FishActRem = S.R.FishAct or remFish("Fishing", "Remotes", "Action")
local FishStateRem = remFish("Fishing", "Remotes", "State")
local BagActRem = S.R.BagAct or remFish("ThaiBag", "Remotes", "Action")
local FishBuyerTrade = S.R.FishBuyer or remFish("FishBuyer", "Trade")
local FishCfgMod = nil
pcall(function() FishCfgMod = require(ReplicatedStorage.Fishing.FishingConfig) end)
local FishDBMod = S.FishDB
if not FishDBMod then pcall(function() FishDBMod = require(ReplicatedStorage.Fishing.FishDB) end) end
local function afSendAct(action, arg2, arg3)
if not FishActRem then return end
if not FishCfgMod then pcall(function() FishCfgMod = require(ReplicatedStorage.Fishing.FishingConfig) end) end
local nextSeq = (FishCfgMod and tonumber(FishCfgMod.ActCount) or 0) + 1
if FishCfgMod then FishCfgMod.ActCount = nextSeq end
pcall(function() FishActRem:FireServer(action, nextSeq, arg2, arg3) end)
end
Fish.sendAct = afSendAct
local lastBagReady = 0
local function requestBagSync()
if BagActRem and tickFish() - lastBagReady > 3 then
lastBagReady = tickFish()
pcall(function() BagActRem:FireServer("ready") end)
end
S.refreshInv(false)
end
Fish.requestBagSync = requestBagSync
AutoFish.ev = ""
AutoFish.evT = 0
AutoFish.holding = false
AutoFish.status = "ปิด"
AutoFish.caught = 0
AutoFish.lost = 0
AutoFish.aim = nil
AutoFish.aimPow = 0.6
AutoFish.hooked = false
AutoFish.hookSentThisBite = false
AutoFish.lastZ = nil
AutoFish.lastT = 0
AutoFish.lastCastT = 0
AutoFish.noWater = 0
AutoFish.reelStartT = 0
AutoFish.reelMinDur = 2.75
AutoFish.reelRarity = "common"
AutoFish.reelHoldState = false
AutoFish.lastHoldFlipT = 0
AutoFish.reelHoldBand = 0.018
AutoFish.reelHoldMinDur = 0.026
AutoFish.reelPauseAt = 0.88
AutoFish.reelDriftUntil = 0
AutoFish.reelDriftSide = false
AutoFish.lastVel = 0
AutoFish.castCount = 0
AutoFish.nextMicroBreakAt = math.random(14, 26)
AutoFish.nextWaitT = nil
AutoFish.touchIn = nil
AutoFish.touchChanged = nil
AutoFish.uiLbl = nil
local hookedStateRem = nil
local function onFishStateEvent(st, _p)
local ev = type(st) == "table" and tostring(st.state or st.phase or st.ev or "") or tostring(st or "")
if ev == "Cast" or ev == "Waiting" or ev == "Bite" or ev == "Reel" or ev == "Caught" or ev == "Idle" or ev == "NoWater" then
if ev == "Idle" and AutoFish.ev == "Reel" then AutoFish.lost = AutoFish.lost + 1 end
if ev == "Caught" then AutoFish.caught = AutoFish.caught + 1 end
if ev == "NoWater" then AutoFish.noWater = AutoFish.noWater + 1; AutoFish.aim = nil end
if ev == "Waiting" or ev == "Reel" or ev == "Caught" then AutoFish.noWater = 0 end
if ev == "Bite" then AutoFish.hooked = false; AutoFish.hookSentThisBite = false end
if ev == "Reel" then
local rar = (type(_p) == "table" and tostring(_p.rarity or "common")) or "common"
AutoFish.reelRarity = rar
AutoFish.reelStartT = os.clock()
AutoFish.reelMinDur = 2.75
AutoFish.reelPauseAt = 0.88
AutoFish.reelHoldState = false
AutoFish.lastHoldFlipT = 0
AutoFish.reelDriftUntil = 0
AutoFish.lastVel = 0
AutoFish.reelHoldBand = 0.018
AutoFish.reelHoldMinDur = 0.026
end
if ev == "Idle" or ev == "Caught" or ev == "Cast" then
AutoFish.hookSentThisBite = false
AutoFish.reelHoldState = false
AutoFish.reelDriftUntil = 0
AutoFish.lastVel = 0
AutoFish.nextWaitT = nil
end
AutoFish.ev, AutoFish.evT = ev, os.clock()
AutoFish.lastZ = nil
end
end
local function ensureFishRemotes()
if not FishActRem then
FishActRem = S.R.FishAct or remFish("Fishing", "Remotes", "Action")
end
if not FishStateRem then
FishStateRem = remFish("Fishing", "Remotes", "State")
end
if not BagActRem then
BagActRem = S.R.BagAct or remFish("ThaiBag", "Remotes", "Action")
end
if FishStateRem and FishStateRem:IsA("RemoteEvent") and hookedStateRem ~= FishStateRem then
hookedStateRem = FishStateRem
S.trackConn(FishStateRem.OnClientEvent:Connect(onFishStateEvent))
end
return FishActRem ~= nil and FishStateRem ~= nil
end
ensureFishRemotes()
function AutoFish.getSummary()
if not S.Cfg.AutoFish and not S.Cfg.FishBoat then return "ตกปลา: ปิดอยู่" end
return string.format("%s | ได้ %d · หลุด %d", tostring(AutoFish.status), tonumber(AutoFish.caught) or 0, tonumber(AutoFish.lost) or 0)
end
function AutoFish.dumpGui()
local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
local fg = pg and pg:FindFirstChild("FishingGui")
if not fg then S.VUI.notify("ยังไม่พบ FishingGui ใน PlayerGui", 3); return end
local reel = fg:FindFirstChild("Reel")
local tr = reel and reel:FindFirstChild("Track")
local msg = string.format("FishingGui.Enabled=%s | Reel=%s | Track=%s",
tostring(fg.Enabled), tostring(reel and reel.Visible), tostring(tr ~= nil))
S.VUI.notify(msg, 4)
end
local function afRod()
local ch = lp and lp.Character
if not ch then return nil end
for _, t in ipairs(ch:GetChildren()) do
if t:IsA("Tool") then
local n = string.lower(t.Name)
if string.find(n, "fishingrod", 1, true)
or string.find(n, "rod", 1, true)
or string.find(n, "fish", 1, true)
or string.find(n, "pole", 1, true)
or string.find(n, "เบ็ด", 1, true)
or string.find(n, "คัน", 1, true) then
return t
end
end
end
return nil
end
local function afEquip()
local r = afRod()
if r then return r end
local rodName = S.bestRod and S.bestRod()
if rodName then
S.equipBagItem(rodName)
task.wait(0.25)
r = afRod()
if r then return r end
end
if S.Inv.at == 0 then
requestBagSync()
task.wait(0.5)
end
local idx, id
for i, v in pairs(S.Inv.bag) do
if type(v) == "table" and type(v.id) == "string" then
local lid = string.lower(v.id)
if string.find(lid, "fishingrod", 1, true) or string.find(lid, "rod", 1, true) then
idx, id = i, v.id
break
end
end
end
if idx and BagActRem then
pcall(function() BagActRem:FireServer("equip", idx, id) end)
local t0 = os.clock()
while S.alive and (os.clock() - t0) < 2.2 do
r = afRod()
if r then return r end
task.wait(0.1)
end
end
return afRod()
end
Fish.equipBestRod = afEquip
local function afFire(sig)
if Exec.firesignal then
local ok = pcall(Exec.firesignal, sig)
if ok then return true end
end
if Exec.getconnections then
local okConns, connsList = pcall(Exec.getconnections, sig)
if okConns and type(connsList) == "table" and #connsList > 0 then
for _, c in ipairs(connsList) do
if c and c.Fire then
pcall(c.Fire, c)
elseif c and c.Function then
pcall(c.Function)
end
end
return true
end
end
return false
end
local function afPullButton()
local g = lp:FindFirstChild("PlayerGui") and lp.PlayerGui:FindFirstChild("FishingGui")
return g and g:FindFirstChild("PullButton", true)
end
local function afScreenPos(btn)
local insY = 0
local okG, tl = pcall(function() return game:GetService("GuiService"):GetGuiInset() end)
if okG and tl then insY = tl.Y end
if btn and btn.Visible then
local sg = btn:FindFirstAncestorOfClass("ScreenGui")
local addY = (sg and sg.IgnoreGuiInset) and 0 or insY
return btn.AbsolutePosition.X + btn.AbsoluteSize.X * 0.5, btn.AbsolutePosition.Y + btn.AbsoluteSize.Y * 0.5 + addY
end
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(800, 600)
return vp.X * 0.5, vp.Y * 0.5
end
local function triggerFishingClientTouch(on)
if not Exec.getconnections then return false end
local okC, conns = pcall(Exec.getconnections, on and UserInputService.InputBegan or UserInputService.InputEnded)
if not okC or type(conns) ~= "table" then return false end
local hitAny = false
if on then
local be = Instance.new("BindableEvent")
local tx, ty = afScreenPos(nil)
local fake = {
UserInputType = Enum.UserInputType.Touch,
UserInputState = Enum.UserInputState.Begin,
Position = Vector3.new(tx, ty, 0),
Changed = be.Event,
}
AutoFish.touchUisIn, AutoFish.touchUisChanged = fake, be
for _, c in ipairs(conns) do
local fn = c and c.Function
if type(fn) == "function" then
local okI, src = pcall(function() return tostring(debug and debug.info and debug.info(fn, "s") or "") end)
if okI and src:find("FishingClient", 1, true) then
pcall(function() c:Fire(fake, false) end)
hitAny = true
end
end
end
elseif AutoFish.touchUisIn then
local fake = AutoFish.touchUisIn
fake.UserInputState = Enum.UserInputState.End
if AutoFish.touchUisChanged then pcall(function() AutoFish.touchUisChanged:Fire() end) end
for _, c in ipairs(conns) do
local fn = c and c.Function
if type(fn) == "function" then
local okI, src = pcall(function() return tostring(debug and debug.info and debug.info(fn, "s") or "") end)
if okI and src:find("FishingClient", 1, true) then
pcall(function() c:Fire(fake) end)
hitAny = true
end
end
end
AutoFish.touchUisIn, AutoFish.touchUisChanged = nil, nil
end
return hitAny
end
local function afSetFishingClientHold(_rod, on)
if type(debug) ~= "table" or type(debug.getupvalues) ~= "function" or type(debug.setupvalue) ~= "function" then
return false
end
local changed = false
if Exec.getconnections then
local okR, rConns = pcall(Exec.getconnections, RunService.RenderStepped)
if okR and type(rConns) == "table" then
for _, c in ipairs(rConns) do
local fn = c and c.Function
if type(fn) == "function" then
local okI, src = pcall(function() return tostring(debug.info and debug.info(fn, "s") or "") end)
if okI and src:find("FishingClient", 1, true) then
local okU, ups = pcall(debug.getupvalues, fn)
if okU and type(ups) == "table" then
for k, v in pairs(ups) do
if type(v) == "boolean" and k > 1 then
local prevT, nextT = type(ups[k - 1]), type(ups[k + 1])
if (prevT == "userdata" or typeof(ups[k - 1]) == "Instance") and nextT == "function" then
pcall(debug.setupvalue, fn, k, on == true)
changed = true
end
end
end
end
end
end
end
end
end
return changed
end
local function afHold(on, forceOff)
local isTouchDev = (UserInputService.TouchEnabled and not UserInputService.MouseEnabled) or UserInputService:GetLastInputType() == Enum.UserInputType.Touch
local rod = afRod()
if not on then
local hadHold = AutoFish.holding or AutoFish.touchIn or AutoFish.touchUisIn or AutoFish.fallbackTouch or AutoFish.fallbackMouse
AutoFish.holding = false
if not hadHold and not forceOff then return end
if AutoFish.fallbackMouse then
local fm = AutoFish.fallbackMouse
AutoFish.fallbackMouse = false
if type(fm) == "table" then
local vSvc = Exec.vim()
if vSvc then
pcall(function() vSvc:SendMouseButtonEvent(fm[1], fm[2], 0, false, game, 0) end)
end
end
end
if AutoFish.fallbackTouch then
local tx, ty = AutoFish.fallbackTouch[1], AutoFish.fallbackTouch[2]
AutoFish.fallbackTouch = nil
local vSvc = Exec.vim()
if vSvc then
pcall(function() vSvc:SendTouchEvent(98, 2, false, tx, ty, 0) end)
end
end
local btnOff = afPullButton()
if AutoFish.touchIn then
AutoFish.touchIn.UserInputState = Enum.UserInputState.End
if AutoFish.touchChanged then pcall(function() AutoFish.touchChanged:Fire() end) end
AutoFish.touchIn, AutoFish.touchChanged = nil, nil
if btnOff and Exec.getconnections then
local okE, endC = pcall(Exec.getconnections, btnOff.InputEnded)
if okE and type(endC) == "table" then
local tx, ty = afScreenPos(btnOff)
local fakeEnd = {
UserInputType = isTouchDev and Enum.UserInputType.Touch or Enum.UserInputType.MouseButton1,
UserInputState = Enum.UserInputState.End,
Position = Vector3.new(tx, ty, 0),
}
for _, c in ipairs(endC) do pcall(function() c:Fire(fakeEnd) end) end
end
end
end
local releasedByUp = afSetFishingClientHold(rod, false)
if AutoFish.touchUisIn and isTouchDev then triggerFishingClientTouch(false) end
if not releasedByUp and AutoFish.ev == "Reel" and rod then afFire(rod.Deactivated) end
return
end
if AutoFish.holding then
if rod and (AutoFish.ev == "Reel" or AutoFish.ev == "Bite") then
afSetFishingClientHold(rod, true)
end
return
end
if not rod then
AutoFish.holding = false
AutoFish.touchIn, AutoFish.touchChanged = nil, nil
AutoFish.touchUisIn, AutoFish.touchUisChanged = nil, nil
return
end
AutoFish.holding = true
local setOk = afSetFishingClientHold(rod, true)
if setOk then
if AutoFish.ev == "Bite" and FishActRem and not AutoFish.hookSentThisBite then
AutoFish.hookSentThisBite = true
afSendAct("Hook", nil, nil)
end
return
end
local btn = afPullButton()
local sentViaUi = false
if btn and btn.Visible and Exec.getconnections then
local be = Instance.new("BindableEvent")
local tx, ty = afScreenPos(btn)
local fake = {
UserInputType = isTouchDev and Enum.UserInputType.Touch or Enum.UserInputType.MouseButton1,
UserInputState = Enum.UserInputState.Begin,
Position = Vector3.new(tx, ty, 0),
Changed = be.Event,
}
AutoFish.touchIn, AutoFish.touchChanged = fake, be
pcall(function()
for _, c in ipairs(Exec.getconnections(btn.InputBegan)) do
if type(c.Fire) == "function" then
pcall(c.Fire, c, fake)
sentViaUi = true
end
end
end)
end
if isTouchDev and not sentViaUi then
if triggerFishingClientTouch(true) then sentViaUi = true end
end
if not sentViaUi then
local fired = (not isTouchDev) and afFire(rod.Activated) or false
if not fired and not isTouchDev then
pcall(function() rod:Activate() end)
end
if AutoFish.ev == "Bite" and FishActRem and not AutoFish.hookSentThisBite and not fired then
AutoFish.hookSentThisBite = true
afSendAct("Hook", nil, nil)
end
if not Exec.getconnections then
local vSvc = Exec.vim()
if isTouchDev then
local tx, ty = afScreenPos((btn and btn.Visible) and btn or nil)
if vSvc then
local okT = pcall(function()
vSvc:SendTouchEvent(98, 0, true, tx, ty, 0)
end)
if okT then AutoFish.fallbackTouch = { tx, ty } end
end
elseif not isTouchDev then
local tx, ty = afScreenPos(btn)
if vSvc then
local okM = pcall(function()
vSvc:SendMouseButtonEvent(tx, ty, 0, true, game, 0)
end)
if okM then
AutoFish.fallbackMouse = { tx, ty }
end
end
end
end
elseif AutoFish.ev == "Bite" then
AutoFish.hookSentThisBite = true
end
end
function AutoFish.release() pcall(afHold, false, true) end
table.insert(S.cleanup, function() pcall(afHold, false, true) end)
Fish.afHold = afHold
local function afLands(origin, dir, power, ch)
if not (FishCfgMod and FishCfgMod.FindLanding) then return false end
local ok, isWater = pcall(FishCfgMod.FindLanding, origin, dir, power, { ch })
return ok and isWater == true
end
local function afPickAim()
local ch = lp.Character
local hr = ch and ch:FindFirstChild("HumanoidRootPart")
if not hr then return nil end
local o = hr.Position
if AutoFish.aim and afLands(o, AutoFish.aim, AutoFish.aimPow, ch) then return AutoFish.aim, AutoFish.aimPow end
local look = hr.CFrame.LookVector
local best, bestPow, bestScore = nil, nil, -1
for a = 0, 355, 10 do
local r = math.rad(a)
local d = Vector3.new(math.cos(r), 0, math.sin(r))
local cnt, pow = 0, nil
for _, p in ipairs({ 0.55, 0.35, 0.75, 0.20, 0.90, 1.0 }) do
if afLands(o, d, p, ch) then cnt = cnt + 1; pow = pow or p end
end
if cnt > 0 then
local score = cnt * 10 + d:Dot(Vector3.new(look.X, 0, look.Z))
if score > bestScore then best, bestPow, bestScore = d, pow, score end
end
end
if best then AutoFish.aim, AutoFish.aimPow = best, bestPow end
return best, bestPow
end
local function afPickAimWithJitter()
local baseDir, basePow = afPickAim()
if not baseDir then return nil, nil end
local ch = lp.Character
local hr = ch and ch:FindFirstChild("HumanoidRootPart")
if not hr then return baseDir, basePow end
local sgn = (math.random() < 0.5) and -1 or 1
local yaw = math.rad(sgn * (4 + math.random() * 4))
local c, s = math.cos(yaw), math.sin(yaw)
local jDir = Vector3.new(baseDir.X * c - baseDir.Z * s, 0, baseDir.X * s + baseDir.Z * c)
if jDir.Magnitude > 0.05 then jDir = jDir.Unit else jDir = baseDir end
local jPow = math.clamp((basePow or 0.6) + (math.random() - 0.5) * 0.14, 0.2, 0.95)
if afLands(hr.Position, jDir, jPow, ch) then
return jDir, jPow
end
local altPow = math.clamp((basePow or 0.6) + (math.random() - 0.5) * 0.06, 0.15, 1)
if afLands(hr.Position, baseDir, altPow, ch) then
return baseDir, altPow
end
return baseDir, basePow
end
local afGui
local function afReelGui()
if not (afGui and afGui.Parent) then
local pg = lp:FindFirstChild("PlayerGui")
afGui = pg and pg:FindFirstChild("FishingGui")
end
local reel = afGui and afGui:FindFirstChild("Reel")
local tr = reel and reel:FindFirstChild("Track")
if reel and tr and reel.Visible and tr:FindFirstChild("Zone") and tr:FindFirstChild("Fish") then
return tr.Zone, tr.Fish, reel
end
return nil
end
local function afReadReelProgress(reel)
if not reel then return nil end
local pb = reel:FindFirstChild("Progress")
local fill = pb and pb:FindFirstChildOfClass("Frame")
if fill then return math.clamp(fill.Size.Y.Scale, 0, 1) end
local pctLbl = reel:FindFirstChild("Percent")
if pctLbl and pctLbl:IsA("TextLabel") then
local num = tonumber(string.match(pctLbl.Text or "", "(%d+)"))
if num then return math.clamp(num / 100, 0, 1) end
end
return nil
end
S.trackConn(RunService.RenderStepped:Connect(function()
if not S.alive or (not S.Cfg.AutoFish and not S.Cfg.FishBoat) then
if AutoFish.holding then afHold(false) end
return
end
if AutoFish.ev ~= "Reel" then
if AutoFish.holding and AutoFish.ev ~= "Bite" then afHold(false) end
return
end
local zone, fish, reel = afReelGui()
if not zone then return end
local zh = zone.Size.Y.Scale
if zh <= 0.01 or zh > 0.98 then return end
local zc = 1 - zone.Position.Y.Scale - zh / 2
local fc = 1 - fish.Position.Y.Scale
local now = os.clock()
local vel = AutoFish.lastVel or 0
if AutoFish.lastZ and now > AutoFish.lastT then
local dt = now - AutoFish.lastT
if dt > 0.001 and dt < 0.25 then
local rawV = (zc - AutoFish.lastZ) / dt
vel = vel * 0.45 + math.clamp(rawV, -4.5, 4.5) * 0.55
end
else
vel = 0
end
AutoFish.lastVel = vel
AutoFish.lastZ, AutoFish.lastT = zc, now
local curProg = afReadReelProgress(reel) or 0.35
local reelElapsed = (AutoFish.reelStartT > 0) and (now - AutoFish.reelStartT) or 99
local halfZ = zh * 0.5
local minZc = halfZ
local maxZc = 1 - halfZ
local targetZ = math.clamp(fc, minZc, maxZc)
local needMinHold = (reelElapsed < 2.72 and curProg >= 0.89)
if needMinHold then
local edgeOff = math.max(0.06, zh * 0.46)
local alt = (fc <= 0.50) and (fc + edgeOff) or (fc - edgeOff)
targetZ = math.clamp(alt, minZc, maxZc)
end
local look = (vel > 0) and 0.145 or 0.115
local predZ = zc + vel * look
local err = targetZ - predZ
local band = math.clamp(zh * 0.055, 0.012, 0.026)
local wantHold = AutoFish.reelHoldState
if fc <= zh * 0.38 and zc <= minZc + 0.018 and not needMinHold then
wantHold = false
AutoFish.reelHoldState = false
elseif fc >= 1 - zh * 0.38 and zc >= maxZc - 0.018 and not needMinHold then
wantHold = true
AutoFish.reelHoldState = true
elseif (now - (AutoFish.lastHoldFlipT or 0)) >= 0.026 then
local nextHold = wantHold
if err > band then
nextHold = true
elseif err < -band then
nextHold = false
end
if nextHold ~= wantHold then
wantHold = nextHold
AutoFish.reelHoldState = nextHold
AutoFish.lastHoldFlipT = now
end
end
afHold(wantHold)
afSetFishingClientHold(afRod(), wantHold)
end))
local function resolveFishDB()
if FishDBMod and type(FishDBMod.Fish) == "table" then return FishDBMod end
if S.FishDB and type(S.FishDB.Fish) == "table" then
FishDBMod = S.FishDB
return FishDBMod
end
local folder = ReplicatedStorage:FindFirstChild("Fishing")
local mod = folder and folder:FindFirstChild("FishDB")
if mod then
local ok, res = pcall(require, mod)
if ok and type(res) == "table" then
FishDBMod = res
S.FishDB = res
end
end
return FishDBMod
end
function FishSell.rarityOk(key)
local db = resolveFishDB()
local cleanKey = tostring(key or ""):gsub("^fish_", "")
local f = db and db.Fish and db.Fish[cleanKey]
local r = f and f.rarity or "common"
if r == "rare" then return S.Cfg.FishSellRare end
if r == "common" or r == "uncommon" then return S.Cfg.FishSellCommon end
return S.Cfg.FishSellEpic
end
function FishSell.calcFishPrice(key, slot)
local db = resolveFishDB()
local cleanKey = tostring(key or ""):gsub("^fish_", "")
local f = db and db.Fish and db.Fish[cleanKey]
if type(slot) == "table" then
local rawP = tonumber(slot.p) or tonumber(slot.price) or tonumber(slot.sell)
if rawP and rawP > 0 then
return rawP
end
end
if db and type(db.PriceFor) == "function" and f then
local kg = (type(slot) == "table" and tonumber(slot.kg)) or (type(db.RefKG) == "function" and db.RefKG(cleanKey)) or 1
local okP, pr = pcall(db.PriceFor, cleanKey, kg, slot)
if okP and type(pr) == "number" and pr > 0 then
return pr
end
end
local baseSell = tonumber(f and f.sell)
if baseSell and baseSell > 0 then
return baseSell
end
return nil
end
local dropBusy = false
function FishSell.dropUnwanted(manual)
if dropBusy or (S.Eco and S.Eco.selling) or FishSell.busy then return 0 end
dropBusy = true
local dropped, skippedRare = 0, 0
pcall(function()
local bagActRem = S.R.BagAct or remFish("ThaiBag", "Remotes", "Action")
if not bagActRem then return end
local db = resolveFishDB()
local bag, cap = S.refreshInv(manual == true)
local favTbl = S.Inv and S.Inv.fav or {}
local holdU = S.Inv and S.Inv.holdU
local capNum = tonumber(cap) or 50
local maxP = tonumber(S.Cfg.FishDropMaxPrice) or 0
local commonOnly = (S.Cfg.FishDropCommonOnly ~= false)
local queue = {}
for i = 1, capNum do
local v = bag[i] or bag[tostring(i)]
if type(v) == "table" and v.id then
local id = tostring(v.id)
local isProtected = (v.fav == true) or (v.locked == true) or (v.u and (favTbl[v.u] or holdU == v.u)) or favTbl[id]
if id:find("^fish_") and not isProtected then
local key = id:sub(6)
local f = db and db.Fish and db.Fish[key]
local price = FishSell.calcFishPrice(key, v)
if f and type(price) == "number" and price > 0 then
local rarity = tostring(f.rarity or "epic")
local isCommon = (rarity == "common" or rarity == "uncommon")
local allowByRarity = (not commonOnly) or isCommon
local allowByPrice = (maxP <= 0) or (price < maxP)
if allowByPrice then
if allowByRarity then
table.insert(queue, { idx = i, id = id, key = key, u = v.u, price = price })
else
skippedRare = skippedRare + 1
end
end
end
end
end
end
table.sort(queue, function(a, b) return a.idx > b.idx end)
for _, item in ipairs(queue) do
if not S.alive then break end
if (not manual) and not S.Cfg.FishDropAuto then break end
local curBag = S.Inv and S.Inv.bag or bag
local curFav = S.Inv and S.Inv.fav or favTbl
local curHold = S.Inv and S.Inv.holdU
local cur = curBag[item.idx] or curBag[tostring(item.idx)]
if type(cur) == "table" and tostring(cur.id) == item.id and (not item.u or cur.u == item.u) then
local curProt = (cur.fav == true) or (cur.locked == true) or (cur.u and (curFav[cur.u] or curHold == cur.u)) or curFav[item.id]
local curPrice = FishSell.calcFishPrice(item.key, cur)
if not curProt and type(curPrice) == "number" and curPrice > 0 and ((maxP <= 0) or (curPrice < maxP)) then
pcall(function() bagActRem:FireServer("trash", { item.idx }, { item.id }) end)
dropped = dropped + 1
task.wait(0.24 + math.random() * 0.14)
end
end
end
if dropped > 0 then
requestBagSync()
end
end)
dropBusy = false
if manual then
if dropped > 0 then
S.VUI.notify("ทิ้งปลาแล้ว " .. tostring(dropped) .. " ตัว", 2.5)
elseif skippedRare > 0 then
S.VUI.notify("ไม่พบปลาธรรมดาตามเงื่อนไข (ข้ามปลา Rare+ ไว้ " .. tostring(skippedRare) .. " ตัว)", 3)
else
S.VUI.notify("ไม่มีปลาที่ตรงเงื่อนไขทิ้ง", 2.5)
end
end
return dropped
end
S.spawnLoop(function()
task.wait(2.2)
if S.Cfg.FishDropAuto then
pcall(FishSell.dropUnwanted, false)
end
end)
function FishSell.count()
local bag, cap = S.refreshInv()
local capNum = tonumber(cap) or 50
local fish, sellable, used = 0, 0, 0
for i = 1, capNum do
local v = bag[i] or bag[tostring(i)]
if type(v) == "table" and v.id then
used = used + 1
local id = tostring(v.id)
if id:find("^fish_") then
fish = fish + 1
if FishSell.rarityOk(id:sub(6)) then sellable = sellable + 1 end
end
end
end
if used == 0 then
for _, slot in pairs(bag) do
if type(slot) == "table" and slot.id then
used = used + 1
local id = tostring(slot.id)
if id:find("^fish_") then
fish = fish + 1
if FishSell.rarityOk(id:sub(6)) then sellable = sellable + 1 end
end
end
end
end
return fish, sellable, used, capNum
end
local KNOWN_BUYERS = {
{ name = "คนรับซื้อปลา (เมืองสุวรรณ)", pos = Vector3.new(-85, 17, 1140) },
{ name = "คนรับซื้อปลา (หมู่บ้านพรานป่า)", pos = Vector3.new(-4504.2, 176.8, 3562.3) },
{ name = "คนรับซื้อปลา (ท่าเรือปากน้ำ)", pos = Vector3.new(412.7, 16.8, 11444.5) },
}
function FishSell.buyerPos(liveOnly)
local r = S.hrp()
local myPos = r and r.Position
local candidates = {}
local function consider(label, inst)
if not inst then return end
local npc = inst:FindFirstChild("คนรับซื้อปลา") or inst
local pr = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChild("Torso")
local p = (pr and pr.Position) or (npc:IsA("Model") and npc:GetPivot().Position) or (npc:IsA("BasePart") and npc.Position)
if p then table.insert(candidates, { name = label, pos = p, live = true }) end
end
consider("คนรับซื้อปลา (เมืองสุวรรณ)", workspace:FindFirstChild("คนรับซื้อปลา"))
for _, inst in ipairs(CollectionService:GetTagged("ShopBranch")) do
if inst:IsA("Model") and inst:GetAttribute("ShopKind") == "FishBuyer" and inst:IsDescendantOf(workspace) then
consider("ร้านรับซื้อปลา (" .. tostring(inst:GetAttribute("TownName") or inst.Name) .. ")", inst)
end
end
local sb = workspace:FindFirstChild("ShopBranches")
if sb then
for _, town in ipairs(sb:GetChildren()) do
consider("ร้านรับซื้อปลา (" .. town.Name .. ")", town:FindFirstChild("ร้านรับซื้อปลา"))
end
end
if not liveOnly then
for _, fb in ipairs(KNOWN_BUYERS) do
local dup = false
for _, c in ipairs(candidates) do
if (c.pos - fb.pos).Magnitude < 120 then dup = true; break end
end
if not dup then table.insert(candidates, { name = fb.name, pos = fb.pos, live = false }) end
end
end
local best, bestD = nil, math.huge
for _, c in ipairs(candidates) do
local d = myPos and (c.pos - myPos).Magnitude or 0
if not c.live then d = d + 15 end
if d < bestD then bestD = d; best = c end
end
return best and best.pos or Vector3.new(-85, 17, 1140), best and best.name or "คนรับซื้อปลา"
end
local function findFishBuyerPrompt()
local hr = S.hrp()
if not hr then return nil end
local myPos = hr.Position
local best, bestD = nil, 28
local function scanRoot(root)
if not root then return end
for _, d in ipairs(root:GetDescendants()) do
if d:IsA("ProximityPrompt") and d.Enabled and (d.Name == "FishBuyerPrompt" or root.Name == "คนรับซื้อปลา" or root.Name == "ร้านรับซื้อปลา" or root:GetAttribute("ShopKind") == "FishBuyer") then
local p = d.Parent and (d.Parent:IsA("Attachment") and d.Parent.WorldPosition or (d.Parent:IsA("BasePart") and d.Parent.Position))
if p then
local dist = (p - myPos).Magnitude
if dist < bestD then bestD = dist; best = d end
end
end
end
end
scanRoot(workspace:FindFirstChild("คนรับซื้อปลา"))
for _, inst in ipairs(CollectionService:GetTagged("ShopBranch")) do
if inst:IsA("Model") and inst:GetAttribute("ShopKind") == "FishBuyer" then scanRoot(inst) end
end
local sb = workspace:FindFirstChild("ShopBranches")
if sb then
for _, town in ipairs(sb:GetChildren()) do
scanRoot(town:FindFirstChild("ร้านรับซื้อปลา"))
end
end
if not best then
for _, d in ipairs(workspace:GetDescendants()) do
if d:IsA("ProximityPrompt") and d.Enabled and d.Name == "FishBuyerPrompt" then
local p = d.Parent and (d.Parent:IsA("Attachment") and d.Parent.WorldPosition or (d.Parent:IsA("BasePart") and d.Parent.Position))
if p then
local dist = (p - myPos).Magnitude
if dist < bestD then bestD = dist; best = d end
end
end
end
end
return best
end
function FishSell.sellHere()
local fbFolder = ReplicatedStorage:FindFirstChild("FishBuyer")
local openRem = fbFolder and fbFolder:FindFirstChild("Open")
local trade = FishBuyerTrade or remFish("FishBuyer", "Trade")
if not trade then return false, "ไม่พบ Remote คนรับซื้อปลา", 0 end
local list = nil
local prompt = findFishBuyerPrompt()
if prompt and openRem and openRem:IsA("RemoteEvent") then
local gotOpen = nil
local conn
conn = openRem.OnClientEvent:Connect(function(snap)
if type(snap) == "table" then gotOpen = snap end
end)
Exec.triggerPrompt(prompt)
local t0 = os.clock()
while S.alive and not gotOpen and os.clock() - t0 < 1.1 do
task.wait(0.05)
end
if conn then pcall(function() conn:Disconnect() end) end
if type(gotOpen) == "table" and type(gotOpen.fish) == "table" then
list = gotOpen
end
end
if not list then
local ok, okSrv, _, fallbackList = pcall(function() return trade:InvokeServer("List") end)
if not ok or okSrv == false or type(fallbackList) ~= "table" or type(fallbackList.fish) ~= "table" then
return false, "ดึงรายการปลาไม่ได้", 0
end
list = fallbackList
end
task.wait(0.45 + math.random() * 0.35)
local n, coins, kept, fail = 0, 0, 0, 0
if S.Cfg.FishSellCommon and S.Cfg.FishSellRare and S.Cfg.FishSellEpic and type(list.total) == "number" and #list.fish > 0 then
local okAll, goodAll = pcall(function()
return trade:InvokeServer("SellAll", { count = #list.fish, total = list.total })
end)
if okAll and goodAll ~= false then
n = #list.fish
coins = tonumber(list.total) or 0
end
end
if n == 0 and #list.fish > 0 then
for _, f in ipairs(list.fish) do
if type(f) == "table" and f.u then
if FishSell.rarityOk(f.key or f.id) then
local ok2, good, _, _, got = pcall(function() return trade:InvokeServer("Sell", f.u) end)
if ok2 and good == true then
n = n + 1
coins = coins + (tonumber(got) or tonumber(f.price) or 0)
else
fail = fail + 1
end
task.wait(0.24 + math.random() * 0.14)
else
kept = kept + 1
end
end
end
end
pcall(function()
local pg = lp:FindFirstChild("PlayerGui")
local fbGui = pg and (pg:FindFirstChild("FishBuyerGui") or pg:FindFirstChild("FishBuyer"))
if fbGui and fbGui:IsA("ScreenGui") and fbGui.Enabled then
fbGui.Enabled = false
end
end)
FishSell.lastSold, FishSell.lastCoins = n, coins
requestBagSync()
local msg = string.format("ขายปลา %d ตัว ได้ %d เหรียญ", n, coins)
if kept > 0 then msg = msg .. " · เก็บไว้ " .. kept .. " ตัว" end
return n > 0 or (fail == 0), msg, n
end
function FishSell.trip(back)
if FishSell.busy then return false, 0 end
FishSell.busy = true
AutoFish.release()
local res, msg, soldN = false, nil, 0
local BoatFish = Fish.boat
local backPos = typeof(back) == "CFrame" and back.Position or (typeof(back) == "Vector3" and back or nil)
local backLook = typeof(back) == "CFrame" and back.LookVector or nil
local wasOnBoat = BoatFish and BoatFish.seated and BoatFish.seated() or false
pcall(function()
local ch, h, r0 = S.char(), S.hum(), S.hrp()
wasOnBoat = wasOnBoat or (ch and ch:GetAttribute("BoatSeated") == true) or (h and h.SeatPart and h.SeatPart.Name == "BoatSeat") or false
S.unequipTool()
local dk0 = BoatFish and BoatFish.nearestDock and BoatFish.nearestDock(r0 and r0.Position)
local farOffshore = S.Cfg.FishBoat and r0 and dk0 and (r0.Position - dk0.dock).Magnitude > 400
local useHorseTween = (S.Cfg.FishHorseTween == true)
if wasOnBoat and (not farOffshore or useHorseTween) and BoatFish and BoatFish.exitCleanly then
BoatFish.exitCleanly()
end
if farOffshore and not useHorseTween and BoatFish and BoatFish.row then
local myBoat = BoatFish.getMyBoat and BoatFish.getMyBoat() or nil
if myBoat and myBoat.Parent then
if not (BoatFish.seated and BoatFish.seated(myBoat)) then
FishSell.status = "เดินขึ้นเรือกลับฝั่ง..."
S.VUI.setStatus(FishSell.status)
if BoatFish.boardBoat then BoatFish.boardBoat(myBoat) end
end
if BoatFish.seated and BoatFish.seated(myBoat) then
if dk0.launch and dk0.launch.Z < 2000 and type(BoatFish.VIA) == "table" then
for i = #BoatFish.VIA, 1, -1 do
if not S.alive then break end
local v = BoatFish.VIA[i]
myBoat = (BoatFish.getMyBoat and BoatFish.getMyBoat()) or myBoat
local bHull = myBoat and myBoat:FindFirstChild("Hull")
local hz = bHull and bHull.Position.Z or 0
if hz > v.Z + 20 then
FishSell.status = "พายเรือกลับเข้าอ่าวท่าเรือ..."
S.VUI.setStatus(FishSell.status)
BoatFish.row(v, 45, 90)
end
end
end
if S.alive and dk0.launch then
FishSell.status = "พายเรือกลับท่าเรือ..."
S.VUI.setStatus(FishSell.status)
BoatFish.row(dk0.launch, 14, 240, true)
end
if BoatFish.exitCleanly then BoatFish.exitCleanly() end
end
end
end
local p, label = FishSell.buyerPos()
FishSell.status = "กำลังไป" .. label
S.VUI.setStatus(FishSell.status)
local reachedBuyer = false
if farOffshore and useHorseTween then
reachedBuyer = S.Travel.tweenTo(p, 10, label, nil, { forceHorseTween = true })
else
reachedBuyer = S.Travel.goTo(p, 10, label)
end
if not reachedBuyer then
msg = "ไปไม่ถึง" .. label
return
end
task.wait(0.35)
FishSell.status = "กำลังขายปลาที่" .. label
res, msg, soldN = FishSell.sellHere()
if backPos and S.alive then
if S.Cfg.FishBoat and useHorseTween then
FishSell.status = "ทวีนม้ากลับจุดตกปลา"
S.VUI.setStatus(FishSell.status)
S.Travel.tweenTo(backPos, 6, "จุดตกปลา (ทวีนม้า)", nil, { dismountAtGoal = true, forceHorseTween = true })
elseif S.Cfg.FishBoat or wasOnBoat then
local dk = BoatFish.nearestDock(backPos)
S.Travel.goTo(dk.dock, 8, "กลับท่าเรือ", nil, { dismountAtGoal = true })
else
FishSell.status = "กลับไปจุดตกปลา"
S.VUI.setStatus(FishSell.status)
S.Travel.goTo(backPos, 3.0, "กลับจุดตกปลา", function() return not S.alive or (not S.Cfg.AutoFish and not S.Cfg.FishSellReturn and not S.Cfg.FishLockSpot) end, { dismountAtGoal = true })
if S.Travel.isMounted and S.Travel.isMounted() then
pcall(S.Travel.dismountHorse)
end
local r2 = S.hrp()
local lockTol = S.Cfg.FishLockSpot and 1.2 or 2.2
if r2 and (r2.Position - backPos).Magnitude > lockTol and (r2.Position - backPos).Magnitude <= 95 then
FishSell.status = "เดินชิดริมน้ำจุดตกปลา..."
S.VUI.setStatus(FishSell.status)
S.Travel.walkTo(backPos, lockTol, function() return not S.alive or not S.Cfg.AutoFish end, 12)
r2 = S.hrp()
end
if r2 and (r2.Position - backPos).Magnitude < 18 then
pcall(function()
r2.AssemblyLinearVelocity = Vector3.zero
local flatLook = backLook and Vector3.new(backLook.X, 0, backLook.Z) or Vector3.new(r2.CFrame.LookVector.X, 0, r2.CFrame.LookVector.Z)
if flatLook.Magnitude > 0.05 then
r2.CFrame = CFrame.lookAt(r2.Position, r2.Position + flatLook.Unit)
end
end)
end
if S.Cfg.AutoFish then pcall(afEquip) end
end
end
end)
FishSell.busy = false
FishSell.status = msg or ""
if msg then S.VUI.notify(msg, 3) end
return res, soldN
end
FishSell.fullWarnT = 0
function FishSell.autoCheck()
if not S.Cfg.FishSellAuto or FishSell.busy or S.Cfg.FishBoat or S.State.buyingFood or S.State.eating then return false end
if AutoFish.ev == "Reel" or AutoFish.ev == "Bite" then return false end
if tickFish() - (S.Inv.at or 0) > 20 then requestBagSync() end
local _, sellable, used, cap = FishSell.count()
local at = math.clamp(tonumber(S.Cfg.FishSellAt) or 45, 1, cap)
if sellable < at and not (used >= cap and sellable > 0) then
if used >= cap and sellable == 0 and tickFish() - FishSell.fullWarnT > 30 then
FishSell.fullWarnT = tickFish()
S.VUI.notify("ย่ามเต็ม แต่ไม่มีปลาที่ตั้งให้ขาย", 3)
end
return false
end
afHold(false)
if AutoFish.ev == "Waiting" or AutoFish.ev == "Cast" or AutoFish.ev == "CastSent" then
afSendAct("Cancel", nil, nil)
end
local r = S.hrp()
local back = nil
local lockedCF = AutoFish.getLockedCFrame and AutoFish.getLockedCFrame() or nil
if lockedCF then
back = lockedCF
elseif S.Cfg.FishSellReturn then
if AutoFish.shoreSpot and r and (r.Position - AutoFish.shoreSpot.Position).Magnitude <= 95 then
back = AutoFish.shoreSpot
elseif r then
back = r.CFrame
end
end
AutoFish.status = "ปลาครบ " .. sellable .. " ตัว → ไปขาย"
S.VUI.setStatus(AutoFish.status)
FishSell.trip(back)
AutoFish.aim, AutoFish.noWater = nil, 0
AutoFish.ev, AutoFish.evT, AutoFish.lastCastT = "", os.clock() - 5, 0
if not back then
S.Cfg.AutoFish = false
S.VUI.notify("ขายปลาแล้ว · ปิดตกปลาออโต้ (ไม่ได้เลือกกลับจุดเดิม)", 3)
S.VUI.refreshAll()
end
return true
end
function AutoFish.getLockedCFrame()
if S.Cfg.FishLockSpot ~= true then return nil end
local cf = S.Cfg.FishLockSpotCF
if type(cf) == "table" and tonumber(cf.x) and tonumber(cf.y) and tonumber(cf.z) then
local pos = Vector3.new(tonumber(cf.x), tonumber(cf.y), tonumber(cf.z))
local look = Vector3.new(tonumber(cf.lx) or 0, 0, tonumber(cf.lz) or 1)
if look.Magnitude < 0.05 then look = Vector3.new(0, 0, 1) end
return CFrame.lookAt(pos, pos + look.Unit)
end
return nil
end
function AutoFish.lockSpotHere()
local hr = S.hrp()
if not hr then return false, "ไม่พบตัวละครในแมพ" end
local pos = hr.Position
local dir = afPickAim()
local look = dir and Vector3.new(dir.X, 0, dir.Z) or Vector3.new(hr.CFrame.LookVector.X, 0, hr.CFrame.LookVector.Z)
if look.Magnitude < 0.05 then look = Vector3.new(0, 0, 1) else look = look.Unit end
S.Cfg.FishLockSpot = true
S.Cfg.FishLockSpotCF = { x = pos.X, y = pos.Y, z = pos.Z, lx = look.X, lz = look.Z }
AutoFish.shoreSpot = CFrame.lookAt(pos, pos + look)
AutoFish.aim = nil
S.save()
return true, string.format("ล็อคจุดยืนตกปลาแล้ว (%d, %d, %d)", math.floor(pos.X + 0.5), math.floor(pos.Y + 0.5), math.floor(pos.Z + 0.5))
end
local afWaterRC = RaycastParams.new()
afWaterRC.FilterType = Enum.RaycastFilterType.Exclude
afWaterRC.IgnoreWater = false
local lastWalkWaterAt = 0
local function afNearCroc(pos, maxDist)
if S.Travel and S.Travel.findNearestCroc then
local cp = S.Travel.findNearestCroc(pos, maxDist)
return cp
end
return nil
end
local function afWalkNearWater()
local now = os.clock()
if now - lastWalkWaterAt < 2.2 then return false end
lastWalkWaterAt = now
local ch, hr = S.char(), S.hrp()
if not ch or not hr then return false end
local lockedCF = AutoFish.getLockedCFrame()
if lockedCF then
local dist = (hr.Position - lockedCF.Position).Magnitude
if dist > 1.8 then
AutoFish.status = "เดินกลับจุดล็อคตกปลา..."
S.VUI.setStatus("ตกปลา: " .. AutoFish.status)
if dist <= 75 then
S.Travel.walkTo(lockedCF.Position, 1.3, function() return not S.alive or not S.Cfg.AutoFish or S.Cfg.FishBoat or S.State.buyingFood end, 12)
else
S.Travel.goTo(lockedCF.Position, 2.8, "จุดล็อคตกปลา", function() return not S.alive or not S.Cfg.AutoFish or S.Cfg.FishBoat or S.State.buyingFood end, { dismountAtGoal = true })
end
if S.Travel.isMounted and S.Travel.isMounted() then pcall(S.Travel.dismountHorse) end
hr = S.hrp()
end
if hr then
pcall(function()
hr.AssemblyLinearVelocity = Vector3.zero
local fl = Vector3.new(lockedCF.LookVector.X, 0, lockedCF.LookVector.Z)
if fl.Magnitude > 0.05 and hr.CFrame.LookVector:Dot(fl.Unit) < 0.94 then
hr.CFrame = CFrame.lookAt(hr.Position, hr.Position + fl.Unit)
end
end)
AutoFish.shoreSpot = lockedCF
end
AutoFish.aim = nil
return true
end
if AutoFish.shoreSpot and (hr.Position - AutoFish.shoreSpot.Position).Magnitude > 3.0 and (hr.Position - AutoFish.shoreSpot.Position).Magnitude <= 140 then
local sp = AutoFish.shoreSpot
AutoFish.status = "เดินกลับเข้าจุดริมน้ำ..."
S.VUI.setStatus("ตกปลา: " .. AutoFish.status)
if (hr.Position - sp.Position).Magnitude <= 75 then
S.Travel.walkTo(sp.Position, 2.2, function() return not S.alive or not S.Cfg.AutoFish or S.Cfg.FishBoat end, 12)
else
S.Travel.goTo(sp.Position, 3.0, "จุดตกปลาริมน้ำ", function() return not S.alive or not S.Cfg.AutoFish or S.Cfg.FishBoat end, { dismountAtGoal = true })
end
if S.Travel.isMounted and S.Travel.isMounted() then pcall(S.Travel.dismountHorse) end
hr = S.hrp()
if hr and sp.LookVector.Magnitude > 0.05 then
local fl = Vector3.new(sp.LookVector.X, 0, sp.LookVector.Z)
if fl.Magnitude > 0.05 then pcall(function() hr.CFrame = CFrame.lookAt(hr.Position, hr.Position + fl.Unit) end) end
end
if afPickAim() then return true end
end
local pb = workspace:FindFirstChild("PlayerBoats")
afWaterRC.FilterDescendantsInstances = pb and { ch, pb } or { ch }
local o = hr.Position
for rad = 8, 112, 8 do
for a = 0, 340, 20 do
if not S.alive or not S.Cfg.AutoFish or S.Cfg.FishBoat then return false end
local d = Vector3.new(math.cos(math.rad(a)), 0, math.sin(math.rad(a)))
local q = o + d * rad
local hit = workspace:Raycast(Vector3.new(q.X, o.Y + 28, q.Z), Vector3.new(0, -70, 0), afWaterRC)
local isW = hit and ((hit.Material == Enum.Material.Water and hit.Instance:IsA("Terrain")) or CollectionService:HasTag(hit.Instance, "FishingWater"))
if isW then
for backDist = 6, math.min(28, rad - 2), 4 do
local candXZ = Vector3.new(hit.Position.X, o.Y, hit.Position.Z) - d * backDist
local gHit = workspace:Raycast(Vector3.new(candXZ.X, o.Y + 24, candXZ.Z), Vector3.new(0, -60, 0), afWaterRC)
if gHit and gHit.Material ~= Enum.Material.Water and not CollectionService:HasTag(gHit.Instance, "FishingWater") and gHit.Normal.Y >= 0.55 then
local standPos = gHit.Position + Vector3.new(0, 3, 0)
if (not afNearCroc(standPos, 56)) and (afLands(standPos, d, 0.55, ch) or afLands(standPos, d, 0.35, ch) or afLands(standPos, d, 0.80, ch)) then
AutoFish.status = "เดินไปใกล้ริมน้ำ..."
S.VUI.setStatus("ตกปลา: เดินไปริมน้ำ...")
if (hr.Position - standPos).Magnitude <= 75 then
S.Travel.walkTo(standPos, 2.5, function() return not S.alive or not S.Cfg.AutoFish or S.Cfg.FishBoat end, 14)
else
S.Travel.goTo(standPos, 3.0, "เดินไปริมน้ำ", function() return not S.alive or not S.Cfg.AutoFish or S.Cfg.FishBoat end, { dismountAtGoal = true })
end
if S.Travel.isMounted and S.Travel.isMounted() then pcall(S.Travel.dismountHorse) end
hr = S.hrp()
if hr then
pcall(function() hr.CFrame = CFrame.lookAt(hr.Position, hr.Position + d) end)
AutoFish.shoreSpot = hr.CFrame
end
AutoFish.aim = nil
return true
end
end
end
end
end
end
return false
end
function AutoFish.step(isBoat)
if not ensureFishRemotes() then AutoFish.status = "รอเชื่อมระบบตกปลา..."; return end
if S.State.buyingFood then
if AutoFish.holding then afHold(false) end
AutoFish.status = "กำลังไปซื้อข้าว/น้ำ..."
return
end
if not isBoat then
local hrC, humC = S.hrp(), S.hum()
local crocPos = hrC and afNearCroc(hrC.Position, 46)
if crocPos then
afHold(false)
if AutoFish.ev == "Waiting" or AutoFish.ev == "Cast" or AutoFish.ev == "CastSent" or AutoFish.ev == "Bite" or AutoFish.ev == "Reel" then
afSendAct("Cancel", nil, nil)
AutoFish.ev, AutoFish.evT = "Idle", os.clock()
end
AutoFish.status = "พบจระเข้ใกล้ตัว — ถอยหลบ..."
S.VUI.setStatus("ตกปลา: " .. AutoFish.status)
local away = Vector3.new(hrC.Position.X - crocPos.X, 0, hrC.Position.Z - crocPos.Z)
local dirU = away.Magnitude > 0.5 and away.Unit or Vector3.new(0, 0, 1)
if humC then
pcall(function()
if type(S.setCharSprint) == "function" then S.setCharSprint(true) end
humC.Jump = true
humC:MoveTo(hrC.Position + dirU * 26)
end)
end
AutoFish.shoreSpot = nil
AutoFish.aim = nil
return
end
end
local now = os.clock()
local ev, age = AutoFish.ev, now - AutoFish.evT
if ev == "Bite" then
local biteDelay = AutoFish.biteDelay or (0.42 + math.random() * 0.68)
AutoFish.biteDelay = biteDelay
if not AutoFish.hooked and age >= biteDelay then
AutoFish.hooked = true
AutoFish.biteDelay = nil
AutoFish.status = "ปลากัด! กำลังดึง"
afHold(true)
elseif age > 3.5 then
AutoFish.biteDelay = nil
AutoFish.ev, AutoFish.evT = "Idle", now
end
return
elseif ev == "Reel" then
AutoFish.status = "เล่นมินิเกม"
if age > 55 then
afSendAct("Cancel", nil, nil)
afHold(false)
AutoFish.ev, AutoFish.evT = "Idle", now
end
return
elseif ev == "Cast" or ev == "Waiting" or ev == "CastSent" then
AutoFish.status = "รอปลากัด"
if ev == "CastSent" and age > 7.5 then AutoFish.ev, AutoFish.evT = "Idle", now; return end
if age > 45 then
afSendAct("Cancel", nil, nil)
AutoFish.ev, AutoFish.evT = "Idle", now
end
return
end
if not isBoat and not S.Cfg.AutoFishCast then AutoFish.status = "รอเหวี่ยงเอง"; return end
if not AutoFish.nextWaitT then
local baseW = (ev == "Caught") and (2.6 + math.random() * 1.9) or (2.0 + math.random() * 1.3)
if (AutoFish.castCount or 0) > 0 and AutoFish.castCount >= (AutoFish.nextMicroBreakAt or 18) then
baseW = baseW + 4.5 + math.random() * 5.0
AutoFish.castCount = 0
AutoFish.nextMicroBreakAt = math.random(14, 26)
end
AutoFish.nextWaitT = baseW
end
if age < AutoFish.nextWaitT or now - AutoFish.lastCastT < 2.2 then
if AutoFish.status == "ปิด" then AutoFish.status = "เตรียมเหวี่ยงเบ็ด..." end
return
end
local rod = afEquip()
if not rod then AutoFish.status = "ไม่ได้ถือเบ็ด (หยิบเบ็ดก่อน)"; AutoFish.lastCastT = now - 0.8; return end
local lockedCF = (not isBoat) and AutoFish.getLockedCFrame() or nil
local hrNow = S.hrp()
if lockedCF and hrNow then
if (hrNow.Position - lockedCF.Position).Magnitude > 2.4 then
afWalkNearWater()
return
end
local fl = Vector3.new(lockedCF.LookVector.X, 0, lockedCF.LookVector.Z)
if fl.Magnitude > 0.05 and hrNow.CFrame.LookVector:Dot(fl.Unit) < 0.94 then
pcall(function() hrNow.CFrame = CFrame.lookAt(hrNow.Position, hrNow.Position + fl.Unit) end)
end
end
if AutoFish.noWater >= 3 then
AutoFish.aim = nil
AutoFish.noWater = 0
if not isBoat then afWalkNearWater(); return end
end
local dir, pow = afPickAimWithJitter()
if not dir and not isBoat then
afWalkNearWater()
dir, pow = afPickAimWithJitter()
end
if not dir then AutoFish.status = "ไม่มีน้ำในระยะ (ยืนใกล้ริมน้ำ)"; AutoFish.lastCastT = now - 0.8; return end
local ch = lp.Character
local hr = ch and ch:FindFirstChild("HumanoidRootPart")
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
if hr and not (hum and hum.Sit) then
local castFlat = Vector3.new(dir.X, 0, dir.Z)
if castFlat.Magnitude > 0.05 then
local curFlat = Vector3.new(hr.CFrame.LookVector.X, 0, hr.CFrame.LookVector.Z)
if curFlat.Magnitude < 0.05 or curFlat.Unit:Dot(castFlat.Unit) < 0.96 then
pcall(function() hr.CFrame = CFrame.lookAt(hr.Position, hr.Position + castFlat.Unit) end)
end
end
end
AutoFish.status = "เล็งและเตรียมเหวี่ยง..."
task.wait(0.18 + math.random() * 0.16)
if not S.alive or (not S.Cfg.AutoFish and not S.Cfg.FishBoat) then return end
if AutoFish.ev == "Bite" or AutoFish.ev == "Reel" or AutoFish.ev == "Waiting" or AutoFish.ev == "Cast" then return end
ch = lp.Character
hr = ch and ch:FindFirstChild("HumanoidRootPart")
if not isBoat and hr then
if lockedCF then
AutoFish.shoreSpot = lockedCF
else
AutoFish.shoreSpot = CFrame.lookAt(hr.Position, hr.Position + Vector3.new(dir.X, 0, dir.Z))
end
end
if hr and not afLands(hr.Position, dir, pow, ch) then
local fallbackDir, fallbackPow = afPickAim()
if fallbackDir and afLands(hr.Position, fallbackDir, fallbackPow, ch) then
dir, pow = fallbackDir, fallbackPow
elseif AutoFish.aimPow then
pow = AutoFish.aimPow
end
end
local castNow = os.clock()
AutoFish.lastCastT = castNow
AutoFish.castCount = (AutoFish.castCount or 0) + 1
AutoFish.nextWaitT = nil
AutoFish.status = "เหวี่ยงเบ็ด"
afSendAct("Cast", { dir = dir, power = pow }, nil)
AutoFish.ev, AutoFish.evT = "CastSent", castNow
end
end)()
;(function()
local Fish = S.Fish
local AutoFish = Fish.auto
local FishSell = Fish.sell
local FB = Fish.boat
local FishActRem = S.R.FishAct or (ReplicatedStorage:FindFirstChild("Fishing") and ReplicatedStorage.Fishing:FindFirstChild("Remotes") and ReplicatedStorage.Fishing.Remotes:FindFirstChild("Action"))
FB.status = "ปิด"
FB.cycles = 0
FB.running = false
FB.NPC = Vector3.new(-98, 6, 1316)
FB.STAND = Vector3.new(-60.25, 8.05, 4990.97)
FB.FACE = Vector3.new(1, 0, 0)
FB.DOCK = Vector3.new(-52, 0, 5000)
FB.VIA = { Vector3.new(-100, 0, 1430), Vector3.new(-70, 0, 1545), Vector3.new(-45, 0, 1750) }
FB.spot = FB.STAND
FB.defaultSpot = FB.STAND
FB.uiLbl = nil
FB.S = nil
FB.rp = RaycastParams.new(); FB.rp.FilterType = Enum.RaycastFilterType.Exclude; FB.rp.IgnoreWater = false
FB.wrp = RaycastParams.new(); FB.wrp.FilterType = Enum.RaycastFilterType.Exclude; FB.wrp.IgnoreWater = false
function FB.on() return S.Cfg.FishBoat and S.alive end
function FB.set(s) FB.status = s; AutoFish.status = s; S.VUI.setStatus(s) end
function FB.nearestDock(pos)
local p = pos or (S.hrp() and S.hrp().Position) or FB.NPC
local d1 = Vector3.new(-98, 6, 1316)
local d2 = Vector3.new(370, 8, 11760)
if (p - d2).Magnitude < (p - d1).Magnitude then
return { dock = d2, launch = Vector3.new(370, 1.1, 11776), water = FB.DOCK }
end
return { dock = d1, launch = Vector3.new(-96, 1.1, 1332.5), water = FB.DOCK }
end
function FB.getSpot()
local s = S.Cfg.FishBoatCustom
if type(s) == "table" and tonumber(s.sx) and tonumber(s.dx) then
return Vector3.new(s.sx, s.sy, s.sz), Vector3.new(s.dx, 0, s.dz), Vector3.new(s.fx or 1, 0, s.fz or 0)
end
return FB.STAND, FB.DOCK, FB.FACE
end
local function getMyBoat()
local pb = workspace:FindFirstChild("PlayerBoats")
if pb then
local direct = pb:FindFirstChild("Boat_" .. lp.UserId)
if direct then return direct end
end
for _, m in ipairs(CollectionService:GetTagged("PlayerBoat")) do
if m:GetAttribute("OwnerUserId") == lp.UserId then return m end
end
return nil
end
FB.getMyBoat = getMyBoat
function FB.seated(b)
local h = S.hum()
b = b or getMyBoat()
return (h and b and h.SeatPart and h.SeatPart:IsDescendantOf(b)) and true or false
end
function FB.bagFull()
if Fish.requestBagSync then Fish.requestBagSync() end
local _, sellable, used, cap = FishSell.count()
local sellLimit = S.Cfg.FishSellAuto and math.clamp(tonumber(S.Cfg.FishSellAt) or 45, 1, cap) or cap
return (used >= cap) or (S.Cfg.FishSellAuto and sellable >= sellLimit), used, cap
end
function FB.water(p, wy)
local r = workspace:Raycast(Vector3.new(p.X, wy + 60, p.Z), Vector3.new(0, -70, 0), FB.rp)
return r ~= nil and r.Material == Enum.Material.Water and math.abs(r.Position.Y - wy) < 1.5
end
function FB.waterY(x, z)
FB.wrp.FilterDescendantsInstances = { S.char(), getMyBoat() }
local r = workspace:Raycast(Vector3.new(x, 300, z), Vector3.new(0, -600, 0), FB.wrp)
if r and r.Material == Enum.Material.Water then return r.Position.Y end
return nil
end
function FB.clear(pos, dir, dmax, wy)
local o = Vector3.new(pos.X, wy + 2.5, pos.Z)
local hit = workspace:Raycast(o, dir * dmax, FB.rp)
local lim = hit and (hit.Position - o).Magnitude or dmax
local side = Vector3.new(-dir.Z, 0, dir.X) * 4
for d = 6, lim, 6 do
local p = o + dir * d
if not (FB.water(p, wy) and FB.water(p + side, wy) and FB.water(p - side, wy)) then return d - 6 end
end
return lim
end
function FB.mid(p, d, wy, maxW)
local n = Vector3.new(-d.Z, 0, d.X)
local function edge(sg)
for w = 6, maxW, 6 do
if not FB.water(p + n * (w * sg), wy) then return w - 3 end
end
return nil
end
if not FB.water(p, wy) then return nil end
local l, r = edge(1), edge(-1)
if not (l and r) then return nil end
return p + n * ((l - r) / 2), l + r
end
local activeBoatThrot, activeBoatSteer = nil, nil
local hookedBoatRead = setmetatable({}, { __mode = "k" })
local function ensureBoatReadHook()
local fnHook = typeof(hookfunction) == "function" and hookfunction or nil
local fnConns = Exec.getconnections or (typeof(getconnections) == "function" and getconnections or nil)
if not fnHook or not fnConns or type(debug) ~= "table" or type(debug.getupvalues) ~= "function" then
return false
end
local okC, conns = pcall(fnConns, RunService.PreSimulation)
if not okC or type(conns) ~= "table" then return false end
for _, c in ipairs(conns) do
local fn = c and c.Function
if type(fn) == "function" then
local okU, uvs = pcall(debug.getupvalues, fn)
if okU and type(uvs) == "table" then
local isBoat, readFn = false, nil
for _, v in pairs(uvs) do
if type(v) == "table" and rawget(v, "throttle") ~= nil and rawget(v, "steer") ~= nil then
isBoat = true
elseif type(v) == "function" and debug.info then
local okI, nm = pcall(debug.info, v, "n")
if okI and nm == "readInput" then readFn = v end
end
end
if not readFn and isBoat and type(uvs[6]) == "function" then readFn = uvs[6] end
if isBoat and readFn then
if not hookedBoatRead[readFn] then
local origRead
local okH, resH = pcall(fnHook, readFn, function(...)
if S.alive and activeBoatThrot ~= nil then
return activeBoatThrot, activeBoatSteer or 0
end
return origRead(...)
end)
if not okH or typeof(resH) ~= "function" then return false end
origRead = resH
hookedBoatRead[readFn] = true
end
return true
end
end
end
end
return false
end
function FB.ctl()
if FB.S then return FB.S end
pcall(function()
local ps = lp:FindFirstChild("PlayerScripts")
local bc = ps and ps:FindFirstChild("BoatClient")
local mc = bc and bc:FindFirstChild("MobileControls")
if mc then FB.S = require(mc).state end
end)
return FB.S
end
function FB.keys(f, b, l, r)
local st = FB.ctl()
if st then st.forward, st.back, st.left, st.right = f or false, b or false, l or false, r or false end
if not f and not b and not l and not r then
activeBoatThrot, activeBoatSteer = nil, nil
else
ensureBoatReadHook()
activeBoatThrot = f and 1 or (b and -1 or 0)
activeBoatSteer = r and 1 or (l and -1 or 0)
end
end
function FB.row(target, stop, timeout, brake)
local b = getMyBoat()
if not b then return false end
local hull = b:FindFirstChild("Hull") or b.PrimaryPart
if not hull then return false end
FB.rp.FilterDescendantsInstances = { S.char(), workspace:FindFirstChild("PlayerBoats") }
local wy = tonumber(b:GetAttribute("WaterY")) or 0
local t0, lastP, lastCheck, stuckN = os.clock(), hull.Position, os.clock(), 0
local ok = false
local aimDir, planAt = nil, 0
local prevLook, prevT, yawRate = nil, os.clock(), 0
local front = 40
while FB.on() and FB.seated(b) and os.clock() - t0 < (timeout or 300) do
local now = os.clock()
local pos = hull.Position
local toT = Vector3.new(target.X - pos.X, 0, target.Z - pos.Z)
if toT.Magnitude <= (stop or 8) then ok = true; break end
local tdir = toT.Unit
local lk = hull.CFrame.LookVector
local look = Vector3.new(lk.X, 0, lk.Z)
look = look.Magnitude < 0.01 and Vector3.new(0, 0, 1) or look.Unit
if now - planAt > 0.3 or not aimDir then
planAt = now
local base = math.atan2(tdir.Z, tdir.X)
local best, bestS, bestC = tdir, -1e9, 0
local reach = math.min(140, toT.Magnitude)
for da = -170, 170, 10 do
local a = base + math.rad(da)
local d = Vector3.new(math.cos(a), 0, math.sin(a))
local c = FB.clear(pos, d, 140, wy)
local sc = math.min(c, reach) / 140 * 2 + d:Dot(tdir) * 0.9 + d:Dot(look) * 0.35
if c < 18 and c < reach then sc = sc - 5 end
if sc > bestS then best, bestS, bestC = d, sc, c end
end
aimDir = best
if toT.Magnitude > 120 and bestC > 40 then
local L = math.min(70, bestC * 0.7)
local m = FB.mid(pos + best * L, best, wy, 220)
if m then
local v = Vector3.new(m.X - pos.X, 0, m.Z - pos.Z)
if v.Magnitude > 10 then
local d2 = v.Unit
if FB.clear(pos, d2, math.min(v.Magnitude, 90), wy) >= math.min(v.Magnitude, 90) - 6 then aimDir = d2 end
end
end
end
front = FB.clear(pos, look, 40, wy)
end
local dt = now - prevT
if prevLook and dt > 0 then
local w = math.atan2(prevLook.Z * look.X - prevLook.X * look.Z, prevLook:Dot(look)) / dt
yawRate = yawRate + (w - yawRate) * math.min(1, dt * 8)
end
prevLook, prevT = look, now
local err = math.atan2(look.Z * aimDir.X - look.X * aimDir.Z, look:Dot(aimDir))
local ang = math.deg(math.abs(err))
local pe = math.deg(err - yawRate * 0.5)
local left, right = false, false
if math.abs(pe) > 2.5 then
local duty = math.clamp(math.abs(pe) / 20, 0.2, 1)
if (now % 0.25) / 0.25 < duty then
if pe > 0 then left = true else right = true end
end
end
local spd = hull.AssemblyLinearVelocity:Dot(look)
local lim = brake and math.max(8, toT.Magnitude * 0.45) or 1e9
local fwd = (front > 14 or ang < 50) and spd < lim
FB.keys(fwd, (front <= 8 and ang >= 50) or spd > lim + 4, left, right)
if now - lastCheck > 3 then
if (pos - lastP).Magnitude < 6 then
stuckN = stuckN + 1
FB.keys(false, true, stuckN % 2 == 0, stuckN % 2 == 1)
task.wait(1.2)
aimDir = nil
if stuckN > 8 then break end
end
lastP, lastCheck = hull.Position, os.clock()
end
task.wait(0.05)
end
FB.keys()
return ok
end
function FB.boardBoat(boat)
if not boat or not boat.Parent then return false end
local seat = boat:FindFirstChild("BoatSeat", true)
local h, r = S.hum(), S.hrp()
if not h or not r or not seat then return false end
if h.SeatPart == seat and boat:GetAttribute("DriverUserId") == lp.UserId then return true end
S.unequipTool()
local bp = boat:FindFirstChild("BoatBoardPrompt", true)
local bPos = (bp and bp.Parent and bp.Parent:IsA("Attachment") and bp.Parent.WorldPosition)
or (bp and bp.Parent and bp.Parent:IsA("BasePart") and bp.Parent.Position)
or boat:GetPivot().Position
if (r.Position - bPos).Magnitude > 22 then
local dk = FB.nearestDock(bPos)
S.Travel.goTo(dk.dock, 8, "เดินไปขึ้นเรือ", nil, { dismountAtGoal = true })
end
for _ = 1, 3 do
if not S.alive or not boat.Parent then break end
bPos = (bp and bp.Parent and bp.Parent:IsA("Attachment") and bp.Parent.WorldPosition) or boat:GetPivot().Position
h:MoveTo(bPos)
local tW = tick()
while S.alive and tick() - tW < 3.0 do
r = S.hrp()
if not r or (r.Position - bPos).Magnitude <= 10 then break end
task.wait(0.08)
end
if bp and bp.Enabled then Exec.triggerPrompt(bp) end
for _ = 1, 18 do
task.wait(0.1)
if h.SeatPart == seat and boat:GetAttribute("DriverUserId") == lp.UserId then return true end
end
end
return h.SeatPart == seat
end
function FB.tweenHorseToSpot()
local stand, _, face = FB.getSpot()
if FB.seated() then
FB.exitCleanly()
end
S.unequipTool()
task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(stand, 5) end) end)
FB.set("ทวีนม้าไปจุดตกปลา...")
local ok = S.Travel.tweenTo(stand, 4, "จุดตกปลา (ทวีนม้า)", function() return not FB.on() end, {
dismountAtGoal = true,
forceHorseTween = true,
})
if not FB.on() then return false end
if S.Travel.isMounted() then S.Travel.dismountHorse() end
local r = S.hrp()
if r and (r.Position - stand).Magnitude > 3.5 then
FB.set("เดินเข้าจุดยืนตก")
S.Travel.walkTo(stand, 2, function() return not FB.on() end, 15)
r = S.hrp()
end
if not r or (r.Position - stand).Magnitude > 14 then return ok == true end
AutoFish.release()
pcall(function()
r.AssemblyLinearVelocity = Vector3.zero
r.AssemblyAngularVelocity = Vector3.zero
if face and face.Magnitude > 0.05 then
r.CFrame = CFrame.lookAt(r.Position, r.Position + face)
end
end)
return true
end
function FB.ensureBoat()
local boat = getMyBoat()
local r = S.hrp()
if boat and boat.Parent and r and (boat:GetPivot().Position - r.Position).Magnitude < 150 then
return boat
end
local dk = FB.nearestDock()
local shopPos = dk.dock
FB.set("ไปท่าเรือเรียกเรือ...")
if not S.Travel.goTo(shopPos, 8, "คนขายเรือ", nil, { dismountAtGoal = true }) then return nil end
if lp:GetAttribute("BoatOwned") == false then
S.VUI.notify("ยังไม่มีเรือ — ซื้อเรือที่คนขายเรือก่อน", 4)
S.Cfg.FishBoat = false
S.VUI.refreshAll()
return nil
end
local prompt = nil
for _, d in ipairs(workspace:GetDescendants()) do
if d:IsA("ProximityPrompt") and d.Name == "BoatShopPrompt" and d.Parent and d.Parent:IsA("BasePart") then
if (d.Parent.Position - shopPos).Magnitude < 40 then prompt = d; break end
end
end
if prompt then
FB.set("เรียกเรือ")
Exec.triggerPrompt(prompt)
for _ = 1, 25 do
task.wait(0.2)
boat = getMyBoat()
if boat and boat:FindFirstChild("Hull") then break end
end
end
return boat
end
function FB.toSpot(resume)
local stand, dock, face = FB.getSpot()
local b = getMyBoat()
if not b then return false end
if not resume and FB.on() then
FB.set("พายเรือออกจากท่า")
FB.keys(false, true); task.wait(2.2); FB.keys()
end
if FB.on() then
for _, v in ipairs(FB.VIA) do
b = getMyBoat()
local bHull = b and b:FindFirstChild("Hull")
local hz = bHull and bHull.Position.Z or 0
if hz < v.Z - 20 and (v - dock).Magnitude < 3000 and FB.on() then
FB.set("พายเรือออกจากอ่าวท่าเรือ")
FB.row(v, 45, 90)
end
end
FB.set("พายเรือไปจุดตกปลา")
if not FB.row(dock, 8, 300, true) then return false end
end
b = getMyBoat()
local stopHull = b and b:FindFirstChild("Hull")
if stopHull then
pcall(function()
stopHull.AssemblyLinearVelocity = Vector3.zero
stopHull.AssemblyAngularVelocity = Vector3.zero
end)
end
FB.keys()
task.wait(0.25)
FB.set("ลงเรือ")
local bs = ReplicatedStorage:FindFirstChild("BoatSystem")
local ba = bs and bs:FindFirstChild("Remotes") and bs.Remotes:FindFirstChild("BoatAction")
if ba then pcall(function() ba:FireServer("Exit") end) end
for _ = 1, 20 do if not FB.seated() then break end; task.wait(0.1) end
if FB.seated() then
local h = S.hum()
if h then pcall(function() h.Sit = false end) end
task.wait(0.4)
end
task.wait(0.35)
FB.set("เดินไปจุดยืนตก")
S.Travel.walkTo(stand, 2, function() return not FB.on() end)
local r = S.hrp()
if r and (r.Position - stand).Magnitude > 6 and FB.on() then
S.Travel.goTo(stand, 2, "จุดยืนตก", function() return not FB.on() end)
r = S.hrp()
end
if not r or (r.Position - stand).Magnitude > 14 then return false end
AutoFish.release()
pcall(function()
r.AssemblyLinearVelocity = Vector3.zero
r.AssemblyAngularVelocity = Vector3.zero
r.CFrame = CFrame.lookAt(r.Position, r.Position + face)
end)
return true
end
function FB.backToStand()
local stand, _, face = FB.getSpot()
local r = S.hrp()
if not r or not FB.on() or FB.seated() or (r.Position - stand).Magnitude > 400 then return false end
FB.set("เดินกลับจุดยืนตก (ย่ามยังไม่เต็ม)")
S.Travel.walkTo(stand, 2, function() return not FB.on() end)
r = S.hrp()
if not FB.on() or not r or (r.Position - stand).Magnitude > 10 then return false end
pcall(function() r.CFrame = CFrame.lookAt(r.Position, r.Position + face) end)
return true
end
function FB.fish()
FB.set("ตกปลา (ล็อคจุด + รอย่ามเต็ม)")
AutoFish.release()
local stand, _, face = FB.getSpot()
local r0 = S.hrp()
if r0 then
pcall(function()
r0.AssemblyLinearVelocity = Vector3.zero
r0.AssemblyAngularVelocity = Vector3.zero
r0.CFrame = CFrame.lookAt(r0.Position, r0.Position + face)
end)
end
local lockConn
local lastBoatFaceAdj = 0
lockConn = RunService.Heartbeat:Connect(function()
if not FB.on() then
if lockConn then lockConn:Disconnect(); lockConn = nil end
return
end
local r, h = S.hrp(), S.hum()
if not r or not h or h.Health <= 0 then return end
pcall(function()
local d = (r.Position - stand).Magnitude
if d > 2.4 then
h:MoveTo(stand)
else
local nowT = os.clock()
local flatLook = Vector3.new(r.CFrame.LookVector.X, 0, r.CFrame.LookVector.Z)
local flatFace = Vector3.new(face.X, 0, face.Z)
if h.MoveDirection.Magnitude < 0.05 and flatFace.Magnitude > 0.05 and (flatLook.Magnitude < 0.05 or flatLook.Unit:Dot(flatFace.Unit) < 0.90) and (nowT - lastBoatFaceAdj) >= 0.75 then
lastBoatFaceAdj = nowT
h:Move(Vector3.zero, false)
r.AssemblyLinearVelocity = Vector3.zero
r.CFrame = CFrame.lookAt(r.Position, r.Position + flatFace.Unit)
end
end
end)
end)
if Fish.equipBestRod then pcall(Fish.equipBestRod) end
AutoFish.caught, AutoFish.lost, AutoFish.aim, AutoFish.noWater = 0, 0, nil, 0
AutoFish.ev, AutoFish.evT = "", os.clock() - 5
while FB.on() do
local full = FB.bagFull()
if full and AutoFish.ev ~= "Reel" and AutoFish.ev ~= "Bite" then break end
local r, h = S.hrp(), S.hum()
if not r or h == nil or h.Health <= 0 then break end
if (r.Position - stand).Magnitude > 25 then
AutoFish.release()
if AutoFish.ev == "Waiting" or AutoFish.ev == "Cast" or AutoFish.ev == "CastSent" then
if Fish.sendAct then Fish.sendAct("Cancel", nil, nil) end
end
if not FB.backToStand() then break end
if Fish.equipBestRod then pcall(Fish.equipBestRod) end
FB.set("ตกปลา (ล็อคจุด + รอย่ามเต็ม)")
AutoFish.aim, AutoFish.noWater = nil, 0
AutoFish.ev, AutoFish.evT = "", os.clock() - 5
end
pcall(AutoFish.step, true)
task.wait(0.12)
end
if lockConn then lockConn:Disconnect(); lockConn = nil end
AutoFish.release()
if AutoFish.ev == "Waiting" or AutoFish.ev == "Cast" or AutoFish.ev == "CastSent" then
if Fish.sendAct then Fish.sendAct("Cancel", nil, nil) end
end
end
function FB.exitCleanly()
FB.keys()
local boat = getMyBoat()
local r, h = S.hrp(), S.hum()
local dk = FB.nearestDock(r and r.Position)
if boat and boat.Parent and h and h.SeatPart then
local bs = ReplicatedStorage:FindFirstChild("BoatSystem")
local ba = bs and bs:FindFirstChild("Remotes") and bs.Remotes:FindFirstChild("BoatAction")
if ba then pcall(function() ba:FireServer("Exit") end) end
for _ = 1, 18 do
task.wait(0.1)
if not h.SeatPart then break end
end
if h.SeatPart then h.Jump = true; task.wait(0.25) end
r = S.hrp()
if r and (r.Position - dk.dock).Magnitude < 150 and (r.Position - dk.dock).Magnitude > 8 then
h:MoveTo(dk.dock)
local t0 = tick()
while S.alive and tick() - t0 < 2.5 do
local curR = S.hrp()
if not curR or (curR.Position - dk.dock).Magnitude <= 7 then break end
task.wait(0.1)
end
end
end
end
function FB.setSpot(pos)
if type(pos) == "table" and pos.sx then
S.Cfg.FishBoatSpot = true
S.Cfg.FishBoatCustom = pos
FB.spot = Vector3.new(pos.sx, pos.sy, pos.sz)
S.save()
return true, "ตั้งจุดตกปลาเรือแล้ว"
end
local r = S.hrp()
local p = pos or (r and r.Position)
if not p then return false, "ไม่พบตัวละคร" end
if FB.seated() or (S.hum() and S.hum().SeatPart) then
return false, "ลงจากเรือ/ม้าก่อน แล้วยืนบนฝั่งริมน้ำ"
end
FB.rp.FilterDescendantsInstances = { S.char(), workspace:FindFirstChild("PlayerBoats") }
local wy, best = 0, nil
for rad = 8, 70, 4 do
for a = 0, 350, 10 do
local d = Vector3.new(math.cos(math.rad(a)), 0, math.sin(math.rad(a)))
local q = p + d * rad
if FB.water(q, wy) and FB.water(q + d * 12, wy) then
best = { q = q, d = d }
break
end
end
if best then break end
end
if not best then
return false, "ไม่พบน้ำในระยะ 70 studs (ต้องยืนริมน้ำที่เรือเข้าถึง)"
end
local dock = best.q + best.d * 6
S.Cfg.FishBoatSpot = true
S.Cfg.FishBoatCustom = { sx = p.X, sy = p.Y, sz = p.Z, dx = dock.X, dz = dock.Z, fx = best.d.X, fz = best.d.Z }
FB.spot = p
S.save()
return true, string.format("ตั้งจุดตกปลาแล้ว (%d, %d) · เรือเทียบห่าง %d studs", p.X, p.Z, (dock - Vector3.new(p.X, 0, p.Z)).Magnitude)
end
function FB.cycle()
local myChar = lp.Character
local function died() return lp.Character ~= myChar end
if Fish.requestBagSync then Fish.requestBagSync() end
task.wait(0.6)
local full, used, cap = FB.bagFull()
if full then
local _, sellable = FishSell.count()
if sellable == 0 then
S.VUI.notify(string.format("ย่ามเต็ม %d/%d แต่ไม่มีปลาที่ตั้งให้ขาย — ปิดลูป", used, cap), 4)
S.Cfg.FishBoat = false
S.VUI.refreshAll()
return
end
FB.set("ไปขายปลา (" .. sellable .. " ตัว)")
local _, soldN = FishSell.trip(false)
if (soldN or 0) > 0 then FB.cycles = FB.cycles + 1 end
return
end
local stand = FB.getSpot()
local r = S.hrp()
if not r then return end
if S.Cfg.FishHorseTween == true then
if (r.Position - stand).Magnitude >= 25 then
if not FB.backToStand() then
if not FB.on() or died() then return end
if not FB.tweenHorseToSpot() then
FB.set("ทวีนม้าไปจุดตกปลาไม่สำเร็จ")
task.wait(1.5)
return
end
end
end
elseif FB.seated() then
FB.set("อยู่บนเรือ → ไปจุดตก")
if not FB.toSpot(true) then
FB.keys()
FB.backToStand()
end
elseif (r.Position - stand).Magnitude >= 25 then
if not FB.backToStand() then
if not FB.on() or died() then return end
local boat = FB.ensureBoat()
if not boat then FB.set("ยังไม่มีเรือ / ซื้อเรือที่ท่าเรือ"); task.wait(2); return end
if not FB.boardBoat(boat) then FB.set("ขึ้นเรือไม่สำเร็จ"); task.wait(1.5); return end
if not FB.toSpot(false) then
FB.keys()
FB.backToStand()
end
end
end
if not FB.on() or died() then return end
local luck = math.floor((tonumber(lp:GetAttribute("WaterZoneLuck")) or 0) * 100 + 0.5)
S.VUI.notify("ถึงจุดตกปลา · โชคโซนน้ำ +" .. luck .. "%", 3)
FB.fish()
if FB.on() and FB.bagFull() then
local _, soldN = FishSell.trip(false)
if (soldN or 0) > 0 then FB.cycles = FB.cycles + 1 end
end
end
S.spawnLoop(function()
if S.Cfg.AutoFish and not S.Cfg.FishBoat then
S.VUI.setStatus("ตกปลา: " .. tostring(AutoFish.status))
pcall(FishSell.autoCheck)
local okStep, errStep = pcall(AutoFish.step, false)
if not okStep then
warn("[REZERO HUB AutoFish Error]", errStep)
AutoFish.status = "ผิดพลาด: " .. tostring(errStep):sub(1, 48)
end
task.wait(0.12)
elseif S.Cfg.FishBoat and not FB.running then
FB.running = true
local ok, err = pcall(FB.cycle)
if not ok then FB.set("ผิดพลาด: " .. tostring(err)); task.wait(2.5) end
FB.keys()
FB.running = false
if not S.Cfg.FishBoat then AutoFish.release(); FB.set("ปิด") end
task.wait(0.3)
else
if not S.Cfg.AutoFish and not S.Cfg.FishBoat and AutoFish.holding then
AutoFish.release()
end
task.wait(0.35)
end
end)
end)()
;(function()
local Fish = S.Fish
local FishSell = Fish.sell
local Net = {
status = "ปิด",
casts = 0,
caught = 0,
lastGrade = "-",
netId = "",
throwing = false,
pullToken = 0,
}
Fish.net = Net
local NET_TIERS = { "CastNet_L3", "CastNet_L2", "CastNet_L1" }
local NET_COSTS = { CastNet_L1 = 1000, CastNet_L2 = 3000, CastNet_L3 = 10000 }
local netWaterRC = RaycastParams.new()
netWaterRC.FilterType = Enum.RaycastFilterType.Exclude
netWaterRC.IgnoreWater = false
local function findOwnedNet()
local c, bp = S.char(), lp:FindFirstChildOfClass("Backpack")
for _, nid in ipairs(NET_TIERS) do
if (c and c:FindFirstChild(nid)) or (bp and bp:FindFirstChild(nid)) then
return nid
end
if (tonumber(lp:GetAttribute("ThaiBagTool_" .. nid)) or 0) > 0 or S.bagCount("tool_" .. nid) > 0 then
return nid
end
end
return nil
end
local function isWaterHit(res)
if not res or not res.Instance then return false end
local okC, cfgMod = pcall(function() return require(ReplicatedStorage.FishingExpansion.Config) end)
if okC and cfgMod and type(cfgMod.IsWater) == "function" then
local okW, isW = pcall(cfgMod.IsWater, res)
if okW then return isW == true end
end
return res.Material == Enum.Material.Water or res.Instance:IsA("Terrain") and res.Material == Enum.Material.Water
end
local function findWaterCastTarget(hrp)
if not hrp then return nil end
local exc = { S.char(), workspace:FindFirstChild("PlayerBoats") }
netWaterRC.FilterDescendantsInstances = exc
local look = hrp.CFrame.LookVector
local bestPos, bestScore = nil, -1e9
for _, dist in ipairs({ 14, 11, 17, 20 }) do
for ang = 0, 330, 30 do
local rad = math.rad(ang)
local dir = Vector3.new(math.cos(rad), 0, math.sin(rad))
local probe = hrp.Position + dir * dist + Vector3.new(0, 22, 0)
local res = workspace:Raycast(probe, Vector3.new(0, -65, 0), netWaterRC)
if isWaterHit(res) then
local sc = dir.X * look.X + dir.Z * look.Z
if dist == 14 then sc = sc + 0.5 end
if sc > bestScore then
bestScore = sc
bestPos = res.Position
end
end
end
end
return bestPos
end
function Net.getSummary()
local readyIn = math.max(0, math.ceil((tonumber(lp:GetAttribute("NetReadyAt")) or 0) - workspace:GetServerTimeNow()))
local cdTxt = readyIn > 0 and (" · รอ " .. readyIn .. "s") or " · พร้อม"
return string.format("%s | หว่าน %d · ได้ %d (%s)%s", tostring(Net.status), Net.casts, Net.caught, tostring(Net.lastGrade), cdTxt)
end
if S.R.NetState and S.R.NetState:IsA("RemoteEvent") then
S.trackConn(S.R.NetState.OnClientEvent:Connect(function(kind, data)
local d = type(data) == "table" and data or {}
if kind == "Throwing" then
Net.throwing = true
elseif kind == "NoWater" or kind == "Idle" then
Net.throwing = false
Net.pullToken = Net.pullToken + 1
elseif kind == "Result" then
Net.throwing = false
Net.pullToken = Net.pullToken + 1
if type(d.fish) == "table" then Net.caught = Net.caught + #d.fish end
if d.gradeTh or d.grade then Net.lastGrade = tostring(d.gradeTh or d.grade) end
if S.Cfg.AutoCastNet then Net.status = "ดึงแหสำเร็จ (" .. tostring(Net.lastGrade) .. ")" end
elseif kind == "Minigame" then
Net.throwing = false
if S.Cfg.AutoCastNet or S.Cfg.AutoNetPull ~= false then
Net.pullToken = Net.pullToken + 1
local myTok = Net.pullToken
local gaps = type(d.gaps) == "table" and d.gaps or {}
local totalT = tonumber(d.leadIn) or 1.6
for _, g in ipairs(gaps) do totalT = totalT + (tonumber(g) or 0.7) end
local beatN = math.max(#gaps, 1)
Net.status = "กำลังดึงแห (Auto Perfect)..."
task.spawn(function()
local tStart = os.clock()
local endWait = totalT + 0.14 + math.random() * 0.14
while S.alive and Net.pullToken == myTok and os.clock() - tStart < endWait do
task.wait(0.05)
end
if S.alive and Net.pullToken == myTok and S.R.NetAct then
local hits = {}
for i = 1, beatN do
if math.random() < 0.85 then
hits[i] = math.floor((-0.068 + math.random() * 0.140) * 1000) / 1000
else
local sg = (math.random() < 0.5) and -1 or 1
local mag = 0.090 + math.random() * 0.065
hits[i] = math.floor((sg * mag) * 1000) / 1000
end
end
pcall(function() S.R.NetAct:FireServer("Result", { hits = hits }) end)
end
end)
end
end
end))
end
S.spawnLoop(function()
if not S.Cfg.AutoCastNet then
if Net.status ~= "ปิด" then Net.status = "ปิด" end
task.wait(0.4)
return
end
if S.Cfg.FishSellAuto then
pcall(FishSell.autoCheck)
if not S.Cfg.AutoCastNet then return end
end
local r, h = S.hrp(), S.hum()
if not r or not h or h.Health <= 0 then task.wait(0.5); return end
local netId = findOwnedNet()
if not netId then
if S.Cfg.AutoBuyGear then
local buyId = tostring(S.Cfg.BuyNetId or "CastNet_L3")
local keep = (tonumber(S.Cfg.MoneyKeepK) or 0) * 1000
if S.getMoney() - keep >= (NET_COSTS[buyId] or 10000) then
Net.status = "กำลังซื้อแห..."
S.VUI.setStatus("หว่านแห: กำลังไปซื้อแห")
S.Eco.buyNet(buyId)
netId = findOwnedNet()
end
end
if not netId then
Net.status = "ไม่มีแหในย่าม (ซื้อที่ร้านประมง)"
S.VUI.setStatus(Net.status)
task.wait(1.5)
return
end
end
Net.netId = netId
local lockedCF = Fish.auto and Fish.auto.getLockedCFrame and Fish.auto.getLockedCFrame() or nil
if lockedCF and (r.Position - lockedCF.Position).Magnitude > 4 then
Net.status = "เดินไปจุดล็อคตกปลา..."
S.VUI.setStatus(Net.status)
S.Travel.goTo(lockedCF.Position, 2.5, "จุดหว่านแห", function() return not S.Cfg.AutoCastNet end, { dismountAtGoal = true })
r = S.hrp()
end
local waterPos = r and findWaterCastTarget(r)
if not waterPos then
local shorePos = (lockedCF and lockedCF.Position) or Vector3.new(-300.2, 6, 229.4)
Net.status = "เดินไปริมน้ำ..."
S.VUI.setStatus("หว่านแห: เดินไปริมน้ำ")
if S.Travel.goTo(shorePos, 6, "ริมน้ำหว่านแห", function() return not S.Cfg.AutoCastNet end, { dismountAtGoal = true }) then
if S.Travel.isMounted() then S.Travel.dismountHorse() end
task.wait(0.35)
r = S.hrp()
waterPos = r and findWaterCastTarget(r)
end
end
if not waterPos or not S.Cfg.AutoCastNet then task.wait(0.6); return end
if S.Travel.isMounted() then S.Travel.dismountHorse() end
local readyIn = (tonumber(lp:GetAttribute("NetReadyAt")) or 0) - workspace:GetServerTimeNow()
if readyIn > 0 then
Net.status = string.format("รอคูลดาวน์แห %.0f วิ", math.ceil(readyIn))
S.VUI.setStatus("หว่านแห · " .. Net.status)
task.wait(math.min(readyIn, 0.5))
return
end
S.equipBagItem(netId)
task.wait(0.25)
waterPos = findWaterCastTarget(S.hrp()) or waterPos
r = S.hrp()
if r then
pcall(function() r.CFrame = CFrame.lookAt(r.Position, Vector3.new(waterPos.X, r.Position.Y, waterPos.Z)) end)
end
task.wait(0.15 + math.random() * 0.13)
if not S.alive or not S.Cfg.AutoCastNet then return end
r = S.hrp()
waterPos = (r and findWaterCastTarget(r)) or waterPos
if waterPos and S.R.NetAct then
Net.throwing = true
Net.casts = Net.casts + 1
Net.status = "กำลังหว่านแห (" .. netId .. ")..."
S.VUI.setStatus(Net.status)
pcall(function() S.R.NetAct:FireServer("Throw", { target = waterPos }) end)
local tW = os.clock()
while S.alive and S.Cfg.AutoCastNet and Net.throwing and os.clock() - tW < 5.0 do
task.wait(0.1)
end
task.wait(0.5)
else
task.wait(1.0)
end
end)
end)()
;(function()
local ORE_INFO = {
copper = { id = "copper", item = "ore_copper", lv = 1, red = false, val = 12 },
iron = { id = "iron", item = "ore_iron", lv = 1, red = false, val = 25 },
gold = { id = "gold", item = "ore_gold", lv = 1, red = false, val = 120 },
diamond = { id = "diamond", item = "ore_diamond", lv = 1, red = false, val = 600 },
emerald = { id = "emerald", item = "ore_emerald", lv = 1, red = false, val = 450 },
chad = { id = "chad", item = "ore_chad", lv = 4, red = true, val = 200 },
ruby = { id = "ruby", item = "ore_ruby", lv = 6, red = true, val = 900 },
sapphire = { id = "sapphire", item = "ore_sapphire", lv = 7, red = true, val = 1200 },
leklai = { id = "leklai", item = "ore_leklai", lv = 8, red = true, val = 3500 },
nagagem = { id = "nagagem", item = "ore_nagagem", lv = 10, red = true, val = 9000 },
}
S.ORE_INFO = ORE_INFO
local function getOreKey(node)
if not node then return nil end
local ok = tostring(node:GetAttribute("OreId") or node:GetAttribute("OreKey") or node:GetAttribute("OreType") or node.Name):lower()
ok = ok:gsub("^ore_", ""):gsub("_node$", ""):gsub("%d+$", "")
for k in pairs(ORE_INFO) do
if ok == k or ok:find(k, 1, true) then return k end
end
local n = node.Name:lower()
if n:find("naga") or n:find("พญานาค") then return "nagagem"
elseif n:find("leklai") or n:find("เหล็กไหล") then return "leklai"
elseif n:find("sapphire") or n:find("ไพลิน") then return "sapphire"
elseif n:find("ruby") or n:find("ทับทิม") then return "ruby"
elseif n:find("chad") or n:find("ชาด") then return "chad"
elseif n:find("emerald") or n:find("มรกต") then return "emerald"
elseif n:find("diamond") or n:find("เพชร") then return "diamond"
elseif n:find("gold") or n:find("ทองคำ") then return "gold"
elseif n:find("iron") or n:find("เหล็ก") then return "iron"
elseif n:find("copper") or n:find("ทองแดง") then return "copper"
end
return nil
end
local function nodePos(inst)
if not inst then return nil end
if inst:IsA("Attachment") then return inst.WorldPosition end
if inst:IsA("BasePart") then return inst.Position end
if inst:IsA("Model") then
local ok, piv = pcall(function() return inst:GetPivot().Position end)
if ok and piv then return piv end
local p = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
if p then return p.Position end
end
return nil
end
local function distToNode(node, pos)
if node:IsA("Model") then
local ok, cf, sz = pcall(node.GetBoundingBox, node)
if ok and cf and sz then
local o = cf:PointToObjectSpace(pos)
local h = sz * 0.5
local c = Vector3.new(math.clamp(o.X, -h.X, h.X), math.clamp(o.Y, -h.Y, h.Y), math.clamp(o.Z, -h.Z, h.Z))
return (o - c).Magnitude, cf.Position
end
end
local p = nodePos(node)
return p and (p - pos).Magnitude or math.huge, p
end
local function hasOtherPlayerNear(pos, rad)
if not S.Cfg.AvoidPlayers then return false end
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= lp and pl.Character then
local pr = pl.Character:FindFirstChild("HumanoidRootPart")
if pr and (pr.Position - pos).Magnitude <= (rad or 35) then return true end
end
end
return false
end
local mineStats = { swings = 0, mined = 0, lastMoveAt = tick(), lastPos = nil }
local mineBad = setmetatable({}, { __mode = "k" })
S.MineStats = mineStats
local function isInMiningCave(pos)
return S.Travel and S.Travel.isInsideMiningCaveFloor and S.Travel.isInsideMiningCaveFloor(pos)
or (pos and pos.Y < 32 and pos.X <= -970 and pos.X >= -1460 and pos.Z <= -840 and pos.Z >= -1260)
end
local function isInRedCliffArea(pos)
return pos.X <= -5060 and pos.X >= -5900 and pos.Z <= -3350 and pos.Z >= -4000
end
local function isInRedCliffCave(pos)
return isInRedCliffArea(pos) and pos.X < -5465 and pos.Y < 275
end
local RED_CAVE_PORTAL = Vector3.new(-5452, 221, -3614)
local RED_CAVE_TUNNEL = Vector3.new(-5495, 221, -3614)
local function climbOutRedCliffPit(destHint)
if S.Travel and S.Travel.isMounted and S.Travel.isMounted() then pcall(S.Travel.dismountHorse) end
local r, h = S.hrp(), S.hum()
if not r or not h or h.Health <= 0 then return false end
pcall(function()
h:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
if h.JumpPower < 45 then h.JumpPower = 50 end
if h.JumpHeight < 6 then h.JumpHeight = 7.2 end
end)
if type(S.setCharSprint) == "function" then pcall(S.setCharSprint, true) end
local rcPit = RaycastParams.new()
rcPit.FilterType = Enum.RaycastFilterType.Exclude
rcPit.RespectCanCollide = true
rcPit.IgnoreWater = true
rcPit.FilterDescendantsInstances = S.char() and { S.char() } or {}
local startY = r.Position.Y
local goalRef = destHint or (isInRedCliffCave(r.Position) and RED_CAVE_TUNNEL or Vector3.new(-5330, 220, -3690))
local hintDir = Vector3.new(goalRef.X - r.Position.X, 0, goalRef.Z - r.Position.Z)
local hintU = hintDir.Magnitude > 0.5 and hintDir.Unit or Vector3.zero
S.VUI.setStatus("ผาแดง: กำลังหาทางปีนออกจากหลุม...")
local rimCands = {}
if destHint and destHint.Y >= startY + 1.5 then
table.insert(rimCands, { pt = destHint, sc = 999 })
end
for _, radDist in ipairs({ 16, 26, 38, 52 }) do
for deg = 0, 330, 30 do
local ang = math.rad(deg)
local dv = Vector3.new(math.cos(ang), 0, math.sin(ang))
local probe = r.Position + dv * radDist
local hit = workspace:Raycast(Vector3.new(probe.X, startY + 34, probe.Z), Vector3.new(0, -48, 0), rcPit)
if hit and hit.Normal.Y >= 0.62 and hit.Position.Y >= startY + 2.0 and hit.Position.Y <= startY + 28 then
local clearHead = not workspace:Raycast(hit.Position + Vector3.new(0, 2.5, 0), Vector3.new(0, 6, 0), rcPit)
if clearHead then
local gainY = hit.Position.Y - startY
local align = (hintU.Magnitude > 0.5) and dv:Dot(hintU) * 4 or 0
table.insert(rimCands, { pt = hit.Position + Vector3.new(0, 2.5, 0), sc = gainY * 1.5 + hit.Normal.Y * 5 + align })
end
end
end
end
table.sort(rimCands, function(a, b) return a.sc > b.sc end)
for ci = 1, math.min(#rimCands, 5) do
local candPt = rimCands[ci].pt
local path = PathfindingService:CreatePath({ AgentRadius = 2.0, AgentHeight = 5.0, AgentCanJump = true, WaypointSpacing = 5 })
local okP = pcall(function() path:ComputeAsync(r.Position, candPt) end)
if okP and path.Status == Enum.PathStatus.Success then
local pwps = path:GetWaypoints()
if #pwps >= 2 then
local tPath = tick()
for wi = 2, #pwps do
if not S.alive or not S.Cfg.Mine or tick() - tPath > 6.5 then break end
local wp = pwps[wi]
if wp.Action == Enum.PathWaypointAction.Jump then pcall(function() h.Jump = true end) end
pcall(function() h:MoveTo(wp.Position) end)
local wt = tick()
while S.alive and S.Cfg.Mine and tick() - wt < 1.8 do
r = S.hrp()
if not r then break end
if (Vector3.new(r.Position.X - wp.Position.X, 0, r.Position.Z - wp.Position.Z).Magnitude <= 4.5 and math.abs(r.Position.Y - wp.Position.Y) < 6) then
break
end
if wp.Position.Y > r.Position.Y + 1.0 then
pcall(function() h.Jump = true end)
end
task.wait(0.06)
end
end
r = S.hrp()
if r and r.Position.Y >= startY + 2.2 then return true end
end
end
end
for stepAttempt = 1, 3 do
r, h = S.hrp(), S.hum()
if not r or not h or not S.Cfg.Mine then break end
local curY = r.Position.Y
local stepPt, stepSc = nil, -math.huge
for _, radDist in ipairs({ 6, 10, 15, 21 }) do
for deg = 0, 330, 30 do
local ang = math.rad(deg)
local dv = Vector3.new(math.cos(ang), 0, math.sin(ang))
local probe = r.Position + dv * radDist
local hit = workspace:Raycast(Vector3.new(probe.X, curY + 12, probe.Z), Vector3.new(0, -18, 0), rcPit)
if hit and hit.Normal.Y >= 0.56 and hit.Position.Y >= curY + 1.0 and hit.Position.Y <= curY + 5.8 then
if not workspace:Raycast(hit.Position + Vector3.new(0, 2.5, 0), Vector3.new(0, 6, 0), rcPit) then
local sc = (hit.Position.Y - curY) * 2.5 + dv:Dot(hintU) * 3.0
if sc > stepSc then stepSc = sc; stepPt = hit.Position + Vector3.new(0, 2.5, 0) end
end
end
end
end
if not stepPt then break end
local tS, lastJ = tick(), 0
while S.alive and S.Cfg.Mine and tick() - tS < 2.0 do
r, h = S.hrp(), S.hum()
if not r or not h then break end
if r.Position.Y >= curY + 2.0 and (Vector3.new(r.Position.X - stepPt.X, 0, r.Position.Z - stepPt.Z).Magnitude <= 5) then break end
pcall(function() h:MoveTo(stepPt) end)
if tick() - lastJ >= 0.30 then lastJ = tick(); pcall(function() h.Jump = true end) end
task.wait(0.06)
end
end
r = S.hrp()
if r and r.Position.Y >= startY + 2.2 then return true end
if #rimCands > 0 then
local safeRim = rimCands[1].pt
for _ = 1, 18 do
r, h = S.hrp(), S.hum()
if not r or not h or not S.Cfg.Mine or r.Position.Y >= safeRim.Y - 0.5 then break end
local dXZ = Vector3.new(safeRim.X - r.Position.X, 0, safeRim.Z - r.Position.Z)
local stepXZ = dXZ.Magnitude > 0.5 and dXZ.Unit * math.min(2.2, dXZ.Magnitude) or Vector3.zero
local nextP = Vector3.new(r.Position.X + stepXZ.X, math.min(safeRim.Y + 0.5, r.Position.Y + 1.4), r.Position.Z + stepXZ.Z)
pcall(function()
r.AssemblyLinearVelocity = Vector3.zero
r.CFrame = CFrame.new(nextP) * CFrame.lookAt(Vector3.zero, (dXZ.Magnitude > 0.2 and dXZ.Unit or r.CFrame.LookVector)).Rotation
end)
task.wait(0.10)
end
end
r = S.hrp()
return (r and r.Position.Y > startY + 1.5) == true
end
local function pickSafeOreStand(orePos, fromPos, isCave)
local rc = RaycastParams.new()
rc.FilterType = Enum.RaycastFilterType.Exclude
rc.RespectCanCollide = true
rc.IgnoreWater = true
rc.FilterDescendantsInstances = S.char() and { S.char() } or {}
local away = Vector3.new(fromPos.X - orePos.X, 0, fromPos.Z - orePos.Z)
local baseAng = away.Magnitude > 0.1 and math.atan2(away.Z, away.X) or 0
local distOff = isCave and 2.5 or 2.8
for _, deg in ipairs({ 0, 45, -45, 90, -90, 135, -135, 180 }) do
local ang = baseAng + math.rad(deg)
local cand = orePos + Vector3.new(math.cos(ang) * distOff, 0, math.sin(ang) * distOff)
local hit = workspace:Raycast(Vector3.new(cand.X, orePos.Y + 6, cand.Z), Vector3.new(0, -18, 0), rc)
if hit and math.abs(hit.Position.Y - orePos.Y) <= 8 then
return Vector3.new(cand.X, hit.Position.Y + 2.5, cand.Z)
end
end
return orePos + Vector3.new(math.cos(baseAng) * distOff, 1.5, math.sin(baseAng) * distOff)
end
local function findMineNodes()
local list = {}
local isRed = (S.Cfg.MineSite == "redcliff")
local myLv = S.bestPickLevel()
local candidates = {}
for _, tag in ipairs({ "MiningOre", "OreNode", "MiningNode", "RedCliffOre" }) do
for _, obj in ipairs(CollectionService:GetTagged(tag)) do
candidates[obj] = true
end
end
if next(candidates) == nil then
for _, fName in ipairs({ "MiningOres", "OreNodes", "MiningNodes", "CaveOres", "RedCliffOres" }) do
local f = workspace:FindFirstChild(fName)
if f then
for _, ch in ipairs(f:GetChildren()) do candidates[ch] = true end
end
end
end
local ocOres = S.OreConfig and S.OreConfig.Ores
for node in pairs(candidates) do
if node.Parent and node:IsDescendantOf(workspace) and not (mineBad[node] and tick() < mineBad[node]) then
local hp = tonumber(node:GetAttribute("HP") or node:GetAttribute("Health"))
if not hp or hp > 0 then
local k = getOreKey(node)
local oc = (k and ocOres) and ocOres[k] or nil
local info = k and ORE_INFO[k]
if info and S.Cfg.Ores[k] == true and myLv >= ((oc and tonumber(oc.minPickaxe)) or info.lv) then
local p = nodePos(node)
if p then
local nodeIsRed = (oc and oc.region == "RedCliff") or info.red or (p - Vector3.new(-5244, 220, -3700)).Magnitude < 1400
local regionOk = isRed and nodeIsRed or (not nodeIsRed)
if isRed and regionOk then
local zone = tostring(node:GetAttribute("Zone") or ""):lower()
local nodeInRedCave = (p.X < -5465) or (node:GetAttribute("InCave") == true) or zone:find("deep") or zone:find("cave")
if S.Cfg.RedZone == "outside" and nodeInRedCave then regionOk = false end
if S.Cfg.RedZone == "inside" and not nodeInRedCave then regionOk = false end
end
if regionOk and not hasOtherPlayerNear(p, S.Cfg.AvoidRadius) then
local val = (oc and tonumber(oc.sellPrice or oc.price or oc.value)) or info.val
local mineT = (oc and tonumber(oc.mineTime)) or 0.9
table.insert(list, { node = node, key = k, val = val, mineTime = mineT, pos = p })
end
end
end
end
end
end
return list
end
local mineResetUsed = false
if _G.__XYZ_MINE_SEQ_JOB ~= game.JobId then
_G.__XYZ_MINE_SEQ_JOB = game.JobId
_G.__XYZ_MINE_SEQ = 0
end
local mineSwingSeq = tonumber(_G.__XYZ_MINE_SEQ) or 0
S.ModeFns.Mine = function()
if not S.Cfg.Mine then mineResetUsed = false; return end
if S.State.buyingFood or S.State.eating then
S.VUI.setStatus("กำลังกินข้าว/ซื้อเสบียง...")
task.wait(0.4)
return
end
local r = S.hrp()
if not r then return end
S.State.lastFarmPos = r.Position
if S.Cfg.PickTarget ~= 0 then pcall(S.buyTool, S.Cfg.PickTarget, true) end
if S.bagFull() then
if S.Cfg.ResetWhenFull and not mineResetUsed then
mineResetUsed = true
local h = S.hum()
if h and h.Health > 0 then
S.VUI.setStatus("ย่ามเต็ม: รีตัวกลับเมืองไปขายของ...")
h.Health = 0
local tDead = tick()
while S.alive and S.Cfg.Mine and tick() - tDead < 9 do
task.wait(0.25)
local nh = S.hum()
local nr = S.hrp()
if nh and nr and nh.Health > 0 and (nr.Position - r.Position).Magnitude > 25 then
break
end
end
task.wait(0.6)
end
if S.alive and S.Cfg.Mine then
S.doSell(false)
end
if S.bagFull() then
S.VUI.notify("ย่ามยังเต็ม (อาจตั้งไม่ขายแร่ไว้) — หยุดรีตัวซ้ำชั่วคราว", 4)
task.wait(2.5)
end
elseif S.Cfg.SellWhenFull then
local sold = S.doSell(false)
if S.bagFull() and (sold or 0) == 0 then
S.VUI.notify("ย่ามเต็มและไม่มีของที่ขายได้", 3)
task.wait(2.5)
end
else
S.VUI.setStatus("ย่ามเต็ม (รอผู้เล่นขายเอง)")
task.wait(2)
end
return
end
mineResetUsed = false
if S.Cfg.AutoForge then pcall(S.Eco.tryForgePickaxe, false) end
local isRed = (S.Cfg.MineSite == "redcliff")
if (not isRed) and (isInMiningCave(r.Position) or (S.Travel.isInMiningCavePos and S.Travel.isInMiningCavePos(r.Position))) and S.Travel.isMounted() then
S.Travel.dismountHorse()
elseif isRed and isInRedCliffArea(r.Position) and S.Travel.isMounted() then
S.Travel.dismountHorse()
end
local siteHome = isRed and ((S.Cfg.RedZone == "inside") and RED_CAVE_TUNNEL or Vector3.new(-5330, 220, -3690)) or Vector3.new(-900, 33, -800)
local nodes = findMineNodes()
if #nodes == 0 then
if (not isRed) and isInMiningCave(r.Position) then
S.VUI.setStatus("กำลังรอแร่เกิดในถ้ำ...")
task.wait(0.8)
elseif (not isRed) then
if S.Travel.isMounted() then S.Travel.dismountHorse() end
if (r.Position - siteHome).Magnitude > 55 then
S.VUI.setStatus("เดินทางไปหน้าถ้ำแร่...")
S.Travel.goTo(siteHome, 14, "หน้าถ้ำแร่", function() return not S.Cfg.Mine end, { dismountAtGoal = true })
end
r = S.hrp()
if not r or not S.Cfg.Mine then return end
if not isInMiningCave(r.Position) then
if (r.Position - siteHome).Magnitude > 95 then return end
if S.Travel.isMounted() then S.Travel.dismountHorse() end
S.VUI.setStatus("เดินเข้าปากถ้ำแร่...")
S.Travel.walkTo(Vector3.new(-1035, 13, -905), 14, function() return not S.Cfg.Mine end, 35)
end
elseif isRed and isInRedCliffArea(r.Position) then
S.VUI.setStatus("กำลังรอแร่เกิดในผาแดง...")
task.wait(0.8)
elseif isRed then
if S.Travel.isMounted() then S.Travel.dismountHorse() end
local redOutsideRoad = Vector3.new(-5010, 222, -3640)
if (r.Position - redOutsideRoad).Magnitude > 75 then
S.VUI.setStatus("เดินทางไปหน้าเหมืองผาแดง...")
S.Travel.goTo(redOutsideRoad, 14, "หน้าเหมืองผาแดง", function() return not S.Cfg.Mine end, { dismountAtGoal = true })
end
r = S.hrp()
if not r or not S.Cfg.Mine then return end
if not isInRedCliffArea(r.Position) then
if (r.Position - redOutsideRoad).Magnitude > 95 then return end
S.VUI.setStatus("เดินเข้าเหมืองผาแดง (เลี่ยงจุดขึ้นเกวียน)...")
S.Travel.walkTo(Vector3.new(-5135, 220, -3640), 10, function() return not S.Cfg.Mine end, 24)
S.Travel.walkTo(Vector3.new(-5244, 220, -3750), 10, function() return not S.Cfg.Mine end, 24)
end
else
S.VUI.setStatus("กำลังรอแร่เกิด...")
task.wait(0.8)
end
return
end
table.sort(nodes, function(a, b)
local da = (a.pos - r.Position).Magnitude
local db = (b.pos - r.Position).Magnitude
if S.Cfg.MineRareFirst and a.val ~= b.val then
return a.val > b.val
end
return da < db
end)
local pickIdx = 1
if S.Cfg.MineNaturalPick and #nodes > 1 then
local topK = math.min(3, #nodes)
if S.Cfg.MineRareFirst then
local maxSame = 1
for i = 2, topK do
if nodes[i].val == nodes[1].val and (nodes[i].pos - nodes[1].pos).Magnitude < 25 then
maxSame = i
else
break
end
end
if maxSame > 1 then pickIdx = math.random(1, maxSame) end
elseif (nodes[topK].pos - nodes[1].pos).Magnitude < 25 then
pickIdx = math.random(1, topK)
end
end
local target = nodes[pickIdx]
S.VUI.setStatus("ขุดแร่: " .. tostring(target.key) .. string.format(" (%.0f m)", (target.pos - r.Position).Magnitude))
local _, pickTool = S.bestPickLevel()
S.equipBagItem(pickTool)
local reachDist = distToNode(target.node, r.Position)
if reachDist > 4.4 then
if S.Cfg.MineAutoSprint ~= false and type(S.setCharSprint) == "function" then
pcall(S.setCharSprint, true)
end
local standPos = pickSafeOreStand(target.pos, r.Position, (not isRed) or isInRedCliffCave(target.pos))
if not isRed then
local outsidePos = Vector3.new(-900, 33, -800)
if not isInMiningCave(r.Position) and (r.Position - outsidePos).Magnitude > 55 then
S.VUI.setStatus("เดินทางไปหน้าถ้ำแร่...")
S.Travel.goTo(outsidePos, 14, "หน้าถ้ำแร่", function() return not S.Cfg.Mine end, { dismountAtGoal = true })
r = S.hrp()
if not r or not S.Cfg.Mine then return end
end
if S.Travel.isMounted() then S.Travel.dismountHorse() end
if not isInMiningCave(r.Position) then
if (r.Position - outsidePos).Magnitude > 95 then return end
S.VUI.setStatus("เดินเข้าปากถ้ำแร่...")
S.Travel.walkTo(Vector3.new(-1012, 17, -893), 12, function() return not S.Cfg.Mine end, 32)
if not S.Cfg.Mine then return end
end
if S.Travel.isMounted() then S.Travel.dismountHorse() end
local walkedOk = S.Travel.walkTo(standPos, 2.2, function() return not S.Cfg.Mine end, 45)
if not walkedOk then
local rChk = S.hrp()
if not rChk or distToNode(target.node, rChk.Position) > 5.8 then
mineBad[target.node] = tick() + 12
return
end
end
else
if S.Travel.isMounted() then S.Travel.dismountHorse() end
local redOutsideRoad = Vector3.new(-5010, 222, -3640)
if not isInRedCliffArea(r.Position) and (r.Position - redOutsideRoad).Magnitude > 75 then
S.VUI.setStatus("เดินทางไปหน้าเหมืองผาแดง...")
S.Travel.goTo(redOutsideRoad, 14, "หน้าเหมืองผาแดง", function() return not S.Cfg.Mine end, { dismountAtGoal = true })
r = S.hrp()
if not r or not S.Cfg.Mine then return end
end
if S.Travel.isMounted() then S.Travel.dismountHorse() end
if not isInRedCliffArea(r.Position) then
if (r.Position - redOutsideRoad).Magnitude > 95 then return end
S.VUI.setStatus("เดินเข้าเหมืองผาแดง (เลี่ยงจุดขึ้นเกวียน)...")
S.Travel.walkTo(Vector3.new(-5135, 220, -3640), 10, function() return not S.Cfg.Mine end, 24)
S.Travel.walkTo(Vector3.new(-5244, 220, -3750), 10, function() return not S.Cfg.Mine end, 24)
r = S.hrp()
if not r or not S.Cfg.Mine then return end
end
if S.Travel.isMounted() then S.Travel.dismountHorse() end
local meInRC = isInRedCliffCave(r.Position)
local tgtInRC = isInRedCliffCave(target.pos)
if r.Position.Y < math.min(target.pos.Y - 2.2, meInRC and 208 or 217.5) then
climbOutRedCliffPit(standPos)
r = S.hrp()
if not r or not S.Cfg.Mine then return end
end
meInRC = isInRedCliffCave(r.Position)
if meInRC ~= tgtInRC then
if not meInRC and tgtInRC then
S.VUI.setStatus("ผาแดง: เดินเข้าอุโมงค์ถ้ำ...")
S.Travel.walkTo(RED_CAVE_PORTAL, 9, function() return not S.Cfg.Mine end, 22)
S.Travel.walkTo(RED_CAVE_TUNNEL, 9, function() return not S.Cfg.Mine end, 18)
else
S.VUI.setStatus("ผาแดง: ปีนออกนอกถ้ำ...")
if r.Position.Y < 210 or r.Position.X < -5545 then
climbOutRedCliffPit(Vector3.new(-5545, 210, -3615))
S.Travel.walkTo(Vector3.new(-5545, 210, -3615), 9, function() return not S.Cfg.Mine end, 16)
end
S.Travel.walkTo(RED_CAVE_TUNNEL, 9, function() return not S.Cfg.Mine end, 18)
S.Travel.walkTo(RED_CAVE_PORTAL, 9, function() return not S.Cfg.Mine end, 16)
end
r = S.hrp()
if not r or not S.Cfg.Mine then return end
end
local walkedOk = S.Travel.walkTo(standPos, 2.2, function() return not S.Cfg.Mine end, 24)
if not walkedOk then
local rChk = S.hrp()
if rChk and rChk.Position.Y < math.max(standPos.Y - 1.2, meInRC and 208 or 218.5) then
if climbOutRedCliffPit(standPos) then
walkedOk = S.Travel.walkTo(standPos, 2.2, function() return not S.Cfg.Mine end, 16)
rChk = S.hrp()
end
end
if not walkedOk and (not rChk or distToNode(target.node, rChk.Position) > 5.8) then
mineBad[target.node] = tick() + 12
return
end
end
end
end
r = S.hrp()
if not r or not S.Cfg.Mine or not target.node.Parent then return end
if distToNode(target.node, r.Position) > 5.2 then
local hN = S.hum()
if hN then
pcall(function() hN:MoveTo(pickSafeOreStand(target.pos, r.Position, true)) end)
task.wait(0.6)
end
r = S.hrp()
if not r or distToNode(target.node, r.Position) > 6.5 then
mineBad[target.node] = tick() + 12
return
end
end
if not S.R.Swing then S.R.Swing = S.rem("MiningSystem", "Remotes", "SwingRequest") end
local oreMineT = tonumber(target.mineTime) or 0.9
local tol = (S.OreConfig and S.OreConfig.Settings and tonumber(S.OreConfig.Settings.CooldownTolerance)) or 0.85
local minLegalCd = math.max(0.42, oreMineT * (tol + 0.08))
local baseCd = S.Cfg.FastMineAnim and minLegalCd or (oreMineT + 0.04)
local speedMul = math.clamp((tonumber(S.Cfg.MineSpeedPct) or 100) / 100, 0.5, 1.1)
local cd = math.max(minLegalCd, baseCd / speedMul)
local tNodeStart = tick()
local stallSwings = 0
while S.alive and S.Cfg.Mine and target.node.Parent and tick() - tNodeStart < 65 do
local hp = tonumber(target.node:GetAttribute("HP") or target.node:GetAttribute("Health"))
if hp and hp <= 0 then break end
r = S.hrp()
if not r or distToNode(target.node, r.Position) > 6.6 then break end
local ch = S.char()
local held = ch and ch:FindFirstChildOfClass("Tool")
if not held or (held:GetAttribute("IsPickaxe") ~= true and not held.Name:find("Pickaxe", 1, true)) then
S.equipBagItem(pickTool)
task.wait(0.08)
end
local lookTgt = Vector3.new(target.pos.X, r.Position.Y, target.pos.Z)
if (lookTgt - r.Position).Magnitude > 0.15 then
local look = CFrame.lookAt(r.Position, lookTgt)
r.CFrame = S.Cfg.MineSmoothTurn and r.CFrame:Lerp(look, 0.85) or look
end
if S.R.Swing then
mineSwingSeq = math.max(mineSwingSeq + 1, (tonumber(_G.__XYZ_MINE_SEQ) or 0) + 1)
_G.__XYZ_MINE_SEQ = mineSwingSeq
pcall(function() S.R.Swing:FireServer(target.node, mineSwingSeq) end)
mineStats.swings = mineStats.swings + 1
end
local jit = (tonumber(S.Cfg.MineJitterMs) or 80) / 1000
task.wait(cd + (S.Cfg.MineRandomBreak and math.random() * jit or 0))
local newHp = tonumber(target.node:GetAttribute("HP") or target.node:GetAttribute("Health"))
if hp and newHp then
if newHp < hp then
stallSwings = 0
else
stallSwings = stallSwings + 1
if stallSwings == 2 then
local hC = S.hum()
if hC then pcall(function() hC:MoveTo(pickSafeOreStand(target.pos, r.Position, true)) end) end
elseif stallSwings >= 6 then
mineBad[target.node] = tick() + 12
break
end
end
end
end
mineStats.mined = mineStats.mined + 1
local nd = (tonumber(S.Cfg.MineNodeDelayMs) or 280) / 1000
if nd > 0 then task.wait(nd * 0.45) end
end
local woodCheck, woodDeny, woodRes, woodDone = nil, nil, nil, false
if S.R.WoodEvt and S.R.WoodEvt:IsA("RemoteEvent") then
S.trackConn(S.R.WoodEvt.OnClientEvent:Connect(function(kind, data)
if kind == "check" and type(data) == "table" then
woodCheck = data
woodDeny = nil
elseif kind == "result" and type(data) == "table" then
woodCheck = nil
woodRes = data
if tonumber(data.progress) and tonumber(data.need) and tonumber(data.progress) >= tonumber(data.need) then
woodDone = true
end
elseif kind == "reward" then
woodCheck = nil
woodDone = true
elseif kind == "deny" then
woodCheck = nil
woodDeny = type(data) == "table" and tostring(data.reason or "deny") or "deny"
elseif kind == "stop" or kind == "done" then
woodCheck = nil
woodDone = true
end
end))
end
local woodBad = setmetatable({}, { __mode = "k" })
local woodActSeq = 0
S.ModeFns.Wood = function()
if not S.Cfg.Wood then return end
local r = S.hrp()
if not r then return end
if not S.hasTool("Axe") and not S.ensureTool("Axe", 500) then
S.VUI.setStatus("ตัดไม้: ไม่มีขวาน (ซื้อที่ร้านชำ)")
task.wait(2)
return
end
local bestTree, bestD = nil, math.huge
for _, t in ipairs(CollectionService:GetTagged("PineTree")) do
if t.Parent and t:IsDescendantOf(workspace) and (t:GetAttribute("Chopped") ~= true) and not (woodBad[t] and tick() < woodBad[t]) then
local p = nodePos(t)
if p and not hasOtherPlayerNear(p, S.Cfg.AvoidRadius) then
local d = (p - r.Position).Magnitude
if d < bestD then bestD = d; bestTree = t end
end
end
end
if not bestTree then
S.Travel.goTo(Vector3.new(679, 5, 483), 15, "ป่าสน")
task.wait(0.8)
return
end
local tp = nodePos(bestTree)
local away = Vector3.new(r.Position.X - tp.X, 0, r.Position.Z - tp.Z)
away = away.Magnitude > 0.1 and away.Unit or Vector3.new(0, 0, 1)
local standXZ = tp + away * 3.8
local standY = S.Travel.groundY(standXZ, tp.Y, tp.Y, true)
local standPos = Vector3.new(standXZ.X, standY + 3, standXZ.Z)
S.Travel.goTo(standPos, 1.8, "ต้นสน", function() return not S.Cfg.Wood end, { dismountAtGoal = true })
if S.Travel.isMounted() then S.Travel.dismountHorse() end
r = S.hrp()
if not r or not S.Cfg.Wood or not bestTree.Parent then return end
if Vector3.new(tp.X - r.Position.X, 0, tp.Z - r.Position.Z).Magnitude > 6.2 then
S.Travel.walkTo(standPos, 1.4, function() return not S.Cfg.Wood end)
r = S.hrp()
if not r then return end
end
S.equipBagItem("Axe")
task.wait(0.15)
local woodAim0 = Vector3.new(tp.X, r.Position.Y, tp.Z)
if (woodAim0 - r.Position).Magnitude > 0.1 then
r.CFrame = CFrame.lookAt(r.Position, woodAim0)
end
task.wait(0.12)
S.VUI.setStatus("ตัดไม้: กำลังตัดต้นสน...")
if S.R.WoodReq then
woodDone = false
for _ = 1, 8 do
if not S.alive or not S.Cfg.Wood or woodDone or not bestTree.Parent or bestTree:GetAttribute("Chopped") == true then break end
woodCheck, woodDeny, woodRes = nil, nil, nil
r = S.hrp()
if r then
local woodAim = Vector3.new(tp.X, r.Position.Y, tp.Z)
if (woodAim - r.Position).Magnitude > 0.1 then
r.CFrame = CFrame.lookAt(r.Position, woodAim)
end
end
S.equipBagItem("Axe")
woodActSeq = woodActSeq + 1
pcall(function() S.R.WoodReq:FireServer("start", bestTree, woodActSeq) end)
local wT = 0
while not woodCheck and not woodDeny and not woodDone and wT < 1.2 and S.alive and S.Cfg.Wood do
task.wait(0.03); wT = wT + 0.03
end
if woodDeny then
local reason = woodDeny
woodDeny = nil
if reason == "felled" or reason == "dead" or reason == "badtree" or reason == "busy" then
woodBad[bestTree] = tick() + 18
break
elseif reason == "full" then
break
elseif reason == "far" then
S.Travel.walkTo(tp, 3.8, function() return not S.Cfg.Wood end)
elseif reason == "facing" then
r = S.hrp()
if r then
local faceAim = Vector3.new(tp.X, r.Position.Y, tp.Z)
if (faceAim - r.Position).Magnitude > 0.1 then
r.CFrame = CFrame.lookAt(r.Position, faceAim)
end
end
task.wait(0.15)
else
task.wait(0.25)
end
elseif woodCheck then
local ck = woodCheck
woodCheck = nil
local dir = tonumber(ck.dir) or 1
local spd = math.max(tonumber(ck.speed) or 180, 30)
local startAng = (tonumber(ck.start) or 0) % 360
local zone = (tonumber(ck.zone) or 0) % 360
local delta = dir >= 0 and ((zone - startAng) % 360) or ((startAng - zone) % 360)
local tau = delta / spd
local okPing, pingMs = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
local pingHalf = okPing and type(pingMs) == "number" and (pingMs / 2000) or 0.04
local lead = (tonumber(S.Cfg.WoodLead) or 0) / 1000
local jit = ((math.random() - 0.5) * 2 * (tonumber(S.Cfg.WoodJitterMs) or 35)) / 1000
if tau <= (tonumber(ck.duration) or 5) + 0.5 then
local targetT = (tonumber(ck.t0) or workspace:GetServerTimeNow()) + tau - pingHalf - lead + jit
while S.alive and S.Cfg.Wood and not woodDone and workspace:GetServerTimeNow() < targetT do
task.wait()
end
if S.alive and S.Cfg.Wood and not woodDone then
woodActSeq = woodActSeq + 1
pcall(function() S.R.WoodReq:FireServer("press", workspace:GetServerTimeNow(), woodActSeq) end)
end
end
local rT = 0
while not woodRes and not woodDone and rT < 1.2 and S.alive and S.Cfg.Wood do
task.wait(0.03); rT = rT + 0.03
end
task.wait(0.75)
else
task.wait(0.35)
end
end
end
task.wait((tonumber(S.Cfg.WoodDelayMs) or 400) / 1000)
end
S.ModeFns.Rice = function()
if not S.Cfg.Rice then return end
if S.bagFull() and S.Cfg.SellWhenFull then S.doSell(false); return end
local r = S.hrp()
if not r then return end
local plotsFolder = workspace:FindFirstChild("RiceFarm_1800") and workspace.RiceFarm_1800:FindFirstChild("Plots")
if not plotsFolder then
S.Travel.goTo(Vector3.new(-1032, 10, -220), 20, "นาข้าว")
task.wait(1)
return
end
local function plotPos(pl)
local cx, cz = pl:GetAttribute("CenterX"), pl:GetAttribute("CenterZ")
if type(cx) == "number" and type(cz) == "number" then
return Vector3.new(cx, 12, cz)
end
local p = nodePos(pl)
return (p and p.Magnitude > 5) and p or Vector3.new(-1032, 10, -220)
end
local function findMyPlot()
for _, pl in ipairs(plotsFolder:GetChildren()) do
if (pl:GetAttribute("Owner") or pl:GetAttribute("OwnerUserId")) == lp.UserId then return pl end
end
return nil
end
local function granaryPos()
local st = workspace:FindFirstChild("RiceFarm_1800") and workspace.RiceFarm_1800:FindFirstChild("Stations")
if st then
for _, v in ipairs(st:GetChildren()) do
if v:GetAttribute("FarmStation") == "granary" then
return v:GetPivot().Position
end
end
end
return Vector3.new(-894.5, 12, -195)
end
local function buyRiceSeedsIfNeeded(minKeep)
if not S.Cfg.RiceBuySeeds or S.bagCount("rice_seed") > (minKeep or 0) then return end
local gp = granaryPos()
S.Travel.goTo(gp, 6, "ซื้อเมล็ดข้าว", function() return not S.Cfg.Rice end)
if S.R.RiceShop then
pcall(function() S.R.RiceShop:InvokeServer("buy", "rice_seed", tonumber(S.Cfg.SeedBuy) or 25) end)
end
S.refreshInv(true)
end
local myPlot = findMyPlot()
if not myPlot and S.Cfg.RiceClaim then
if S.R.RiceMenu then
S.VUI.setStatus("นาข้าว: โหลด/จองแปลงนา...")
pcall(function() S.R.RiceMenu:InvokeServer("load") end)
task.wait(0.45)
myPlot = findMyPlot()
if not myPlot then
pcall(function() S.R.RiceMenu:InvokeServer("claim") end)
task.wait(0.45)
myPlot = findMyPlot()
end
end
if not myPlot then
local freePlots = {}
for _, pl in ipairs(plotsFolder:GetChildren()) do
local own = pl:GetAttribute("Owner") or pl:GetAttribute("OwnerUserId")
if not own or own == 0 then
local pp = plotPos(pl)
table.insert(freePlots, { pl = pl, pos = pp, d = (pp - r.Position).Magnitude })
end
end
table.sort(freePlots, function(a, b) return a.d < b.d end)
for idxTry = 1, math.min(#freePlots, 5) do
local entry = freePlots[idxTry]
if not S.Cfg.Rice then break end
S.Travel.goTo(entry.pos, 10, "จองแปลงนา", function() return not S.Cfg.Rice end)
if S.R.RiceMenu then
pcall(function() S.R.RiceMenu:InvokeServer("load") end)
task.wait(0.3)
myPlot = findMyPlot()
if myPlot then break end
pcall(function() S.R.RiceMenu:InvokeServer("claim") end)
end
task.wait(0.45)
myPlot = findMyPlot()
if myPlot then break end
buyRiceSeedsIfNeeded(0)
local cellsF = entry.pl:FindFirstChild("Cells")
local firstC = cellsF and cellsF:GetChildren()[1]
local fIdx = firstC and (firstC:GetAttribute("CellIndex") or tonumber(firstC.Name:match("%d+")))
local fPid = entry.pl:GetAttribute("PlotId") or tonumber(entry.pl.Name:match("%d+")) or entry.pl.Name
if firstC and fIdx and S.R.RiceAct and S.bagCount("rice_seed") > 0 then
local fPos = nodePos(firstC)
if fPos then S.Travel.walkTo(fPos + Vector3.new(0, 2, 0), 3.5, function() return not S.Cfg.Rice end) end
pcall(function() S.R.RiceAct:FireServer("cell", fPid, fIdx, "plant") end)
task.wait(0.6)
myPlot = findMyPlot()
if myPlot then break end
end
end
end
end
if not myPlot then S.VUI.setStatus("นาข้าว: ยังไม่พบแปลงว่าง"); task.wait(1.5); return end
local pid = myPlot:GetAttribute("PlotId") or tonumber(myPlot.Name:match("%d+")) or myPlot.Name
buyRiceSeedsIfNeeded(2)
local ripeStage = (S.RiceConfig and S.RiceConfig.Stage and S.RiceConfig.Stage.RIPE) or 4
local emptyStage = (S.RiceConfig and S.RiceConfig.Stage and S.RiceConfig.Stage.EMPTY) or 0
local cellsList = {}
local cellsFolder = myPlot:FindFirstChild("Cells")
for _, cell in ipairs(cellsFolder and cellsFolder:GetChildren() or myPlot:GetDescendants()) do
local idx = cell:GetAttribute("CellIndex") or tonumber(cell.Name:match("%d+"))
local cp = nodePos(cell)
if idx and cp then table.insert(cellsList, { cell = cell, idx = idx, pos = cp }) end
end
if #cellsList > 1 then
local me = (S.hrp() and S.hrp().Position) or cellsList[1].pos
local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
for _, it in ipairs(cellsList) do
minX, maxX = math.min(minX, it.pos.X), math.max(maxX, it.pos.X)
minZ, maxZ = math.min(minZ, it.pos.Z), math.max(maxZ, it.pos.Z)
end
local xDown = math.abs(me.X - maxX) < math.abs(me.X - minX)
local zDown = math.abs(me.Z - maxZ) < math.abs(me.Z - minZ)
local function rowKey(it)
local row = math.floor((xDown and (maxX - it.pos.X) or (it.pos.X - minX)) / 3.5 + 0.5)
local along = zDown and (maxZ - it.pos.Z) or (it.pos.Z - minZ)
if math.floor(row / 2) % 2 == 1 then along = -along end
return row, along
end
table.sort(cellsList, function(a, b)
local ra, aa = rowKey(a)
local rb, ab = rowKey(b)
if ra ~= rb then return ra < rb end
return aa < ab
end)
end
local didRice = false
if S.Travel.isMounted() and (r.Position - Vector3.new(-1032, 10, -220)).Magnitude < 180 then
S.Travel.dismountHorse()
end
local function walkRiceCell(targetPos)
local curR, curH = S.hrp(), S.hum()
if not curR or not curH then return end
local flat = Vector3.new(targetPos.X - curR.Position.X, 0, targetPos.Z - curR.Position.Z).Magnitude
if flat <= 3.6 then return end
if flat > 55 then
S.Travel.goTo(targetPos, 4, "แปลงนา", function() return not S.Cfg.Rice end, { dismountAtGoal = true })
return
end
if S.Travel.isMounted() then S.Travel.dismountHorse() end
local t0, lastP, lastPT = tick(), curR.Position, tick()
curH:MoveTo(targetPos)
while S.alive and S.Cfg.Rice and tick() - t0 < 8 do
curR, curH = S.hrp(), S.hum()
if not curR or not curH or curH.Health <= 0 then break end
if Vector3.new(targetPos.X - curR.Position.X, 0, targetPos.Z - curR.Position.Z).Magnitude <= 3.6 then break end
if (curR.Position - lastP).Magnitude > 0.45 then
lastP = curR.Position; lastPT = tick()
elseif tick() - lastPT > 0.65 then
curH.Jump = true
curH:MoveTo(targetPos)
lastPT = tick()
end
task.wait(0.06)
end
end
for _, entry in ipairs(cellsList) do
if not S.Cfg.Rice then break end
local cell, idx, cp = entry.cell, entry.idx, entry.pos
local sNum = tonumber(cell:GetAttribute("S"))
local readyAttr = cell:GetAttribute("Ready") == true
local stStr = tostring(cell:GetAttribute("State") or cell:GetAttribute("Stage") or ""):lower()
local isRipe = readyAttr or (sNum ~= nil and sNum >= ripeStage) or stStr == "ready" or stStr == "ripe" or stStr == "grown"
local isEmpty = (sNum ~= nil and sNum == emptyStage) or (sNum == nil and (stStr == "" or stStr == "empty" or stStr == "none"))
if isRipe and S.Cfg.RiceHarvest then
S.VUI.setStatus("เกี่ยวข้าวช่อง " .. tostring(idx))
r = S.hrp()
if r and Vector3.new(cp.X - r.Position.X, 0, cp.Z - r.Position.Z).Magnitude > 4 then
S.Travel.goTo(cp + Vector3.new(0, 2, 0), 3.2, "เกี่ยวข้าว", function() return not S.Cfg.Rice end)
end
walkRiceCell(cp + Vector3.new(0, 1.5, 0))
if S.R.RiceAct then pcall(function() S.R.RiceAct:FireServer("cell", pid, idx, "harvest") end) end
didRice = true
task.wait(0.85 + (tonumber(S.Cfg.RiceDelayMs) or 250) / 1000)
sNum = tonumber(cell:GetAttribute("S"))
isEmpty = (sNum ~= nil and sNum == emptyStage)
end
if isEmpty and S.Cfg.RicePlant then
buyRiceSeedsIfNeeded(0)
if S.bagCount("rice_seed") > 0 then
S.VUI.setStatus("ปลูกข้าวช่อง " .. tostring(idx))
r = S.hrp()
if r and Vector3.new(cp.X - r.Position.X, 0, cp.Z - r.Position.Z).Magnitude > 4 then
S.Travel.goTo(cp + Vector3.new(0, 2, 0), 3.2, "ปลูกข้าว", function() return not S.Cfg.Rice end)
end
walkRiceCell(cp + Vector3.new(0, 1.5, 0))
if S.R.RiceAct then pcall(function() S.R.RiceAct:FireServer("cell", pid, idx, "plant") end) end
didRice = true
task.wait(0.85 + (tonumber(S.Cfg.RiceDelayMs) or 250) / 1000)
end
end
end
if not didRice then
S.VUI.setStatus("นาข้าว: รอข้าวโต...")
task.wait(1.5)
end
end
local trapData = { owned = 0, traps = {}, max = 5, synced = false }
S.TrapState = trapData
if S.R.TrapSync and S.R.TrapSync:IsA("RemoteEvent") then
S.trackConn(S.R.TrapSync.OnClientEvent:Connect(function(kind, d)
local tbl = (kind == "Sync" and type(d) == "table") and d or (type(kind) == "table" and kind or nil)
if tbl then
trapData.owned = tonumber(tbl.owned) or trapData.owned
trapData.max = tonumber(tbl.max) or trapData.max
if type(tbl.traps) == "table" then trapData.traps = tbl.traps end
trapData.synced = true
end
end))
if S.R.TrapAct then task.spawn(function() pcall(function() S.R.TrapAct:FireServer("Sync") end) end) end
end
function S.ModeFns.TrapOnce()
local r = S.hrp()
if not r then return false end
if S.R.TrapAct then pcall(function() S.R.TrapAct:FireServer("Sync") end); task.wait(0.3) end
local did = false
local srvNow = workspace:GetServerTimeNow()
for _, t in ipairs(trapData.traps or {}) do
if type(t) == "table" and t.id and (t.ready or (tonumber(t.readyAt) or math.huge) <= srvNow) then
local tp = typeof(t.pos) == "Vector3" and t.pos or Vector3.new(-301, 6, 225)
S.VUI.setStatus("ไซดักปลา: ไปเก็บปลา...")
S.Travel.goTo(tp, 9, "เก็บไซดักปลา")
if S.R.TrapAct then pcall(function() S.R.TrapAct:FireServer("Collect", { id = t.id }) end) end
did = true
task.wait(0.6)
if S.R.TrapAct then pcall(function() S.R.TrapAct:FireServer("Sync") end) end
end
end
local targetMax = math.min(tonumber(S.Cfg.BuyTrapQty) or 5, tonumber(trapData.max) or 5)
if #(trapData.traps or {}) < targetMax then
if (trapData.owned or 0) <= 0 and not S.hasTool("FishTrap") and S.Cfg.AutoBuyGear then
S.ensureTool("FishTrap", 100)
end
if (trapData.owned or 0) > 0 or S.hasTool("FishTrap") then
S.equipBagItem("FishTrap")
S.Travel.goTo(Vector3.new(-301, 6, 225), 10, "วางไซดักปลา")
r = S.hrp()
if r then
S.equipBagItem("FishTrap")
local placePos = r.Position + r.CFrame.LookVector * 7
local ch = S.char()
local ignore = ch and { ch } or {}
if S.TrapConfig and type(S.TrapConfig.CheckTrapSite) == "function" then
local foundSite = false
for _, rad in ipairs({ 6, 9, 12 }) do
for ang = 0, 330, 30 do
local cand = r.Position + Vector3.new(math.sin(math.rad(ang)), 0, math.cos(math.rad(ang))) * rad
local okC, valid, hitPos = pcall(S.TrapConfig.CheckTrapSite, cand, ignore)
if okC and valid then
local candPos = typeof(hitPos) == "Vector3" and hitPos or cand
local tooClose = false
for _, existing in ipairs(CollectionService:GetTagged("FishTrap")) do
local ep = nodePos(existing)
if ep and (ep - candPos).Magnitude < 5.5 then tooClose = true; break end
end
if not tooClose then
placePos = candPos
foundSite = true
break
end
end
end
if foundSite then break end
end
end
if S.R.TrapAct then pcall(function() S.R.TrapAct:FireServer("Place", { pos = placePos }) end) end
did = true
task.wait(1.35)
if S.R.TrapAct then pcall(function() S.R.TrapAct:FireServer("Sync") end) end
end
end
end
return did
end
S.ModeFns.Trap = function()
if not S.Cfg.Trap then return end
S.ModeFns.TrapOnce()
task.wait(1.5)
end
local function herbAllowed(name)
local n = name:lower()
if n:find("basil") or n:find("กะเพรา") then return S.Cfg.Herb_basil end
if n:find("chili") or n:find("พริก") then return S.Cfg.Herb_chili end
if n:find("mush") or n:find("เห็ด") then return S.Cfg.Herb_mushroom end
if n:find("turm") or n:find("ขมิ้น") then return S.Cfg.Herb_turmeric end
return true
end
function S.ModeFns.HerbOnce()
local r = S.hrp()
if not r then return false end
local bestP, bestPos, bestD = nil, nil, math.huge
for _, node in ipairs(CollectionService:GetTagged("ForagePlant")) do
if node.Parent and node:IsDescendantOf(workspace) then
local d = node:FindFirstChildWhichIsA("ProximityPrompt", true)
if d and d.Enabled then
local infoStr = node.Name .. " " .. d.ObjectText .. " " .. d.ActionText
if herbAllowed(infoStr) then
local p = nodePos(node)
if p and not hasOtherPlayerNear(p, S.Cfg.AvoidRadius) then
local dist = (p - r.Position).Magnitude
if dist < bestD then bestD = dist; bestP = d; bestPos = p end
end
end
end
end
end
if not bestP then
S.Travel.goTo(Vector3.new(-12, 33, -980), 20, "ป่าสมุนไพร")
return false
end
S.VUI.setStatus("เก็บสมุนไพร: " .. (bestP.ObjectText ~= "" and bestP.ObjectText or bestP.ActionText))
S.Travel.goTo(bestPos, 5, "สมุนไพร", nil, { dismountAtGoal = true })
if S.Travel.isMounted() then S.Travel.dismountHorse() end
if bestP.Parent and bestP.Enabled then
Exec.triggerPrompt(bestP)
end
task.wait(0.45)
return true
end
S.ModeFns.Herb = function()
if not S.Cfg.Herb then return end
if S.bagFull() and S.Cfg.SellWhenFull then S.doSell(false); return end
S.ModeFns.HerbOnce()
task.wait(0.4)
end
local GRAVE_SELL_FALLBACK = {
royal_gold = 5000, gold_necklace = 2800, gold_bangle = 1800, jade_ornament = 1300,
bronze_mirror = 950, silver_ring = 700, glass_necklace = 500, clay_jar = 350,
wood_comb = 250, bronze_bangle = 180, copper_coin = 120, wood_beads = 85,
pottery_shard = 60, old_bone = 45, old_cloth = 30,
}
local graveBusy, graveBusyAt = false, 0
local graveLootOpen, graveBagFull, graveClaimSeq = false, false, 0
local function ensureGraveConfig()
if S.GraveConfig then return S.GraveConfig end
local gd = ReplicatedStorage:FindFirstChild("GraveDigging")
local mod = gd and gd:FindFirstChild("GraveConfig")
if mod and mod:IsA("ModuleScript") then
local ok, data = pcall(require, mod)
if ok and type(data) == "table" then S.GraveConfig = data end
end
return S.GraveConfig
end
local function isGraveActive()
return S.Cfg.Grave == true
end
if S.R.GraveEvt and S.R.GraveEvt:IsA("RemoteEvent") then
S.trackConn(S.R.GraveEvt.OnClientEvent:Connect(function(kind, payload)
if kind == "lootClosed" or kind == "digEnd" then
graveBusy = false
graveLootOpen = false
return
elseif kind == "claimResult" and type(payload) == "table" then
graveClaimSeq = graveClaimSeq + 1
if not payload.ok and not payload.claimed then
local m = tostring(payload.msg or ""):lower()
if m:find("เต็ม", 1, true) or m:find("full", 1, true) then
graveBagFull = true
end
end
return
end
if not isGraveActive() then return end
if kind == "digStart" then
graveBusy = true
graveLootOpen = false
graveBusyAt = tick()
S.VUI.setStatus("ขุดหลุมศพ: กำลังขุดมินิเกม...")
elseif (kind == "target" or kind == "hitWindow" or kind == "pulse") and type(payload) == "table" and payload.id and S.R.GraveReq then
graveBusy = true
graveBusyAt = tick()
local dur = tonumber(payload.dur) or 0.95
local gc = ensureGraveConfig()
local minReact = (gc and gc.Minigame and tonumber(gc.MinReaction)) or 0.12
local waitT = math.clamp(dur * 0.34, math.max(minReact + 0.06, 0.18), math.max(0.24, dur - 0.2))
task.delay(waitT, function()
if S.alive and isGraveActive() then
pcall(function() S.R.GraveReq:FireServer("hit", payload.id) end)
end
end)
elseif (kind == "lootOpen" or kind == "loot") and type(payload) == "table" and S.R.GraveReq then
graveBusy = true
graveLootOpen = true
graveBagFull = false
graveBusyAt = tick()
local slots = type(payload.slots) == "table" and payload.slots or payload
local gc = ensureGraveConfig()
local lootMap = gc and gc.LootByKey
local byItemMap = gc and gc.LootByItemId
local ranked = {}
for idx, item in ipairs(slots) do
local key = type(item) == "string" and item or tostring(item.key or item.id or item.itemId or "")
local shortKey = key:gsub("^grave_", "")
local cfgEntry = (lootMap and (lootMap[key] or lootMap[shortKey]))
or (byItemMap and (byItemMap[key] or byItemMap[shortKey]))
local pr = (cfgEntry and tonumber(cfgEntry.sell))
or (type(item) == "table" and tonumber(item.sell or item.price or item.value))
or GRAVE_SELL_FALLBACK[key] or GRAVE_SELL_FALLBACK[shortKey] or 0
local nm = (cfgEntry and cfgEntry.nameTh) or (type(item) == "table" and (item.nameTh or item.name)) or key
table.insert(ranked, { idx = idx, key = key, price = pr, name = nm })
end
table.sort(ranked, function(a, b)
if a.price ~= b.price then return a.price > b.price end
return a.idx < b.idx
end)
task.spawn(function()
local holdSec = (tonumber(payload.hold) or (gc and tonumber(gc.ClaimHoldSeconds)) or 3) + 0.14
for _, entry in ipairs(ranked) do
if not S.alive or not isGraveActive() or not graveLootOpen or graveBagFull then break end
if S.Cfg.GraveSkipCheap and entry.price > 0 and entry.price < 100 then
break
end
S.VUI.setStatus(string.format("ขุดหลุมศพ: เก็บ %s (%d฿)...", tostring(entry.name), math.floor(entry.price)))
local seqBefore = graveClaimSeq
pcall(function() S.R.GraveReq:FireServer("holdStart", entry.idx) end)
local tHold = tick()
while S.alive and isGraveActive() and graveLootOpen and not graveBagFull and tick() - tHold < holdSec do
task.wait(0.1)
end
if not S.alive or not isGraveActive() or not graveLootOpen then
pcall(function() S.R.GraveReq:FireServer("holdCancel", entry.idx) end)
break
end
pcall(function() S.R.GraveReq:FireServer("holdDone", entry.idx) end)
local tRes = tick()
while S.alive and graveClaimSeq == seqBefore and graveLootOpen and tick() - tRes < 0.75 do
task.wait(0.05)
end
task.wait(0.1)
end
if graveLootOpen then
pcall(function() S.R.GraveReq:FireServer("closeLoot") end)
end
graveLootOpen = false
graveBusy = false
end)
end
end))
end
local function getMyGraveZombie(gravePos)
local gz = workspace:FindFirstChild("GraveZombies")
if not gz then return nil end
local r = S.hrp()
local best, bestD = nil, math.huge
for _, z in ipairs(gz:GetChildren()) do
if z:IsA("Model") and z.Parent then
local owner = z:GetAttribute("OwnerUserId")
local rp = z:FindFirstChild("HumanoidRootPart") or z.PrimaryPart or z:FindFirstChildWhichIsA("BasePart")
if rp then
local owned = (owner == lp.UserId) or (not owner and gravePos and (rp.Position - gravePos).Magnitude <= 28)
if owned then
local d = r and (rp.Position - r.Position).Magnitude or 0
if d < bestD then bestD = d; best = { m = z, rp = rp } end
end
end
end
end
return best
end
local function clearGraveZombies(gravePos)
if not S.Combat or type(S.Combat.fireAt) ~= "function" then return false end
local z = getMyGraveZombie(gravePos)
if not z then return false end
S.VUI.setStatus("ขุดหลุมศพ: กำจัดผีซอมบี้เฝ้าหลุม...")
local tStart = tick()
while S.alive and isGraveActive() and tick() - tStart < 45 do
local r, h = S.hrp(), S.hum()
if not r or not h or h.Health <= 0 then return false end
z = getMyGraveZombie(gravePos)
if not z then break end
local zp = z.rp.Position
local weap, kind = S.Combat.pickWeapon()
if weap then
local d = (zp - r.Position).Magnitude
if kind == "sword" then
if d > 6.5 then h:MoveTo(zp) end
else
if d < 10 then
local away = Vector3.new(r.Position.X - zp.X, 0, r.Position.Z - zp.Z)
away = away.Magnitude > 0.1 and away.Unit or Vector3.new(0, 0, 1)
local cand = r.Position + away * 12
if gravePos and Vector3.new(cand.X - gravePos.X, 0, cand.Z - gravePos.Z).Magnitude > 23 then
local backDir = Vector3.new(gravePos.X - zp.X, 0, gravePos.Z - zp.Z)
cand = backDir.Magnitude > 0.1 and (gravePos + backDir.Unit * 16) or gravePos
end
h:MoveTo(cand)
elseif gravePos and Vector3.new(r.Position.X - gravePos.X, 0, r.Position.Z - gravePos.Z).Magnitude > 24 then
h:MoveTo(gravePos)
elseif S.Combat.hasClearShot and not S.Combat.hasClearShot(r.Position + Vector3.new(0, 1.5, 0), zp, z.m) then
h:MoveTo(zp)
end
end
S.Combat.fireAt(zp, z.m)
end
task.wait(0.16)
end
return getMyGraveZombie(gravePos) == nil
end
function S.ModeFns.GraveOnce()
local h = S.hum()
if not h or h.Health <= 0 then graveBusy = false; return false end
if graveBusy then
if tick() - graveBusyAt > 90 then
graveBusy = false
else
task.wait(0.4)
return true
end
end
local r = S.hrp()
if not r then return false end
local clk = Lighting.ClockTime
if clk >= 5 and clk < 19 then
S.VUI.setStatus("ขุดหลุมศพ: รอกลางคืน (19:00-05:00)")
return false
end
if S.bagFull() and S.Cfg.SellWhenFull then
S.doSell(false)
return false
end
if not S.hasTool("Shovel") and not S.ensureTool("Shovel", 250) then
S.VUI.setStatus("ขุดหลุมศพ: ไม่มีจอบ (ซื้อที่ร้านชำ 250)")
return false
end
local cemeteryPos = Vector3.new(894, 15, -1018)
local gravesFolder = workspace:FindFirstChild("ThaiCemetery") and workspace.ThaiCemetery:FindFirstChild("DigGraves")
if (r.Position - cemeteryPos).Magnitude <= 220 and (not gravesFolder or #gravesFolder:GetChildren() == 0) then
task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(cemeteryPos, 4) end) end)
gravesFolder = workspace:FindFirstChild("ThaiCemetery") and workspace.ThaiCemetery:FindFirstChild("DigGraves")
end
if not gravesFolder or #gravesFolder:GetChildren() == 0 then
S.Travel.goTo(cemeteryPos, 15, "สุสานโบราณ")
task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(cemeteryPos, 4) end) end)
return false
end
local activeZ = getMyGraveZombie(nil)
if activeZ then
clearGraveZombies(activeZ.rp.Position)
end
local bestPr, bestPos, bestScore = nil, nil, math.huge
local bestModel = nil
for _, g in ipairs(gravesFolder:GetChildren()) do
local gst = tostring(g:GetAttribute("GraveState") or "")
local own = g:GetAttribute("OwnerUserId")
local canPick = (gst == "Cleared" and (own == nil or own == 0 or own == lp.UserId))
or gst == "Available" or gst == "Idle" or gst == "Ready" or gst == ""
if canPick then
local pr = g:FindFirstChildWhichIsA("ProximityPrompt", true)
if pr and pr.Enabled then
local gp = nodePos(g)
if gp then
local d = (gp - r.Position).Magnitude
local score = (gst == "Cleared" and own == lp.UserId) and (d - 5000) or d
if score < bestScore then
bestScore = score; bestPr = pr; bestPos = gp; bestModel = g
end
end
end
end
end
if not bestPr or not bestPos then
S.VUI.setStatus("ขุดหลุมศพ: รอหลุมพร้อมให้ขุด...")
return false
end
S.VUI.setStatus("ขุดหลุมศพ: เดินไปหลุมศพ...")
S.equipBagItem("Shovel")
S.Travel.goTo(bestPos, 5.5, "ขุดหลุมศพ", nil, { dismountAtGoal = true })
if S.Travel.isMounted() then S.Travel.dismountHorse() end
if not isGraveActive() then return false end
if bestPr.Parent and bestPr.Enabled then
S.equipBagItem("Shovel")
task.wait(0.15)
Exec.triggerPrompt(bestPr)
local tSpawn = tick()
while S.alive and isGraveActive() and not graveBusy and not getMyGraveZombie(bestPos) and tick() - tSpawn < 1.8 do
task.wait(0.2)
end
if getMyGraveZombie(bestPos) then
clearGraveZombies(bestPos)
if not isGraveActive() then return false end
S.Travel.walkTo(bestPos, 5.5, function() return not isGraveActive() end)
S.equipBagItem("Shovel")
local tWait = tick()
while S.alive and isGraveActive() and not graveBusy and tick() - tWait < 3.0 do
local gstNow = bestModel and bestModel:GetAttribute("GraveState")
if bestPr.Parent and bestPr.Enabled and (gstNow == "Cleared" or gstNow == "Available" or gstNow == "Ready") then
Exec.triggerPrompt(bestPr)
task.wait(0.8)
break
end
task.wait(0.25)
end
end
return true
end
return false
end
S.ModeFns.Grave = function()
if not S.Cfg.Grave then return end
if not S.ModeFns.GraveOnce() then task.wait(1.5) end
end
local eleState, eleStateAt = nil, 0
if S.R.EmState and S.R.EmState:IsA("RemoteEvent") then
S.trackConn(S.R.EmState.OnClientEvent:Connect(function(st)
if type(st) == "table" then eleState = st; eleStateAt = tick() end
end))
end
function S.ModeFns.ElephantOnce()
local r = S.hrp()
if not r then return false end
local shopPos = Vector3.new(-821, 17, 620)
local info = (eleState and tick() - eleStateAt <= 2.5) and eleState or nil
if (not info or info.Active == nil) and S.R.EmAct then
local prevAt = eleStateAt
local ok, res = pcall(function() return S.R.EmAct:InvokeServer("state") end)
if ok and type(res) == "table" then
info = res; eleState = res; eleStateAt = tick()
else
local tWait = tick()
while S.alive and eleStateAt == prevAt and tick() - tWait < 0.45 do task.wait(0.05) end
if eleState and tick() - eleStateAt <= 2.5 then info = eleState end
end
end
if (not info or (info.Active == nil and info.Mine == nil)) and S.R.EmInfo then
local ok, res = pcall(function() return S.R.EmInfo:InvokeServer() end)
if ok and type(res) == "table" then info = res end
end
local active = info and (info.Active or info.active or info.Mine)
if not active then
local canRent = (not info) or (info.CanRent == true or info.canRent == true)
if not canRent then
S.VUI.setStatus("ดูแลช้าง: ติดคูลดาวน์/มีคนเช่าอยู่")
return false
end
S.Travel.goTo(shopPos, 8, "ค่ายช้าง")
if S.R.EmRent then pcall(function() S.R.EmRent:InvokeServer() end); task.wait(0.8) end
return true
end
local rentals = workspace:FindFirstChild("ElephantRentals")
local liveEle = (rentals and rentals:FindFirstChild("ThaiElephant_" .. lp.UserId)) or CollectionService:GetTagged("ThaiElephant")[1]
local liveElePos = liveEle and nodePos(liveEle) or (typeof(info.ElephantPos) == "Vector3" and info.ElephantPos or shopPos)
local needs = info.Needs or {}
local needFeed = (needs.Hunger and needs.Hunger.Active) or info.needFood
local needWater = (needs.Thirst and needs.Thirst.Active) or (needs.Bath and needs.Bath.Active)
local canesHave = math.max(tonumber(info.Canes) or 0, S.bagCount("sugarcane"))
local function findCaneSpot()
local myR = S.hrp()
local sp, spr, bestD = Vector3.new(-1118.3, 26.6, 1020.7), nil, math.huge
if myR and (myR.Position - sp).Magnitude > 160 then
S.Travel.goTo(sp, 20, "ไร่อ้อยเลี้ยงช้าง")
end
myR = S.hrp()
for _, src in ipairs({ workspace:FindFirstChild("SugarcaneCutSpots"), workspace:FindFirstChild("SugarcaneField_1800", true) }) do
if src then
for _, pr in ipairs(src:GetDescendants()) do
if pr:IsA("ProximityPrompt") and pr.Enabled then
local candP = nodePos(pr.Parent)
if candP then
local d = myR and (candP - myR.Position).Magnitude or 0
if d < bestD then bestD = d; spr = pr; sp = candP end
end
end
end
if spr then break end
end
end
return sp, spr
end
if needWater and not info.InWater then
local wObj = workspace:FindFirstChild("WaterForElephant", true)
local wp = wObj and nodePos(wObj) or Vector3.new(-860, 14, 650)
S.Travel.goTo(wp, 10, "พาช้างลงเล่นน้ำ/ดื่มน้ำ")
elseif needFeed then
if canesHave < 1 then
local sp, spr = findCaneSpot()
if spr and spr.Parent and spr.Enabled then
S.Travel.goTo(sp, 6, "ตัดอ้อยเลี้ยงช้าง")
Exec.triggerPrompt(spr)
task.wait(0.8)
end
end
rentals = workspace:FindFirstChild("ElephantRentals")
liveEle = (rentals and rentals:FindFirstChild("ThaiElephant_" .. lp.UserId)) or CollectionService:GetTagged("ThaiElephant")[1]
liveElePos = liveEle and nodePos(liveEle) or liveElePos
r = S.hrp()
if r and (r.Position - liveElePos).Magnitude > 14 then S.Travel.goTo(liveElePos, 10, "เดินไปป้อนอ้อยช้าง") end
if S.R.EmAct then pcall(function() S.R.EmAct:InvokeServer("feed") end) end
elseif canesHave < 2 then
local sp, spr = findCaneSpot()
if sp and spr and spr.Parent and spr.Enabled then
S.Travel.goTo(sp, 6, "เก็บอ้อยสำรองให้ช้าง")
Exec.triggerPrompt(spr)
task.wait(0.6)
end
elseif (r.Position - liveElePos).Magnitude > 26 then
S.Travel.goTo(liveElePos, 14, "เดินตามช้าง")
end
task.wait(0.75)
return true
end
S.ModeFns.Elephant = function()
if not S.Cfg.Elephant then return end
S.ModeFns.ElephantOnce()
task.wait(0.6)
end
local sweepDone = setmetatable({}, { __mode = "k" })
S.ModeFns.Sweep = function()
if not S.Cfg.Sweep then return end
local r = S.hrp()
if not r then return end
local function holdingBroom()
local ch = S.char()
local t = ch and ch:FindFirstChildOfClass("Tool")
return t and (t:GetAttribute("IsBroom") == true or t.Name:lower():find("broom"))
end
local function ensureBroom()
if holdingBroom() then return true end
if S.hasTool("Broom") then
S.equipBagItem("Broom")
task.wait(0.25)
if holdingBroom() then return true end
end
return false
end
local function findBroomPrompt()
for _, p in ipairs(CollectionService:GetTagged("BroomPickupPrompt")) do
if p:IsA("ProximityPrompt") and p.Enabled then return p end
end
for _, p in ipairs(workspace:GetDescendants()) do
if p:IsA("ProximityPrompt") and (p.Name == "BroomPrompt" or CollectionService:HasTag(p, "BroomPickupPrompt")) and p.Enabled then
return p
end
end
return nil
end
local broomPos = Vector3.new(-131, 26, -316)
if not ensureBroom() then
local bp = findBroomPrompt()
local targetB = (bp and bp.Parent and nodePos(bp.Parent)) or broomPos
S.Travel.goTo(targetB, 4.5, "หยิบไม้กวาดลานวัด")
bp = findBroomPrompt()
if bp and bp.Enabled then Exec.triggerPrompt(bp) end
for _ = 1, 12 do
task.wait(0.15)
if ensureBroom() then break end
end
end
if not holdingBroom() then task.wait(0.4); return end
local trash = {}
r = S.hrp()
for _, pr in ipairs(CollectionService:GetTagged("SweepPrompt")) do
if pr:IsA("ProximityPrompt") and pr.Enabled and not (sweepDone[pr] and tick() < sweepDone[pr]) then
local p = nodePos(pr.Parent)
if p and not hasOtherPlayerNear(p, S.Cfg.AvoidRadius) then
table.insert(trash, { pr = pr, pos = p, d = r and (r.Position - p).Magnitude or 0 })
end
end
end
if #trash == 0 then
S.Travel.goTo(broomPos, 15, "ลานวัด")
task.wait(1)
return
end
table.sort(trash, function(a, b) return a.d < b.d end)
for _, item in ipairs(trash) do
if not S.Cfg.Sweep then break end
if item.pr.Parent and item.pr.Enabled then
ensureBroom()
S.Travel.goTo(item.pos, 4.5, "กวาดลานวัด")
local curR = S.hrp()
if curR and (curR.Position - item.pos).Magnitude < 160 then
if S.Travel.isMounted() then S.Travel.dismountHorse() end
S.Travel.walkTo(item.pos, 4.5, function() return not S.Cfg.Sweep end, 18)
else
S.Travel.goTo(item.pos, 4.5, "กวาดลานวัด", function() return not S.Cfg.Sweep end, { dismountAtGoal = true })
end
if item.pr.Parent and item.pr.Enabled then
ensureBroom()
Exec.triggerPrompt(item.pr)
sweepDone[item.pr] = tick() + 12
end
task.wait((tonumber(S.Cfg.SweepDelayMs) or 450) / 1000)
end
end
end
local cultCache, cultCacheAt = nil, 0
local cultRuntime = {
punches = 0, brace = false, braceDone = false, braceOk = nil,
courseDone = false, courseOk = nil, lastPromoteTry = 0, runLaps = 0,
skip = setmetatable({}, { __mode = "k" }),
}
local cultCfgCache, combatCtrlCache = nil, nil
local function getCultCfg()
if not cultCfgCache then
local m = S.rem("PhysicalCultivation", "Config")
if m then pcall(function() cultCfgCache = require(m) end) end
end
return cultCfgCache
end
local function getCombatCtrl()
if not combatCtrlCache then
local m = S.rem("Combat", "Client", "CombatController")
if m then pcall(function() combatCtrlCache = require(m) end) end
end
return combatCtrlCache
end
local function getPingHalf()
local okPing, pingMs = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
return (okPing and type(pingMs) == "number") and (pingMs / 2000) or 0.04
end
function S.cultGetState(force)
if not S.R.CultReq then return cultCache end
if force or not cultCache or tick() - cultCacheAt > 2.5 then
local ok, res = pcall(function() return S.R.CultReq:InvokeServer("get") end)
if ok and type(res) == "table" then
cultCache = res.state or res
cultCacheAt = tick()
end
end
return cultCache
end
local TRAIN_AUTO_STATS = { punches = true, tests = true, runDist = true, trackDist = true, courses = true }
local function trainProgress(st, line)
local cfg = getCultCfg()
if not (cfg and st and st.ranks and st.stats) then return 0, nil, false, false, false end
local def = cfg.PROMOTE and cfg.PROMOTE[line] and cfg.PROMOTE[line][(tonumber(st.ranks[line]) or 1) + 1]
if not def then return 1, nil, true, true, false end
local sum, n, met, manual = 0, 0, true, false
for _, need in ipairs(def.need or {}) do
local have = tonumber(st.stats[need[1]]) or 0
sum = sum + math.min(1, have / math.max(need[2], 1))
n = n + 1
if have < need[2] then
met = false
if not TRAIN_AUTO_STATS[need[1]] then manual = true end
end
end
local qDone = not def.quest or (type(st.quests) == "table" and st.quests[line .. "_" .. ((tonumber(st.ranks[line]) or 1) + 1)] ~= nil)
if def.quest then
sum = sum + (qDone and 1 or 0)
n = n + 1
end
return (n > 0 and (sum / n) or 1), def, met, qDone, manual
end
local function walkToTrainerIfFar()
local cfg = getCultCfg()
local tTag = (cfg and cfg.TAG and cfg.TAG.Trainer) or "CultTrainer"
local range = (cfg and cfg.TRAINER_RANGE) or 25
local r = S.hrp()
for _, tr in ipairs(CollectionService:GetTagged(tTag)) do
local tp = nodePos(tr)
if r and tp and Vector3.new(tp.X - r.Position.X, 0, tp.Z - r.Position.Z).Magnitude > (range - 7) then
S.VUI.setStatus("วิชากาย: เดินไปหาครูฝึกเพื่อเลื่อนขั้น...")
if S.Cfg.TrainAutoSprint ~= false and type(S.setCharSprint) == "function" then pcall(S.setCharSprint, true) end
S.Travel.walkTo(tp + Vector3.new(-4, 0, 0), 5, function() return not S.Cfg.Train end)
end
break
end
end
function S.cultPromoteAll()
local st = S.cultGetState(true)
if not st or not S.R.CultReq then return 0 end
local got = 0
for _, line in ipairs({ "Strength", "Durability", "Agility", "Stamina" }) do
local _, def, met, qDone = trainProgress(st, line)
if def and met and qDone then
walkToTrainerIfFar()
local ok, res = pcall(function() return S.R.CultReq:InvokeServer("promote", line) end)
if ok and (res == true or (type(res) == "table" and res.ok)) then
got = got + 1
if type(res) == "table" and type(res.state) == "table" then
cultCache = res.state
cultCacheAt = tick()
end
S.VUI.notify("วิชากาย: เลื่อนขั้นสาย " .. line .. " สำเร็จ!", 3)
end
end
end
return got
end
if S.R.CultEvt and S.R.CultEvt:IsA("RemoteEvent") then
S.trackConn(S.R.CultEvt.OnClientEvent:Connect(function(kind, data)
if kind == "state" and type(data) == "table" then
cultCache = data
cultCacheAt = tick()
elseif kind == "punch" and type(data) == "table" then
if data.by == nil or data.by == lp then
cultRuntime.punches = cultRuntime.punches + 1
end
elseif kind == "brace_begin" then
cultRuntime.brace = true
cultRuntime.braceDone = false
cultRuntime.braceOk = nil
elseif kind == "ram" and type(data) == "table" and data.who == lp and cultRuntime.brace and S.Cfg.Train and S.R.CultEvt then
local waitT = math.max(0, (tonumber(data.at) or workspace:GetServerTimeNow()) - workspace:GetServerTimeNow() - getPingHalf())
task.delay(waitT, function()
if S.alive and cultRuntime.brace and S.Cfg.Train then
pcall(function() S.R.CultEvt:FireServer("brace") end)
end
end)
elseif kind == "brace_end" and type(data) == "table" then
cultRuntime.brace = false
cultRuntime.braceDone = true
cultRuntime.braceOk = (data.ok == true and data.fainted ~= true)
elseif kind == "course" and type(data) == "table" and data.i == 1 then
cultRuntime.courseDone = false
cultRuntime.courseOk = nil
elseif kind == "course_end" then
cultRuntime.courseDone = true
cultRuntime.courseOk = true
end
end))
end
local function setTrainFists(wantOn)
local c = S.char()
local h = S.hum()
if not c or not h or h.Health <= 0 then return not wantOn end
local cur = (c:GetAttribute("FistsEquipped") == true)
if cur == wantOn then return true end
if wantOn then
S.unequipTool()
local tu = tick()
while S.alive and tick() - tu < 0.85 do
c = S.char()
if not c or not c:FindFirstChildOfClass("Tool") then break end
task.wait(0.05)
end
task.wait(0.08)
end
local cc = getCombatCtrl()
if cc and type(cc.Press) == "function" then
pcall(cc.Press, "ToggleFists")
elseif S.R.CombatInput then
pcall(function() S.R.CombatInput:FireServer("ToggleFists", 1, true, nil) end)
end
local t0 = tick()
while S.alive and S.Cfg.Train and tick() - t0 < 2.2 do
c = S.char()
if c and (c:GetAttribute("FistsEquipped") == true) == wantOn then return true end
task.wait(0.08)
end
c = S.char()
return c and (c:GetAttribute("FistsEquipped") == true) == wantOn
end
local trainShiftDown = false
local function setTrainSprint(wantOn)
local want = (wantOn == true)
trainShiftDown = want
if type(S.setCharSprint) == "function" then
pcall(S.setCharSprint, want)
end
end
local function trainPick(st)
if st and type(st.quest) == "table" and (tonumber(st.quest.left) or 0) > 5 then
local cfg = getCultCfg()
local q = st.quest
local qd = cfg and cfg.PROMOTE and cfg.PROMOTE[q.line] and cfg.PROMOTE[q.line][q.rank] and cfg.PROMOTE[q.line][q.rank].quest
local k = qd and ({ punch = "punch", row = "brace", test = "brace", run = "run", course = "course" })[qd.kind]
if k then return q.line, k, "ภารกิจ: " .. tostring(qd.name or q.line) end
end
local lines = {}
if S.Cfg.TrainStrength then table.insert(lines, "Strength") end
if S.Cfg.TrainDurability then table.insert(lines, "Durability") end
if S.Cfg.TrainAgility then table.insert(lines, "Agility") end
if S.Cfg.TrainStamina then table.insert(lines, "Stamina") end
if #lines == 0 then
if S.Cfg.TrainLine and S.Cfg.TrainLine ~= "Auto" then
lines = { S.Cfg.TrainLine }
else
lines = { "Strength", "Durability", "Agility", "Stamina" }
end
end
local bestLine, bestF, bestKind = nil, -1, nil
for _, ln in ipairs(lines) do
local frac, def, met, qDone, manual = trainProgress(st, ln)
if def and not (met and qDone) then
local kind = nil
if met and not qDone then
if S.Cfg.TrainQuest and not (st and st.quest) then kind = "quest" end
elseif not manual or not met then
for _, need in ipairs(def.need or {}) do
local key = need[1]
local have = tonumber(st.stats and st.stats[key]) or 0
if have < need[2] and TRAIN_AUTO_STATS[key] then
kind = ({ punches = "punch", tests = "brace", runDist = "run", trackDist = "run", courses = "course" })[key]
if key == "trackDist" then
local courseNeed = 0
for _, nn in ipairs(def.need) do if nn[1] == "courses" then courseNeed = nn[2] end end
if (tonumber(st.stats.courses) or 0) < courseNeed and cultRuntime.runLaps >= 2 then
kind = "course"
cultRuntime.runLaps = 0
end
end
break
end
end
end
if kind and frac > bestF then
bestLine, bestF, bestKind = ln, frac, kind
end
end
end
if not bestLine then
if #lines == 1 then
local ln = lines[1]
local k = ({ Strength = "punch", Durability = "brace", Agility = "course", Stamina = "run" })[ln]
return ln, k, ln
end
return nil
end
return bestLine, bestKind, bestLine .. " " .. math.floor(bestF * 100) .. "%"
end
S.ModeFns.Train = function()
if not S.Cfg.Train then setTrainSprint(false); return end
local r = S.hrp()
if not r then return end
local cfg = getCultCfg()
local dojoCenter = (cfg and cfg.TRACK and cfg.TRACK.Center) or Vector3.new(225, 14, 940)
local dojoGate = Vector3.new(260, 15.6, 940)
if Vector3.new(r.Position.X - dojoCenter.X, 0, r.Position.Z - dojoCenter.Z).Magnitude > 65 then
setTrainSprint(false)
S.Travel.goTo(dojoGate, 8, "โรงฝึกวิชากาย", function() return not S.Cfg.Train end, { dismountAtGoal = true })
r = S.hrp()
if not r or not S.Cfg.Train then return end
S.Travel.walkTo(Vector3.new(244, 15.6, 940), 4, function() return not S.Cfg.Train end)
return
end
local st = S.cultGetState(true)
if not st then task.wait(1); return end
if S.Cfg.TrainPromote and tick() - cultRuntime.lastPromoteTry > 8 then
cultRuntime.lastPromoteTry = tick()
S.cultPromoteAll()
st = S.cultGetState(true) or st
end
local fatigue = tonumber(st.fatigue) or tonumber(lp:GetAttribute("CultFatigue")) or 0
local injury = tonumber(st.injury) or 0
local recover = tonumber(st.recover) or 0
if fatigue >= (tonumber(S.Cfg.TrainRestAt) or 60) or recover > 0 or injury >= 60 then
setTrainSprint(false)
setTrainFists(false)
local restTag = (cfg and cfg.TAG and cfg.TAG.Rest) or "CultRestSpot"
local bestSpot, bestD = nil, math.huge
for _, spot in ipairs(CollectionService:GetTagged(restTag)) do
local sp = nodePos(spot)
if sp and not hasOtherPlayerNear(sp, 4) then
local d = (sp - r.Position).Magnitude
if d < bestD then bestD = d; bestSpot = spot end
end
end
if not bestSpot then S.VUI.setStatus("วิชากาย: รอที่พักว่าง..."); task.wait(2); return end
local sp = nodePos(bestSpot)
S.Travel.walkTo(sp + Vector3.new(-3, 0, 0), 3.5, function() return not S.Cfg.Train end)
local pr = bestSpot:FindFirstChildWhichIsA("ProximityPrompt", true)
if pr and pr.Enabled then Exec.triggerPrompt(pr) end
local tRest = tick()
while S.alive and S.Cfg.Train and tick() - tRest < 140 do
task.wait(1.4)
local s2 = S.cultGetState(true)
if not s2 then break end
local f2 = tonumber(s2.fatigue) or 0
local i2 = tonumber(s2.injury) or 0
local r2 = tonumber(s2.recover) or 0
S.VUI.setStatus(string.format("วิชากาย: พักฟื้น ล้า %d%% บาดเจ็บ %d%%", math.floor(f2), math.floor(i2)))
if not s2.resting and tick() - tRest > 3 then break end
if f2 <= (tonumber(S.Cfg.TrainRestTo) or 8) and i2 <= 25 and r2 <= 0 then break end
end
local h = S.hum()
if h then pcall(function() h:Move(Vector3.new(1, 0, 0), false) end); task.wait(0.45); pcall(function() h:Move(Vector3.zero, false) end) end
return
end
local pickLine, kind, label = trainPick(st)
if not pickLine then
S.VUI.setStatus("วิชากาย: ฝึกครบเงื่อนไขที่ออโต้ทำได้แล้ว")
task.wait(3)
return
end
if kind == "quest" and S.R.CultReq then
local okQ, resQ = pcall(function() return S.R.CultReq:InvokeServer("quest", pickLine) end)
if okQ and type(resQ) == "table" and type(resQ.state) == "table" then
cultCache = resQ.state
cultCacheAt = tick()
end
task.wait(0.8)
return
end
if S.Cfg.TrainQuest and not st.quest and S.R.CultReq then
pcall(function() S.R.CultReq:InvokeServer("quest", pickLine) end)
end
S.VUI.setStatus("วิชากาย · " .. tostring(label))
if kind == "punch" then
if S.Aim and type(S.Aim.ensureHook) == "function" then pcall(S.Aim.ensureHook) end
local pTag = (cfg and cfg.TAG and cfg.TAG.Punch) or "CultPunchTarget"
local bestTgt, bestD = nil, math.huge
for _, b in ipairs(CollectionService:GetTagged(pTag)) do
local bp = nodePos(b)
if bp and not (cultRuntime.skip[b] and cultRuntime.skip[b] > tick()) and not hasOtherPlayerNear(bp, 8) then
local d = (bp - r.Position).Magnitude
if d < bestD then bestD = d; bestTgt = b end
end
end
if not bestTgt then S.VUI.setStatus("วิชากาย: เป้าฝึกมีคนใช้"); task.wait(1.5); return end
local bp = nodePos(bestTgt)
local away = Vector3.new(r.Position.X - bp.X, 0, r.Position.Z - bp.Z)
away = away.Magnitude > 0.1 and away.Unit or Vector3.new(1, 0, 0)
local stand = Vector3.new(bp.X + away.X * 2.4, r.Position.Y, bp.Z + away.Z * 2.4)
if S.Cfg.TrainAutoSprint ~= false then setTrainSprint(true) end
S.Travel.walkTo(stand, 1.1, function() return not S.Cfg.Train end, 7)
setTrainSprint(false)
r = S.hrp()
if not r then return end
local xzNow = Vector3.new(bp.X - r.Position.X, 0, bp.Z - r.Position.Z).Magnitude
if xzNow > 4.2 then
S.Travel.walkTo(Vector3.new(244, r.Position.Y, 940), 3.0, function() return not S.Cfg.Train end, 5)
S.Travel.walkTo(stand, 1.1, function() return not S.Cfg.Train end, 6)
r = S.hrp()
xzNow = r and Vector3.new(bp.X - r.Position.X, 0, bp.Z - r.Position.Z).Magnitude or 99
end
if not r or xzNow > 4.5 then
cultRuntime.skip[bestTgt] = tick() + 12
return
end
if not setTrainFists(true) then cultRuntime.skip[bestTgt] = tick() + 8; return end
task.wait(0.22)
local cc = getCombatCtrl()
local p0 = cultRuntime.punches
local tStart, lastHit, lastCnt, lastPress = tick(), tick(), p0, 0
local cSeq = 9000 + (p0 % 1000)
local function doPunchPress()
lastPress = tick()
if cc and type(cc.Release) == "function" then pcall(cc.Release, "M1") end
if cc and type(cc.Press) == "function" and S.Aim and S.Aim.hooked then
pcall(cc.Press, "M1")
elseif S.R.CombatInput then
cSeq = cSeq + 1
pcall(function() S.R.CombatInput:FireServer("M1", cSeq, true, nil) end)
elseif cc and type(cc.Press) == "function" then
pcall(cc.Press, "M1")
end
end
doPunchPress()
while S.alive and S.Cfg.Train and tick() - tStart < 18 do
r = S.hrp(); local h = S.hum()
if not r or not h or h.Health <= 0 then break end
local want = Vector3.new(bp.X - r.Position.X, 0, bp.Z - r.Position.Z)
if want.Magnitude > 3.6 then
pcall(function() h:MoveTo(Vector3.new(bp.X - want.Unit.X * 2.3, r.Position.Y, bp.Z - want.Unit.Z * 2.3)) end)
end
if want.Magnitude > 0.3 then
r.CFrame = CFrame.lookAt(r.Position, Vector3.new(bp.X, r.Position.Y, bp.Z))
end
if cultRuntime.punches > lastCnt then
lastCnt = cultRuntime.punches
lastHit = tick()
elseif tick() - lastHit > 1.8 and tick() - lastPress > 1.4 then
if not (S.char() and S.char():GetAttribute("FistsEquipped")) then setTrainFists(true) end
doPunchPress()
if tick() - lastHit > 6.5 then cultRuntime.skip[bestTgt] = tick() + 18; break end
end
task.wait(0.1)
end
if cc and type(cc.Release) == "function" then pcall(cc.Release, "M1") end
elseif kind == "brace" then
setTrainFists(false)
local bTag = (cfg and cfg.TAG and cfg.TAG.Brace) or "CultBraceStation"
local bestRam, bestD = nil, math.huge
for _, b in ipairs(CollectionService:GetTagged(bTag)) do
local bp = nodePos(b)
if bp and not (cultRuntime.skip[b] and cultRuntime.skip[b] > tick()) and not hasOtherPlayerNear(bp, 12) then
local d = (bp - r.Position).Magnitude
if d < bestD then bestD = d; bestRam = b end
end
end
if not bestRam then S.VUI.setStatus("วิชากาย: ซุงทดสอบมีคนใช้"); task.wait(1.5); return end
local rp = nodePos(bestRam)
if S.Cfg.TrainAutoSprint ~= false then setTrainSprint(true) end
S.Travel.walkTo(rp + Vector3.new(0, 0, -5), 2.5, function() return not S.Cfg.Train end)
setTrainSprint(false)
r = S.hrp()
if not r or Vector3.new(rp.X - r.Position.X, 0, rp.Z - r.Position.Z).Magnitude > 8 then
cultRuntime.skip[bestRam] = tick() + 15
return
end
local pr = bestRam:FindFirstChildWhichIsA("ProximityPrompt", true)
if not pr or not pr.Enabled then cultRuntime.skip[bestRam] = tick() + 15; return end
cultRuntime.braceDone, cultRuntime.braceOk = false, nil
Exec.triggerPrompt(pr)
local tB = tick()
while S.alive and S.Cfg.Train and not cultRuntime.braceDone and tick() - tB < 30 do
if not cultRuntime.brace and tick() - tB > 3.5 then break end
task.wait(0.1)
end
if cultRuntime.brace and not cultRuntime.braceDone then cultRuntime.brace = false end
task.wait(0.5)
elseif kind == "course" then
setTrainFists(false)
local sTag = (cfg and cfg.TAG and cfg.TAG.Start) or "CultCourseStart"
local cTag = (cfg and cfg.TAG and cfg.TAG.Checkpoint) or "CultCheckpoint"
local startDrum = CollectionService:GetTagged(sTag)[1]
local sp = startDrum and nodePos(startDrum)
local dojoF = workspace:FindFirstChild("CultivationDojo_1800")
local cps = {}
for _, cp in ipairs(CollectionService:GetTagged(cTag)) do
if cp:IsA("BasePart") and (not dojoF or cp:IsDescendantOf(dojoF)) then
local idx = cp:GetAttribute("Index") or tonumber(cp.Name:match("%d+")) or 0
cps[idx] = cp.Position
end
end
local function trainAvoidStep(cr, ch, targetPos, allowSideSteer, allowJump)
local dx, dz = targetPos.X - cr.Position.X, targetPos.Z - cr.Position.Z
local flat = Vector3.new(dx, 0, dz)
if flat.Magnitude < 0.2 then return end
local dir = flat.Unit
local rcP = RaycastParams.new()
rcP.FilterType = Enum.RaycastFilterType.Exclude
rcP.RespectCanCollide = true
rcP.FilterDescendantsInstances = { S.char() }
local right = Vector3.new(-dir.Z, 0, dir.X)
local hitC = workspace:Raycast(cr.Position + Vector3.new(0, -0.5, 0), dir * 4.5, rcP)
local hitL = workspace:Raycast(cr.Position + Vector3.new(0, 0.2, 0) - right * 1.15, dir * 4.2, rcP)
local hitR = workspace:Raycast(cr.Position + Vector3.new(0, 0.2, 0) + right * 1.15, dir * 4.2, rcP)
local blk = (hitC and hitC.Instance and hitC.Instance.CanCollide and hitC)
or (hitL and hitL.Instance and hitL.Instance.CanCollide and hitL)
or (hitR and hitR.Instance and hitR.Instance.CanCollide and hitR)
local moveTarget = Vector3.new(targetPos.X, cr.Position.Y, targetPos.Z)
if blk and allowSideSteer then
local chosen = nil
local bestD = -1
for _, deg in ipairs({ 45, -45, 75, -75, 105, -105 }) do
local rad = math.rad(deg)
local csA, snA = math.cos(rad), math.sin(rad)
local cand = Vector3.new(dir.X * csA - dir.Z * snA, 0, dir.X * snA + dir.Z * csA)
local h1 = workspace:Raycast(cr.Position + Vector3.new(0, 0.2, 0), cand * 6.0, rcP)
local h2 = workspace:Raycast(cr.Position + Vector3.new(0, -0.6, 0), cand * 5.0, rcP)
if (not h1 or not h1.Instance or not h1.Instance.CanCollide)
and (not h2 or not h2.Instance or not h2.Instance.CanCollide) then
chosen = cand
break
end
local clearDist = math.min(h1 and h1.Distance or 6, h2 and h2.Distance or 6)
if clearDist > bestD then bestD = clearDist; chosen = cand end
end
if chosen then
moveTarget = cr.Position + chosen * 7.5
end
if allowJump and blk.Position.Y <= cr.Position.Y + 1.6 then
pcall(function() ch.Jump = true end)
end
end
pcall(function() ch:MoveTo(moveTarget) end)
end
local function walkCourseNode(dest, tolXZ, timeoutSec, jumpNow, recoverPos, allowSteer)
local tN, lastMv, jumped = tick(), 0, false
local cr0 = S.hrp()
local lastProgPos, lastProgT = cr0 and cr0.Position or dest, tick()
while S.alive and S.Cfg.Train and not cultRuntime.courseDone and tick() - tN < (timeoutSec or 7) do
local cr, ch = S.hrp(), S.hum()
if not cr or not ch or ch.Health <= 0 then return false end
local flatD = Vector3.new(dest.X - cr.Position.X, 0, dest.Z - cr.Position.Z).Magnitude
if flatD <= tolXZ and math.abs(dest.Y - cr.Position.Y) <= 5.5 then
return true
end
if recoverPos and cr.Position.Y < 16.3 then
return false
end
if jumpNow and not jumped and flatD <= 6.0 then
jumped = true
pcall(function() ch.Jump = true end)
end
if (cr.Position - lastProgPos).Magnitude > 0.7 then
lastProgPos = cr.Position
lastProgT = tick()
elseif tick() - lastProgT > 0.42 then
lastProgT = tick()
pcall(function() ch.Jump = true end)
if allowSteer ~= false then
trainAvoidStep(cr, ch, dest, true, true)
end
end
if tick() - lastMv >= 0.12 then
lastMv = tick()
if allowSteer ~= false then
trainAvoidStep(cr, ch, dest, true, false)
else
pcall(function() ch:MoveTo(Vector3.new(dest.X, cr.Position.Y, dest.Z)) end)
end
end
task.wait(0.04)
end
return false
end
if sp and next(cps) ~= nil then
if S.Cfg.TrainAutoSprint ~= false then setTrainSprint(true) end
S.Travel.walkTo(sp + Vector3.new(-3.2, 0, 0), 4.2, function() return not S.Cfg.Train end)
local pr = startDrum:FindFirstChildWhichIsA("ProximityPrompt", true)
if pr and pr.Enabled then
cultRuntime.courseDone, cultRuntime.courseOk = false, nil
Exec.triggerPrompt(pr)
task.wait(0.35)
setTrainSprint(true)
local cp1 = cps[1] or Vector3.new(196, 16.5, 1005)
local cp2 = cps[2] or Vector3.new(202, 16.4, 995)
local cp3 = cps[3] or Vector3.new(208, 16.5, 1005)
local cp4 = cps[4] or Vector3.new(214, 16.4, 995)
local cp5 = cps[5] or Vector3.new(231, 16.6, 1000)
local cp6 = cps[6] or Vector3.new(240, 16.6, 1000)
local cp7 = cps[7] or Vector3.new(250, 16.7, 1000)
local cp8 = cps[8] or Vector3.new(257, 16.8, 1010)
local routeA = {
{ p = Vector3.new(186.5, 15.0, 1008.5), tol = 2.8 },
{ p = cp1, tol = 2.8 },
{ p = Vector3.new(cp1.X, 15.5, 1000.0), tol = 2.4 },
{ p = cp2, tol = 2.8 },
{ p = Vector3.new(cp2.X, 15.5, 1000.0), tol = 2.4 },
{ p = cp3, tol = 2.8 },
{ p = Vector3.new(cp3.X, 15.5, 1000.0), tol = 2.4 },
{ p = cp4, tol = 2.8 },
{ p = Vector3.new(221.0, 15.0, 996.0), tol = 2.6 },
{ p = Vector3.new(223.2, 15.0, 1000.0), tol = 2.2 },
{ p = cp5, tol = 3.0, jump = true },
{ p = Vector3.new(232.8, 15.0, 1000.0), tol = 2.2 },
{ p = cp6, tol = 3.0, jump = true },
{ p = Vector3.new(241.8, 15.0, 1000.0), tol = 2.2 },
{ p = cp7, tol = 3.0, jump = true },
{ p = cp8, tol = 3.2 },
}
for _, stp in ipairs(routeA) do
if not S.Cfg.Train or cultRuntime.courseDone then break end
walkCourseNode(stp.p, stp.tol, 7, stp.jump, nil, true)
end
local beamSteps = {
{ p = Vector3.new(255.0, 15.0, 1018), tol = 2.2 },
{ p = Vector3.new(249.6, 16.2, 1018), tol = 2.0 },
{ p = cps[9] or Vector3.new(241, 19.5, 1018), tol = 2.0, rec = true },
{ p = cps[10] or Vector3.new(227, 19.4, 1018), tol = 2.0, rec = true },
{ p = Vector3.new(218.4, 16.2, 1018), tol = 2.0, rec = true },
{ p = Vector3.new(213.5, 15.0, 1018), tol = 2.6 },
}
for attempt = 1, 2 do
if not S.Cfg.Train or cultRuntime.courseDone then break end
local fellOff = false
for _, stp in ipairs(beamSteps) do
if not S.Cfg.Train or cultRuntime.courseDone then break end
if not walkCourseNode(stp.p, stp.tol, 7, false, stp.rec and attempt == 1, false) and stp.rec then
fellOff = true
break
end
end
if not fellOff then break end
end
local stumpSteps = {
{ p = Vector3.new(209.0, 15.6, 1016.5), tol = 2.5, jump = true },
{ p = cps[11] or Vector3.new(203, 18.6, 1019.5), tol = 2.8, jump = true },
{ p = Vector3.new(197.0, 15.6, 1016.5), tol = 2.5, jump = true },
{ p = cps[12] or Vector3.new(187, 16.5, 1018), tol = 3.2 },
}
for _, stp in ipairs(stumpSteps) do
if not S.Cfg.Train or cultRuntime.courseDone then break end
walkCourseNode(stp.p, stp.tol, 7, stp.jump, nil, true)
end
local tC = tick()
while S.alive and S.Cfg.Train and not cultRuntime.courseDone and tick() - tC < 3 do task.wait(0.1) end
setTrainSprint(false)
end
end
else
setTrainFists(false)
local tr = (cfg and cfg.TRACK) or { Center = Vector3.new(225, 13.6, 940), HalfX = 45, HalfZ = 39, Corner = 16 }
local cx, cy, cz = tr.Center.X, tr.Center.Y + 0.5, tr.Center.Z
local hx = (tr.HalfX or 45) + 0.9
local hz = (tr.HalfZ or 39) + 0.9
local crRad = (tr.Corner or 16) + 0.9
local ix, iz = hx - crRad, hz - crRad
local pts = {
Vector3.new(cx - ix * 0.5, cy, cz - hz),
Vector3.new(cx, cy, cz - hz),
Vector3.new(cx + ix * 0.5, cy, cz - hz),
Vector3.new(cx + ix, cy, cz - hz),
Vector3.new(cx + ix + crRad * 0.707, cy, cz - iz - crRad * 0.707),
Vector3.new(cx + hx, cy, cz - iz),
Vector3.new(cx + hx, cy, cz - iz * 0.4),
Vector3.new(cx + hx, cy, cz + iz * 0.4),
Vector3.new(cx + hx, cy, cz + iz),
Vector3.new(cx + ix + crRad * 0.707, cy, cz + iz + crRad * 0.707),
Vector3.new(cx + ix, cy, cz + hz),
Vector3.new(cx + ix * 0.5, cy, cz + hz),
Vector3.new(cx, cy, cz + hz),
Vector3.new(cx - ix * 0.5, cy, cz + hz),
Vector3.new(cx - ix, cy, cz + hz),
Vector3.new(cx - ix - crRad * 0.707, cy, cz + iz + crRad * 0.707),
Vector3.new(cx - hx, cy, cz + iz),
Vector3.new(cx - hx, cy, cz + iz * 0.4),
Vector3.new(cx - hx, cy, cz - iz * 0.4),
Vector3.new(cx - hx, cy, cz - iz),
Vector3.new(cx - ix - crRad * 0.707, cy, cz - iz - crRad * 0.707),
Vector3.new(cx - ix, cy, cz - hz),
}
local bi, bd = 1, math.huge
for i, p in ipairs(pts) do
local dd = Vector3.new(p.X - r.Position.X, 0, p.Z - r.Position.Z).Magnitude
if dd < bd then bd = dd; bi = i end
end
local onTrk = (cfg and type(cfg.onTrack) == "function") and cfg.onTrack(r.Position) or (bd <= 6)
if not onTrk then
if S.Cfg.TrainAutoSprint ~= false or S.Cfg.InfStamina then setTrainSprint(true) end
S.Travel.walkTo(pts[bi], 4.0, function() return not S.Cfg.Train end)
end
local rcTrack = RaycastParams.new()
rcTrack.FilterType = Enum.RaycastFilterType.Exclude
rcTrack.RespectCanCollide = true
for k = 1, #pts do
if not S.Cfg.Train then break end
local pt = pts[((bi + k - 1) % #pts) + 1]
if S.Cfg.TrainAutoSprint ~= false or S.Cfg.InfStamina then
setTrainSprint(true)
else
local stVal = tonumber(lp:GetAttribute("Stamina")) or 100
if stVal > 30 then setTrainSprint(true) elseif stVal < 12 then setTrainSprint(false) end
end
local cr = S.hrp()
local segStartT = tick()
local lastProgP, lastProgT, lastMv = cr and cr.Position or pt, tick(), 0
while S.alive and S.Cfg.Train and tick() - segStartT < 6.0 do
cr = S.hrp(); local ch = S.hum()
if not cr or not ch or ch.Health <= 0 then break end
local flat = Vector3.new(pt.X - cr.Position.X, 0, pt.Z - cr.Position.Z)
if flat.Magnitude <= 5.0 then break end
if (cr.Position - lastProgP).Magnitude > 1.0 then
lastProgP = cr.Position
lastProgT = tick()
elseif tick() - lastProgT > 0.65 then
pcall(function() ch.Jump = true end)
S.Travel.walkTo(pt, 4.5, function() return not S.Cfg.Train end, 5)
break
end
if tick() - lastMv >= 0.1 then
lastMv = tick()
local dir = flat.Unit
local right = Vector3.new(-dir.Z, 0, dir.X)
rcTrack.FilterDescendantsInstances = { S.char() }
local hC = workspace:Raycast(cr.Position + Vector3.new(0, 0.2, 0), dir * 4.5, rcTrack)
local hL = workspace:Raycast(cr.Position + Vector3.new(0, 0.2, 0) - right * 1.15, dir * 4.2, rcTrack)
local hR = workspace:Raycast(cr.Position + Vector3.new(0, 0.2, 0) + right * 1.15, dir * 4.2, rcTrack)
local blk = (hC and hC.Instance and hC.Instance.CanCollide and hC)
or (hL and hL.Instance and hL.Instance.CanCollide and hL)
or (hR and hR.Instance and hR.Instance.CanCollide and hR)
local aimMove = Vector3.new(pt.X, cr.Position.Y, pt.Z)
if blk then
for _, deg in ipairs({ 45, -45, 75, -75, 105, -105 }) do
local rad = math.rad(deg)
local csA, snA = math.cos(rad), math.sin(rad)
local cand = Vector3.new(dir.X * csA - dir.Z * snA, 0, dir.X * snA + dir.Z * csA)
local r1 = workspace:Raycast(cr.Position + Vector3.new(0, 0.2, 0), cand * 6.0, rcTrack)
if not r1 or not r1.Instance or not r1.Instance.CanCollide then
aimMove = cr.Position + cand * 8.0
break
end
end
if blk.Position.Y <= cr.Position.Y + 1.6 then pcall(function() ch.Jump = true end) end
end
pcall(function() ch:MoveTo(aimMove) end)
end
task.wait(0.04)
end
end
setTrainSprint(false)
cultRuntime.runLaps = cultRuntime.runLaps + 1
end
task.wait(0.25)
end
S.ModeFns.DayLoop = function()
if not S.Cfg.DayLoop then return end
local clk = Lighting.ClockTime
local isNight = (clk >= 19 or clk < 5)
if isNight and S.Cfg.DayGrave then
if S.ModeFns.GraveOnce() then return end
end
if S.Cfg.DayTrap then S.ModeFns.TrapOnce() end
if S.Cfg.DayEle then
local ok, res = pcall(function() return S.R.EmInfo and S.R.EmInfo:InvokeServer() end)
if ok and type(res) == "table" and (res.Active or res.active or res.CanRent or res.canRent or res.Mine) then
S.ModeFns.ElephantOnce()
end
end
if S.Cfg.DayHerb then S.ModeFns.HerbOnce() end
task.wait(0.5)
end
S.spawnLoop(function()
task.wait(0.15)
if S.Cfg.Mine then S.ModeFns.Mine()
elseif S.Cfg.Delivery and S.ModeFns.Delivery then S.ModeFns.Delivery()
elseif S.Cfg.Salt and S.ModeFns.Salt then S.ModeFns.Salt()
elseif S.Cfg.Sugarcane and S.ModeFns.Sugarcane then S.ModeFns.Sugarcane()
elseif S.Cfg.Trap then S.ModeFns.Trap()
elseif S.Cfg.Herb then S.ModeFns.Herb()
elseif S.Cfg.Grave then S.ModeFns.Grave()
elseif S.Cfg.Elephant then S.ModeFns.Elephant()
elseif S.Cfg.Wood then S.ModeFns.Wood()
elseif S.Cfg.Sweep then S.ModeFns.Sweep()
elseif S.Cfg.Rice then S.ModeFns.Rice()
elseif S.Cfg.Train then S.ModeFns.Train()
else task.wait(0.25) end
end)
local watchLastPos, watchStillSince, lastSwings = nil, tick(), 0
S.spawnLoop(function()
task.wait(2)
if not (S.Cfg.Mine and S.Cfg.MineWatch) then
watchStillSince = tick()
return
end
local r = S.hrp()
if not r then return end
if not watchLastPos or (r.Position - watchLastPos).Magnitude > 2 or mineStats.swings ~= lastSwings then
watchLastPos = r.Position
lastSwings = mineStats.swings
watchStillSince = tick()
elseif tick() - watchStillSince >= (tonumber(S.Cfg.MineWatchStill) or 15) then
watchStillSince = tick()
if S.Cfg.MineWatchReset then
local h = S.hum(); if h then h.Health = 0 end
elseif S.Cfg.MineWatchRecover then
local h = S.hum(); if h then h.Jump = true end
S.Travel.stop()
end
end
end)
end)()
;(function()
local Deliv = { job = nil, offers = {}, completed = 0, earned = 0, status = "พร้อมรับงาน" }
S.Delivery = Deliv
local function getDeliveryNpcPos()
local f = workspace:FindFirstChild("ThaiDeliveryJob")
local npc = f and f:FindFirstChild("นายบุญมา")
if npc then
local ok, piv = pcall(function() return npc:GetPivot() end)
if ok and piv then return piv.Position end
end
return Vector3.new(-161, 16.9, -90)
end
local function resolvePlacePos(id)
local places = S.DeliveryCfg and S.DeliveryCfg.Places
local entry = places and places[id]
if entry and entry.Pos then
return entry.Pos, tostring(entry.Name or id)
end
return nil, tostring(id)
end
if S.R.DeliveryState and S.R.DeliveryState:IsA("RemoteEvent") then
S.trackConn(S.R.DeliveryState.OnClientEvent:Connect(function(st)
if type(st) ~= "table" then return end
if st.Job ~= nil then Deliv.job = st.Job
elseif st.Offers then Deliv.job = nil end
if type(st.Offers) == "table" then Deliv.offers = st.Offers end
if type(st.Notice) == "table" then
if st.Notice.Kind == "Done" then
Deliv.completed += 1
Deliv.earned += (tonumber(st.Notice.Wage or st.Notice.Pay) or 0)
Deliv.job = nil
elseif st.Notice.Kind == "Failed" or st.Notice.Kind == "Cancelled" then
Deliv.job = nil
end
end
end))
end
local function pickBestOffer(offers)
if type(offers) ~= "table" or #offers == 0 then return nil end
local mode = S.Cfg.DeliveryMode or "bestPay"
local best, bestScore = nil, (mode == "shortest") and math.huge or -math.huge
for _, of in ipairs(offers) do
if type(of) == "table" and of.Id then
if mode == "shortest" then
local d = (tonumber(of.Lead) or 0) + (tonumber(of.Distance) or 0)
if d < bestScore then bestScore = d; best = of end
else
local w = tonumber(of.Wage) or 0
if w > bestScore then bestScore = w; best = of end
end
end
end
return best
end
S.ModeFns.Delivery = function()
if not S.Cfg.Delivery then return end
if not S.R.DeliveryAct then S.R.DeliveryAct = S.rem("ThaiDeliveryJob", "Remotes", "DeliveryAction") end
if not S.R.DeliveryAct then
Deliv.status = "ไม่พบระบบส่งของในแมพนี้"
S.VUI.setStatus(Deliv.status)
task.wait(2)
return
end
local stopCheck = function() return not S.Cfg.Delivery end
if not Deliv.job then
local npcPos = getDeliveryNpcPos()
local r = S.hrp()
if not r or (r.Position - npcPos).Magnitude > 14 then
Deliv.status = "เดินทางไปรับงานส่งของ (นายบุญมา)..."
S.VUI.setStatus(Deliv.status)
if not S.Travel.goTo(npcPos, 8, "จุดรับงานส่งของ (นายบุญมา)", stopCheck, { dismountAtGoal = true }) then return end
end
if not S.Cfg.Delivery then return end
local okS, resOk, msgOrData, data3 = pcall(function() return S.R.DeliveryAct:InvokeServer("Sync") end)
if okS then
local tbl = (type(data3) == "table" and data3) or (type(msgOrData) == "table" and msgOrData) or (type(resOk) == "table" and resOk) or nil
if tbl then
if tbl.Job then Deliv.job = tbl.Job end
if type(tbl.Offers) == "table" then Deliv.offers = tbl.Offers end
end
end
if not Deliv.job then
local okR, rOk, rMsgOrTbl, rData3 = pcall(function() return S.R.DeliveryAct:InvokeServer("Refresh") end)
local rTbl = (type(rData3) == "table" and rData3) or (type(rMsgOrTbl) == "table" and rMsgOrTbl) or (type(rOk) == "table" and rOk) or nil
if okR and rTbl and type(rTbl.Offers) == "table" then
Deliv.offers = rTbl.Offers
end
local offer = pickBestOffer(Deliv.offers)
if offer then
Deliv.status = string.format("รับงาน: %s (฿%d)", tostring(offer.Pickup or ""), math.floor(tonumber(offer.Wage) or 0))
S.VUI.setStatus(Deliv.status)
local okA, aOk, aMsgOrTbl, aData3 = pcall(function() return S.R.DeliveryAct:InvokeServer("Accept", offer.Id) end)
local aTbl = (type(aData3) == "table" and aData3) or (type(aMsgOrTbl) == "table" and aMsgOrTbl) or nil
if okA and aOk == true then
if aTbl and aTbl.Job then Deliv.job = aTbl.Job
else
Deliv.job = { Id = offer.Id, State = "Pickup", Pickup = offer.Pickup, Dropoff = offer.Dropoff, Wage = offer.Wage }
end
elseif okA and aTbl and type(aTbl.Offers) == "table" then
Deliv.offers = aTbl.Offers
end
end
end
if not Deliv.job then task.wait(0.8); return end
end
local job = Deliv.job
if not job or not S.Cfg.Delivery then return end
local isCarrying = (job.State == "Carrying")
local targetKey = isCarrying and job.Dropoff or job.Pickup
local targetPos, targetName = resolvePlacePos(targetKey)
if not targetPos then
Deliv.job = nil
task.wait(0.5)
return
end
Deliv.status = (isCarrying and "นำส่ง: " or "ไปรับของ: ") .. targetName
S.VUI.setStatus(Deliv.status)
if not S.Travel.goTo(targetPos, 8, Deliv.status, stopCheck, { noReset = isCarrying, dismountAtGoal = true }) then return end
if not S.Cfg.Delivery then return end
task.wait(0.2)
local actionName = isCarrying and "Deliver" or "Pickup"
local okAct, actRes, actErr, actPayload = pcall(function() return S.R.DeliveryAct:InvokeServer(actionName, job.Id) end)
if okAct and actRes == true then
if actionName == "Pickup" then
job.State = "Carrying"
else
Deliv.completed += 1
Deliv.earned += (tonumber(job.Wage) or 0)
Deliv.job = nil
Deliv.status = string.format("ส่งสำเร็จ! (%d รอบ)", Deliv.completed)
S.VUI.setStatus(Deliv.status)
end
elseif okAct and type(actPayload) == "table" then
Deliv.job = actPayload.Job
elseif not okAct or actRes == false then
local errTxt = tostring(actErr or "")
if errTxt:find("ไม่พบงาน") or errTxt:find("หมดเวลา") then
Deliv.job = nil
end
task.wait(0.6)
end
task.wait(0.25)
end
local Salt = { gathered = 0, boiled = 0, busy = false, raw = 0, white = 0, status = "พร้อมทำนาเกลือ" }
S.Salt = Salt
local SALT_TOWN_POS = Vector3.new(4986.5, 29.9, 2901.1)
if S.R.SaltEvent and S.R.SaltEvent:IsA("RemoteEvent") then
S.trackConn(S.R.SaltEvent.OnClientEvent:Connect(function(kind, payload)
if kind == "start" then
Salt.busy = true
elseif kind == "stop" then
Salt.busy = false
elseif kind == "open" and type(payload) == "table" then
Salt.raw = tonumber(payload.raw) or Salt.raw
Salt.white = tonumber(payload.white) or Salt.white
end
end))
end
local function getSaltTown()
return workspace:FindFirstChild("SaltTradingTown_ทุ่งนาเกลือ")
end
function Salt.boilNow(manual)
if not S.R.SaltEvent then S.R.SaltEvent = S.rem("SaltFarm", "Event") end
local town = getSaltTown()
local boilery = town and town:FindFirstChild("SaltBoilery_โรงต้มเกลือ", true)
local bPos = boilery and boilery:GetPivot().Position or SALT_TOWN_POS
local stopCheck = function() return (not manual) and (not S.Cfg.Salt) end
Salt.status = "เดินไปโรงต้มเกลือ..."
S.VUI.setStatus(Salt.status)
if not S.Travel.goTo(bPos, 10, "โรงต้มเกลือ", stopCheck, { dismountAtGoal = true }) then return false end
town = getSaltTown()
boilery = town and town:FindFirstChild("SaltBoilery_โรงต้มเกลือ", true)
local prompt = boilery and boilery:FindFirstChildWhichIsA("ProximityPrompt", true)
if prompt and prompt.Enabled then Exec.triggerPrompt(prompt) end
task.wait(0.35)
local rawCnt = math.max(S.bagCount("RawSalt"), Salt.raw)
local ratio = (S.SaltCfg and tonumber(S.SaltCfg.Ratio)) or 2
local maxBatch = (S.SaltCfg and tonumber(S.SaltCfg.MaxBatch)) or 30
local batch = math.min(math.floor(rawCnt / ratio), maxBatch)
if batch >= 1 and S.R.SaltEvent then
Salt.status = string.format("กำลังต้มเกลือขาว x%d...", batch)
S.VUI.setStatus(Salt.status)
Salt.busy = true
pcall(function() S.R.SaltEvent:FireServer("boil", batch) end)
local t0 = tick()
local maxW = batch * ((S.SaltCfg and tonumber(S.SaltCfg.StirTime)) or 1.6) + 4
while S.alive and Salt.busy and tick() - t0 < maxW do
if not manual and not S.Cfg.Salt then break end
task.wait(0.15)
end
Salt.busy = false
Salt.boiled += batch
S.refreshInv(true)
return true
elseif manual then
S.VUI.notify("เกลือดิบไม่พอต้ม (ต้องมีอย่างน้อย 2 ชิ้น)", 3)
end
return false
end
S.ModeFns.Salt = function()
if not S.Cfg.Salt then return end
local stopCheck = function() return not S.Cfg.Salt end
local r = S.hrp()
if not r then task.wait(0.3); return end
if (r.Position - SALT_TOWN_POS).Magnitude > 600 or not getSaltTown() then
Salt.status = "เดินทางไปทุ่งนาเกลือ..."
S.VUI.setStatus(Salt.status)
if not S.Travel.goTo(SALT_TOWN_POS, 25, "ทุ่งนาเกลือ", stopCheck, { dismountAtGoal = true }) then return end
end
task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(SALT_TOWN_POS, 4) end) end)
local town = getSaltTown()
if not town then task.wait(0.8); return end
local rawCnt = S.bagCount("RawSalt")
local used, cap = S.bagUsed()
if S.Cfg.SaltAutoBoil and rawCnt >= 20 then
Salt.boilNow(false)
return
end
if S.Cfg.SellWhenFull and used >= cap then
if S.Cfg.SaltAutoBoil and rawCnt >= 2 then Salt.boilNow(false) end
S.doSell(false)
return
end
local gatherCands = {}
for _, subName in ipairs({ "SaltGather_จุดเก็บเกลือ", "SaltMounds", "SaltCrust" }) do
local sub = town:FindFirstChild(subName, true)
if sub then
for _, d in ipairs(sub:GetDescendants()) do
if d:IsA("ProximityPrompt") and d.Enabled and not d:GetAttribute("SaltBoil") then
local p = d.Parent
local pos = (p and p:IsA("Attachment") and p.WorldPosition)
or (p and p:IsA("BasePart") and p.Position)
or (p and p:IsA("Model") and p:GetPivot().Position)
if pos then
table.insert(gatherCands, { pr = d, pos = pos })
end
end
end
end
end
if #gatherCands == 0 then
local fields = town:FindFirstChild("A_เขตนาเกลือ_SaltFields", true)
local fPos = fields and fields:GetPivot().Position or SALT_TOWN_POS
Salt.status = "รอจุดเก็บเกลือรีเฟรช..."
S.VUI.setStatus(Salt.status)
S.Travel.walkTo(fPos, 15, stopCheck)
task.wait(1.0)
return
end
r = S.hrp()
if not r then return end
table.sort(gatherCands, function(a, b)
return (a.pos - r.Position).Magnitude < (b.pos - r.Position).Magnitude
end)
local target = gatherCands[1]
Salt.status = "เดินไปเก็บเกลือ..."
S.VUI.setStatus(Salt.status)
S.Travel.walkTo(target.pos, 7, stopCheck)
if not S.Cfg.Salt then return end
if target.pr and target.pr.Parent and target.pr.Enabled then
Salt.busy = true
Exec.triggerPrompt(target.pr)
local t0 = tick()
while S.alive and S.Cfg.Salt and Salt.busy and tick() - t0 < 3.4 do
task.wait(0.1)
end
Salt.busy = false
Salt.gathered += 1
end
task.wait(0.15)
end
local Sugar = { cut = 0, status = "พร้อมตัดอ้อย" }
S.Sugarcane = Sugar
local SUGAR_POS = Vector3.new(-1118, 27, 1021)
S.ModeFns.Sugarcane = function()
if not S.Cfg.Sugarcane then return end
local stopCheck = function() return not S.Cfg.Sugarcane end
local used, cap = S.bagUsed()
if S.Cfg.SellWhenFull and used >= cap then
S.doSell(false)
return
end
local r = S.hrp()
if not r or (r.Position - SUGAR_POS).Magnitude > 260 then
Sugar.status = "เดินทางไปไร่อ้อย..."
S.VUI.setStatus(Sugar.status)
if not S.Travel.goTo(SUGAR_POS, 20, "ไร่อ้อย", stopCheck, { dismountAtGoal = true }) then return end
end
task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(SUGAR_POS, 4) end) end)
local field = workspace:FindFirstChild("SugarcaneField_1800")
local spots = workspace:FindFirstChild("SugarcaneCutSpots")
local cands = {}
for _, root in ipairs({ spots, field }) do
if root then
for _, d in ipairs(root:GetDescendants()) do
if d:IsA("ProximityPrompt") and d.Enabled then
local p = d.Parent
local pos = (p and p:IsA("Attachment") and p.WorldPosition)
or (p and p:IsA("BasePart") and p.Position)
or (p and p:IsA("Model") and p:GetPivot().Position)
if pos then table.insert(cands, { pr = d, pos = pos }) end
end
end
end
end
if #cands == 0 then
Sugar.status = "รอต้นอ้อยเกิดใหม่..."
S.VUI.setStatus(Sugar.status)
task.wait(1.2)
return
end
r = S.hrp()
if not r then return end
table.sort(cands, function(a, b)
return (a.pos - r.Position).Magnitude < (b.pos - r.Position).Magnitude
end)
local best = cands[1]
Sugar.status = "เดินไปตัดอ้อย..."
S.VUI.setStatus(Sugar.status)
S.Travel.walkTo(best.pos, 7, stopCheck)
if not S.Cfg.Sugarcane then return end
if best.pr and best.pr.Parent and best.pr.Enabled then
Exec.triggerPrompt(best.pr)
Sugar.cut += 1
task.wait(0.8)
end
task.wait(0.15)
end
end)()
;(function()
local NF = { found = 0, collected = 0, status = "พร้อมหาเขี้ยวพญานาค", activeSpot = nil, patrolIdx = 1, priorityZone = nil }
S.NagaFang = NF
local FALLBACK_ZONES = {
mine = {
town = "เหมืองผาแดง",
points = {
Vector3.new(-5068, 184.9, -3896),
Vector3.new(-5238, 191.8, -3958),
Vector3.new(-5322, 220.0, -3653),
Vector3.new(-5079, 203.9, -3828),
Vector3.new(-5136, 180.4, -3920),
Vector3.new(-5378, 194.0, -4003),
},
},
peak = {
town = "ยอดเขาพญานาค",
points = {
Vector3.new(159, 390.5, -7012),
Vector3.new(-3, 369.9, -7131),
Vector3.new(91, 373.4, -7055),
Vector3.new(6, 375.1, -7049),
Vector3.new(199, 386.3, -7138),
Vector3.new(-206, 327.5, -7160),
Vector3.new(-123, 410.0, -7249),
},
},
fort = {
town = "ป้อมด่านเหนือ",
points = { Vector3.new(5943, 60, -6957), Vector3.new(5887, 459, -6990) },
},
waterfall = {
town = "น้ำตกตะวันตก",
points = {
Vector3.new(-4115, 101.8, -355),
Vector3.new(-4378, 168, -255),
Vector3.new(-4232, 148.8, -166),
Vector3.new(-4342, 169.2, -349),
Vector3.new(-4405, 170, -397),
Vector3.new(-4088, 101.5, -219),
Vector3.new(-4294, 185.3, -122),
},
},
lake = {
town = "บ้านริมบึง",
points = {
Vector3.new(4936, 24.9, -92),
Vector3.new(4450, 26.8, -41),
Vector3.new(4605, 23, 259),
Vector3.new(4522, 26.5, 198),
Vector3.new(4501, 31.9, 335),
Vector3.new(4512, 25.4, 89),
Vector3.new(4831, 21.5, 240),
},
},
salt = {
town = "ทุ่งนาเกลือ",
points = {
Vector3.new(4956, 16, 3178),
Vector3.new(5159, 16, 2802),
Vector3.new(5214, 16, 3189),
Vector3.new(4775, 15.7, 2796),
Vector3.new(4946, 17.6, 2703),
Vector3.new(5348, 16, 3031),
},
},
}
local function getNagaFangZones()
local zones = {}
local order = {}
if S.Cfg.NagaDropsAuto then
order = { "mine", "peak", "fort", "waterfall", "lake", "salt", "hunter", "bandit", "crater", "temple", "nagacave", "farm" }
else
if S.Cfg.NagaFangAuto then
for _, z in ipairs({ "mine", "peak", "fort" }) do table.insert(order, z) end
end
if S.Cfg.NagaScaleAuto then
for _, z in ipairs({ "waterfall", "lake", "salt" }) do table.insert(order, z) end
end
if #order == 0 then
order = { "mine", "peak", "fort", "waterfall", "lake", "salt" }
end
end
local cfg = S.NagaBossCfg
if cfg and type(cfg.Zones) == "table" then
if NF.priorityZone and cfg.Zones[NF.priorityZone] then
table.insert(zones, { id = NF.priorityZone, data = cfg.Zones[NF.priorityZone] })
end
for _, zId in ipairs(order) do
if zId ~= NF.priorityZone and cfg.Zones[zId] and type(cfg.Zones[zId].points) == "table" then
table.insert(zones, { id = zId, data = cfg.Zones[zId] })
end
end
end
if #zones == 0 then
for _, zId in ipairs(order) do
if FALLBACK_ZONES[zId] then
table.insert(zones, { id = zId, data = FALLBACK_ZONES[zId] })
end
end
end
return zones
end
local NAGA_DROP_IDS = {
naga_fang = "เขี้ยวพญานาค", naga_scale = "เกล็ดพญานาค", naga_claw = "เล็บพญานาค",
naga_crest = "เศษหงอนนาคราช", naga_core = "แก่นเกล็ดนาคราช",
}
local function getNagaObjLabel(inst)
if not inst then return "ของพญานาค" end
local fid = tostring(inst:GetAttribute("FragmentId") or inst:GetAttribute("ItemId") or inst:GetAttribute("Id") or ""):lower()
if NAGA_DROP_IDS[fid] then return NAGA_DROP_IDS[fid] end
local nm = inst.Name:lower()
if fid == "naga_scale" or nm:find("nagascale", 1, true) or inst.Name:find("เกล็ดพญานาค", 1, true) then return "เกล็ดพญานาค" end
if fid == "naga_fang" or nm:find("nagafang", 1, true) or inst.Name:find("เขี้ยวพญานาค", 1, true) then return "เขี้ยวพญานาค" end
return "ของพญานาค"
end
local function isNagaStaticPropPath(fn)
return fn:find("NagaBossWorld.Altars", 1, true)
or fn:find("NagaBossWorld.Seal", 1, true)
or fn:find("NagaBossWorld.Decor", 1, true)
or fn:find("NagaBossWorld.SummonAltar", 1, true)
or fn:find("YodKhaoPhayanak.Architecture", 1, true)
or fn:find("YodKhaoPhayanak.PhayanakStatues", 1, true)
or fn:find("YodKhaoPhayanak.Environment", 1, true)
or fn:find("YodKhaoPhayanak.TerrainDetails", 1, true)
or fn:find("NagaSecretCave.CaveEntrance", 1, true)
or fn:find("NagaSecretCave.NagaStoneGate", 1, true)
or fn:find("NagaSecretCave.CaveEntranceHall", 1, true)
or fn:find("NagaSecretCave.NagaKingdom", 1, true)
or fn:find("NagaSecretCave.NagaThroneRoom", 1, true)
or fn:find("NagaSecretCave.NagaStatues", 1, true)
or fn:find("NagaSecretCave.Decorations", 1, true)
or fn:find("NagaSecretCave.Environment", 1, true)
or fn:find("GoldenNaga.", 1, true)
or fn:find("บูชาพญานาค", 1, true)
end
local function isNagaFangObject(inst, espAll)
if not inst or not inst.Parent or not inst:IsDescendantOf(workspace) then return false end
local fn = inst:GetFullName()
if isNagaStaticPropPath(fn) then return false end
local fid = tostring(inst:GetAttribute("FragmentId") or inst:GetAttribute("ItemId") or inst:GetAttribute("Id") or ""):lower()
local allDrops = espAll or (S.Cfg.NagaDropsAuto == true)
local wantFang = espAll or (S.Cfg.NagaFangAuto == true)
local wantScale = espAll or (S.Cfg.NagaScaleAuto == true)
if wantFang and (fid == "naga_fang" or fid == "nagafang") then return true end
if wantScale and (fid == "naga_scale" or fid == "nagascale") then return true end
if allDrops and NAGA_DROP_IDS[fid] then return true end
local inPickupFolder = fn:find("NagaBossWorld.Fragments", 1, true) ~= nil or fn:find("ThaiBagPickups.", 1, true) ~= nil
or CollectionService:HasTag(inst, "NagaFragment") or CollectionService:HasTag(inst, "NagaFang")
or CollectionService:HasTag(inst, "NagaScale") or CollectionService:HasTag(inst, "FragmentPickup")
local nm = inst.Name:lower()
local isExactDropName = (nm == "naga_fang" or nm == "nagafang" or nm == "naga_scale" or nm == "nagascale"
or nm == "naga_claw" or nm == "nagaclaw" or nm == "naga_crest" or nm == "nagacrest"
or nm == "naga_core" or nm == "nagacore" or nm == "naga_spirit" or nm == "nagaspirit"
or inst.Name:find("เขี้ยวพญานาค", 1, true) ~= nil or inst.Name:find("เกล็ดพญานาค", 1, true) ~= nil
or inst.Name:find("เล็บพญานาค", 1, true) ~= nil or inst.Name:find("หงอนนาคราช", 1, true) ~= nil
or inst.Name:find("แก่นเกล็ด", 1, true) ~= nil)
if inPickupFolder and (isExactDropName or inst:IsA("BasePart") or inst:IsA("Model") or inst:IsA("ProximityPrompt")) then
if wantFang and (nm:find("fang", 1, true) or inst.Name:find("เขี้ยว", 1, true)) then return true end
if wantScale and (nm:find("scale", 1, true) or inst.Name:find("เกล็ด", 1, true)) then return true end
if allDrops then return true end
end
if isExactDropName then
local hasPr = inst:IsA("ProximityPrompt") or (inst:FindFirstChildWhichIsA("ProximityPrompt", true) ~= nil) or inPickupFolder
if hasPr then
if wantFang and (nm:find("fang", 1, true) or inst.Name:find("เขี้ยว", 1, true)) then return true end
if wantScale and (nm:find("scale", 1, true) or inst.Name:find("เกล็ด", 1, true)) then return true end
if allDrops then return true end
end
end
if inst:IsA("ProximityPrompt") and inst.Enabled then
local ot = tostring(inst.ObjectText) .. " " .. tostring(inst.ActionText)
if ot:find("ศิลาจารึก", 1, true) or ot:find("บูชา", 1, true) or ot:find("อัญเชิญ", 1, true) or ot:find("เปิดผนึก", 1, true) or ot:find("วาง", 1, true) then
return false
end
if wantFang and (ot:find("เขี้ยวพญานาค", 1, true) or ot:find("naga_fang", 1, true)) then return true end
if wantScale and (ot:find("เกล็ดพญานาค", 1, true) or ot:find("naga_scale", 1, true)) then return true end
if allDrops and (ot:find("เขี้ยวพญานาค", 1, true) or ot:find("เกล็ดพญานาค", 1, true) or ot:find("เล็บพญานาค", 1, true)
or ot:find("หงอนนาคราช", 1, true) or ot:find("แก่นเกล็ด", 1, true) or ot:find("เก็บ", 1, true)) then
return true
end
end
return false
end
local nfLiveCache = {}
local lastFullNfScan = 0
local NF_FOLDERS = { "NagaBossWorld", "ThaiBagPickups", "MiningOres", "OreSpawnPoints" }
S.trackConn(workspace.DescendantAdded:Connect(function(d)
if isNagaFangObject(d, true) then
nfLiveCache[d] = true
end
end))
function NF.findLive(cacheOnly, espMode)
local r = S.hrp()
local best, bestD = nil, math.huge
local seen = {}
local acceptAll = espMode == true
for _, tag in ipairs({ "NagaFragment", "NagaFang", "NagaScale", "FragmentPickup" }) do
for _, d in ipairs(CollectionService:GetTagged(tag)) do
if isNagaFangObject(d, acceptAll) and not seen[d] then
seen[d] = true
nfLiveCache[d] = true
end
end
end
for obj in pairs(nfLiveCache) do
if isNagaFangObject(obj, true) then
if isNagaFangObject(obj, acceptAll) then seen[obj] = true end
else
nfLiveCache[obj] = nil
end
end
for _, fn in ipairs(NF_FOLDERS) do
local f = workspace:FindFirstChild(fn)
if f then
for _, d in ipairs(f:GetDescendants()) do
if isNagaFangObject(d, acceptAll) and not seen[d] then
seen[d] = true
nfLiveCache[d] = true
end
end
end
end
local now = os.clock()
if not cacheOnly and (now - lastFullNfScan) >= 10 then
lastFullNfScan = now
for _, d in ipairs(workspace:GetDescendants()) do
if isNagaFangObject(d, true) then
nfLiveCache[d] = true
if isNagaFangObject(d, acceptAll) and not seen[d] then
seen[d] = true
end
end
end
end
for obj in pairs(seen) do
local pr = obj:IsA("ProximityPrompt") and obj or obj:FindFirstChildWhichIsA("ProximityPrompt", true)
local host = (pr and pr.Parent) or obj
local pos = (host:IsA("Attachment") and host.WorldPosition)
or (host:IsA("BasePart") and host.Position)
or (host:IsA("Model") and host:GetPivot().Position)
or (obj:IsA("BasePart") and obj.Position)
or (obj:IsA("Model") and obj:GetPivot().Position)
if pos and (not pr or pr.Enabled) then
local d = r and (pos - r.Position).Magnitude or 0
if d < bestD then
bestD = d
best = { obj = obj, pr = pr, pos = pos, label = getNagaObjLabel(obj) }
end
end
end
NF.activeSpot = best
return best
end
if S.R.NagaBossEvent and S.R.NagaBossEvent:IsA("RemoteEvent") then
S.trackConn(S.R.NagaBossEvent.OnClientEvent:Connect(function(kind, msg)
if type(msg) ~= "string" then return end
local cfg = S.NagaBossCfg
if kind == "Rumor" or kind == "Banner" or kind == "Toast" then
local hasFangHint = msg:find("เขี้ยว", 1, true) ~= nil
local hasScaleHint = msg:find("เกล็ด", 1, true) ~= nil
local hasNagaHint = msg:find("พญานาค", 1, true) ~= nil or msg:find("นาคราช", 1, true) ~= nil
if cfg and type(cfg.Zones) == "table" then
for zId, zInfo in pairs(cfg.Zones) do
if (zInfo.town and msg:find(zInfo.town, 1, true)) or (zInfo.rumor and msg == zInfo.rumor) then
local isScaleZone = (zId == "waterfall" or zId == "lake" or zId == "salt")
local isFangZone = (zId == "mine" or zId == "peak" or zId == "fort")
if isFangZone or isScaleZone or hasFangHint or hasScaleHint or hasNagaHint then
NF.priorityZone = zId
if S.Cfg.NagaScaleAuto and (isScaleZone or hasScaleHint) then
S.VUI.notify("ข่าวลือเกล็ดพญานาค: " .. tostring(zInfo.town or zId) .. "!", 4)
elseif S.Cfg.NagaFangAuto and (isFangZone or hasFangHint) then
S.VUI.notify("ข่าวลือเขี้ยวพญานาค: " .. tostring(zInfo.town or zId) .. "!", 4)
elseif S.Cfg.NagaDropsAuto then
S.VUI.notify("ข่าวลือของพญานาค: " .. tostring(zInfo.town or zId) .. "!", 4)
end
break
end
end
end
elseif (hasFangHint and S.Cfg.NagaFangAuto) or (hasScaleHint and S.Cfg.NagaScaleAuto) or (hasNagaHint and S.Cfg.NagaDropsAuto) then
S.VUI.notify("พบประกาศของพญานาค! กำลังมุ่งหน้าไปค้นหา...", 4)
end
end
end))
end
S.spawnLoop(function()
task.wait(0.45)
local nagaActive = (S.Cfg.NagaFangAuto == true or S.Cfg.NagaScaleAuto == true or S.Cfg.NagaDropsAuto == true)
if not nagaActive then return end
local stopCheck = function() return not (S.Cfg.NagaFangAuto or S.Cfg.NagaScaleAuto or S.Cfg.NagaDropsAuto) end
local r = S.hrp()
if not r then return end
local fang = NF.findLive()
if fang then
if S.mode then S.setMode(S.mode, false) end
if S.Cfg.AutoFish or S.Cfg.FishBoat then S.Cfg.AutoFish = false; S.Cfg.FishBoat = false end
if S.anyHuntOn and S.anyHuntOn() then
if S.clearHuntToggles then S.clearHuntToggles(false) end
end
NF.found += 1
local label = fang.label or (S.Cfg.NagaDropsAuto and "ของพญานาค" or (S.Cfg.NagaScaleAuto and not S.Cfg.NagaFangAuto and "เกล็ดพญานาค" or "เขี้ยวพญานาค"))
NF.status = string.format("พบ%s! (%.0f m)", label, (fang.pos - r.Position).Magnitude)
S.VUI.setStatus(NF.status)
S.VUI.notify("พบ" .. label .. " กำลังหยุดงานอื่นและวิ่งไปเก็บ...", 3.5)
if S.Travel.goTo(fang.pos, 6, label, stopCheck, { dismountAtGoal = true }) then
if S.Travel.isMounted() then S.Travel.dismountHorse() end
S.Travel.walkTo(fang.pos, 3.8, stopCheck, 15)
fang = NF.findLive() or fang
if fang.pr and fang.pr.Parent and fang.pr.Enabled then
NF.status = "กำลังเก็บ" .. label
S.VUI.setStatus(NF.status)
Exec.triggerPrompt(fang.pr)
NF.collected += 1
NF.priorityZone = nil
S.refreshInv(true)
S.VUI.notify("เก็บ" .. label .. " สำเร็จ! (รวม " .. NF.collected .. ")", 4)
end
end
return
end
if S.mode or S.Cfg.Mine or S.Cfg.Wood or S.Cfg.Rice or S.Cfg.Delivery or S.Cfg.Salt or S.Cfg.Sugarcane or S.Cfg.FishBoat or S.Cfg.AutoFish or (S.anyHuntOn and S.anyHuntOn()) then
if S.Cfg.NagaDropsAuto then
if S.mode then S.setMode(S.mode, false) end
S.Cfg.AutoFish, S.Cfg.FishBoat = false, false
if S.clearHuntToggles then S.clearHuntToggles(false) end
else
return
end
end
if not NF.priorityZone then
local nb = ReplicatedStorage:FindFirstChild("NagaBoss")
if nb then
for i = 1, 5 do
local z = tostring(nb:GetAttribute("Frag" .. i .. "Zone") or "")
if z ~= "" and ((tonumber(lp:GetAttribute("NagaFrag_" .. i)) or 0) == 0 or S.Cfg.NagaDropsAuto) then
NF.priorityZone = z
break
end
end
end
end
local pts = {}
local cfg = S.NagaBossCfg
if S.Cfg.NagaDropsAuto and cfg and type(cfg.Zones) == "table" then
for zId, zData in pairs(cfg.Zones) do
if type(zData.points) == "table" then
for _, pt in ipairs(zData.points) do
table.insert(pts, { pt = pt, town = tostring(zData.town or zId), zId = zId })
end
end
end
end
if #pts == 0 then
for _, z in ipairs(getNagaFangZones()) do
local plist = z.data and z.data.points
if type(plist) == "table" then
for _, pt in ipairs(plist) do
table.insert(pts, { pt = pt, town = tostring(z.data.town or z.id), zId = z.id })
end
end
end
end
if #pts == 0 then return end
if NF.patrolIdx > #pts then NF.patrolIdx = 1 end
local target = pts[NF.patrolIdx]
NF.patrolIdx = (NF.patrolIdx % #pts) + 1
local searchName = S.Cfg.NagaDropsAuto and "ของพญานาค" or ((S.Cfg.NagaScaleAuto and not S.Cfg.NagaFangAuto) and "เกล็ดพญานาค" or "เขี้ยวพญานาค")
NF.status = "ลาดตระเวนหา" .. searchName .. ": " .. target.town
S.VUI.setStatus(NF.status)
task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(target.pt, 2) end) end)
S.Travel.goTo(target.pt, 18, "หา" .. searchName .. " (" .. target.town .. ")", function()
if stopCheck() then return true end
if NF.findLive() ~= nil then return true end
return false
end, { keepMounted = (S.Cfg.HuntUseHorse ~= false) })
task.wait(0.25)
end)
end)()
;(function()
local function isKnownActiveBossModel(m)
local gbw = workspace:FindFirstChild("GarudaBossWorld")
if CollectionService:HasTag(m, "GarudaWorldBoss") or CollectionService:HasTag(m, "GarudaBoss") or (gbw ~= nil and m:IsDescendantOf(gbw)) then
local gb = ReplicatedStorage:FindFirstChild("GarudaBoss")
local gst = gb and tostring(gb:GetAttribute("State") or "") or ""
return gst ~= "Idle" and gst ~= "Dead"
end
local tsw = workspace:FindFirstChild("TigerSpiritBossWorld")
if CollectionService:HasTag(m, "TigerSpiritBoss") or CollectionService:HasTag(m, "WereTiger") or (tsw ~= nil and m:IsDescendantOf(tsw)) then
local ts = ReplicatedStorage:FindFirstChild("TigerSpiritBoss")
local tst = ts and tostring(ts:GetAttribute("State") or "") or ""
return tst == "Active" or tst == "Dying"
end
local nbw = workspace:FindFirstChild("NagaBossWorld")
if CollectionService:HasTag(m, "NagaKingBoss") or (nbw ~= nil and m:IsDescendantOf(nbw)) then
local nb = ReplicatedStorage:FindFirstChild("NagaBoss")
local nst = nb and tostring(nb:GetAttribute("EventState") or "") or ""
local nhp = nb and tonumber(nb:GetAttribute("Health")) or 0
return nst == "Fight" and nhp > 0
end
return CollectionService:HasTag(m, "BoneKing") or CollectionService:HasTag(m, "JaradeeBoss") or CollectionService:HasTag(m, "PretaBoss")
end
local function getMobParts(m, wantHead)
if not m or not m.Parent or not m:IsDescendantOf(workspace) then return false end
if Players:GetPlayerFromCharacter(m) then return false end
local mn = m.Name
local mnl = mn:lower()
if mn == "Altar" or mn == "Seal" or mn == "Decor" or mn == "Fragments" or mn == "SummonAltar" or mn == "BountyBoard"
or mnl:sub(1, 6) == "altar_" or mnl == "pedestal" or mnl == "guidetablet" or mnl == "sealfx" then
return false
end
local fnLow = m:GetFullName():lower()
if fnLow:find("nagabossworld.altars", 1, true) or fnLow:find("nagabossworld.seal", 1, true)
or fnLow:find("nagabossworld.decor", 1, true) or fnLow:find("nagabossworld.fragments", 1, true)
or fnLow:find("nagabossworld.summonaltar", 1, true) then
return false
end
local st = tostring(m:GetAttribute("State") or "")
if st == "Dead" or m:GetAttribute("Dead") == true then return false end
local hp = tonumber(m:GetAttribute("HP"))
if hp == nil then hp = tonumber(m:GetAttribute("Health")) end
local h = m:FindFirstChildOfClass("Humanoid")
if (hp ~= nil and hp <= 0) or (h and h.Health <= 0) then return false end
if h == nil and hp == nil and not isKnownActiveBossModel(m) then return false end
local r = m:FindFirstChild("RootPart")
or m:FindFirstChild("GarudaRoot")
or m:FindFirstChild("NagaRoot")
or m:FindFirstChild("BoarRoot")
or m:FindFirstChild("TigerRoot")
or m:FindFirstChild("CrocRoot")
or m:FindFirstChild("DeerRoot")
or m:FindFirstChild("HumanoidRootPart")
or m:FindFirstChild("Torso")
or m:FindFirstChild("UpperTorso")
or m.PrimaryPart
or m:FindFirstChildWhichIsA("BasePart", true)
if not r or r.Position.Y < -55 then return false end
local aimPart = r
if wantHead then
local head = m:FindFirstChild("Head")
if head and head:IsA("BasePart") and head.CanQuery ~= false then
aimPart = head
else
local bestPart, bestScore = nil, -1e9
for _, d in ipairs(m:GetDescendants()) do
if d:IsA("BasePart") and d.CanQuery ~= false and d.Position.Y > -50 then
local ln = d.Name:lower()
local sc = math.max(d.Size.X, d.Size.Y, d.Size.Z)
if ln:find("head", 1, true) then sc = sc + 200
elseif ln:find("sarco", 1, true) or ln:find("body", 1, true) or ln:find("torso", 1, true) then sc = sc + 100 end
if ln:find("root", 1, true) then sc = sc - 50 end
if sc > bestScore then
bestScore = sc
bestPart = d
end
end
end
aimPart = bestPart or head or r
end
end
return true, r, h, aimPart
end
local function isBossOrSamingTiger(m)
if not m then return false end
if CollectionService:HasTag(m, "TigerSpiritBoss") or CollectionService:HasTag(m, "WereTiger") then return true end
if CollectionService:HasTag(m, "GarudaWorldBoss") or CollectionService:HasTag(m, "GarudaBoss") or CollectionService:HasTag(m, "NagaKingBoss") or CollectionService:HasTag(m, "BoneKing") or CollectionService:HasTag(m, "JaradeeBoss") or CollectionService:HasTag(m, "PretaBoss") then
return false
end
local fn = m:GetFullName()
if fn:find("TigerSpiritBossWorld", 1, true) then return true end
if fn:find("GarudaBossWorld", 1, true) or fn:find("NagaBossWorld", 1, true) or fn:find("PretaBoss", 1, true) then return false end
local nm = (m.Name .. " " .. tostring(m:GetAttribute("DisplayName") or "")):lower()
return nm:find("สมิง", 1, true) ~= nil
or nm:find("saming", 1, true) ~= nil
or nm:find("weretiger", 1, true) ~= nil
or nm:find("were_tiger", 1, true) ~= nil
end
local function getMobList(kinds)
local out = {}
local seen = {}
local map = {
boar = { folders = { "WildBoarHerds" }, tags = { "WildBoar" } },
deer = { folders = { "ForestDeerHerd" }, tags = { "ForestDeer" } },
snake = { folders = { "Snakes" }, tags = { "Snake" } },
tiger = { folders = { "ForestTigers" }, tags = { "ForestTiger" } },
croc = { folders = { "Crocodiles" }, tags = { "Crocodile" } },
preta = { folders = { "PretaBoss" }, tags = { "PretaBoss" } },
garuda = { folders = { "GarudaBossWorld", "ครุฑ2" }, tags = { "GarudaWorldBoss" } },
boss = {
folders = { "PretaBoss", "BoneKing", "Jaradee", "TigerSpiritBossWorld", "NagaBossWorld", "GarudaBossWorld", "ครุฑ2" },
tags = { "PretaBoss", "BoneKing", "JaradeeBoss", "GarudaWorldBoss", "TigerSpiritBoss", "NagaKingBoss" },
},
}
for _, k in ipairs(kinds) do
local cfg = map[k]
if cfg then
local function tryAdd(m)
if seen[m] then return end
if k == "tiger" and isBossOrSamingTiger(m) then return end
if (k == "boss" or k == "preta") and (CollectionService:HasTag(m, "PretaBoss") or m.Name == "Preta") then
local clk = Lighting.ClockTime
if tostring(m:GetAttribute("State") or "") == "Idle" and (clk >= 5 and clk < 19) then return end
end
local ok, r, h, aim = getMobParts(m, true)
if ok then seen[m] = true; table.insert(out, { kind = k, m = m, r = r, h = h, aim = aim }) end
end
for _, fName in ipairs(cfg.folders) do
local f = workspace:FindFirstChild(fName)
if f then
if f:IsA("Model") then
tryAdd(f)
else
for _, m in ipairs(f:GetDescendants()) do
if m:IsA("Model") then tryAdd(m) end
end
end
end
end
for _, tName in ipairs(cfg.tags) do
for _, m in ipairs(CollectionService:GetTagged(tName)) do
if m:IsA("Model") then tryAdd(m) end
end
end
end
end
return out
end
local gunEmptyUntil = {}
local function recordPredShot(weap, observedLoaded)
S.Croc.predShots = S.Croc.predShots or {}
if type(observedLoaded) ~= "number" then return end
local cur = S.Croc.predShots[weap]
if cur and observedLoaded == cur.lastLoaded and (tick() - cur.at) < 1.25 then
cur.count = cur.count + 1
cur.at = tick()
else
S.Croc.predShots[weap] = { count = 1, lastLoaded = observedLoaded, at = tick() }
end
end
local function getEffectiveClip(weap, rawLoaded)
if type(rawLoaded) ~= "number" then return rawLoaded end
local cur = S.Croc.predShots and S.Croc.predShots[weap]
if not cur then return rawLoaded end
if rawLoaded ~= cur.lastLoaded or (tick() - cur.at) >= 1.25 then
S.Croc.predShots[weap] = nil
return rawLoaded
end
return math.max(0, rawLoaded - (cur.count or 0))
end
local function getToolAmmoCounts(weap, tool)
local ammoInfo = S.AMMO[weap]
if not ammoInfo then return 1, 1, false end
local loaded, reserve, sawAttr = nil, nil, false
for i, attrName in ipairs(ammoInfo) do
local v = lp:GetAttribute(attrName)
if v == nil and tool then v = tool:GetAttribute(attrName) end
if v ~= nil then
sawAttr = true
if i % 2 == 1 then loaded = tonumber(v) or loaded
else reserve = tonumber(v) or reserve end
end
end
if tool then
for _, k in ipairs({ "Loaded", "Ammo", "Mag", "Clip" }) do
local tv = tool:GetAttribute(k)
if tv ~= nil then
sawAttr = true
loaded = loaded or tonumber(tv)
end
end
end
if loaded ~= nil then
loaded = getEffectiveClip(weap, loaded)
end
return loaded, reserve, sawAttr
end
local function gunHasAmmo(weap)
if gunEmptyUntil[weap] and tick() < gunEmptyUntil[weap] then return false end
local c = S.char()
local tool = c and c:FindFirstChild(weap)
local loaded, reserve, sawAttr = getToolAmmoCounts(weap, tool)
if not sawAttr then
return true
end
return ((loaded or 0) > 0 or (reserve or 0) > 0)
end
local PASSIVE_PREY = { boar = true, deer = true }
local SWORD_BASE_RANK = {
TigerRankSword = 30,
Sword = 20,
}
function S.getBestOwnedSword()
local bestName, bestScore = nil, -1
local function evalSword(name, dmgHint)
if not name or not S.hasTool(name) then return end
local sc = tonumber(dmgHint) or SWORD_BASE_RANK[name]
if not sc then
local rsMod = ReplicatedStorage:FindFirstChild(name)
if rsMod then
for _, ch in ipairs(rsMod:GetChildren()) do
if ch:IsA("ModuleScript") and ch.Name:lower():find("config") then
local okC, cfgT = pcall(require, ch)
if okC and type(cfgT) == "table" and tonumber(cfgT.Damage) then
sc = tonumber(cfgT.Damage)
end
end
end
end
sc = sc or 15
end
if sc > bestScore then
bestScore = sc
bestName = name
end
end
for sName, sDmg in pairs(SWORD_BASE_RANK) do
evalSword(sName, sDmg)
end
local cNow = S.char()
local bpNow = lp and lp:FindFirstChildOfClass("Backpack")
for _, container in ipairs({ cNow, bpNow }) do
if container then
for _, tl in ipairs(container:GetChildren()) do
if tl:IsA("Tool") and not S.GUNS[tl.Name] then
local wt = tostring(tl:GetAttribute("WeaponType") or ""):lower()
if wt == "sword" or wt == "melee" or wt == "weapon" or tl.Name:lower():find("sword", 1, true) then
evalSword(tl.Name, tl:GetAttribute("Damage"))
end
end
end
end
end
return bestName
end
local function pickCombatWeapon(isBoss, targetKind, dist)
S.Croc.gunNextAt = S.Croc.gunNextAt or {}
local nowT = tick()
local mode = isBoss and (S.Cfg.BossWeapon or "Auto") or (S.Cfg.CrocWeapon or "Auto")
local guns = (dist and dist > 56)
and { "Thompson", "Revolver", "FlintlockMusket", "Bow", "SawedOffShotgun" }
or { "Thompson", "Revolver", "FlintlockMusket", "SawedOffShotgun", "Bow" }
local bestSword = S.getBestOwnedSword()
local function isGunReadyNow(gName)
if not S.hasTool(gName) then return false, false end
if dist and dist > 56 and gName == "SawedOffShotgun" then return false, false end
local cNow = S.char()
local tl = cNow and cNow:FindFirstChild(gName)
local ld, res, sawA = getToolAmmoCounts(gName, tl)
local hasClip = (not sawA) or ((tonumber(ld) or 0) > 0)
local readyCd = (nowT >= math.max(S.Croc.nextAt or 0, S.Croc.gunNextAt[gName] or 0))
local hasAny = hasClip or ((tonumber(res) or 0) > 0)
return (hasClip and readyCd), hasClip, hasAny
end
if S.GUNS[mode] then
local rdy, hasClip = isGunReadyNow(mode)
if rdy or hasClip then return mode, "gun" end
if not isBoss and gunHasAmmo(mode) then return mode, "gun" end
elseif mode == "TigerRankSword" or mode == "Sword" then
if S.hasTool(mode) then return mode, "sword" end
end
if mode == "Sword" and bestSword then
return bestSword, "sword"
end
if (not isBoss) and targetKind and PASSIVE_PREY[targetKind] and ((S.Cfg.TitleDemonAuto == true) or ((S.Cfg.HuntPassiveSword ~= false) and mode ~= "Gun")) then
if bestSword then return bestSword, "sword" end
end
if mode == "Gun" or mode == "Auto" or S.GUNS[mode] then
for _, g in ipairs(guns) do
local rdy = isGunReadyNow(g)
if rdy then return g, "gun" end
end
for _, g in ipairs(guns) do
local _, hasClip = isGunReadyNow(g)
if hasClip then return g, "gun" end
end
if S.GUNS[mode] and S.hasTool(mode) and gunHasAmmo(mode) then
return mode, "gun"
end
for _, g in ipairs(guns) do
if S.hasTool(g) and gunHasAmmo(g) then return g, "gun" end
end
end
if (mode == "Auto" or mode == "Sword" or mode == "TigerRankSword") and bestSword then
return bestSword, "sword"
end
return nil, nil
end
local shootRC = RaycastParams.new()
shootRC.FilterType = Enum.RaycastFilterType.Exclude
shootRC.IgnoreWater = true
local function isSoftFoliageHit(inst)
if not inst then return true end
if not inst.CanCollide or inst.Transparency >= 0.25 then return true end
if not inst:IsA("Terrain") then
local sz = inst.Size
if math.max(sz.X, sz.Y, sz.Z) < 2.2 then return true end
end
local fn = inst:GetFullName():lower()
if fn:find("leaf") or fn:find("leaves") or fn:find("foliage") or fn:find("grass")
or fn:find("bush") or fn:find("branch") or fn:find("bark") or fn:find("canopy")
or fn:find("shrub") or fn:find("bamboo") or fn:find("vine")
or fn:find("fx_local") or fn:find("nagabossfx") or fn:find("swordfx")
or fn:find("mist") or fn:find("fog") or fn:find("aura") or fn:find("flame") or fn:find("smoke")
or fn:find("hitbox") or fn:find("hurtbox") then
return true
end
return false
end
local function isLivingActorPart(inst, mobModel)
if not inst then return false end
if mobModel and (inst == mobModel or inst:IsDescendantOf(mobModel)) then return true end
local anc = inst:FindFirstAncestorOfClass("Model")
while anc do
if anc:FindFirstChildOfClass("Humanoid") or anc.Name == "Horse" then
return true
end
local ancP = anc.Parent
local pName = ancP and ancP.Name or ""
if pName == "Horses" or pName == "Crocodiles" or pName == "ForestTigers" or pName == "WildBoarHerds" or pName == "ForestDeerHerd" or pName == "Snakes" then
return true
end
anc = ancP and ancP:FindFirstAncestorOfClass("Model") or nil
end
return false
end
local function hasClearShot(fromPos, targetPos, mobModel)
local c = S.char()
local exc = {}
if mobModel then table.insert(exc, mobModel) end
if c then table.insert(exc, c) end
local m = S.Travel and S.Travel.isMounted and S.Travel.isMounted()
if m then table.insert(exc, m) end
for _ = 1, 6 do
shootRC.FilterDescendantsInstances = exc
local delta = targetPos - fromPos
if delta.Magnitude < 0.25 then return true end
local res = workspace:Raycast(fromPos, delta, shootRC)
if not res or not res.Instance then return true end
local inst = res.Instance
if isLivingActorPart(inst, mobModel) then
local mdl = inst:FindFirstAncestorOfClass("Model")
table.insert(exc, mdl or inst)
elseif inst:IsA("Terrain") then
if res.Material == Enum.Material.Water or (delta.Magnitude - res.Distance) < 0.7 then
return true
end
return false
elseif isSoftFoliageHit(inst) then
table.insert(exc, inst)
else
return false
end
end
return true
end
local revStateTbl, rngStateTbl, lastStateScanAt = nil, nil, 0
local function resolveWeaponStates()
local now = os.clock()
if (revStateTbl and rngStateTbl) or (now - lastStateScanAt) < 1.5 then return end
lastStateScanAt = now
if type(filtergc) == "function" then
local okF, tbls = pcall(filtergc, "table", { Keys = { "aimProof" } }, false)
if okF and type(tbls) == "table" then
for _, tbl in ipairs(tbls) do
if type(tbl) == "table" and rawget(tbl, "aimProof") ~= nil then
if rawget(tbl, "predicted") ~= nil then
rngStateTbl = tbl
else
revStateTbl = tbl
end
end
end
end
end
if (not revStateTbl or not rngStateTbl) and Exec.getconnections and type(debug) == "table" and type(debug.getupvalues) == "function" then
local okC, conns = pcall(Exec.getconnections, RunService.RenderStepped)
if okC and type(conns) == "table" then
for _, cn in ipairs(conns) do
local fn = cn and cn.Function
if type(fn) == "function" then
local okU, uvs = pcall(debug.getupvalues, fn)
if okU and type(uvs) == "table" then
for _, uv in pairs(uvs) do
if type(uv) == "table" and rawget(uv, "aimProof") ~= nil then
if rawget(uv, "predicted") ~= nil then
rngStateTbl = rngStateTbl or uv
else
revStateTbl = revStateTbl or uv
end
end
end
end
end
end
end
end
end
local function nextWeaponShotProof(isRevolver, shootOrigin, sDir, shootPt, range, aimPartArg)
resolveWeaponStates()
local ge = Exec.getgenv and Exec.getgenv() or _G
if ge.__XYZ_SHOT_JOB ~= game.JobId then
ge.__XYZ_SHOT_JOB = game.JobId
ge.__XYZ_SHOT_REV = nil
ge.__XYZ_SHOT_RNG = nil
end
local gKey = isRevolver and "__XYZ_SHOT_REV" or "__XYZ_SHOT_RNG"
local stTbl = isRevolver and revStateTbl or rngStateTbl
local clientSC = stTbl and (tonumber(rawget(stTbl, "shotCount")) or 0) or 0
local prevSeq = math.max(tonumber(ge[gKey]) or 0, clientSC)
local cleanDir = (sDir and sDir.Magnitude > 0.01) and sDir.Unit or Vector3.new(0, 0, -1)
if stTbl then
pcall(function()
rawset(stTbl, "rawAim", shootPt)
rawset(stTbl, "aimPoint", shootPt)
rawset(stTbl, "aimDir", cleanDir)
rawset(stTbl, "aimPart", aimPartArg)
rawset(stTbl, "aimRay", Ray.new(shootOrigin, cleanDir))
if clientSC < prevSeq then
rawset(stTbl, "shotCount", prevSeq)
end
end)
local apFn = rawget(stTbl, "aimProof")
if type(apFn) == "function" then
local okAP, seq = pcall(apFn)
if okAP and tonumber(seq) then
local nSeq = math.max(prevSeq + 1, tonumber(seq))
ge[gKey] = nSeq
S.Croc.shotSeq = nSeq
if tonumber(seq) ~= nSeq then
pcall(function() rawset(stTbl, "shotCount", nSeq) end)
end
return nSeq, shootOrigin, cleanDir, shootPt, aimPartArg
end
end
end
local nextSeq = prevSeq + 1
ge[gKey] = nextSeq
S.Croc.shotSeq = nextSeq
if stTbl then pcall(function() rawset(stTbl, "shotCount", nextSeq) end) end
return nextSeq, shootOrigin, cleanDir, shootPt, aimPartArg
end
local function fireWeaponAt(targetPos, targetModel, isBoss, targetKind)
local r, hum = S.hrp(), S.hum()
local c = S.char()
if not r or not c or not hum or hum.Health <= 0 then return "nochar" end
if c:GetAttribute("RangedReloading") or c:GetAttribute("GunReloading") or tick() < (S.Croc.reloadUntil or 0) then
return "reloading"
end
local flatD = Vector3.new(targetPos.X - r.Position.X, 0, targetPos.Z - r.Position.Z).Magnitude
local weap, kind = pickCombatWeapon(isBoss, targetKind, flatD)
if not weap then return "noweapon" end
if kind == "sword" and hum.SeatPart then
S.Travel.dismountHorse()
task.wait(0.15)
end
local tool = c:FindFirstChild(weap)
local justEquipped = false
if not tool or not tool:IsA("Tool") then
tool = S.equipBagItem(weap)
justEquipped = (tool ~= nil)
end
if not tool then return "noequip" end
if justEquipped then
task.wait((kind == "sword") and 0.14 or 0.28)
r, hum = S.hrp(), S.hum()
c = S.char()
if not r or not c or not hum or hum.Health <= 0 or not S.alive then return "nochar" end
S.Croc.nextAt = math.max(S.Croc.nextAt or 0, tick() + ((kind == "sword") and 0.08 or 0.15))
S.Croc.lastAimSentAt = 0
end
local clearPart = nil
if kind == "gun" then
if c:GetAttribute("RangedReloading") or c:GetAttribute("GunReloading") or tick() < (S.Croc.reloadUntil or 0) then
return "reloading"
end
local loaded, reserve, sawAttr = getToolAmmoCounts(weap, tool)
if sawAttr and (loaded or 0) <= 0 then
if (reserve or 0) <= 0 then
gunEmptyUntil[weap] = tick() + 12
return "noammo"
end
if (S.Cfg.AutoReload ~= false or (S.anyHuntOn and S.anyHuntOn()) or S.Cfg.TitleDemonAuto == true) and weap ~= "Bow" then
if tick() > (S.Croc.reloadUntil or 0) then
local relDur = (weap == "FlintlockMusket" and 3.85) or (weap == "Revolver" and 3.05) or (weap == "Thompson" and 2.85) or 2.55
S.Croc.reloadUntil = tick() + relDur
if S.Croc.predShots then S.Croc.predShots[weap] = nil end
local stRel = (weap == "Revolver") and revStateTbl or rngStateTbl
if stRel then pcall(function() rawset(stRel, "pending", os.clock()) end) end
if weap == "Revolver" and S.R.GunReload then pcall(function() S.R.GunReload:FireServer() end)
elseif S.R.RangeReload then pcall(function() S.R.RangeReload:FireServer() end) end
end
end
return "reloading"
end
local hdPart = c:FindFirstChild("Head")
local eyeFrom = (hdPart and hdPart:IsA("BasePart") and hdPart.Position) or (r.Position + Vector3.new(0, hum.SeatPart and 2.2 or 1.65, 0))
if not hasClearShot(eyeFrom, targetPos + Vector3.new(0, 0.35, 0), targetModel) then
local foundClear = false
if targetModel and targetModel.Parent then
local candParts = {}
for _, pn in ipairs({ "Head", "Muzzle", "SnakeHead", "Mesh_0", "Sarco-New.002", "SnakeBody", "Torso", "UpperTorso", "Wings", "BoneKingBody", "JaradeeBody", "PretaBody", "NagaRoot", "Body", "HumanoidRootPart" }) do
local cp = targetModel:FindFirstChild(pn, true)
if cp and cp:IsA("BasePart") and cp.CanQuery ~= false then
table.insert(candParts, cp)
end
end
for _, d in ipairs(targetModel:GetDescendants()) do
if d:IsA("BasePart") and d.CanQuery ~= false and d.Position.Y > -50 then
table.insert(candParts, d)
end
end
for _, cp in ipairs(candParts) do
local hy = math.clamp(cp.Size.Y * 0.25, 0.5, 4.0)
local hx = math.clamp(cp.Size.X * 0.22, 0.5, 3.5)
for _, offV in ipairs({
Vector3.new(0, math.min(0.6, cp.Size.Y * 0.2), 0),
Vector3.new(0, hy, 0),
Vector3.new(0, -math.min(2.5, hy * 0.5), 0),
Vector3.new(hx, 0, 0),
Vector3.new(-hx, 0, 0),
Vector3.new(0, 3.5, 0),
}) do
local aimPt = cp.Position + offV
if hasClearShot(eyeFrom, aimPt, targetModel) then
targetPos = aimPt
clearPart = cp
foundClear = true
break
end
end
if foundClear then break end
end
end
if not foundClear then
return "blocked"
end
end
end
S.Croc.gunNextAt = S.Croc.gunNextAt or {}
local gunReadyAt = math.max(S.Croc.nextAt or 0, S.Croc.gunNextAt[weap] or 0)
if tick() < gunReadyAt then return "cooldown" end
if (not isBoss) and not hum.SeatPart and not hum.Sit and not c:GetAttribute("Stunned") then
local cs = c:GetAttribute("CombatState")
if cs ~= "Ragdolled" and cs ~= "GettingUp" and cs ~= "BeingFinished"
and cs ~= "Finishing" and cs ~= "Clashing" and cs ~= "Dead" then
local fireLook = Vector3.new(targetPos.X, r.Position.Y, targetPos.Z)
if (fireLook - r.Position).Magnitude > 0.1 then
r.CFrame = CFrame.lookAt(r.Position, fireLook)
end
end
end
local function sendThrottledAim(aimRem, sDir, isRevAim)
if not aimRem or not sDir then return end
local nowA = os.clock()
local stTbl = isRevAim and revStateTbl or rngStateTbl
local stLast = (stTbl and tonumber(rawget(stTbl, "lastAimSent"))) or 0
local lastSent = math.max(S.Croc.lastAimSentAt or 0, stLast)
local lastD = S.Croc.lastAimDir or (stTbl and rawget(stTbl, "lastAimDirSent"))
local dotOk = lastD and (lastD.X * sDir.X + lastD.Y * sDir.Y + lastD.Z * sDir.Z) or 0
if (nowA - lastSent) < 0.115 and dotOk > 0.996 then
return
end
if (nowA - lastSent) < 0.105 then
return
end
S.Croc.lastAimSentAt = nowA
S.Croc.lastAimDir = sDir
if stTbl then
pcall(function()
rawset(stTbl, "lastAimSent", nowA)
rawset(stTbl, "lastAimDirSent", sDir)
end)
end
pcall(function() aimRem:FireServer(sDir) end)
end
local function predictShotTarget(part, rawPt, projSpeed, maxLeadSec)
if S.Cfg.AimPrediction == false or not part or not part.Parent then return rawPt end
local vel = part.AssemblyLinearVelocity
if typeof(vel) ~= "Vector3" or vel.Magnitude < 1.2 or vel.Magnitude > 140 then return rawPt end
local d = (rawPt - r.Position).Magnitude
local scale = math.clamp((tonumber(S.Cfg.AimPredScale) or 100) / 100, 0.3, 1.5)
local okP, pingMs = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
local pingSec = (okP and type(pingMs) == "number") and math.clamp(pingMs / 1000, 0.01, 0.18) or 0.045
local tLead = ((projSpeed and projSpeed > 0) and (d / projSpeed + pingSec * 0.35) or (pingSec * 0.75)) * scale
tLead = math.clamp(tLead, 0, maxLeadSec or 0.45)
local offset = Vector3.new(vel.X, vel.Y * 0.25, vel.Z) * tLead
local maxOff = math.max(part.Size.X, part.Size.Y, part.Size.Z) * 0.45 + 1.5
if offset.Magnitude > maxOff then
offset = offset.Unit * maxOff
end
local cand = rawPt + offset
local eyeP = (r.Position + Vector3.new(0, hum.SeatPart and 2.2 or 1.65, 0))
if hasClearShot(eyeP, cand, targetModel) then
return cand
end
return rawPt
end
local function isStrictCamClear(fromPos, toPos)
local exc = { c }
if targetModel then table.insert(exc, targetModel) end
local hm = S.Travel and S.Travel.isMounted and S.Travel.isMounted()
if hm then table.insert(exc, hm) end
for _, fxn in ipairs({ "RevolverFX", "RangedFX", "FX_Local", "NagaBossFX" }) do
local fxi = workspace:FindFirstChild(fxn)
if fxi then table.insert(exc, fxi) end
end
for _ = 1, 4 do
shootRC.FilterDescendantsInstances = exc
local delta = toPos - fromPos
if delta.Magnitude < 0.25 then return true end
local res = workspace:Raycast(fromPos, delta, shootRC)
if not res or not res.Instance then return true end
local inst = res.Instance
if isLivingActorPart(inst, targetModel) then
local mdl = inst:FindFirstAncestorOfClass("Model")
table.insert(exc, mdl or inst)
elseif inst.Transparency >= 0.95 then
table.insert(exc, inst)
else
return false
end
end
return false
end
local function pickProofOrigin(shootPt, eyeP, maxWeaponRange)
local cam = workspace.CurrentCamera
local mRange = maxWeaponRange or 300
if cam then
local camP = cam.CFrame.Position
if (camP - eyeP).Magnitude <= 18 and (shootPt - camP).Magnitude <= (mRange - 4) and isStrictCamClear(camP, shootPt) then
return camP
end
end
return eyeP
end
local function clampAimPointRange(pt, orig, maxWeaponRange)
local diff = pt - orig
local lim = (maxWeaponRange or 300) - 2
if diff.Magnitude > lim and diff.Magnitude > 0.1 then
return orig + diff.Unit * lim
end
return pt
end
local function fireScriptShot(isRev, rem, aimRem, shootPt, seq, oArg, dArg, rawArg, partArg)
local stTbl = isRev and revStateTbl or rngStateTbl
if dArg and dArg.Magnitude > 0.1 then
S.Croc.activeBossAimDir = dArg
S.Croc.activeBossAimUntil = os.clock() + 0.65
end
S.Croc.sendingScriptShot = true
if dArg and dArg.Magnitude > 0.1 then sendThrottledAim(aimRem, dArg, isRev) end
if stTbl then pcall(function() rawset(stTbl, "last", os.clock()) end) end
if rem then pcall(function() rem:FireServer(shootPt, seq, oArg, dArg, rawArg, partArg) end) end
S.Croc.sendingScriptShot = false
end
local function getRawLoadedAttr(wName, tl)
local info = S.AMMO[wName]
if info and info[1] then
local v = lp:GetAttribute(info[1])
if v == nil and tl then v = tl:GetAttribute(info[1]) end
return tonumber(v)
end
return nil
end
if kind == "sword" then
S.Croc.step = (S.Croc.step % 3) + 1
if weap == "TigerRankSword" and S.R.TigerSword then
local sc = 1
pcall(function()
local trm = ReplicatedStorage:FindFirstChild("TigerRankSword")
local trc = trm and trm:FindFirstChild("TigerRankSwordConfig")
if trc then
local cfgT = require(trc)
cfgT.SlashCount = (tonumber(cfgT.SlashCount) or 0) + 1
sc = cfgT.SlashCount
end
end)
if flatD > 8.6 and flatD <= 21.5 and tick() >= (S.Croc.tigerSpecialNextAt or 0) then
S.Croc.tigerSpecialNextAt = tick() + 8.3
pcall(function() S.R.TigerSword:FireServer("Special", sc) end)
else
pcall(function() S.R.TigerSword:FireServer("Attack", sc) end)
end
elseif S.R.SwordSlash then
local sc = 1
pcall(function()
local swm = ReplicatedStorage:FindFirstChild("SwordWeapon")
local swc = swm and swm:FindFirstChild("SwordConfig")
if swc then
local cfgT = require(swc)
cfgT.SlashCount = (tonumber(cfgT.SlashCount) or 0) + 1
sc = cfgT.SlashCount
end
end)
pcall(function() S.R.SwordSlash:FireServer(S.Croc.step, sc) end)
end
S.Croc.nextAt = tick() + 0.43
elseif weap == "Revolver" then
local shootPt = targetPos
local part = clearPart
if not part and targetModel and targetModel.Parent then
local okM, mr, _, mAim = getMobParts(targetModel, true)
part = (okM and (mAim or mr)) or nil
end
if part and part.Parent then
shootPt = predictShotTarget(part, clearPart and targetPos or part.Position, nil, 0.20)
end
local hdP = c:FindFirstChild("Head")
local eyeP = (hdP and hdP:IsA("BasePart") and hdP.Position) or (r.Position + Vector3.new(0, hum.SeatPart and 2.2 or 1.55, 0))
local proofOrigin = pickProofOrigin(shootPt, eyeP, 300)
shootPt = clampAimPointRange(shootPt, proofOrigin, 300)
local sDiff = shootPt - proofOrigin
local sDir = sDiff.Magnitude > 0.05 and sDiff.Unit or r.CFrame.LookVector
local seq, oArg, dArg, rawArg, partArg = nextWeaponShotProof(true, proofOrigin, sDir, shootPt, 300, part or clearPart)
fireScriptShot(true, S.R.GunFire, S.R.GunAim, shootPt, seq, oArg, dArg, rawArg, partArg)
recordPredShot("Revolver", getRawLoadedAttr("Revolver", tool))
S.Croc.nextAt = tick() + 0.64
S.Croc.gunNextAt.Revolver = tick() + 0.64
elseif weap == "Thompson" then
local rem = S.R.RangeFireAuto or S.R.RangeFire
local shootPt = targetPos
local part = clearPart
if not part and targetModel and targetModel.Parent then
local okM, mr, _, mAim = getMobParts(targetModel, true)
part = (okM and (mAim or mr)) or nil
end
if part and part.Parent then
shootPt = predictShotTarget(part, clearPart and targetPos or part.Position, 1000, 0.28)
end
local hdP = c:FindFirstChild("Head")
local eyeP = (hdP and hdP:IsA("BasePart") and hdP.Position) or (r.Position + Vector3.new(0, hum.SeatPart and 2.2 or 1.55, 0))
local proofOrigin = pickProofOrigin(shootPt, eyeP, 300)
shootPt = clampAimPointRange(shootPt, proofOrigin, 300)
local sDiff = shootPt - proofOrigin
local sDir = sDiff.Magnitude > 0.05 and sDiff.Unit or r.CFrame.LookVector
local seq, oArg, dArg, rawArg, partArg = nextWeaponShotProof(false, proofOrigin, sDir, shootPt, 300, part or clearPart)
fireScriptShot(false, rem, S.R.RangeAim, shootPt, seq, oArg, dArg, rawArg, partArg)
recordPredShot("Thompson", getRawLoadedAttr("Thompson", tool))
S.Croc.nextAt = tick() + 0.13
S.Croc.gunNextAt.Thompson = tick() + 0.13
elseif weap == "Bow" then
if S.R.RangeDraw then pcall(function() S.R.RangeDraw:FireServer(true) end) end
task.wait(0.36)
r, hum = S.hrp(), S.hum()
c = S.char()
if not r or not c or not hum or hum.Health <= 0 or not S.alive then
if S.R.RangeDraw then pcall(function() S.R.RangeDraw:FireServer(false) end) end
return "nochar"
end
if not c:FindFirstChild("Bow") then
if S.R.RangeDraw then pcall(function() S.R.RangeDraw:FireServer(false) end) end
return "noequip"
end
local livePart = (clearPart and clearPart.Parent) and clearPart or nil
if not livePart and targetModel and targetModel.Parent then
local okM, mr, _, mAim = getMobParts(targetModel, true)
if okM then livePart = mAim or mr end
end
local livePos = (livePart and livePart.Position) or targetPos
livePos = predictShotTarget(livePart, livePos, 190, 0.65)
local hdP = c:FindFirstChild("Head")
local eyeP = (hdP and hdP:IsA("BasePart") and hdP.Position) or (r.Position + Vector3.new(0, hum.SeatPart and 2.2 or 1.55, 0))
if not hasClearShot(eyeP, livePos, targetModel) then
if S.R.RangeDraw then pcall(function() S.R.RangeDraw:FireServer(false) end) end
return "blocked"
end
local d = (livePos - r.Position).Magnitude
local gravComp = (S.Cfg.AimPrediction ~= false) and (0.5 * 40 * (d / 190) ^ 2) or 0
local aimPt = livePos + Vector3.new(0, gravComp, 0)
local proofOrigin = pickProofOrigin(aimPt, eyeP, 320)
aimPt = clampAimPointRange(aimPt, proofOrigin, 320)
local sDiff = aimPt - proofOrigin
local sDir = sDiff.Magnitude > 0.05 and sDiff.Unit or r.CFrame.LookVector
local seq, oArg, dArg, rawArg, partArg = nextWeaponShotProof(false, proofOrigin, sDir, aimPt, 320, livePart)
fireScriptShot(false, S.R.RangeFire, S.R.RangeAim, aimPt, seq, oArg, dArg, rawArg, partArg)
S.Croc.nextAt = tick() + 0.56
S.Croc.gunNextAt.Bow = tick() + 0.56
else
local hdP = c:FindFirstChild("Head")
local eyeP = (hdP and hdP:IsA("BasePart") and hdP.Position) or (r.Position + Vector3.new(0, hum.SeatPart and 2.2 or 1.55, 0))
local rLen = (weap == "SawedOffShotgun") and 60 or 300
local part = clearPart
if not part and targetModel and targetModel.Parent then
local okM, mr, _, mAim = getMobParts(targetModel, true)
part = (okM and (mAim or mr)) or nil
end
local shootPt = predictShotTarget(part or clearPart, targetPos, nil, 0.22)
local proofOrigin = pickProofOrigin(shootPt, eyeP, rLen)
shootPt = clampAimPointRange(shootPt, proofOrigin, rLen)
local sDiff = shootPt - proofOrigin
local sDir = sDiff.Magnitude > 0.05 and sDiff.Unit or r.CFrame.LookVector
local seq, oArg, dArg, rawArg, partArg = nextWeaponShotProof(false, proofOrigin, sDir, shootPt, rLen, part or clearPart)
fireScriptShot(false, S.R.RangeFire, S.R.RangeAim, shootPt, seq, oArg, dArg, rawArg, partArg)
recordPredShot(weap, getRawLoadedAttr(weap, tool))
local cdW = (weap == "FlintlockMusket" and 0.70 or 0.46)
S.Croc.nextAt = tick() + cdW
S.Croc.gunNextAt[weap] = tick() + cdW
end
return "fired"
end
S.Combat = { pickWeapon = pickCombatWeapon, fireAt = fireWeaponAt, getMobParts = getMobParts, hasClearShot = hasClearShot, getMobList = getMobList }
S.spawnLoop(function()
task.wait(2.5)
if S.Cfg.TigerWatch then
local tigers = getMobList({ "tiger" })
for _, t in ipairs(tigers) do
if not S.State.tigerSeen[t.m] then
S.State.tigerSeen[t.m] = true
local d = S.hrp() and math.floor((t.r.Position - S.hrp().Position).Magnitude) or 0
S.VUI.notify("พบเสือ! (ห่าง " .. d .. " studs)", 4)
end
end
for m in pairs(S.State.tigerSeen) do
if not m.Parent then S.State.tigerSeen[m] = nil end
end
end
if S.Cfg.BossAlert then
S.State.bossSeen = S.State.bossSeen or {}
local bosses = getMobList({ "boss", "preta" })
for _, b in ipairs(bosses) do
if not S.State.bossSeen[b.m] then
S.State.bossSeen[b.m] = true
local d = S.hrp() and math.floor((b.r.Position - S.hrp().Position).Magnitude) or 0
S.VUI.notify("พบ World Boss: " .. b.m.Name .. " (ห่าง " .. d .. "m)", 5)
end
end
for m in pairs(S.State.bossSeen) do
if not m.Parent then S.State.bossSeen[m] = nil end
end
end
end)
local pretaGrabbed = false
local pretaEv = S.rem("PretaBoss", "Remotes", "Event")
if pretaEv and pretaEv:IsA("RemoteEvent") then
S.trackConn(pretaEv.OnClientEvent:Connect(function(kind)
if kind == "Grabbed" then pretaGrabbed = true
elseif kind == "Released" then pretaGrabbed = false end
end))
end
S.spawnLoop(function()
task.wait(0.22)
local c = S.char()
if not c then pretaGrabbed = false; return end
if S.Cfg.CrocBreak and (pretaGrabbed or c:GetAttribute("CrocGrabbed") or c:GetAttribute("Grabbed")) then
if S.R.SwordSlash then pcall(function() S.R.SwordSlash:FireServer(1) end) end
if S.R.PretaStruggle then pcall(function() S.R.PretaStruggle:FireServer() end) end
end
end)
if S.R.TigerBossEvent and S.R.TigerBossEvent:IsA("RemoteEvent") then
S.trackConn(S.R.TigerBossEvent.OnClientEvent:Connect(function(kind)
if kind == "Appeared" then
S.State.samingActive = true
if S.Cfg.BossAlert ~= false then
S.VUI.notify("เสือสมิงเกิดแล้วในแมพ!", 5)
end
elseif kind == "Killed" or kind == "Departed" or kind == "Reward" then
S.State.samingActive = false
end
end))
end
local HUNT_PATROL = {
boar = { Vector3.new(-350, 22, -960), Vector3.new(-12, 33, -980), Vector3.new(-4450, 115, 3480) },
deer = { Vector3.new(-12, 33, -980), Vector3.new(-260, 25, -1080), Vector3.new(-4450, 115, 3480) },
snake = { Vector3.new(-12, 33, -980), Vector3.new(-180, 24, -1100), Vector3.new(4605, 25, 198), Vector3.new(-300, 10, 229) },
croc = { Vector3.new(4605, 25, 198), Vector3.new(4512, 25, 89), Vector3.new(4831, 21, 240), Vector3.new(-260, 12, 260) },
tiger = { Vector3.new(-4420, 115, 3420), Vector3.new(-4920, 120, 3880), Vector3.new(-4350, 112, 3850), Vector3.new(-280, 24, -1080), Vector3.new(120, 28, -1180) },
preta = { Vector3.new(-67, 16, -150), Vector3.new(-15, 16, 420), Vector3.new(260, 18, -140), Vector3.new(-420, 18, -120) },
boss = { Vector3.new(-67, 16, -150), Vector3.new(4960, 57, 7780), Vector3.new(4340, 16, -965), Vector3.new(2558, 147, 5711), Vector3.new(-6540, 246, -6262), Vector3.new(-4712, 118, 3603) },
}
local BOSS_PATROL = {
PretaBoss = { Vector3.new(-67, 16, -150), Vector3.new(-15, 16, 420), Vector3.new(260, 18, -140), Vector3.new(-420, 18, -120) },
BoneKing = { Vector3.new(4960, 57, 7780), Vector3.new(4790, 60, 7550) },
JaradeeBoss = { Vector3.new(4340, 16, -965), Vector3.new(4255, 16, -1015) },
GarudaWorldBoss = { Vector3.new(2558, 147, 5711), Vector3.new(3146, 91, 5554) },
NagaKingBoss = { Vector3.new(-6540, 246, -6262), Vector3.new(-6423, 241, -6262) },
TigerSpiritBoss = { Vector3.new(-4562, 114, 3747), Vector3.new(-4680, 114, 3747), Vector3.new(-4450, 114, 3747) },
}
local patrolCooldown = {}
local lastHuntHp, evadeUntil, evadeSideSign, lastBestModel, lastAutoMountAt = nil, 0, 1, nil, 0
local blockedCount, nextDodgeAt = 0, 0
local function moveStepAway(r, h, targetPos, moveDist, allowSide, doJump)
local awayVec = Vector3.new(r.Position.X - targetPos.X, 0, r.Position.Z - targetPos.Z)
local baseDir = awayVec.Magnitude > 0.2 and awayVec.Unit or Vector3.new(0, 0, 1)
local chosenDir = baseDir
if allowSide then
local checkRC = RaycastParams.new()
checkRC.FilterType = Enum.RaycastFilterType.Exclude
local exc = { S.char() }
local hm = S.Travel and S.Travel.isMounted and S.Travel.isMounted()
if hm then table.insert(exc, hm) end
checkRC.FilterDescendantsInstances = exc
checkRC.IgnoreWater = true
for _, ang in ipairs({ 0, math.rad(40 * evadeSideSign), math.rad(-40 * evadeSideSign), math.rad(85 * evadeSideSign), math.rad(-85 * evadeSideSign), math.rad(125 * evadeSideSign) }) do
local cA, sA = math.cos(ang), math.sin(ang)
local testDir = Vector3.new(baseDir.X * cA - baseDir.Z * sA, 0, baseDir.X * sA + baseDir.Z * cA)
local hit = workspace:Raycast(r.Position + Vector3.new(0, 2.2, 0), testDir * math.min(moveDist, 20), checkRC)
if not hit or not hit.Instance or not hit.Instance.CanCollide or isSoftFoliageHit(hit.Instance) then
chosenDir = testDir
break
end
end
end
local hm = h.SeatPart and S.Travel.isMounted()
if hm and hm.Parent then
local tDodge = tick()
local startP = r.Position
local dur = math.clamp((tonumber(moveDist) or 14) / 55, 0.14, 0.26)
h.WalkSpeed = math.max(h.WalkSpeed, 26)
local dirXZ = Vector3.new(chosenDir.X, 0, chosenDir.Z)
if S.Travel.setRideDir then S.Travel.setRideDir(dirXZ) end
while S.alive and hm.Parent and tick() - tDodge < dur do
pcall(function() h:Move(dirXZ, false) end)
RunService.Heartbeat:Wait()
end
if S.Travel.setRideDir then S.Travel.setRideDir(nil) end
pcall(function() h:Move(Vector3.zero, false) end)
local curR = S.hrp()
if curR and (curR.Position - startP).Magnitude < 1.2 and (curR.Position - targetPos).Magnitude < 32 then
pcall(S.Travel.dismountHorse)
end
elseif not h.SeatPart then
if type(S.setCharSprint) == "function" then pcall(S.setCharSprint, true) end
if h.WalkSpeed < 24 then h.WalkSpeed = math.clamp(tonumber(S.Cfg.WalkBoost) or 25, 24, 26) end
if doJump then pcall(function() h.Jump = true end) end
local walkDest = r.Position + chosenDir * moveDist
if S.Travel and S.Travel.walkStep then
S.Travel.walkStep(walkDest, 0.35)
else
h:MoveTo(walkDest)
end
end
end
local bossHazards = {}
do
local function regBossEvt(rootName, fn)
local ev = S.rem(rootName, "Remotes", "Event")
if ev and ev:IsA("BaseRemoteEvent") then
S.trackConn(ev.OnClientEvent:Connect(fn))
end
end
regBossEvt("GarudaBoss", function(a1, a2, a3)
if a1 == "Fx" and a2 == "Telegraph" and type(a3) == "table" then
local dur = tonumber(a3.t) or 1.4
if a3.k == "circle" and typeof(a3.p) == "Vector3" and tonumber(a3.r) then
table.insert(bossHazards, { boss = "garuda", kind = "circle", pos = a3.p, r = tonumber(a3.r) + 12, untilT = tick() + dur + 0.45 })
elseif a3.k == "line" and typeof(a3.a) == "Vector3" and typeof(a3.b) == "Vector3" then
table.insert(bossHazards, { boss = "garuda", kind = "line", a = a3.a, b = a3.b, w = (tonumber(a3.w) or 14) * 0.5 + 14, untilT = tick() + dur + 0.55 })
elseif a3.k == "fan" and typeof(a3.p) == "Vector3" and typeof(a3.d) == "Vector3" then
table.insert(bossHazards, { boss = "garuda", kind = "fan", pos = a3.p, dir = a3.d, len = tonumber(a3.len) or 190, deg = tonumber(a3.deg) or 32, untilT = tick() + dur + 1.8 })
end
elseif a1 == "Fx" and a2 == "Feathers" and type(a3) == "table" and typeof(a3.o) == "Vector3" then
table.insert(bossHazards, { boss = "garuda", kind = "fan", pos = a3.o, dir = (type(a3.d) == "table" and typeof(a3.d[1]) == "Vector3" and a3.d[1]) or Vector3.new(0, 0, -1), len = tonumber(a3.r) or 200, deg = 34, untilT = tick() + 1.1 })
end
end)
regBossEvt("NagaBoss", function(a1, a2, a3)
if a1 == "Fx" and a2 == "Telegraph" and type(a3) == "table" then
local dur = tonumber(a3.t) or 1.4
if a3.k == "circles" and type(a3.pts) == "table" and tonumber(a3.r) then
for _, pt in ipairs(a3.pts) do
if typeof(pt) == "Vector3" then
table.insert(bossHazards, { boss = "naga", kind = "circle", pos = pt, r = tonumber(a3.r) + 10, untilT = tick() + dur + 0.45 })
end
end
elseif a3.k == "line" and typeof(a3.p) == "Vector3" and typeof(a3.f) == "Vector3" then
local ln = tonumber(a3.len) or 84
local fU = Vector3.new(a3.f.X, 0, a3.f.Z)
if fU.Magnitude > 0.05 then
fU = fU.Unit
table.insert(bossHazards, { boss = "naga", kind = "line", a = a3.p, b = a3.p + fU * ln, w = (tonumber(a3.w) or 24) * 0.5 + 12, untilT = tick() + dur + 0.5 })
end
elseif a3.k == "sector" and typeof(a3.p) == "Vector3" and typeof(a3.f) == "Vector3" then
local a0, a1d = tonumber(a3.a0) or -58, tonumber(a3.a1) or 78
local midAng = math.rad((a0 + a1d) * 0.5)
local dirV = (CFrame.Angles(0, midAng, 0)):VectorToWorldSpace(a3.f)
table.insert(bossHazards, { boss = "naga", kind = "fan", pos = a3.p, dir = dirV, len = tonumber(a3.r) or 76, deg = math.abs(a1d - a0) * 0.55 + 15, untilT = tick() + dur + 0.45 })
elseif a3.k == "eye" and typeof(a3.p) == "Vector3" and tonumber(a3.sr) then
table.insert(bossHazards, { boss = "naga", kind = "safe", pos = a3.p, r = math.max(8, tonumber(a3.sr) - 5), untilT = tick() + dur + 0.6 })
end
end
end)
regBossEvt("BoneKing", function(a1, a2, a3)
if a1 == "Fx" and a2 == "Telegraph" and type(a3) == "table" and typeof(a3.p) == "Vector3" and tonumber(a3.r) then
local dur = tonumber(a3.t) or 1.2
table.insert(bossHazards, { boss = "bone", kind = "circle", pos = a3.p, r = tonumber(a3.r) + 14, jump = true, untilT = tick() + dur + 0.45 })
end
end)
regBossEvt("Jaradee", function(a1, a2, a3)
if a1 == "Fx" and a2 == "Telegraph" and type(a3) == "table" then
local dur = tonumber(a3.t) or 1.2
if a3.k == "Skill1" and typeof(a3.p) == "Vector3" then
table.insert(bossHazards, { boss = "jaradee", kind = "circle", pos = a3.p, r = (tonumber(a3.r) or 75) + 14, jump = true, untilT = tick() + dur + 0.55 })
elseif (a3.k == "Skill2" or a3.k == "Charge") and typeof(a3.p) == "Vector3" and typeof(a3.d) == "Vector3" then
local ln = tonumber(a3.l) or 95
local dU = Vector3.new(a3.d.X, 0, a3.d.Z)
if dU.Magnitude > 0.05 then
dU = dU.Unit
table.insert(bossHazards, { boss = "jaradee", kind = "line", a = a3.p, b = a3.p + dU * ln, w = (tonumber(a3.w) or 16) * 0.5 + 14, untilT = tick() + dur + 0.5 })
end
elseif a3.k == "TailSwipe" and typeof(a3.m) == "Instance" then
local okP, cf = pcall(function() return a3.m:GetPivot() end)
if okP and typeof(cf) == "CFrame" then
local cp = cf.Position - cf.LookVector * ((tonumber(a3.r) or 50) * 0.55)
table.insert(bossHazards, { boss = "jaradee", kind = "circle", pos = cp, r = (tonumber(a3.r) or 50) * 0.72 + 10, untilT = tick() + dur + 0.4 })
end
end
end
end)
regBossEvt("PretaBoss", function(a1, a2, a3)
if a1 == "Fx" and type(a3) == "table" then
local dur = tonumber(a3.t) or 1.0
if a2 == "StompWarn" and typeof(a3.p) == "Vector3" then
table.insert(bossHazards, { boss = "preta", kind = "circle", pos = a3.p, r = (tonumber(a3.r) or 55) + 14, jump = true, untilT = tick() + dur + 0.45 })
elseif (a2 == "RoarWarn" or (a2 == "Telegraph" and a3.k == "Grab")) and typeof(a3.m) == "Instance" then
local okP, cf = pcall(function() return a3.m:GetPivot() end)
if okP and typeof(cf) == "CFrame" then
local rad = (a2 == "RoarWarn") and 178 or 66
table.insert(bossHazards, { boss = "preta", kind = "circle", pos = cf.Position, r = rad, untilT = tick() + dur + 0.45 })
end
end
end
end)
end
local function getSamingZoneBounds()
local ts = ReplicatedStorage:FindFirstChild("TigerSpiritBoss")
local zc = (ts and typeof(ts:GetAttribute("ZoneCenter")) == "Vector3") and ts:GetAttribute("ZoneCenter") or Vector3.new(-4562, 110, 3747)
local zs = (ts and typeof(ts:GetAttribute("ZoneSize")) == "Vector3") and ts:GetAttribute("ZoneSize") or Vector3.new(505, 160, 215)
local mX = math.max(20, zs.X * 0.5 - 18)
local mZ = math.max(18, zs.Z * 0.5 - 18)
local rawMinZ = zc.Z - mZ
local safeNorthMinZ = math.min(zc.Z - 12, math.max(rawMinZ, 3692))
return { minX = zc.X - mX, maxX = zc.X + mX, minZ = safeNorthMinZ, maxZ = zc.Z + mZ, center = Vector3.new(zc.X, zc.Y, math.max(zc.Z, 3747)) }
end
local function isVillageObstacleHit(inst)
if not inst or not inst:IsA("BasePart") or inst:IsA("Terrain") then return false end
if not inst.CanCollide or isSoftFoliageHit(inst) then return false end
local fn = inst:GetFullName():lower()
for _, kw in ipairs({ "huntervillage", "house", "wooden", "fence", "shop", "stall", "cabin", "porch", "building", "wall", "gate" }) do
if fn:find(kw, 1, true) then return true end
end
return inst.Size.Magnitude >= 4
end
local function clampSamingPos(pt)
local b = getSamingZoneBounds()
return Vector3.new(math.clamp(pt.X, b.minX, b.maxX), pt.Y, math.clamp(pt.Z, b.minZ, b.maxZ))
end
local function isSamingTarget(m)
local tsw = workspace:FindFirstChild("TigerSpiritBossWorld")
return m ~= nil and (isBossOrSamingTiger(m) or CollectionService:HasTag(m, "TigerSpiritBoss") or (tsw ~= nil and m:IsDescendantOf(tsw)))
end
local function isGarudaTarget(m)
local gbw = workspace:FindFirstChild("GarudaBossWorld")
return m ~= nil and (CollectionService:HasTag(m, "GarudaWorldBoss") or CollectionService:HasTag(m, "GarudaBoss") or (gbw ~= nil and m:IsDescendantOf(gbw)) or (m.Parent ~= workspace and m.Name:lower():find("garuda") ~= nil))
end
local lastStrafeFlipAt, lastBossDashAt = 0, 0
local function stepBossEvasion(r, h, targetModel, rootPos, flatDist, dangerDist, idealDist, maxRange, isSaming, isGaruda)
local now = tick()
local dodgeDir = nil
local urgent = false
local needJump = false
for i = #bossHazards, 1, -1 do
local hz = bossHazards[i]
if now >= hz.untilT then
table.remove(bossHazards, i)
elseif hz.kind == "safe" then
local toEye = Vector3.new(hz.pos.X - r.Position.X, 0, hz.pos.Z - r.Position.Z)
if toEye.Magnitude > hz.r then
dodgeDir = toEye.Unit
urgent = true
break
end
elseif hz.kind == "circle" then
local out = Vector3.new(r.Position.X - hz.pos.X, 0, r.Position.Z - hz.pos.Z)
if out.Magnitude < hz.r then
dodgeDir = out.Magnitude > 0.2 and out.Unit or Vector3.new(1, 0, 0)
urgent = true
needJump = (hz.jump == true)
break
end
elseif hz.kind == "line" then
local ab = Vector3.new(hz.b.X - hz.a.X, 0, hz.b.Z - hz.a.Z)
local ab2 = ab.X * ab.X + ab.Z * ab.Z
if ab2 > 1 then
local t = math.clamp(((r.Position.X - hz.a.X) * ab.X + (r.Position.Z - hz.a.Z) * ab.Z) / ab2, 0, 1)
local clX, clZ = hz.a.X + ab.X * t, hz.a.Z + ab.Z * t
local off = Vector3.new(r.Position.X - clX, 0, r.Position.Z - clZ)
if off.Magnitude < hz.w then
local perp = Vector3.new(-ab.Z, 0, ab.X).Unit * evadeSideSign
dodgeDir = (off.Magnitude > 0.5) and off.Unit or perp
urgent = true
break
end
end
elseif hz.kind == "fan" then
local toP = Vector3.new(r.Position.X - hz.pos.X, 0, r.Position.Z - hz.pos.Z)
if toP.Magnitude <= hz.len + 18 and toP.Magnitude > 1 then
local fU = Vector3.new(hz.dir.X, 0, hz.dir.Z)
if fU.Magnitude > 0.1 and fU.Unit:Dot(toP.Unit) >= math.cos(math.rad(hz.deg * 0.65 + 16)) then
if now - lastStrafeFlipAt >= 0.36 then
lastStrafeFlipAt = now
evadeSideSign = -evadeSideSign
end
dodgeDir = Vector3.new(-fU.Z * evadeSideSign, 0, fU.X * evadeSideSign).Unit
urgent = true
break
end
end
end
end
if not dodgeDir and isSaming then
local b = getSamingZoneBounds()
local act = targetModel and tostring(targetModel:GetAttribute("Act") or "") or ""
local inDanger = (act == "Pounce" or act == "Claw" or act == "Bite" or flatDist < math.max(96, dangerDist))
if inDanger or now < evadeUntil then
urgent = true
local away = Vector3.new(r.Position.X - rootPos.X, 0, r.Position.Z - rootPos.Z)
local awayU = away.Magnitude > 0.2 and away.Unit or Vector3.new(0, 0, 1)
local leftU = Vector3.new(-awayU.Z, 0, awayU.X)
local rightU = -leftU
local toCenter = Vector3.new(b.center.X - r.Position.X, 0, b.center.Z - r.Position.Z)
local centerU = toCenter.Magnitude > 1 and toCenter.Unit or Vector3.new(0, 0, 1)
local cands = {
leftU, rightU,
(leftU * 0.72 + awayU * 0.69).Unit,
(rightU * 0.72 + awayU * 0.69).Unit,
(leftU * 0.6 + centerU * 0.8).Unit,
(rightU * 0.6 + centerU * 0.8).Unit,
awayU, centerU,
}
local clearRC = RaycastParams.new()
clearRC.FilterType = Enum.RaycastFilterType.Exclude
clearRC.FilterDescendantsInstances = { S.char(), targetModel }
clearRC.IgnoreWater = true
local bestC, bestS = nil, -1e9
for _, baseV in ipairs(cands) do
local cand = r.Position + baseV * 28
local padX = math.min(cand.X - b.minX, b.maxX - cand.X)
local padZ = math.min(cand.Z - b.minZ, b.maxZ - cand.Z)
local sc = math.min(padX, padZ * 1.4)
if cand.X >= b.minX + 6 and cand.X <= b.maxX - 6 and cand.Z >= b.minZ + 6 and cand.Z <= b.maxZ - 6 then
sc = sc + 220
end
if cand.Z < b.minZ + 4 then
sc = sc - 320
elseif cand.Z >= b.center.Z - 35 then
sc = sc + 85
end
local dCand = Vector3.new(cand.X - rootPos.X, 0, cand.Z - rootPos.Z).Magnitude
if dCand > flatDist then sc = sc + 65 end
local sideV = Vector3.new(-baseV.Z, 0, baseV.X)
local blockedPen = 0
for _, probeDist in ipairs({ 16, 32 }) do
for _, yOff in ipairs({ 1.8, 3.6 }) do
for _, lat in ipairs({ 0, -2.0, 2.0 }) do
local hitW = workspace:Raycast(r.Position + Vector3.new(0, yOff, 0) + sideV * lat, baseV * probeDist, clearRC)
if hitW and isVillageObstacleHit(hitW.Instance) then
blockedPen = math.max(blockedPen, (probeDist <= 18) and 420 or 220)
end
end
end
end
sc = sc - blockedPen
if sc > bestS then bestS = sc; bestC = baseV end
end
dodgeDir = bestC
end
if r.Position.X < b.minX or r.Position.X > b.maxX or r.Position.Z < b.minZ or r.Position.Z > b.maxZ then
local inPos = clampSamingPos(r.Position)
local inVec = Vector3.new(b.center.X - r.Position.X, 0, b.center.Z - r.Position.Z)
dodgeDir = (Vector3.new(inPos.X - r.Position.X, 0, inPos.Z - r.Position.Z) * 0.65 + (inVec.Magnitude > 1 and inVec.Unit or Vector3.zero) * 0.35).Unit
urgent = true
end
end
if not dodgeDir and (now < evadeUntil or flatDist < dangerDist) then
local away = Vector3.new(r.Position.X - rootPos.X, 0, r.Position.Z - rootPos.Z)
local awayU = away.Magnitude > 0.2 and away.Unit or Vector3.new(0, 0, 1)
local sideU = Vector3.new(-awayU.Z * evadeSideSign, 0, awayU.X * evadeSideSign)
if flatDist > (maxRange or 180) * 0.72 then
dodgeDir = (sideU * 0.88 - awayU * 0.45).Unit
else
dodgeDir = (awayU * 0.55 + sideU * 0.83).Unit
end
urgent = true
end
if not dodgeDir then return false end
if urgent and now - lastBossDashAt >= 0.14 then
lastBossDashAt = now
local dest = r.Position + dodgeDir * 24
if isSaming then dest = clampSamingPos(dest) end
local hm = h.SeatPart and S.Travel.isMounted()
if hm and hm.Parent then
h.WalkSpeed = math.max(h.WalkSpeed, 26)
if S.Travel.setRideDir then S.Travel.setRideDir(Vector3.new(dodgeDir.X, 0, dodgeDir.Z), 0.22) end
pcall(function() h:Move(Vector3.new(dodgeDir.X, 0, dodgeDir.Z), false) end)
if needJump then pcall(function() h.Jump = true end) end
end
local cNow = S.char()
if not h.SeatPart then
if type(S.setCharSprint) == "function" then pcall(S.setCharSprint, true) end
if (not cNow or (cNow:GetAttribute("CombatSpeed") or -1) < 0) and h.WalkSpeed < 24 then h.WalkSpeed = math.clamp(tonumber(S.Cfg.WalkBoost) or 26, 24, 26) end
if needJump or (isSaming and now < evadeUntil) then pcall(function() h.Jump = true end) end
if S.Travel and S.Travel.walkStep then
S.Travel.walkStep(dest, 0.35)
else
pcall(function() h:MoveTo(dest) end)
end
end
return true
end
return false
end
S.Combat.moveStepAway = moveStepAway
S.Combat.stepBossEvasion = stepBossEvasion
S.Combat.clampSamingPos = clampSamingPos
S.Combat.isSamingTarget = isSamingTarget
S.Combat.isGarudaTarget = isGarudaTarget
S.Combat.patrol = HUNT_PATROL
S.Combat.bossPatrol = BOSS_PATROL
local function matchesBossKey(m, sel)
if sel == "All" or sel == "" then return true end
if CollectionService:HasTag(m, sel) then return true end
local nm = (m.Name .. " " .. tostring(m:GetAttribute("DisplayName") or "")):lower()
local fn = m:GetFullName():lower()
if sel == "TigerSpiritBoss" and (fn:find("tigerspiritbossworld") or nm:find("สมิง") or nm:find("saming") or nm:find("tiger")) then return true end
if sel == "GarudaWorldBoss" and (fn:find("garudabossworld") or fn:find("ครุฑ2") or (m.Parent ~= workspace and (nm:find("ครุฑ") or nm:find("garuda")))) then return true end
if sel == "NagaKingBoss" then
if fn:find("nagabossworld.altars", 1, true) or fn:find("nagabossworld.seal", 1, true)
or fn:find("nagabossworld.decor", 1, true) or fn:find("nagabossworld.fragments", 1, true)
or fn:find("nagabossworld.summonaltar", 1, true) then
return false
end
if fn:find("nagabossworld") or nm:find("naga") or nm:find("พญานาค") then return true end
end
if sel == "BoneKing" and (fn:find("boneking") or nm:find("bone") or nm:find("กระดูก")) then return true end
if sel == "JaradeeBoss" and (fn:find("jaradee") or nm:find("จระดี") or nm:find("จระเข้โบราณ")) then return true end
if sel == "PretaBoss" and (fn:find("pretaboss") or nm:find("preta") or nm:find("เปรต")) then return true end
return false
end
local function anyPerBossOn()
if S.anyPerBossOn then return S.anyPerBossOn() end
return S.Cfg.HuntBoss_Garuda or S.Cfg.HuntBoss_TigerSpirit or S.Cfg.HuntBoss_NagaKing
or S.Cfg.HuntBoss_BoneKing or S.Cfg.HuntBoss_Jaradee or S.Cfg.HuntBoss_Preta
end
local function matchesBossFilter(m)
local perOn = anyPerBossOn()
if perOn then
local map = S.BOSS_TOGGLE_TO_KEY or {}
for toggleKey, bossKey in pairs(map) do
if S.Cfg[toggleKey] == true and matchesBossKey(m, bossKey) then
return true
end
end
if not S.Cfg.HuntBosses then return false end
end
if S.Cfg.HuntBosses then
return matchesBossKey(m, tostring(S.Cfg.BossSelect or "All"))
end
return false
end
local function anyHuntOn()
return S.Cfg.HuntBoar or S.Cfg.HuntDeer or S.Cfg.HuntSnake or S.Cfg.HuntTiger or S.Cfg.CrocFight or S.Cfg.HuntPreta or S.Cfg.HuntBosses or anyPerBossOn()
end
S.anyHuntOn = anyHuntOn
S.spawnLoop(function()
task.wait(anyHuntOn() and 0.05 or 0.12)
if not anyHuntOn() then lastHuntHp = nil; lastBestModel = nil; return end
local r, h = S.hrp(), S.hum()
if not r or not h or h.Health <= 0 then lastHuntHp = nil; return end
if lastHuntHp and h.Health < lastHuntHp - 0.5 then
evadeUntil = tick() + 1.8
evadeSideSign = -evadeSideSign
end
lastHuntHp = h.Health
if S.bagFull() and S.Cfg.SellWhenFull then
S.doSell(false)
return
end
local bossOnlyHunt = (S.Cfg.HuntBosses == true or anyPerBossOn() or S.Cfg.HuntPreta == true)
and not (S.Cfg.HuntBoar or S.Cfg.HuntDeer or S.Cfg.HuntSnake or S.Cfg.CrocFight or S.Cfg.HuntTiger)
if (not bossOnlyHunt) and (h.Health / math.max(h.MaxHealth, 1)) * 100 <= (tonumber(S.Cfg.CrocFleeHp) or 35) then
if S.Cfg.CrocMove then
S.VUI.setStatus("ล่าสัตว์: เลือดต่ำ ถอยพัก...")
moveStepAway(r, h, r.Position - r.CFrame.LookVector * 10, 32, true)
end
return
end
local kinds = {}
if S.Cfg.HuntBosses or anyPerBossOn() then table.insert(kinds, "boss") end
if S.Cfg.HuntTiger then table.insert(kinds, "tiger") end
if S.Cfg.HuntBoar then table.insert(kinds, "boar") end
if S.Cfg.HuntDeer then table.insert(kinds, "deer") end
if S.Cfg.HuntSnake then table.insert(kinds, "snake") end
if S.Cfg.CrocFight then table.insert(kinds, "croc") end
if S.Cfg.HuntPreta or S.Cfg.HuntBoss_Preta then
local clk = Lighting.ClockTime
if clk >= 19 or clk < 5 or #getMobList({ "preta" }) > 0 then
table.insert(kinds, "preta")
end
end
if #kinds == 0 then return end
local mobs = getMobList(kinds)
local maxR = math.max(tonumber(S.Cfg.CrocRadius) or 15000, 15000)
local best, bestScore = nil, math.huge
local bestD = math.huge
local bSelAll = (tostring(S.Cfg.BossSelect or "All") == "All" or tostring(S.Cfg.BossSelect or "") == "")
for _, item in ipairs(mobs) do
if item.kind == "boss" then
if matchesBossFilter(item.m) then
local d = (item.r.Position - r.Position).Magnitude
local pen = 0
if bSelAll then
local mSt = tostring(item.m:GetAttribute("State") or "")
if mSt == "Sleep" then
pen = 18000
elseif d <= 325 then
pen = -20000
elseif CollectionService:HasTag(item.m, "GarudaWorldBoss") or CollectionService:HasTag(item.m, "TigerSpiritBoss") or CollectionService:HasTag(item.m, "NagaKingBoss") then
pen = -12000
end
end
local sc = d + pen
if d <= math.max(maxR, 25000) and sc < bestScore then bestScore = sc; bestD = d; best = item end
end
elseif item.kind == "preta" then
local d = (item.r.Position - r.Position).Magnitude
if d <= math.max(maxR, 25000) and d < bestScore then bestScore = d; bestD = d; best = item end
else
local d = (item.r.Position - r.Position).Magnitude
if d <= maxR and d < bestScore then bestScore = d; bestD = d; best = item end
end
end
if best and best.m ~= lastBestModel then
lastBestModel = best.m
evadeUntil = 0
blockedCount = 0
elseif not best then
lastBestModel = nil
blockedCount = 0
end
local isBossMob = best and (best.kind == "boss" or best.kind == "preta") or false
local manualBossCombat = (best ~= nil and (best.kind == "boss" or best.kind == "preta"))
local targetKind = best and best.kind or nil
local targetIsSaming = isBossMob and isSamingTarget(best.m) or false
local targetIsGaruda = isBossMob and isGarudaTarget(best.m) or false
local weap, kind = pickCombatWeapon(isBossMob, targetKind, bestD)
local wantHorseNow = (not manualBossCombat and not bossOnlyHunt) and (S.Cfg.HuntUseHorse ~= false) and (not best or ((not targetIsSaming and not targetIsGaruda) and ((kind ~= "sword" and bestD > 165) or (kind == "sword" and bestD > 135))) or (targetIsGaruda and bestD > 235) or (targetIsSaming and bestD > 255))
local cNow = S.char()
local mPhase = cNow and tostring(cNow:GetAttribute("HorseMountPhase") or "") or ""
if (not manualBossCombat) and best and ((kind == "sword" and bestD <= 24) or (targetIsSaming and bestD <= 235) or (targetIsGaruda and bestD <= 215)) and S.Travel.isMounted() then
S.Travel.dismountHorse()
r, h = S.hrp(), S.hum()
if not r or not h then return end
elseif wantHorseNow and not S.Travel.isMounted() and not S.State.travelBusy and mPhase ~= "Mount" and tick() - lastAutoMountAt >= 4.0 then
lastAutoMountAt = tick()
S.VUI.setStatus("ล่าสัตว์: เรียกและขึ้นม้าเตรียมล่า...")
S.Travel.mountHorse(true)
r, h = S.hrp(), S.hum()
if not r or not h then return end
end
if not best then
if S.Cfg.HuntBosses and S.State.autoBossOneShot and (tostring(S.Cfg.BossSelect or "") == S.State.autoBossOneShot) then
local oneKey = S.State.autoBossOneShot
local stillAlive = false
if oneKey == "TigerSpiritBoss" then
local ts = ReplicatedStorage:FindFirstChild("TigerSpiritBoss")
stillAlive = (ts and tostring(ts:GetAttribute("State") or "") == "Active") or false
elseif oneKey == "GarudaWorldBoss" then
local gb = ReplicatedStorage:FindFirstChild("GarudaBoss")
local st = gb and tostring(gb:GetAttribute("State") or "") or ""
stillAlive = (st == "Active" or st == "Enraged" or st == "Spawning" or st == "Intro" or st == "Alive")
elseif oneKey == "NagaKingBoss" then
local nb = ReplicatedStorage:FindFirstChild("NagaBoss")
local st = nb and tostring(nb:GetAttribute("EventState") or "") or ""
stillAlive = (nb and ((st == "Join" or st == "Summon" or st == "Awaken" or st == "Fight") or nb:GetAttribute("GateOpen") == true)) or false
elseif oneKey == "BoneKing" then
local bk = ReplicatedStorage:FindFirstChild("BoneKing")
stillAlive = (bk and bk:GetAttribute("Alive") ~= false) or false
elseif oneKey == "JaradeeBoss" then
local jd = ReplicatedStorage:FindFirstChild("Jaradee")
stillAlive = (jd and jd:GetAttribute("Alive") ~= false) or false
elseif oneKey == "PretaBoss" then
stillAlive = #getMobList({ "preta" }) > 0
end
if not stillAlive then
S.State.autoBossOneShot = nil
S.Cfg.HuntBosses = false
S.Travel.stop(true)
S.VUI.setStatus("บอสในแมพถูกปราบ/หายไปแล้ว -> หยุดล่าอัตโนมัติ")
S.VUI.refreshAll(true)
return
end
end
if bossOnlyHunt then
S.VUI.setStatus("ล็อก & ยิงบอสออโต้: รอบอสในระยะ <= 310 m (ผู้เล่นขยับตัวหลบเอง)")
task.wait(0.18)
return
end
local nowT = tick()
local bestStep, bestStepD = nil, math.huge
local fallbackStep, fallbackD = nil, math.huge
local function considerPt(k, idx, pt)
local key = k .. "_" .. tostring(idx)
local d = Vector3.new(pt.X - r.Position.X, 0, pt.Z - r.Position.Z).Magnitude
if d > 38 then
if d < fallbackD then fallbackD = d; fallbackStep = { kind = k, pt = pt, key = key } end
if (patrolCooldown[key] or 0) <= nowT and d < bestStepD then
bestStepD = d
bestStep = { kind = k, pt = pt, key = key }
end
end
end
for _, k in ipairs(kinds) do
if k == "boss" then
local bSel = tostring(S.Cfg.BossSelect or "All")
local directAdded = false
if bSel == "All" or bSel == "" or bSel == "GarudaWorldBoss" then
local gb = ReplicatedStorage:FindFirstChild("GarudaBoss")
local gSt = gb and tostring(gb:GetAttribute("State") or "") or ""
local gPos = (gSt == "Active" or gSt == "Enraged" or gSt == "Spawning" or gSt == "Intro" or gSt == "Alive") and (gb:GetAttribute("BossPos") or gb:GetAttribute("SpawnPos"))
if typeof(gPos) == "Vector3" and gPos.Magnitude > 1 then
considerPt(k, 101, gPos)
directAdded = true
end
end
if bSel == "All" or bSel == "" or bSel == "TigerSpiritBoss" then
local ts = ReplicatedStorage:FindFirstChild("TigerSpiritBoss")
local tPos = ts and tostring(ts:GetAttribute("State") or "") == "Active" and ts:GetAttribute("BossPos")
if typeof(tPos) == "Vector3" and tPos.Magnitude > 1 then
considerPt(k, 102, tPos)
directAdded = true
end
end
if bSel == "All" or bSel == "" or bSel == "NagaKingBoss" then
local nb = ReplicatedStorage:FindFirstChild("NagaBoss")
local nSt = nb and tostring(nb:GetAttribute("EventState") or "") or "Idle"
local nPos = (nSt ~= "" and nSt ~= "Idle") and nb:GetAttribute("BossPos")
if typeof(nPos) == "Vector3" and nPos.Magnitude > 1 then
considerPt(k, 103, nPos)
directAdded = true
end
end
if not directAdded or bSel == "All" or bSel == "" then
local checkMap = {
BoneKing = function()
local bk = ReplicatedStorage:FindFirstChild("BoneKing")
return not bk or bk:GetAttribute("Alive") ~= false
end,
JaradeeBoss = function()
local jd = ReplicatedStorage:FindFirstChild("Jaradee")
return not jd or jd:GetAttribute("Alive") ~= false
end,
GarudaWorldBoss = function()
local gb = ReplicatedStorage:FindFirstChild("GarudaBoss")
local gSt = gb and tostring(gb:GetAttribute("State") or "") or ""
return gSt == "Active" or gSt == "Enraged" or gSt == "Spawning" or gSt == "Intro" or gSt == "Alive"
end,
TigerSpiritBoss = function()
local ts = ReplicatedStorage:FindFirstChild("TigerSpiritBoss")
return ts and tostring(ts:GetAttribute("State") or "") == "Active"
end,
PretaBoss = function()
local clk = Lighting.ClockTime
return clk >= 19 or clk < 5
end,
}
if bSel ~= "All" and bSel ~= "" and BOSS_PATROL[bSel] then
if not checkMap[bSel] or checkMap[bSel]() then
for idx, pt in ipairs(BOSS_PATROL[bSel]) do considerPt(k, idx, pt) end
end
else
for bKey, pts in pairs(BOSS_PATROL) do
if not checkMap[bKey] or checkMap[bKey]() then
for idx, pt in ipairs(pts) do considerPt(k .. "_" .. bKey, idx, pt) end
end
end
end
end
else
for idx, pt in ipairs(HUNT_PATROL[k] or {}) do considerPt(k, idx, pt) end
end
end
local step = bestStep or fallbackStep
if step then
if not bestStep then
for _, k in ipairs(kinds) do
local list = (k == "boss" and BOSS_PATROL[tostring(S.Cfg.BossSelect or "")] ) or HUNT_PATROL[k] or {}
for idx in ipairs(list) do patrolCooldown[k .. "_" .. tostring(idx)] = nil end
end
end
patrolCooldown[step.key] = nowT + 14
S.VUI.setStatus("ขี่ม้าลาดตระเวนหา: " .. step.kind)
task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(step.pt, 1.5) end) end)
local lastPatrolScan = 0
S.Travel.goTo(step.pt, 24, "ขี่ม้าล่า (" .. step.kind .. ")", function()
if not anyHuntOn() then return true end
local nowS = tick()
if nowS - lastPatrolScan < 0.25 then return false end
lastPatrolScan = nowS
local found = getMobList(kinds)
for _, it in ipairs(found) do
if it.kind ~= "boss" or matchesBossFilter(it.m) then return true end
end
return false
end, { keepMounted = (S.Cfg.HuntUseHorse ~= false) })
else
S.VUI.setStatus("ล่าสัตว์: กำลังค้นหาเป้าหมายถัดไป...")
task.wait(0.15)
end
return
end
if not weap then
S.VUI.setStatus("ล่าสัตว์: ไม่มีอาวุธหรือกระสุนหมด")
task.wait(0.6)
return
end
local rootPos = best.r.Position
local aimPart = best.aim or best.r
if isBossMob and math.abs(aimPart.Position.Y - rootPos.Y) > 25 then
local bodyHit = best.m:FindFirstChild("Torso", true) or best.m:FindFirstChild("UpperTorso", true) or best.m:FindFirstChild("Wings", true)
aimPart = (bodyHit and bodyHit:IsA("BasePart") and bodyHit.CanQuery ~= false) and bodyHit or ((best.r.CanQuery ~= false) and best.r or aimPart)
end
local shootPos = aimPart.Position
local flatVec = Vector3.new(rootPos.X - r.Position.X, 0, rootPos.Z - r.Position.Z)
local flatDist = flatVec.Magnitude
local dist3D = (shootPos - r.Position).Magnitude
if (not manualBossCombat) and kind == "sword" and flatDist <= 115 and not h.SeatPart then
local cEq = S.char()
local curT = cEq and cEq:FindFirstChildOfClass("Tool")
if not curT or curT.Name ~= weap then
pcall(S.equipBagItem, weap)
end
end
local heavyThreat = isBossMob or (best.kind == "tiger")
local maxGunRange = (weap == "SawedOffShotgun") and 54 or (manualBossCombat and ((weap == "Bow") and 285 or 270) or (targetIsGaruda and 215 or (targetIsSaming and 240 or (isBossMob and 230 or 130))))
local bossRadius = (isBossMob and aimPart and weap ~= "SawedOffShotgun") and math.min(60, math.max(aimPart.Size.X, aimPart.Size.Z) * 0.52) or 0
local dangerDist = (kind == "sword") and 0 or math.max((weap == "SawedOffShotgun") and 20 or (targetIsSaming and 92 or (targetIsGaruda and 60 or (isBossMob and 52 or (heavyThreat and 36 or 22)))), bossRadius + 16)
local idealDist = (kind == "sword") and 4.0 or math.max((weap == "SawedOffShotgun") and 34 or (targetIsSaming and 148 or (targetIsGaruda and 120 or (isBossMob and 102 or (heavyThreat and 66 or 48)))), dangerDist + 24)
if best.kind == "preta" or CollectionService:HasTag(best.m, "PretaBoss") then idealDist = 92 end
local chaseRange = (kind == "sword") and 9.5 or maxGunRange
local curRangeCheck = manualBossCombat and dist3D or (targetIsGaruda and dist3D or (isBossMob and flatDist or dist3D))
if manualBossCombat then
if curRangeCheck > chaseRange then
S.VUI.setStatus(string.format("ล็อกบอส %s (%.0f m) · เดินเข้าใกล้ <= %d m เพื่อยิง (หลบสกิลเอง)", best.m.Name, dist3D, chaseRange))
task.wait(0.12)
return
end
local fireRes = "cooldown"
if (kind == "sword" and (flatDist <= 8.5 and dist3D <= 9.5)) or (kind == "gun" and curRangeCheck <= chaseRange) then
fireRes = fireWeaponAt(shootPos, best.m, true, best.kind)
end
if fireRes == "fired" then
blockedCount = 0
S.VUI.setStatus(string.format("ล็อก & ยิง %s [%s] (%.0f m) · หลบสกิลเอง", best.m.Name, tostring(weap), dist3D))
elseif fireRes == "reloading" then
S.VUI.setStatus("กำลังรีโหลด/สลับปืนยิง " .. best.m.Name .. "...")
elseif fireRes == "blocked" then
S.VUI.setStatus("มุมยิง " .. best.m.Name .. " ติดกำแพง/ฉาก · ขยับหามุมยิงเอง")
end
return
end
if curRangeCheck > chaseRange then
if flatDist > 165 then
local snapRoot = rootPos
local awayXZ = flatVec.Magnitude > 0.2 and (-flatVec.Unit) or Vector3.new(0, 0, 1)
local rawGoal = rootPos + awayXZ * idealDist
if targetIsSaming then rawGoal = clampSamingPos(rawGoal) end
local gyGoal = (S.Travel and S.Travel.groundY) and S.Travel.groundY(rawGoal, r.Position.Y, rootPos.Y, true) or rootPos.Y
local goalPos = Vector3.new(rawGoal.X, gyGoal, rawGoal.Z)
S.VUI.setStatus(string.format("ไล่ล่า %s (%.0f m)", best.m.Name, flatDist))
S.Travel.goTo(goalPos, math.max(12, idealDist * 0.45), "ไล่ล่า " .. best.m.Name, function()
if not anyHuntOn() or not best.m.Parent then return true end
if (best.r.Position - snapRoot).Magnitude > 38 then return true end
local curR = S.hrp()
if not curR then return true end
local dNow = targetIsGaruda and (best.r.Position - curR.Position).Magnitude or (isBossMob
and Vector3.new(best.r.Position.X - curR.Position.X, 0, best.r.Position.Z - curR.Position.Z).Magnitude
or (best.r.Position - curR.Position).Magnitude)
return dNow <= math.min(135, math.max(24, chaseRange * 0.85))
end, { keepMounted = (S.Cfg.HuntUseHorse ~= false and kind ~= "sword" and not targetIsSaming and not (targetIsGaruda and flatDist <= 220)), dismountAtGoal = (kind == "sword" or targetIsSaming or targetIsGaruda) })
else
local hm = h.SeatPart and S.Travel.isMounted()
local chaseDirXZ = flatVec.Magnitude > 0.2 and flatVec.Unit or Vector3.new(0, 0, 1)
local moveDest = targetIsSaming and clampSamingPos(rootPos) or rootPos
S.VUI.setStatus(string.format("ประชิด %s (%.0f m)", best.m.Name, flatDist))
if hm and hm.Parent and kind ~= "sword" then
h.WalkSpeed = math.max(h.WalkSpeed, 26)
if S.Travel.setRideDir then S.Travel.setRideDir(chaseDirXZ) end
pcall(function() h:Move(chaseDirXZ, false) end)
task.wait(0.08)
if S.Travel.setRideDir then S.Travel.setRideDir(nil) end
pcall(function() h:Move(Vector3.zero, false) end)
else
if hm and kind == "sword" then S.Travel.dismountHorse() end
if type(S.setCharSprint) == "function" then pcall(S.setCharSprint, true) end
local cWalkH = S.char()
if (not cWalkH or (cWalkH:GetAttribute("CombatSpeed") or -1) < 0) and h.WalkSpeed < 24 then h.WalkSpeed = math.clamp(tonumber(S.Cfg.WalkBoost) or 26, 24, 26) end
if kind == "sword" and flatDist <= 42 then
local bVelH = best.r.AssemblyLinearVelocity
local leadH = (typeof(bVelH) == "Vector3") and (moveDest + Vector3.new(bVelH.X, 0, bVelH.Z) * 0.24) or moveDest
pcall(function() h:MoveTo(leadH) end)
if flatDist > 5 and r.AssemblyLinearVelocity.Magnitude < 2.2 then pcall(function() h.Jump = true end) end
task.wait(0.05)
elseif S.Travel and S.Travel.walkStep then
S.Travel.walkStep(moveDest, 0.25)
else
h:MoveTo(moveDest)
end
end
end
r, h = S.hrp(), S.hum()
if not r or not h or not best.m.Parent then return end
rootPos = best.r.Position
shootPos = aimPart.Position
flatVec = Vector3.new(rootPos.X - r.Position.X, 0, rootPos.Z - r.Position.Z)
flatDist = flatVec.Magnitude
dist3D = (shootPos - r.Position).Magnitude
else
if S.Travel.setRideDir then S.Travel.setRideDir(nil) end
if h.SeatPart then pcall(function() h:Move(Vector3.zero, false) end) end
end
local dodgedBoss = false
if S.Cfg.CrocMove ~= false and isBossMob then
dodgedBoss = stepBossEvasion(r, h, best.m, rootPos, flatDist, dangerDist, idealDist, maxGunRange, targetIsSaming, targetIsGaruda)
if dodgedBoss then
S.VUI.setStatus(string.format("หลบสกิล & ยิง %s (%.0f m)", best.m.Name, flatDist))
r, h = S.hrp(), S.hum()
if not r or not h or not best.m.Parent then return end
rootPos = best.r.Position
shootPos = aimPart.Position
flatVec = Vector3.new(rootPos.X - r.Position.X, 0, rootPos.Z - r.Position.Z)
flatDist = flatVec.Magnitude
dist3D = (shootPos - r.Position).Magnitude
end
end
if not dodgedBoss and (tick() < evadeUntil or (flatDist < dangerDist and kind == "gun")) and S.Cfg.CrocMove ~= false and tick() >= nextDodgeAt then
nextDodgeAt = tick() + 0.45
S.VUI.setStatus(string.format("ถอยหลบ & ยิง %s (%.0f m)", best.m.Name, flatDist))
if kind == "gun" and flatDist > maxGunRange * 0.78 then
local awayXZ = flatVec.Magnitude > 0.2 and (-flatVec.Unit) or Vector3.new(0, 0, 1)
local sidePt = rootPos + Vector3.new(-awayXZ.Z * evadeSideSign, 0, awayXZ.X * evadeSideSign) * 14
moveStepAway(r, h, sidePt, 14, true, false)
else
moveStepAway(r, h, rootPos, kind == "sword" and 12 or 18, true, (tick() < evadeUntil and not h.SeatPart))
end
r, h = S.hrp(), S.hum()
if not r or not h or not best.m.Parent then return end
rootPos = best.r.Position
shootPos = aimPart.Position
flatVec = Vector3.new(rootPos.X - r.Position.X, 0, rootPos.Z - r.Position.Z)
flatDist = flatVec.Magnitude
dist3D = (shootPos - r.Position).Magnitude
end
local fireRes = "cooldown"
if kind == "sword" and (flatDist <= 10.5 or dist3D <= 11.5) then
fireRes = fireWeaponAt(shootPos, best.m, isBossMob, targetKind)
elseif kind == "gun" and (curRangeCheck <= chaseRange + 15) then
fireRes = fireWeaponAt(shootPos, best.m, isBossMob, targetKind)
end
if fireRes == "blocked" then
blockedCount = blockedCount + 1
S.VUI.setStatus("หามุมยิง " .. best.m.Name .. "...")
if blockedCount >= 2 and h.SeatPart and flatDist < 220 then
S.Travel.dismountHorse()
blockedCount = 0
else
if blockedCount % 4 == 0 then evadeSideSign = -evadeSideSign end
local toDir = flatVec.Magnitude > 0.2 and flatVec.Unit or Vector3.new(0, 0, 1)
local sideVec = Vector3.new(-toDir.Z * evadeSideSign, 0, toDir.X * evadeSideSign)
local stepDir = (flatDist > 38)
and (toDir * 0.86 + sideVec * 0.34).Unit
or (sideVec * 0.72 + toDir * 0.50).Unit
local hm = h.SeatPart and S.Travel.isMounted()
if hm and hm.Parent then
local tMv = tick()
h.WalkSpeed = math.max(h.WalkSpeed, 26)
local dirXZ = Vector3.new(stepDir.X, 0, stepDir.Z).Unit
if S.Travel.setRideDir then S.Travel.setRideDir(dirXZ) end
while S.alive and hm.Parent and tick() - tMv < 0.22 do
pcall(function() h:Move(dirXZ, false) end)
RunService.Heartbeat:Wait()
end
if S.Travel.setRideDir then S.Travel.setRideDir(nil) end
pcall(function() h:Move(Vector3.zero, false) end)
else
if type(S.setCharSprint) == "function" then pcall(S.setCharSprint, true) end
if h.WalkSpeed < 24 then h.WalkSpeed = math.clamp(tonumber(S.Cfg.WalkBoost) or 25, 24, 26) end
local bStepDest = r.Position + stepDir * 24
if S.Travel and S.Travel.walkStep then
S.Travel.walkStep(bStepDest, 0.22)
else
h:MoveTo(bStepDest)
end
task.wait(0.18)
end
end
elseif fireRes == "reloading" then
S.VUI.setStatus("กำลังรีโหลดกระสุน (" .. best.m.Name .. ")...")
if kind == "gun" and flatDist < idealDist * 0.85 and S.Cfg.CrocMove ~= false and tick() >= nextDodgeAt then
nextDodgeAt = tick() + 0.55
moveStepAway(r, h, rootPos, 16, true, false)
end
elseif fireRes == "fired" then
blockedCount = 0
S.VUI.setStatus(string.format(kind == "sword" and "ถือดาบฟัน %s (%.0f m)" or "กำลังยิง %s (%.0f m)", best.m.Name, flatDist))
end
end)
local spellBar = {}
if S.R.BagSync and S.R.BagSync:IsA("RemoteEvent") then
S.trackConn(S.R.BagSync.OnClientEvent:Connect(function(payload)
if type(payload) == "table" and type(payload.spells) == "table" then
spellBar = payload.spells
end
end))
end
local function castSpellById(sid)
if not S.R.BagAct then return false end
for slot = 1, 3 do
local cur = spellBar[slot] or spellBar[tostring(slot)]
local cid = type(cur) == "table" and tostring(cur.id or "") or tostring(cur or "")
if cid == sid then
pcall(function() S.R.BagAct:FireServer("cast", slot) end)
return true
end
end
local idx, slot = S.bagFind(sid)
if idx and slot then
pcall(function() S.R.BagAct:FireServer("spellequip", idx, nil, sid) end)
task.wait(0.12)
pcall(function() S.R.BagAct:FireServer("cast", 1) end)
return true
end
return false
end
local CHAIN_SLOTS = {
"spell_kongkraphan", "spell_khwaithanu", "spell_haste",
"spell_salaiakom", "spell_wato", "spell_mahaut", "spell_zombiesummon",
}
S.spawnLoop(function()
task.wait(0.8)
local c = S.char()
if not c then return end
if c:GetAttribute("SpellPose") or c:GetAttribute("CastingSpell") then return end
if S.Cfg.InvisKeep and not c:GetAttribute("Invisible") then
if castSpellById("spell_invis") then task.wait(1.5) end
end
if S.Cfg.SpellChain then
for _, sid in ipairs(CHAIN_SLOTS) do
if not S.Cfg.SpellChain then break end
if castSpellById(sid) then
task.wait(1.2)
end
end
end
end)
local function findLiveMeditateZone(zoneId)
if zoneId == "temple" then
local tmz = ReplicatedStorage:FindFirstChild("TempleMeditationZones")
if tmz then
for _, ch in ipairs(tmz:GetChildren()) do
local cf = ch:GetAttribute("CF")
if typeof(cf) == "CFrame" then
return cf.Position, nil
end
end
end
return Vector3.new(1180, 61.7, -941), nil
end
local wantLv1 = (zoneId == "lv1")
local fallback = wantLv1 and Vector3.new(-1174, 215, -1026) or Vector3.new(1373, 107, -403)
task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(fallback, 2) end) end)
local mz = workspace:FindFirstChild("MeditationZones")
if mz then
for _, ch in ipairs(mz:GetChildren()) do
local nl = ch.Name:lower()
if (wantLv1 and (nl:find("lv1") or nl:find("1"))) or (not wantLv1 and (nl:find("lv3") or nl:find("3"))) then
local zp = ch:FindFirstChild("Zone")
if zp and zp:IsA("BasePart") then
return zp.Position, zp
end
end
end
end
return fallback, nil
end
local function pickFreeMeditateSpot(zPos, zPart, zoneId)
local rad = zPart and math.max(1.5, math.min(zPart.Size.X, zPart.Size.Z) * 0.5 - 1.2) or (zoneId == "lv3" and 6.2 or zoneId == "temple" and 3.2 or 9.0)
local others = {}
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= lp and pl.Character then
local pr = pl.Character:FindFirstChild("HumanoidRootPart")
if pr and (pr.Position - zPos).Magnitude <= rad + 8 then
table.insert(others, pr.Position)
end
end
end
if #others == 0 then return zPos, 999 end
local bestSpot, bestClear = zPos, -1
local rings = { 0, math.min(2.6, rad * 0.42), math.min(4.8, rad * 0.78), math.max(1.5, rad - 0.6) }
for _, rOff in ipairs(rings) do
local count = (rOff == 0) and 1 or 8
for i = 0, count - 1 do
local ang = (i / count) * math.pi * 2
local cand = Vector3.new(zPos.X + math.cos(ang) * rOff, zPos.Y, zPos.Z + math.sin(ang) * rOff)
local minD = math.huge
for _, op in ipairs(others) do
local d = Vector3.new(cand.X - op.X, 0, cand.Z - op.Z).Magnitude
if d < minD then minD = d end
end
if minD > bestClear then
bestClear = minD
bestSpot = cand
end
if minD >= 4.2 then return cand, minD end
end
end
return bestSpot, bestClear
end
local lastSitAttemptAt, sitFailCount, wasMed = 0, 0, false
S.spawnLoop(function()
task.wait(0.8)
if not S.Cfg.AutoMeditate or S.mode then sitFailCount = 0; wasMed = false; return end
if S.State.eating or S.State.buyingFood or S.State.travelBusy then return end
local c, r, h = S.char(), S.hrp(), S.hum()
if not c or not r or not h or h.Health <= 0 then wasMed = false; return end
if c:GetAttribute("TempleMeditating") == true or c:GetAttribute("Meditating") == true then
sitFailCount = 0
wasMed = true
return
end
if wasMed then
wasMed = false
sitFailCount = 0
lastSitAttemptAt = 0
S.State.travelCancel = false
end
local zoneId = S.Cfg.MeditateZone or "lv3"
local zPos, zPart = findLiveMeditateZone(zoneId)
local sitPos = pickFreeMeditateSpot(zPos, zPart, zoneId)
local insideZone = false
if zPart then
local rel = zPart.CFrame:PointToObjectSpace(r.Position)
local rad = math.max(1, math.min(zPart.Size.X, zPart.Size.Z) * 0.5 - 0.6)
insideZone = (math.abs(rel.Y) <= zPart.Size.Y * 0.5 + 3) and (Vector2.new(rel.X, rel.Z).Magnitude <= rad)
else
local flatD = Vector3.new(zPos.X - r.Position.X, 0, zPos.Z - r.Position.Z).Magnitude
local maxR = (zoneId == "lv3") and 6.8 or (zoneId == "temple" and 4.5 or 9.8)
insideZone = (flatD <= maxR) and (math.abs(r.Position.Y - zPos.Y) <= 12)
end
if not insideZone then
S.State.travelCancel = false
local flatDist = Vector3.new(sitPos.X - r.Position.X, 0, sitPos.Z - r.Position.Z).Magnitude
local elevDiff = math.abs(sitPos.Y - r.Position.Y)
S.VUI.setStatus("เดินทางไปแดนสมาธิ (" .. tostring(zoneId) .. ")...")
if flatDist > 260 then
local approachDist = (elevDiff > 22) and 200 or 6
S.Travel.goTo(sitPos, approachDist, "แดนสมาธิ", function() return not S.Cfg.AutoMeditate or S.State.eating or S.State.buyingFood end, { dismountAtGoal = true })
elseif flatDist > 120 and elevDiff <= 20 then
S.Travel.goTo(sitPos, 6, "แดนสมาธิ", function() return not S.Cfg.AutoMeditate or S.State.eating or S.State.buyingFood end, { dismountAtGoal = true })
else
if S.Travel.isMounted() then S.Travel.dismountHorse() end
S.Travel.walkTo(sitPos, 3.0, function() return not S.Cfg.AutoMeditate or S.State.eating or S.State.buyingFood end, 45)
end
return
end
local crowded = false
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= lp and pl.Character then
local pr = pl.Character:FindFirstChild("HumanoidRootPart")
if pr and Vector3.new(pr.Position.X - r.Position.X, 0, pr.Position.Z - r.Position.Z).Magnitude < 2.6 then
crowded = true
break
end
end
end
if crowded and Vector3.new(sitPos.X - r.Position.X, 0, sitPos.Z - r.Position.Z).Magnitude > 1.8 then
S.VUI.setStatus("ขยับหามุมว่างในวงสมาธิ...")
S.Travel.walkTo(sitPos, 1.8, function() return not S.Cfg.AutoMeditate or S.State.eating or S.State.buyingFood end, 8)
end
if S.Travel.isMounted() then S.Travel.dismountHorse() end
r, h = S.hrp(), S.hum()
if not r or not h then return end
local cs = c:GetAttribute("CombatState")
if cs ~= nil and cs ~= "Idle" then
S.VUI.setStatus("รอสถานะปกติก่อนกลับไปนั่งสมาธิ...")
return
end
pcall(function()
if h.Sit then h.Sit = false end
if h.PlatformStand then h.PlatformStand = false end
h:MoveTo(r.Position)
h:Move(Vector3.zero, false)
r.AssemblyLinearVelocity = Vector3.zero
end)
local settleStart = os.clock()
while S.alive and S.Cfg.AutoMeditate and os.clock() - settleStart < 1.2 do
r, h = S.hrp(), S.hum()
if not r or not h then return end
if h.MoveDirection.Magnitude < 0.05 and r.AssemblyLinearVelocity.Magnitude < 1.5 then break end
pcall(function() h:Move(Vector3.zero, false) end)
task.wait(0.1)
end
local sitCd = (lastSitAttemptAt == 0) and 0 or math.min(2.5 + sitFailCount * 2.5, 10)
if os.clock() - lastSitAttemptAt < sitCd then
S.VUI.setStatus("รอจังหวะนั่งสมาธิอย่างปลอดภัย...")
return
end
if not S.Cfg.AutoMeditate or not S.alive or S.State.eating or S.State.buyingFood then return end
lastSitAttemptAt = os.clock()
S.VUI.setStatus("กำลังนั่งสมาธิเพิ่มความชำนาญ...")
if zoneId == "temple" then
if S.R.TempleSit then pcall(function() S.R.TempleSit:FireServer("Sit") end) end
else
if S.R.MysterySit then pcall(function() S.R.MysterySit:FireServer("Sit") end)
elseif S.R.TempleSit then pcall(function() S.R.TempleSit:FireServer("Sit") end) end
end
local satOk = false
for _ = 1, 22 do
task.wait(0.12)
c = S.char()
if not S.Cfg.AutoMeditate or not c then break end
if c:GetAttribute("TempleMeditating") == true or c:GetAttribute("Meditating") == true then
satOk = true
sitFailCount = 0
wasMed = true
break
end
end
if not satOk and S.Cfg.AutoMeditate and S.alive then
sitFailCount = math.min(sitFailCount + 1, 4)
local altSpot = pickFreeMeditateSpot(zPos, zPart, zoneId)
if Vector3.new(altSpot.X - r.Position.X, 0, altSpot.Z - r.Position.Z).Magnitude > 1.5 then
S.Travel.walkTo(altSpot, 1.5, function() return not S.Cfg.AutoMeditate or S.State.eating or S.State.buyingFood end, 6)
end
end
end)
end)()
;(function()
local TF = {
state = nil,
lastFetchAt = 0,
fetching = false,
status = "รอเปิดใช้งาน",
currentTargetName = "-",
killsDoneSession = 0,
lastBestStage = 0,
}
S.TitleFarm = TF
local DEMON_FALLBACK_TIERS = {
{ Id = "demon_1", Name = "นักล่าอสูร", Stage = 1, QuestKind = "tiger", Req = { MonsterKills = { Need = 200 }, BossKills = { Need = 1 } }, QuestText = "ล่าเสือในป่า", QuestGoal = 10 },
{ Id = "demon_2", Name = "ผู้พิชิตปีศาจ", Stage = 2, QuestKind = "croc", Req = { MonsterKills = { Need = 750 }, BossKills = { Need = 2 } }, QuestText = "ล่าจระเข้", QuestGoal = 20 },
{ Id = "demon_3", Name = "จอมปราบอสูร", Stage = 3, QuestKind = "boss", Req = { MonsterKills = { Need = 1500 }, BossKills = { Need = 4 } }, QuestText = "ฆ่าบอสโดยไม่ตายระหว่างการต่อสู้", QuestGoal = 1 },
{ Id = "demon_4", Name = "ราชันนักล่า", Stage = 4, QuestKind = "boss", Req = { MonsterKills = { Need = 3000 }, BossKills = { Need = 7 } }, QuestText = "ฆ่าบอส 2 ตัวภายใน 30 นาที", QuestGoal = 1 },
{ Id = "demon_5", Name = "เทพอสูร", Stage = 5, QuestKind = "boss5", Req = { MonsterKills = { Need = 5000 }, BossKills = { Need = 10 } }, QuestText = "ล้มบอสให้ครบทุกชนิด (เปรต · ราชากระดูก · จระเข้ดี)", QuestGoal = 3 },
}
local function getDemonPath()
local st = TF.state
if type(st) ~= "table" or type(st.Paths) ~= "table" then return nil end
for _, p in ipairs(st.Paths) do
if p.Id == "demon" then return p end
end
return nil
end
local function getHighestUnlockedDemonTier(demon)
if not demon or type(demon.Tiers) ~= "table" then return nil end
local best = nil
for _, t in ipairs(demon.Tiers) do
if t.Unlocked and (not best or (tonumber(t.Stage) or 0) > (tonumber(best.Stage) or 0)) then
best = t
end
end
return best
end
local tfRateLimitUntil, tfLastEquipAt, tfEquipping = 0, 0, false
local function applyTitleState(stTbl)
if type(stTbl) ~= "table" then return end
TF.state = stTbl
local demon = getDemonPath()
local bestTier = getHighestUnlockedDemonTier(demon)
local bestStage = bestTier and (tonumber(bestTier.Stage) or 0) or 0
if bestStage > TF.lastBestStage then
if TF.lastBestStage > 0 and bestTier then
S.VUI.notify(string.format("ปลดล็อกฉายาใหม่: ขั้น %d · %s!", bestStage, tostring(bestTier.Name)), 5)
end
TF.lastBestStage = bestStage
if S.Cfg.TitleDemonAuto and S.Cfg.TitleDemonAutoEquip ~= false and bestTier and TF.state.Equipped ~= bestTier.Id and not tfEquipping and tick() - tfLastEquipAt >= 4.0 and tick() >= tfRateLimitUntil then
task.spawn(TF.equipBestDemon, false)
end
elseif TF.lastBestStage == 0 and bestStage > 0 then
TF.lastBestStage = bestStage
end
end
function TF.equipBestDemon(notifyUser)
local req = S.R.TitleReq
if not req then return false, "ไม่พบ TitleRequest" end
local demon = getDemonPath()
local best = getHighestUnlockedDemonTier(demon)
if not best then
if notifyUser then S.VUI.notify("ยังไม่ได้ปลดล็อกฉายาเส้นทางอสูร", 3) end
return false, "ยังไม่มีขั้นที่ปลดล็อก"
end
if TF.state and TF.state.Equipped == best.Id then
if notifyUser then S.VUI.notify("สวมใส่ฉายา " .. tostring(best.Name) .. " อยู่แล้ว", 2.5) end
return true, best.Id
end
local now = tick()
if tfEquipping or now < tfRateLimitUntil or ((not notifyUser) and (now - tfLastEquipAt) < 4.0) then
return false, "คูลดาวน์"
end
tfEquipping = true
tfLastEquipAt = now
local ok, res = pcall(function() return req:InvokeServer("Equip", best.Id) end)
tfEquipping = false
if ok and type(res) == "table" and res.ok then
TF.state.Equipped = best.Id
if notifyUser then S.VUI.notify("สวมใส่ฉายา: " .. tostring(best.Name) .. " แล้ว!", 3.5) end
return true, best.Id
end
if ok and type(res) == "table" and res.err == "RateLimited" then
tfRateLimitUntil = tick() + 3.5
end
return false, "สวมใส่ไม่สำเร็จ"
end
function TF.refresh(force, isAuto)
if not S.R.TitleReq then return nil end
local now = tick()
if now < tfRateLimitUntil then return TF.state end
local minGap = force and (isAuto and 2.8 or 0.9) or 10.0
if TF.state and (now - TF.lastFetchAt) < minGap then
return TF.state
end
if TF.fetching then return TF.state end
TF.fetching = true
TF.lastFetchAt = now
local ok, res = pcall(function() return S.R.TitleReq:InvokeServer("Get") end)
TF.fetching = false
TF.lastFetchAt = tick()
if ok and type(res) == "table" then
if res.ok and type(res.state) == "table" then
applyTitleState(res.state)
elseif res.err == "RateLimited" then
tfRateLimitUntil = tick() + 3.5
end
end
return TF.state
end
if S.R.TitlePush and S.R.TitlePush:IsA("RemoteEvent") then
S.trackConn(S.R.TitlePush.OnClientEvent:Connect(function(a1, a2)
if a1 == "State" and type(a2) == "table" then
TF.lastFetchAt = tick()
applyTitleState(a2)
elseif (a1 == "Unlocked" or a1 == "QuestDone") and type(a2) == "table" then
task.spawn(function() TF.refresh(true, true) end)
elseif type(a1) == "table" then
task.spawn(function() TF.refresh(true, true) end)
end
end))
end
function TF.getNextPlan()
local demon = getDemonPath()
local tiers = (demon and type(demon.Tiers) == "table") and demon.Tiers or DEMON_FALLBACK_TIERS
local targetTier = nil
for _, t in ipairs(tiers) do
if not t.Unlocked then
targetTier = t
break
end
end
if not targetTier then
return { allDone = true, stage = 5, tier = tiers[#tiers], mkRem = 0, bkRem = 0, qDone = true, monsterKinds = {} }
end
local stage = tonumber(targetTier.Stage) or 1
local req = targetTier.Req or {}
local mkHave = tonumber(req.MonsterKills and req.MonsterKills.Have) or 0
local mkNeed = tonumber(req.MonsterKills and req.MonsterKills.Need) or 0
local bkHave = tonumber(req.BossKills and req.BossKills.Have) or 0
local bkNeed = tonumber(req.BossKills and req.BossKills.Need) or 0
local mkRem = math.max(0, mkNeed - mkHave)
local bkRem = math.max(0, bkNeed - bkHave)
local qDone = (targetTier.QuestDone == true)
local qProg = tonumber(targetTier.QuestProgress) or 0
local qGoal = tonumber(targetTier.QuestGoal) or 0
local focus = tostring(S.Cfg.TitleFarmFocus or "Auto")
local pool = tostring(S.Cfg.TitleMonsterPool or "All")
local huntBoss = (S.Cfg.TitleHuntBoss ~= false) and (focus ~= "MonstersOnly")
local wantBoss = huntBoss and (bkRem > 0 or (stage >= 3 and not qDone) or focus == "BossFirst")
local monsterKinds = {}
if focus == "Auto" and not qDone and stage == 1 then
monsterKinds = { "tiger" }
elseif focus == "Auto" and not qDone and stage == 2 then
monsterKinds = { "croc" }
elseif pool == "All" or pool == "" then
monsterKinds = { "tiger", "croc", "boar", "deer", "snake" }
else
monsterKinds = { pool }
end
return {
allDone = false,
stage = stage,
tier = targetTier,
mkHave = mkHave, mkNeed = mkNeed, mkRem = mkRem,
bkHave = bkHave, bkNeed = bkNeed, bkRem = bkRem,
qDone = qDone, qProg = qProg, qGoal = qGoal,
wantBoss = wantBoss,
monsterKinds = monsterKinds,
}
end
function TF.getSummary()
local st = TF.state
if not st then
return string.format("ยังไม่โหลดข้อมูลเซิร์ฟเวอร์ | %s", tostring(TF.status))
end
local eq = st.Equipped and tostring(st.Equipped) or "ยังไม่สวมใส่"
local plan = TF.getNextPlan()
if plan.allDone then
return string.format("สวมใส่: %s | ปลดล็อกครบ 5/5 ขั้นแล้ว! | %s", eq, tostring(TF.status))
end
local t = plan.tier
return string.format(
"ขั้นที่ %d/5 · %s | มอน %d/%d · บอส %d/%d · เควส %d/%d | %s",
plan.stage, tostring(t and t.Name or ""), plan.mkHave, plan.mkNeed, plan.bkHave, plan.bkNeed, plan.qProg, plan.qGoal, tostring(TF.status)
)
end
function TF.getBreakdownText()
local demon = getDemonPath()
if not demon or type(demon.Tiers) ~= "table" then
return "กด \"รีเฟรชข้อมูลฉายา\" หรือเปิดใช้งานเพื่อดึงข้อมูลทั้ง 5 ขั้นจากเซิร์ฟเวอร์"
end
local lines = {}
for _, t in ipairs(demon.Tiers) do
local mark = t.Unlocked and "[ปลดแล้ว]" or "[กำลังไล่]"
local mk = t.Req and t.Req.MonsterKills
local bk = t.Req and t.Req.BossKills
table.insert(lines, string.format(
"%s ขั้น %d %s: มอน %d/%d · บอส %d/%d · เควส %d/%d",
mark, tonumber(t.Stage) or 0, tostring(t.Name or ""),
tonumber(mk and mk.Have) or 0, tonumber(mk and mk.Need) or 0,
tonumber(bk and bk.Have) or 0, tonumber(bk and bk.Need) or 0,
tonumber(t.QuestProgress) or 0, tonumber(t.QuestGoal) or 0
))
end
return table.concat(lines, "\n")
end
local function isDemon5Boss(m)
if not m then return false end
if CollectionService:HasTag(m, "PretaBoss") or CollectionService:HasTag(m, "BoneKing") or CollectionService:HasTag(m, "JaradeeBoss") then
return true
end
local fn = (m.Name .. " " .. m:GetFullName()):lower()
return fn:find("pretaboss") or fn:find("boneking") or fn:find("jaradee") or fn:find("จระดี") or fn:find("กระดูก") or fn:find("เปรต")
end
local TITLE_HUNTER_TIGER_PTS = {
Vector3.new(-4420, 115, 3420),
Vector3.new(-4650, 110, 3550),
Vector3.new(-4920, 120, 3880),
}
local TITLE_FOREST_MOB_HUB = {
Vector3.new(-150, 26, -1100),
Vector3.new(-350, 22, -960),
Vector3.new(-12, 33, -980),
}
local TITLE_CROC_FALLBACK = {
Vector3.new(-120, 4, -610),
Vector3.new(-420, 4, -690),
Vector3.new(-400, 4, -1070),
Vector3.new(-440, 4, -1470),
Vector3.new(220, 4, -1370),
Vector3.new(-200, 4, -1490),
Vector3.new(-260, 12, 260),
Vector3.new(4605, 25, 198),
Vector3.new(4831, 21, 240),
}
local lastHunterTripAt = 0
local function getActiveBossPos()
local out = {}
local gb = ReplicatedStorage:FindFirstChild("GarudaBoss")
local gp = gb and tostring(gb:GetAttribute("State") or "") == "Active" and gb:GetAttribute("BossPos")
if typeof(gp) == "Vector3" then table.insert(out, { name = "GarudaWorldBoss", pos = gp }) end
local ts = ReplicatedStorage:FindFirstChild("TigerSpiritBoss")
local tp = ts and tostring(ts:GetAttribute("State") or "") == "Active" and ts:GetAttribute("BossPos")
if typeof(tp) == "Vector3" then table.insert(out, { name = "TigerSpiritBoss", pos = tp }) end
return out
end
local function getPatrolPointsForKind(k, allowFarHunter)
if k == "tiger" then
local pts = {}
for _, p in ipairs(TITLE_FOREST_MOB_HUB) do table.insert(pts, p) end
if allowFarHunter then
for _, p in ipairs(TITLE_HUNTER_TIGER_PTS) do table.insert(pts, p) end
end
return pts
elseif k == "croc" then
local pts, seen = {}, {}
local sp = workspace:FindFirstChild("CrocodileSpawns")
if sp then
for _, ch in ipairs(sp:GetChildren()) do
if ch:IsA("BasePart") then
local p = Vector3.new(ch.Position.X, math.max(ch.Position.Y, 4), ch.Position.Z)
local id = math.floor(p.X / 40) .. "_" .. math.floor(p.Z / 40)
if not seen[id] then seen[id] = true; table.insert(pts, p) end
end
end
end
for _, p in ipairs(TITLE_CROC_FALLBACK) do
local id = math.floor(p.X / 40) .. "_" .. math.floor(p.Z / 40)
if not seen[id] then seen[id] = true; table.insert(pts, p) end
end
return pts
elseif k == "boss" then
local pts = {}
for _, bInfo in ipairs(getActiveBossPos()) do table.insert(pts, bInfo.pos) end
local base = (S.Combat and S.Combat.patrol and S.Combat.patrol.boss) or {}
for _, p in ipairs(base) do table.insert(pts, p) end
return pts
end
return (S.Combat and S.Combat.patrol and S.Combat.patrol[k]) or {}
end
local patrolCooldown = {}
local lastHp, evadeUntil, lastTargetModel, lastMountAt = nil, 0, nil, 0
local lastKillCountAt, fillerUntil, lastPlanStage, nextTfDodgeAt, tfBlockedCount = 0, 0, 0, 0, 0
local function onTitleShotConfirm(payload)
if S.Cfg.TitleDemonAuto and type(payload) == "table" and payload.by == lp and payload.killed == true then
TF.killsDoneSession = TF.killsDoneSession + 1
task.spawn(function() TF.refresh(true, true) end)
end
end
if S.R.GunShot and S.R.GunShot:IsA("RemoteEvent") then
S.trackConn(S.R.GunShot.OnClientEvent:Connect(onTitleShotConfirm))
end
if S.R.RangeShot and S.R.RangeShot:IsA("RemoteEvent") then
S.trackConn(S.R.RangeShot.OnClientEvent:Connect(onTitleShotConfirm))
end
task.defer(function()
task.wait(1.5)
if S.alive then TF.refresh(true) end
end)
S.spawnLoop(function()
task.wait(S.Cfg.TitleDemonAuto and 0.05 or 0.25)
if not S.Cfg.TitleDemonAuto then
lastHp = nil
lastTargetModel = nil
TF.currentTargetName = "-"
table.clear(patrolCooldown)
fillerUntil = 0
lastPlanStage = 0
lastHunterTripAt = 0
tfBlockedCount = 0
return
end
local r, h = S.hrp(), S.hum()
if not r or not h or h.Health <= 0 then lastHp = nil; return end
if lastHp and h.Health < lastHp - 0.5 then
evadeUntil = tick() + 1.8
end
lastHp = h.Health
TF.refresh(false)
local plan = TF.getNextPlan()
if plan.stage ~= lastPlanStage then
lastPlanStage = plan.stage
table.clear(patrolCooldown)
fillerUntil = 0
end
if plan.allDone then
TF.status = "ปลดล็อกครบ 5/5 ขั้นแล้ว!"
S.VUI.notify("ปั้มฉายาเส้นทางอสูรครบ 5 ขั้นแล้ว!", 5)
if S.Cfg.TitleDemonAutoEquip ~= false then
TF.equipBestDemon(false)
end
S.Cfg.TitleDemonAuto = false
S.Travel.stop(true)
S.VUI.setStatus("ปั้มฉายาอสูรครบทั้ง 5 ขั้นแล้ว!")
S.VUI.refreshAll(true)
S.save()
return
end
if S.bagFull and S.bagFull() and S.Cfg.SellWhenFull then
TF.status = "ย่ามเต็ม กำลังขายของ..."
S.doSell(false)
return
end
local minHpPct = (plan.stage == 3 and not plan.qDone)
and math.max(tonumber(S.Cfg.CrocFleeHp) or 35, 50)
or (tonumber(S.Cfg.CrocFleeHp) or 35)
if (h.Health / math.max(h.MaxHealth, 1)) * 100 <= minHpPct then
TF.status = "เลือดต่ำ ถอยฟื้นฟู..."
S.VUI.setStatus("ปั้มฉายา: เลือดต่ำ ถอยหลบป้องกันตาย...")
if S.Combat and S.Combat.moveStepAway then
S.Combat.moveStepAway(r, h, r.Position - r.CFrame.LookVector * 10, 32, true)
end
return
end
local best, bestD = nil, math.huge
if plan.wantBoss then
local bosses = S.Combat.getMobList({ "boss", "preta" })
local bestScore = -math.huge
for _, item in ipairs(bosses) do
local d = (item.r.Position - r.Position).Magnitude
local score = -d
if plan.stage == 5 and not plan.qDone and isDemon5Boss(item.m) then
score = score + 250000
end
if score > bestScore then
bestScore = score
best = item
bestD = d
end
end
if not best then
local activeBosses = getActiveBossPos()
if #activeBosses > 0 then
local chosenB = activeBosses[1]
TF.status = string.format("บอสโลกเกิด (%s) กำลังเดินทาง...", chosenB.name)
S.VUI.setStatus("ปั้มฉายา: " .. TF.status)
S.Travel.goTo(chosenB.pos, 85, "ปั้มฉายา บอสโลก", function()
if not S.Cfg.TitleDemonAuto then return true end
return #S.Combat.getMobList({ "boss", "preta" }) > 0
end, { keepMounted = (S.Cfg.TitleUseHorse ~= false) })
return
end
end
end
local needMonsterNow = (plan.mkRem > 0) or (plan.stage <= 2 and not plan.qDone) or not plan.wantBoss or (not best)
if not best and needMonsterNow and #plan.monsterKinds > 0 then
local mobs = S.Combat.getMobList(plan.monsterKinds)
for _, item in ipairs(mobs) do
local d = (item.r.Position - r.Position).Magnitude
if d <= 25000 and d < bestD then
bestD = d
best = item
end
end
end
local fillerKinds = { "tiger", "croc", "boar", "snake", "deer" }
local fPool = tostring(S.Cfg.TitleMonsterPool or "All")
if fPool ~= "All" and fPool ~= "" then
fillerKinds = { fPool }
end
local autoFillerEligible = (plan.mkRem > 0) and (plan.stage == 1 and not plan.qDone and tostring(S.Cfg.TitleFarmFocus or "Auto") == "Auto")
local inFillerMode = (not best and (tick() < fillerUntil or autoFillerEligible) and plan.mkRem > 0)
if inFillerMode then
local mobs = S.Combat.getMobList(fillerKinds)
for _, item in ipairs(mobs) do
local d = (item.r.Position - r.Position).Magnitude
if d <= 25000 and d < bestD then
bestD = d
best = item
end
end
end
if best and best.m ~= lastTargetModel then
if lastTargetModel and not lastTargetModel.Parent and tick() - lastKillCountAt > 0.3 then
TF.killsDoneSession = TF.killsDoneSession + 1
lastKillCountAt = tick()
task.spawn(function() TF.refresh(true, true) end)
end
lastTargetModel = best.m
evadeUntil = 0
tfBlockedCount = 0
elseif not best then
if lastTargetModel and not lastTargetModel.Parent and tick() - lastKillCountAt > 0.3 then
TF.killsDoneSession = TF.killsDoneSession + 1
lastKillCountAt = tick()
task.spawn(function() TF.refresh(true, true) end)
end
lastTargetModel = nil
tfBlockedCount = 0
end
local isBossMob = best and (best.kind == "boss" or best.kind == "preta") or false
local targetKind = best and best.kind or nil
local tfSaming = isBossMob and S.Combat and S.Combat.isSamingTarget and S.Combat.isSamingTarget(best.m) or false
local tfGaruda = isBossMob and S.Combat and S.Combat.isGarudaTarget and S.Combat.isGarudaTarget(best.m) or false
local weap, kind = S.Combat.pickWeapon(isBossMob, targetKind, bestD)
if best and ((kind == "sword" and bestD <= 26) or (tfSaming and bestD <= 235)) and h.SeatPart then
S.Travel.dismountHorse()
r, h = S.hrp(), S.hum()
if not r or not h then return end
end
local inWaterNow = r.Position.Y < 3.5 and S.Cfg.DragonWater ~= true
local wantHorseNow = (S.Cfg.TitleUseHorse ~= false) and (not inWaterNow) and (not (S.Travel.isInNoHorseZone and S.Travel.isInNoHorseZone(r.Position))) and (not best or (tfSaming and bestD > 255) or (tfGaruda and bestD > 205) or ((not tfSaming and not tfGaruda) and ((kind == "sword" and bestD > 120) or (kind ~= "sword" and bestD > 145))))
local cNow = S.char()
local mPhase = cNow and tostring(cNow:GetAttribute("HorseMountPhase") or "") or ""
if wantHorseNow and not S.Travel.isMounted() and not S.State.travelBusy and mPhase ~= "Mount" and tick() - lastMountAt >= 4.0 then
lastMountAt = tick()
TF.status = "เรียกม้าเตรียมล่า..."
S.VUI.setStatus("ปั้มฉายา: เรียกและขึ้นม้า...")
S.Travel.mountHorse(true)
r, h = S.hrp(), S.hum()
if not r or not h then return end
end
if not best then
local nowT = tick()
local bestStep, bestStepD = nil, math.huge
local allowFarHunter = (plan.mkRem <= 0) or (nowT - lastHunterTripAt >= 240)
local patrolKinds = {}
if plan.stage == 1 and not plan.qDone and autoFillerEligible then
for _, pt in ipairs(TITLE_FOREST_MOB_HUB) do
local key = "tf_hub_" .. tostring(math.floor(pt.X))
local d = Vector3.new(pt.X - r.Position.X, 0, pt.Z - r.Position.Z).Magnitude
if d > 65 and (patrolCooldown[key] or 0) <= nowT and d < bestStepD then
bestStepD = d
bestStep = { kind = "mobs", pt = pt, key = key }
end
end
if allowFarHunter and not bestStep then
for idx, pt in ipairs(TITLE_HUNTER_TIGER_PTS) do
local key = "tf_ht_" .. tostring(idx)
local d = Vector3.new(pt.X - r.Position.X, 0, pt.Z - r.Position.Z).Magnitude
if (patrolCooldown[key] or 0) <= nowT and d < bestStepD then
bestStepD = d
bestStep = { kind = "tiger", pt = pt, key = key, isHunter = true }
end
end
end
else
local srcKinds = inFillerMode and fillerKinds or plan.monsterKinds
for _, k in ipairs(srcKinds) do table.insert(patrolKinds, k) end
if plan.wantBoss and (#patrolKinds == 0 or S.Cfg.TitleFarmFocus == "BossFirst" or plan.mkRem <= 0) then
table.insert(patrolKinds, "boss")
end
for _, k in ipairs(patrolKinds) do
local pts = getPatrolPointsForKind(k, allowFarHunter)
for idx, pt in ipairs(pts) do
local key = "tf_" .. k .. "_" .. tostring(idx)
local d = Vector3.new(pt.X - r.Position.X, 0, pt.Z - r.Position.Z).Magnitude
if d <= 220 and (patrolCooldown[key] or 0) <= nowT then
patrolCooldown[key] = nowT + 100
elseif d > 45 and (patrolCooldown[key] or 0) <= nowT and d < bestStepD then
bestStepD = d
bestStep = { kind = k, pt = pt, key = key }
end
end
end
end
if bestStep then
patrolCooldown[bestStep.key] = nowT + 100
if bestStep.isHunter then lastHunterTripAt = nowT end
TF.currentTargetName = "-"
TF.status = string.format("เดินทางหา %s (%.0f m)", bestStep.kind, (bestStep.pt - r.Position).Magnitude)
S.VUI.setStatus("ปั้มฉายา: " .. TF.status)
local lastTfScanAt = 0
local reached = S.Travel.goTo(bestStep.pt, 38, "ปั้มฉายา (" .. bestStep.kind .. ")", function()
if not S.Cfg.TitleDemonAuto then return true end
local nowS = tick()
if nowS - lastTfScanAt < 0.25 then return false end
lastTfScanAt = nowS
local scanKinds = {}
for _, k in ipairs(plan.monsterKinds) do table.insert(scanKinds, k) end
if inFillerMode or autoFillerEligible then
for _, fk in ipairs(fillerKinds) do table.insert(scanKinds, fk) end
end
if plan.wantBoss then table.insert(scanKinds, "boss"); table.insert(scanKinds, "preta") end
for _, mItem in ipairs(S.Combat.getMobList(scanKinds)) do
local mr = S.hrp()
local myD = mr and (mItem.r.Position - mr.Position).Magnitude or math.huge
local md = (mItem.r.Position - bestStep.pt).Magnitude
if myD <= 950 or md <= 550 or mItem.kind == "boss" or mItem.kind == "preta" or mItem.kind == plan.monsterKinds[1] then
return true
end
end
return false
end, { keepMounted = (S.Cfg.TitleUseHorse ~= false) })
local rAfter = S.hrp()
if rAfter and Vector3.new(bestStep.pt.X - rAfter.Position.X, 0, bestStep.pt.Z - rAfter.Position.Z).Magnitude <= 140 then
patrolCooldown[bestStep.key] = tick() + 100
elseif reached == false and S.Cfg.TitleDemonAuto then
patrolCooldown[bestStep.key] = tick() + 75
end
else
table.clear(patrolCooldown)
if not inFillerMode and plan.mkRem > 0 and tostring(S.Cfg.TitleFarmFocus or "Auto") == "Auto" then
fillerUntil = nowT + 45
TF.status = "สลับฟาร์มมอนใกล้เคียง..."
else
TF.status = "ค้นหาเป้าหมายรอบใหม่..."
task.wait(0.35)
end
end
return
end
if not weap then
TF.status = "ไม่มีอาวุธ/กระสุนหมด"
S.VUI.setStatus("ปั้มฉายา: ไม่มีอาวุธหรือกระสุนหมด")
task.wait(0.6)
return
end
local rootPos = best.r.Position
local aimPart = best.aim or best.r
if isBossMob and math.abs(aimPart.Position.Y - rootPos.Y) > 25 then
local bodyHit = best.m:FindFirstChild("Torso", true) or best.m:FindFirstChild("UpperTorso", true) or best.m:FindFirstChild("Wings", true)
aimPart = (bodyHit and bodyHit:IsA("BasePart") and bodyHit.CanQuery ~= false) and bodyHit or ((best.r.CanQuery ~= false) and best.r or aimPart)
end
local shootPos = aimPart.Position
local flatVec = Vector3.new(rootPos.X - r.Position.X, 0, rootPos.Z - r.Position.Z)
local flatDist = flatVec.Magnitude
local dist3D = (shootPos - r.Position).Magnitude
TF.currentTargetName = best.m.Name
if kind == "sword" and flatDist <= 115 and not h.SeatPart then
local cEq = S.char()
local curT = cEq and cEq:FindFirstChildOfClass("Tool")
if not curT or curT.Name ~= weap then
pcall(S.equipBagItem, weap)
end
end
local heavyThreat = isBossMob or (best.kind == "tiger")
local maxGunRange = (weap == "SawedOffShotgun") and 52 or (tfGaruda and 215 or (tfSaming and 240 or (isBossMob and 230 or 125)))
local idealDist = (kind == "sword") and 5.0 or ((weap == "SawedOffShotgun") and 34 or (tfSaming and 148 or (tfGaruda and 120 or (isBossMob and 102 or (heavyThreat and 70 or 52)))))
if best.kind == "preta" or CollectionService:HasTag(best.m, "PretaBoss") then idealDist = 94 end
local dangerDist = (kind == "sword") and 0 or ((weap == "SawedOffShotgun") and 22 or (tfSaming and 92 or (tfGaruda and 60 or (isBossMob and 52 or (heavyThreat and 40 or 26)))))
local chaseRange = (kind == "sword") and 9.0 or maxGunRange
local curRangeCheck = tfGaruda and dist3D or (isBossMob and flatDist or dist3D)
if curRangeCheck > chaseRange then
if flatDist > 165 then
local snapRoot = rootPos
local awayXZ = flatVec.Magnitude > 0.2 and (-flatVec.Unit) or Vector3.new(0, 0, 1)
local rawGoal = rootPos + awayXZ * idealDist
if tfSaming and S.Combat and S.Combat.clampSamingPos then rawGoal = S.Combat.clampSamingPos(rawGoal) end
local gyGoal = (S.Travel and S.Travel.groundY) and S.Travel.groundY(rawGoal, r.Position.Y, rootPos.Y, true) or rootPos.Y
local goalPos = Vector3.new(rawGoal.X, gyGoal, rawGoal.Z)
TF.status = string.format("เข้าหา %s (%.0f m)", best.m.Name, flatDist)
S.VUI.setStatus("ปั้มฉายา: " .. TF.status)
S.Travel.goTo(goalPos, math.max(10, idealDist * 0.4), "ปั้มฉายา " .. best.m.Name, function()
if not S.Cfg.TitleDemonAuto or not best.m.Parent then return true end
if (best.r.Position - snapRoot).Magnitude > 38 then return true end
local curR = S.hrp()
if not curR then return true end
local dNow = tfGaruda and (best.r.Position - curR.Position).Magnitude or (isBossMob
and Vector3.new(best.r.Position.X - curR.Position.X, 0, best.r.Position.Z - curR.Position.Z).Magnitude
or (best.r.Position - curR.Position).Magnitude)
return dNow <= math.min(130, chaseRange * 0.85)
end, { keepMounted = (S.Cfg.TitleUseHorse ~= false and kind ~= "sword" and not tfSaming), dismountAtGoal = (kind == "sword" or tfSaming) })
else
local hm = h.SeatPart and S.Travel.isMounted()
local chaseDirXZ = flatVec.Magnitude > 0.2 and flatVec.Unit or Vector3.new(0, 0, 1)
TF.status = string.format("ประชิด %s [%s] (%.0f m)", best.m.Name, tostring(weap), flatDist)
S.VUI.setStatus("ปั้มฉายา: " .. TF.status)
if hm and hm.Parent and kind ~= "sword" then
h.WalkSpeed = math.max(h.WalkSpeed, 26)
if S.Travel.setRideDir then S.Travel.setRideDir(chaseDirXZ) end
pcall(function() h:Move(chaseDirXZ, false) end)
task.wait(0.08)
if S.Travel.setRideDir then S.Travel.setRideDir(nil) end
pcall(function() h:Move(Vector3.zero, false) end)
else
if hm and kind == "sword" then S.Travel.dismountHorse() end
if type(S.setCharSprint) == "function" then pcall(S.setCharSprint, true) end
local cWalk = S.char()
if (not cWalk or (cWalk:GetAttribute("CombatSpeed") or -1) < 0) and h.WalkSpeed < 24 then h.WalkSpeed = math.clamp(tonumber(S.Cfg.WalkBoost) or 25, 24, 26) end
local baseMove = tfSaming and S.Combat and S.Combat.clampSamingPos and S.Combat.clampSamingPos(rootPos) or rootPos
if kind == "sword" and flatDist <= 42 then
local bVel = best.r.AssemblyLinearVelocity
local leadMove = (typeof(bVel) == "Vector3") and (baseMove + Vector3.new(bVel.X, 0, bVel.Z) * 0.24) or baseMove
pcall(function() h:MoveTo(leadMove) end)
if flatDist > 5 and r.AssemblyLinearVelocity.Magnitude < 2.2 then pcall(function() h.Jump = true end) end
task.wait(0.04)
elseif S.Travel and S.Travel.walkStep then
S.Travel.walkStep(baseMove, 0.22)
else
h:MoveTo(baseMove)
end
end
end
r, h = S.hrp(), S.hum()
if not r or not h or not best.m.Parent then return end
rootPos = best.r.Position
shootPos = aimPart.Position
flatDist = Vector3.new(rootPos.X - r.Position.X, 0, rootPos.Z - r.Position.Z).Magnitude
dist3D = (shootPos - r.Position).Magnitude
curRangeCheck = tfGaruda and dist3D or (isBossMob and flatDist or dist3D)
elseif S.Combat and S.Combat.stepBossEvasion and isBossMob and S.Cfg.CrocMove ~= false then
if S.Combat.stepBossEvasion(r, h, best.m, rootPos, flatDist, dangerDist, idealDist, maxGunRange, tfSaming, tfGaruda) then
TF.status = string.format("หลบสกิลบอส & ยิง %s (%.0f m)", best.m.Name, flatDist)
end
elseif (tick() < evadeUntil or (flatDist < dangerDist and kind == "gun")) and S.Cfg.CrocMove ~= false and tick() >= nextTfDodgeAt then
nextTfDodgeAt = tick() + 0.45
TF.status = string.format("หลบ & โจมตี %s (%.0f m)", best.m.Name, flatDist)
if S.Combat and S.Combat.moveStepAway then
S.Combat.moveStepAway(r, h, rootPos, 18, true, (tick() < evadeUntil and not h.SeatPart))
end
r, h = S.hrp(), S.hum()
if not r or not h or not best.m.Parent then return end
rootPos = best.r.Position
shootPos = aimPart.Position
flatDist = Vector3.new(rootPos.X - r.Position.X, 0, rootPos.Z - r.Position.Z).Magnitude
dist3D = (shootPos - r.Position).Magnitude
curRangeCheck = tfGaruda and dist3D or (isBossMob and flatDist or dist3D)
elseif kind == "sword" and flatDist > 5.0 and not h.SeatPart then
local bVel = best.r.AssemblyLinearVelocity
local leadMove = (typeof(bVel) == "Vector3") and (rootPos + Vector3.new(bVel.X, 0, bVel.Z) * 0.22) or rootPos
pcall(function() h:MoveTo(leadMove) end)
end
local fireRes = "cooldown"
local tigerSpecReady = (weap == "TigerRankSword" and flatDist <= 21 and tick() >= (S.Croc.tigerSpecialNextAt or 0))
if kind == "sword" and (flatDist <= 9.2 or dist3D <= 10.2 or tigerSpecReady) then
fireRes = S.Combat.fireAt(shootPos, best.m, isBossMob, targetKind)
elseif kind == "gun" and (curRangeCheck <= chaseRange + 15) then
fireRes = S.Combat.fireAt(shootPos, best.m, isBossMob, targetKind)
end
if fireRes == "blocked" then
tfBlockedCount = tfBlockedCount + 1
TF.status = "หามุมยิง " .. best.m.Name
if (not isBossMob) and tfBlockedCount >= 2 and h.SeatPart and flatDist < 140 then
S.Travel.dismountHorse()
tfBlockedCount = 0
elseif tick() >= nextTfDodgeAt and S.Combat and S.Combat.moveStepAway then
nextTfDodgeAt = tick() + 0.35
S.Combat.moveStepAway(r, h, rootPos, 16, true, false)
end
elseif fireRes == "reloading" then
TF.status = "รีโหลดกระสุน (" .. best.m.Name .. ")"
if kind == "gun" and flatDist < idealDist * 0.85 and S.Cfg.CrocMove ~= false and tick() >= nextTfDodgeAt and S.Combat and S.Combat.moveStepAway then
nextTfDodgeAt = tick() + 0.55
S.Combat.moveStepAway(r, h, rootPos, 16, true, false)
end
elseif fireRes == "fired" then
tfBlockedCount = 0
TF.status = string.format("โจมตี %s (%.0f m)", best.m.Name, flatDist)
S.VUI.setStatus("ปั้มฉายา: " .. TF.status)
end
end)
end)()
S.MonkFinder = { status = "พร้อมค้นหาพระธุดงค์" }
do
local MF = S.MonkFinder
local FALLBACK_TOWNS = {
{ name = "เมืองสุวรรณ", pos = Vector3.new(137, 15, -125) },
{ name = "เมืองหลวงโชขึ้นนิ", pos = Vector3.new(398, 60, -2242) },
{ name = "บ้านริมบึง", pos = Vector3.new(4674, 20, -605) },
{ name = "ทุ่งนาเกลือ", pos = Vector3.new(5001, 18, 3008) },
{ name = "หมู่บ้านพรานป่า", pos = Vector3.new(-4561, 169, 3517) },
{ name = "เมืองปากน้ำ", pos = Vector3.new(684, 34, 11626) },
{ name = "วัดดอยเมฆ", pos = Vector3.new(558, 501, -5486) },
{ name = "ไร่อ้อยปลายนา", pos = Vector3.new(-3166, 103, 7396) },
}
task.defer(function()
local folder = ReplicatedStorage:FindFirstChild("WanderingMonk")
local cfgMod = folder and folder:FindFirstChild("Config")
if cfgMod and cfgMod:IsA("ModuleScript") then
local ok, data = pcall(require, cfgMod)
if ok and type(data) == "table" then
S.MonkCfg = data
end
end
end)
local function resolveMonkParts(model)
if not model then return nil, nil, nil end
local part = nil
if model:IsA("Model") then
part = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso") or model:FindFirstChildWhichIsA("BasePart")
elseif model:IsA("BasePart") then
part = model
end
local prompt = model:FindFirstChild("MonkTalk", true) or model:FindFirstChildWhichIsA("ProximityPrompt", true)
if not part and prompt and prompt.Parent and prompt.Parent:IsA("BasePart") then
part = prompt.Parent
end
local pos = part and part.Position or nil
if not pos then
local okPiv, cf = pcall(function() return model:GetPivot() end)
if okPiv and typeof(cf) == "CFrame" then
local p = cf.Position
if p.Magnitude > 1 then pos = p end
end
end
return part, prompt, pos
end
function MF.findLive()
local npcFolder = workspace:FindFirstChild("WanderingMonkNPC")
if npcFolder then
local direct = npcFolder:FindFirstChild("พระธุดงค์")
if direct then
local p, pr, pos = resolveMonkParts(direct)
if pos then return direct, p, pr, pos end
end
for _, child in ipairs(npcFolder:GetChildren()) do
if child:IsA("Model") or child:IsA("BasePart") then
local p, pr, pos = resolveMonkParts(child)
if pos then return child, p, pr, pos end
end
end
end
for _, child in ipairs(workspace:GetChildren()) do
if child.Name == "พระธุดงค์" or child:GetAttribute("WanderingMonk") == true then
local p, pr, pos = resolveMonkParts(child)
if pos then return child, p, pr, pos end
end
end
return nil, nil, nil, nil
end
function MF.getNearestTown(pos)
if not pos then return "ไม่ทราบพื้นที่" end
local bestName, bestDist = "นอกเขตเมือง", math.huge
local cfgTowns = S.MonkCfg and S.MonkCfg.Towns
if type(cfgTowns) == "table" and #cfgTowns > 0 then
for _, t in ipairs(cfgTowns) do
if type(t) == "table" then
local tName = t.name or t.id or "ไม่ทราบเมือง"
if type(t.nodes) == "table" and #t.nodes > 0 then
for _, nd in ipairs(t.nodes) do
local np = typeof(nd) == "Vector3" and nd or (typeof(nd) == "CFrame" and nd.Position or (type(nd) == "table" and (nd.pos or nd.position)))
if typeof(np) == "Vector3" then
local d = (Vector3.new(np.X, 0, np.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude
if d < bestDist then
bestDist = d
bestName = tName
end
end
end
elseif typeof(t.center) == "Vector3" then
local d = (Vector3.new(t.center.X, 0, t.center.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude
if d < bestDist then
bestDist = d
bestName = tName
end
end
end
end
end
if bestDist == math.huge then
for _, t in ipairs(FALLBACK_TOWNS) do
local d = (Vector3.new(t.pos.X, 0, t.pos.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude
if d < bestDist then
bestDist = d
bestName = t.name
end
end
end
return bestName
end
function MF.getSummary()
local m, _, _, pos = MF.findLive()
if not (m and pos) then
return "ยังไม่เกิดในแมพ (รอเกิดใหม่)"
end
local town = MF.getNearestTown(pos)
local r = S.hrp()
if r then
local dist = (pos - r.Position).Magnitude
return string.format("พบพระธุดงค์ @ %s (%.0f m)", town, dist)
end
return string.format("พบพระธุดงค์ @ %s", town)
end
local monkUiState = { open = false, ceremony = false, selectToken = nil, topics = {}, lastEvtAt = 0, learnedAt = 0 }
local monkLineLabels = { naga = "พญานาค", garuda = "พญาครุฑ", tiger = "พยัคฆ์/เสือ" }
local ALL_MONK_CHAT_TOPICS = {
"where_going", "where_from", "next_town", "journey", "past",
"blessing", "help", "stay", "akom", "scripture_lore", "beliefs",
"remember", "advice",
}
local SCRIPTURE_QUEST_TOPICS = { "show_scripture", "can_learn", "how_to", "begin" }
local function closeMonkLocalGui()
local pg = lp and lp:FindFirstChild("PlayerGui")
local mg = pg and pg:FindFirstChild("WanderingMonkGui")
if mg then mg.Enabled = false end
end
local function invokeMonkSafe(req, cmd, payload)
for try = 1, 3 do
local okInv, res = pcall(function() return req:InvokeServer(cmd, payload) end)
if not okInv then return false, { ok = false, code = "net" } end
if type(res) == "table" and res.code == "rate" and try < 3 then
task.wait(0.45)
else
return true, res
end
end
return false, { ok = false, code = "rate" }
end
local function openMonkDialogueSync(pr)
monkUiState.open = false
if pr then
pcall(function() S.firePrompt(pr) end)
local tw = tick()
while S.alive and not monkUiState.open and tick() - tw < 2.0 do task.wait(0.08) end
end
return monkUiState.open
end
function MF.learnSkillOnce(monkModel)
local m, cp, pr, cpos = MF.findLive()
m = m or monkModel
local curPos = (cp and cp.Position) or cpos
local r = S.hrp()
if not (m and curPos and r) then
MF.status = "ยังไม่พบพระธุดงค์ในแมพ"
return false, "no_monk"
end
if (curPos - r.Position).Magnitude > 14 then
return false, "too_far"
end
local req = S.R and S.R.MonkReq
if not req then
MF.status = "ไม่พบ Remote สนทนาพระธุดงค์"
return false, "no_remote"
end
monkUiState.ceremony = false
monkUiState.selectToken = nil
monkUiState.topics = {}
openMonkDialogueSync(pr)
local asked = {}
local talkedCount = 0
local sawCeremony, stopCode = false, nil
local function askTopic(topicId)
if asked[topicId] or not S.alive then return nil end
asked[topicId] = true
local okCall, res = invokeMonkSafe(req, "ask", topicId)
if not okCall or type(res) ~= "table" then return res end
if type(res.topics) == "table" then monkUiState.topics = res.topics end
if type(res.select) == "table" and res.select.token then
monkUiState.selectToken = res.select.token
elseif res.token then
monkUiState.selectToken = res.token
end
if res.ceremony == true or monkUiState.ceremony then sawCeremony = true end
if res.ok then
talkedCount = talkedCount + 1
MF.status = string.format("สนทนาพระธุดงค์: คุยแล้ว %d ข้อ (%s)", talkedCount, tostring(topicId))
S.VUI.setStatus(MF.status)
elseif res.code then
stopCode = tostring(res.code)
if stopCode == "closed" or stopCode == "too_far" then
openMonkDialogueSync(pr)
end
end
if res.close == true then
task.wait(0.25)
openMonkDialogueSync(pr)
else
task.wait(0.42)
end
return res
end
if S.Cfg.MonkAutoTalkAll ~= false then
local queue = {}
if type(monkUiState.topics) == "table" and #monkUiState.topics > 0 then
for _, t in ipairs(monkUiState.topics) do
if type(t) == "table" and t.id and not t.locked and t.gate ~= "scripture" then
table.insert(queue, tostring(t.id))
end
end
end
for _, id in ipairs(ALL_MONK_CHAT_TOPICS) do
table.insert(queue, id)
end
for _, id in ipairs(queue) do
if not S.alive or (S.Cfg.AutoFindMonk == false and S.State.travelCancel) then break end
local res = askTopic(id)
if type(res) == "table" and res.code == "too_far" then break end
end
end
if S.Cfg.MonkAutoLearn ~= false then
for _, topicId in ipairs(SCRIPTURE_QUEST_TOPICS) do
if not S.alive then return false, "stopped" end
local res = askTopic(topicId)
if type(res) == "table" and res.ok == false and res.code then
local cde = tostring(res.code)
if cde == "no_scripture" or cde == "chosen" or cde == "already_learned" or cde == "too_far" then
stopCode = cde
break
end
end
end
end
if stopCode == "no_scripture" or stopCode == "need_scripture" then
MF.status = string.format("สนทนาครบทุกช้อย (%d ข้อ) แล้ว · ยังไม่มีคัมภีร์ศักดิ์สิทธิ์", talkedCount)
S.VUI.setStatus(MF.status)
S.VUI.notify("คุยพระธุดงค์ครบทุกช้อยแล้ว (ขาดคัมภีร์ศักดิ์สิทธิ์)", 3.5)
closeMonkLocalGui()
return talkedCount > 0, stopCode
elseif stopCode == "chosen" or stopCode == "already_learned" then
monkUiState.learnedAt = tick()
MF.status = string.format("สนทนาครบทุกช้อย (%d ข้อ) แล้ว · มีวิชาแล้ว", talkedCount)
S.VUI.setStatus(MF.status)
S.VUI.notify(MF.status, 3)
closeMonkLocalGui()
return true, stopCode
end
if (sawCeremony or monkUiState.ceremony or S.Cfg.MonkAutoLearn) and not monkUiState.selectToken then
task.wait(0.55)
local okC, resC = invokeMonkSafe(req, "ceremonyDone")
if okC and type(resC) == "table" then
if type(resC.select) == "table" and resC.select.token then
monkUiState.selectToken = resC.select.token
elseif resC.token then
monkUiState.selectToken = resC.token
end
end
end
local twTok = tick()
while S.alive and not monkUiState.selectToken and tick() - twTok < 1.5 do
task.wait(0.08)
end
if monkUiState.selectToken and S.Cfg.MonkAutoLearn ~= false then
local lineId = tostring(S.Cfg.MonkLearnLine or "naga")
if lineId ~= "naga" and lineId ~= "garuda" and lineId ~= "tiger" then lineId = "naga" end
local okCh, resCh = invokeMonkSafe(req, "choose", { token = monkUiState.selectToken, line = lineId })
closeMonkLocalGui()
if okCh and (resCh == nil or (type(resCh) == "table" and resCh.ok ~= false)) then
monkUiState.learnedAt = tick()
local lbl = monkLineLabels[lineId] or lineId
MF.status = string.format("คุยครบ %d ช้อย + เรียนวิชา (%s) สำเร็จ!", talkedCount, lbl)
S.VUI.setStatus(MF.status)
S.VUI.notify(MF.status, 4)
return true, lineId
end
local chCode = type(resCh) == "table" and (resCh.code or resCh.reason) and tostring(resCh.code or resCh.reason) or "choose_failed"
MF.status = string.format("คุยครบ %d ช้อย (%s)", talkedCount, chCode)
S.VUI.setStatus(MF.status)
return false, chCode
end
closeMonkLocalGui()
MF.status = string.format("สนทนาพระธุดงค์ครบ %d ช้อยแล้ว", talkedCount)
S.VUI.setStatus(MF.status)
S.VUI.notify(MF.status, 3)
return talkedCount > 0, "done"
end
local busyManual = false
function MF.goToMonkOnce(forceLearn)
if busyManual then
S.VUI.notify("กำลังเดินทางไปหาพระธุดงค์อยู่", 2)
return false
end
local m, _, _, pos = MF.findLive()
if not (m and pos) then
MF.status = "ยังไม่พบพระธุดงค์ในแมพตอนนี้"
S.VUI.notify("ยังไม่พบพระธุดงค์ในแมพตอนนี้", 3)
return false
end
busyManual = true
S.Travel.stop(true)
task.wait(0.05)
S.State.travelCancel = false
local town = MF.getNearestTown(pos)
MF.status = "กำลังเดินทางไปพระธุดงค์ @ " .. town
S.VUI.setStatus("ไปหาพระธุดงค์ (" .. town .. ")")
local ok = S.Travel.goTo(pos, 7, "พระธุดงค์ (" .. town .. ")", function()
return S.State.travelCancel or not MF.findLive()
end, { dismountAtGoal = true })
local cm, cp, cpr, cpos = MF.findLive()
local r = S.hrp()
local curPos = (cp and cp.Position) or cpos
if ok and cm and curPos and r and (curPos - r.Position).Magnitude > 11 and not S.State.travelCancel then
S.Travel.goTo(curPos, 6, "ตามพระธุดงค์ (" .. town .. ")", function()
return S.State.travelCancel or not MF.findLive()
end, { dismountAtGoal = true })
cm, cp, cpr, cpos = MF.findLive()
r = S.hrp()
curPos = (cp and cp.Position) or cpos
end
busyManual = false
if ok and cm and curPos and r and (curPos - r.Position).Magnitude <= 14 then
if (S.Cfg.MonkAutoTalk or S.Cfg.MonkAutoTalkAll or forceLearn) and not cpr then
for _ = 1, 12 do
task.wait(0.15)
cm, cp, cpr, cpos = MF.findLive()
if cpr then break end
end
end
MF.status = "ถึงพระธุดงค์แล้ว @ " .. town
S.VUI.setStatus("ถึงพระธุดงค์แล้ว (" .. town .. ")")
if forceLearn or S.Cfg.MonkAutoLearn or S.Cfg.MonkAutoTalkAll or S.Cfg.MonkAutoTalk then
MF.learnSkillOnce(cm)
else
S.VUI.notify("ถึงพระธุดงค์ @ " .. town .. " แล้ว", 3)
end
return true
end
return false
end
local lastNotifiedModel = nil
local function maybeNotifyMonk(m, pos)
if not (S.Cfg.MonkAlert and m and pos) then return end
if lastNotifiedModel == m then return end
lastNotifiedModel = m
local town = MF.getNearestTown(pos)
S.VUI.notify("พระธุดงค์เกิดแล้ว! พิกัด: " .. town, 5)
end
if S.R.MonkEvt and S.R.MonkEvt:IsA("RemoteEvent") then
S.trackConn(S.R.MonkEvt.OnClientEvent:Connect(function(kind, payload)
monkUiState.lastEvtAt = tick()
if kind == "Open" then
monkUiState.open = true
if type(payload) == "table" then
if type(payload.topics) == "table" then
monkUiState.topics = payload.topics
end
if type(payload.select) == "table" and payload.select.token then
monkUiState.selectToken = payload.select.token
end
end
elseif kind == "Ceremony" then
monkUiState.ceremony = true
if type(payload) == "table" and type(payload.select) == "table" and payload.select.token then
monkUiState.selectToken = payload.select.token
end
elseif kind == "End" then
monkUiState.open = false
if type(payload) == "table" and payload.token then
monkUiState.selectToken = payload.token
end
end
task.delay(0.35, function()
if S.State.unloaded then return end
local m, _, _, pos = MF.findLive()
if m and pos then maybeNotifyMonk(m, pos) end
end)
end))
end
local arrivedModel = nil
S.spawnLoop(function()
local m, p, pr, pos = MF.findLive()
if m and pos then
maybeNotifyMonk(m, pos)
MF.status = MF.getSummary()
else
arrivedModel = nil
lastNotifiedModel = nil
MF.status = "ยังไม่เกิดในแมพ (รอเกิดใหม่)"
end
if not S.Cfg.AutoFindMonk then
task.wait(1.0)
return
end
if not (m and pos) then
S.VUI.setStatus("หาพระธุดงค์: รอพระธุดงค์เกิดในแมพ...")
task.wait(1.2)
return
end
local curPos = (p and p.Position) or pos
local town = MF.getNearestTown(curPos)
local r = S.hrp()
local dist = r and (curPos - r.Position).Magnitude or 9999
if arrivedModel == m and dist <= 22 then
MF.status = "ถึงพระธุดงค์แล้ว @ " .. town
S.VUI.setStatus("ถึงพระธุดงค์แล้ว (" .. town .. ")")
task.wait(0.8)
return
end
if dist > 11 then
arrivedModel = nil
S.VUI.setStatus(string.format("กำลังไปหาพระธุดงค์ @ %s (%.0f m)", town, dist))
S.Travel.goTo(curPos, 7, "พระธุดงค์ (" .. town .. ")", function()
return not S.Cfg.AutoFindMonk or S.State.travelCancel or not MF.findLive()
end, { dismountAtGoal = true })
task.wait(0.2)
return
end
if (S.Cfg.MonkAutoTalk or S.Cfg.MonkAutoLearn) and not pr then
for _ = 1, 6 do
task.wait(0.15)
m, p, pr, pos = MF.findLive()
if pr then break end
end
end
arrivedModel = m
MF.status = "ถึงพระธุดงค์แล้ว @ " .. town
S.VUI.setStatus("ถึงพระธุดงค์แล้ว (" .. town .. ")")
if S.Cfg.MonkAutoLearn then
MF.learnSkillOnce(m)
elseif S.Cfg.MonkAutoTalk and pr then
S.firePrompt(pr)
S.VUI.notify("ถึงพระธุดงค์ @ " .. town .. " แล้ว", 3)
else
S.VUI.notify("ถึงพระธุดงค์ @ " .. town .. " แล้ว", 3)
end
task.wait(0.8)
end)
end
;(function()
local reg = _G.__XYZHUB_AIM_REG or {}
_G.__XYZHUB_AIM_REG = reg
reg.cfg = S.Cfg
reg.alive = true
S.Aim = reg
local MOB_FOLDERS = { "WildBoarHerds", "ForestTigers", "Crocodiles", "ForestDeerHerd", "Snakes", "PretaBoss", "BoneKing", "Jaradee", "TigerSpiritBossWorld", "NagaBossWorld", "GarudaBossWorld", "GraveZombies", "ครุฑ2" }
local MOB_TAGS = { "WildBoar", "ForestTiger", "Crocodile", "ForestDeer", "Snake", "PretaBoss", "GraveGhost", "BoneKing", "JaradeeBoss", "Jaradee", "GarudaWorldBoss", "TigerSpiritBoss", "NagaKingBoss" }
local BOSS_TAG_SET = { PretaBoss = true, BoneKing = true, JaradeeBoss = true, Jaradee = true, GarudaWorldBoss = true, TigerSpiritBoss = true, NagaKingBoss = true }
local wallRC = RaycastParams.new()
wallRC.FilterType = Enum.RaycastFilterType.Exclude
wallRC.IgnoreWater = true
local mobPartCache = setmetatable({}, { __mode = "k" })
local cachedMobList = {}
local cachedHorseList = {}
local lastPoolRefreshAt = 0
local function refreshAimPool(force)
local now = os.clock()
if not force and (now - lastPoolRefreshAt) < 0.25 then return end
lastPoolRefreshAt = now
table.clear(cachedMobList)
table.clear(cachedHorseList)
for _, hModel in ipairs(CollectionService:GetTagged("RideableHorse")) do
table.insert(cachedHorseList, hModel)
end
local seen = {}
local function addMob(m)
if not m or seen[m] or m == lp.Character or not m:IsDescendantOf(workspace) then return end
if Players:GetPlayerFromCharacter(m) then return end
seen[m] = true
table.insert(cachedMobList, m)
end
for _, tag in ipairs(MOB_TAGS) do
for _, m in ipairs(CollectionService:GetTagged(tag)) do
if m:IsA("Model") then addMob(m) end
end
end
for _, fn in ipairs(MOB_FOLDERS) do
local f = workspace:FindFirstChild(fn)
if f then
for _, ch in ipairs(f:GetChildren()) do
if ch:IsA("Model") then
addMob(ch)
elseif ch:IsA("Folder") then
for _, sub in ipairs(ch:GetChildren()) do
if sub:IsA("Model") then addMob(sub) end
end
end
end
end
end
end
local function isClearSight(origin, targetPart, targetModel)
local exc = {}
if lp.Character then table.insert(exc, lp.Character) end
if targetModel then table.insert(exc, targetModel) end
local cam = workspace.CurrentCamera
if cam then table.insert(exc, cam) end
for _, fxName in ipairs({ "RevolverFX", "RangedFX", "ArrowFX" }) do
local fx = workspace:FindFirstChild(fxName)
if fx then table.insert(exc, fx) end
end
for _, hModel in ipairs(cachedHorseList) do
if hModel and hModel.Parent then table.insert(exc, hModel) end
end
local dir = targetPart.Position - origin
if dir.Magnitude <= 0.1 then return true end
for _ = 1, 4 do
wallRC.FilterDescendantsInstances = exc
local res = workspace:Raycast(origin, dir, wallRC)
if not res or not res.Instance then return true end
if res.Instance.Name:lower():find("needle", 1, true)
or not res.Instance.CanCollide
or res.Instance.Transparency >= 0.7 then
table.insert(exc, res.Instance)
else
return false
end
end
return true
end
local function canSee(origin, targetPart, targetModel)
if not (reg.cfg and reg.cfg.AimVis) then return true end
return isClearSight(origin, targetPart, targetModel)
end
local function holdingGun()
local c = S.char()
local tool = c and c:FindFirstChildOfClass("Tool")
if not tool then return nil end
local wt = tostring(tool:GetAttribute("WeaponType") or "")
if S.GUNS[tool.Name]
or (S.RangedCfg and S.RangedCfg.Weapons and S.RangedCfg.Weapons[tool.Name])
or tool:GetAttribute("IsGun") == true
or wt == "Gun" or wt == "Ranged" then
return tool
end
return nil
end
local activeTouchInputs = {}
local touchHoldUntil, mouseFireLatchUntil, mobileFireHeld = 0, 0, false
local gunButtonSet = setmetatable({}, { __mode = "k" })
local hookedGunBtns = setmetatable({}, { __mode = "k" })
local triggerAimSnap = nil
local function trackGunHudScreen(g)
if not g or not g:IsA("ScreenGui") then return end
if g.Name ~= "RevolverHud" and g.Name ~= "RangedHud" then return end
for _, btnName in ipairs({ "FireBtn", "AimBtn" }) do
local btn = g:FindFirstChild(btnName, true)
if btn and btn:IsA("GuiObject") then
gunButtonSet[btn] = btnName
if not hookedGunBtns[btn] then
hookedGunBtns[btn] = true
S.trackConn(btn.InputBegan:Connect(function(inp)
if not inp then return end
local ut = inp.UserInputType
if ut ~= Enum.UserInputType.Touch and ut ~= Enum.UserInputType.MouseButton1 then return end
if btnName == "FireBtn" then
mobileFireHeld = true
touchHoldUntil = tick() + 0.65
mouseFireLatchUntil = tick() + 0.45
else
touchHoldUntil = tick() + 0.55
reg.stickyModel, reg.stickyPart, reg.stickyIsMob, reg.cachedPart, reg.cachedPos = nil, nil, false, nil, nil
end
if ut == Enum.UserInputType.Touch then
activeTouchInputs[inp] = tick()
end
if triggerAimSnap then triggerAimSnap() end
end))
S.trackConn(btn.InputEnded:Connect(function(inp)
if inp then activeTouchInputs[inp] = nil end
if btnName == "FireBtn" then
mobileFireHeld = false
touchHoldUntil = math.max(touchHoldUntil, tick() + 0.35)
end
end))
S.trackConn(btn:GetPropertyChangedSignal("Visible"):Connect(function()
if not btn.Visible then
mobileFireHeld = false
table.clear(activeTouchInputs)
end
end))
end
end
end
end
do
local pg = lp:FindFirstChildOfClass("PlayerGui")
if pg then
for _, g in ipairs(pg:GetChildren()) do trackGunHudScreen(g) end
S.trackConn(pg.ChildAdded:Connect(function(g)
task.defer(trackGunHudScreen, g)
end))
end
end
local function isGameUiControl(pos)
local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
local hui = Exec.gethui()
local okCgU, cgU = pcall(function() return game:GetService("CoreGui") end)
local uiRoots = {}
if typeof(hui) == "Instance" then table.insert(uiRoots, hui) end
if okCgU and typeof(cgU) == "Instance" then table.insert(uiRoots, cgU) end
if typeof(pg) == "Instance" then table.insert(uiRoots, pg) end
for _, root in ipairs(uiRoots) do
local okFind, sm = pcall(function() return root:FindFirstChild("XYZHubUI") end)
if okFind and sm and sm.Enabled then
local okG, objs = pcall(function() return root:GetGuiObjectsAtPosition(pos.X, pos.Y) end)
if okG and type(objs) == "table" then
for _, gui in ipairs(objs) do
if gui:IsDescendantOf(sm) and gui.Visible then return true end
end
end
end
end
if pg then
local gunHit = false
for _, gName in ipairs({ "RevolverHud", "RangedHud" }) do
local g = pg:FindFirstChild(gName)
if g and g.Enabled then
trackGunHudScreen(g)
local okG, objs = pcall(function() return pg:GetGuiObjectsAtPosition(pos.X, pos.Y) end)
if okG and type(objs) == "table" then
for _, gui in ipairs(objs) do
if gui:IsDescendantOf(g) and gui:IsA("GuiObject") and gui.Visible then
if gui.Name == "FireBtn" or gui.Name == "AimBtn"
or (gui.Parent and (gui.Parent.Name == "FireBtn" or gui.Parent.Name == "AimBtn")) then
return false
end
gunHit = true
end
end
end
end
end
if gunHit then return true end
for _, gName in ipairs({ "TouchGui", "MobileRunGui", "MobileShiftLockGui", "HorseCallButton", "Inventory", "MapUI", "SettingsMenu", "MainMenu", "CombatMobileControls", "ControlsHud", "EmoteUI", "LanternHUD" }) do
local g = pg:FindFirstChild(gName)
if g and g.Enabled then
local okG, objs = pcall(function() return pg:GetGuiObjectsAtPosition(pos.X, pos.Y) end)
if okG and type(objs) == "table" then
for _, gui in ipairs(objs) do
if gui:IsDescendantOf(g) and gui:IsA("GuiObject") and gui.Visible then return true end
end
end
end
end
end
return false
end
S.trackConn(UserInputService.TouchStarted:Connect(function(inp)
if inp and inp.Position and not isGameUiControl(inp.Position) then
activeTouchInputs[inp] = tick()
touchHoldUntil = tick() + 0.55
if triggerAimSnap then triggerAimSnap() end
end
end))
S.trackConn(UserInputService.TouchEnded:Connect(function(inp)
if inp then
if activeTouchInputs[inp] then
touchHoldUntil = tick() + 0.35
end
activeTouchInputs[inp] = nil
end
end))
S.trackConn(UserInputService.InputBegan:Connect(function(inp, gp)
if not gp and inp and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.MouseButton2) then
mouseFireLatchUntil = tick() + 0.25
if inp.UserInputType == Enum.UserInputType.MouseButton2 then
reg.stickyModel, reg.stickyPart, reg.stickyIsMob, reg.cachedPart, reg.cachedPos = nil, nil, false, nil, nil
end
if triggerAimSnap then triggerAimSnap() end
end
end))
local function getAimRefPos(cam)
local vp = cam.ViewportSize
local pref = UserInputService.PreferredInput
local mb = UserInputService.MouseBehavior
if mb == Enum.MouseBehavior.LockCenter
or pref == Enum.PreferredInput.Touch
or pref == Enum.PreferredInput.Gamepad
or not UserInputService.MouseEnabled then
return Vector2.new(vp.X * 0.5, vp.Y * 0.5)
end
local c = S.char()
local isAimingPose = c and (c:GetAttribute("GunAiming") == true or c:GetAttribute("RangedAiming") == true)
if isAimingPose
or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
or mb == Enum.MouseBehavior.LockCurrentPosition then
return Vector2.new(vp.X * 0.5, vp.Y * 0.5)
end
return UserInputService:GetMouseLocation()
end
local function isAimTriggered()
local cfg = reg.cfg
if not cfg or cfg.AimOn ~= true then return false end
local tool = holdingGun()
if not tool then return false end
if cfg.AimWhen == "Always" then return true end
if mobileFireHeld then return true end
if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
or tick() < mouseFireLatchUntil then
return true
end
local c = S.char()
if c and (c:GetAttribute("GunAiming") == true or c:GetAttribute("RangedAiming") == true or c:GetAttribute("BowDrawStart") ~= nil) then
return true
end
for k, t0 in pairs(activeTouchInputs) do
if type(t0) == "number" and tick() - t0 > 3.0 then activeTouchInputs[k] = nil end
end
local lastInp = UserInputService:GetLastInputType()
if UserInputService.TouchEnabled and (lastInp == Enum.UserInputType.Touch or not UserInputService.MouseEnabled or next(activeTouchInputs) ~= nil or tick() < touchHoldUntil) then
if next(activeTouchInputs) ~= nil or tick() < touchHoldUntil then
return true
end
end
return false
end
local function resolveAimPart(m, wantPart, isMob)
if isMob then
local hp = tonumber(m:GetAttribute("HP"))
if hp == nil then hp = tonumber(m:GetAttribute("Health")) end
local cached = mobPartCache[m]
local h = cached and cached.hum
if not cached or (cached.root and (not cached.root.Parent or cached.root.CanQuery == false)) or (tick() - (cached.at or 0) > 2.5) then
h = m:FindFirstChildOfClass("Humanoid")
local root = m:FindFirstChild("RootPart")
or m:FindFirstChild("GarudaRoot")
or m:FindFirstChild("NagaRoot")
or m:FindFirstChild("BoarRoot")
or m:FindFirstChild("TigerRoot")
or m:FindFirstChild("CrocRoot")
or m:FindFirstChild("DeerRoot")
or m:FindFirstChild("HumanoidRootPart")
or m:FindFirstChild("Torso")
or m:FindFirstChild("UpperTorso")
or m.PrimaryPart
or m:FindFirstChildWhichIsA("BasePart", true)
local head, body, bestSc = nil, nil, -1e9
for _, d in ipairs(m:GetDescendants()) do
if d:IsA("BasePart") and d.CanQuery ~= false and d.Position.Y > -50 then
local ln = d.Name:lower()
if not head and ln:find("head", 1, true) then
head = d
end
local sc = math.max(d.Size.X, d.Size.Y, d.Size.Z)
if ln:find("sarco", 1, true) or ln:find("body", 1, true) or ln:find("torso", 1, true) then
sc = sc + 100
end
if ln:find("root", 1, true) then sc = sc - 50 end
if sc > bestSc then bestSc = sc; body = d end
end
end
cached = { root = body or root, head = head or body or root, hum = h, at = tick() }
mobPartCache[m] = cached
end
if (hp ~= nil and hp <= 0) or (h and h.Health <= 0) then return nil end
if not cached.root or cached.root.Position.Y < -55 then return nil end
local mn = m.Name:lower()
if mn:find("altar") or mn:find("seal") or mn:find("decor") or mn:find("statue") or mn:find("pedestal") or mn:find("tablet") then return nil end
return (wantPart == "Head") and (cached.head or cached.root) or cached.root
else
local h = m:FindFirstChildOfClass("Humanoid")
local root = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso") or m.PrimaryPart
if not h or h.Health <= 0 or h:GetState() == Enum.HumanoidStateType.Dead or not root then return nil end
if m:FindFirstChildOfClass("ForceField") then return nil end
local chosen = (wantPart == "UpperTorso")
and (m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso") or root)
or (m:FindFirstChild(wantPart) or m:FindFirstChild("UpperTorso") or m:FindFirstChild("Head") or root)
if chosen and chosen:IsA("BasePart") and chosen.CanQuery == false then
chosen = m:FindFirstChild("Head") or m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso") or root
end
return chosen
end
end
local function resolveAllAimParts(m, wantPart, isMob)
local primary = resolveAimPart(m, wantPart, isMob)
if not primary then return {} end
local list = { primary }
if wantPart == "Head" then
local torso = resolveAimPart(m, "UpperTorso", isMob)
if torso and torso ~= primary then table.insert(list, torso) end
end
local hrp = m:FindFirstChild("HumanoidRootPart")
if hrp and hrp:IsA("BasePart") and hrp ~= primary and hrp.CanQuery ~= false then
table.insert(list, hrp)
end
return list
end
function S.getPlayerFaction(pl)
if not pl then return "Citizen", "ประชาชน", Color3.fromRGB(205, 215, 230) end
local align = tostring(pl:GetAttribute("Alignment") or ""):upper()
local wanted = (pl:GetAttribute("IsWanted") == true)
or ((tonumber(pl:GetAttribute("Bounty")) or 0) > 0)
or (pl:GetAttribute("LanternWanted") == true)
if align == "BLUE" then
return "Police", "ตำรวจ", Color3.fromRGB(70, 155, 255)
elseif align == "RED" or wanted then
return "Criminal", "โจร", Color3.fromRGB(245, 80, 75)
end
return "Citizen", "ประชาชน", Color3.fromRGB(200, 210, 225)
end
local function normIgnoreName(s)
return tostring(s or ""):gsub("^@", ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
end
function S.getAimIgnoreList()
if type(S.Cfg.AimIgnoreList) ~= "table" then S.Cfg.AimIgnoreList = {} end
return S.Cfg.AimIgnoreList
end
function S.isAimIgnoredPlayer(pl)
if not pl then return false end
local list = S.Cfg and S.Cfg.AimIgnoreList
if type(list) ~= "table" or #list == 0 then return false end
local nLow = tostring(pl.Name or ""):lower()
local dLow = tostring(pl.DisplayName or ""):lower()
local uid = tostring(pl.UserId or "")
local fullLow = tostring(pl:GetAttribute("FullName") or ""):lower()
for _, entry in ipairs(list) do
local key = normIgnoreName(entry)
if key ~= "" and (key == nLow or (dLow ~= "" and key == dLow) or key == uid or (fullLow ~= "" and key == fullLow)) then
return true
end
end
return false
end
function S.addAimIgnore(rawName)
local q = tostring(rawName or ""):gsub("^@", ""):gsub("^%s+", ""):gsub("%s+$", "")
if q == "" then return false, "กรุณาพิมพ์ชื่อผู้เล่น" end
local qLow = q:lower()
local resolvedName = q
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= lp then
local pn = tostring(pl.Name or ""):lower()
local pd = tostring(pl.DisplayName or ""):lower()
if pn == qLow or pd == qLow or pn:find(qLow, 1, true) or pd:find(qLow, 1, true) then
resolvedName = pl.Name
break
end
end
end
local list = S.getAimIgnoreList()
local rLow = resolvedName:lower()
for _, e in ipairs(list) do
if normIgnoreName(e) == rLow then
return false, resolvedName .. " อยู่ในรายการห้ามล็อคแล้ว"
end
end
table.insert(list, resolvedName)
if S.Aim then S.Aim.stickyModel, S.Aim.stickyPart, S.Aim.stickyIsMob = nil, nil, false end
S.save()
return true, resolvedName
end
function S.removeAimIgnore(rawName)
local qLow = normIgnoreName(rawName)
if qLow == "" then return false end
local list = S.getAimIgnoreList()
local removed = false
for i = #list, 1, -1 do
if normIgnoreName(list[i]) == qLow then
table.remove(list, i)
removed = true
end
end
if removed then S.save() end
return removed
end
function S.clearAimIgnore()
S.Cfg.AimIgnoreList = {}
S.save()
end
function S.passesAimFactionFilter(plTarget)
if not plTarget then return false end
local fMode = tostring((reg.cfg and reg.cfg.AimFactionFilter) or S.Cfg.AimFactionFilter or "All")
if fMode == "All" or fMode == "" then return true end
local fac = S.getPlayerFaction(plTarget)
if fMode == "PoliceOnly" then return fac == "Police" end
if fMode == "CriminalOnly" then return fac == "Criminal" end
if fMode == "PoliceAndCriminal" then return fac == "Police" or fac == "Criminal" end
return true
end
local function validClanVal(v)
if v == nil or v == false then return nil end
local s = tostring(v)
if s == "" or s == "0" or s:lower() == "none" or s:lower() == "false" then return nil end
return s
end
local function isSameClanMember(plTarget)
if not plTarget or (reg.cfg and reg.cfg.AimIgnoreClan == false) then return false end
for _, attr in ipairs({ "GuildId", "GuildName", "GuildTag", "Guild", "ClanId", "ClanName", "Clan", "PartyId", "SquadId" }) do
local mine = validClanVal(lp:GetAttribute(attr) or (lp.Character and lp.Character:GetAttribute(attr)))
local theirs = validClanVal(plTarget:GetAttribute(attr) or (plTarget.Character and plTarget.Character:GetAttribute(attr)))
if mine and theirs and mine == theirs then return true end
end
if lp.Team ~= nil and not lp.Neutral and plTarget.Team == lp.Team then return true end
return false
end
S.isSameClanMember = isSameClanMember
local function getBestTarget()
local cfg = reg.cfg
if not cfg or (not cfg.AimOn and not cfg.BulletTrack) then return nil, nil, nil end
local cam = workspace.CurrentCamera
if not cam then return nil, nil, nil end
local center = getAimRefPos(cam)
local fovRad = tonumber(cfg.AimFov) or 150
local maxDist = tonumber(cfg.AimDist) or 350
local wantPart = (cfg.AimPart == "HumanoidRootPart" or cfg.AimPart == "UpperTorso") and cfg.AimPart or "Head"
local who = cfg.AimWho or "All"
local wantPlayers = (who == "Players" or who == "All")
local wantAnimals = (who == "Animals" or who == "All" or who == "Boss")
if wantAnimals then refreshAimPool(false) end
local camPos = cam.CFrame.Position
local curR = S.hrp()
local distOrigin = (curR and curR.Position) or camPos
local candidates = {}
local function isBossMobModel(m)
for tag in pairs(BOSS_TAG_SET) do
if CollectionService:HasTag(m, tag) then return true end
end
local fn = m:GetFullName()
return fn:find("TigerSpiritBossWorld", 1, true) ~= nil or fn:find("NagaBossWorld", 1, true) ~= nil or fn:find("GarudaBossWorld", 1, true) ~= nil or fn:find("ครุฑ", 1, true) ~= nil or fn:find("PretaBoss", 1, true) ~= nil or fn:find("BoneKing", 1, true) ~= nil or fn:find("Jaradee", 1, true) ~= nil
end
local fFilter = tostring(cfg.AimFactionFilter or "All")
local trigNow = isAimTriggered()
local stickyActive = (cfg.AimStickyLock ~= false) and (cfg.AimOn == true) and (cfg.AimWhen == "Always" or trigNow)
if stickyActive and reg.stickyModel and reg.stickyModel.Parent then
local sm = reg.stickyModel
local sIsMob = (reg.stickyIsMob == true)
local okType = (not sIsMob and wantPlayers) or (sIsMob and wantAnimals)
if okType and (not sIsMob or who ~= "Boss" or isBossMobModel(sm)) then
local okAlive = true
if not sIsMob then
local plT = Players:GetPlayerFromCharacter(sm)
if sm:GetAttribute("SafeProtected") == true or sm:GetAttribute("PvPProtected") == true
or sm:GetAttribute("InSafeZone") == true or sm:GetAttribute("TownSafe") == true
or sm:GetAttribute("CC_Editing") == true
or (tonumber(sm:GetAttribute("SpawnProtectedUntil")) or 0) > workspace:GetServerTimeNow() then
okAlive = false
elseif plT and (plT:GetAttribute("SafeProtected") == true or plT:GetAttribute("PvPProtected") == true
or plT:GetAttribute("InSafeZone") == true or plT:GetAttribute("CC_Editing") == true
or S.isAimIgnoredPlayer(plT)
or isSameClanMember(plT)
or (not S.passesAimFactionFilter(plT))
or (fFilter == "All" and tostring(lp:GetAttribute("Alignment") or "") == "BLUE" and tostring(plT:GetAttribute("Alignment") or "") == "BLUE")) then
okAlive = false
end
end
if okAlive then
local sPart = resolveAimPart(sm, wantPart, sIsMob)
if sPart and sPart.Parent and (sPart.Position - distOrigin).Magnitude <= maxDist then
local spS, onScrS = cam:WorldToViewportPoint(sPart.Position)
if onScrS and spS.Z > 0 then
return sPart, sPart.Position, sm
end
end
end
end
reg.stickyModel, reg.stickyPart, reg.stickyIsMob = nil, nil, false
end
local function checkModel(m, isMob)
if not m or m == lp.Character or not m.Parent or m.Name == "Altar" then return end
if not isMob then
if m:GetAttribute("SafeProtected") == true or m:GetAttribute("PvPProtected") == true or m:GetAttribute("InSafeZone") == true or m:GetAttribute("TownSafe") == true or m:GetAttribute("CC_Editing") == true then return end
local spUntil = tonumber(m:GetAttribute("SpawnProtectedUntil"))
if spUntil and spUntil > workspace:GetServerTimeNow() then return end
local plTarget = Players:GetPlayerFromCharacter(m)
if plTarget then
if plTarget:GetAttribute("SafeProtected") == true or plTarget:GetAttribute("PvPProtected") == true or plTarget:GetAttribute("InSafeZone") == true or plTarget:GetAttribute("CC_Editing") == true then return end
if S.isAimIgnoredPlayer(plTarget) then return end
if isSameClanMember(plTarget) then return end
if not S.passesAimFactionFilter(plTarget) then return end
if fFilter == "All" and tostring(lp:GetAttribute("Alignment") or "") == "BLUE" and tostring(plTarget:GetAttribute("Alignment") or "") == "BLUE" then return end
end
elseif who == "Boss" then
if not isBossMobModel(m) then return end
local bSel = tostring(cfg.BossSelect or "All")
if bSel ~= "All" and bSel ~= "" then
local nm = m.Name:lower()
local okSel = CollectionService:HasTag(m, bSel)
or (bSel == "TigerSpiritBoss" and (nm:find("สมิง") or nm:find("saming") or nm:find("tiger")))
or (bSel == "GarudaWorldBoss" and (nm:find("ครุฑ") or nm:find("garuda")))
or (bSel == "NagaKingBoss" and (nm:find("naga") or nm:find("พญานาค")))
or (bSel == "BoneKing" and (nm:find("bone") or nm:find("กระดูก")))
or (bSel == "JaradeeBoss" and (nm:find("jaradee") or nm:find("จระดี") or nm:find("จระเข้โบราณ")))
or (bSel == "PretaBoss" and (nm:find("preta") or nm:find("เปรต")))
if not okSel then return end
end
end
local part = resolveAimPart(m, wantPart, isMob)
if not part or not part.Parent then return end
local pPos = part.Position
local dist3 = (pPos - distOrigin).Magnitude
if dist3 > maxDist then return end
local actTool = holdingGun()
local actName = actTool and actTool.Name or ""
local weapRange = (actName == "SawedOffShotgun") and 66 or 320
local inRange = (dist3 <= weapRange)
local sp, onScr = cam:WorldToViewportPoint(pPos)
local sd = (Vector2.new(sp.X, sp.Y) - center).Magnitude
local maxFov = (reg.cachedPart == part and tick() - (reg.cachedAt or 0) <= 0.25) and (fovRad * 1.15) or fovRad
if onScr and sp.Z > 0 and sd <= maxFov then
table.insert(candidates, { part = part, pos = pPos, model = m, sd = sd, dist = dist3, isMob = isMob, inRange = inRange })
end
end
if wantPlayers then
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= lp and pl.Character then checkModel(pl.Character, false) end
end
end
if wantAnimals then
for _, m in ipairs(cachedMobList) do
checkModel(m, true)
end
end
if #candidates == 0 then return nil, nil, nil end
if #candidates > 1 then
table.sort(candidates, function(a, b)
if a.inRange ~= b.inRange then return a.inRange end
if a.isMob ~= b.isMob then return not a.isMob end
return (a.sd + a.dist * 0.05) < (b.sd + b.dist * 0.05)
end)
end
local c = S.char()
local headP = c and c:FindFirstChild("Head")
local eyeOrigin = (headP and headP:IsA("BasePart") and headP.Position) or (curR and (curR.Position + Vector3.new(0, 1.5, 0))) or camPos
for i = 1, math.min(#candidates, 10) do
local cnd = candidates[i]
for _, testPart in ipairs(resolveAllAimParts(cnd.model, wantPart, cnd.isMob)) do
if isClearSight(eyeOrigin, testPart, cnd.model) or isClearSight(camPos, testPart, cnd.model) then
return testPart, testPart.Position, cnd.model
end
end
end
if not cfg.AimVis then
return candidates[1].part, candidates[1].pos, candidates[1].model
end
return nil, nil, nil
end
reg.getBest = getBestTarget
local fovDraw = Exec.newDrawing("Circle")
if fovDraw then
pcall(function()
fovDraw.Thickness = 1.5
fovDraw.Color = Color3.fromRGB(56, 189, 248)
fovDraw.Filled = false
fovDraw.Transparency = 0.85
fovDraw.Visible = false
end)
end
local fovGui = Instance.new("ScreenGui")
fovGui.Name = "XYZFovOverlay"
fovGui.ResetOnSpawn = false
fovGui.IgnoreGuiInset = true
fovGui.DisplayOrder = 95
Exec.attachGui(fovGui)
local fovFrame = Instance.new("Frame", fovGui)
fovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
fovFrame.Position = UDim2.fromScale(0.5, 0.5)
fovFrame.BackgroundTransparency = 1
fovFrame.Active = false
fovFrame.Selectable = false
fovFrame.Visible = false
Instance.new("UICorner", fovFrame).CornerRadius = UDim.new(1, 0)
local fovStroke = Instance.new("UIStroke", fovFrame)
fovStroke.Color = Color3.fromRGB(56, 189, 248)
fovStroke.Thickness = 1.5
fovStroke.Transparency = 0.25
local trackDot = Instance.new("Frame", fovGui)
trackDot.AnchorPoint = Vector2.new(0.5, 0.5)
trackDot.Size = UDim2.fromOffset(10, 10)
trackDot.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
trackDot.BorderSizePixel = 0
trackDot.Active = false
trackDot.Selectable = false
trackDot.Visible = false
Instance.new("UICorner", trackDot).CornerRadius = UDim.new(1, 0)
local tdStroke = Instance.new("UIStroke", trackDot)
tdStroke.Color = Color3.fromRGB(239, 68, 68)
tdStroke.Thickness = 1.5
table.insert(S.cleanup, function()
reg.alive = false
if fovDraw then pcall(function() fovDraw:Remove() end) end
if fovGui then pcall(function() fovGui:Destroy() end) end
end)
local cachedFireRems, cachedDrownRems = {}, {}
local function rebuildNamecallCaches()
table.clear(cachedFireRems)
table.clear(cachedDrownRems)
for _, rootName in ipairs({ "RevolverGun", "RangedWeapons" }) do
local f = ReplicatedStorage:FindFirstChild(rootName)
if f then
for _, d in ipairs(f:GetDescendants()) do
if d:IsA("RemoteEvent") and (d.Name == "Fire" or d.Name == "FireAuto" or d.Name == "ArrowHit") then
cachedFireRems[d] = rootName
end
end
end
end
local dr = S.R and S.R.DrownDmg
if dr then
cachedDrownRems[dr] = true
else
task.defer(function()
local found = ReplicatedStorage:FindFirstChild("DrownDamage", true)
if found and found:IsA("RemoteEvent") then
cachedDrownRems[found] = true
end
end)
end
end
rebuildNamecallCaches()
local velHist = setmetatable({}, { __mode = "k" })
local function isActorAirborne(hum)
if not hum then return false end
local st = hum:GetState()
return hum.FloorMaterial == Enum.Material.Air
or st == Enum.HumanoidStateType.Freefall
or st == Enum.HumanoidStateType.Jumping
end
local function getTargetVelocity(part)
if not part or not part.Parent then return Vector3.zero, Vector3.zero end
local model = part:FindFirstAncestorOfClass("Model")
local hum = model and model:FindFirstChildOfClass("Humanoid")
local airborne = isActorAirborne(hum)
local rawV = Vector3.zero
if hum and hum.SeatPart and hum.SeatPart:IsA("BasePart") then
rawV = hum.SeatPart.AssemblyLinearVelocity
else
local hrp = model and model:FindFirstChild("HumanoidRootPart")
if hrp and hrp:IsA("BasePart") and hrp.AssemblyLinearVelocity.Magnitude > 0.35 then
rawV = hrp.AssemblyLinearVelocity
else
rawV = part.AssemblyLinearVelocity
end
end
if not airborne and typeof(rawV) == "Vector3" then
rawV = Vector3.new(rawV.X, 0, rawV.Z)
end
local nowT = os.clock()
local curPos = part.Position
local prev = velHist[part]
local smoothV = rawV
local accel = Vector3.zero
if prev then
local dt = nowT - prev.t
if dt >= 0.005 and dt <= 0.25 then
local fd = (curPos - prev.pos) / dt
if not airborne then fd = Vector3.new(fd.X, 0, fd.Z) end
if fd.Magnitude <= 165 then
local chosen = (typeof(rawV) == "Vector3" and rawV.Magnitude >= 0.75) and rawV or fd
if prev.v then
smoothV = prev.v:Lerp(chosen, 0.55)
local aInst = (smoothV - prev.v) / dt
if aInst.Magnitude <= 180 then
accel = prev.a and prev.a:Lerp(aInst, 0.35) or (aInst * 0.35)
end
else
smoothV = chosen
end
end
end
end
velHist[part] = { pos = curPos, t = nowT, v = smoothV, a = accel }
if typeof(smoothV) ~= "Vector3" or smoothV.Magnitude < 0.7 then
return Vector3.zero, Vector3.zero
end
return Vector3.new(smoothV.X, airborne and math.clamp(smoothV.Y, -60, 60) or 0, smoothV.Z), accel
end
local function solveInterceptTime(relPos, relVel, projSpeed)
if not projSpeed or projSpeed <= 1 then return 0 end
local a = relVel:Dot(relVel) - projSpeed * projSpeed
local b = 2 * relPos:Dot(relVel)
local c = relPos:Dot(relPos)
if math.abs(a) < 1e-4 then
if math.abs(b) < 1e-4 then return relPos.Magnitude / projSpeed end
local tLin = -c / b
return (tLin > 0) and tLin or (relPos.Magnitude / projSpeed)
end
local disc = b * b - 4 * a * c
if disc < 0 then
return relPos.Magnitude / projSpeed
end
local sq = math.sqrt(disc)
local t1 = (-b - sq) / (2 * a)
local t2 = (-b + sq) / (2 * a)
if t1 > 0 and t2 > 0 then return math.min(t1, t2)
elseif t1 > 0 then return t1
elseif t2 > 0 then return t2 end
return relPos.Magnitude / projSpeed
end
local function computeLeadPos(part, tool, origin, isCamLock)
local cfg = reg.cfg or S.Cfg
if not part or not part.Parent then return origin end
if cfg and cfg.AimPrediction == false then
return part.Position
end
local vel, accel = getTargetVelocity(part)
local pos = part.Position
local cMe = S.char()
local myHead = cMe and cMe:FindFirstChild("Head")
local myHrp = cMe and cMe:FindFirstChild("HumanoidRootPart")
local muzzleOrigin = (myHead and myHead:IsA("BasePart") and myHead.Position)
or (myHrp and myHrp:IsA("BasePart") and (myHrp.Position + Vector3.new(0, 1.5, 0)))
or origin
local relPos = pos - muzzleOrigin
local dist = relPos.Magnitude
local scale = math.clamp((tonumber(cfg and cfg.AimPredScale) or 100) / 100, 0.3, 2.0)
local okP, pingMs = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
local pingSec = (okP and type(pingMs) == "number") and math.clamp(pingMs / 1000, 0.01, 0.25) or 0.05
local netLead = isCamLock and math.clamp(pingSec * 0.55 + 0.025, 0.02, 0.22) or math.clamp(pingSec * 0.72 + 0.035, 0.025, 0.28)
local tName = tool and tool.Name or ""
local pred = pos
if tName == "Bow" then
local drawStart = cMe and tonumber(cMe:GetAttribute("BowDrawStart"))
local drawRatio = drawStart and math.clamp((workspace:GetServerTimeNow() - drawStart) / 0.8, 0.2, 1) or 0.9
local bowSpeed = 190 * (0.3 + 0.7 * drawRatio)
local tFlight = math.clamp(solveInterceptTime(relPos, vel, bowSpeed), 0, 1.65)
local totalT = math.clamp((tFlight + netLead) * scale, 0, 1.75)
pred = pos + vel * totalT + accel * (0.18 * tFlight * tFlight * scale)
pred = pred + Vector3.new(0, 0.5 * 40 * (tFlight * tFlight) * math.clamp(scale, 0.65, 1.45), 0)
elseif tName == "Thompson" then
if vel.Magnitude > 0.65 then
local tFlight = math.clamp(solveInterceptTime(relPos, vel, 250), 0, 1.15)
local totalT = math.clamp((tFlight + netLead) * scale, 0, 1.28)
pred = pos + vel * totalT + accel * (0.16 * tFlight * tFlight * scale)
end
elseif vel.Magnitude > 0.65 then
local hitscanLead = math.clamp((netLead + math.min(0.035, dist / 5000)) * scale, 0, 0.32)
pred = pos + vel * hitscanLead
end
local deltaPred = pred - pos
if deltaPred.Magnitude > 0.35 then
wallRC.FilterDescendantsInstances = { lp.Character, part:FindFirstAncestorOfClass("Model") }
local hitW = workspace:Raycast(pos, deltaPred, wallRC)
if hitW and hitW.Instance and hitW.Instance.CanCollide and hitW.Instance.Transparency < 0.7 then
local safeD = math.max(0, hitW.Distance - 0.35)
return pos + deltaPred.Unit * safeD
end
end
return pred
end
reg.computeLead = computeLeadPos
reg.cachedPart = nil
reg.cachedPos = nil
reg.cachedAt = 0
S._stealthGuiNames = S._stealthGuiNames or {
XYZHubUI = true,
XYZFovOverlay = true,
XYZSuwanaESP = true,
XYZEspGui = true,
}
local revGunFolder = ReplicatedStorage:FindFirstChild("RevolverGun")
local sendingAuxAim = false
reg.onNamecall = function(oldNC, self, method, ...)
if (method == "Kick" or method == "kick") and self == lp then
local _g = (typeof(getgenv) == "function" and getgenv()) or _G
if reg.alive then
return nil
end
end
if method ~= "FireServer" or not reg.alive or sendingAuxAim then
return oldNC(self, ...)
end
local cfg = reg.cfg
if not cfg then return oldNC(self, ...) end
if self.Name == "ClientDiag" then
local payload = ...
if type(payload) == "table" then
if type(payload.gui) == "table" and S._stealthGuiNames then
local cleanGui = {}
for _, gName in ipairs(payload.gui) do
if not S._stealthGuiNames[tostring(gName)] then
table.insert(cleanGui, gName)
end
end
payload.gui = cleanGui
end
if type(payload.char) == "table" and type(payload.char.attrs) == "table" then
payload.char.attrs.WalkSpeedMult = nil
payload.char.attrs.InfiniteStamina = nil
end
if type(payload.seat) == "table" then
if type(payload.seat.kids) == "table" then
local cleanKids = {}
for _, kName in ipairs(payload.seat.kids) do
if kName ~= "XYZSkinFx" then
table.insert(cleanKids, kName)
end
end
payload.seat.kids = cleanKids
end
end
end
return oldNC(self, ...)
end
if typeof(self) == "Instance" and self.Name == "SwingRequest" then
local swingNode, swingSeq = ...
if type(swingSeq) == "number" then
if _G.__XYZ_MINE_SEQ_JOB ~= game.JobId then
_G.__XYZ_MINE_SEQ_JOB = game.JobId
_G.__XYZ_MINE_SEQ = 0
end
local lastSeq = tonumber(_G.__XYZ_MINE_SEQ) or 0
if swingSeq <= lastSeq then
swingSeq = lastSeq + 1
_G.__XYZ_MINE_SEQ = swingSeq
if Exec.setnamecallmethod then pcall(Exec.setnamecallmethod, method) end
return oldNC(self, swingNode, swingSeq)
end
_G.__XYZ_MINE_SEQ = swingSeq
end
end
if cfg.Train == true and S.R and S.R.CombatInput and self == S.R.CombatInput then
local a1, seq, okInp, route = ...
if a1 == "M1" and okInp == false then
return oldNC(self, a1, seq, true, route)
end
end
if cachedDrownRems[self] and (cfg.FishBoat or cfg.WalkOnWater == true or cfg.DragonWater == true or S.State.escapingWater == true) then
return nil
end
if S.R and (self == S.R.GunAim or self == S.R.RangeAim) then
if S.Croc and not S.Croc.sendingScriptShot and S.Croc.activeBossAimDir and os.clock() < (S.Croc.activeBossAimUntil or 0) then
if S.anyHuntOn and S.anyHuntOn() then
if Exec.setnamecallmethod then pcall(Exec.setnamecallmethod, method) end
return oldNC(self, S.Croc.activeBossAimDir)
end
end
return oldNC(self, ...)
end
if not cachedFireRems[self] then
return oldNC(self, ...)
end
if S.Croc and S.Croc.sendingScriptShot then
return oldNC(self, ...)
end
local trackActive = (cfg.BulletTrack == true)
if not trackActive then
return oldNC(self, ...)
end
local isOurCall = false
if Exec.checkcaller then
local okC, cc = pcall(Exec.checkcaller)
if okC and cc == true then isOurCall = true end
end
if not isOurCall then
local setnc = Exec.setnamecallmethod
local args = table.pack(...)
local okRewrite, retA, retPt = pcall(function()
local part = (reg.cachedPart and reg.cachedPart.Parent and tick() - (reg.cachedAt or 0) <= 0.04) and reg.cachedPart or nil
local pos = (part and part.Parent) and part.Position or nil
if not part then
local okB, bPart, bPos = pcall(reg.getBest)
part = (okB and bPart and bPart.Parent) and bPart or nil
pos = (part and part.Position) or (okB and bPos) or nil
if part then
reg.cachedPart = part
reg.cachedPos = pos
reg.cachedAt = tick()
elseif reg.cachedPart and reg.cachedPart.Parent and tick() - (reg.cachedAt or 0) <= 0.22 then
part, pos = reg.cachedPart, reg.cachedPart.Position
end
end
if not (part and pos) then return false end
local c = lp and lp.Character
local t = c and c:FindFirstChildOfClass("Tool")
local headP = c and c:FindFirstChild("Head")
local curR = S.hrp()
local cam = workspace.CurrentCamera
local camPos = cam and cam.CFrame.Position or nil
local charOrigin = (headP and headP:IsA("BasePart") and headP.Position) or (curR and (curR.Position + Vector3.new(0, 1.5, 0))) or camPos or pos
local targetPos = computeLeadPos(part, t, charOrigin, false)
local wantDir = (targetPos - charOrigin).Magnitude > 0.05 and (targetPos - charOrigin).Unit or nil
local targetModel = part:FindFirstAncestorOfClass("Model")
if self.Name == "Fire" or self.Name == "FireAuto" then
local isRev = (cachedFireRems[self] == "RevolverGun")
local aimRem = isRev and (S.R and S.R.GunAim) or (S.R and S.R.RangeAim)
if aimRem and wantDir then
local camLook = cam and cam.CFrame.LookVector
local dotVal = camLook and (camLook.X * wantDir.X + camLook.Y * wantDir.Y + camLook.Z * wantDir.Z) or 0
local nowA = os.clock()
if dotVal < 0.996 and (nowA - (S.Croc and S.Croc.lastAuxAimAt or 0)) >= 0.11 then
if S.Croc then S.Croc.lastAuxAimAt = nowA end
task.defer(function()
sendingAuxAim = true
pcall(function() aimRem:FireServer(wantDir) end)
sendingAuxAim = false
end)
end
end
end
if self.Name == "ArrowHit" then
for i = 1, args.n do
if typeof(args[i]) == "Instance" and args[i]:IsA("BasePart") then
args[i] = part
elseif typeof(args[i]) == "Vector3" then
args[i] = targetPos
end
end
return "args"
elseif typeof(args[1]) == "Vector3" then
if args[1].Magnitude <= 1.05 and (targetPos - charOrigin).Magnitude > 0.05 then
args[1] = (targetPos - charOrigin).Unit
else
args[1] = targetPos
end
if args.n >= 5 then
local tName = t and t.Name or ""
local weapLim = (tName == "SawedOffShotgun") and 58 or ((tName == "Bow") and 318 or 298)
local proofOrigin = typeof(args[3]) == "Vector3" and args[3] or camPos or charOrigin
if (proofOrigin - charOrigin).Magnitude > 22 or (targetPos - proofOrigin).Magnitude > weapLim then
proofOrigin = charOrigin
end
local function isSegBlocked(segO)
local exc = {}
if c then table.insert(exc, c) end
if targetModel then table.insert(exc, targetModel) end
if cam then table.insert(exc, cam) end
for _, hModel in ipairs(cachedHorseList) do
if hModel and hModel.Parent then table.insert(exc, hModel) end
end
wallRC.FilterDescendantsInstances = exc
local rh = workspace:Raycast(segO, targetPos - segO, wallRC)
return rh ~= nil and rh.Instance ~= nil and rh.Instance.CanCollide and rh.Instance.Transparency < 0.7
end
if isSegBlocked(proofOrigin) then
if not isSegBlocked(charOrigin) then
proofOrigin = charOrigin
elseif wantDir then
local fwdOrigin = charOrigin + wantDir * 1.4
if not isSegBlocked(fwdOrigin) then
proofOrigin = fwdOrigin
else
proofOrigin = charOrigin
end
end
end
local pDiff = targetPos - proofOrigin
if pDiff.Magnitude > weapLim then
targetPos = proofOrigin + pDiff.Unit * weapLim
args[1] = targetPos
pDiff = targetPos - proofOrigin
end
if pDiff.Magnitude > 0.05 then
args[3] = proofOrigin
args[4] = pDiff.Unit
args[5] = targetPos
if part and part:IsA("BasePart") then
args[6] = part
args.n = math.max(args.n, 6)
end
end
end
return "args"
elseif typeof(args[1]) == "CFrame" then
args[1] = CFrame.lookAt(args[1].Position, targetPos)
return "args"
elseif args.n == 0 then
return "pt", targetPos
end
return false
end)
if setnc then pcall(setnc, method) end
if okRewrite and retA == "args" then
return oldNC(self, table.unpack(args, 1, args.n))
elseif okRewrite and retA == "pt" and retPt ~= nil then
return oldNC(self, retPt)
end
end
return oldNC(self, ...)
end
function reg.ensureHook()
if reg.hooked then return end
if Exec.hookmetamethod and Exec.getnamecallmethod then
local okH = pcall(function()
local getncm = Exec.getnamecallmethod
local oldNC
local ncHandler = function(self, ...)
local method = getncm()
if method ~= "FireServer" and method ~= "Kick" and method ~= "kick" then
return oldNC(self, ...)
end
if type(reg.onNamecall) == "function" then
return reg.onNamecall(oldNC, self, method, ...)
end
return oldNC(self, ...)
end
if Exec.newcclosure then
local okW, wrapped = pcall(Exec.newcclosure, ncHandler)
if okW and type(wrapped) == "function" then ncHandler = wrapped end
end
oldNC = Exec.hookmetamethod(game, "__namecall", ncHandler)
end)
reg.hooked = okH
end
end
reg.ensureHook()
local lastAimScanAt, prevShowFov = 0, false
local function computeLockPos(part, tool, camPos)
return computeLeadPos(part, tool, camPos, true)
end
local bindCamName = "XYZAimCamLock_" .. tostring(math.random(1000, 9999))
local activeCamLockPos = nil
local savedAutoRotate = nil
local function restoreAutoRotate()
if savedAutoRotate == nil then return end
local c = lp and lp.Character
local h = c and c:FindFirstChildOfClass("Humanoid")
if h and h.Parent then
pcall(function() h.AutoRotate = savedAutoRotate end)
end
savedAutoRotate = nil
end
local function applyCamLockStep(doLerp, forceSnap)
local cam = workspace.CurrentCamera
local cfg = S.Cfg
if not S.alive or not cam or not cfg or cfg.AimOn ~= true or not activeCamLockPos or not isAimTriggered() then
restoreAutoRotate()
return
end
if (activeCamLockPos - cam.CFrame.Position).Magnitude <= 0.05 then return end
local goalCF = CFrame.lookAt(cam.CFrame.Position, activeCamLockPos)
local sm = tonumber(cfg.AimSmooth) or 0
if sm <= 0 or not doLerp or forceSnap then
cam.CFrame = goalCF
else
local alpha = math.clamp(1 - (sm / 100), 0.08, 1)
cam.CFrame = cam.CFrame:Lerp(goalCF, alpha)
end
local c = S.char()
local hum = c and c:FindFirstChildOfClass("Humanoid")
local hrp = c and c:FindFirstChild("HumanoidRootPart")
local wantFireTurn = mobileFireHeld
or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
or tick() < mouseFireLatchUntil
or (c and (c:GetAttribute("BowDrawStart") ~= nil or c:GetAttribute("GunAiming") == true or c:GetAttribute("RangedAiming") == true))
if wantFireTurn and hum and hum.Health > 0 and hrp and hrp:IsA("BasePart")
and not hum.SeatPart and not hum.Sit and not c:GetAttribute("Stunned")
and not (S.State and S.State.travelBusy) then
local cs = c:GetAttribute("CombatState")
if cs ~= "Ragdolled" and cs ~= "GettingUp" and cs ~= "BeingFinished"
and cs ~= "Finishing" and cs ~= "Clashing" and cs ~= "Dead" then
local flat = Vector3.new(activeCamLockPos.X - hrp.Position.X, 0, activeCamLockPos.Z - hrp.Position.Z)
if flat.Magnitude > 0.5 then
local flatDir = flat.Unit
if savedAutoRotate == nil then
savedAutoRotate = hum.AutoRotate
end
if hum.AutoRotate ~= false then
hum.AutoRotate = false
end
local curLv = hrp.CFrame.LookVector
local curFlat = Vector3.new(curLv.X, 0, curLv.Z)
local alignedDot = (curFlat.Magnitude > 0.01) and curFlat.Unit:Dot(flatDir) or 0
local targetBodyCF = CFrame.lookAt(hrp.Position, hrp.Position + flatDir)
if sm <= 0 or not doLerp or forceSnap or alignedDot < 0.955 then
hrp.CFrame = targetBodyCF
else
hrp.CFrame = hrp.CFrame:Lerp(targetBodyCF, math.clamp(1 - (sm / 100), 0.3, 1))
end
end
end
else
restoreAutoRotate()
end
end
local function stepAimbotCamera(forceSnap)
if not S.alive then
restoreAutoRotate()
return
end
local cfg = S.Cfg
local trackOn = (cfg.BulletTrack == true or cfg.AimOn == true)
if (trackOn or cfg.FishBoat) and not reg.hooked then
reg.ensureHook()
end
local holding = trackOn and holdingGun()
local show = (trackOn and cfg.AimCircle == true)
local cam = workspace.CurrentCamera
local lockedPart = nil
activeCamLockPos = nil
local trigNow = holding and isAimTriggered() or false
if not holding or (cfg.AimWhen ~= "Always" and not trigNow and reg.wasTriggered) or cfg.AimStickyLock == false or cfg.AimOn ~= true then
reg.stickyModel, reg.stickyPart, reg.stickyIsMob = nil, nil, false
end
reg.wasTriggered = trigNow
if holding and cam then
local now = os.clock()
if forceSnap or now - lastAimScanAt >= 0.015 or (reg.cachedPart and not reg.cachedPart.Parent) then
lastAimScanAt = now
local bPart, bPos, bModel = getBestTarget()
reg.cachedPart = bPart
reg.cachedPos = bPos
reg.cachedAt = tick()
if bPart and bModel and cfg.AimStickyLock ~= false and cfg.AimOn == true and (cfg.AimWhen == "Always" or trigNow) then
if reg.stickyModel ~= bModel then
reg.stickyModel = bModel
reg.stickyPart = bPart
reg.stickyIsMob = (Players:GetPlayerFromCharacter(bModel) == nil)
end
end
elseif reg.cachedPart and reg.cachedPart.Parent then
reg.cachedPos = reg.cachedPart.Position
end
local bPart = reg.cachedPart
local bPos = (bPart and bPart.Parent) and bPart.Position or reg.cachedPos
if bPart and bPos then
lockedPart = bPart
local leadPreview = computeLeadPos(bPart, holding, cam.CFrame.Position, true)
if show then
local lpSp, lpOn = cam:WorldToViewportPoint(leadPreview)
if lpOn and lpSp.Z > 0 then
trackDot.Position = UDim2.fromOffset(lpSp.X, lpSp.Y)
trackDot.BackgroundColor3 = (cfg.AimPrediction ~= false) and Color3.fromRGB(70, 255, 140) or Color3.fromRGB(250, 204, 21)
trackDot.Visible = true
else
trackDot.Visible = false
end
end
if cfg.AimOn == true and isAimTriggered() then
activeCamLockPos = leadPreview
applyCamLockStep(not forceSnap, forceSnap)
else
restoreAutoRotate()
end
else
restoreAutoRotate()
if trackDot.Visible then trackDot.Visible = false end
end
else
restoreAutoRotate()
if reg.cachedPart then reg.cachedPart = nil; reg.cachedPos = nil end
if trackDot.Visible then trackDot.Visible = false end
end
if show or prevShowFov then
prevShowFov = show
local r = tonumber(cfg.AimFov) or 150
local refPos = (show and cam) and getAimRefPos(cam) or Vector2.zero
local fovCol = lockedPart and Color3.fromRGB(70, 255, 140) or Color3.fromRGB(56, 189, 248)
if fovDraw then
pcall(function()
fovDraw.Visible = show
if show and cam then
fovDraw.Position = refPos
fovDraw.Radius = r
fovDraw.Color = fovCol
end
end)
if fovFrame.Visible then fovFrame.Visible = false end
else
fovFrame.Visible = show
if show then
fovFrame.Position = UDim2.fromOffset(refPos.X, refPos.Y)
fovFrame.Size = UDim2.fromOffset(r * 2, r * 2)
fovStroke.Color = fovCol
end
end
end
end
local weaponBackups = { ranged = {}, revAnim = {} }
local modsAppliedRec, modsAppliedSpr = false, false
local function backupField(store, tbl, key)
if type(tbl) ~= "table" then return end
if store[key] == nil and tbl[key] ~= nil then
store[key] = tbl[key]
end
end
local function setField(store, tbl, key, zeroIt)
if type(tbl) ~= "table" or tbl[key] == nil then return end
backupField(store, tbl, key)
if zeroIt then
tbl[key] = 0
elseif store[key] ~= nil then
tbl[key] = store[key]
end
end
local function applyWeaponMods(forceRec, forceSpr)
local cfg = S.Cfg or {}
local recOn = (forceRec ~= nil) and forceRec or (cfg.NoRecoil == true)
local sprOn = (forceSpr ~= nil) and forceSpr or (cfg.NoSpread == true)
modsAppliedRec, modsAppliedSpr = recOn, sprOn
local revFolder = ReplicatedStorage:FindFirstChild("RevolverGun")
if revFolder then
local gcMod = revFolder:FindFirstChild("GunConfig")
if gcMod and gcMod:IsA("ModuleScript") then
local ok, gc = pcall(require, gcMod)
if ok and type(gc) == "table" then
weaponBackups.gunCfg = weaponBackups.gunCfg or {}
setField(weaponBackups.gunCfg, gc, "RecoilKick", recOn)
if type(gc.View) == "table" then
weaponBackups.gunView = weaponBackups.gunView or {}
setField(weaponBackups.gunView, gc.View, "kickPitch", recOn)
setField(weaponBackups.gunView, gc.View, "kickBack", recOn)
end
end
end
local raMod = revFolder:FindFirstChild("RevolverAnimations")
if raMod and raMod:IsA("ModuleScript") then
local ok, ra = pcall(require, raMod)
if ok and type(ra) == "table" then
for _, animKey in ipairs({ "Fire", "MountedFire" }) do
if type(ra[animKey]) == "table" then
weaponBackups.revAnim[animKey] = weaponBackups.revAnim[animKey] or {}
local st = weaponBackups.revAnim[animKey]
setField(st, ra[animKey], "kick", recOn)
setField(st, ra[animKey], "wristKick", recOn)
setField(st, ra[animKey], "elbowKick", recOn)
end
end
end
end
end
local rngFolder = ReplicatedStorage:FindFirstChild("RangedWeapons")
local rcMod = rngFolder and rngFolder:FindFirstChild("RangedConfig")
if rcMod and rcMod:IsA("ModuleScript") then
local ok, rc = pcall(require, rcMod)
if ok and type(rc) == "table" and type(rc.Weapons) == "table" then
for wName, w in pairs(rc.Weapons) do
if type(w) == "table" then
weaponBackups.ranged[wName] = weaponBackups.ranged[wName] or {}
local st = weaponBackups.ranged[wName]
setField(st, w, "kick", recOn)
setField(st, w, "camKick", recOn)
setField(st, w, "camShake", recOn)
setField(st, w, "kickBack", recOn)
setField(st, w, "kickPitch", recOn)
setField(st, w, "spread", sprOn)
if type(w.view) == "table" then
st._view = st._view or {}
setField(st._view, w.view, "kickPitch", recOn)
setField(st._view, w.view, "kickBack", recOn)
end
end
end
end
end
end
reg.applyWeaponMods = applyWeaponMods
applyWeaponMods()
triggerAimSnap = function()
if reg.cfg and (reg.cfg.AimOn == true or reg.cfg.BulletTrack == true) and holdingGun() then
stepAimbotCamera(true)
end
end
local bindCamPreName = bindCamName .. "_Pre"
pcall(function() RunService:BindToRenderStep(bindCamPreName, Enum.RenderPriority.Camera.Value + 1, function() stepAimbotCamera(false) end) end)
pcall(function() RunService:BindToRenderStep(bindCamName, Enum.RenderPriority.Last.Value, function() stepAimbotCamera(false) end) end)
S.trackConn(RunService.RenderStepped:Connect(function()
local cfg = S.Cfg
if cfg and ((cfg.NoRecoil == true) ~= modsAppliedRec or (cfg.NoSpread == true) ~= modsAppliedSpr) then
applyWeaponMods()
end
if activeCamLockPos then applyCamLockStep(false) else restoreAutoRotate() end
end))
table.insert(S.cleanup, function()
restoreAutoRotate()
pcall(function() applyWeaponMods(false, false) end)
pcall(function() RunService:UnbindFromRenderStep(bindCamPreName) end)
pcall(function() RunService:UnbindFromRenderStep(bindCamName) end)
end)
end)()
;(function()
local pg = lp and (lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5))
local okCg, cg = pcall(function() return game:GetService("CoreGui") end)
if okCg and typeof(cg) == "Instance" then
local okP = pcall(function() return cg.Name end)
if not okP then cg = nil end
else
cg = nil
end
local hui = Exec.gethui()
if hui and hui:IsA("ScreenGui") then hui = nil end
local espPars = {}
if typeof(pg) == "Instance" then table.insert(espPars, pg) end
if typeof(hui) == "Instance" then table.insert(espPars, hui) end
if typeof(cg) == "Instance" then table.insert(espPars, cg) end
for _, par in ipairs(espPars) do
local old = par:FindFirstChild("XYZSuwanaESP")
if old then pcall(function() old:Destroy() end) end
end
local espFolder = Instance.new("Folder")
espFolder.Name = "XYZSuwanaESP"
local okEspP = false
for _, par in ipairs(espPars) do
local okTry = pcall(function() espFolder.Parent = par end)
if okTry and espFolder.Parent == par then okEspP = true; break end
end
if not okEspP then pcall(function() espFolder.Parent = Exec.getUiParent() end) end
S.espFolder = espFolder
local entries, plEntries = {}, {}
local npcPromptCache, lastNpcScanAt = {}, 0
local function addOrUpdate(key, adornee, text, col)
local rec = entries[key]
if not rec or not rec.bb.Parent then
local bb = Instance.new("BillboardGui")
bb.Name = tostring(key)
bb.Adornee = adornee
bb.Size = UDim2.fromOffset(220, 30)
bb.StudsOffset = Vector3.new(0, 2.5, 0)
bb.AlwaysOnTop = true
bb.LightInfluence = 0
bb.Parent = espFolder
local lbl = Instance.new("TextLabel", bb)
lbl.Size = UDim2.fromScale(1, 1)
lbl.BackgroundTransparency = 1
lbl.Font = Enum.Font.GothamBold
lbl.TextSize = 12
lbl.TextStrokeTransparency = 0.08
rec = { bb = bb, lbl = lbl }
entries[key] = rec
end
if rec.bb.Adornee ~= adornee then rec.bb.Adornee = adornee end
if rec.lastText ~= text then rec.lastText = text; rec.lbl.Text = text end
if rec.lastCol ~= col then rec.lastCol = col; rec.lbl.TextColor3 = col end
rec.seen = true
end
local function getOpponentStamina(pl, c)
local s = tonumber(c:GetAttribute("Stamina")) or tonumber(pl:GetAttribute("Stamina"))
local ms = tonumber(c:GetAttribute("MaxStamina")) or tonumber(pl:GetAttribute("MaxStamina"))
if s ~= nil then
local am = tonumber(c:GetAttribute("AmuletStaminaMult")) or 1
local cm = tonumber(c:GetAttribute("CultStaminaMult")) or 1
local estMax = ms or math.max(100 * (am > 0 and am or 1) * (cm > 0 and cm or 1), s, 100)
return s, estMax, "STA"
end
local sv = c:FindFirstChild("Stamina") or pl:FindFirstChild("Stamina")
if sv and sv:IsA("ValueBase") and tonumber(sv.Value) then
local mv = c:FindFirstChild("MaxStamina") or pl:FindFirstChild("MaxStamina")
local mVal = (mv and mv:IsA("ValueBase") and tonumber(mv.Value)) or math.max(tonumber(sv.Value) or 100, 100)
return tonumber(sv.Value) or 0, mVal, "STA"
end
local pst = tonumber(c:GetAttribute("Posture"))
local mPst = tonumber(c:GetAttribute("MaxPosture"))
if pst ~= nil then
return pst, math.max(mPst or 115, pst, 1), "STA"
end
local eng = tonumber(pl:GetAttribute("Energy"))
if eng ~= nil then
return eng, math.max(100, eng), "ENG"
end
return nil, nil, nil
end
local function addOrUpdatePlayer(pl, adornee, d, h)
local key = "PL_" .. pl.UserId
local rec = plEntries[key]
if not rec or not rec.bb.Parent then
local bb = Instance.new("BillboardGui")
bb.Name = key
bb.Adornee = adornee
bb.Size = UDim2.fromOffset(148, 36)
bb.StudsOffset = Vector3.new(0, 3.1, 0)
bb.AlwaysOnTop = true
bb.LightInfluence = 0
bb.Parent = espFolder
local card = Instance.new("Frame", bb)
card.Size = UDim2.fromScale(1, 1)
card.BackgroundColor3 = Color3.fromRGB(10, 14, 24)
card.BackgroundTransparency = 0.30
card.BorderSizePixel = 0
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 4)
local roleBadge = Instance.new("TextLabel", card)
roleBadge.Position = UDim2.fromOffset(3, 2)
roleBadge.Size = UDim2.fromOffset(42, 12)
roleBadge.BackgroundColor3 = Color3.fromRGB(71, 85, 105)
roleBadge.BackgroundTransparency = 0.1
roleBadge.BorderSizePixel = 0
roleBadge.Font = Enum.Font.GothamBold
roleBadge.TextSize = 8
roleBadge.TextColor3 = Color3.new(1, 1, 1)
roleBadge.TextStrokeTransparency = 0.4
Instance.new("UICorner", roleBadge).CornerRadius = UDim.new(0, 3)
local nameLbl = Instance.new("TextLabel", card)
nameLbl.Position = UDim2.fromOffset(48, 1)
nameLbl.Size = UDim2.new(1, -51, 0, 13)
nameLbl.BackgroundTransparency = 1
nameLbl.Font = Enum.Font.GothamBold
nameLbl.TextSize = 10
nameLbl.TextXAlignment = Enum.TextXAlignment.Left
nameLbl.TextColor3 = Color3.fromRGB(235, 245, 255)
nameLbl.TextStrokeTransparency = 0.35
nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
local hpBg = Instance.new("Frame", card)
hpBg.Position = UDim2.fromOffset(4, 16)
hpBg.Size = UDim2.new(1, -8, 0, 8)
hpBg.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
hpBg.BorderSizePixel = 0
Instance.new("UICorner", hpBg).CornerRadius = UDim.new(0, 2)
local hpFill = Instance.new("Frame", hpBg)
hpFill.Size = UDim2.fromScale(1, 1)
hpFill.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
hpFill.BorderSizePixel = 0
Instance.new("UICorner", hpFill).CornerRadius = UDim.new(0, 2)
local hpTxt = Instance.new("TextLabel", hpBg)
hpTxt.Size = UDim2.fromScale(1, 1)
hpTxt.BackgroundTransparency = 1
hpTxt.Font = Enum.Font.GothamBold
hpTxt.TextSize = 8
hpTxt.TextColor3 = Color3.new(1, 1, 1)
hpTxt.TextStrokeTransparency = 0.25
local stBg = Instance.new("Frame", card)
stBg.Position = UDim2.fromOffset(4, 26)
stBg.Size = UDim2.new(1, -8, 0, 8)
stBg.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
stBg.BorderSizePixel = 0
Instance.new("UICorner", stBg).CornerRadius = UDim.new(0, 2)
local stFill = Instance.new("Frame", stBg)
stFill.Size = UDim2.fromScale(1, 1)
stFill.BackgroundColor3 = Color3.fromRGB(56, 189, 248)
stFill.BorderSizePixel = 0
Instance.new("UICorner", stFill).CornerRadius = UDim.new(0, 2)
local stTxt = Instance.new("TextLabel", stBg)
stTxt.Size = UDim2.fromScale(1, 1)
stTxt.BackgroundTransparency = 1
stTxt.Font = Enum.Font.GothamBold
stTxt.TextSize = 8
stTxt.TextColor3 = Color3.new(1, 1, 1)
stTxt.TextStrokeTransparency = 0.25
rec = { bb = bb, roleBadge = roleBadge, nameLbl = nameLbl, hpFill = hpFill, hpTxt = hpTxt, stBg = stBg, stFill = stFill, stTxt = stTxt }
plEntries[key] = rec
end
if rec.bb.Adornee ~= adornee then rec.bb.Adornee = adornee end
local showRole = (S.Cfg.ESPFactionTag ~= false)
local facKey, facTh, facCol = "Citizen", "ประชาชน", Color3.fromRGB(200, 210, 225)
if S.getPlayerFaction then
facKey, facTh, facCol = S.getPlayerFaction(pl)
end
local shortBadge = (facKey == "Police") and "ตำรวจ" or ((facKey == "Criminal") and "โจร" or "ปชช.")
local badgeBg = (facKey == "Police") and Color3.fromRGB(37, 99, 235)
or ((facKey == "Criminal") and Color3.fromRGB(220, 38, 38) or Color3.fromRGB(71, 85, 105))
if rec.roleBadge then
if rec.lastRoleVis ~= showRole then
rec.lastRoleVis = showRole
rec.roleBadge.Visible = showRole
rec.nameLbl.Position = showRole and UDim2.fromOffset(48, 1) or UDim2.fromOffset(4, 1)
rec.nameLbl.Size = showRole and UDim2.new(1, -51, 0, 13) or UDim2.new(1, -8, 0, 13)
end
if showRole then
if rec.lastRoleTxt ~= shortBadge then rec.lastRoleTxt = shortBadge; rec.roleBadge.Text = shortBadge end
if rec.lastRoleBg ~= badgeBg then rec.lastRoleBg = badgeBg; rec.roleBadge.BackgroundColor3 = badgeBg end
end
end
local isIgn = S.isAimIgnoredPlayer and S.isAimIgnoredPlayer(pl) or false
local distM = math.floor(d)
local title = isIgn and string.format("[งดล็อค] %s [%dm]", pl.DisplayName, distM) or string.format("%s [%dm]", pl.DisplayName, distM)
if rec.lastTitle ~= title then rec.lastTitle = title; rec.nameLbl.Text = title end
local nameCol = isIgn and Color3.fromRGB(250, 204, 21) or (showRole and facCol or Color3.fromRGB(235, 245, 255))
if rec.lastNameCol ~= nameCol then rec.lastNameCol = nameCol; rec.nameLbl.TextColor3 = nameCol end
local maxHp = math.max(h.MaxHealth, 1)
local hp = math.clamp(h.Health, 0, maxHp)
local hpFrac = math.floor((hp / maxHp) * 100 + 0.5) / 100
if rec.lastHpFrac ~= hpFrac then
rec.lastHpFrac = hpFrac
rec.hpFill.Size = UDim2.fromScale(hpFrac, 1)
rec.hpFill.BackgroundColor3 = hpFrac > 0.5 and Color3.fromRGB(34, 197, 94)
or hpFrac > 0.25 and Color3.fromRGB(250, 204, 21)
or Color3.fromRGB(239, 68, 68)
end
local hpStr = string.format("HP %d/%d", math.floor(hp + 0.5), math.floor(maxHp + 0.5))
if rec.lastHpStr ~= hpStr then rec.lastHpStr = hpStr; rec.hpTxt.Text = hpStr end
local st, maxSt, stTag = getOpponentStamina(pl, pl.Character)
if st ~= nil and maxSt and maxSt > 0 then
if not rec.stBg.Visible then rec.stBg.Visible = true end
local stFrac = math.clamp(math.floor((st / maxSt) * 100 + 0.5) / 100, 0, 1)
if rec.lastStFrac ~= stFrac then
rec.lastStFrac = stFrac
rec.stFill.Size = UDim2.fromScale(stFrac, 1)
rec.stFill.BackgroundColor3 = (stTag == "ENG") and Color3.fromRGB(250, 204, 21) or Color3.fromRGB(56, 189, 248)
end
local stStr = string.format("%s %d/%d", stTag, math.floor(st + 0.5), math.floor(maxSt + 0.5))
if rec.lastStStr ~= stStr then rec.lastStStr = stStr; rec.stTxt.Text = stStr end
elseif rec.stBg.Visible then
rec.stBg.Visible = false
end
rec.seen = true
end
local lastWorldEspAt = 0
S.spawnLoop(function()
task.wait(0.28)
local r = S.hrp()
if not r then return end
local pDist = tonumber(S.Cfg.ESPPlayerDist) or 1500
for _, rec in pairs(plEntries) do rec.seen = false end
if S.Cfg.ESPPlayer then
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= lp and pl.Character then
local pr = pl.Character:FindFirstChild("HumanoidRootPart")
or pl.Character:FindFirstChild("UpperTorso")
or pl.Character:FindFirstChild("Head")
or pl.Character.PrimaryPart
or pl.Character:FindFirstChildWhichIsA("BasePart")
local h = pl.Character:FindFirstChildOfClass("Humanoid")
if pr and h and h.Health > 0 then
local d = (pr.Position - r.Position).Magnitude
if d <= pDist then
addOrUpdatePlayer(pl, pr, d, h)
end
end
end
end
end
for k, rec in pairs(plEntries) do
if not rec.seen then
pcall(function() rec.bb:Destroy() end)
plEntries[k] = nil
end
end
local now = os.clock()
if now - lastWorldEspAt < 0.75 then return end
lastWorldEspAt = now
for _, rec in pairs(entries) do rec.seen = false end
local maxD = tonumber(S.Cfg.ESPDist) or 400
local mobChecks = {
{ cfg = S.Cfg.ESPHunt, folders = { "WildBoarHerds", "WildBoars" }, tags = { "WildBoar", "Boar" }, name = "หมูป่า", col = Color3.fromRGB(255, 190, 95) },
{ cfg = S.Cfg.ESPDeer, folders = { "ForestDeerHerd", "ForestDeers" }, tags = { "ForestDeer", "Deer" }, name = "กวางป่า", col = Color3.fromRGB(255, 220, 150) },
{ cfg = S.Cfg.ESPSnake, folders = { "Snakes" }, tags = { "Snake" }, name = "งู", col = Color3.fromRGB(160, 255, 110) },
{ cfg = S.Cfg.ESPCroc, folders = { "Crocodiles" }, tags = { "Crocodile" }, name = "จระเข้", col = Color3.fromRGB(110, 230, 140) },
{ cfg = S.Cfg.ESPTiger, folders = { "ForestTigers", "Tigers" }, tags = { "ForestTiger", "Tiger" }, name = "เสือ", col = Color3.fromRGB(255, 120, 75) },
{ cfg = S.Cfg.ESPGaruda == true, folders = { "GarudaBossWorld", "ครุฑ2" }, tags = { "GarudaWorldBoss" }, name = "พญาครุฑ", col = Color3.fromRGB(251, 191, 36), isBoss = true },
{ cfg = S.Cfg.ESPBoss, folders = { "PretaBoss", "BoneKing", "Jaradee", "JaradeeBoss", "TigerSpiritBossWorld", "TigerSpiritBoss", "NagaBossWorld", "GarudaBossWorld", "ครุฑ2" }, tags = { "PretaBoss", "BoneKing", "JaradeeBoss", "GarudaWorldBoss", "TigerSpiritBoss", "NagaKingBoss" }, name = "BOSS", col = Color3.fromRGB(255, 70, 120), isBoss = true },
}
local function hasMobRig(m)
return m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("RootPart")
or m:FindFirstChild("BoarRoot") or m:FindFirstChild("TigerRoot")
or m:FindFirstChild("CrocRoot") or m:FindFirstChild("DeerRoot")
or m:FindFirstChild("SnakeRoot") or m:FindFirstChild("SamingRoot")
or m:FindFirstChild("GarudaRoot") or m:FindFirstChildOfClass("Humanoid")
or m:GetAttribute("HP") ~= nil or m:GetAttribute("Health") ~= nil or m:GetAttribute("MaxHealth") ~= nil
end
local function isDecorMobModel(m, isBoss)
local mn = m.Name:lower()
local fn = m:GetFullName():lower()
if fn:find("%.decor%.") or fn:find("%.altars%.") or fn:find("%.seal%.") or fn:find("%.fragments%.") then return true end
if mn == "altar" or mn:find("altar", 1, true) or mn:find("seal", 1, true) or mn:find("decor", 1, true)
or mn:find("statue", 1, true) or mn:find("tablet", 1, true) or mn:find("pedestal", 1, true)
or mn:find("pillar", 1, true) or mn:find("lantern", 1, true) or mn:find("stair", 1, true) then
return true
end
if isBoss and not hasMobRig(m) then
if not (mn:find("preta", 1, true) or mn:find("bone", 1, true) or mn:find("jaradee", 1, true)
or mn:find("garuda", 1, true) or mn:find("saming", 1, true) or mn:find("naga", 1, true)
or m.Name:find("ครุฑ", 1, true) or m.Name:find("เปรต", 1, true) or m.Name:find("กระดูก", 1, true)
or m.Name:find("จระดี", 1, true) or m.Name:find("เสือสมิง", 1, true) or m.Name:find("พญานาค", 1, true)) then
return true
end
end
return false
end
local renderedMobSet = {}
for _, mc in ipairs(mobChecks) do
if mc.cfg then
local seen = {}
local function considerMob(m)
if not m or not m:IsA("Model") or seen[m] then return end
if isDecorMobModel(m, mc.isBoss) then return end
local hasChildMob = false
if not hasMobRig(m) then
for _, ch in ipairs(m:GetChildren()) do
if ch:IsA("Model") and not isDecorMobModel(ch, mc.isBoss) and hasMobRig(ch) then
hasChildMob = true
break
end
end
end
if not hasChildMob then seen[m] = true end
end
for _, fn in ipairs(mc.folders) do
local f = workspace:FindFirstChild(fn)
if f then
if f:IsA("Model") then considerMob(f) end
for _, d in ipairs(f:GetDescendants()) do
if d:IsA("Model") then considerMob(d) end
end
end
end
for _, tn in ipairs(mc.tags) do
for _, m in ipairs(CollectionService:GetTagged(tn)) do considerMob(m) end
end
for m in pairs(seen) do
if not (mc.name == "BOSS" and renderedMobSet[m]) then
local pr = m:FindFirstChild("RootPart") or m:FindFirstChild("BoarRoot") or m:FindFirstChild("TigerRoot") or m:FindFirstChild("CrocRoot")
or m:FindFirstChild("DeerRoot") or m:FindFirstChild("SnakeRoot") or m:FindFirstChild("SamingRoot") or m:FindFirstChild("GarudaRoot")
or m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart") or m:FindFirstChildWhichIsA("BasePart", true)
local hp = tonumber(m:GetAttribute("HP"))
if hp == nil then hp = tonumber(m:GetAttribute("Health")) end
local h = m:FindFirstChildOfClass("Humanoid")
local isDeadAttr = (m:GetAttribute("Dead") == true) or (tostring(m:GetAttribute("State") or "") == "Dead")
local isAlive = (not isDeadAttr) and (pr ~= nil and pr.Position.Y >= -55) and not ((hp ~= nil and hp <= 0) or (h and h.Health <= 0))
if pr and isAlive then
local d = (pr.Position - r.Position).Magnitude
if d <= math.max(maxD, (mc.name == "BOSS" or mc.name == "พญาครุฑ") and 25000 or 15000) then
local dispName = (mc.name == "BOSS") and ("BOSS: " .. m.Name) or mc.name
renderedMobSet[m] = true
addOrUpdate("MOB_" .. S.getObjId(m), pr, string.format("%s [%dm]", dispName, math.floor(d)), mc.col)
end
end
end
end
end
end
if S.Cfg.ESPNagaFang and S.NagaFang and type(S.NagaFang.findLive) == "function" then
local fang = S.NagaFang.findLive(true, true)
if fang and fang.obj and fang.pos then
local adornee = fang.obj:IsA("BasePart") and fang.obj or (fang.obj:IsA("Model") and (fang.obj.PrimaryPart or fang.obj:FindFirstChildWhichIsA("BasePart", true))) or (fang.pr and fang.pr.Parent)
if adornee then
local d = (fang.pos - r.Position).Magnitude
addOrUpdate("NAGA_FANG", adornee, string.format("%s [%dm]", tostring(fang.label or "เขี้ยวพญานาค!"), math.floor(d)), Color3.fromRGB(255, 225, 65))
end
end
end
if S.Cfg.ESPOre then
for _, tag in ipairs({ "MiningOre", "OreNode", "MiningNode", "RedCliffOre" }) do
for _, node in ipairs(CollectionService:GetTagged(tag)) do
if node:IsDescendantOf(workspace) then
local hp = tonumber(node:GetAttribute("HP") or node:GetAttribute("Health"))
if not hp or hp > 0 then
local part = node:IsA("BasePart") and node or node:FindFirstChildWhichIsA("BasePart", true)
if part then
local d = (part.Position - r.Position).Magnitude
if d <= maxD then
local oid = tostring(node:GetAttribute("OreId") or node.Name)
addOrUpdate("ORE_" .. S.getObjId(node), part, string.format("%s [%dm]", oid, math.floor(d)), Color3.fromRGB(115, 220, 255))
end
end
end
end
end
end
end
if S.Cfg.ESPTree then
for _, tr in ipairs(CollectionService:GetTagged("PineTree")) do
local part = tr:IsA("BasePart") and tr or tr:FindFirstChildWhichIsA("BasePart")
if part and (part.Position - r.Position).Magnitude <= maxD then
addOrUpdate("TREE_" .. S.getObjId(tr), part, string.format("ต้นสน [%dm]", math.floor((part.Position - r.Position).Magnitude)), Color3.fromRGB(140, 235, 130))
end
end
end
if S.Cfg.ESPHerb then
for _, node in ipairs(CollectionService:GetTagged("ForagePlant")) do
if node:IsDescendantOf(workspace) then
local dsc = node:FindFirstChildWhichIsA("ProximityPrompt", true)
if dsc and dsc.Enabled then
local part = node:IsA("BasePart") and node or node:FindFirstChildWhichIsA("BasePart", true)
if part then
local d = (part.Position - r.Position).Magnitude
if d <= maxD then
addOrUpdate("HERB_" .. S.getObjId(node), part, string.format("%s [%dm]", dsc.ObjectText ~= "" and dsc.ObjectText or node.Name, math.floor(d)), Color3.fromRGB(180, 255, 140))
end
end
end
end
end
end
if S.Cfg.ESPNpc then
if now - lastNpcScanAt >= 12 then
lastNpcScanAt = now
table.clear(npcPromptCache)
for _, pr in ipairs(workspace:GetDescendants()) do
if pr:IsA("ProximityPrompt") then
local host = (pr.Parent and pr.Parent:IsA("Attachment")) and pr.Parent.Parent or pr.Parent
if host and host:IsA("BasePart") then
local nm = pr.Name
local fn = pr:GetFullName()
local isNpcPrompt = (nm:find("Shop") or nm:find("Buyer") or nm:find("Dealer") or nm:find("Grocery")
or nm:find("Forge") or nm:find("Tattoo") or nm:find("Delivery") or nm:find("Shrine")
or nm:find("Sell") or nm:find("Trade") or nm:find("Market") or nm:find("Npc") or nm:find("Master")
or fn:find("Shop", 1, true) or fn:find("คนรับ", 1, true) or fn:find("คนขาย", 1, true) or fn:find("เกจิ", 1, true))
if isNpcPrompt and not (nm:find("Door") or nm:find("Seat") or nm:find("Chest") or nm:find("Spawn")) then
table.insert(npcPromptCache, { pr = pr, host = host })
end
end
end
end
end
for _, item in ipairs(npcPromptCache) do
local pr, host = item.pr, item.host
if pr and pr.Parent and host and host.Parent then
local d = (host.Position - r.Position).Magnitude
if d <= math.max(maxD, 1000) then
local txt = pr.ObjectText ~= "" and pr.ObjectText or pr.ActionText
if txt ~= "" then
addOrUpdate("NPC_" .. S.getObjId(pr), host, string.format("%s [%dm]", txt, math.floor(d)), Color3.fromRGB(255, 225, 130))
end
end
end
end
end
local camMonk = workspace.CurrentCamera
local monkAnchor = (camMonk and camMonk:FindFirstChild("MonkEspAnchor")) or workspace:FindFirstChild("__XYZ_MONK_ESP_ANCHOR")
if S.Cfg.ESPMonk and S.MonkFinder then
local m, mp, _, mpos = S.MonkFinder.findLive()
if m and mpos then
local adornee = mp
if not adornee then
if not monkAnchor or not monkAnchor:IsA("BasePart") then
if monkAnchor then pcall(function() monkAnchor:Destroy() end) end
monkAnchor = Instance.new("Part")
monkAnchor.Name = "MonkEspAnchor"
monkAnchor.Size = Vector3.new(1, 1, 1)
monkAnchor.Anchored = true
monkAnchor.CanCollide = false
monkAnchor.CanQuery = false
monkAnchor.CanTouch = false
monkAnchor.Transparency = 1
monkAnchor.Archivable = false
monkAnchor.Parent = camMonk or workspace
end
monkAnchor.CFrame = CFrame.new(mpos)
adornee = monkAnchor
elseif monkAnchor then
pcall(function() monkAnchor:Destroy() end)
monkAnchor = nil
end
local d = (mpos - r.Position).Magnitude
local town = S.MonkFinder.getNearestTown(mpos)
addOrUpdate("MONK_" .. S.getObjId(m), adornee, string.format("พระธุดงค์ (%s) [%dm]", town, math.floor(d)), Color3.fromRGB(255, 200, 65))
elseif monkAnchor then
pcall(function() monkAnchor:Destroy() end)
end
elseif monkAnchor then
pcall(function() monkAnchor:Destroy() end)
end
for k, rec in pairs(entries) do
if not rec.seen then
pcall(function() rec.bb:Destroy() end)
entries[k] = nil
end
end
end)
end)()
;(function()
local QoL = {}
S.QoL = QoL
local origAmbient = Lighting.Ambient
local origBright = Lighting.Brightness
local origOutdoor = Lighting.OutdoorAmbient
local origClock = Lighting.ClockTime
local origShadows = Lighting.GlobalShadows
local origExposure = Lighting.ExposureCompensation
local origShiftTop = Lighting.ColorShift_Top
local origFogEnd = Lighting.FogEnd
local origZoomMax = lp.CameraMaxZoomDistance
local origFOV = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70
local origAtmos = nil
local origFogStart = Lighting.FogStart
local origCCAttr = Lighting:GetAttribute("CC_CreatorLighting")
local origPostFx = {}
local fbWasOn = false
local fbBound = false
local POST_FX_NAMES = { "NightGrade", "WeatherGrade", "CaveGrade", "DayTypeGrade", "TigerSpiritGrade" }
local function captureOrigFullbright()
origAmbient = Lighting.Ambient
origBright = Lighting.Brightness
origOutdoor = Lighting.OutdoorAmbient
origClock = Lighting.ClockTime
origShadows = Lighting.GlobalShadows
origExposure = Lighting.ExposureCompensation
origShiftTop = Lighting.ColorShift_Top
origFogEnd = Lighting.FogEnd
origFogStart = Lighting.FogStart
origCCAttr = Lighting:GetAttribute("CC_CreatorLighting")
local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
if atmo then
origAtmos = { ref = atmo, Density = atmo.Density, Haze = atmo.Haze, Glare = atmo.Glare }
end
table.clear(origPostFx)
for _, fxName in ipairs(POST_FX_NAMES) do
local fx = Lighting:FindFirstChild(fxName)
if fx and fx:IsA("PostEffect") then
origPostFx[fx] = fx.Enabled
end
end
end
local function applyFullbrightFrame()
if not S.alive or not S.Cfg.Fullbright then return end
if Lighting:GetAttribute("CC_CreatorLighting") ~= true then
Lighting:SetAttribute("CC_CreatorLighting", true)
end
if Lighting.Brightness ~= 3 then Lighting.Brightness = 3 end
if Lighting.GlobalShadows then Lighting.GlobalShadows = false end
if Lighting.ExposureCompensation ~= 0.25 then Lighting.ExposureCompensation = 0.25 end
if Lighting.FogEnd < 90000 then Lighting.FogEnd = 100000 end
if Lighting.FogStart < 90000 then Lighting.FogStart = 100000 end
local targetAmb = Color3.fromRGB(225, 225, 225)
if Lighting.Ambient ~= targetAmb then Lighting.Ambient = targetAmb end
if Lighting.OutdoorAmbient ~= targetAmb then Lighting.OutdoorAmbient = targetAmb end
local targetShift = Color3.fromRGB(255, 255, 255)
if Lighting.ColorShift_Top ~= targetShift then Lighting.ColorShift_Top = targetShift end
local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
if atmo then
if atmo.Density ~= 0 then atmo.Density = 0 end
if atmo.Haze ~= 0 then atmo.Haze = 0 end
if atmo.Glare ~= 0 then atmo.Glare = 0 end
end
for _, fxName in ipairs(POST_FX_NAMES) do
local fx = Lighting:FindFirstChild(fxName)
if fx and fx:IsA("PostEffect") and fx.Enabled then
fx.Enabled = false
end
end
end
local function unbindFullbrightGuard()
if fbBound then
fbBound = false
pcall(function() RunService:UnbindFromRenderStep("XYZ_Fullbright_Guard") end)
end
end
local function restoreFullbright()
unbindFullbrightGuard()
Lighting:SetAttribute("CC_CreatorLighting", origCCAttr)
Lighting.Ambient = origAmbient
Lighting.OutdoorAmbient = origOutdoor
Lighting.Brightness = origBright
Lighting.GlobalShadows = origShadows
Lighting.ExposureCompensation = origExposure
Lighting.ColorShift_Top = origShiftTop
Lighting.FogEnd = origFogEnd
Lighting.FogStart = origFogStart
if origAtmos and origAtmos.ref and origAtmos.ref.Parent then
pcall(function()
origAtmos.ref.Density = origAtmos.Density
origAtmos.ref.Haze = origAtmos.Haze
origAtmos.ref.Glare = origAtmos.Glare
end)
end
for fx, en in pairs(origPostFx) do
if fx and fx.Parent then fx.Enabled = en end
end
end
local function bindFullbrightGuard()
if not fbBound then
fbBound = true
pcall(function()
RunService:BindToRenderStep("XYZ_Fullbright_Guard", Enum.RenderPriority.Last.Value, applyFullbrightFrame)
end)
end
end
local nrWasOn = false
local function applyNoRainFrame(forceClear)
local cam = workspace.CurrentCamera
local rig = cam and cam:FindFirstChild("WeatherRainRig")
if rig then
for _, d in ipairs(rig:GetDescendants()) do
if d:IsA("ParticleEmitter") then
if d.Enabled then d.Enabled = false end
if d.Rate ~= 0 then d.Rate = 0 end
if forceClear then pcall(function() d:Clear() end) end
end
end
end
local puddles = workspace:FindFirstChild("WeatherPuddles")
if puddles then
for _, ch in ipairs(puddles:GetChildren()) do
if ch:IsA("BasePart") then
if ch.Transparency < 1 then ch.Transparency = 1 end
for _, sg in ipairs(ch:GetChildren()) do
if sg:IsA("SurfaceGui") and sg.Enabled then sg.Enabled = false end
end
end
end
end
local okSs, ss = pcall(function() return game:GetService("SoundService") end)
local wa = okSs and ss and ss:FindFirstChild("WeatherAudio")
if wa then
for _, s in ipairs(wa:GetChildren()) do
if s:IsA("Sound") then
if s.Volume ~= 0 then s.Volume = 0 end
if s.IsPlaying then pcall(function() s:Stop() end) end
end
end
end
local rf = workspace:FindFirstChild("Rain") or workspace:FindFirstChild("WeatherRain")
if rf then pcall(function() rf:ClearAllChildren() end) end
end
local function restoreNoRain()
local cam = workspace.CurrentCamera
local rig = cam and cam:FindFirstChild("WeatherRainRig")
if rig then
for _, d in ipairs(rig:GetDescendants()) do
if d:IsA("ParticleEmitter") then
d.Enabled = true
end
end
end
local puddles = workspace:FindFirstChild("WeatherPuddles")
if puddles then
for _, ch in ipairs(puddles:GetChildren()) do
for _, sg in ipairs(ch:GetChildren()) do
if sg:IsA("SurfaceGui") then sg.Enabled = true end
end
end
end
end
local function fbTick()
if not S.alive then return end
if S.Cfg.Fullbright then
if not fbWasOn then
fbWasOn = true
captureOrigFullbright()
end
bindFullbrightGuard()
applyFullbrightFrame()
elseif fbWasOn then
fbWasOn = false
restoreFullbright()
end
if S.Cfg.NoRain then
local first = not nrWasOn
nrWasOn = true
applyNoRainFrame(first)
elseif nrWasOn then
nrWasOn = false
restoreNoRain()
end
end
S.spawnLoop(function()
task.wait(0.25)
if S.Cfg.Fullbright or fbWasOn or S.Cfg.NoRain or nrWasOn then
pcall(fbTick)
end
end)
table.insert(S.cleanup, function()
unbindFullbrightGuard()
if fbWasOn then
fbWasOn = false
pcall(restoreFullbright)
end
if nrWasOn then
nrWasOn = false
pcall(restoreNoRain)
end
pcall(function() lp.CameraMaxZoomDistance = origZoomMax end)
pcall(function()
if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = origFOV end
end)
end)
local fovWasCustom = false
function QoL.applyWorldVisuals()
if S.Cfg.Fullbright then
if not fbWasOn then
fbWasOn = true
captureOrigFullbright()
end
bindFullbrightGuard()
applyFullbrightFrame()
elseif fbWasOn then
fbWasOn = false
restoreFullbright()
end
if S.Cfg.NoBlur then
for _, eff in ipairs(Lighting:GetChildren()) do
if eff:IsA("BlurEffect") or eff:IsA("DepthOfFieldEffect") then eff.Enabled = false end
end
end
if S.Cfg.NoRain then
nrWasOn = true
applyNoRainFrame(true)
elseif nrWasOn then
nrWasOn = false
restoreNoRain()
end
if S.Cfg.CustomFOV and workspace.CurrentCamera then
if not fovWasCustom then
origFOV = workspace.CurrentCamera.FieldOfView
fovWasCustom = true
end
workspace.CurrentCamera.FieldOfView = tonumber(S.Cfg.ViewFOV) or 80
elseif fovWasCustom and workspace.CurrentCamera then
fovWasCustom = false
workspace.CurrentCamera.FieldOfView = origFOV
end
if S.Cfg.UnlockZoom then
lp.CameraMaxZoomDistance = tonumber(S.Cfg.MaxZoom) or 120
else
lp.CameraMaxZoomDistance = origZoomMax
end
end
local smoothRunSeq = 0
function QoL.applySmoothMode(on)
smoothRunSeq += 1
local mySeq = smoothRunSeq
pcall(function()
if on then Lighting.GlobalShadows = false end
if workspace:FindFirstChildOfClass("Terrain") then
pcall(function() workspace.Terrain.Decoration = not on end)
end
end)
task.spawn(function()
local list = workspace:GetDescendants()
for i, d in ipairs(list) do
if not S.alive or smoothRunSeq ~= mySeq then return end
if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") then
d.Enabled = not on
elseif d:IsA("BasePart") then
d.CastShadow = not on
end
if i % 900 == 0 then task.wait() end
end
end)
end
local origNameLabels = setmetatable({}, { __mode = "k" })
local function stripRichTags(s)
return tostring(s or ""):gsub("<[^>]+>", ""):gsub("^%s+", ""):gsub("%s+$", "")
end
local function isTargetNameLabel(lbl)
local n = lbl.Name
if n == "UsernameLabel" then return "user" end
if n == "RolePill" or n == "TitleEmoji" or n == "TitleText" or n == "Label" then return nil end
local par = lbl.Parent
while par and not par:IsA("BillboardGui") do
local pn = par.Name
if pn == "GuildPill" or pn == "TitleRow" then return nil end
if pn == "NameGroup" then return "display" end
par = par.Parent
end
local txt = stripRichTags(lbl.Text)
if txt == ("@" .. lp.Name) or txt == lp.Name then return "user" end
local fn = stripRichTags(lp:GetAttribute("FullName"))
local f1 = stripRichTags(lp:GetAttribute("FirstName"))
if txt == lp.DisplayName or (fn ~= "" and txt == fn) or (f1 ~= "" and txt == f1) or n:find("Display", 1, true) or n:find("NameLabel", 1, true) then
return "display"
end
return nil
end
function QoL.applyNameplate()
local c = S.char()
if not c then return end
local fakeOn = (S.Cfg.FakeName == true) and (tostring(S.Cfg.FakeNameText or "") ~= "")
local fakeTxt = tostring(S.Cfg.FakeNameText or "")
local hideUser = (S.Cfg.HideUsername == true)
for _, bb in ipairs(c:GetDescendants()) do
if bb:IsA("BillboardGui") then
for _, lbl in ipairs(bb:GetDescendants()) do
if lbl:IsA("TextLabel") then
local role = isTargetNameLabel(lbl)
if role then
local rec = origNameLabels[lbl]
if not rec then
local initTxt = lbl.Text
if fakeTxt ~= "" and (initTxt == fakeTxt or initTxt == ("@" .. fakeTxt)) then
initTxt = (role == "user") and ("@" .. lp.Name) or (tostring(lp:GetAttribute("FullName") or lp.DisplayName))
end
rec = { text = initTxt, vis = lbl.Visible }
origNameLabels[lbl] = rec
end
if role == "user" then
if hideUser then
lbl.Visible = false
elseif fakeOn then
lbl.Visible = true
lbl.Text = "@" .. fakeTxt
else
lbl.Visible = rec.vis
lbl.Text = rec.text
end
else
if fakeOn then
lbl.Visible = true
lbl.Text = fakeTxt
elseif hideUser then
lbl.Visible = false
else
lbl.Visible = rec.vis
lbl.Text = rec.text
end
end
elseif origNameLabels[lbl] then
local rec = origNameLabels[lbl]
lbl.Text = rec.text
lbl.Visible = rec.vis
end
end
end
end
end
end
table.insert(S.cleanup, function()
for lbl, rec in pairs(origNameLabels) do
if lbl and lbl.Parent then
pcall(function()
lbl.Text = rec.text
lbl.Visible = rec.vis
end)
end
end
end)
local skinFxPart, skinFxFollowConn = nil, nil
local function clearSkinFxAnchor()
if skinFxFollowConn then pcall(function() skinFxFollowConn:Disconnect() end); skinFxFollowConn = nil end
if skinFxPart and skinFxPart.Parent then pcall(function() skinFxPart:Destroy() end) end
skinFxPart = nil
local cam = workspace.CurrentCamera
local oldCam = cam and cam:FindFirstChild("HorseSkinFxAnchor")
if oldCam then pcall(function() oldCam:Destroy() end) end
end
table.insert(S.cleanup, clearSkinFxAnchor)
function QoL.applyHorseSkin()
clearSkinFxAnchor()
local hModel = S.Travel.getMyHorse()
if not hModel then return end
local prevFx = hModel:FindFirstChild("XYZSkinFx")
if prevFx then pcall(function() prevFx:Destroy() end) end
local skin = S.Cfg.HorseSkin or ""
if skin == "" or skin == "default" then return end
local SKIN_PALETTE = {
demon = { fx = Color3.fromRGB(255, 110, 30), body = Color3.fromRGB(28, 12, 16) },
nilmangkorn = { fx = Color3.fromRGB(60, 170, 255), body = Color3.fromRGB(16, 22, 34) },
royal = { fx = Color3.fromRGB(250, 204, 21), body = Color3.fromRGB(238, 228, 205) },
war = { fx = Color3.fromRGB(239, 68, 68), body = Color3.fromRGB(64, 24, 24) },
village = { fx = Color3.fromRGB(160, 120, 75), body = Color3.fromRGB(120, 82, 50) },
}
local pal = SKIN_PALETTE[skin]
if not pal then return end
local cam = workspace.CurrentCamera
local root = hModel:FindFirstChild("HumanoidRootPart") or hModel.PrimaryPart
if cam and root then
local anch = Instance.new("Part")
anch.Name = "HorseSkinFxAnchor"
anch.Anchored = true
anch.CanCollide = false
anch.CanQuery = false
anch.CanTouch = false
anch.Transparency = 1
anch.Size = Vector3.new(1, 1, 1)
anch.CFrame = root.CFrame
anch.Parent = cam
local pe = Instance.new("ParticleEmitter", anch)
pe.Color = ColorSequence.new(pal.fx, Color3.fromRGB(20, 20, 25))
pe.Rate = 25
pe.Speed = NumberRange.new(2, 5)
pe.Lifetime = NumberRange.new(0.6, 1.2)
pe.Size = NumberSequence.new(0.8, 0)
skinFxPart = anch
skinFxFollowConn = RunService.Heartbeat:Connect(function()
if not S.alive or not skinFxPart or not skinFxPart.Parent or not hModel.Parent or not root.Parent then
clearSkinFxAnchor()
return
end
skinFxPart.CFrame = root.CFrame
end)
end
if not S.Cfg.HorseSkinFxOnly then
for _, p in ipairs(hModel:GetDescendants()) do
if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
p.Color = pal.body
end
end
end
end
local function checkAdmin(pl)
if not S.Cfg.AdminHop or pl == lp then return end
local alv = tonumber(pl:GetAttribute("AdminLevel")) or 0
local role = tostring(pl:GetAttribute("Rank") or pl:GetAttribute("Role") or ""):lower()
local isAdm = alv >= 1
or (role ~= "" and role ~= "villager" and (role:find("admin") or role:find("mod") or role:find("owner") or role:find("dev") or role:find("staff")))
if not isAdm and game.CreatorType == Enum.CreatorType.User and pl.UserId == game.CreatorId then
isAdm = true
elseif not isAdm and game.CreatorType == Enum.CreatorType.Group then
pcall(function()
if pl:GetRankInGroup(game.CreatorId) >= 252 then isAdm = true end
end)
end
if isAdm then
S.VUI.notify("ตรวจพบแอดมิน: " .. pl.Name .. " -> กำลังย้ายเซิร์ฟเวอร์!", 5)
task.delay(0.35, function()
if type(S.safePrepareTeleport) == "function" then
pcall(S.safePrepareTeleport, "พบแอดมิน -> กำลังลงจากม้าก่อนย้ายเซิร์ฟ...")
end
pcall(function() TeleportService:Teleport(game.PlaceId, lp) end)
end)
end
end
for _, pl in ipairs(Players:GetPlayers()) do checkAdmin(pl) end
S.trackConn(Players.PlayerAdded:Connect(checkAdmin))
local vu = nil
local antiVim = nil
pcall(function() vu = game:GetService("VirtualUser") end)
pcall(function() antiVim = game:GetService("VirtualInputManager") end)
local lastAntiAfkWallAt = os.time()
local antiAfkBusy = false
local windowUnfocused = false
local function fireVuAntiAfk()
if not vu then return false end
local cam = workspace.CurrentCamera
local okV = pcall(function()
local cf = cam and cam.CFrame or CFrame.new()
vu:CaptureController()
vu:ClickButton2(Vector2.new(0, 0))
vu:Button2Down(Vector2.new(0, 0), cf)
task.delay(0.04, function()
pcall(function() vu:Button2Up(Vector2.new(0, 0), cf) end)
end)
end)
return okV
end
local function pulseAntiAfk(reason, forceRun)
if not S.alive then return false end
local fishingActive = (S.Cfg.AutoFish == true) or (S.Cfg.FishBoat == true) or (S.Cfg.AutoCastNet == true)
local medActive = (S.Cfg.AutoMeditate == true)
local afkProtectActive = fishingActive or medActive
if not S.Cfg.AntiAFK and not (forceRun and afkProtectActive) and not afkProtectActive then return false end
if antiAfkBusy and not forceRun then return false end
antiAfkBusy = true
S.State.lastAntiAfkAt = os.time()
S.State.antiAfkCount = (tonumber(S.State.antiAfkCount) or 0) + 1
lastAntiAfkWallAt = os.time()
local cam = workspace.CurrentCamera
local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
local okG, inset = pcall(function() return game:GetService("GuiService"):GetGuiInset() end)
local topY = (okG and inset and inset.Y) or 36
local tx = math.floor(vp.X * 0.5)
local ty = math.floor(math.clamp(topY + 48, 72, math.max(96, vp.Y * 0.16)))
fireVuAntiAfk()
if antiVim then
local fishBusyNow = S.Fish and S.Fish.auto and (S.Fish.auto.ev == "Reel" or S.Fish.auto.ev == "Bite")
if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
if not afkProtectActive and not fishBusyNow then
pcall(function()
antiVim:SendTouchEvent(99, 0, true, tx, ty, 0)
task.delay(0.04, function()
pcall(function() antiVim:SendTouchEvent(99, 2, false, tx, ty, 0) end)
end)
end)
elseif afkProtectActive then
pcall(function()
antiVim:SendKeyEvent(true, Enum.KeyCode.F15, false, game)
task.delay(0.03, function()
pcall(function() antiVim:SendKeyEvent(false, Enum.KeyCode.F15, false, game) end)
end)
end)
end
else
pcall(function()
antiVim:SendKeyEvent(true, Enum.KeyCode.F15, false, game)
task.delay(0.03, function()
pcall(function() antiVim:SendKeyEvent(false, Enum.KeyCode.F15, false, game) end)
end)
end)
if not afkProtectActive then
pcall(function()
antiVim:SendMouseButtonEvent(tx, ty, 1, true, game, 0)
task.delay(0.04, function()
pcall(function() antiVim:SendMouseButtonEvent(tx, ty, 1, false, game, 0) end)
end)
end)
end
end
end
antiAfkBusy = false
return true
end
S.pulseAntiAfk = pulseAntiAfk
function S.getAntiAfkStatusText()
local medActive = (S.Cfg.AutoMeditate == true)
if not S.Cfg.AntiAFK and not medActive then return "ปิดใช้งานอยู่" end
local mins = math.clamp(tonumber(S.Cfg.AntiAfkMinutes) or 5, 1, 20)
local fishingActive = (S.Cfg.AutoFish == true) or (S.Cfg.FishBoat == true) or (S.Cfg.AutoCastNet == true)
local cnt = tonumber(S.State.antiAfkCount) or 0
local lastAt = tonumber(S.State.lastAntiAfkAt) or 0
local modeTxt = fishingActive and " (ตกปลา AFK ทุก <=2.5 น.)" or (medActive and " (นั่งสมาธิ AFK ทุก <=1.5 น.)" or string.format(" (ทุก %d นาที · PC/มือถือ)", mins))
if lastAt <= 0 then
return "พร้อมทำงาน" .. modeTxt
end
local ago = math.max(0, os.time() - lastAt)
return string.format("ทำงานอยู่%s · แตะแล้ว %d ครั้ง (%d วิก่อน)", modeTxt, cnt, ago)
end
S.trackConn(lp.Idled:Connect(function()
local afkProtectActive = (S.Cfg.AutoFish == true) or (S.Cfg.FishBoat == true) or (S.Cfg.AutoCastNet == true) or (S.Cfg.AutoMeditate == true)
if S.Cfg.AntiAFK or afkProtectActive then
fireVuAntiAfk()
task.spawn(pulseAntiAfk, "idled", true)
end
end))
S.trackConn(UserInputService.WindowFocusReleased:Connect(function()
windowUnfocused = true
S.State.windowUnfocusedAt = os.time()
local afkProtectActive = (S.Cfg.AutoFish == true) or (S.Cfg.FishBoat == true) or (S.Cfg.AutoCastNet == true) or (S.Cfg.AutoMeditate == true)
if (S.Cfg.AntiAFK or afkProtectActive) and (os.time() - lastAntiAfkWallAt) >= 45 then
task.spawn(pulseAntiAfk, "unfocus", true)
end
end))
S.trackConn(UserInputService.WindowFocused:Connect(function()
windowUnfocused = false
end))
S.spawnLoop(function()
task.wait(4)
local fishingActive = (S.Cfg.AutoFish == true) or (S.Cfg.FishBoat == true) or (S.Cfg.AutoCastNet == true)
local medActive = (S.Cfg.AutoMeditate == true)
local afkProtectActive = fishingActive or medActive
if not S.Cfg.AntiAFK and not afkProtectActive then return end
local mins = math.clamp(tonumber(S.Cfg.AntiAfkMinutes) or 5, 1, 20)
local intervalSec = math.min(mins * 60, 600)
if medActive then
intervalSec = math.min(intervalSec, 90)
elseif fishingActive or windowUnfocused then
intervalSec = math.min(intervalSec, 150)
end
if (tonumber(S.State.lastAntiAfkAt) or 0) <= 0 or (os.time() - lastAntiAfkWallAt) >= intervalSec then
pulseAntiAfk("timer", false)
end
end)
local stamCacheChar, stamUpFn, stamNumIdx, stamBoolIdx, sprintSetFn, sprintSyncFn, lastCharHookScanAt = nil, nil, nil, nil, nil, nil, 0
local function resolveCharScriptHooks()
local c = S.char()
if not c then return nil end
local now = os.clock()
if stamCacheChar == c and ((stamUpFn and sprintSyncFn) or (now - lastCharHookScanAt) < 2.0) then return stamUpFn end
lastCharHookScanAt = now
stamCacheChar = c
stamUpFn, stamNumIdx, stamBoolIdx, sprintSetFn, sprintSyncFn = nil, nil, nil, nil, nil
if not Exec.getconnections or type(debug) ~= "table" or type(debug.getupvalues) ~= "function" or type(debug.getconstants) ~= "function" then
return nil
end
local okConns, conns = pcall(Exec.getconnections, RunService.Heartbeat)
if not okConns or type(conns) ~= "table" then return nil end
local function isValidSyncSprint(cand)
if type(cand) ~= "function" then return false end
local okU, ups = pcall(debug.getupvalues, cand)
return okU and type(ups) == "table" and type(ups[1]) == "boolean" and type(ups[2]) == "boolean" and type(ups[4]) == "function" and ups[6] == false
end
local function inspectStamFn(candFn)
if type(candFn) ~= "function" then return false end
local okC, cnst = pcall(debug.getconstants, candFn)
if not okC or type(cnst) ~= "table" then return false end
local hasStam, hasClock = false, false
for _, cv in ipairs(cnst) do
if cv == "AmuletStaminaMult" then hasStam = true end
if cv == "clock" then hasClock = true end
end
if hasStam then
local okU2, u2 = pcall(debug.getupvalues, candFn)
if okU2 and type(u2) == "table" then
local curStamAttr = tonumber(lp and lp:GetAttribute("Stamina"))
local bestNumIdx, bestDiff = nil, math.huge
for idx2, val2 in pairs(u2) do
if type(val2) == "number" and val2 >= 0 and val2 <= 1000 then
local diff = curStamAttr and math.abs(val2 - curStamAttr) or 0
if curStamAttr and diff <= 2.5 and diff < bestDiff then
bestDiff = diff
bestNumIdx = idx2
elseif not stamNumIdx and not bestNumIdx then
stamNumIdx = idx2
end
elseif type(val2) == "boolean" and not stamBoolIdx then
stamBoolIdx = idx2
end
end
if bestNumIdx then stamNumIdx = bestNumIdx end
if stamNumIdx then stamUpFn = candFn; return true end
end
elseif (not sprintSyncFn) and hasClock and #cnst <= 8 and isValidSyncSprint(candFn) then
sprintSyncFn = candFn
end
return false
end
for _, conn in ipairs(conns) do
local fn = conn and conn.Function
if type(fn) == "function" then
local okS, src = pcall(function() return tostring(debug.info and debug.info(fn, "sn") or "") end)
if okS and src:find("StarterCharacter", 1, true) then
inspectStamFn(fn)
local okU, ups = pcall(debug.getupvalues, fn)
if okU and type(ups) == "table" then
for _, uv in pairs(ups) do
if type(uv) == "function" then
local fnNm = debug.info and tostring(debug.info(uv, "n") or "") or ""
if fnNm == "syncSprint" and isValidSyncSprint(uv) then
sprintSyncFn = uv
elseif not stamUpFn or not sprintSyncFn then
inspectStamFn(uv)
end
end
end
end
if stamUpFn and sprintSyncFn then break end
end
end
end
return stamUpFn
end
local function isAutoInfStamOn()
return (S.Cfg.InfStamina == true)
or (S.Cfg.AutoSprintAlways == true)
or (S.Cfg.Train == true and S.Cfg.TrainAutoSprint ~= false)
or (S.Cfg.Mine == true and S.Cfg.MineAutoSprint ~= false)
end
S.isAutoInfStamOn = isAutoInfStamOn
local function isAutoSprintOn()
return (S.Cfg.AutoSprintAlways == true)
or (S.Cfg.Train == true and S.Cfg.TrainAutoSprint ~= false)
or (S.Cfg.Mine == true and S.Cfg.MineAutoSprint ~= false)
or (S.Cfg.Sprint == true and (S.mode ~= nil or (S.anyHuntOn and S.anyHuntOn()) or S.Cfg.TitleDemonAuto == true or S.Cfg.NagaFangAuto == true or S.Cfg.NagaDropsAuto == true))
end
S.isAutoSprintOn = isAutoSprintOn
local scriptControllingSprint = false
local combatSprintUntil = 0
local lastSprintSyncCallAt = 0
local lastCharMovingAt = 0
function S.setCharSprint(wantOn)
local c = S.char()
local h = S.hum()
if not c or not h or h.Health <= 0 then return end
local want = (wantOn == true)
if want then
scriptControllingSprint = true
combatSprintUntil = os.clock() + 0.65
else
combatSprintUntil = 0
if not scriptControllingSprint then return end
scriptControllingSprint = false
end
resolveCharScriptHooks()
if Exec.getconnections and type(debug) == "table" and type(debug.getupvalues) == "function" and type(debug.setupvalue) == "function" then
local synced = false
if sprintSyncFn then
local okU, ups = pcall(debug.getupvalues, sprintSyncFn)
if okU and type(ups) == "table" and type(ups[1]) == "boolean" and ups[6] == false then
if ups[1] ~= want then
pcall(debug.setupvalue, sprintSyncFn, 1, want)
if os.clock() - lastSprintSyncCallAt >= 0.20 then
lastSprintSyncCallAt = os.clock()
pcall(sprintSyncFn)
end
end
synced = true
end
end
if not synced then
local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
local mr = pg and pg:FindFirstChild("MobileRunGui")
local rb = mr and mr:FindFirstChild("RunButton", true)
if rb then
local okR, rConns = pcall(Exec.getconnections, rb.Activated)
if okR and type(rConns) == "table" then
for _, rc in ipairs(rConns) do
local fn = rc and rc.Function
if type(fn) == "function" then
local okU, ups = pcall(debug.getupvalues, fn)
if okU and type(ups) == "table" and type(ups[1]) == "boolean" and ups[2] == false and type(ups[3]) == "function" then
if ups[1] ~= want then
pcall(debug.setupvalue, fn, 1, want)
if os.clock() - lastSprintSyncCallAt >= 0.20 then
lastSprintSyncCallAt = os.clock()
pcall(ups[3])
end
end
sprintSetFn = ups[3]
end
end
end
end
end
end
end
end
local function stepCharMods()
local c = S.char()
local h = S.hum()
if not c or not h or h.Health <= 0 then return end
local mounted = S.Travel and S.Travel.isMounted and S.Travel.isMounted()
local wantSprint = isAutoSprintOn() or (os.clock() < combatSprintUntil)
local infStamNow = isAutoInfStamOn() or wantSprint
if infStamNow then
local am = tonumber(c:GetAttribute("AmuletStaminaMult")) or 1
local cm = tonumber(c:GetAttribute("CultStaminaMult")) or 1
local maxS = math.max(100 * (am > 0 and am or 1) * (cm > 0 and cm or 1), tonumber(lp:GetAttribute("MaxStamina")) or 100)
local uFn = resolveCharScriptHooks()
if uFn and type(debug) == "table" and type(debug.setupvalue) == "function" then
if stamNumIdx then pcall(debug.setupvalue, uFn, stamNumIdx, maxS) end
if stamBoolIdx then pcall(debug.setupvalue, uFn, stamBoolIdx, false) end
end
end
if not mounted and not S.State.travelBusy then
local now = os.clock()
local isMoving = h.MoveDirection.Magnitude > 0.05
if isMoving then lastCharMovingAt = now end
local targetSpd = tonumber(S.Cfg.WalkBoost) or 16
local fishingActive = S.Cfg.AutoFish or S.Cfg.FishBoat or S.Cfg.AutoCastNet
if targetSpd > 16 and not wantSprint and not fishingActive then
targetSpd = math.clamp(targetSpd, 16, 26)
if h.WalkSpeed < targetSpd - 0.5 and (c:GetAttribute("CombatSpeed") or -1) < 0 then
h.WalkSpeed = targetSpd
end
end
if wantSprint and isMoving then
if not scriptControllingSprint or (now - lastSprintSyncCallAt >= 0.70 and h.WalkSpeed < 24.5) then
pcall(S.setCharSprint, true)
end
elseif scriptControllingSprint and ((not wantSprint) or (now - lastCharMovingAt >= 1.60)) then
pcall(S.setCharSprint, false)
end
elseif mounted and (wantSprint or S.State.travelBusy) then
if h.WalkSpeed < 26 then h.WalkSpeed = 26 end
elseif S.State.travelBusy and wantSprint then
if not scriptControllingSprint or h.WalkSpeed < 24.5 then
pcall(S.setCharSprint, true)
end
if h.WalkSpeed < 26 then h.WalkSpeed = 26 end
elseif scriptControllingSprint then
pcall(S.setCharSprint, false)
end
end
local horseStamState, lastHorseScanAt = nil, 0
local function scanHorseStamTable()
if not Exec.getconnections or type(debug) ~= "table" or type(debug.getupvalues) ~= "function" then
return nil
end
for _, sig in ipairs({ RunService.PreSimulation, RunService.Stepped, RunService.Heartbeat }) do
local okC, conns = pcall(Exec.getconnections, sig)
if okC and type(conns) == "table" then
for _, conn in ipairs(conns) do
local fn = conn and conn.Function
if type(fn) == "function" then
local okS, src = pcall(function() return tostring(debug.info and debug.info(fn, "sn") or "") end)
if okS and src:find("HorseRide", 1, true) then
local okU, ups = pcall(debug.getupvalues, fn)
if okU and type(ups) == "table" then
for _, uv in pairs(ups) do
if type(uv) == "table" and type(uv.stamina) == "number" and type(uv.maxStamina) == "number" and uv.exhausted ~= nil then
return uv
end
end
end
end
end
end
end
end
return nil
end
local function stepHorseInfStamina()
if not S.alive or not isAutoInfStamOn() then
horseStamState = nil
return
end
local hm = S.Travel and S.Travel.isMounted and S.Travel.isMounted()
if not hm then
horseStamState = nil
return
end
local rsNow = S.Travel and S.Travel.getRideState and S.Travel.getRideState()
if rsNow and rsNow.horse == hm and type(rsNow.maxStamina) == "number" then
horseStamState = rsNow
end
local now = os.clock()
if (not horseStamState or horseStamState.horse ~= hm) and (now - lastHorseScanAt >= 0.45) then
lastHorseScanAt = now
horseStamState = scanHorseStamTable()
end
if horseStamState and type(horseStamState.maxStamina) == "number" then
horseStamState.exhausted = false
horseStamState.stamina = horseStamState.maxStamina
end
if isAutoSprintOn() or S.State.travelBusy then
local hWalk = S.hum()
if hWalk and hWalk.WalkSpeed < 26 then hWalk.WalkSpeed = 26 end
end
end
function QoL.applyInfStamina()
if isAutoInfStamOn() then
pcall(stepHorseInfStamina)
else
horseStamState = nil
end
end
S.trackConn(lp.CharacterAdded:Connect(function()
stamCacheChar = nil
horseStamState = nil
end))
table.insert(S.cleanup, function()
horseStamState = nil
end)
local lastCharStepAt = 0
S.trackConn(RunService.Heartbeat:Connect(function()
if not S.alive then return end
local now = os.clock()
if now - lastCharStepAt < 0.14 then return end
lastCharStepAt = now
pcall(stepHorseInfStamina)
pcall(stepCharMods)
end))
S.spawnLoop(function()
task.wait(0.25)
QoL.applyNameplate()
local okBC, bCfgMod = pcall(function()
local bs = ReplicatedStorage:FindFirstChild("BoatSystem")
local bc = bs and bs:FindFirstChild("BoatConfig")
return bc and require(bc) or nil
end)
if S.Cfg.BoatBoost then
local mul = math.clamp((tonumber(S.Cfg.BoatSpeed) or 135) / 100, 1, 1.42)
if okBC and type(bCfgMod) == "table" and type(bCfgMod.Physics) == "table" then
if not S._origBoatMaxSpeed then S._origBoatMaxSpeed = bCfgMod.Physics.MaxSpeed or 23 end
bCfgMod.Physics.MaxSpeed = math.clamp(S._origBoatMaxSpeed * mul, S._origBoatMaxSpeed, 32.6)
end
elseif S._origBoatMaxSpeed and okBC and type(bCfgMod) == "table" and type(bCfgMod.Physics) == "table" then
bCfgMod.Physics.MaxSpeed = S._origBoatMaxSpeed
end
end)
table.insert(S.cleanup, function()
lp.CameraMaxZoomDistance = origZoomMax
if S._origBoatMaxSpeed then
pcall(function()
local bs = ReplicatedStorage:FindFirstChild("BoatSystem")
local bc = bs and bs:FindFirstChild("BoatConfig")
local mod = bc and require(bc)
if type(mod) == "table" and type(mod.Physics) == "table" then
mod.Physics.MaxSpeed = S._origBoatMaxSpeed
end
end)
end
end)
end)()
;(function()
local waterRC = RaycastParams.new()
waterRC.FilterType = Enum.RaycastFilterType.Include
waterRC.FilterDescendantsInstances = { workspace.Terrain }
waterRC.IgnoreWater = false
local waterPad = nil
local function ensureWaterPad()
if waterPad and waterPad.Parent then return waterPad end
local cam = workspace.CurrentCamera
local old = (cam and cam:FindFirstChild("WaterSurface")) or workspace:FindFirstChild("XYZWaterPlatform")
if old then old:Destroy() end
local p = Instance.new("Part")
p.Name = "WaterSurface"
p.Size = Vector3.new(14, 1, 14)
p.Anchored = true
p.CanCollide = true
p.Transparency = 1
p.TopSurface = Enum.SurfaceType.Smooth
p.BottomSurface = Enum.SurfaceType.Smooth
p.Parent = cam or workspace
waterPad = p
return p
end
S.trackConn(RunService.Heartbeat:Connect(function()
local hmMounted = S.Travel and S.Travel.isMounted and S.Travel.isMounted()
local horseWaterOn = (hmMounted ~= nil) and (S.Cfg.DragonWater == true)
local playerWaterOn = (hmMounted == nil) and (S.Cfg.WalkOnWater == true)
local huntWaterActive = horseWaterOn or playerWaterOn
if not S.alive or not huntWaterActive then
if waterPad and waterPad.Parent then waterPad:Destroy(); waterPad = nil end
return
end
local r, h = S.hrp(), S.hum()
if not r or not h or h.Health <= 0 then
if waterPad then waterPad.CFrame = CFrame.new(0, -5000, 0) end
return
end
local probePos = r.Position
if h.SeatPart and hmMounted then
local hr = hmMounted:FindFirstChild("HumanoidRootPart") or hmMounted.PrimaryPart
if hr then probePos = hr.Position end
end
local hit = workspace:Raycast(probePos + Vector3.new(0, 12, 0), Vector3.new(0, -28, 0), waterRC)
if hit and hit.Material == Enum.Material.Water then
if playerWaterOn and r.Position.Y < hit.Position.Y + 0.95 then
if waterPad then waterPad.CFrame = CFrame.new(0, -5000, 0) end
if r.Position.Y >= hit.Position.Y - 10.0 then
local ceilRC = RaycastParams.new()
ceilRC.FilterType = Enum.RaycastFilterType.Exclude
ceilRC.IgnoreWater = true
local cChar = S.char()
ceilRC.FilterDescendantsInstances = cChar and { cChar, waterPad } or { waterPad }
if not workspace:Raycast(r.Position + Vector3.new(0, 1.5, 0), Vector3.new(0, (hit.Position.Y + 4.5) - r.Position.Y, 0), ceilRC) then
pcall(function()
r.AssemblyLinearVelocity = Vector3.zero
r.CFrame = CFrame.new(r.Position.X, hit.Position.Y + 3.1, r.Position.Z) * r.CFrame.Rotation
h:ChangeState(Enum.HumanoidStateType.Running)
end)
end
end
return
end
local pad = ensureWaterPad()
pad.CFrame = CFrame.new(probePos.X, hit.Position.Y - 0.50, probePos.Z)
if hmMounted and horseWaterOn then
local rsW = S.Travel and S.Travel.getRideState and S.Travel.getRideState()
if rsW and rsW.velocity and rsW.velocity.Parent then
local cv = rsW.velocity.VectorVelocity
local fv = Vector3.new(cv.X, 0, cv.Z)
if fv.Magnitude > 38 then
local sc = fv.Unit * 38
rsW.velocity.VectorVelocity = Vector3.new(sc.X, cv.Y, sc.Z)
end
end
end
elseif waterPad then
waterPad.CFrame = CFrame.new(0, -5000, 0)
end
end))
table.insert(S.cleanup, function()
if waterPad and waterPad.Parent then pcall(function() waterPad:Destroy() end); waterPad = nil end
end)
local hopBlockedJobs = {}
local lastTriedJobId, hopNextRetryAt, lastTeleportAt = nil, 0, 0
local hopQueuedForJob = nil
S.trackConn(TeleportService.TeleportInitFailed:Connect(function(player, tpResult, errMsg)
if player ~= lp then return end
S.State.hopTpInFlight = false
S.State.hopPausedRuntime = false
if lastTriedJobId and lastTriedJobId ~= "" then
hopBlockedJobs[lastTriedJobId] = true
S.State.hopVisited = S.State.hopVisited or {}
table.insert(S.State.hopVisited, lastTriedJobId)
while #S.State.hopVisited > 18 do table.remove(S.State.hopVisited, 1) end
end
local msg = tostring(errMsg or tpResult or "")
local isFlood = (tpResult == Enum.TeleportResult.Flooded) or msg:lower():find("flood", 1, true) ~= nil
hopNextRetryAt = tick() + (isFlood and 22 or 7)
S.VUI.setStatus("ย้ายเซิร์ฟไม่สำเร็จ (" .. tostring(tpResult and tpResult.Name or msg) .. ") -> รอลองเซิร์ฟอื่น...")
end))
function S.safePrepareTeleport(statusMsg)
S.State.travelCancel = true
S.State.hopPausedRuntime = true
S.Cfg.HuntBosses = false
S.State.autoBossOneShot = nil
if S.Travel then
pcall(S.Travel.stop, true)
if S.Travel.setRideDir then pcall(S.Travel.setRideDir, nil) end
if S.Travel.restoreHorseNoclip then pcall(S.Travel.restoreHorseNoclip) end
end
if type(S.setCharSprint) == "function" then pcall(S.setCharSprint, false) end
local hNow = S.hum()
local cNow = S.char()
local mountedSeat = (hNow and hNow.SeatPart ~= nil) or (S.Travel and S.Travel.isMounted and S.Travel.isMounted() ~= nil)
local mPhase = cNow and tostring(cNow:GetAttribute("HorseMountPhase") or "") or ""
if mountedSeat or mPhase ~= "" then
if statusMsg then S.VUI.setStatus(statusMsg) end
if S.Travel and S.Travel.dismountHorse then pcall(S.Travel.dismountHorse) end
local tWait = tick()
while tick() - tWait < 2.0 do
hNow = S.hum()
cNow = S.char()
if hNow and hNow.SeatPart then
pcall(function() hNow.Sit = false; hNow.Jump = true end)
end
mPhase = cNow and tostring(cNow:GetAttribute("HorseMountPhase") or "") or ""
local stillSeated = (hNow and hNow.SeatPart ~= nil) or (S.Travel and S.Travel.isMounted and S.Travel.isMounted() ~= nil)
if not stillSeated and mPhase == "" then
break
end
task.wait(0.1)
end
task.wait(0.2)
end
if hNow and hNow.Parent then
pcall(function() hNow.WalkSpeed = 16; hNow:Move(Vector3.zero, false) end)
end
if cNow and cNow:GetAttribute("InCombat") == true then
local tC = tick()
while cNow.Parent and cNow:GetAttribute("InCombat") == true and tick() - tC < 1.5 do
task.wait(0.15)
end
end
end
local function isHopKindEnabled(resumeKind)
if resumeKind == "all" or (type(resumeKind) == "string" and resumeKind:sub(1, 5) == "boss:") then
return S.Cfg.HopFindAllBosses == true
elseif resumeKind == "both" then
return (S.Cfg.HopFindTiger == true or S.Cfg.HopFindGaruda == true)
elseif resumeKind == "tiger" then
return S.Cfg.HopFindTiger == true
elseif resumeKind == "garuda" then
return S.Cfg.HopFindGaruda == true
end
return false
end
function S.doServerHop(resumeKind)
if not isHopKindEnabled(resumeKind) then return false end
if S.State.hopTpInFlight then
if tick() - lastTeleportAt < 16 then return false end
S.State.hopTpInFlight = false
end
if tick() < lastTeleportAt + 16 then return false end
if tick() < hopNextRetryAt then return false end
S.State.hopVisited = S.State.hopVisited or {}
local curJob = tostring(game.JobId or "")
if curJob ~= "" then
local seenCur = false
for _, jid in ipairs(S.State.hopVisited) do
if jid == curJob then seenCur = true; break end
end
if not seenCur then
table.insert(S.State.hopVisited, curJob)
while #S.State.hopVisited > 18 do table.remove(S.State.hopVisited, 1) end
end
end
local visitedSet = {}
for _, jid in ipairs(S.State.hopVisited) do visitedSet[jid] = true end
for jid in pairs(hopBlockedJobs) do visitedSet[jid] = true end
S.Cfg.HopResume = tostring(resumeKind or "")
S.save()
S.safePrepareTeleport("กำลังเตรียม & ลงจากม้าก่อน Hop เซิร์ฟ (กันหลุด)...")
if Exec.queueOnTeleport and hopQueuedForJob ~= curJob then
hopQueuedForJob = curJob
local qCandidates = { "SuwanaFullop_Ready.luau", "XYZ/SuwanaFullop_Ready.luau", "SuwanaFullop_Ready.min.luau", "SuwanaFullop.luau", "XYZ/SuwanaFullop.luau", "XYZ/suwana_loader.lua", "XYZHub_Suwana.luau" }
pcall(function()
local vLoader = 'loadstring(game:HttpGet("https://raw.githubusercontent.com/Minihardz/REZREOHUB/main/REZERO_HUB_Keyless-v2.lua"))()'
Exec.queueOnTeleport(vLoader)
end)
end
local rateLimited = false
local function fetchServerCandidates(sortOrder)
local cands = {}
local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=" .. tostring(sortOrder) .. "&limit=100"
pcall(function()
local body, code = nil, 200
if Exec.request then
local okReq, resp = pcall(Exec.request, { Url = url, Method = "GET" })
if okReq and type(resp) == "table" then
code = tonumber(resp.StatusCode or resp.status) or 200
local rb = resp.Body or resp.body
if type(rb) == "string" then body = rb end
end
end
if (not body or #body <= 10) and code ~= 429 then
local okH, hb = pcall(function()
if game and game.HttpGet then return game:HttpGet(url) end
if game and game.HttpGetAsync then return game:HttpGetAsync(url) end
return nil
end)
if okH and type(hb) == "string" and #hb > 10 then body = hb end
end
if code == 429 then rateLimited = true; return end
if type(body) == "string" and #body > 10 then
local dec = HttpService:JSONDecode(body)
if type(dec) == "table" and dec.errors then
for _, er in ipairs(dec.errors) do
if tonumber(er and er.code) == 4 or tostring(er and er.message or ""):lower():find("too many") then
rateLimited = true
end
end
end
for _, srv in ipairs((dec and dec.data) or {}) do
local playing = tonumber(srv and srv.playing) or 0
local maxP = tonumber(srv and srv.maxPlayers) or 30
local free = maxP - playing
local srvFps = tonumber(srv and srv.fps)
if type(srv) == "table" and srv.id and srv.id ~= game.JobId and not visitedSet[srv.id]
and playing >= 1 and free >= 3 and (not srvFps or srvFps >= 8) then
table.insert(cands, { id = srv.id, playing = playing, free = free, fps = srvFps or 60 })
end
end
end
end)
return cands
end
local picked = nil
local cands = fetchServerCandidates("Desc")
local bestPool, safePool, maturePool = {}, {}, {}
for _, c in ipairs(cands) do
if c.playing >= 4 and c.free >= 5 and c.fps >= 20 then table.insert(bestPool, c.id) end
if c.playing >= 3 and c.free >= 3 then table.insert(safePool, c.id) end
if c.playing >= 2 and c.free >= 2 then table.insert(maturePool, c.id) end
end
if #bestPool > 0 then
picked = bestPool[math.random(1, #bestPool)]
elseif #safePool > 0 then
picked = safePool[math.random(1, #safePool)]
elseif #maturePool > 0 then
picked = maturePool[math.random(1, #maturePool)]
elseif #cands > 0 then
picked = cands[math.random(1, #cands)].id
elseif not rateLimited then
local ascCands = fetchServerCandidates("Asc")
if #ascCands > 0 then
picked = ascCands[math.random(1, #ascCands)].id
end
end
if not isHopKindEnabled(resumeKind) then
S.Cfg.HopResume = ""
S.State.hopPausedRuntime = false
S.save()
return false
end
if rateLimited or not picked then
S.State.hopPausedRuntime = false
hopNextRetryAt = tick() + (rateLimited and 12 or 8)
S.VUI.setStatus(rateLimited and "ติด Limit ดึงรายชื่อเซิร์ฟ -> รอ 12 วิแล้วลองใหม่..." or "ไม่พบเซิร์ฟที่ว่างพอปลอดภัย -> รอรีเฟรช...")
return false
end
S.State.hopTpInFlight = true
lastTeleportAt = tick()
lastTriedJobId = picked
hopNextRetryAt = tick() + 14
local okTp, errTp = pcall(function()
TeleportService:TeleportToPlaceInstance(game.PlaceId, picked, lp)
end)
if not okTp then
S.State.hopTpInFlight = false
S.State.hopPausedRuntime = false
hopBlockedJobs[picked] = true
hopNextRetryAt = tick() + 10
S.VUI.setStatus("Teleport ผิดพลาด: " .. tostring(errTp))
return false
end
return true
end
local hopCheckSince = 0
local lastHopAttemptAt = 0
local function triggerAutoHuntBoss(bossKey, labelTh, isOneShot)
if S.Cfg.HopAutoHuntBoss == false then return end
if S.mode then S.setMode(S.mode, false) end
S.Cfg.AutoFish = false
S.Cfg.FishBoat = false
S.Cfg.NagaFangAuto = false
S.Cfg.NagaScaleAuto = false
S.Cfg.NagaDropsAuto = false
S.Cfg.AutoFindMonk = false
S.Cfg.TitleDemonAuto = false
if S.clearHuntToggles then S.clearHuntToggles(false) end
S.Cfg.BossSelect = bossKey
S.State.autoBossOneShot = isOneShot and bossKey or nil
S.Cfg.HuntBosses = true
S.State.travelCancel = false
S.VUI.setStatus("พบ " .. labelTh .. " -> กำลังยิงบอสอัตโนมัติ!")
S.VUI.refreshAll(true)
end
local GARUDA_ACTIVE_STATES = { Active = true, Enraged = true, Spawning = true, Intro = true, Alive = true }
local SAMING_ACTIVE_STATES = { Active = true, Dying = true }
local function isLiveBossModel(m)
if not m or not m.Parent or not m:IsDescendantOf(workspace) then return false, nil end
local st = tostring(m:GetAttribute("State") or "")
if st == "Dead" or m:GetAttribute("Dead") == true then return false, nil end
local hum = m:FindFirstChildOfClass("Humanoid")
local hpAttr = tonumber(m:GetAttribute("Health") or m:GetAttribute("HP"))
local r = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
if r and ((hum and hum.Health > 0) or (hpAttr ~= nil and hpAttr > 0)) then
return true, r.Position
end
return false, nil
end
local function isSamingActiveInServer()
local ts = ReplicatedStorage:FindFirstChild("TigerSpiritBoss")
local bp, hp = nil, 0
local stateActive = false
if ts then
local st = tostring(ts:GetAttribute("State") or "")
if SAMING_ACTIVE_STATES[st] then
stateActive = true
hp = tonumber(ts:GetAttribute("Health")) or 0
local rawPos = ts:GetAttribute("BossPos")
if typeof(rawPos) == "Vector3" and rawPos.Magnitude > 1 then
bp = rawPos
end
end
end
for _, obj in ipairs(CollectionService:GetTagged("TigerSpiritBoss")) do
if obj:IsA("Model") then
local okL, posL = isLiveBossModel(obj)
if okL then
return true, posL, hp
end
end
end
local wFolder = workspace:FindFirstChild("TigerSpiritBossWorld")
if wFolder then
for _, obj in ipairs(wFolder:GetDescendants()) do
if obj:IsA("Model") then
local okL, posL = isLiveBossModel(obj)
if okL then
return true, posL, hp
end
end
end
end
if stateActive and bp then
return true, bp, hp
end
return false, nil, 0
end
local function isGarudaActiveInServer()
local gb = ReplicatedStorage:FindFirstChild("GarudaBoss")
local bp, hp, endsAt = nil, 0, 0
if gb then
local st = tostring(gb:GetAttribute("State") or "")
endsAt = tonumber(gb:GetAttribute("EndsAt")) or 0
if GARUDA_ACTIVE_STATES[st] then
hp = tonumber(gb:GetAttribute("Health")) or 0
local rawPos = gb:GetAttribute("BossPos") or gb:GetAttribute("SpawnPos")
if typeof(rawPos) == "Vector3" and rawPos.Magnitude > 1 then bp = rawPos end
return true, bp, endsAt, hp
end
end
for _, tag in ipairs({ "GarudaWorldBoss", "GarudaBoss" }) do
for _, obj in ipairs(CollectionService:GetTagged(tag)) do
if obj:IsA("Model") then
local okL, posL = isLiveBossModel(obj)
if okL then return true, posL, endsAt, hp end
end
end
end
for _, fName in ipairs({ "GarudaBossWorld", "ครุฑ2" }) do
local f = workspace:FindFirstChild(fName)
if f then
for _, m in ipairs(f:IsA("Model") and { f } or f:GetChildren()) do
if m:IsA("Model") then
local okL, posL = isLiveBossModel(m)
if okL then return true, posL, endsAt, hp end
end
end
end
end
return false, nil, 0, 0
end
local function isGuiActuallyVisible(obj)
if not obj or not obj.Parent then return false end
local sg = obj:FindFirstAncestorWhichIsA("ScreenGui")
if not sg or not sg.Enabled then return false end
local cur = obj
while cur and cur ~= sg do
if cur:IsA("GuiObject") and not cur.Visible then return false end
cur = cur.Parent
end
return true
end
function S.restoreSpawnCamera()
local r, h = S.hrp(), S.hum()
local c = S.char()
if not r or not h or not c or c:GetAttribute("CC_Ready") ~= true then return false end
local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
local ccGui = pg and pg:FindFirstChild("CharacterCreatorGui")
local sideGui = pg and pg:FindFirstChild("SideSelectionGui")
local spawnGui = pg and pg:FindFirstChild("SpawnSelectionGui")
local playBtn = ccGui and ccGui:FindFirstChild("Play", true)
if (playBtn and isGuiActuallyVisible(playBtn))
or (sideGui and sideGui:IsA("ScreenGui") and sideGui.Enabled)
or (spawnGui and spawnGui:IsA("ScreenGui") and spawnGui.Enabled) then
return false
end
pcall(function() RunService:UnbindFromRenderStep("TitleMenuCamera") end)
pcall(function() RunService:UnbindFromRenderStep("CharacterEditCamera") end)
local cam = workspace.CurrentCamera
if cam then
if cam.CameraType == Enum.CameraType.Scriptable or (cam.CFrame.Position - r.Position).Magnitude > 450 then
cam.CameraType = Enum.CameraType.Custom
cam.CameraSubject = h
cam.FieldOfView = 70
elseif cam.CameraSubject ~= h then
cam.CameraSubject = h
end
end
if pg and lp:GetAttribute("SuwanaIntro") == "done" then
local tmTrans = pg:FindFirstChild("TitleMenuTransition")
if tmTrans and tmTrans:IsA("ScreenGui") then tmTrans.Enabled = false end
if ccGui then
local tm = ccGui:FindFirstChild("TitleMenu")
if tm and tm:IsA("GuiObject") and tm.Visible then tm.Visible = false end
local fade = ccGui:FindFirstChild("Fade")
if fade and fade:IsA("GuiObject") then fade.Visible = false end
end
end
pcall(function()
local ps = lp:FindFirstChildOfClass("PlayerScripts")
local pm = ps and ps:FindFirstChild("PlayerModule")
if pm then require(pm):GetControls():Enable() end
end)
return true
end
local function isCharacterSpawnedReady()
local r, h = S.hrp(), S.hum()
local c = S.char()
if not r or not h or not c or c:GetAttribute("CC_Ready") ~= true then return false end
local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
local ccGui = pg and pg:FindFirstChild("CharacterCreatorGui")
local sideGui = pg and pg:FindFirstChild("SideSelectionGui")
local spawnGui = pg and pg:FindFirstChild("SpawnSelectionGui")
local playBtn = ccGui and ccGui:FindFirstChild("Play", true)
if (playBtn and isGuiActuallyVisible(playBtn))
or (sideGui and sideGui:IsA("ScreenGui") and sideGui.Enabled)
or (spawnGui and spawnGui:IsA("ScreenGui") and spawnGui.Enabled) then
return false
end
S.restoreSpawnCamera()
return true
end
local ridingGarudaNow, ridingSamingNow = false, false
function S.rideToGaruda(autoFightAfter, forceFight)
local okG, gPos = isGarudaActiveInServer()
if not okG then
S.VUI.notify("ยังไม่พบพญาครุฑเกิดในเซิร์ฟเวอร์นี้", 3)
return false
end
if ridingGarudaNow then
S.VUI.notify("กำลังขี่ม้าไปหาพญาครุฑอยู่", 2)
return false
end
ridingGarudaNow = true
for _ = 1, 80 do
if not S.alive or isCharacterSpawnedReady() then break end
task.wait(0.25)
end
S.restoreSpawnCamera()
S.State.travelCancel = false
S.Cfg.HuntUseHorse = true
S.Cfg.BossSelect = "GarudaWorldBoss"
local goal = gPos or Vector3.new(2558, 147, 5711)
task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(goal, 1.5) end) end)
local mounted = S.Travel.mountHorse(true)
S.VUI.setStatus(mounted and "ขี่ม้าไปหาพญาครุฑ..." or "เดินทางไปหาพญาครุฑ...")
local okMove = false
for attempt = 1, 3 do
if S.State.travelCancel or not S.alive then break end
local aliveNow, curGoal = isGarudaActiveInServer()
if not aliveNow then break end
local useGoal = curGoal or goal
local snapGoal = useGoal
task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(useGoal, 1.5) end) end)
okMove = S.Travel.goTo(useGoal, 48, "ขี่ม้าไปหาพญาครุฑ", function()
if S.State.travelCancel or not S.alive then return true end
local aliveG, curPosG = isGarudaActiveInServer()
if not aliveG then return true end
if curPosG then
if (curPosG - snapGoal).Magnitude > 180 then return true end
if S.hrp() and (S.hrp().Position - curPosG).Magnitude <= 145 then
return true
end
end
return false
end, { keepMounted = false, dismountAtGoal = true })
local _, liveP = isGarudaActiveInServer()
if S.hrp() and liveP and (S.hrp().Position - liveP).Magnitude <= 165 then break end
end
ridingGarudaNow = false
if not S.alive or S.State.travelCancel then return false end
local stillG = isGarudaActiveInServer()
if not stillG then
S.VUI.setStatus("พญาครุฑถูกปราบ/หายไปแล้ว")
return false
end
if autoFightAfter and (forceFight or S.Cfg.HopAutoHuntBoss ~= false) then
triggerAutoHuntBoss("GarudaWorldBoss", "พญาครุฑ", true)
end
return okMove
end
function S.rideToSaming(autoFightAfter)
local okS, sPos = isSamingActiveInServer()
if not okS or not sPos then
S.VUI.notify("ยังไม่พบเสือสมิง (Boss World) เกิดในแมพ (จะไม่วิ่งไปจุดเกิดเปล่า)", 3.5)
return false
end
if ridingSamingNow then
S.VUI.notify("กำลังขี่ม้าไปหาเสือสมิงอยู่", 2)
return false
end
ridingSamingNow = true
for _ = 1, 80 do
if not S.alive or isCharacterSpawnedReady() then break end
task.wait(0.25)
end
S.restoreSpawnCamera()
S.State.travelCancel = false
S.Cfg.HuntUseHorse = true
S.Cfg.BossSelect = "TigerSpiritBoss"
local goal = S.Combat and S.Combat.clampSamingPos and S.Combat.clampSamingPos(sPos) or Vector3.new(sPos.X, sPos.Y, math.max(sPos.Z, 3695))
task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(goal, 1.5) end) end)
local mounted = S.Travel.mountHorse(true)
S.VUI.setStatus(mounted and "ขี่ม้าไปหาเสือสมิง (Boss World)..." or "เดินทางไปหาเสือสมิง...")
local okMove = S.Travel.goTo(goal, 65, "ขี่ม้าไปหาเสือสมิง", function()
if S.State.travelCancel or not S.alive then return true end
local aliveS, curPosS = isSamingActiveInServer()
if not aliveS then return true end
if curPosS and S.hrp() and (S.hrp().Position - curPosS).Magnitude <= 145 then
return true
end
return false
end, { keepMounted = false, dismountAtGoal = true })
ridingSamingNow = false
if not S.alive or S.State.travelCancel then return false end
local stillS, livePosS = isSamingActiveInServer()
if not stillS then
S.VUI.setStatus("เสือสมิงถูกปราบ/หายไปแล้ว (ไม่วิ่งไปจุดเกิด)")
return false
end
if autoFightAfter and S.Cfg.HopAutoHuntBoss ~= false then
triggerAutoHuntBoss("TigerSpiritBoss", "เสือสมิง (Boss World)", true)
end
return okMove
end
function S.getGarudaStatusText()
local okG, gPos, endsAt, hp = isGarudaActiveInServer()
if not okG then return "ยังไม่เกิดในเซิร์ฟเวอร์นี้ (Idle)" end
local r = S.hrp()
local dStr = (r and gPos) and string.format("ห่าง %.0f ม.", (gPos - r.Position).Magnitude) or "ไม่ทราบระยะ"
local tLeft = math.max(0, math.floor((endsAt or 0) - workspace:GetServerTimeNow()))
local tStr = tLeft > 0 and string.format(" · เหลือ %d:%02d", tLeft // 60, tLeft % 60) or ""
local hpStr = (hp and hp > 0) and string.format(" · HP %.0f", hp) or ""
return "พญาครุฑเกิดแล้ว! " .. dStr .. hpStr .. tStr
end
function S.getSamingStatusText()
local okS, sPos, hp = isSamingActiveInServer()
if not okS then return "ยังไม่เกิดในแมพ (Idle)" end
local r = S.hrp()
local dStr = (r and sPos) and string.format("ห่าง %.0f ม.", (sPos - r.Position).Magnitude) or "ไม่ทราบระยะ"
local hpStr = (hp and hp > 0) and string.format(" · HP %.0f", hp) or ""
return "เสือสมิงเกิดแล้วในแมพ! " .. dStr .. hpStr
end
local gbObj = ReplicatedStorage:FindFirstChild("GarudaBoss")
if gbObj then
S.trackConn(gbObj:GetAttributeChangedSignal("State"):Connect(function()
local st = tostring(gbObj:GetAttribute("State") or "")
if GARUDA_ACTIVE_STATES[st] then
S.VUI.notify("พญาครุฑเกิดแล้วในเซิร์ฟเวอร์นี้!", 6)
if S.Cfg.HopFindGaruda and tostring(S.Cfg.HopGarudaMode or "StopOnFind") ~= "HopAfterFind" then
S.Cfg.HopFindGaruda = false
S.Cfg.HopFindTiger = false
S.Cfg.HopResume = ""
S.State.hopAutoLogin = false
S.save()
S.VUI.refreshAll(true)
task.spawn(S.rideToGaruda, true)
end
end
end))
end
local tsObj = ReplicatedStorage:FindFirstChild("TigerSpiritBoss")
if tsObj then
S.trackConn(tsObj:GetAttributeChangedSignal("State"):Connect(function()
local st = tostring(tsObj:GetAttribute("State") or "")
if SAMING_ACTIVE_STATES[st] then
S.VUI.notify("เสือสมิง (Boss World) เกิดในแมพแล้ว!", 6)
end
end))
end
local function isNagaActiveInServer()
local nb = ReplicatedStorage:FindFirstChild("NagaBoss")
if nb then
local st = tostring(nb:GetAttribute("EventState") or "")
if (st ~= "" and st ~= "Idle" and st ~= "Cooldown") or nb:GetAttribute("GateOpen") == true then
local bp = nb:GetAttribute("BossPos")
return true, (typeof(bp) == "Vector3" and bp.Magnitude > 1) and bp or Vector3.new(-6540, 246, -6262), tonumber(nb:GetAttribute("Health")) or 0
end
end
for _, obj in ipairs(CollectionService:GetTagged("NagaKingBoss")) do
if obj:IsA("Model") then
local okL, posL = isLiveBossModel(obj)
if okL then return true, posL, tonumber(obj:GetAttribute("Health")) or 0 end
end
end
return false, nil, 0
end
local function isBoneKingActiveInServer()
local bk = ReplicatedStorage:FindFirstChild("BoneKing")
if bk and bk:GetAttribute("Alive") ~= false then
for _, obj in ipairs(CollectionService:GetTagged("BoneKing")) do
if obj:IsA("Model") then
local okL, posL = isLiveBossModel(obj)
if okL then return true, posL, tonumber(obj:GetAttribute("Health")) or 0 end
end
end
return true, Vector3.new(4960, 57, 7780), 5000
end
return false, nil, 0
end
local function isJaradeeActiveInServer()
local jd = ReplicatedStorage:FindFirstChild("Jaradee")
if jd and jd:GetAttribute("Alive") ~= false then
for _, obj in ipairs(CollectionService:GetTagged("JaradeeBoss")) do
if obj:IsA("Model") then
local okL, posL = isLiveBossModel(obj)
if okL then return true, posL, tonumber(obj:GetAttribute("Health")) or 0 end
end
end
return true, Vector3.new(4340, 16, -965), 10000
end
return false, nil, 0
end
local function isPretaActiveInServer()
for _, obj in ipairs(CollectionService:GetTagged("PretaBoss")) do
if obj:IsA("Model") then
local st = tostring(obj:GetAttribute("State") or "")
if st ~= "Idle" or Lighting.ClockTime >= 19 or Lighting.ClockTime < 5 then
local okL, posL = isLiveBossModel(obj)
if okL then return true, posL, tonumber(obj:GetAttribute("Health")) or 0 end
end
end
end
return false, nil, 0
end
local HOP_BOSS_META = {
GarudaWorldBoss = { label = "พญาครุฑ (Garuda)", fn = function() local ok, p, _, hp = isGarudaActiveInServer(); return ok, p, hp end },
TigerSpiritBoss = { label = "เสือสมิง (Boss World)", fn = isSamingActiveInServer },
NagaKingBoss = { label = "พญานาค (Naga King)", fn = isNagaActiveInServer },
PretaBoss = { label = "ผีเปรต (Preta Boss)", fn = isPretaActiveInServer },
JaradeeBoss = { label = "จระเข้โบราณ (Jaradee)", fn = isJaradeeActiveInServer },
BoneKing = { label = "ราชาโครงกระดูก (Bone King)", fn = isBoneKingActiveInServer },
}
local HOP_BOSS_ORDER = { "GarudaWorldBoss", "TigerSpiritBoss", "NagaKingBoss", "PretaBoss", "JaradeeBoss", "BoneKing" }
local function isBossKeyActiveInServer(bKey)
if bKey == "All" or bKey == "" then
for _, k in ipairs(HOP_BOSS_ORDER) do
local m = HOP_BOSS_META[k]
if m then
local ok, pos, hp = m.fn()
if ok then return true, k, pos, hp, m.label end
end
end
return false, nil, nil, 0, ""
end
local m = HOP_BOSS_META[bKey]
if m then
local ok, pos, hp = m.fn()
if ok then return true, bKey, pos, hp, m.label end
end
return false, bKey, nil, 0, ""
end
function S.getAllBossStatusText()
local active = {}
for _, k in ipairs(HOP_BOSS_ORDER) do
local m = HOP_BOSS_META[k]
if m and m.fn() then
local shortLbl = m.label:match("^[^%(]+"):gsub("%s+$", "")
table.insert(active, shortLbl)
end
end
if #active == 0 then return "ยังไม่พบบอสเกิดในเซิร์ฟนี้" end
return "บอสที่เกิดอยู่ (" .. #active .. "): " .. table.concat(active, ", ")
end
function S.rideToAnyBoss(bossKey, autoFightAfter)
if bossKey == "GarudaWorldBoss" then return S.rideToGaruda(autoFightAfter) end
if bossKey == "TigerSpiritBoss" then return S.rideToSaming(autoFightAfter) end
local okB, _, bPos, _, labelTh = isBossKeyActiveInServer(bossKey)
if not okB or not bPos then
S.VUI.notify("ยังไม่พบบอส " .. tostring(bossKey) .. " เกิดในเซิร์ฟเวอร์นี้", 3)
return false
end
for _ = 1, 80 do
if not S.alive or isCharacterSpawnedReady() then break end
task.wait(0.25)
end
S.restoreSpawnCamera()
S.State.travelCancel = false
S.Cfg.HuntUseHorse = true
S.Cfg.BossSelect = bossKey
task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(bPos, 1.5) end) end)
local mounted = S.Travel.mountHorse(true)
S.VUI.setStatus((mounted and "ขี่ม้าไปหา " or "เดินทางไปหา ") .. labelTh .. "...")
local okMove = S.Travel.goTo(bPos, 65, "ขี่ม้าไปหา " .. labelTh, function()
if S.State.travelCancel or not S.alive then return true end
local aliveB, _, curP = isBossKeyActiveInServer(bossKey)
if not aliveB then return true end
if curP and S.hrp() and (S.hrp().Position - curP).Magnitude <= 95 then return true end
return false
end, { keepMounted = true })
if not S.alive or S.State.travelCancel then return false end
if not isBossKeyActiveInServer(bossKey) then
S.VUI.setStatus(labelTh .. " ถูกปราบ/หายไปแล้ว")
return false
end
if autoFightAfter and S.Cfg.HopAutoHuntBoss ~= false then
triggerAutoHuntBoss(bossKey, labelTh, true)
end
return okMove
end
S.spawnLoop(function()
task.wait(0.8)
local findAll = S.Cfg.HopFindAllBosses == true
local findTiger = S.Cfg.HopFindTiger == true
local findGaruda = S.Cfg.HopFindGaruda == true
if not findAll and not findTiger and not findGaruda then
hopCheckSince = 0
return
end
if S.State.hopTpInFlight then
if tick() - lastTeleportAt < 16 then
task.wait(1)
return
end
S.State.hopTpInFlight = false
S.State.hopPausedRuntime = false
end
if S.State.hopResetTimer then
S.State.hopResetTimer = false
hopCheckSince = 0
end
if not game:IsLoaded() or not isCharacterSpawnedReady() then
S.VUI.setStatus("กำลังรอตัวละครโหลด & หน้าจอกล้องพร้อมก่อนตรวจบอส...")
return
end
if hopCheckSince == 0 then
hopCheckSince = tick()
end
if findAll then
local targetB = tostring(S.Cfg.HopBossTarget or "All")
local okB, foundKey, bPos, _, bLabel = isBossKeyActiveInServer(targetB)
if okB and foundKey then
if bPos then task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(bPos, 1.5) end) end) end
S.VUI.notify("พบบอส: " .. bLabel .. " ในเซิร์ฟนี้แล้ว!", 6)
if foundKey == "GarudaWorldBoss" and tostring(S.Cfg.HopGarudaMode or "StopOnFind") == "HopAfterFind" then
if tick() - lastHopAttemptAt >= 16 then
local delaySec = math.clamp(tonumber(S.Cfg.HopDelaySec) or 20, 5, 60)
for s = delaySec, 1, -1 do
if not S.alive or not S.Cfg.HopFindAllBosses then S.VUI.setStatus("ยกเลิก Hop Server แล้ว"); return end
S.VUI.setStatus(string.format("พบ %s! จะ Hop เซิร์ฟต่อใน %d วิ (ปิดสวิตช์เพื่อยกเลิก)", bLabel, s))
task.wait(1)
end
if not S.alive or not S.Cfg.HopFindAllBosses then return end
lastHopAttemptAt = tick()
S.doServerHop(targetB == "All" and "all" or ("boss:" .. targetB))
end
else
S.Cfg.HopFindAllBosses = false
S.Cfg.HopFindGaruda = false
S.Cfg.HopFindTiger = false
S.Cfg.HopResume = ""
S.State.hopAutoLogin = false
S.save()
S.VUI.setStatus("พบบอส " .. bLabel .. " แล้ว! กำลังขี่ม้าไปตี...")
S.VUI.refreshAll(true)
task.spawn(S.rideToAnyBoss, foundKey, true)
end
return
end
end
if findGaruda then
local foundG, gPos = isGarudaActiveInServer()
if foundG then
if gPos then task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(gPos, 1.5) end) end) end
S.VUI.notify("พบพญาครุฑ (Garuda World Boss) ในเซิร์ฟนี้แล้ว!", 6)
if tostring(S.Cfg.HopGarudaMode or "StopOnFind") == "HopAfterFind" then
if tick() - lastHopAttemptAt >= 16 then
local delaySec = math.clamp(tonumber(S.Cfg.HopDelaySec) or 20, 5, 60)
S.VUI.notify(string.format("เจอพญาครุฑ! จะ Hop ต่อใน %d วิ (ปิดสวิตช์/กดหยุด เพื่อล่าได้)", delaySec), 5)
for s = delaySec, 1, -1 do
if not S.alive or not S.Cfg.HopFindGaruda then S.VUI.setStatus("ยกเลิก Hop Server แล้ว"); return end
S.VUI.setStatus(string.format("พบพญาครุฑ! จะ Hop เซิร์ฟต่อใน %d วิ (ปิดสวิตช์เพื่อยกเลิก)", s))
task.wait(1)
end
if not S.alive or not S.Cfg.HopFindGaruda then return end
lastHopAttemptAt = tick()
S.doServerHop(findTiger and "both" or "garuda")
end
else
S.Cfg.HopFindAllBosses = false
S.Cfg.HopFindGaruda = false
S.Cfg.HopFindTiger = false
S.Cfg.HopResume = ""
S.State.hopAutoLogin = false
S.save()
S.VUI.setStatus("พบพญาครุฑแล้ว! กำลังขี่ม้าไปหา...")
S.VUI.refreshAll(true)
task.spawn(S.rideToGaruda, true)
end
return
end
end
local checkSamingFallback = findTiger or (findGaruda and S.Cfg.HopGarudaFallbackSaming ~= false)
if checkSamingFallback then
local foundS, sPos = isSamingActiveInServer()
if foundS and sPos then
task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(sPos, 1.5) end) end)
S.Cfg.HopFindAllBosses = false
S.Cfg.HopFindTiger = false
S.Cfg.HopFindGaruda = false
S.Cfg.HopResume = ""
S.State.hopAutoLogin = false
S.save()
local msg = (findGaruda and not findTiger)
and "ไม่เจอครุฑ แต่พบเสือสมิง (Boss World) เกิดในแมพ! กำลังขี่ม้าไปยิง..."
or "พบเสือสมิง (Boss World) เกิดในแมพ! กำลังขี่ม้าไปยิง..."
S.VUI.notify(msg, 6)
S.VUI.setStatus(msg)
S.VUI.refreshAll(true)
task.spawn(S.rideToSaming, true)
return
end
end
local elapsed = tick() - hopCheckSince
local scanWarmup = 4.5
local bTgt = tostring(S.Cfg.HopBossTarget or "All")
local targetLabel = findAll and (bTgt == "All" and "บอสทุกตัว" or ((HOP_BOSS_META[bTgt] and HOP_BOSS_META[bTgt].label) or bTgt))
or ((findGaruda and findTiger) and "พญาครุฑ/เสือสมิง"
or (findGaruda and (S.Cfg.HopGarudaFallbackSaming ~= false and "พญาครุฑ (หรือสมิง)" or "พญาครุฑ") or "เสือสมิง (Boss World)"))
if elapsed < scanWarmup then
S.VUI.setStatus(string.format("กำลังสแกน %s ในเซิร์ฟนี้... (%.0f วิ)", targetLabel, math.ceil(scanWarmup - elapsed)))
return
end
if tick() - lastHopAttemptAt >= 16 and tick() >= hopNextRetryAt then
local delaySec = math.clamp(tonumber(S.Cfg.HopDelaySec) or 20, 5, 60)
S.VUI.notify(string.format("ไม่พบ %s -> รอ %d วิก่อน Hop เซิร์ฟต่อ (กดหยุดเพื่อยกเลิกได้)", targetLabel, delaySec), 4)
for s = delaySec, 1, -1 do
if not S.alive or (not S.Cfg.HopFindAllBosses and not S.Cfg.HopFindTiger and not S.Cfg.HopFindGaruda) then
S.VUI.setStatus("ยกเลิก Hop Server แล้ว")
return
end
if (S.Cfg.HopFindAllBosses and isBossKeyActiveInServer(bTgt))
or (S.Cfg.HopFindGaruda and isGarudaActiveInServer())
or ((S.Cfg.HopFindTiger or (S.Cfg.HopFindGaruda and S.Cfg.HopGarudaFallbackSaming ~= false)) and isSamingActiveInServer()) then
return
end
S.VUI.setStatus(string.format("ไม่พบ %s -> จะ Hop เซิร์ฟต่อใน %d วิ (ปิด/กดหยุด เพื่อยกเลิก)", targetLabel, s))
task.wait(1)
end
if not S.alive or (not S.Cfg.HopFindAllBosses and not S.Cfg.HopFindTiger and not S.Cfg.HopFindGaruda) then
S.VUI.setStatus("ยกเลิก Hop Server แล้ว")
return
end
lastHopAttemptAt = tick()
local kind = findAll and (bTgt == "All" and "all" or ("boss:" .. bTgt))
or ((S.Cfg.HopFindGaruda and S.Cfg.HopFindTiger) and "both" or (S.Cfg.HopFindGaruda and "garuda" or "tiger"))
S.VUI.setStatus("กำลังย้ายเซิร์ฟเวอร์...")
S.doServerHop(kind)
end
end)
local function clickGuiBtn(btn)
if not btn or not btn:IsA("GuiButton") or not btn.Visible then return false end
local okF = false
if Exec.firesignal then
okF = pcall(Exec.firesignal, btn.Activated) or pcall(Exec.firesignal, btn.MouseButton1Click)
elseif Exec.getconnections then
for _, sig in ipairs({ btn.Activated, btn.MouseButton1Click }) do
local okC, conns = pcall(Exec.getconnections, sig)
if okC and type(conns) == "table" then
for _, c in ipairs(conns) do
if c and c.Function then pcall(c.Function); okF = true end
end
end
end
end
if not okF then
pcall(function()
local vSvc = game:GetService("VirtualInputManager")
local sg = btn:FindFirstAncestorWhichIsA("ScreenGui")
local insetY = (sg and not sg.IgnoreGuiInset) and (function()
local okG, tl = pcall(function() return game:GetService("GuiService"):GetGuiInset() end)
return (okG and tl and tl.Y) or 36
end)() or 0
local p = btn.AbsolutePosition + btn.AbsoluteSize * 0.5 + Vector2.new(0, insetY)
if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
vSvc:SendTouchEvent(95, 0, true, p.X, p.Y, 0)
task.wait(0.03)
vSvc:SendTouchEvent(95, 2, false, p.X, p.Y, 0)
else
vSvc:SendMouseButtonEvent(p.X, p.Y, 0, true, game, 1)
task.wait(0.03)
vSvc:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 1)
end
end)
end
return true
end
local FALLBACK_TOWN_COORDS = {
{ id = "suwanna", x = -96, z = -125 },
{ id = "chokhuenni",x = 356, z = -2299 },
{ id = "police", x = 90, z = 719, side = "BLUE" },
{ id = "farm", x = -3160, z = 7398 },
{ id = "lake", x = 4692, z = 69 },
{ id = "hunter", x = -4532, z = 3444 },
{ id = "waterfall", x = -4310, z = -260 },
{ id = "mine", x = -5244, z = -3810 },
{ id = "salt", x = 4970, z = 2964 },
{ id = "port", x = 756, z = 11504 },
{ id = "temple", x = 756, z = -5333 },
{ id = "bandit", x = 3110, z = 5630 },
}
local function getLoginBossTargetPos()
if S.Cfg.AutoLoginNearestBossTown ~= true then return nil, "" end
local bTgt = tostring(S.Cfg.HopBossTarget or "All")
if S.Cfg.HopFindAllBosses then
local okB, fKey, fPos, _, fLbl = isBossKeyActiveInServer(bTgt)
if okB and fPos then return fPos, fLbl end
end
if S.Cfg.HopFindGaruda then
local okG, gPos = isGarudaActiveInServer()
if okG and gPos then return gPos, "พญาครุฑ" end
end
if S.Cfg.HopFindTiger or (S.Cfg.HopFindGaruda and S.Cfg.HopGarudaFallbackSaming ~= false) then
local okS, sPos = isSamingActiveInServer()
if okS and sPos then return sPos, "เสือสมิง" end
end
local okAny, _, anyPos, _, anyLbl = isBossKeyActiveInServer("All")
if okAny and anyPos then return anyPos, anyLbl end
local prefKey = (S.Cfg.HopFindGaruda and "GarudaWorldBoss")
or (S.Cfg.HopFindTiger and "TigerSpiritBoss")
or (S.Cfg.HopFindAllBosses and bTgt ~= "All" and bTgt)
or (S.Cfg.HuntBosses and tostring(S.Cfg.BossSelect or ""))
or (S.Cfg.HuntBoss_Garuda and "GarudaWorldBoss")
or (S.Cfg.HuntBoss_TigerSpirit and "TigerSpiritBoss")
or (S.Cfg.HuntBoss_NagaKing and "NagaKingBoss")
or (S.Cfg.HuntBoss_BoneKing and "BoneKing")
or (S.Cfg.HuntBoss_Jaradee and "JaradeeBoss")
or (S.Cfg.HuntBoss_Preta and "PretaBoss")
or ""
local defaultBossPos = {
GarudaWorldBoss = Vector3.new(2558, 147, 5711),
TigerSpiritBoss = Vector3.new(-4562, 110, 3747),
NagaKingBoss = Vector3.new(-6540, 246, -6262),
BoneKing = Vector3.new(4960, 57, 7780),
JaradeeBoss = Vector3.new(4340, 16, -965),
PretaBoss = Vector3.new(-67, 16, -150),
}
if defaultBossPos[prefKey] then return defaultBossPos[prefKey], prefKey end
return nil, ""
end
local function pickBestSpawnTownForGui(spawnGui)
local bossPos, bossLbl = getLoginBossTargetPos()
if not bossPos then
local pref = tostring(S.Cfg.PreferredSpawnTown or "suwanna")
local pBtn = spawnGui and spawnGui:FindFirstChild(pref, true)
if pBtn and pBtn:IsA("GuiButton") and pBtn.Visible and not pBtn:FindFirstChild("Chains") then
return pref, pBtn, ""
end
return "suwanna", spawnGui and spawnGui:FindFirstChild("suwanna", true) or nil, ""
end
local align = tostring(lp:GetAttribute("Alignment") or "")
local towns = {}
pcall(function()
local ms = ReplicatedStorage:FindFirstChild("MapSystem")
local mt = ms and ms:FindFirstChild("MapTowns")
if mt then
local mod = require(mt)
if type(mod) == "table" and type(mod.Towns) == "table" then towns = mod.Towns end
end
end)
if #towns == 0 then towns = FALLBACK_TOWN_COORDS end
local bestId, bestBtn, bestD = nil, nil, math.huge
for _, tw in ipairs(towns) do
if type(tw) == "table" and tw.id and tw.x and tw.z and not tw.hideOnMap then
if tw.side == nil or tw.side == "" or align == "" or tw.side == align then
local btn = spawnGui and spawnGui:FindFirstChild(tw.id, true)
if btn and btn:IsA("GuiButton") and btn.Visible and not btn:FindFirstChild("Chains") then
local d2 = ((tw.x - bossPos.X) ^ 2 + (tw.z - bossPos.Z) ^ 2)
if d2 < bestD then
bestD = d2
bestId = tw.id
bestBtn = btn
end
end
end
end
end
if bestId then return bestId, bestBtn, bossLbl end
return "suwanna", spawnGui and spawnGui:FindFirstChild("suwanna", true) or nil, bossLbl
end
S.pickBestSpawnTown = function() return pickBestSpawnTownForGui(lp and lp:FindFirstChildOfClass("PlayerGui") and lp.PlayerGui:FindFirstChild("SpawnSelectionGui")) end
local lastLoginActAt, playClickedAt, sideClickedAt = 0, 0, 0
S.spawnLoop(function()
local r0 = S.hrp()
if r0 then S.restoreSpawnCamera() end
if not (S.Cfg.AutoLogin or S.State.hopAutoLogin) then task.wait(2); return end
local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
if not pg then task.wait(1); return end
local ccGui = pg:FindFirstChild("CharacterCreatorGui")
local sideGui = pg:FindFirstChild("SideSelectionGui")
local spawnGui = pg:FindFirstChild("SpawnSelectionGui")
local playBtn = ccGui and ccGui:FindFirstChild("Play", true)
local inIntro = (playBtn and isGuiActuallyVisible(playBtn))
or (sideGui and sideGui:IsA("ScreenGui") and sideGui.Enabled)
or (spawnGui and spawnGui:IsA("ScreenGui") and spawnGui.Enabled)
if r0 and S.char() and S.char():GetAttribute("CC_Ready") == true and not inIntro then
S.restoreSpawnCamera()
S.State.hopAutoLogin = false
playClickedAt, sideClickedAt = 0, 0
task.wait(2.0)
return
end
if tick() - lastLoginActAt < 1.1 then task.wait(0.25); return end
if spawnGui and spawnGui:IsA("ScreenGui") and spawnGui.Enabled then
lastLoginActAt = tick()
local bestTownId, bestTownBtn, bossLbl = pickBestSpawnTownForGui(spawnGui)
if bossLbl ~= "" then
S.VUI.setStatus("เลือกเมืองเกิดใกล้ " .. bossLbl .. ": " .. bestTownId)
end
if bestTownBtn then
clickGuiBtn(bestTownBtn)
task.wait(0.25)
end
local clickedSpawnConfirm = false
for _, d in ipairs(spawnGui:GetDescendants()) do
if d:IsA("TextButton") and d.Visible then
local t = tostring(d.Text or "")
if t:find("เดินทาง", 1, true) or t:find("เกิดที่นี่", 1, true) or t:find("เข้าเมือง", 1, true) then
clickGuiBtn(d)
clickedSpawnConfirm = true
break
end
end
end
if not clickedSpawnConfirm and S.R.SpawnSelect then
pcall(function() S.R.SpawnSelect:FireServer("Choose", bestTownId) end)
end
task.wait(0.5)
return
elseif sideGui and sideGui:IsA("ScreenGui") and sideGui.Enabled then
lastLoginActAt = tick()
local keepSide = (S.Cfg.AutoLoginKeepSide == true)
local contBtn = sideGui:FindFirstChild("Continue", true)
local grayPanel = sideGui:FindFirstChild("GRAY", true)
local grayIsCurrent = false
if grayPanel then
for _, sub in ipairs(grayPanel:GetDescendants()) do
if sub:IsA("TextLabel") and tostring(sub.Text or ""):find("ฝั่งปัจจุบัน", 1, true) then
grayIsCurrent = true
break
end
end
end
if (keepSide or grayIsCurrent) and contBtn and isGuiActuallyVisible(contBtn) then
clickGuiBtn(contBtn)
task.wait(0.5)
return
end
local chosenSide = keepSide and tostring(lp:GetAttribute("Alignment") or "") or "GRAY"
if keepSide then
for _, sId in ipairs({ "GRAY", "BLUE", "RED" }) do
local sb = sideGui:FindFirstChild(sId, true)
if sb and sb:IsA("GuiObject") and sb.Visible then
for _, sub in ipairs(sb:GetDescendants()) do
if sub:IsA("TextLabel") and tostring(sub.Text or ""):find("ฝั่งปัจจุบัน", 1, true) then
chosenSide = sId
break
end
end
end
end
end
if chosenSide == "" then chosenSide = "GRAY" end
local sideBtn = sideGui:FindFirstChild(chosenSide, true)
if sideBtn and sideBtn:IsA("GuiButton") and isGuiActuallyVisible(sideBtn) then
clickGuiBtn(sideBtn)
task.wait(0.25)
end
local pickBtn = sideGui:FindFirstChild("Pick", true)
if pickBtn and pickBtn:IsA("GuiButton") and isGuiActuallyVisible(pickBtn) then
clickGuiBtn(pickBtn)
elseif (keepSide or chosenSide == "GRAY") and contBtn and isGuiActuallyVisible(contBtn) then
clickGuiBtn(contBtn)
elseif tick() - sideClickedAt > 2.4 then
sideClickedAt = tick()
local ss = ReplicatedStorage:FindFirstChild("BountySystem") and ReplicatedStorage.BountySystem:FindFirstChild("SideSelect")
if ss and ss:IsA("RemoteEvent") then pcall(function() ss:FireServer("Choose", chosenSide, 0) end) end
end
task.wait(0.5)
return
elseif ccGui and ccGui:IsA("ScreenGui") and ccGui.Enabled and playBtn and isGuiActuallyVisible(playBtn) then
lastLoginActAt = tick()
if playClickedAt == 0 then playClickedAt = tick() end
clickGuiBtn(playBtn)
if tick() - playClickedAt > 2.8 then
local ccRem = ReplicatedStorage:FindFirstChild("CharacterCreator") and ReplicatedStorage.CharacterCreator:FindFirstChild("Remotes")
local plRem = ccRem and ccRem:FindFirstChild("Play")
if plRem and plRem:IsA("RemoteEvent") then pcall(function() plRem:FireServer() end) end
end
task.wait(0.6)
return
end
for _, sg in ipairs(pg:GetChildren()) do
if sg:IsA("ScreenGui") and sg.Enabled and sg.Name ~= "XYZHubUI" and sg.Name ~= "CharacterCreatorGui" then
for _, d in ipairs(sg:GetDescendants()) do
if d:IsA("GuiButton") and d.Visible then
local bName = tostring(d.Name or ""):lower()
local txt = d:IsA("TextButton") and tostring(d.Text or "") or ""
if txt == "" then
local tl = d:FindFirstChildWhichIsA("TextLabel", true)
if tl then txt = tostring(tl.Text or "") end
end
local low = txt:lower()
if bName == "play" or low == "play" or low == "เข้าเล่น" or low == "เล่น" then
lastLoginActAt = tick(); clickGuiBtn(d); task.wait(0.4); return
elseif bName == "gray" or txt:find("ประชาชน", 1, true) or low == "villager" then
lastLoginActAt = tick(); clickGuiBtn(d); task.wait(0.4); return
elseif bName == "suwanna" or txt:find("เมืองสุวรรณ", 1, true) or low:find("suwanna") then
lastLoginActAt = tick(); clickGuiBtn(d); task.wait(0.4); return
end
end
end
end
end
task.wait(0.75)
end)
end)()
local XYZ = { Theme = nil, Tr = {}, SpaceStars = {}, SpaceGrads = {} }
S.XYZ = XYZ
;(function()
local T = {
Glass = Color3.fromRGB(9, 12, 19),
Side = Color3.fromRGB(13, 17, 26),
Nav1 = Color3.fromRGB(15, 20, 31),
Nav2 = Color3.fromRGB(10, 14, 22),
Panel1 = Color3.fromRGB(12, 16, 26),
Panel2 = Color3.fromRGB(7, 10, 17),
Bar = Color3.fromRGB(11, 15, 24),
Card = Color3.fromRGB(16, 21, 33),
Dark = Color3.fromRGB(24, 31, 47),
Text = Color3.fromRGB(244, 247, 255),
Sub = Color3.fromRGB(162, 176, 200),
Dim = Color3.fromRGB(110, 125, 152),
Accent = Color3.fromRGB(56, 189, 248),
Blue = Color3.fromRGB(30, 144, 255),
Green = Color3.fromRGB(70, 255, 140),
Purple = Color3.fromRGB(100, 110, 255),
Red = Color3.fromRGB(235, 72, 88),
Orange = Color3.fromRGB(255, 180, 60),
Yellow = Color3.fromRGB(255, 214, 70),
White = Color3.new(1, 1, 1),
}
XYZ.Theme = T
local Bold, Medium, Regular = Enum.Font.GothamBold, Enum.Font.GothamMedium, Enum.Font.Gotham
local START = os.clock()
local W, H = 1040, 640
local Core = {
Lang = (S.Cfg.UILang == "EN") and "EN" or "TH",
Conns = {},
Cleanups = {},
Running = true,
UserScale = math.clamp((tonumber(S.Cfg.UIScalePct) or 100) / 100, 0.6, 1.4),
Collapsed = false,
Visible = false,
Busy = false,
CurrentTab = 1,
FpsNow = 60,
PingNow = 0,
Rainbow = true,
BorderSpeed = tonumber(S.Cfg.BorderSpeed) or 250,
SectionObj = {},
}
XYZ.Core = Core
local function new(class, props, children)
local o = Instance.new(class)
local parent
for k, v in pairs(props or {}) do
if k == "Parent" then parent = v else o[k] = v end
end
for _, c in ipairs(children or {}) do c.Parent = o end
if parent then o.Parent = parent end
return o
end
local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function stroke(color, th, tr)
return new("UIStroke", {
Color = color, Thickness = th or 1, Transparency = tr or 0,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
})
end
local function gradient(c1, c2, rot)
return new("UIGradient", { Color = ColorSequence.new(c1, c2), Rotation = rot or 90 })
end
local DUMMY_TWEEN = { Completed = { Wait = function() end, Connect = function() end } }
local function tween(o, t, props, style, dir)
if not o or not o.Parent then return DUMMY_TWEEN end
local ok, tw = pcall(function()
return TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint,
dir or Enum.EasingDirection.Out), props)
end)
if ok and tw then tw:Play(); return tw end
return DUMMY_TWEEN
end
local function trText(en, th)
return (Core.Lang == "TH" and th) or en
end
local function bindTr(obj, en, th, prop)
prop = prop or "Text"
obj[prop] = trText(en, th)
table.insert(XYZ.Tr, { obj = obj, en = en, th = th, prop = prop })
return obj
end
local function mkLabel(parent, txt, size, color, font, props)
local l = new("TextLabel", {
BackgroundTransparency = 1, Text = txt, TextSize = size, TextColor3 = color or T.Text,
Font = font or Regular, TextXAlignment = Enum.TextXAlignment.Left,
Size = UDim2.fromOffset(260, size + 6), Parent = parent,
})
for k, v in pairs(props or {}) do l[k] = v end
return l
end
XYZ._h = {
new = new, corner = corner, stroke = stroke, gradient = gradient,
tween = tween, trText = trText, bindTr = bindTr, mkLabel = mkLabel,
Bold = Bold, Medium = Medium, Regular = Regular, W = W, H = H, START = START,
}
end)()
;(function()
local h = XYZ._h
local T = XYZ.Theme
local new, corner, stroke, gradient, tween = h.new, h.corner, h.stroke, h.gradient, h.tween
local Icons = {}
do
local D = {}
local function Sc(c) return c:GetAttribute("S") or 1 end
function D.line(c, k, x1, y1, x2, y2, th)
th = th or 2
local dx, dy = x2 - x1, y2 - y1
local len = math.sqrt(dx * dx + dy * dy)
return new("Frame", {
AnchorPoint = Vector2.new(.5, .5), BorderSizePixel = 0, BackgroundColor3 = k,
Position = UDim2.fromScale(((x1 + x2) / 2) / 24, ((y1 + y2) / 2) / 24),
Size = UDim2.fromScale((len + th) / 24, th / 24),
Rotation = math.deg(math.atan2(dy, dx)), Parent = c,
}, { corner(999) })
end
function D.poly(c, k, pts, th, closed)
for i = 1, #pts - 1 do
D.line(c, k, pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2], th)
end
if closed then
D.line(c, k, pts[#pts][1], pts[#pts][2], pts[1][1], pts[1][2], th)
end
end
function D.circle(c, k, cx, cy, r, th)
th = th or 2
local f = new("Frame", {
AnchorPoint = Vector2.new(.5, .5), BackgroundTransparency = 1,
Position = UDim2.fromScale(cx / 24, cy / 24),
Size = UDim2.fromScale((2 * r - th) / 24, (2 * r - th) / 24), Parent = c,
}, { corner(999) })
new("UIStroke", { Color = k, Thickness = math.max(1, th * Sc(c)), Parent = f })
return f
end
function D.ellipse(c, k, cx, cy, rx, ry, th)
th = th or 2
local f = new("Frame", {
AnchorPoint = Vector2.new(.5, .5), BackgroundTransparency = 1,
Position = UDim2.fromScale(cx / 24, cy / 24),
Size = UDim2.fromScale((2 * rx - th) / 24, (2 * ry - th) / 24), Parent = c,
}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
new("UIStroke", { Color = k, Thickness = math.max(1, th * Sc(c)), Parent = f })
end
function D.dot(c, k, cx, cy, r)
return new("Frame", {
AnchorPoint = Vector2.new(.5, .5), BorderSizePixel = 0, BackgroundColor3 = k,
Position = UDim2.fromScale(cx / 24, cy / 24),
Size = UDim2.fromScale(2 * r / 24, 2 * r / 24), Parent = c,
}, { corner(999) })
end
function D.rect(c, k, x, y, w, h2, rad, th)
th = th or 2
local f = new("Frame", {
BackgroundTransparency = 1,
Position = UDim2.fromScale((x + th / 2) / 24, (y + th / 2) / 24),
Size = UDim2.fromScale((w - th) / 24, (h2 - th) / 24), Parent = c,
}, { corner(math.floor((rad or 0) * Sc(c))) })
new("UIStroke", { Color = k, Thickness = math.max(1, th * Sc(c)), Parent = f })
end
function D.box(c, k, x, y, w, h2, rad)
return new("Frame", {
BorderSizePixel = 0, BackgroundColor3 = k,
Position = UDim2.fromScale(x / 24, y / 24),
Size = UDim2.fromScale(w / 24, h2 / 24), Parent = c,
}, { corner(math.floor((rad or 0) * Sc(c))) })
end
Icons.home = function(c, k)
D.poly(c, k, { {2.5, 11.5}, {12, 3}, {21.5, 11.5} })
D.poly(c, k, { {5.5, 9}, {5.5, 21}, {18.5, 21}, {18.5, 9} })
D.rect(c, k, 9.8, 13.5, 4.4, 7.5, 1)
end
Icons.layers = function(c, k)
D.poly(c, k, { {12, 3}, {21, 8}, {12, 13}, {3, 8} }, 2, true)
D.poly(c, k, { {3, 12.5}, {12, 17.5}, {21, 12.5} })
D.poly(c, k, { {3, 16.5}, {12, 21.5}, {21, 16.5} })
end
Icons.gear = function(c, k)
for i = 0, 7 do
local a = math.rad(i * 45)
D.line(c, k, 12 + math.cos(a) * 7, 12 + math.sin(a) * 7, 12 + math.cos(a) * 9.6, 12 + math.sin(a) * 9.6, 3.4)
end
D.circle(c, k, 12, 12, 7.2, 2)
D.circle(c, k, 12, 12, 3, 2)
end
Icons.palette = function(c, k)
D.circle(c, k, 12, 12, 9.5, 2)
D.dot(c, k, 8, 9.5, 1.4) D.dot(c, k, 12, 7, 1.4)
D.dot(c, k, 16, 9.5, 1.4) D.dot(c, k, 15.5, 14.8, 1.6)
end
Icons.info = function(c, k)
D.circle(c, k, 12, 12, 9.5, 2)
D.dot(c, k, 12, 7.6, 1.4)
D.line(c, k, 12, 11, 12, 16.8, 2.2)
end
Icons.alert = function(c, k)
D.circle(c, k, 12, 12, 9.5, 2)
D.line(c, k, 12, 7, 12, 13, 2.2)
D.dot(c, k, 12, 16.6, 1.4)
end
Icons.pulse = function(c, k) D.poly(c, k, { {2, 12}, {6, 12}, {9, 5}, {14, 19}, {17, 12}, {22, 12} }) end
Icons.cloud = function(c, k)
D.dot(c, k, 8.5, 14, 4.8) D.dot(c, k, 14, 11, 6) D.dot(c, k, 18.5, 15, 3.8)
D.box(c, k, 4, 14.5, 16.5, 4.3, 2)
end
Icons.shield = function(c, k) D.poly(c, k, { {12, 2.5}, {20, 5.5}, {19.2, 13}, {12, 21.5}, {4.8, 13}, {4, 5.5} }, 2, true) end
Icons.expand = function(c, k)
D.line(c, k, 14, 10, 20, 4) D.poly(c, k, { {15, 4}, {20, 4}, {20, 9} })
D.line(c, k, 10, 14, 4, 20) D.poly(c, k, { {4, 15}, {4, 20}, {9, 20} })
end
Icons.compress = function(c, k)
D.line(c, k, 20, 4, 14, 10) D.poly(c, k, { {14, 5}, {14, 10}, {19, 10} })
D.line(c, k, 4, 20, 10, 14) D.poly(c, k, { {5, 14}, {10, 14}, {10, 19} })
end
Icons.chevLeft = function(c, k) D.poly(c, k, { {15, 5}, {8, 12}, {15, 19} }, 2.2) end
Icons.chevRight = function(c, k) D.poly(c, k, { {9, 5}, {16, 12}, {9, 19} }, 2.2) end
Icons.chevDown = function(c, k) D.poly(c, k, { {5, 9}, {12, 16}, {19, 9} }, 2.2) end
Icons.sidebar = function(c, k) D.rect(c, k, 3, 4, 18, 16, 3) D.line(c, k, 9.5, 5, 9.5, 19) end
Icons.monitor = function(c, k)
D.rect(c, k, 3, 3.5, 18, 13.5, 2)
D.line(c, k, 12, 17, 12, 20) D.line(c, k, 8, 20.5, 16, 20.5)
D.dot(c, k, 12, 8.8, 2) D.box(c, k, 8.6, 11.6, 6.8, 2.6, 1.2)
end
Icons.pin = function(c, k)
D.circle(c, k, 12, 9.5, 7, 2)
D.line(c, k, 6.3, 13.4, 12, 21) D.line(c, k, 17.7, 13.4, 12, 21)
D.circle(c, k, 12, 9.5, 2.6, 2)
end
Icons.notes = function(c, k)
D.line(c, k, 3, 6, 20, 6) D.line(c, k, 3, 11, 20, 11) D.line(c, k, 3, 16, 11, 16)
D.line(c, k, 14.5, 20.5, 21, 14, 3)
end
Icons.sun = function(c, k)
D.dot(c, k, 12, 12, 4.6)
for i = 0, 7 do
local a = math.rad(i * 45)
D.line(c, k, 12 + math.cos(a) * 7.4, 12 + math.sin(a) * 7.4, 12 + math.cos(a) * 10, 12 + math.sin(a) * 10, 2)
end
end
Icons.close = function(c, k) D.line(c, k, 6, 6, 18, 18, 2.6) D.line(c, k, 18, 6, 6, 18, 2.6) end
Icons.star = function(c, k)
local pts = {}
for i = 0, 9 do
local a = math.rad(-90 + i * 36)
local r = (i % 2 == 0) and 9.5 or 4.2
table.insert(pts, { 12 + math.cos(a) * r, 12.8 + math.sin(a) * r })
end
D.poly(c, k, pts, 1.8, true)
end
Icons.server = function(c, k)
for _, y in ipairs({ 3, 9.5, 16 }) do
D.rect(c, k, 3, y, 18, 5.5, 1.5)
D.dot(c, k, 7, y + 2.75, 1)
end
end
Icons.globe = function(c, k)
D.circle(c, k, 12, 12, 9.5, 2)
D.ellipse(c, k, 12, 12, 4.2, 9.5, 2)
D.line(c, k, 3, 12, 21, 12)
end
Icons.gamepad = function(c, k)
D.rect(c, k, 2, 7, 20, 11, 5)
D.line(c, k, 6, 12.5, 10, 12.5) D.line(c, k, 8, 10.5, 8, 14.5)
D.dot(c, k, 15.5, 11.3, 1.2) D.dot(c, k, 17.5, 13.8, 1.2)
end
Icons.user = function(c, k)
D.circle(c, k, 12, 8, 4.2, 2)
D.poly(c, k, { {4, 21}, {5, 16.5}, {8.5, 14}, {15.5, 14}, {19, 16.5}, {20, 21} })
end
Icons.bolt = function(c, k) D.poly(c, k, { {13, 2}, {5, 14}, {12, 14}, {11, 22}, {19, 10}, {12, 10} }, 2, true) end
end
local function icon(name, parent, size, color, pos)
local c = new("Frame", {
Name = "Icon_" .. name, BackgroundTransparency = 1,
Size = UDim2.fromOffset(size, size), Position = pos or UDim2.new(), Parent = parent,
})
c:SetAttribute("S", size / 24)
if Icons[name] then Icons[name](c, color or T.Text) end
return c
end
local function tweenIcon(c, t, color)
for _, d in ipairs(c:GetDescendants()) do
if d:IsA("UIStroke") then tween(d, t, { Color = color })
elseif d:IsA("Frame") and d.BackgroundTransparency < 1 then tween(d, t, { BackgroundColor3 = color }) end
end
end
local function renderXLogo(parent, size, pos, anchor)
local rad = math.max(8, math.floor(size * 0.22))
local wrap = new("Frame", {
Name = "XYZLogo",
AnchorPoint = anchor or Vector2.new(0, 0),
Position = pos or UDim2.new(),
Size = UDim2.fromOffset(size, size),
BackgroundColor3 = Color3.fromRGB(14, 34, 72),
ClipsDescendants = true,
Parent = parent,
}, {
corner(rad),
gradient(Color3.fromRGB(48, 165, 255), Color3.fromRGB(10, 32, 78), 135),
})
local customAsset
pcall(function()
local gca = (Exec and Exec.getcustomasset) or getFn("getcustomasset") or getFn("getsynasset")
if typeof(gca) == "function" and typeof(isfile) == "function" then
for _, p in ipairs({ "XYZ/xyz_logo.png", "xyz_logo.png" }) do
local okE, ex = pcall(isfile, p)
if okE and ex then
local okA, uri = pcall(gca, p)
if okA and type(uri) == "string" and uri ~= "" then customAsset = uri; break end
end
end
end
end)
if customAsset then
new("ImageLabel", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
Image = customAsset, ScaleType = Enum.ScaleType.Crop, Parent = wrap,
}, { corner(rad) })
return wrap
end
new("Frame", {
AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
Size = UDim2.fromScale(.74, .22), Rotation = 45, BorderSizePixel = 0,
BackgroundColor3 = T.White, ZIndex = 2, Parent = wrap,
}, { corner(4), stroke(Color3.fromRGB(0, 175, 255), 1.5, .1), gradient(T.White, Color3.fromRGB(185, 232, 255), 90) })
new("Frame", {
AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
Size = UDim2.fromScale(.74, .22), Rotation = -45, BorderSizePixel = 0,
BackgroundColor3 = T.White, ZIndex = 3, Parent = wrap,
}, { corner(4), stroke(Color3.fromRGB(0, 175, 255), 1.5, .1), gradient(Color3.fromRGB(240, 250, 255), Color3.fromRGB(14, 155, 255), 45) })
for _, cp in ipairs({ {.16, .24}, {.84, .18}, {.22, .80}, {.80, .76} }) do
new("Frame", {
AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(cp[1], cp[2]),
Size = UDim2.fromScale(.09, .09), Rotation = 28, BorderSizePixel = 0,
BackgroundColor3 = Color3.fromRGB(190, 240, 255), BackgroundTransparency = .15, Parent = wrap,
}, { corner(2) })
end
return wrap
end
local function addStarfield(parent, count, withShootingStar)
local holder = new("Frame", {
Name = "Starfield", Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 0, Parent = parent,
})
for i = 1, count do
local sz = (i % 7 == 0) and 3 or ((i % 3 == 0) and 2 or 1)
local bx = ((i * 37 + 13) % 95) / 100 + 0.025
local by = ((i * 53 + 29) % 93) / 100 + 0.03
local star = new("Frame", {
AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(bx, by),
Size = UDim2.fromOffset(sz, sz), BorderSizePixel = 0, ZIndex = 0,
BackgroundColor3 = (i % 4 == 0) and Color3.fromRGB(165, 225, 255) or T.White,
BackgroundTransparency = 0.35, Parent = holder,
}, { corner(999) })
table.insert(XYZ.SpaceStars, {
obj = star, bx = bx, by = by, speed = 0.004 + (i % 4) * 0.002, phase = i * 0.85,
})
end
if withShootingStar then
XYZ.Meteor = new("Frame", {
Name = "ShootingStar", AnchorPoint = Vector2.new(.5, .5),
Position = UDim2.fromScale(-0.2, 0.1), Size = UDim2.fromOffset(92, 2),
Rotation = 26, BackgroundColor3 = Color3.fromRGB(220, 245, 255),
BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 0, Parent = holder,
}, {
corner(999),
new("UIGradient", {
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.65, 0.35),
NumberSequenceKeypoint.new(1, 0),
}),
}),
})
end
return holder
end
h.icon = icon
h.tweenIcon = tweenIcon
h.renderXLogo = renderXLogo
h.addStarfield = addStarfield
end)()
;(function()
local h = XYZ._h
local T, Core = XYZ.Theme, XYZ.Core
local new, corner, stroke, gradient, tween = h.new, h.corner, h.stroke, h.gradient, h.tween
local trText, bindTr, mkLabel = h.trText, h.bindTr, h.mkLabel
local icon, tweenIcon, renderXLogo, addStarfield = h.icon, h.tweenIcon, h.renderXLogo, h.addStarfield
local Bold, Medium, Regular, W, H = h.Bold, h.Medium, h.Regular, h.W, h.H
XYZ.Gui = new("ScreenGui", {
Name = "XYZHubUI", ResetOnSpawn = false, IgnoreGuiInset = true,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999,
})
Exec.attachGui(XYZ.Gui)
S.guiRefs.mainGui = XYZ.Gui
function XYZ.IsAlive()
return S.alive and Core.Running and XYZ.Gui and XYZ.Gui.Parent ~= nil
end
function XYZ.Bind(sig, fn)
local c = sig:Connect(fn)
table.insert(Core.Conns, c)
S.trackConn(c)
return c
end
function XYZ.OnCleanup(fn)
table.insert(Core.Cleanups, fn)
end
local function uiCleanup()
Core.Running = false
for _, c in ipairs(Core.Conns) do pcall(function() c:Disconnect() end) end
table.clear(Core.Conns)
for _, fn in ipairs(Core.Cleanups) do pcall(fn) end
table.clear(Core.Cleanups)
if S.alive and typeof(S.shutdown) == "function" then
pcall(S.shutdown)
end
end
XYZ.Gui.Destroying:Connect(uiCleanup)
local function getTopInset()
local okG, tl = pcall(function() return game:GetService("GuiService"):GetGuiInset() end)
return (okG and tl and tl.Y) or 36
end
local isTouchHud = UserInputService.TouchEnabled
XYZ.ToastHolder = new("Frame", {
AnchorPoint = isTouchHud and Vector2.new(0.5, 0) or Vector2.new(1, 1),
Position = isTouchHud and UDim2.new(0.5, 0, 0, getTopInset() + 6) or UDim2.new(1, -20, 1, -20),
Size = UDim2.fromOffset(290, 400), BackgroundTransparency = 1, Parent = XYZ.Gui,
}, {
new("UIListLayout", {
VerticalAlignment = isTouchHud and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Bottom,
Padding = UDim.new(0, 8),
SortOrder = Enum.SortOrder.LayoutOrder,
}),
})
XYZ.ToastScale = new("UIScale", { Scale = 1, Parent = XYZ.ToastHolder })
function XYZ.Notify(title, msg, col)
if not XYZ.IsAlive() then return end
col = col or T.Accent
task.spawn(function()
local holder = new("Frame", { Size = UDim2.fromOffset(290, 64), BackgroundTransparency = 1, Parent = XYZ.ToastHolder })
local f = new("Frame", {
Position = UDim2.fromOffset(320, 0), Size = UDim2.fromScale(1, 1),
BackgroundColor3 = T.Card, Parent = holder,
}, { corner(10), stroke(col, 1.2, .35) })
new("Frame", {
Position = UDim2.fromOffset(8, 12), Size = UDim2.new(0, 3, 1, -24),
BackgroundColor3 = col, BorderSizePixel = 0, Parent = f,
}, { corner(2) })
mkLabel(f, title, 14, T.Text, Bold, { Position = UDim2.fromOffset(20, 10) })
mkLabel(f, msg, 12, T.Sub, Regular, {
Position = UDim2.fromOffset(20, 32), Size = UDim2.new(1, -30, 0, 16),
TextTruncate = Enum.TextTruncate.AtEnd,
})
local prog = new("Frame", {
Position = UDim2.new(0, 10, 1, -3), Size = UDim2.new(1, -20, 0, 2),
BackgroundColor3 = col, BorderSizePixel = 0, Parent = f,
})
tween(f, .45, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Back)
tween(prog, 3, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
task.delay(3, function()
if not f.Parent then return end
tween(f, .35, { Position = UDim2.fromOffset(320, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.In).Completed:Wait()
if holder.Parent then holder:Destroy() end
end)
end)
end
local function ripple(btn)
local m = UserInputService:GetMouseLocation()
local ap, sz = btn.AbsolutePosition, btn.AbsoluteSize
local inside = sz.X > 0 and sz.Y > 0 and m.X >= ap.X and m.X <= ap.X + sz.X and m.Y >= ap.Y and m.Y <= ap.Y + sz.Y
local rel = inside and ((m - ap) / sz) or Vector2.new(0.5, 0.5)
btn.ClipsDescendants = true
local r = new("Frame", {
AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(math.clamp(rel.X, 0, 1), math.clamp(rel.Y, 0, 1)),
Size = UDim2.fromScale(0, 0), SizeConstraint = Enum.SizeConstraint.RelativeXX,
BackgroundColor3 = T.Accent, BackgroundTransparency = .7, Parent = btn,
}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
tween(r, .6, { Size = UDim2.fromScale(2.4, 2.4), BackgroundTransparency = 1 }).Completed:Connect(function()
if r.Parent then r:Destroy() end
end)
end
h.ripple = ripple
local function iconButton(parent, name, size, pos, color, bg, iconScale)
local b = new("TextButton", {
Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(size, size),
Position = pos, BackgroundColor3 = bg or T.Accent, BackgroundTransparency = bg and 0 or 1,
Parent = parent,
}, { corner(bg and 5 or 8) })
local sc = new("UIScale", { Parent = b })
local ic = icon(name, b, math.floor(size * (iconScale or .58)), color or T.Text)
ic.AnchorPoint = Vector2.new(.5, .5)
ic.Position = UDim2.fromScale(.5, .5)
b.MouseEnter:Connect(function() tween(b, .2, { BackgroundTransparency = bg and .25 or .85 }) end)
b.MouseLeave:Connect(function()
tween(b, .2, { BackgroundTransparency = bg and 0 or 1 })
tween(sc, .2, { Scale = 1 })
end)
b.MouseButton1Down:Connect(function() tween(sc, .12, { Scale = .86 }) end)
b.MouseButton1Up:Connect(function() tween(sc, .35, { Scale = 1 }, Enum.EasingStyle.Back) end)
return b, ic
end
h.iconButton = iconButton
local function fitScale()
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
if vp.X < 100 or vp.Y < 100 then vp = Vector2.new(1280, 720) end
local topIns = getTopInset()
local isCompact = UserInputService.TouchEnabled and (vp.X < 1000 or vp.Y < 600)
local usableW = math.max(320, vp.X - (isCompact and 12 or 24))
local usableH = math.max(240, vp.Y - topIns - 12)
local safeMax = math.min(1.4, usableW * .97 / W, usableH * .97 / H)
local baseFill = isCompact and .94 or .92
local baseFit = math.min(1, usableW * baseFill / W, usableH * baseFill / H)
return math.max(0.32, math.min(safeMax, baseFit * Core.UserScale))
end
h.fitScale = fitScale
local function getToastScale()
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
if vp.X < 100 or vp.Y < 100 then vp = Vector2.new(1280, 720) end
return math.clamp(math.min(vp.X / 960, vp.Y / 540), 0.65, 1)
end
local function clampRestoreBounds()
if not XYZ.Restore or not XYZ.Restore.Parent then return end
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
if vp.X < 100 or vp.Y < 100 then return end
local minY = math.max(36, getTopInset() + 26)
local pad = isTouchHud and 28 or 40
local pos = XYZ.Restore.Position
local ax = pos.X.Scale * vp.X + pos.X.Offset
local ay = pos.Y.Scale * vp.Y + pos.Y.Offset
local cx = math.clamp(ax, pad, math.max(pad, vp.X - pad))
local cy = math.clamp(ay, minY, math.max(minY, vp.Y - pad))
if math.abs(cx - ax) > 1 or math.abs(cy - ay) > 1 then
XYZ.Restore.Position = UDim2.fromOffset(math.floor(cx + 0.5), math.floor(cy + 0.5))
end
end
local function applyResponsiveScale()
if XYZ.ToastScale then XYZ.ToastScale.Scale = getToastScale() end
if isTouchHud and XYZ.ToastHolder then
XYZ.ToastHolder.Position = UDim2.new(0.5, 0, 0, getTopInset() + 6)
end
if XYZ.MainScale and XYZ.Main and XYZ.Main.Visible and not Core.Busy then
XYZ.MainScale.Scale = fitScale()
end
clampRestoreBounds()
end
h.applyResponsiveScale = applyResponsiveScale
h.clampRestoreBounds = clampRestoreBounds
h.getTopInset = getTopInset
if XYZ.ToastScale then XYZ.ToastScale.Scale = getToastScale() end
local mainBgGrad = gradient(Color3.fromRGB(13, 18, 29), Color3.fromRGB(7, 10, 18), 135)
XYZ.Main = new("Frame", {
Name = "Main", AnchorPoint = Vector2.new(.5, .5),
Position = isTouchHud and UDim2.new(.5, 0, .5, math.floor(getTopInset() * 0.45)) or UDim2.fromScale(.5, .5),
Size = UDim2.fromOffset(W, H), BackgroundColor3 = T.Glass, BackgroundTransparency = .28,
Active = true, ClipsDescendants = true, Visible = false, Parent = XYZ.Gui,
}, { corner(20), mainBgGrad })
local mainBorderStroke = new("UIStroke", { Thickness = 1.6, Color = T.White, Transparency = .18, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = XYZ.Main })
XYZ.MainBorderGrad = new("UIGradient", {
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromHSV(0, .8, 1)),
ColorSequenceKeypoint.new(.5, Color3.fromHSV(.33, .8, 1)),
ColorSequenceKeypoint.new(1, Color3.fromHSV(.66, .8, 1)),
}),
Parent = mainBorderStroke,
})
table.insert(XYZ.SpaceGrads, mainBgGrad)
addStarfield(XYZ.Main, 4, false)
XYZ.MainScale = new("UIScale", { Scale = 0, Parent = XYZ.Main })
XYZ.Sidebar = new("Frame", { Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(200, 616), BackgroundTransparency = 1, Parent = XYZ.Main })
XYZ.LogoCard = new("Frame", { Size = UDim2.fromOffset(200, 108), BackgroundColor3 = T.Side, BackgroundTransparency = .28, Parent = XYZ.Sidebar },
{ corner(14), stroke(T.Accent, 1, .86), gradient(Color3.fromRGB(17, 23, 37), Color3.fromRGB(10, 14, 24), 135) })
renderXLogo(XYZ.LogoCard, 48, UDim2.fromOffset(16, 30))
mkLabel(XYZ.LogoCard, "REZERO HUB", 18, T.Text, Bold, { Position = UDim2.fromOffset(74, 34) })
mkLabel(XYZ.LogoCard, "SUWANA • V3.0", 10, T.Accent, Medium, { Position = UDim2.fromOffset(74, 58) })
local NavCard = new("Frame", { Position = UDim2.fromOffset(0, 116), Size = UDim2.fromOffset(200, 380), BackgroundColor3 = T.White, BackgroundTransparency = .30, Parent = XYZ.Sidebar },
{ corner(14), stroke(T.Accent, 1, .88), gradient(T.Nav1, T.Nav2, 135) })
XYZ.NavList = new("ScrollingFrame", {
Position = UDim2.fromOffset(6, 10), Size = UDim2.new(1, -12, 1, -20),
BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = T.Accent,
CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = NavCard,
}, { new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })
local activeNav
function XYZ.SetNav(item)
if activeNav == item then return end
if activeNav then
tween(activeNav.btn, .25, { BackgroundTransparency = 1 })
tween(activeNav.bar, .25, { Size = UDim2.fromOffset(3, 0) })
tween(activeNav.text, .25, { TextColor3 = T.Sub })
tweenIcon(activeNav.icon, .25, T.Sub)
end
activeNav = item
tween(item.btn, .25, { BackgroundTransparency = .15 })
tween(item.bar, .4, { Size = UDim2.fromOffset(3, 26) }, Enum.EasingStyle.Back)
tween(item.text, .25, { TextColor3 = T.Text })
tweenIcon(item.icon, .25, T.Accent)
end
local function navItem(parent, order, iconName, enText, thText, onClick)
local btn = new("TextButton", {
Text = "", AutoButtonColor = false, LayoutOrder = order,
Size = UDim2.new(1, -6, 0, 44), BackgroundColor3 = T.Dark, BackgroundTransparency = 1, Parent = parent,
}, { corner(8) })
local bar = new("Frame", {
AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 6, .5, 0),
Size = UDim2.fromOffset(3, 0), BackgroundColor3 = T.Accent, BorderSizePixel = 0, Parent = btn,
}, { corner(2) })
local ic = icon(iconName, btn, 18, T.Sub, UDim2.fromOffset(14, 13))
local tx = mkLabel(btn, "", 13, T.Sub, Regular, {
Position = UDim2.fromOffset(40, 11),
Size = UDim2.new(1, -74, 0, 22), TextTruncate = Enum.TextTruncate.AtEnd,
})
bindTr(tx, enText, thText)
local star, starIc = iconButton(btn, "star", 24, UDim2.new(1, -30, 0, 10), T.Sub, nil, .7)
local fav = false
star.MouseButton1Click:Connect(function()
fav = not fav
tweenIcon(starIc, .25, fav and T.Yellow or T.Sub)
XYZ.Notify(fav and trText("Favorited", "รายการโปรด") or trText("Removed", "นำออกแล้ว"),
tx.Text .. (fav and trText(" added", " ถูกเพิ่มแล้ว") or trText(" removed", " ถูกนำออกแล้ว")), T.Yellow)
end)
local item = { btn = btn, bar = bar, icon = ic, text = tx }
btn.MouseEnter:Connect(function() if activeNav ~= item then tween(btn, .2, { BackgroundTransparency = .6 }) end end)
btn.MouseLeave:Connect(function() if activeNav ~= item then tween(btn, .2, { BackgroundTransparency = 1 }) end end)
btn.MouseButton1Click:Connect(function()
ripple(btn)
XYZ.SetNav(item)
if onClick then onClick() end
end)
return item
end
local navOrder = 0
function XYZ.AddNavSection(iconName, enTitle, thTitle, items, defaultOpen)
navOrder += 2
local head = new("TextButton", {
Text = "", AutoButtonColor = false, LayoutOrder = navOrder - 1,
Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Parent = XYZ.NavList,
})
icon(iconName, head, 18, T.Accent, UDim2.fromOffset(12, 11))
local lbl = mkLabel(head, "", 14, T.Sub, Medium, { Position = UDim2.fromOffset(38, 10), Size = UDim2.fromOffset(118, 20), TextTruncate = Enum.TextTruncate.AtEnd })
bindTr(lbl, enTitle, thTitle)
local chev = icon("chevDown", head, 13, T.Sub, UDim2.new(1, -26, 0, 14))
local full = #items * 48 + 4
local open = (defaultOpen ~= false)
if not open then chev.Rotation = -90 end
local holder = new("Frame", {
LayoutOrder = navOrder, BackgroundTransparency = 1, ClipsDescendants = true,
Size = UDim2.new(1, 0, 0, open and full or 0), Parent = XYZ.NavList,
}, {
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingTop = UDim.new(0, 2) }),
})
local created = {}
for i, it in ipairs(items) do created[i] = navItem(holder, i, it[1], it[2], it[3], it[4]) end
head.MouseButton1Click:Connect(function()
open = not open
tween(holder, .35, { Size = UDim2.new(1, 0, 0, open and full or 0) })
tween(chev, .35, { Rotation = open and 0 or -90 })
end)
return created
end
local Profile = new("Frame", { Position = UDim2.fromOffset(0, 504), Size = UDim2.fromOffset(200, 58), BackgroundColor3 = T.Side, BackgroundTransparency = .28, Parent = XYZ.Sidebar },
{ corner(14), stroke(T.Accent, 1, .88) })
XYZ.ProfileAvatar = new("ImageLabel", { Position = UDim2.fromOffset(10, 9), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = T.Dark, Parent = Profile }, { corner(20) })
new("Frame", { Position = UDim2.fromOffset(40, 39), Size = UDim2.fromOffset(10, 10), BackgroundColor3 = T.Green, Parent = Profile }, { corner(5), stroke(T.Side, 2) })
XYZ.ProfileDisplayLbl = mkLabel(Profile, lp.DisplayName, 14, T.Text, Medium, {
Position = UDim2.fromOffset(60, 11), Size = UDim2.fromOffset(130, 18), TextTruncate = Enum.TextTruncate.AtEnd,
})
XYZ.ProfileUserLbl = mkLabel(Profile, "@" .. lp.Name, 12, T.Dim, Regular, {
Position = UDim2.fromOffset(60, 30), Size = UDim2.fromOffset(130, 16), TextTruncate = Enum.TextTruncate.AtEnd,
})
local BottomBar = new("Frame", { Position = UDim2.fromOffset(0, 570), Size = UDim2.fromOffset(200, 46), BackgroundColor3 = T.Side, BackgroundTransparency = .28, Parent = XYZ.Sidebar },
{ corner(14), stroke(T.Accent, 1, .88) })
XYZ.bHome = iconButton(BottomBar, "home", 36, UDim2.fromOffset(18, 5), T.Sub)
XYZ.bLang = iconButton(BottomBar, "globe", 36, UDim2.fromOffset(82, 5), T.Accent)
XYZ.bGear = iconButton(BottomBar, "gear", 36, UDim2.fromOffset(146, 5), T.Sub)
local contentBgGrad = gradient(T.Panel1, T.Panel2, 135)
XYZ.Content = new("Frame", {
Position = UDim2.fromOffset(222, 12), Size = UDim2.fromOffset(806, 560),
BackgroundColor3 = T.White, BackgroundTransparency = .32, ClipsDescendants = true, Parent = XYZ.Main,
}, { corner(14), contentBgGrad })
table.insert(XYZ.SpaceGrads, contentBgGrad)
addStarfield(XYZ.Content, 6, true)
local BorderStroke = new("UIStroke", { Thickness = 1.4, Color = T.White, Transparency = .22, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = XYZ.Content })
XYZ.BorderGrad = new("UIGradient", {
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(56, 189, 248)),
ColorSequenceKeypoint.new(.5, Color3.fromRGB(200, 235, 255)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 120, 255)),
}),
Parent = BorderStroke,
})
XYZ.TopBar = new("Frame", { Size = UDim2.fromOffset(806, 72), BackgroundTransparency = 1, Parent = XYZ.Content })
new("Frame", { Position = UDim2.fromOffset(0, 72), Size = UDim2.fromOffset(806, 1), BackgroundColor3 = T.Accent, BackgroundTransparency = .75, BorderSizePixel = 0, Parent = XYZ.Content })
XYZ.tSidebar = iconButton(XYZ.TopBar, "sidebar", 36, UDim2.fromOffset(14, 18), T.Text)
XYZ.tPrev = iconButton(XYZ.TopBar, "chevLeft", 32, UDim2.fromOffset(56, 20), T.Text)
XYZ.tNext = iconButton(XYZ.TopBar, "chevRight", 32, UDim2.fromOffset(88, 20), T.Dim)
XYZ.TitleLbl = mkLabel(XYZ.TopBar, "", 19, T.Text, Bold, {
Position = UDim2.fromOffset(134, 10), Size = UDim2.fromOffset(324, 26), TextTruncate = Enum.TextTruncate.AtEnd,
})
XYZ.SubLbl = mkLabel(XYZ.TopBar, "", 13, T.Sub, Regular, {
Position = UDim2.fromOffset(134, 40), Size = UDim2.fromOffset(324, 18), TextTruncate = Enum.TextTruncate.AtEnd,
})
XYZ.StopAllBtn = new("TextButton", {
Name = "StopAllBtn", Position = UDim2.fromOffset(466, 20), Size = UDim2.fromOffset(92, 26),
BackgroundColor3 = Color3.fromRGB(210, 48, 66), BackgroundTransparency = .12,
AutoButtonColor = false, Text = "", TextSize = 11, Font = Bold,
TextColor3 = T.White, Parent = XYZ.TopBar,
}, { corner(13), stroke(Color3.fromRGB(255, 130, 145), 1, .35) })
bindTr(XYZ.StopAllBtn, "■ Stop All", "■ หยุดทั้งหมด")
local stopBtnScale = new("UIScale", { Parent = XYZ.StopAllBtn })
XYZ.StopAllBtn.MouseEnter:Connect(function()
tween(XYZ.StopAllBtn, .18, { BackgroundTransparency = 0, BackgroundColor3 = T.Red })
end)
XYZ.StopAllBtn.MouseLeave:Connect(function()
tween(XYZ.StopAllBtn, .18, { BackgroundTransparency = .12, BackgroundColor3 = Color3.fromRGB(210, 48, 66) })
tween(stopBtnScale, .18, { Scale = 1 })
end)
XYZ.StopAllBtn.MouseButton1Down:Connect(function() tween(stopBtnScale, .1, { Scale = .92 }) end)
XYZ.StopAllBtn.MouseButton1Up:Connect(function() tween(stopBtnScale, .28, { Scale = 1 }, Enum.EasingStyle.Back) end)
XYZ.StopAllBtn.MouseButton1Click:Connect(function()
ripple(XYZ.StopAllBtn)
if S.stopAllTasks then S.stopAllTasks() end
XYZ.Notify("REZERO HUB", trText("Stopped all running functions!", "หยุดฟังก์ชันที่ทำงานทั้งหมดแล้ว! (สั่งเปิดใหม่ได้ตลอด)"), T.Red)
end)
XYZ.LangPill = new("TextButton", {
Position = UDim2.fromOffset(564, 20), Size = UDim2.fromOffset(56, 26),
BackgroundColor3 = T.Dark, AutoButtonColor = false, Text = Core.Lang, TextSize = 11, Font = Bold,
TextColor3 = T.Accent, Parent = XYZ.TopBar,
}, { corner(13), stroke(T.Accent, 1, .4) })
new("TextLabel", {
Position = UDim2.fromOffset(626, 20), Size = UDim2.fromOffset(68, 26),
BackgroundColor3 = T.Blue, Text = "REZERO HUB", TextSize = 10, Font = Bold, TextColor3 = T.White,
Parent = XYZ.TopBar,
}, { corner(13), stroke(Color3.fromRGB(140, 215, 255), 1, .3) })
local Toolbar = new("Frame", {
Position = UDim2.fromOffset(806 - 82 - 14, 14), Size = UDim2.fromOffset(82, 44),
BackgroundColor3 = T.Dark, BackgroundTransparency = .35, Parent = XYZ.TopBar,
}, { corner(10), stroke(T.Accent, 1, .55) })
XYZ.Tools = {}
for i, n in ipairs({ "gear", "compress" }) do
XYZ.Tools[n] = iconButton(Toolbar, n, 34, UDim2.fromOffset(6 + (i - 1) * 36, 5), T.Text)
end
XYZ.TabDefs = {
{ "Main", "หน้าหลัก", "Overview and interactive status", "ภาพรวมและสถานะระบบแบบเรียลไทม์" },
{ "Network", "เครือข่าย", "Live connection statistics", "สถิติการเชื่อมต่อและ Ping แบบเรียลไทม์" },
}
local PagesHolder = new("Frame", {
Position = UDim2.fromOffset(0, 80), Size = UDim2.fromOffset(806, 474),
BackgroundTransparency = 1, ClipsDescendants = true, Parent = XYZ.Content,
})
XYZ.Pages = {}
XYZ.CatPages = {}
XYZ.PageKeyOfSection = {}
XYZ.TabNavs = {}
for i = 1, 2 do
XYZ.Pages[i] = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = i == 1, Parent = PagesHolder })
end
local function buildScrollPage(parentPage)
return new("ScrollingFrame", {
Size = UDim2.new(1, -6, 1, 0), BackgroundTransparency = 1,
BorderSizePixel = 0, ScrollBarThickness = UserInputService.TouchEnabled and 6 or 4, ScrollBarImageColor3 = T.Accent, CanvasSize = UDim2.new(),
ScrollingEnabled = true, ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = parentPage,
}, {
new("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
new("UIPadding", {
PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 20),
PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 18),
}),
})
end
local function getSubTextForTab(tabIdx)
local td = XYZ.TabDefs[tabIdx]
if not td then return "" end
local base = trText(td[3], td[4])
if tabIdx >= 3 and S.status and S.status ~= "" and S.status ~= "พร้อมใช้งาน" then
return trText(td[1], td[2]) .. " · " .. tostring(S.status)
end
return base
end
h.getSubTextForTab = getSubTextForTab
XYZ.PageBuilders = XYZ.PageBuilders or {}
XYZ.PageBuilt = XYZ.PageBuilt or {}
function XYZ.RegisterPageBuilder(tabIdx, fn)
XYZ.PageBuilders[tabIdx] = fn
end
function XYZ.EnsurePageBuilt(tabIdx)
if XYZ.PageBuilt[tabIdx] then return end
local fn = XYZ.PageBuilders[tabIdx]
if fn then
XYZ.PageBuilt[tabIdx] = true
XYZ.PageBuilders[tabIdx] = nil
fn()
end
end
function XYZ.EnsureAllPagesBuilt()
for idx = 3, #XYZ.Pages do
XYZ.EnsurePageBuilt(idx)
end
end
function XYZ.SwitchTab(i)
i = math.clamp(i, 1, #XYZ.Pages)
if i == Core.CurrentTab then return end
XYZ.EnsurePageBuilt(i)
local dir = i > Core.CurrentTab and 1 or -1
for j, p in ipairs(XYZ.Pages) do if j ~= i then p.Visible = false end end
XYZ.Pages[i].Position = UDim2.fromOffset(40 * dir, 0)
XYZ.Pages[i].Visible = true
tween(XYZ.Pages[i], .38, { Position = UDim2.fromOffset(0, 0) })
Core.CurrentTab = i
if XYZ.TabNavs[i] and XYZ.SetNav then XYZ.SetNav(XYZ.TabNavs[i]) end
if XYZ.tNext then
tweenIcon(XYZ.tNext:FindFirstChildOfClass("Frame") or XYZ.tNext, .2, T.Text)
end
XYZ.SubLbl.Text = getSubTextForTab(i)
XYZ.SubLbl.TextTransparency = 1
tween(XYZ.SubLbl, .35, { TextTransparency = 0 })
if i >= 3 and S.VUI and S.VUI.refreshAll then
task.defer(function() pcall(S.VUI.refreshAll, true) end)
end
end
XYZ.SubLbl.Text = getSubTextForTab(1)
S.VUI.onStatusChanged = function()
if Core.CurrentTab >= 3 and XYZ.SubLbl and XYZ.SubLbl.Parent then
XYZ.SubLbl.Text = getSubTextForTab(Core.CurrentTab)
end
end
function XYZ.AddCategoryPage(pageKey, enTitle, thTitle, enSub, thSub)
local idx = #XYZ.Pages + 1
local page = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = PagesHolder })
XYZ.Pages[idx] = page
XYZ.TabDefs[idx] = { enTitle, thTitle, enSub or enTitle, thSub or thTitle }
local sc = buildScrollPage(page)
XYZ.CatPages[pageKey] = { tabIdx = idx, scroll = sc, page = page }
XYZ.PageKeyOfSection[pageKey] = pageKey
XYZ.ActivePageKey = pageKey
XYZ.CompScroll = sc
XYZ._compOrder = 0
return idx, sc
end
function XYZ.SetCategoryTarget(pageKey)
local cat = XYZ.CatPages[pageKey]
if cat then
XYZ.ActivePageKey = pageKey
XYZ.CompScroll = cat.scroll
XYZ._compOrder = 0
end
end
local function infoCard(parent, enTitle, thTitle, iconName, nLines, x, y, w, h2)
local f = new("Frame", {
Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w or 375, h2 or 124),
BackgroundColor3 = T.Card, BackgroundTransparency = .35, Parent = parent,
}, { corner(12) })
local st = stroke(T.Accent, 1, .78); st.Parent = f
local sc = new("UIScale", { Parent = f })
bindTr(mkLabel(f, "", 16, T.Text, Bold, { Position = UDim2.fromOffset(16, 16) }), enTitle, thTitle)
icon(iconName, f, 24, T.Accent, UDim2.new(1, -42, 0, 14))
local lines = {}
for i = 1, nLines do
lines[i] = mkLabel(f, "...", 13, Color3.fromRGB(216, 228, 246), Regular, {
Position = UDim2.fromOffset(16, 46 + (i - 1) * 18), Size = UDim2.new(1, -32, 0, 16),
TextTruncate = Enum.TextTruncate.AtEnd,
})
end
f.MouseEnter:Connect(function()
tween(sc, .3, { Scale = 1.02 }, Enum.EasingStyle.Back)
tween(st, .3, { Transparency = .25, Color = T.Accent })
end)
f.MouseLeave:Connect(function()
tween(sc, .3, { Scale = 1 })
tween(st, .3, { Transparency = .78, Color = T.Accent })
end)
return f, lines
end
do
local MainScroll = new("ScrollingFrame", {
Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, -6, 1, -8),
BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = T.Accent,
CanvasSize = UDim2.fromOffset(0, 540), Parent = XYZ.Pages[1],
})
XYZ.WelcomeAvatar = new("ImageLabel", { Position = UDim2.fromOffset(20, 4), Size = UDim2.fromOffset(80, 80), BackgroundTransparency = 1, Parent = MainScroll })
XYZ.WelcomeTitleLbl = mkLabel(MainScroll, "", 22, T.Text, Bold, { Position = UDim2.fromOffset(112, 18), Size = UDim2.fromOffset(420, 28) })
bindTr(XYZ.WelcomeTitleLbl, "Welcome, " .. lp.DisplayName, "ยินดีต้อนรับ, " .. lp.DisplayName)
icon("sun", MainScroll, 18, T.Yellow, UDim2.fromOffset(112, 52))
XYZ.TimeLbl = mkLabel(MainScroll, "--:--:--", 14, T.Sub, Regular, { Position = UDim2.fromOffset(136, 52) })
XYZ.PingLbl = mkLabel(MainScroll, "-- ms PING", 14, T.Accent, Regular, {
Position = UDim2.fromOffset(560, 52), Size = UDim2.fromOffset(222, 20), TextXAlignment = Enum.TextXAlignment.Right,
})
XYZ.MainCards, XYZ.L = {}, {}
local cardDefs = {
{ "Session", "Session", "ข้อมูลเซสชัน", "monitor" },
{ "Location", "Location", "ตำแหน่ง & โซน", "pin" },
{ "Weather", "Weather", "สภาพอากาศ", "cloud" },
{ "Details", "Details", "รายละเอียดแมพ", "notes" },
{ "Character", "Character", "ตัวละคร", "user" },
{ "Performance", "Performance", "ประสิทธิภาพ", "bolt" },
}
for i, d in ipairs(cardDefs) do
local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
local f, lines = infoCard(MainScroll, d[2], d[3], d[4], 3, 20 + col * 391, 100 + row * 140)
XYZ.MainCards[i], XYZ.L[d[1]] = f, lines
end
end
do
local NetScroll = new("ScrollingFrame", {
Size = UDim2.new(1, -6, 1, 0), BackgroundTransparency = 1,
BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = T.Accent,
CanvasSize = UDim2.fromOffset(0, 480), Parent = XYZ.Pages[2],
})
local Graph = new("Frame", {
Position = UDim2.fromOffset(20, 10), Size = UDim2.fromOffset(766, 170),
BackgroundColor3 = T.Card, BackgroundTransparency = .1, Parent = NetScroll,
}, { corner(12), stroke(T.Accent, 1, .78) })
bindTr(mkLabel(Graph, "", 16, T.Text, Bold, { Position = UDim2.fromOffset(16, 14) }), "Ping History", "กราฟประวัติค่า Ping")
XYZ.GraphPing = mkLabel(Graph, "-- ms", 14, T.Accent, Medium, {
Position = UDim2.new(1, -216, 0, 16), Size = UDim2.fromOffset(200, 18), TextXAlignment = Enum.TextXAlignment.Right,
})
local BarsHolder = new("Frame", { Position = UDim2.fromOffset(16, 48), Size = UDim2.new(1, -32, 0, 106), BackgroundTransparency = 1, Parent = Graph })
XYZ.BARS, XYZ.PingHist, XYZ.Bars = 40, {}, {}
for i = 1, XYZ.BARS do
XYZ.Bars[i] = new("Frame", {
AnchorPoint = Vector2.new(0, 1), Position = UDim2.new((i - 1) / XYZ.BARS, 2, 1, 0),
Size = UDim2.new(1 / XYZ.BARS, -4, .04, 0), BackgroundColor3 = T.Accent, BorderSizePixel = 0,
Parent = BarsHolder,
}, { corner(3) })
end
XYZ.NL = {}
for i, d in ipairs({
{ "Connection", "Connection", "การเชื่อมต่อ", "globe" },
{ "Traffic", "Traffic", "ทราฟฟิกข้อมูล", "pulse" },
{ "Server", "Server", "เซิร์ฟเวอร์", "server" },
{ "Client", "Client", "เครื่องผู้ใช้", "monitor" },
}) do
local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
local _, lines = infoCard(NetScroll, d[2], d[3], d[4], 3, 20 + col * 391, 196 + row * 140)
XYZ.NL[d[1]] = lines
end
end
function XYZ.JumpToSection(secKey)
local cat = XYZ.CatPages[secKey]
if cat then
XYZ.SwitchTab(cat.tabIdx)
if cat.scroll then
task.defer(function()
tween(cat.scroll, .25, { CanvasPosition = Vector2.new(0, 0) })
end)
end
return
end
if not XYZ.PageKeyOfSection[secKey] and not Core.SectionObj[secKey] then
XYZ.EnsureAllPagesBuilt()
end
local pageKey = XYZ.PageKeyOfSection[secKey]
local targetCat = pageKey and XYZ.CatPages[pageKey]
local obj = Core.SectionObj[secKey]
if targetCat then
XYZ.SwitchTab(targetCat.tabIdx)
if targetCat.scroll and obj and obj.Parent then
task.defer(function()
local targetY = obj.AbsolutePosition.Y - targetCat.scroll.AbsolutePosition.Y + targetCat.scroll.CanvasPosition.Y - 8
tween(targetCat.scroll, .32, { CanvasPosition = Vector2.new(0, math.max(0, targetY)) })
end)
end
elseif XYZ.CompScroll and obj and obj.Parent then
task.defer(function()
local targetY = obj.AbsolutePosition.Y - XYZ.CompScroll.AbsolutePosition.Y + XYZ.CompScroll.CanvasPosition.Y - 8
tween(XYZ.CompScroll, .32, { CanvasPosition = Vector2.new(0, math.max(0, targetY)) })
end)
end
end
end)()
;(function()
local h = XYZ._h
local T, Core = XYZ.Theme, XYZ.Core
local new, corner, stroke, tween = h.new, h.corner, h.stroke, h.tween
local bindTr, mkLabel, icon, ripple = h.bindTr, h.mkLabel, h.icon, h.ripple
local Bold, Medium = h.Bold, h.Medium
local openDropdownClosers = {}
local function nextOrder()
XYZ._compOrder = (XYZ._compOrder or 0) + 1
return XYZ._compOrder
end
local function compBase(ht)
return new("Frame", {
LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, ht),
BackgroundColor3 = T.Card, BackgroundTransparency = .22, Parent = XYZ.CompScroll,
}, { corner(10), stroke(T.Accent, 1, .88) })
end
function XYZ.Section(enText, thText, key)
local row = new("Frame", {
LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 28),
BackgroundTransparency = 1, Parent = XYZ.CompScroll,
})
if key then
Core.SectionObj[key] = row
if XYZ.ActivePageKey then XYZ.PageKeyOfSection[key] = XYZ.ActivePageKey end
end
new("Frame", {
Position = UDim2.fromOffset(0, 6), Size = UDim2.fromOffset(3, 14),
BackgroundColor3 = T.Accent, BorderSizePixel = 0, Parent = row,
}, { corner(2) })
local lbl = mkLabel(row, "", 13, T.Accent, Bold, {
Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -12, 0, 20),
})
bindTr(lbl, enText, thText or enText)
return row
end
function XYZ.Toggle(enText, thText, defaultOrGet, cb)
local getFn = (type(defaultOrGet) == "function") and defaultOrGet or nil
local state = getFn and (getFn() == true) or (defaultOrGet == true)
local f = compBase(50)
bindTr(mkLabel(f, "", 14, T.Text, Medium, {
Position = UDim2.fromOffset(16, 14), Size = UDim2.new(1, -90, 0, 22), TextTruncate = Enum.TextTruncate.AtEnd,
}), enText, thText or enText)
local isTouchSw = UserInputService.TouchEnabled
local swW = isTouchSw and 48 or 44
local swH = isTouchSw and 24 or 22
local knobSz = isTouchSw and 18 or 16
local sw = new("TextButton", {
Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, .5),
Position = UDim2.new(1, -16, .5, 0), Size = UDim2.fromOffset(swW, swH),
BackgroundColor3 = T.Dark, Parent = f,
}, { corner(math.floor(swH / 2)), stroke(T.Accent, 1, .82) })
local knob = new("Frame", {
AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 3, .5, 0),
Size = UDim2.fromOffset(knobSz, knobSz), BackgroundColor3 = T.Sub, Parent = sw,
}, { corner(math.floor(knobSz / 2)) })
local function render(t)
tween(sw, t, { BackgroundColor3 = state and T.Accent or T.Dark })
tween(knob, t, {
Position = state and UDim2.new(1, -(knobSz + 3), .5, 0) or UDim2.new(0, 3, .5, 0),
BackgroundColor3 = state and T.White or T.Sub,
}, Enum.EasingStyle.Back)
end
render(0)
sw.MouseButton1Click:Connect(function()
state = not state
render(.25)
if cb then task.spawn(function() pcall(cb, state); S.save() end) end
end)
local function setFn(newVal)
local nv = (newVal == true)
if nv ~= state then state = nv; render(.22) end
end
if getFn then
table.insert(S.VUI.refreshHooks, function() setFn(getFn()) end)
end
return setFn
end
function XYZ.Slider(enText, thText, min, max, defaultOrGet, suffix, cb, stepVal, releaseCb)
local getFn = (type(defaultOrGet) == "function") and defaultOrGet or nil
local curVal = tonumber(getFn and getFn() or defaultOrGet) or min
stepVal = stepVal or 1
local f = compBase(64)
bindTr(mkLabel(f, "", 14, T.Text, Medium, {
Position = UDim2.fromOffset(16, 10), Size = UDim2.new(1, -120, 0, 20), TextTruncate = Enum.TextTruncate.AtEnd,
}), enText, thText or enText)
local valLbl = mkLabel(f, tostring(curVal) .. (suffix or ""), 13, T.Accent, Bold, {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 10),
Size = UDim2.fromOffset(100, 20), TextXAlignment = Enum.TextXAlignment.Right,
})
local hitArea = new("TextButton", {
Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
Position = UDim2.fromOffset(16, 36), Size = UDim2.new(1, -32, 0, 22), Parent = f,
})
local track = new("Frame", {
Position = UDim2.new(0, 0, 0.5, -2), Size = UDim2.new(1, 0, 0, 4),
BackgroundColor3 = T.Dark, Parent = hitArea,
}, { corner(2) })
local initRatio = math.clamp((curVal - min) / math.max(1, max - min), 0, 1)
local fill = new("Frame", {
Size = UDim2.fromScale(initRatio, 1), BackgroundColor3 = T.Accent, BorderSizePixel = 0, Parent = track,
}, { corner(2) })
local knob = new("Frame", {
AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(1, .5),
Size = UDim2.fromOffset(14, 14), BackgroundColor3 = T.White, Parent = fill,
}, { corner(7), stroke(T.Accent, 1.5, .15) })
local dragging, dragInput = false, nil
local myScroll = XYZ.CompScroll
local function renderVal(v, t)
local clamped = math.clamp(tonumber(v) or min, min, max)
local rel = math.clamp((clamped - min) / math.max(1, max - min), 0, 1)
if t and t > 0 then
tween(fill, t, { Size = UDim2.fromScale(rel, 1) })
else
fill.Size = UDim2.fromScale(rel, 1)
end
valLbl.Text = tostring(clamped) .. (suffix or "")
curVal = clamped
end
local function setFromPx(px)
local rel = math.clamp((px - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
local raw = min + (max - min) * rel
local snapped = min + math.floor(((raw - min) / stepVal) + 0.5) * stepVal
snapped = math.clamp(math.floor(snapped + 0.5), min, max)
if snapped ~= curVal then
renderVal(snapped, .08)
if cb then pcall(cb, snapped) end
end
end
local function releaseSlider()
if not dragging then return end
dragging, dragInput = false, nil
if myScroll and myScroll.Parent then myScroll.ScrollingEnabled = true end
tween(knob, .2, { Size = UDim2.fromOffset(16, 16) })
if releaseCb then pcall(releaseCb, curVal) end
S.save()
end
hitArea.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging, dragInput = true, input
if myScroll and myScroll.Parent then myScroll.ScrollingEnabled = false end
tween(knob, .2, { Size = UDim2.fromOffset(20, 20) })
setFromPx(input.Position.X)
input.Changed:Connect(function()
if (input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel) and dragInput == input then
releaseSlider()
end
end)
end
end)
XYZ.Bind(UserInputService.InputChanged, function(input)
if dragging and (input == dragInput or (dragInput and dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
setFromPx(input.Position.X)
end
end)
XYZ.Bind(UserInputService.InputEnded, function(input)
if dragging and (input == dragInput or (dragInput and dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then
releaseSlider()
end
end)
XYZ.Bind(UserInputService.WindowFocusReleased, releaseSlider)
XYZ.Bind(XYZ.Main:GetPropertyChangedSignal("Visible"), function()
if not XYZ.Main.Visible then releaseSlider() end
end)
if getFn then
table.insert(S.VUI.refreshHooks, function()
if not dragging then
local realV = tonumber(getFn()) or min
if realV ~= curVal then renderVal(realV, .15) end
end
end)
end
return function(v) renderVal(v, .15) end
end
function XYZ.Button(enText, thText, iconName, cb, isDanger)
local baseCol = isDanger and Color3.fromRGB(42, 16, 22) or T.Card
local hoverCol = isDanger and Color3.fromRGB(78, 24, 34) or T.Dark
local strokeCol = isDanger and T.Red or T.Accent
local b = new("TextButton", {
LayoutOrder = nextOrder(), Text = "", AutoButtonColor = false,
Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = baseCol, BackgroundTransparency = .1, Parent = XYZ.CompScroll,
}, { corner(10), stroke(strokeCol, 1, isDanger and .5 or .82) })
icon(iconName or "bolt", b, 18, isDanger and T.Red or T.Accent, UDim2.fromOffset(16, 14))
bindTr(mkLabel(b, "", 14, T.Text, Medium, {
Position = UDim2.fromOffset(44, 13), Size = UDim2.new(1, -84, 0, 20), TextTruncate = Enum.TextTruncate.AtEnd,
}), enText, thText or enText)
icon("chevRight", b, 14, T.Dim, UDim2.new(1, -30, 0, 16))
b.MouseEnter:Connect(function() tween(b, .2, { BackgroundColor3 = hoverCol }) end)
b.MouseLeave:Connect(function() tween(b, .2, { BackgroundColor3 = baseCol }) end)
b.MouseButton1Click:Connect(function() ripple(b); if cb then task.spawn(cb) end end)
return b
end
function XYZ.Selector(enText, thText, options, defaultIdx, cb)
local idx = defaultIdx or 1
local b = new("TextButton", {
LayoutOrder = nextOrder(), Text = "", AutoButtonColor = false,
Size = UDim2.new(1, 0, 0, 50), BackgroundColor3 = T.Card, BackgroundTransparency = .1, Parent = XYZ.CompScroll,
}, { corner(10), stroke(T.Accent, 1, .82) })
bindTr(mkLabel(b, "", 14, T.Text, Medium, {
Position = UDim2.fromOffset(16, 14), Size = UDim2.new(.48, 0, 0, 22), TextTruncate = Enum.TextTruncate.AtEnd,
}), enText, thText or enText)
local badge = mkLabel(b, tostring(options[idx]), 13, T.Accent, Bold, {
AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -38, .5, 0),
Size = UDim2.new(.44, 0, 0, 22), TextXAlignment = Enum.TextXAlignment.Right,
TextTruncate = Enum.TextTruncate.AtEnd,
})
icon("chevRight", b, 14, T.Dim, UDim2.new(1, -28, 0, 18))
b.MouseEnter:Connect(function() tween(b, .2, { BackgroundColor3 = T.Dark }) end)
b.MouseLeave:Connect(function() tween(b, .2, { BackgroundColor3 = T.Card }) end)
b.MouseButton1Click:Connect(function()
ripple(b)
idx = (idx % #options) + 1
badge.Text = tostring(options[idx])
if cb then task.spawn(cb, options[idx], idx) end
end)
return function() return options[idx], idx end, function(newIdx)
idx = newIdx
badge.Text = tostring(options[idx])
end
end
function XYZ.Dropdown(enText, thText, options, getFn, setFn, optsCfg)
local actionMode = type(optsCfg) == "table" and optsCfg.actionMode == true
local placeholder = type(optsCfg) == "table" and optsCfg.placeholder or "เลือก..."
local row = compBase(50)
bindTr(mkLabel(row, "", 14, T.Text, Medium, {
Position = UDim2.fromOffset(16, 14), Size = UDim2.new(0.46, 0, 0, 22), TextTruncate = Enum.TextTruncate.AtEnd,
}), enText, thText or enText)
local boxBtn = new("TextButton", {
Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, .5),
Position = UDim2.new(1, -14, .5, 0), Size = UDim2.new(0.48, -10, 0, 32),
BackgroundColor3 = T.Dark, Parent = row,
}, { corner(8), stroke(T.Accent, 1, .6) })
local curLbl = mkLabel(boxBtn, placeholder, 12, T.Accent, Bold, {
Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -28, 1, 0),
TextTruncate = Enum.TextTruncate.AtEnd,
})
local chev = icon("chevDown", boxBtn, 12, T.Sub, UDim2.new(1, -20, 0.5, -6))
local getOptionsFn = type(optsCfg) == "table" and optsCfg.getOptions or nil
local curOptions = options or {}
local maxVisOpt = UserInputService.TouchEnabled and 6 or 7
local visCount = math.min(#curOptions, maxVisOpt)
local targetH = visCount * 32 + 10
local drawer = new("ScrollingFrame", {
LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 0),
CanvasSize = UDim2.fromOffset(0, #curOptions * 32 + 10),
ScrollingEnabled = true, ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
ScrollBarThickness = (#curOptions > maxVisOpt) and (UserInputService.TouchEnabled and 5 or 3) or 0, ScrollBarImageColor3 = T.Accent,
BackgroundColor3 = T.Side, BorderSizePixel = 0, ClipsDescendants = true,
Visible = false, Parent = XYZ.CompScroll,
}, {
corner(10), stroke(T.Accent, 1, .6),
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }),
new("UIPadding", { PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }),
})
local optBtns, isOpen, animSeq = {}, false, 0
local function refreshLabel()
if actionMode then
curLbl.Text = placeholder
return
end
local curKey = getFn and getFn()
local found = tostring(curKey or placeholder)
for _, opt in ipairs(curOptions) do
local k = type(opt) == "table" and opt.key or opt
local l = type(opt) == "table" and opt.label or opt
local active = (k == curKey)
if active then found = l end
local ob = optBtns[k]
if ob then
ob.BackgroundColor3 = active and T.Dark or T.Side
ob.TextColor3 = active and T.Accent or T.Sub
end
end
curLbl.Text = found
end
local function setOpen(open)
if isOpen == open then return end
isOpen = open
animSeq += 1
local mySeq = animSeq
tween(chev, .18, { Rotation = open and 180 or 0 })
if open then
drawer.Visible = true
tween(drawer, .22, { Size = UDim2.new(1, 0, 0, targetH) })
else
tween(drawer, .16, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
task.delay(0.17, function()
if animSeq == mySeq and not isOpen and drawer.Parent then drawer.Visible = false end
end)
end
end
local function closeSelf() setOpen(false) end
table.insert(openDropdownClosers, closeSelf)
local function buildDrawerOptions(optsList)
curOptions = optsList or {}
table.clear(optBtns)
for _, ch in ipairs(drawer:GetChildren()) do
if ch:IsA("TextButton") then ch:Destroy() end
end
visCount = math.min(math.max(#curOptions, 1), maxVisOpt)
targetH = visCount * 32 + 10
drawer.CanvasSize = UDim2.fromOffset(0, math.max(#curOptions, 1) * 32 + 10)
drawer.ScrollBarThickness = (#curOptions > maxVisOpt) and (UserInputService.TouchEnabled and 5 or 3) or 0
for i, opt in ipairs(curOptions) do
local k = type(opt) == "table" and opt.key or opt
local l = type(opt) == "table" and opt.label or opt
local ob = new("TextButton", {
LayoutOrder = i, Size = UDim2.new(1, 0, 0, 30),
BackgroundColor3 = T.Side, BorderSizePixel = 0,
Text = "  " .. tostring(l), TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Left,
Font = Medium, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
AutoButtonColor = false, Parent = drawer,
}, { corner(6) })
if not actionMode then optBtns[k] = ob end
ob.MouseEnter:Connect(function() tween(ob, .12, { BackgroundColor3 = T.Dark }) end)
ob.MouseLeave:Connect(function()
local bg = (not actionMode and getFn and getFn() == k) and T.Dark or T.Side
tween(ob, .14, { BackgroundColor3 = bg })
end)
ob.MouseButton1Click:Connect(function()
closeSelf()
if setFn then task.spawn(setFn, k, l, opt) end
refreshLabel()
S.save()
end)
end
end
buildDrawerOptions(curOptions)
boxBtn.MouseButton1Click:Connect(function()
local nextOpen = not isOpen
if nextOpen then
if getOptionsFn then
local okO, dynOpts = pcall(getOptionsFn)
if okO and type(dynOpts) == "table" then
buildDrawerOptions(dynOpts)
end
end
for _, fn in ipairs(openDropdownClosers) do
if fn ~= closeSelf then pcall(fn) end
end
end
setOpen(nextOpen)
refreshLabel()
end)
refreshLabel()
table.insert(S.VUI.refreshHooks, refreshLabel)
return boxBtn
end
function XYZ.Input(enText, thText, placeholder, getFn, btnEn, btnTh, onSubmit, autoCommitOnBlur)
local row = compBase(52)
bindTr(mkLabel(row, "", 13, T.Text, Medium, {
Position = UDim2.fromOffset(16, 15), Size = UDim2.new(0.34, 0, 0, 22), TextTruncate = Enum.TextTruncate.AtEnd,
}), enText, thText or enText)
local lastSynced = tostring((getFn and getFn()) or "")
local box = new("TextBox", {
Position = UDim2.new(0.35, 4, 0.5, -15), Size = UDim2.new(0.65, -106, 0, 30),
BackgroundColor3 = T.Dark, ClipsDescendants = true,
PlaceholderText = placeholder or "", Text = lastSynced,
TextColor3 = T.Text, PlaceholderColor3 = T.Dim,
TextXAlignment = Enum.TextXAlignment.Left, Font = Medium, TextSize = 12,
ClearTextOnFocus = false, Parent = row,
}, {
corner(7), stroke(T.Accent, 1, .65),
new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
})
local btn = new("TextButton", {
AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -14, .5, 0),
Size = UDim2.fromOffset(80, 30), BackgroundColor3 = T.Dark,
Text = "", TextColor3 = T.Accent, Font = Bold, TextSize = 12,
AutoButtonColor = false, Parent = row,
}, { corner(7), stroke(T.Accent, 1, .45) })
bindTr(btn, btnEn or "Apply", btnTh or btnEn or "ตกลง")
btn.MouseEnter:Connect(function() tween(btn, .14, { BackgroundColor3 = T.Blue }) end)
btn.MouseLeave:Connect(function() tween(btn, .14, { BackgroundColor3 = T.Dark }) end)
local function commit(quiet)
if onSubmit then task.spawn(onSubmit, box.Text, box, quiet == true) end
lastSynced = tostring((getFn and getFn()) or box.Text or "")
S.save()
end
btn.MouseButton1Click:Connect(function()
ripple(btn)
commit(false)
end)
box.FocusLost:Connect(function(enterPressed)
if enterPressed then
commit(false)
elseif autoCommitOnBlur and box.Text ~= lastSynced then
commit(true)
end
end)
if getFn then
table.insert(S.VUI.refreshHooks, function()
local realTxt = tostring(getFn() or "")
if realTxt ~= lastSynced then
lastSynced = realTxt
if not box:IsFocused() then box.Text = realTxt end
end
end)
end
return box
end
function XYZ.Info(enText, thText, getFn)
local row = compBase(44)
bindTr(mkLabel(row, "", 13, T.Sub, Medium, {
Position = UDim2.fromOffset(16, 11), Size = UDim2.new(0.42, 0, 0, 22), TextTruncate = Enum.TextTruncate.AtEnd,
}), enText, thText or enText)
local val = mkLabel(row, tostring(getFn()), 13, T.Accent, Bold, {
AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -16, .5, 0),
Size = UDim2.new(0.56, -16, 0, 22), TextXAlignment = Enum.TextXAlignment.Right,
TextTruncate = Enum.TextTruncate.AtEnd,
})
table.insert(S.VUI.refreshHooks, function()
local nextTxt = tostring(getFn())
if val.Text ~= nextTxt then val.Text = nextTxt end
end)
return val
end
function XYZ.Keybind(enText, thText, getFn, setFn)
local row = compBase(48)
bindTr(mkLabel(row, "", 14, T.Text, Medium, {
Position = UDim2.fromOffset(16, 13), Size = UDim2.new(1, -148, 0, 22), TextTruncate = Enum.TextTruncate.AtEnd,
}), enText, thText or enText)
local btn = new("TextButton", {
AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -14, .5, 0),
Size = UDim2.fromOffset(122, 30), BackgroundColor3 = T.Dark,
Text = "[ " .. tostring(getFn()) .. " ]", TextColor3 = T.Accent, Font = Bold, TextSize = 12,
AutoButtonColor = false, Parent = row,
}, { corner(7), stroke(T.Accent, 1, .5) })
local listening, kbConn = false, nil
local function cancelListen()
listening = false
if kbConn and kbConn.Connected then kbConn:Disconnect(); kbConn = nil end
btn.Text = "[ " .. tostring(getFn()) .. " ]"
btn.TextColor3 = T.Accent
end
btn.MouseButton1Click:Connect(function()
if listening then cancelListen(); return end
if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
XYZ.Notify("REZERO HUB", trText("Tap the floating REZERO icon on mobile to toggle menu", "บนมือถือแตะไอคอน REZERO ลอยตัวเพื่อพับ/เปิดเมนู (กดตรงนี้อีกครั้งเพื่อยกเลิก)"), T.Yellow)
end
listening = true
btn.Text = "[ ... ]"
btn.TextColor3 = T.Yellow
kbConn = UserInputService.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
if kbConn and kbConn.Connected then kbConn:Disconnect(); kbConn = nil end
listening = false
if setFn then pcall(setFn, input.KeyCode.Name) end
btn.Text = "[ " .. tostring(input.KeyCode.Name) .. " ]"
btn.TextColor3 = T.Accent
S.save()
elseif input.UserInputType == Enum.UserInputType.Touch then
task.defer(function()
if listening then cancelListen() end
end)
end
end)
S.trackConn(kbConn)
end)
XYZ.Bind(XYZ.Main:GetPropertyChangedSignal("Visible"), function()
if not XYZ.Main.Visible and listening then cancelListen() end
end)
table.insert(S.VUI.refreshHooks, function()
if not listening then
local txt = "[ " .. tostring(getFn()) .. " ]"
if btn.Text ~= txt then btn.Text = txt end
end
end)
return btn
end
end)()
;(function()
local h = XYZ._h
local T, Core = XYZ.Theme, XYZ.Core
local trText = h.trText
local Cfg = S.Cfg
function XYZ.SetLanguage(lang, silent)
Core.Lang = (lang == "EN") and "EN" or "TH"
Cfg.UILang = Core.Lang
XYZ.LangPill.Text = Core.Lang
for _, entry in ipairs(XYZ.Tr) do
if entry.obj and entry.obj.Parent then
entry.obj[entry.prop] = trText(entry.en, entry.th)
end
end
if XYZ.SubLbl and h.getSubTextForTab then
XYZ.SubLbl.Text = h.getSubTextForTab(Core.CurrentTab)
end
if XYZ.SyncLangSelector then XYZ.SyncLangSelector(Core.Lang == "TH" and 1 or 2) end
if not silent then
S.save()
XYZ.Notify("REZERO HUB", Core.Lang == "TH" and "เปลี่ยนภาษา UI เป็น ภาษาไทย แล้ว" or "Switched UI language to English", T.Accent)
end
end
local pFish = XYZ.AddCategoryPage("FISH", "Fishing", "ตกปลา", "Auto fish, offshore boat & sell fish", "ตกปลาริมฝั่ง · ทวีนตกปลา · ขายปลา · ซื้อเบ็ด")
local pMine = XYZ.AddCategoryPage("MINE", "Cave Mine", "ขุดแร่ (ถ้ำ)", "Auto cave mine, presets & pickaxe", "ขุดแร่ถ้ำหลัก · ความเนียน · อีเต้อ & กรองแร่")
local pRed = XYZ.AddCategoryPage("REDCLIFF", "Red Cliff Mine", "เหมืองผาแดง", "High-tier ores & pickaxe forging", "ขุดแร่ผาแดง · เล็กไหล/พญานาค · ตีบวกอีเต้อ")
local pJobs = XYZ.AddCategoryPage("JOBS", "Wood / Rice / Cane", "ตัดไม้ · นา · อ้อย", "Pine woodcutting, temple sweep & rice", "ตัดไม้สน · กวาดลานวัด · ทำนาข้าว · ตัดอ้อย")
local pFarmJobs = XYZ.AddCategoryPage("FARMJOBS", "Special Jobs", "งานฟาร์มพิเศษ", "Delivery, salt farm, traps, herbs & more", "ส่งของ · นาเกลือ · ไซ · สมุนไพร · หลุมศพ · ช้าง")
local pHunt = XYZ.AddCategoryPage("HUNTING", "Hunting & Bosses", "ล่าสัตว์ & บอส", "Boar, deer, croc, tiger & world bosses", "หมูป่า · กวาง · จระเข้ · เสือ · ผีเปรต · บอสโลก")
local pTitle = XYZ.AddCategoryPage("TITLEFARM", "Title Farm (Demon)", "ปั้มฉายา (อสูร)", "Auto PvE Monster & Boss titles (Demon I-V)", "ปั้มฉายาเส้นทางอสูรคลั่ง · เฉพาะมอนสเตอร์และบอส")
local pAim = XYZ.AddCategoryPage("AIMBOT", "Aimbot & GunShop", "ช่วยเล็ง & อาวุธ", "Silent aim, FOV circle & weapon shop", "ช่วยเล็ง (ปืน+ธนู) · วง FOV · ร้านอาวุธ & กระสุน")
local pAimFilter = XYZ.AddCategoryPage("AIMFILTER", "Aim Filter & List", "คัดกรองเป้า & รายชื่อ", "Whitelist ignore list, Police/Criminal filter & Faction ESP", "ตั้งรายชื่อห้ามล็อคเป้า · ยิงเฉพาะตำรวจ/โจร · โชว์ยศบน ESP")
local pTrain = XYZ.AddCategoryPage("TRAINMED", "Train & Magic", "ฝึกวิชา & อาคม", "Cultivation dojo, spells & meditation", "ฝึกวิชากาย · อาคม · นั่งสมาธิ")
local pEsp = XYZ.AddCategoryPage("ESP", "ESP Vision", "มองทะลุ (ESP)", "Players, animals, bosses, ores & NPCs", "ผู้เล่น · สัตว์ · บอสโลก · แร่ · สมุนไพร · NPC")
local pShop = XYZ.AddCategoryPage("SHOPCODE", "Shop & Lottery", "ร้านค้า · หวย · โค้ด", "Auto sell, bag upgrade, lottery & codes", "ขายของ · อัปย่าม · รางวัลรายวัน · หวย · โค้ด")
local pGacha = XYZ.AddCategoryPage("GACHA", "Gacha & Merchant", "สุ่มกาชา & ลงทุน", "Amulet shop, Naga shrine & merchant", "สุ่มพระเครื่อง · สุ่มภูเขานาคา · ลงทุนพ่อค้าเร่")
local pTravel = XYZ.AddCategoryPage("TRAVEL", "Travel & Warp", "วาร์ป & เดินทาง", "Horse, boat speed & categorized POIs", "ม้า · เรือ · ตั้งจุดเกิด · ค้นหาวาร์ป 75+ จุด")
local pVisuals = XYZ.AddCategoryPage("VISUALS", "Visuals & QoL", "ภาพ & ตัวละคร", "FPS boost, visuals, movement, food & safety", "ลดแลค · สว่าง · ปลอมชื่อ · กินข้าว/น้ำ · กันแอดมิน")
local pUI = XYZ.AddCategoryPage("INTERFACE", "Settings & UI", "ตั้งค่า & Config", "Language, rainbow border, scale & config", "ภาษา UI · ไฟขอบรุ้ง · ขนาด · แชร์/รีเซ็ต Config")
XYZ.DefaultNav = XYZ.AddNavSection("layers", "Overview", "ภาพรวม", {
{ "home", "Home", "หน้าหลัก", function() XYZ.SwitchTab(1) end },
{ "pulse", "Network", "เครือข่าย", function() XYZ.SwitchTab(2) end },
}, true)
XYZ.TabNavs[1] = XYZ.DefaultNav[1]
XYZ.TabNavs[2] = XYZ.DefaultNav[2]
local navFarm = XYZ.AddNavSection("bolt", "Fishing & Mine", "ตกปลา & ขุดแร่", {
{ "bolt", "Fishing", "ตกปลา", function() XYZ.JumpToSection("FISH") end },
{ "layers", "Cave Mine", "ขุดแร่ (ถ้ำ)", function() XYZ.JumpToSection("MINE") end },
{ "bolt", "Red Cliff", "เหมืองผาแดง", function() XYZ.JumpToSection("REDCLIFF") end },
}, true)
XYZ.TabNavs[pFish] = navFarm[1]
XYZ.TabNavs[pMine] = navFarm[2]
XYZ.TabNavs[pRed] = navFarm[3]
local navJobs = XYZ.AddNavSection("notes", "Jobs & Farm", "งาน & ฟาร์ม", {
{ "notes", "Wood/Rice/Cane", "ไม้ · นา · อ้อย", function() XYZ.JumpToSection("JOBS") end },
{ "layers", "Special Jobs", "งานส่งของ/นาเกลือ", function() XYZ.JumpToSection("FARMJOBS") end },
}, true)
XYZ.TabNavs[pJobs] = navJobs[1]
XYZ.TabNavs[pFarmJobs] = navJobs[2]
local navCombat = XYZ.AddNavSection("shield", "Combat & Train", "ต่อสู้ & ฝึก", {
{ "shield", "Hunting/Boss", "ล่าสัตว์ & บอส", function() XYZ.JumpToSection("HUNTING") end },
{ "star", "Title Farm", "ปั้มฉายา (อสูร)", function() XYZ.JumpToSection("TITLEFARM") end },
{ "bolt", "Aimbot/Guns", "ช่วยเล็ง & อาวุธ", function() XYZ.JumpToSection("AIMBOT") end },
{ "shield", "Aim Filter/List", "รายชื่อห้ามล็อค/โจร-ตร.", function() XYZ.JumpToSection("AIMFILTER") end },
{ "sun", "Train/Magic", "ฝึกวิชา & อาคม", function() XYZ.JumpToSection("TRAINMED") end },
{ "monitor","ESP Vision", "มองทะลุ (ESP)", function() XYZ.JumpToSection("ESP") end },
}, true)
XYZ.TabNavs[pHunt] = navCombat[1]
XYZ.TabNavs[pTitle] = navCombat[2]
XYZ.TabNavs[pAim] = navCombat[3]
XYZ.TabNavs[pAimFilter] = navCombat[4]
XYZ.TabNavs[pTrain] = navCombat[5]
XYZ.TabNavs[pEsp] = navCombat[6]
local navShop = XYZ.AddNavSection("pin", "Economy & Warp", "ร้านค้า & วาร์ป", {
{ "star", "Shop/Lottery", "ขาย · ย่าม · หวย", function() XYZ.JumpToSection("SHOPCODE") end },
{ "bolt", "Gacha/Bank", "สุ่มกาชา & ลงทุน", function() XYZ.JumpToSection("GACHA") end },
{ "pin", "Travel/Route", "จุดเดินทางสำคัญ", function() XYZ.JumpToSection("TRAVEL") end },
}, true)
XYZ.TabNavs[pShop] = navShop[1]
XYZ.TabNavs[pGacha] = navShop[2]
XYZ.TabNavs[pTravel] = navShop[3]
local navSys = XYZ.AddNavSection("gear", "System", "ระบบ", {
{ "palette", "Visuals", "ภาพ & ตัวละคร", function() XYZ.JumpToSection("VISUALS") end },
{ "gear", "Settings", "ตั้งค่า & UI", function() XYZ.JumpToSection("INTERFACE") end },
}, true)
XYZ.TabNavs[pVisuals] = navSys[1]
XYZ.TabNavs[pUI] = navSys[2]
XYZ.RegisterPageBuilder(pFish, function()
XYZ.SetCategoryTarget("FISH")
XYZ.Section("FISHING (SHORE & MINIGAME)", "ตกปลาริมฝั่งอัตโนมัติ", "FISH")
XYZ.Toggle("Auto Fish (Shore)", "เปิดตกปลาริมฝั่งอัตโนมัติ", function() return Cfg.AutoFish end, function(v)
Cfg.AutoFish = v
if v then
if S.mode then S.setMode(S.mode, false) end
Cfg.AutoFish = true
Cfg.FishBoat = false
Cfg.AutoCastNet = false
Cfg.NagaFangAuto = false
Cfg.NagaScaleAuto = false
Cfg.NagaDropsAuto = false
Cfg.TitleDemonAuto = false
Cfg.AutoFindMonk = false
if S.clearHuntToggles then S.clearHuntToggles(false) end
S.Fish.auto.caught, S.Fish.auto.lost = 0, 0
S.VUI.setStatus("เริ่มทำงาน: ตกปลาริมฝั่ง")
if S.Fish.equipBestRod then task.spawn(S.Fish.equipBestRod) end
else
S.Fish.auto.release()
S.VUI.setStatus("พร้อมใช้งาน")
end
S.VUI.refreshAll()
end)
XYZ.Toggle("Auto Cast Rod", "เหวี่ยงเบ็ดเองอัตโนมัติ", function() return Cfg.AutoFishCast end, function(v)
Cfg.AutoFishCast = v
S.VUI.setStatus(v and "เปิดเหวี่ยงเบ็ดอัตโนมัติ" or "ปิดเหวี่ยงอัตโนมัติ — รอเหวี่ยงเอง")
end)
XYZ.Toggle("Lock Shore Fishing Spot", "ล็อคจุดยืนตกปลา (ขายเสร็จกลับมายืนจุดเดิมตลอด)", function() return Cfg.FishLockSpot == true end, function(v)
Cfg.FishLockSpot = v
if v then
local okL, msgL = S.Fish.auto.lockSpotHere()
if not okL then
Cfg.FishLockSpot = false
end
S.VUI.notify(msgL or "ล็อคจุดยืนตกปลาแล้ว", 3)
else
S.VUI.notify("ปลดล็อคจุดยืนตกปลาแล้ว (หาจุดริมน้ำอัตโนมัติ)", 2.5)
end
S.VUI.refreshAll()
S.save()
end)
XYZ.Button("Set Locked Shore Spot (Here)", "อัปเดตจุดล็อคตกปลาริมน้ำ = ตำแหน่งที่ยืนตอนนี้", "pin", function()
local okL, msgL = S.Fish.auto.lockSpotHere()
S.VUI.notify(msgL or (okL and "อัปเดตจุดล็อคตกปลาแล้ว" or "ตั้งจุดไม่สำเร็จ"), 3)
S.VUI.refreshAll()
end)
XYZ.Info("Locked Shore Spot", "สถานะจุดล็อคตกปลาริมฝั่ง", function()
if Cfg.FishLockSpot == true and type(Cfg.FishLockSpotCF) == "table" and tonumber(Cfg.FishLockSpotCF.x) then
return string.format("ล็อคไว้ (%d, %d, %d)", math.floor(tonumber(Cfg.FishLockSpotCF.x) + 0.5), math.floor(tonumber(Cfg.FishLockSpotCF.y) + 0.5), math.floor(tonumber(Cfg.FishLockSpotCF.z) + 0.5))
end
return "ยังไม่ล็อค (ขยับตามริมน้ำอัตโนมัติ)"
end)
local rodOpts = { { key = "", label = "ดีที่สุดที่มี (อัตโนมัติ)" } }
for _, rd in ipairs(S.rodDB) do
table.insert(rodOpts, { key = rd.id, label = rd.nameTh .. " · โชค " .. tostring(rd.luck) })
end
XYZ.Dropdown("Equipped Fishing Rod", "เลือกเบ็ดที่ใช้ตก", rodOpts, function() return Cfg.FishRod end, function(k) Cfg.FishRod = k end)
XYZ.Info("Fishing Status", "สถานะตกปลา", function() return S.Fish.auto.getSummary() end)
XYZ.Button("Equip Best Rod", "หยิบเบ็ดที่ดีที่สุดทันที", "bolt", function()
task.spawn(function()
if S.Fish.equipBestRod then S.Fish.equipBestRod() end
S.VUI.setStatus("สลับเบ็ดที่ดีที่สุดแล้ว")
end)
end)
XYZ.Button("Check FishingGui", "ตรวจสอบหน้าต่างตกปลา", "monitor", function()
S.Fish.auto.dumpGui()
end)
XYZ.Section("OFFSHORE +30% LUCK ZONE", "ตกปลาโซนโชค +30% (ทวีนม้า / เรือ)", "FISH_BOAT")
XYZ.Toggle("Auto Offshore Fish Loop", "เปิดวนลูปทวีนม้าไปตกปลาอัตโนมัติ", function() return Cfg.FishBoat end, function(v)
Cfg.FishBoat = v
if v then
if S.mode then S.setMode(S.mode, false) end
Cfg.FishBoat = true
Cfg.AutoFish = false
Cfg.AutoCastNet = false
Cfg.NagaFangAuto = false
Cfg.NagaScaleAuto = false
Cfg.NagaDropsAuto = false
Cfg.TitleDemonAuto = false
Cfg.AutoFindMonk = false
if S.clearHuntToggles then S.clearHuntToggles(false) end
S.VUI.setStatus("เริ่มทำงาน: ทวีนม้าไปตกปลา")
else
S.Travel.stop(true)
S.Fish.auto.release()
S.VUI.setStatus("พร้อมใช้งาน")
task.spawn(function() pcall(S.Fish.boat.exitCleanly) end)
end
S.VUI.refreshAll()
end)
XYZ.Toggle("Horse Tween to Spot (Off = Row Boat)", "ทวีนม้าไปจุดตกปลา (ปิด = พายเรือ)", function() return Cfg.FishHorseTween == true end, function(v) Cfg.FishHorseTween = v end)
XYZ.Info("Offshore Fish Status", "สถานะทวีนตกปลา", function()
return string.format("%s (รอบ %d)", tostring(S.Fish.boat.status), tonumber(S.Fish.boat.cycles) or 0)
end)
XYZ.Button("Set Custom Spot (Here)", "ตั้งจุดตกปลา = ตำแหน่งที่ยืน", "pin", function()
local ok, msg = S.Fish.boat.setSpot()
S.VUI.notify(msg or (ok and "ตั้งจุดตกปลาเรือแล้ว" or "ตั้งจุดไม่สำเร็จ"), 3)
end)
XYZ.Button("Reset Spot to Default", "คืนค่าจุดตกปลาเริ่มต้น", "expand", function()
S.Fish.boat.spot = S.Fish.boat.defaultSpot
Cfg.FishBoatSpot = false
Cfg.FishBoatCustom = nil
S.save()
S.VUI.notify("รีเซ็ตจุดตกปลาเรือเป็นค่าเริ่มต้นแล้ว", 3)
end)
XYZ.Section("CAST NET FISHING (หว่านแหออโต้)", "หว่านแหจับปลาอัตโนมัติ + ดึงแห Perfect 100%", "FISH_NET")
XYZ.Toggle("Auto Cast Net Loop", "เปิดหว่านแหจับปลาอัตโนมัติ (ถือแห + รอคูลดาวน์ + หว่าน + ดึง Perfect)", function() return Cfg.AutoCastNet end, function(v)
Cfg.AutoCastNet = v
if v then
if S.mode then S.setMode(S.mode, false) end
Cfg.AutoCastNet = true
Cfg.AutoFish = false
Cfg.FishBoat = false
Cfg.NagaFangAuto = false
Cfg.NagaScaleAuto = false
Cfg.NagaDropsAuto = false
Cfg.TitleDemonAuto = false
Cfg.AutoFindMonk = false
if S.clearHuntToggles then S.clearHuntToggles(false) end
S.Fish.auto.release()
S.VUI.setStatus("เริ่มทำงาน: หว่านแหจับปลาอัตโนมัติ")
else
S.Travel.stop(true)
S.VUI.setStatus("พร้อมใช้งาน")
end
S.VUI.refreshAll()
end)
XYZ.Toggle("Auto Perfect Net Pull (Manual Supported)", "ดึงแหอัตโนมัติระดับ Perfect 100% (ทำงานแม้หว่านแหเองด้วยมือ)", function() return Cfg.AutoNetPull ~= false end, function(v)
Cfg.AutoNetPull = v
end)
XYZ.Info("Cast Net Status", "สถานะหว่านแห", function()
return (S.Fish and S.Fish.net and S.Fish.net.getSummary) and S.Fish.net.getSummary() or "-"
end)
XYZ.Section("AUTO SELL & DROP FISH · ROD SHOP", "ขาย & ทิ้งปลาอัตโนมัติ · ซื้อเบ็ดใหม่", "FISH_SELL")
XYZ.Toggle("Auto Sell Fish", "ขายปลาอัตโนมัติเมื่อครบจำนวน", function() return Cfg.FishSellAuto end, function(v) Cfg.FishSellAuto = v end)
XYZ.Slider("Sell Fish At", "จำนวนปลาที่เริ่มไปขาย", 1, 50, function() return Cfg.FishSellAt end, " ตัว", function(v) Cfg.FishSellAt = v end, 1)
XYZ.Toggle("Return After Selling", "ขายเสร็จกลับมาตกที่เดิม", function() return Cfg.FishSellReturn end, function(v) Cfg.FishSellReturn = v end)
XYZ.Toggle("Sell Common Fish", "ขายปลาธรรมดา (Common)", function() return Cfg.FishSellCommon end, function(v) Cfg.FishSellCommon = v end)
XYZ.Toggle("Sell Rare Fish", "ขายปลาหายาก (Rare)", function() return Cfg.FishSellRare end, function(v) Cfg.FishSellRare = v end)
XYZ.Toggle("Sell Epic+ Fish", "ขายปลาล้ำค่า (Epic+)", function() return Cfg.FishSellEpic end, function(v) Cfg.FishSellEpic = v end)
XYZ.Toggle("Auto Drop Fish", "เปิดทิ้งปลาอัตโนมัติ (ไม่เสียเวลากลับไปขาย)", function() return Cfg.FishDropAuto == true end, function(v) Cfg.FishDropAuto = v end)
XYZ.Toggle("Drop Common Fish Only (Keep Rare+)", "ทิ้งเฉพาะปลาธรรมดา (เก็บปลาหายาก/ล้ำค่าไว้)", function() return Cfg.FishDropCommonOnly ~= false end, function(v) Cfg.FishDropCommonOnly = v end)
XYZ.Input("Drop Fish Below Price", "ทิ้งปลาที่ราคาต่ำกว่า (ใช้ร่วมกับปุ่มบน · 0 = ทิ้งทั้งหมดในหมวด)", "ใส่ราคา เช่น 300", function() return tostring(Cfg.FishDropMaxPrice or 0) end, "Set", "ตั้งค่า", function(txt, box, quiet)
local cleaned = tostring(txt or ""):gsub("[^%d%.]", "")
local num = tonumber(cleaned) or 0
Cfg.FishDropMaxPrice = math.max(0, math.floor(num))
if box then box.Text = tostring(Cfg.FishDropMaxPrice) end
S.save()
if not quiet then
S.VUI.notify("ตั้งค่าทิ้งปลาที่ราคาต่ำกว่า " .. tostring(Cfg.FishDropMaxPrice) .. " บาท", 2.5)
end
end, true)
XYZ.Button("Drop Matching Fish Now", "ทิ้งปลาตามเงื่อนไขที่ตั้งตอนนี้ทันที", "alert", function()
task.spawn(function() S.Fish.sell.dropUnwanted(true) end)
end)
XYZ.Info("Fish in Bag", "ปลาในย่าม", function()
local tot, sellable = S.Fish.sell.count()
return string.format("รวม %d (ขายได้ %d)", tot, sellable)
end)
XYZ.Button("Sell Fish Now", "ไปขายปลาตอนนี้ทันที", "bolt", function()
task.spawn(function()
if S.Fish.sell.busy then S.VUI.notify("กำลังขายปลาอยู่", 2) else S.Fish.sell.trip(nil) end
end)
end)
local shopRodOpts = {
{ key = "FishingRod_Forest", label = "เบ็ดป่าพงไพร (80K)" },
{ key = "FishingRod_Thunder", label = "เบ็ดอัสนี (95K)" },
{ key = "FishingRod_Abyss", label = "เบ็ดสมุทรลึก (120K)" },
{ key = "FishingRod_RoyalBamboo", label = "เบ็ดไผ่ทองหลวง (150K)" },
{ key = "FishingRod_Moon", label = "เบ็ดจันทรา (200K)" },
{ key = "FishingRod_Ember", label = "เบ็ดลาวา (250K)" },
{ key = "FishingRod_Frost", label = "เบ็ดน้ำแข็งสีคราม (300K)" },
{ key = "FishingRod_Garuda", label = "เบ็ดครุฑทอง (400K)" },
{ key = "FishingRod_Lotus", label = "เบ็ดดอกบัว (500K)" },
{ key = "FishingRod_Naga", label = "เบ็ดพญานาค (700K)" },
}
XYZ.Dropdown("Select Rod to Buy", "เลือกเบ็ดที่ต้องการซื้อ", shopRodOpts, function() return Cfg.BuyRodTool or "FishingRod_Forest" end, function(k) Cfg.BuyRodTool = k end)
XYZ.Button("Buy Selected Rod Now", "ไปซื้อเบ็ดที่เลือกทันที", "star", function()
task.spawn(function() S.Eco.buyRod(Cfg.BuyRodTool) end)
end)
local shopNetOpts = {
{ key = "CastNet_L1", label = "แหเอ็นมือใหม่ L1 (1,000฿)" },
{ key = "CastNet_L2", label = "แหไนลอนตาห่าง L2 (3,000฿)" },
{ key = "CastNet_L3", label = "แหใหญ่ช่างเก่าริมโขง L3 (10,000฿)" },
}
XYZ.Dropdown("Select Cast Net to Buy", "เลือกแหจับปลาที่ต้องการซื้อ", shopNetOpts, function() return Cfg.BuyNetId or "CastNet_L3" end, function(k) Cfg.BuyNetId = k end)
XYZ.Button("Buy Selected Cast Net Now", "ไปซื้อแหที่เลือกทันที", "star", function()
task.spawn(function() S.Eco.buyNet(Cfg.BuyNetId) end)
end)
end)
XYZ.RegisterPageBuilder(pMine, function()
XYZ.SetCategoryTarget("MINE")
XYZ.Section("AUTO MINING (MAIN CAVE)", "ขุดแร่อัตโนมัติ (ถ้ำหลัก)", "MINE")
XYZ.Toggle("Auto Mine (Cave)", "เปิดขุดแร่อัตโนมัติ (ถ้ำแร่)", function() return Cfg.Mine and Cfg.MineSite == "cave" end, function(v)
if v then Cfg.MineSite = "cave" end
S.setMode("Mine", v)
end)
XYZ.Info("Ores Mined", "จำนวนแร่ที่ขุดได้", function() return tostring((S.MineStats and S.MineStats.mined) or 0) .. " ก้อน" end)
XYZ.Button("Go to Cave Entrance", "ไปปากถ้ำแร่ทันที", "pin", function()
task.spawn(S.Travel.goTo, Vector3.new(-963, 31, -871), 10, "ปากถ้ำแร่")
end)
XYZ.Section("MINING SPEED & HUMANIZATION", "ตั้งค่าความเร็ว & ความเนียน", "MINE_SPEED")
XYZ.Dropdown("Mine Preset", "ระดับความเนียน", {
{ key = "legit", label = "เนียนสุด (เหมือนคนจริง)" },
{ key = "balanced", label = "สมดุล (เนียน + ไว)" },
{ key = "fast", label = "ขุดไว (เต็มสปีด)" },
{ key = "custom", label = "กำหนดเอง" },
}, function() return Cfg.MinePreset end, function(k) S.applyMinePreset(k); S.VUI.refreshAll() end)
XYZ.Toggle("Fast Mine Anim", "ตัดท่าทุบ ขุดไวขึ้น (Fast Mine)", function() return Cfg.FastMineAnim end, function(v) Cfg.FastMineAnim = v; Cfg.MinePreset = "custom" end)
XYZ.Slider("Mine Speed (%)", "จังหวะขุด (%)", 60, 150, function() return Cfg.MineSpeedPct end, "%", function(v) Cfg.MineSpeedPct = v; Cfg.MinePreset = "custom" end, 5)
XYZ.Slider("Swing Jitter (ms)", "พักสุ่มระหว่างทุบ (ms)", 0, 600, function() return Cfg.MineJitterMs end, " ms", function(v) Cfg.MineJitterMs = v; Cfg.MinePreset = "custom" end, 20)
XYZ.Slider("Node Delay (ms)", "รอหลังแร่แตก (ms)", 0, 1500, function() return Cfg.MineNodeDelayMs end, " ms", function(v) Cfg.MineNodeDelayMs = v; Cfg.MinePreset = "custom" end, 50)
XYZ.Toggle("Smooth Turn", "หันตัวช้าแบบคน", function() return Cfg.MineSmoothTurn end, function(v) Cfg.MineSmoothTurn = v; Cfg.MinePreset = "custom" end)
XYZ.Toggle("Random Break", "แวะพักเป็นช่วงๆ", function() return Cfg.MineRandomBreak end, function(v) Cfg.MineRandomBreak = v; Cfg.MinePreset = "custom" end)
XYZ.Toggle("Natural Pick", "สุ่มก้อนแร่ใกล้ๆ", function() return Cfg.MineNaturalPick end, function(v) Cfg.MineNaturalPick = v; Cfg.MinePreset = "custom" end)
XYZ.Toggle("Walk Between Ores", "วิ่งระหว่างจุด", function() return Cfg.MineWalkBetween ~= false end, function(v) Cfg.MineWalkBetween = v end)
XYZ.Toggle("Auto Sprint & Inf Stamina (Mining)", "วิ่งฟาร์มตลอดเวลาไม่เหนื่อย (ตอนขุดเหมือง)", function() return Cfg.MineAutoSprint ~= false end, function(v) Cfg.MineAutoSprint = v; if S.QoL and S.QoL.applyInfStamina then S.QoL.applyInfStamina() end end)
XYZ.Toggle("Rare Ores First", "เลือกแร่แพงก่อน", function() return Cfg.MineRareFirst end, function(v)
Cfg.MineRareFirst = v
if v and Cfg.Ores.gold == false and Cfg.Ores.diamond == false and Cfg.Ores.emerald == false then
Cfg.Ores.gold = true; Cfg.Ores.diamond = true; Cfg.Ores.emerald = true
S.VUI.refreshAll()
end
end)
XYZ.Section("SAFETY, BAG & PICKAXE", "ความปลอดภัย · ย่ามเต็ม · ซื้ออีเต้อ", "MINE_SAFE")
XYZ.Toggle("Avoid Players", "หลบจุดที่มีคนอื่น", function() return Cfg.AvoidPlayers end, function(v) Cfg.AvoidPlayers = v end)
XYZ.Slider("Avoid Radius", "ระยะหลบคนอื่น (studs)", 10, 80, function() return Cfg.AvoidRadius end, " studs", function(v) Cfg.AvoidRadius = v end, 5)
XYZ.Toggle("Auto Sell When Full", "ขายอัตโนมัติเมื่อย่ามเต็ม", function() return Cfg.SellWhenFull end, function(v) Cfg.SellWhenFull = v end)
XYZ.Toggle("Reset Character When Full", "ย่ามเต็มแล้วรีตัวกลับเมือง", function() return Cfg.ResetWhenFull end, function(v) Cfg.ResetWhenFull = v end)
local pickOpts = { { key = 0, label = "ไม่ซื้ออัตโนมัติ" } }
for _, pk in ipairs(S.pickLv) do
table.insert(pickOpts, { key = pk.level, label = "Lv." .. pk.level .. " " .. pk.nameTh .. " (" .. pk.price .. ")" })
end
table.insert(pickOpts, { key = -1, label = "ดีสุดเท่าที่เงินถึง" })
XYZ.Dropdown("Auto Buy Pickaxe", "อีเต้อที่อยากได้ (ซื้อไล่ทีละขั้น)", pickOpts, function() return tonumber(Cfg.PickTarget) or 0 end, function(k) Cfg.PickTarget = k end)
XYZ.Toggle("MineWatch (Stuck Detector)", "เฝ้าตรวจตัวละครติด (MineWatch)", function() return Cfg.MineWatch end, function(v) Cfg.MineWatch = v end)
XYZ.Toggle("Auto Unstuck Recovery", "กู้คืนอัตโนมัติเมื่อติด/นิ่ง", function() return Cfg.MineWatchRecover end, function(v) Cfg.MineWatchRecover = v end)
XYZ.Section("CAVE ORES & KEEP FILTERS", "เลือกแร่ที่จะขุด & แร่ที่ไม่ขาย", "MINE_ORES")
for _, o in ipairs({
{ id = "copper", en = "Mine Copper", th = "ขุดแร่ทองแดง (Copper)" },
{ id = "iron", en = "Mine Iron", th = "ขุดแร่เหล็ก (Iron)" },
{ id = "gold", en = "Mine Gold", th = "ขุดแร่ทองคำ (Gold)" },
{ id = "diamond", en = "Mine Diamond", th = "ขุดแร่เพชร (Diamond)" },
{ id = "emerald", en = "Mine Emerald", th = "ขุดแร่มรกต (Emerald)" },
}) do
XYZ.Toggle(o.en, o.th, function() return Cfg.Ores[o.id] ~= false end, function(v) Cfg.Ores[o.id] = v end)
end
for _, o in ipairs({
{ id = "copper", en = "Keep Copper (No Sell)", th = "เก็บทองแดง (ไม่ขาย)" },
{ id = "iron", en = "Keep Iron (No Sell)", th = "เก็บเหล็ก (ไม่ขาย)" },
{ id = "gold", en = "Keep Gold (No Sell)", th = "เก็บทองคำ (ไม่ขาย)" },
{ id = "diamond", en = "Keep Diamond (No Sell)", th = "เก็บเพชร (ไม่ขาย)" },
{ id = "emerald", en = "Keep Emerald (No Sell)", th = "เก็บมรกต (ไม่ขาย)" },
}) do
XYZ.Toggle(o.en, o.th, function() return S.MineKeepOres[o.id] == true end, function(v) S.MineKeepOres[o.id] = v end)
end
end)
XYZ.RegisterPageBuilder(pRed, function()
XYZ.SetCategoryTarget("REDCLIFF")
XYZ.Section("RED CLIFF MINE", "ขุดแร่เหมืองผาแดง (Lv.4 - Lv.10)", "REDCLIFF")
XYZ.Toggle("Auto Mine (Red Cliff)", "เปิดขุดแร่อัตโนมัติ (เหมืองผาแดง)", function() return Cfg.Mine and Cfg.MineSite == "redcliff" end, function(v)
if v then Cfg.MineSite = "redcliff" end
S.setMode("Mine", v)
end)
XYZ.Dropdown("Red Cliff Zone", "โซนผาแดง", {
{ key = "all", label = "ผาแดง: ทุกโซน" },
{ key = "outside", label = "ผาแดง: นอกถ้ำ (ลานเปิด)" },
{ key = "inside", label = "ผาแดง: ในถ้ำ" },
}, function() return Cfg.RedZone end, function(k) Cfg.RedZone = k end)
XYZ.Toggle("Auto Forge Pickaxe (Red Cliff)", "ออโต้ตีบวกอีเต้ออัตโนมัติ", function() return Cfg.AutoForge end, function(v) Cfg.AutoForge = v end)
XYZ.Toggle("Rare Ores First (Red Cliff)", "เลือกแร่แพงก่อน (ผาแดง + ถ้ำแร่)", function() return Cfg.MineRareFirst end, function(v)
Cfg.MineRareFirst = v
if v and Cfg.Ores.chad == false and Cfg.Ores.ruby == false and Cfg.Ores.sapphire == false and Cfg.Ores.leklai == false and Cfg.Ores.nagagem == false then
Cfg.Ores.chad = true; Cfg.Ores.ruby = true; Cfg.Ores.sapphire = true; Cfg.Ores.leklai = true; Cfg.Ores.nagagem = true
S.VUI.refreshAll()
end
end)
XYZ.Toggle("Auto Sprint & Inf Stamina (Mining)", "วิ่งฟาร์มตลอดเวลาไม่เหนื่อย (ตอนขุดเหมือง)", function() return Cfg.MineAutoSprint ~= false end, function(v) Cfg.MineAutoSprint = v; if S.QoL and S.QoL.applyInfStamina then S.QoL.applyInfStamina() end end)
XYZ.Section("RED CLIFF ORES & KEEP FILTERS", "เลือกแร่ผาแดง & เก็บเข้าตัว", "RED_ORES")
for _, o in ipairs({
{ id = "chad", en = "Mine Cinnabar (Lv.4)", th = "ขุดแร่ชาด (Lv.4)" },
{ id = "ruby", en = "Mine Ruby (Lv.6)", th = "ขุดแร่ทับทิมสยาม (Lv.6)" },
{ id = "sapphire", en = "Mine Sapphire (Lv.7)", th = "ขุดแร่ไพลินจันท์ (Lv.7)" },
{ id = "leklai", en = "Mine Leklai (Lv.8 Night)", th = "ขุดแร่เหล็กไหล (Lv.8 กลางคืน)" },
{ id = "nagagem", en = "Mine Naga Gem (Lv.10)", th = "ขุดแร่แก้วพญานาค (Lv.10)" },
}) do
XYZ.Toggle(o.en, o.th, function() return Cfg.Ores[o.id] ~= false end, function(v) Cfg.Ores[o.id] = v end)
end
for _, o in ipairs({
{ id = "chad", en = "Keep Cinnabar (No Sell)", th = "ไม่ขายชาดผาแดง" },
{ id = "ruby", en = "Keep Ruby (No Sell)", th = "ไม่ขายทับทิม" },
{ id = "sapphire", en = "Keep Sapphire (No Sell)", th = "ไม่ขายไพลิน" },
{ id = "leklai", en = "Keep Leklai (No Sell)", th = "ไม่ขายเหล็กไหล" },
{ id = "nagagem", en = "Keep Naga Gem (No Sell)", th = "ไม่ขายแก้วพญานาค" },
}) do
XYZ.Toggle(o.en, o.th, function() return S.MineKeepOres[o.id] == true end, function(v) S.MineKeepOres[o.id] = v end)
end
end)
XYZ.RegisterPageBuilder(pJobs, function()
XYZ.SetCategoryTarget("JOBS")
XYZ.Section("WOODCUTTING (PINE FOREST)", "ตัดไม้สนอัตโนมัติ", "JOBS")
XYZ.Toggle("Auto Woodcutting", "เปิดออโต้ตัดไม้สน", function() return Cfg.Wood end, function(v) S.setMode("Wood", v) end)
XYZ.Slider("Wood Delay", "หน่วงเวลาหลังตัดแต่ละต้น", 100, 1500, function() return Cfg.WoodDelayMs end, " ms", function(v) Cfg.WoodDelayMs = v end, 50)
XYZ.Slider("Wood Minigame Jitter", "สุ่มจังหวะกดมินิเกมตัดไม้", 0, 200, function() return Cfg.WoodJitterMs end, " ms", function(v) Cfg.WoodJitterMs = v end, 5)
XYZ.Section("TEMPLE SWEEP & SUGARCANE", "กวาดลานวัด & ตัดอ้อย", "JOBS_SWEEP")
XYZ.Toggle("Auto Temple Sweep", "เปิดออโต้กวาดลานวัด", function() return Cfg.Sweep end, function(v) S.setMode("Sweep", v) end)
XYZ.Slider("Sweep Delay", "หน่วงเวลาหลังกวาดแต่ละจุด", 100, 1500, function() return Cfg.SweepDelayMs end, " ms", function(v) Cfg.SweepDelayMs = v end, 50)
XYZ.Toggle("Auto Sugarcane", "เปิดออโต้ตัดอ้อย (ไร่อ้อย)", function() return Cfg.Sugarcane end, function(v) S.setMode("Sugarcane", v) end)
XYZ.Info("Sugarcane Status", "จำนวนอ้อยที่ตัดได้", function()
local sg = S.Sugarcane
return string.format("%d ต้น · %s", sg and sg.cut or 0, tostring(sg and sg.status or "-"))
end)
XYZ.Section("RICE FARMING", "ทำนาข้าวอัตโนมัติ", "JOBS_RICE")
XYZ.Toggle("Auto Rice Farm", "เปิดออโต้ทำนาข้าว", function() return Cfg.Rice end, function(v) S.setMode("Rice", v) end)
XYZ.Toggle("Auto Claim Empty Plot", "จองแปลงนาว่างอัตโนมัติ", function() return Cfg.RiceClaim end, function(v) Cfg.RiceClaim = v end)
XYZ.Toggle("Auto Harvest Ripe Rice", "เกี่ยวข้าวสุกอัตโนมัติ", function() return Cfg.RiceHarvest end, function(v) Cfg.RiceHarvest = v end)
XYZ.Toggle("Auto Plant Rice Seeds", "ปลูกข้าวอัตโนมัติ", function() return Cfg.RicePlant end, function(v) Cfg.RicePlant = v end)
XYZ.Toggle("Auto Buy Rice Seeds", "ซื้อเมล็ดพันธุ์อัตโนมัติเมื่อหมด", function() return Cfg.RiceBuySeeds end, function(v) Cfg.RiceBuySeeds = v end)
XYZ.Slider("Seeds per Buy", "จำนวนซื้อเมล็ดต่อรอบ", 5, 100, function() return Cfg.SeedBuy end, " ถุง", function(v) Cfg.SeedBuy = v end, 5)
XYZ.Slider("Rice Cell Delay (ms)", "พักสุ่มระหว่างช่อง (ms)", 100, 1000, function() return Cfg.RiceDelayMs end, " ms", function(v) Cfg.RiceDelayMs = v end, 50)
end)
XYZ.RegisterPageBuilder(pFarmJobs, function()
XYZ.SetCategoryTarget("FARMJOBS")
XYZ.Section("DELIVERY JOB (นายบุญมา)", "รับ-ส่งของอัตโนมัติ (ThaiDeliveryJob)", "FARMJOBS")
XYZ.Toggle("Auto Delivery Job", "เปิดออโต้ส่งของ (นายบุญมา)", function() return Cfg.Delivery end, function(v) S.setMode("Delivery", v) end)
XYZ.Dropdown("Delivery Priority", "เลือกรูปแบบงานที่รับ", {
{ key = "bestPay", label = "เน้นค่าจ้างแพงสุด (Max Wage)" },
{ key = "shortest", label = "เน้นใกล้สุด/ส่งไว (Shortest)" },
}, function() return Cfg.DeliveryMode or "bestPay" end, function(k) Cfg.DeliveryMode = k end)
XYZ.Info("Delivery Status", "สถานะงานส่งของ", function()
local d = S.Delivery
if not d then return "-" end
return string.format("ส่งแล้ว %d งาน (฿%d) · %s", d.completed or 0, math.floor(d.earned or 0), tostring(d.status or "-"))
end)
XYZ.Section("SALT FARM & BOILERY (นาเกลือ)", "เก็บเกลือ & ต้มเกลือขาวอัตโนมัติ", "FARM_SALT")
XYZ.Toggle("Auto Salt Farm", "เปิดออโต้ทำนาเกลือ", function() return Cfg.Salt end, function(v) S.setMode("Salt", v) end)
XYZ.Toggle("Auto Boil Raw -> White Salt", "ต้มเกลือขาวอัตโนมัติเมื่อครบ 20+", function() return Cfg.SaltAutoBoil ~= false end, function(v) Cfg.SaltAutoBoil = v end)
XYZ.Info("Salt Farm Status", "สถานะนาเกลือ", function()
local st = S.Salt
local raw = S.bagCount("RawSalt")
local white = S.bagCount("WhiteSalt")
return string.format("เกลือดิบ %d · เกลือขาว %d · เก็บ %d | %s", raw, white, st and st.gathered or 0, tostring(st and st.status or "-"))
end)
XYZ.Button("Boil Raw Salt Now", "ไปต้มเกลือที่โรงต้มทันที", "bolt", function()
task.spawn(S.Salt.boilNow, true)
end)
XYZ.Section("NAGA FANG & DROPS FINDER (พญานาค)", "ค้นหา & หยุดทุกอย่างไปเก็บของพญานาคอัตโนมัติ", "FARM_NAGAFANG")
XYZ.Toggle("Auto Find & Collect Naga Fang", "เปิดหาเขี้ยวพญานาคออโต้ (เกิดเมื่อไหร่วิ่งไปเก็บทันที)", function() return Cfg.NagaFangAuto end, function(v)
Cfg.NagaFangAuto = v
if v then
if S.mode then S.setMode(S.mode, false) end
Cfg.NagaFangAuto = true
Cfg.AutoFish = false
Cfg.FishBoat = false
Cfg.AutoCastNet = false
Cfg.TitleDemonAuto = false
Cfg.AutoFindMonk = false
if S.clearHuntToggles then S.clearHuntToggles(false) end
S.VUI.setStatus("เริ่มทำงาน: หาเขี้ยวพญานาคอัตโนมัติ")
S.VUI.refreshAll()
elseif not Cfg.NagaScaleAuto and not Cfg.NagaDropsAuto then
S.Travel.stop(true)
S.VUI.setStatus("พร้อมใช้งาน")
end
end)
XYZ.Toggle("Auto Find & Collect Naga Scale", "เปิดหาเกล็ดพญานาคออโต้ (เกิดเมื่อไหร่วิ่งไปเก็บทันที)", function() return Cfg.NagaScaleAuto end, function(v)
Cfg.NagaScaleAuto = v
if v then
if S.mode then S.setMode(S.mode, false) end
Cfg.NagaScaleAuto = true
Cfg.AutoFish = false
Cfg.FishBoat = false
Cfg.AutoCastNet = false
Cfg.TitleDemonAuto = false
Cfg.AutoFindMonk = false
if S.clearHuntToggles then S.clearHuntToggles(false) end
S.VUI.setStatus("เริ่มทำงาน: หาเกล็ดพญานาคอัตโนมัติ")
S.VUI.refreshAll()
elseif not Cfg.NagaFangAuto and not Cfg.NagaDropsAuto then
S.Travel.stop(true)
S.VUI.setStatus("พร้อมใช้งาน")
end
end)
XYZ.Toggle("Auto Collect ALL Naga Drops (Interrupt All)", "หาของพญานาคทุกชนิด (หยุดทุกการกระทำแล้วไปเก็บทันที)", function() return Cfg.NagaDropsAuto end, function(v)
Cfg.NagaDropsAuto = v
if v then
if S.mode then S.setMode(S.mode, false) end
Cfg.AutoFish = false
Cfg.FishBoat = false
Cfg.AutoCastNet = false
Cfg.TitleDemonAuto = false
Cfg.AutoFindMonk = false
if S.clearHuntToggles then S.clearHuntToggles(false) end
S.Travel.stop(true)
S.VUI.setStatus("เริ่มทำงาน: หาของพญานาคทั้งแมพ")
S.VUI.refreshAll()
elseif not Cfg.NagaFangAuto and not Cfg.NagaScaleAuto then
S.Travel.stop(true)
S.VUI.setStatus("พร้อมใช้งาน")
end
end)
XYZ.Info("Naga Drop Status", "สถานะหาเขี้ยว & เกล็ดพญานาค", function()
local nf = S.NagaFang
if not nf then return "-" end
return string.format("เก็บแล้ว %d · %s", nf.collected or 0, tostring(nf.status or "-"))
end)
XYZ.Section("TRAPS, HERBS, GRAVES & ELEPHANT", "ไซ · สมุนไพร · หลุมศพ · ช้าง", "FARM_SOLO")
XYZ.Toggle("Auto Fish Traps", "วาง/เก็บไซดักปลาอัตโนมัติ", function() return Cfg.Trap end, function(v) S.setMode("Trap", v) end)
XYZ.Toggle("Auto Elephant Care", "รับงานดูแลช้างอัตโนมัติ (5,000/รอบ)", function() return Cfg.Elephant end, function(v) S.setMode("Elephant", v) end)
XYZ.Toggle("Auto Grave Digging (Night)", "ขุดหลุมศพอัตโนมัติ (กลางคืน · เลือกของแพงสุดก่อน)", function() return Cfg.Grave end, function(v) S.setMode("Grave", v) end)
XYZ.Toggle("Skip Cheap Grave Loot", "ข้ามของถูก < 100฿ (สุสาน)", function() return Cfg.GraveSkipCheap end, function(v) Cfg.GraveSkipCheap = v end)
XYZ.Toggle("Auto Herb Foraging", "เก็บสมุนไพรอัตโนมัติ (5 เหรียญ/ชิ้น)", function() return Cfg.Herb end, function(v) S.setMode("Herb", v) end)
XYZ.Toggle("Collect Basil", "เก็บใบกะเพรา", function() return Cfg.Herb_basil end, function(v) Cfg.Herb_basil = v end)
XYZ.Toggle("Collect Chili", "เก็บพริกขี้หนู", function() return Cfg.Herb_chili end, function(v) Cfg.Herb_chili = v end)
XYZ.Toggle("Collect Mushroom", "เก็บเห็ดป่า", function() return Cfg.Herb_mushroom end, function(v) Cfg.Herb_mushroom = v end)
XYZ.Toggle("Collect Turmeric", "เก็บขมิ้น", function() return Cfg.Herb_turmeric end, function(v) Cfg.Herb_turmeric = v end)
end)
XYZ.RegisterPageBuilder(pHunt, function()
local function onHuntToggle(label)
return function(v)
if v then
if S.mode then S.setMode(S.mode, false) end
Cfg.NagaFangAuto = false
Cfg.NagaScaleAuto = false
Cfg.NagaDropsAuto = false
Cfg.AutoFish = false
Cfg.FishBoat = false
Cfg.AutoCastNet = false
Cfg.TitleDemonAuto = false
Cfg.AutoFindMonk = false
S.State.travelCancel = false
S.VUI.setStatus("เริ่มทำงาน: " .. label)
S.VUI.refreshAll()
elseif not S.anyHuntOn() then
S.Travel.stop(true)
S.VUI.setStatus("พร้อมใช้งาน")
end
end
end
XYZ.SetCategoryTarget("HUNTING")
XYZ.Section("ANIMAL HUNTING (AUTO HORSE)", "ล่าสัตว์ป่าอัตโนมัติ (เรียกม้า & ขี่ไปล่า)", "HUNTING")
XYZ.Toggle("Summon & Ride Horse to Hunt", "เรียกม้า & ขี่ม้าไปล่าอัตโนมัติ", function() return Cfg.HuntUseHorse ~= false end, function(v) Cfg.HuntUseHorse = v end)
XYZ.Toggle("Auto Hunt Boar", "ล่าหมูป่าอัตโนมัติ (หนัง 300 + เนื้อ 250)", function() return Cfg.HuntBoar end, function(v) Cfg.HuntBoar = v; onHuntToggle("ล่าหมูป่า")(v) end)
XYZ.Toggle("Auto Hunt Deer", "ล่ากวางป่าอัตโนมัติ (DeerForest)", function() return Cfg.HuntDeer end, function(v) Cfg.HuntDeer = v; onHuntToggle("ล่ากวางป่า")(v) end)
XYZ.Toggle("Sword for Passive Prey (Boar/Deer)", "ถือดาบไปล่าตัวไม่โจมตี (หมู/กวาง) + ใช้ปืนยิงตัวตีเรา", function() return Cfg.HuntPassiveSword ~= false end, function(v) Cfg.HuntPassiveSword = v end)
XYZ.Toggle("Auto Hunt Snake", "ล่างูอัตโนมัติ (หนังงู + เนื้องู)", function() return Cfg.HuntSnake end, function(v) Cfg.HuntSnake = v; onHuntToggle("ล่างู")(v) end)
XYZ.Toggle("Auto Hunt Crocodile", "ล่าจระเข้อัตโนมัติ (หนัง 500 + เนื้อ 400)", function() return Cfg.CrocFight end, function(v) Cfg.CrocFight = v; onHuntToggle("ล่าจระเข้")(v) end)
XYZ.Toggle("Auto Hunt Tiger", "ล่าเสืออัตโนมัติ (เสือธรรมดา · หนัง 15,000 + เนื้อ 10,000)", function() return Cfg.HuntTiger end, function(v) Cfg.HuntTiger = v; onHuntToggle("ล่าเสือ")(v) end)
XYZ.Toggle("Tiger Spawn Alert", "แจ้งเตือนเมื่อเสือโผล่", function() return Cfg.TigerWatch end, function(v) Cfg.TigerWatch = v end)
XYZ.Button("Stop All Hunting Now", "หยุดล่าสัตว์ทั้งหมดทันที", "close", function()
if S.clearHuntToggles then S.clearHuntToggles(false) end
S.Travel.stop(true)
S.VUI.setStatus("พร้อมใช้งาน")
S.VUI.refreshAll(true)
end, true)
XYZ.Section("WORLD BOSSES, PRETA & SERVER HOP", "ยิง & ล็อกบอสทุกตัว + เปลี่ยนปืนออโต้ (ผู้เล่นควบคุมการหลบสกิลของบอสเอง)", "HUNT_BOSS")
XYZ.Toggle("Auto Lock & Shoot Bosses (By Select)", "ยิงและล็อกบอสให้ออโต้ตามตัวเลือกด้านล่าง (ผู้เล่นหลบสกิลเอง)", function() return Cfg.HuntBosses end, function(v) Cfg.HuntBosses = v; onHuntToggle("ล็อก & ยิง World Boss")(v) end)
XYZ.Dropdown("Boss Target Select", "เลือกบอสที่ต้องการตี (สำหรับปุ่มด้านบน / ทุกบอส = ใกล้สุดก่อน)", {
{ key = "All", label = "ทุกบอส (ใกล้ที่สุดก่อน / All Bosses)" },
{ key = "TigerSpiritBoss", label = "เสือสมิง (TigerSpiritBoss)" },
{ key = "GarudaWorldBoss", label = "พญาครุฑ (GarudaWorldBoss)" },
{ key = "NagaKingBoss", label = "พญานาค (NagaKingBoss)" },
{ key = "BoneKing", label = "ราชาโครงกระดูก (BoneKing)" },
{ key = "JaradeeBoss", label = "จระเข้ยักษ์จระดี (Jaradee)" },
{ key = "PretaBoss", label = "ผีเปรต (PretaBoss)" },
}, function() return Cfg.BossSelect or "All" end, function(k) Cfg.BossSelect = k end)
XYZ.Toggle("Auto Shoot: Garuda (Manual Dodge)", "ยิงบอส พญาครุฑ ออโต้ (ผู้เล่นควบคุมการหลบสกิลเอง)", function() return Cfg.HuntBoss_Garuda == true end, function(v) Cfg.HuntBoss_Garuda = v; onHuntToggle("ยิงบอส พญาครุฑ (หลบเอง)")(v) end)
XYZ.Toggle("Auto Shoot: Tiger Spirit (Manual Dodge)", "ยิงบอส เสือสมิง ออโต้ (ผู้เล่นควบคุมการหลบสกิลเอง)", function() return Cfg.HuntBoss_TigerSpirit == true end, function(v) Cfg.HuntBoss_TigerSpirit = v; onHuntToggle("ยิงบอส เสือสมิง (หลบเอง)")(v) end)
XYZ.Toggle("Auto Shoot: Naga King (Manual Dodge)", "ยิงบอส พญานาค ออโต้ (ผู้เล่นควบคุมการหลบสกิลเอง)", function() return Cfg.HuntBoss_NagaKing == true end, function(v) Cfg.HuntBoss_NagaKing = v; onHuntToggle("ยิงบอส พญานาค (หลบเอง)")(v) end)
XYZ.Toggle("Auto Shoot: Bone King (Manual Dodge)", "ยิงบอส ราชาโครงกระดูก ออโต้ (ผู้เล่นควบคุมการหลบสกิลเอง)", function() return Cfg.HuntBoss_BoneKing == true end, function(v) Cfg.HuntBoss_BoneKing = v; onHuntToggle("ยิงบอส ราชาโครงกระดูก (หลบเอง)")(v) end)
XYZ.Toggle("Auto Shoot: Jaradee (Manual Dodge)", "ยิงบอส จระเข้ยักษ์จระดี ออโต้ (ผู้เล่นควบคุมการหลบสกิลเอง)", function() return Cfg.HuntBoss_Jaradee == true end, function(v) Cfg.HuntBoss_Jaradee = v; onHuntToggle("ยิงบอส จระดี (หลบเอง)")(v) end)
XYZ.Toggle("Auto Shoot: Preta Boss (Manual Dodge)", "ยิงบอส ผีเปรต ออโต้ (ผู้เล่นควบคุมการหลบสกิลเอง)", function() return Cfg.HuntBoss_Preta == true end, function(v) Cfg.HuntBoss_Preta = v; onHuntToggle("ยิงบอส ผีเปรต (หลบเอง)")(v) end)
XYZ.Dropdown("Boss Combat Weapon", "เลือกอาวุธที่ใช้ตีบอส", {
{ key = "Auto", label = "อัตโนมัติ (ปืนก่อน)" },
{ key = "Thompson", label = "ปืนกล Thompson" },
{ key = "Revolver", label = "ปืนลูกโม่ Revolver" },
{ key = "FlintlockMusket", label = "ปืนคาบศิลา Musket" },
{ key = "SawedOffShotgun", label = "ลูกซองสั้น Shotgun" },
{ key = "Bow", label = "ธนู Bow" },
{ key = "TigerRankSword", label = "ดาบสมิง (TigerRankSword)" },
{ key = "Sword", label = "ดาบ Sword" },
}, function() return Cfg.BossWeapon or "Auto" end, function(k) Cfg.BossWeapon = k end)
XYZ.Toggle("Auto Hunt Preta Boss (Night)", "ยิงผีเปรตเอารางวัล (กลางคืน)", function() return Cfg.HuntPreta end, function(v) Cfg.HuntPreta = v; onHuntToggle("ยิงผีเปรต")(v) end)
XYZ.Toggle("World Boss Spawn Alert", "แจ้งเตือนทันทีเมื่อ World Boss เกิด", function() return Cfg.BossAlert ~= false end, function(v) Cfg.BossAlert = v end)
XYZ.Info("All Bosses Status", "สถานะบอสทั้งหมดที่เกิดอยู่ในเซิร์ฟนี้", function()
return S.getAllBossStatusText and S.getAllBossStatusText() or "-"
end)
XYZ.Toggle("Auto Server Hop: Find ALL Bosses", "Hop Server หาบอสทุกตัว (กันหลุด + ล่าอัตโนมัติทันทีที่เจอ)", function() return Cfg.HopFindAllBosses end, function(v)
Cfg.HopFindAllBosses = v
S.State.hopResetTimer = true
if v then
S.VUI.setStatus("เริ่ม Hop Server หาบอส (" .. tostring(Cfg.HopBossTarget or "All") .. ")...")
elseif not Cfg.HopFindTiger and not Cfg.HopFindGaruda then
Cfg.HopResume = ""
S.State.hopAutoLogin = false
S.VUI.setStatus("หยุด Hop Server แล้ว")
end
end)
XYZ.Dropdown("Hop Target Boss", "เลือกบอสที่จะให้ Hop Server ตามหา", {
{ key = "All", label = "ทุกบอส (เจอตัวไหนตีตัวนั้นทันที)" },
{ key = "GarudaWorldBoss", label = "พญาครุฑ (Garuda World Boss)" },
{ key = "TigerSpiritBoss", label = "เสือสมิง (Tiger Spirit Boss)" },
{ key = "NagaKingBoss", label = "พญานาค (Naga King)" },
{ key = "BoneKing", label = "ราชาโครงกระดูก (Bone King)" },
{ key = "JaradeeBoss", label = "จระเข้โบราณ (Jaradee)" },
{ key = "PretaBoss", label = "ผีเปรต (Preta Boss)" },
}, function() return Cfg.HopBossTarget or "All" end, function(k) Cfg.HopBossTarget = k; S.save() end)
XYZ.Info("Saming Boss Status", "สถานะเสือสมิง (Boss World) ในเซิร์ฟนี้", function()
return S.getSamingStatusText and S.getSamingStatusText() or "-"
end)
XYZ.Button("Ride Horse & Shoot Saming Boss", "ขี่ม้าไปยิงเสือสมิง (เฉพาะเมื่อเกิดในแมพ)", "primary", function()
if S.rideToSaming then task.spawn(S.rideToSaming, true) end
end)
XYZ.Toggle("Auto Server Hop: Find Saming Boss", "Hop Server หาบอสเสือสมิง (Boss World · เกิดในแมพเท่านั้น)", function() return Cfg.HopFindTiger end, function(v)
Cfg.HopFindTiger = v
S.State.hopResetTimer = true
if v then
S.VUI.setStatus("เริ่ม Hop Server หาบอสเสือสมิง (Boss World)...")
elseif not Cfg.HopFindGaruda and not Cfg.HopFindAllBosses then
Cfg.HopResume = ""
S.State.hopAutoLogin = false
S.VUI.setStatus("หยุด Hop Server แล้ว")
end
end)
XYZ.Info("Garuda Boss Status", "สถานะพญาครุฑในเซิร์ฟนี้", function()
return S.getGarudaStatusText and S.getGarudaStatusText() or "-"
end)
XYZ.Button("Ride Horse to Garuda Now", "ขี่ม้าไปหาพญาครุฑทันที", "primary", function()
if S.rideToGaruda then task.spawn(S.rideToGaruda, true, true) end
end)
XYZ.Toggle("Auto Server Hop: Find Garuda", "Hop Server หาพญาครุฑ (เจอ 100% · ปิดยกเลิกได้ตลอด)", function() return Cfg.HopFindGaruda end, function(v)
Cfg.HopFindGaruda = v
S.State.hopResetTimer = true
if v then
S.VUI.setStatus("เริ่ม Hop Server หาพญาครุฑ...")
elseif not Cfg.HopFindTiger and not Cfg.HopFindAllBosses then
Cfg.HopResume = ""
S.State.hopAutoLogin = false
S.VUI.setStatus("หยุด Hop Server แล้ว")
end
end)
XYZ.Toggle("Fallback: Hunt Saming If No Garuda", "ไม่เจอครุฑ แต่เจอเสือสมิง (Boss World) -> ขี่ม้าไปยิงทันที", function() return Cfg.HopGarudaFallbackSaming ~= false end, function(v) Cfg.HopGarudaFallbackSaming = v; S.save() end)
XYZ.Slider("Server Hop Delay Timer (s)", "ตั้งเวลาหน่วงก่อน Hop เซิร์ฟต่อ (เช่น 20 วิ)", 5, 60, function() return math.clamp(tonumber(Cfg.HopDelaySec) or 20, 5, 60) end, " วิ", function(v) Cfg.HopDelaySec = v; S.save() end, 5)
XYZ.Dropdown("On Garuda Found Action", "เมื่อเจอพญาครุฑให้ทำอย่างไร", {
{ key = "StopOnFind", label = "หยุด Hop + ขี่ม้าไปตีพญาครุฑทันที" },
{ key = "HopAfterFind", label = "รอตามเวลาที่ตั้ง แล้ว Hop ต่อ (ยกเลิกเพื่อล่าได้)" },
}, function() return Cfg.HopGarudaMode or "StopOnFind" end, function(k) Cfg.HopGarudaMode = k end)
XYZ.Toggle("Auto Hunt World Boss When Found", "เมื่อ Hop เจอ Boss World แล้วขี่ม้าไปล่าอัตโนมัติทันที", function() return Cfg.HopAutoHuntBoss ~= false end, function(v) Cfg.HopAutoHuntBoss = v end)
XYZ.Button("Stop Server Hop Now", "หยุด/ยกเลิก Hop Server ทันที", "close", function()
Cfg.HopFindAllBosses = false
Cfg.HopFindTiger = false
Cfg.HopFindGaruda = false
Cfg.HopResume = ""
S.State.hopAutoLogin = false
S.State.hopTpInFlight = false
S.State.hopPausedRuntime = false
S.save()
S.VUI.setStatus("หยุด Hop Server แล้ว")
S.VUI.refreshAll(true)
end, true)
XYZ.Section("COMBAT & WEAPON SETTINGS", "ตั้งค่าการยิง & การหนี", "HUNT_COMBAT")
XYZ.Dropdown("Hunt Weapon Mode", "อาวุธที่ใช้ล่าสัตว์", {
{ key = "Auto", label = "อัตโนมัติ (ปืนก่อน)" },
{ key = "Gun", label = "ปืนเท่านั้น" },
{ key = "Sword", label = "มีด/ดาบล้วน" },
}, function() return Cfg.CrocWeapon end, function(k) Cfg.CrocWeapon = k end)
XYZ.Toggle("Auto Kite / Strafe", "ถอยหลบเว้นระยะเมื่อโดนดาเมจ", function() return Cfg.CrocMove end, function(v) Cfg.CrocMove = v end)
XYZ.Toggle("Auto Escape Grab", "โดนคาบแล้วสู้กลับให้หลุด", function() return Cfg.CrocBreak end, function(v) Cfg.CrocBreak = v end)
XYZ.Toggle("Auto Reload Ammo", "รีโหลดกระสุนเองตลอด", function() return Cfg.AutoReload end, function(v) Cfg.AutoReload = v end)
XYZ.Slider("Hunt Search Radius", "ระยะมองหาเป้าทั่วแมพ (studs/m)", 500, 25000, function() return Cfg.CrocRadius end, " m", function(v) Cfg.CrocRadius = v end, 500)
XYZ.Slider("Flee Below HP", "ถอยเมื่อเลือดเหลือ", 10, 120, function() return Cfg.CrocFleeHp end, " HP", function(v) Cfg.CrocFleeHp = v end, 5)
end)
XYZ.RegisterPageBuilder(pAim, function()
XYZ.SetCategoryTarget("AIMBOT")
XYZ.Section("FOV BULLET TRACKING & AIMBOT", "กระสุนติดตามในวง FOV (ยิงตรงไหนก็โดน 100%)", "AIMBOT")
XYZ.Toggle("Bullet Tracking (100% FOV Hit)", "กระสุนติดตามในวง FOV (ยิงตรงไหนก็โดน 100%)", function() return Cfg.BulletTrack == true end, function(v)
Cfg.BulletTrack = v
if v and S.Aim and S.Aim.ensureHook then S.Aim.ensureHook() end
end)
XYZ.Toggle("Camera Lock Aimbot", "ล็อกมุมกล้องตามเป้า (ตอนเล็ง/ยิง)", function() return Cfg.AimOn end, function(v)
Cfg.AimOn = v
if not v and S.Aim then S.Aim.stickyModel, S.Aim.stickyPart, S.Aim.stickyIsMob = nil, nil, false end
if v and S.Aim and S.Aim.ensureHook then S.Aim.ensureHook() end
end)
XYZ.Toggle("Sticky Lock Single Target", "ล็อคคนแรกคนเดียวไม่สลับคนอื่น (ปล่อย/กดเล็งใหม่เพื่อเปลี่ยน)", function() return Cfg.AimStickyLock ~= false end, function(v)
Cfg.AimStickyLock = v
if not v and S.Aim then S.Aim.stickyModel, S.Aim.stickyPart, S.Aim.stickyIsMob = nil, nil, false end
end)
XYZ.Toggle("Ignore Clan / Guild Members", "ไม่ล็อคคนในแคลน / กิลด์เดียวกัน", function() return Cfg.AimIgnoreClan ~= false end, function(v)
Cfg.AimIgnoreClan = v
if S.Aim then S.Aim.stickyModel, S.Aim.stickyPart, S.Aim.stickyIsMob = nil, nil, false end
end)
XYZ.Toggle("Lead Shot / Aim Prediction", "กะระยะยิงข้างหน้า / คาดการณ์วิถีกระสุน (Projectile Travel Time + Ping)", function() return Cfg.AimPrediction ~= false end, function(v)
Cfg.AimPrediction = v
end)
XYZ.Slider("Lead Prediction Scale (%)", "ความแรงการกะระยะยิงล่วงหน้า (ค่ามาตรฐาน 100%)", 50, 180, function() return math.clamp(tonumber(Cfg.AimPredScale) or 100, 50, 180) end, " %", function(v)
Cfg.AimPredScale = v
end, 5)
XYZ.Dropdown("Track / Aim Target", "ล็อก/ติดตามอะไร", {
{ key = "All", label = "คน + สัตว์/บอส (เน้นคนก่อน)" },
{ key = "Players", label = "คน (Players) เท่านั้น" },
{ key = "Boss", label = "บอสโลก (AimSelect ตาม Boss Target)" },
{ key = "Animals", label = "สัตว์และบอสเท่านั้น" },
}, function() return Cfg.AimWho end, function(k) Cfg.AimWho = k end)
XYZ.Dropdown("Camera Lock Trigger", "ล็อกมุมกล้องตอนไหน", {
{ key = "Hold", label = "ตอนกดเล็ง / ยิง" },
{ key = "Always", label = "ตลอดที่ถือปืน" },
}, function() return Cfg.AimWhen end, function(k) Cfg.AimWhen = k end)
XYZ.Dropdown("Target Hitbox", "จุดที่กระสุนโดน", {
{ key = "Head", label = "หัว (แรง x2)" },
{ key = "UpperTorso", label = "ลำตัวบน / อก (โดน 100%)" },
{ key = "HumanoidRootPart", label = "จุดศูนย์กลาง (Root)" },
}, function() return Cfg.AimPart end, function(k) Cfg.AimPart = k end)
XYZ.Toggle("Visibility Check (Wall Check)", "เช็คสิ่งกีดขวาง (ปิด = ยิงทะลุวง FOV 100%)", function() return Cfg.AimVis end, function(v) Cfg.AimVis = v end)
XYZ.Toggle("Show FOV Circle", "แสดงวง FOV + จุดล็อกเป้า", function() return Cfg.AimCircle end, function(v) Cfg.AimCircle = v end)
XYZ.Slider("FOV Radius", "ขนาดวง FOV", 30, 500, function() return Cfg.AimFov end, " px", function(v) Cfg.AimFov = v end, 10)
XYZ.Slider("Max Track Distance", "ระยะติดตามไกลสุด (studs)", 50, 600, function() return Cfg.AimDist end, " st", function(v) Cfg.AimDist = v end, 10)
XYZ.Slider("Camera Aim Smoothness", "ความนุ่มมุมกล้อง (0 = ล็อกทันที)", 0, 95, function() return Cfg.AimSmooth end, "%", function(v) Cfg.AimSmooth = v end, 5)
XYZ.Toggle("No Recoil (All Guns)", "ลดแรงดีด/กันกล้องสะบัด ปืนทุกชนิด", function() return Cfg.NoRecoil == true end, function(v)
Cfg.NoRecoil = v
if S.Aim and S.Aim.applyWeaponMods then S.Aim.applyWeaponMods() end
end)
XYZ.Toggle("Tight Spread / Shotgun Grouping", "กระสุนเกาะกลุ่ม (ปืนทุกชนิด & ลูกซอง)", function() return Cfg.NoSpread == true end, function(v)
Cfg.NoSpread = v
if S.Aim and S.Aim.applyWeaponMods then S.Aim.applyWeaponMods() end
end)
XYZ.Section("WEAPON & AMMO QUICK BUY", "ซื้ออาวุธ & เติมกระสุน (ร้านอาวุธ)", "AIM_SHOP")
local weapOpts = {
{ key = "BuyAmmo", label = "กระสุนลูกโม่ Revolver x30 (3K)" },
{ key = "BuyAmmoFlintlockMusket", label = "ลูกปืนคาบศิลา x10 (3K)" },
{ key = "BuyAmmoSawedOffShotgun", label = "ลูกซองสั้น x12 (3K)" },
{ key = "BuyAmmoThompson", label = "กระสุน Thompson x50 (3K)" },
{ key = "BuyAmmoBow", label = "ลูกธนู x20 (1K)" },
{ key = "BuySword", label = "ซื้อดาบ Sword (10K)" },
{ key = "BuyRevolver", label = "ซื้อปืนลูกโม่ Revolver (50K)" },
{ key = "BuyRangedBow", label = "ซื้อธนู Bow (15K)" },
{ key = "BuyRangedSawedOffShotgun",label = "ซื้อลูกซองตัดสั้น (60K)" },
{ key = "BuyRangedFlintlockMusket",label = "ซื้อปืนคาบศิลา (70K)" },
{ key = "BuyRangedThompson", label = "ซื้อปืนกล Thompson (100K)" },
{ key = "BuyDynamite", label = "ซื้อไดนาไมต์ (10K)" },
}
XYZ.Dropdown("Select Weapon / Ammo", "เลือกรายการที่จะซื้อ", weapOpts, function() return Cfg.BuyWeaponItem or "BuyAmmo" end, function(k) Cfg.BuyWeaponItem = k end)
XYZ.Button("Buy Selected Weapon / Ammo", "ไปซื้อรายการที่เลือกทันที", "bolt", function()
task.spawn(function() S.Eco.buyWeapon(Cfg.BuyWeaponItem) end)
end)
end)
XYZ.RegisterPageBuilder(pAimFilter, function()
XYZ.SetCategoryTarget("AIMFILTER")
XYZ.Section("AIMBOT WHITELIST (รายชื่อที่ไม่ล็อคเป้า)", "เพิ่มรายชื่อผู้เล่นที่จะไม่ล็อค/ไม่ยิงโดน (รองรับทั้งพิมพ์ชื่อ & เลือกจากเซิร์ฟ)", "AIMFILTER")
XYZ.Input("Add Player (Username / Display)", "พิมพ์ชื่อผู้เล่นที่จะไม่ล็อค", "พิมพ์ชื่อตัวละคร (เช่น Player1)...", function() return "" end, "Add", "เพิ่ม", function(txt, box)
local okA, res = S.addAimIgnore(txt)
if okA then
if box then box.Text = "" end
S.VUI.notify("เพิ่ม " .. tostring(res) .. " เข้ารายชื่อไม่ล็อคเป้าแล้ว", 3)
S.VUI.refreshAll(true)
else
S.VUI.notify(tostring(res), 2.5)
end
end)
XYZ.Dropdown("Pick Online Player (Easy Add)", "เลือกผู้เล่นในเซิร์ฟนี้ (ไม่ต้องพิมพ์)", {}, nil, function(k)
if k == "__NONE__" then return end
local okA, res = S.addAimIgnore(k)
if okA then
S.VUI.notify("เพิ่ม " .. tostring(res) .. " เข้ารายชื่อไม่ล็อคเป้าแล้ว", 3)
else
if S.removeAimIgnore(k) then
S.VUI.notify("นำ " .. tostring(k) .. " ออกจากรายชื่อไม่ล็อคแล้ว", 2.5)
end
end
S.VUI.refreshAll(true)
end, {
actionMode = true,
placeholder = "แตะเลือกผู้เล่นในเซิร์ฟ...",
getOptions = function()
local opts = {}
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= lp then
local _, facTh = S.getPlayerFaction(pl)
local mark = S.isAimIgnoredPlayer(pl) and " [งดล็อค ✓]" or ""
table.insert(opts, {
key = pl.Name,
label = string.format("[%s] %s (@%s)%s", facTh, pl.DisplayName, pl.Name, mark),
})
end
end
if #opts == 0 then
table.insert(opts, { key = "__NONE__", label = "ไม่มีผู้เล่นอื่นในเซิร์ฟเวอร์" })
end
return opts
end,
})
XYZ.Dropdown("Remove Ignored Player", "เลือกลบรายชื่อออกจากรายการห้ามล็อค", {}, nil, function(k)
if k == "__NONE__" then return end
if S.removeAimIgnore(k) then
S.VUI.notify("ลบ " .. tostring(k) .. " ออกจากรายการไม่ล็อคแล้ว", 2.5)
S.VUI.refreshAll(true)
end
end, {
actionMode = true,
placeholder = "แตะเลือกลบชื่อ...",
getOptions = function()
local opts = {}
for _, name in ipairs(S.getAimIgnoreList()) do
table.insert(opts, { key = tostring(name), label = "ลบ: " .. tostring(name) })
end
if #opts == 0 then
table.insert(opts, { key = "__NONE__", label = "ยังไม่มีรายชื่อในรายการห้ามล็อค" })
end
return opts
end,
})
XYZ.Info("Aimbot Ignore List", "รายชื่อที่ไม่ล็อคเป้าปัจจุบัน", function()
local list = S.getAimIgnoreList()
if #list == 0 then return "ว่าง (0 คน)" end
return string.format("%d คน: %s", #list, table.concat(list, ", "))
end)
XYZ.Button("Clear Ignore List", "ล้างรายชื่อห้ามล็อคทั้งหมด", "close", function()
S.clearAimIgnore()
S.VUI.notify("ล้างรายชื่อห้ามล็อคทั้งหมดแล้ว", 2.5)
S.VUI.refreshAll(true)
end, true)
XYZ.Section("FACTION TARGETING & NAMETAG ESP", "เลือกยิงเฉพาะ โจร / ตำรวจ + โชว์ยศใน Nametag ESP", "AIMFILTER_SIDE")
XYZ.Dropdown("Target Faction Filter", "เลือกฝ่ายที่จะให้ Aimbot ล็อค/ยิง", {
{ key = "All", label = "ทุกฝ่าย (ตำรวจ · โจร · ประชาชน)" },
{ key = "CriminalOnly", label = "ยิงเฉพาะ โจร (RED / มีค่าหัว)" },
{ key = "PoliceOnly", label = "ยิงเฉพาะ ตำรวจ (BLUE)" },
{ key = "PoliceAndCriminal", label = "ยิงเฉพาะ โจร + ตำรวจ (ไม่ยิงประชาชน)" },
}, function() return Cfg.AimFactionFilter or "All" end, function(k)
Cfg.AimFactionFilter = k
if S.Aim then S.Aim.stickyModel, S.Aim.stickyPart, S.Aim.stickyIsMob = nil, nil, false end
end)
XYZ.Toggle("Ignore Clan / Guild Members", "ไม่ล็อคคนในแคลน / กิลด์เดียวกัน", function() return Cfg.AimIgnoreClan ~= false end, function(v)
Cfg.AimIgnoreClan = v
if S.Aim then S.Aim.stickyModel, S.Aim.stickyPart, S.Aim.stickyIsMob = nil, nil, false end
end)
XYZ.Toggle("Show Police / Criminal on Nametag ESP", "โชว์ป้าย [ตำรวจ] / [โจร] / [ประชาชน] บน Nametag ESP", function() return Cfg.ESPFactionTag ~= false end, function(v)
Cfg.ESPFactionTag = v
end)
XYZ.Toggle("Player ESP (Nametag + HP/STA)", "เปิดมองทะลุผู้เล่น (เห็นป้าย ตำรวจ / โจร ทันที)", function() return Cfg.ESPPlayer end, function(v)
Cfg.ESPPlayer = v
end)
XYZ.Info("Online Factions Count", "จำนวนฝ่ายในเซิร์ฟเวอร์นี้", function()
local pol, crm, cit = 0, 0, 0
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= lp then
local f = S.getPlayerFaction(pl)
if f == "Police" then pol += 1
elseif f == "Criminal" then crm += 1
else cit += 1 end
end
end
return string.format("ตำรวจ %d · โจร %d · ประชาชน %d", pol, crm, cit)
end)
end)
XYZ.RegisterPageBuilder(pTrain, function()
XYZ.SetCategoryTarget("TRAINMED")
XYZ.Section("PHYSICAL CULTIVATION", "ฝึกวิชากายอัตโนมัติ (โรงฝึก)", "TRAINMED")
XYZ.Toggle("Auto Physical Train", "เปิดออโต้ฝึกวิชากาย (โรงฝึก)", function() return Cfg.Train end, function(v) S.setMode("Train", v) end)
XYZ.Toggle("Infinite Stamina & Auto Run (Training)", "วิ่งตลอดเวลา Stamina ไม่ลด ไม่เหนื่อย (ตอนฝึกวิชา)", function() return Cfg.TrainAutoSprint ~= false end, function(v) Cfg.TrainAutoSprint = v; if S.QoL and S.QoL.applyInfStamina then S.QoL.applyInfStamina() end end)
XYZ.Dropdown("Train Focus Line", "สายวิชาที่ต้องการฝึก", {
{ key = "Auto", label = "อัตโนมัติทุกสาย" },
{ key = "Strength", label = "พลังหมัด (ต่อยเป้า)" },
{ key = "Durability", label = "ความทนทาน (ซุง)" },
{ key = "Agility", label = "ความว่องไว (ด่าน)" },
{ key = "Stamina", label = "พละกำลัง (วิ่งลู่)" },
}, function() return Cfg.TrainLine end, function(k) Cfg.TrainLine = k end)
XYZ.Toggle("Auto Promote Rank", "เลื่อนขั้นวิชากายอัตโนมัติ", function() return Cfg.TrainPromote end, function(v) Cfg.TrainPromote = v end)
XYZ.Toggle("Auto Accept Rank Quest", "รับภารกิจเลื่อนขั้นอัตโนมัติ", function() return Cfg.TrainQuest end, function(v) Cfg.TrainQuest = v end)
XYZ.Slider("Rest At Fatigue", "พักฟื้นเมื่อความล้าถึง", 20, 90, function() return Cfg.TrainRestAt end, "%", function(v) Cfg.TrainRestAt = v end, 5)
XYZ.Button("Check Cultivation State", "เช็คขั้นวิชากายล่าสุด", "info", function()
local st = S.cultGetState()
S.VUI.notify(st and string.format("วิชากาย · ล้า %d%%", math.floor(tonumber(st.fatigue) or 0)) or "ยังไม่มีข้อมูลวิชากาย", 3)
end)
XYZ.Button("Promote Cultivation Now", "เลื่อนขั้นวิชากายทันที", "bolt", function()
local n = S.cultPromoteAll()
S.VUI.notify(n > 0 and ("เลื่อนขั้นสำเร็จ " .. n .. " สาย!") or "ยังไม่ครบเงื่อนไข", 3)
end)
XYZ.Section("MAGIC SPELLS & MEDITATION", "ร่ายอาคม & นั่งสมาธิ", "TRAIN_MAGIC")
XYZ.Toggle("Auto Spell Chain", "ร่ายอาคมต่อเนื่อง (Spell Chain)", function() return Cfg.SpellChain end, function(v) Cfg.SpellChain = v end)
XYZ.Toggle("Keep Invisibility", "หายตัวต่อเนื่อง (InvisKeep)", function() return Cfg.InvisKeep end, function(v) Cfg.InvisKeep = v end)
XYZ.Dropdown("Meditation Zone", "แดนสมาธิที่จะไปนั่ง", {
{ key = "lv3", label = "แดนสมาธิ Lv.3 (+20%)" },
{ key = "lv1", label = "แดนสมาธิ Lv.1 (+5%)" },
{ key = "temple", label = "วัด / เกจิอาจารย์ (Temple)" },
}, function() return Cfg.MeditateZone end, function(k) Cfg.MeditateZone = k end)
XYZ.Toggle("Auto Meditate", "นั่งสมาธิเพิ่มความชำนาญเอง", function() return Cfg.AutoMeditate end, function(v) Cfg.AutoMeditate = v; if v then S.VUI.setStatus("เริ่มทำงาน: นั่งสมาธิ") end end)
end)
XYZ.RegisterPageBuilder(pEsp, function()
XYZ.SetCategoryTarget("ESP")
XYZ.Section("PLAYERS & NPCS ESP", "มองทะลุผู้เล่น & ร้านค้า/NPC", "ESP")
XYZ.Toggle("Player ESP", "มองทะลุผู้เล่น (ESP Player)", function() return Cfg.ESPPlayer end, function(v) Cfg.ESPPlayer = v end)
XYZ.Toggle("Show Police / Criminal Tag on Nametag", "โชว์ป้าย [ตำรวจ / โจร / ประชาชน] ใน Nametag ESP", function() return Cfg.ESPFactionTag ~= false end, function(v) Cfg.ESPFactionTag = v end)
XYZ.Slider("Player ESP Distance", "ระยะแสดงผล ESP ผู้เล่น", 50, 3000, function() return Cfg.ESPPlayerDist end, " m", function(v) Cfg.ESPPlayerDist = v end, 50)
XYZ.Toggle("NPC / Shop ESP", "เห็น NPC / ร้านค้าทะลุ", function() return Cfg.ESPNpc end, function(v) Cfg.ESPNpc = v end)
XYZ.Toggle("Wandering Monk ESP", "เห็นตำแหน่งพระธุดงค์ทะลุทุกแมพ", function() return Cfg.ESPMonk end, function(v) Cfg.ESPMonk = v end)
XYZ.Slider("General ESP Distance", "ระยะมองทะลุทั่วไป", 50, 1000, function() return Cfg.ESPDist end, " m", function(v) Cfg.ESPDist = v end, 25)
XYZ.Section("ANIMALS & WORLD BOSSES ESP", "มองทะลุสัตว์ป่า & บอสโลก", "ESP_MOBS")
XYZ.Toggle("Boar ESP", "เห็นหมูป่าทะลุ", function() return Cfg.ESPHunt end, function(v) Cfg.ESPHunt = v end)
XYZ.Toggle("Deer ESP", "เห็นกวางป่าทะลุ", function() return Cfg.ESPDeer end, function(v) Cfg.ESPDeer = v end)
XYZ.Toggle("Snake ESP", "เห็นงูทะลุ", function() return Cfg.ESPSnake end, function(v) Cfg.ESPSnake = v end)
XYZ.Toggle("Crocodile ESP", "เห็นจระเข้ทะลุ", function() return Cfg.ESPCroc end, function(v) Cfg.ESPCroc = v end)
XYZ.Toggle("Tiger ESP", "เห็นเสือทะลุ", function() return Cfg.ESPTiger end, function(v) Cfg.ESPTiger = v end)
XYZ.Toggle("Garuda Boss ESP (พญาครุฑ)", "มองทะลุพญาครุฑ (Garuda)", function() return Cfg.ESPGaruda == true end, function(v) Cfg.ESPGaruda = v end)
XYZ.Toggle("World Boss & Preta ESP", "เห็นผีเปรต & World Boss ทั้งหมดทะลุ", function() return Cfg.ESPBoss end, function(v) Cfg.ESPBoss = v end)
XYZ.Section("RESOURCES ESP", "มองทะลุแร่ · สมุนไพร · ต้นสน · เขี้ยวพญานาค", "ESP_RES")
XYZ.Toggle("Naga Fang ESP", "เห็นเขี้ยวพญานาคทะลุ", function() return Cfg.ESPNagaFang == true end, function(v) Cfg.ESPNagaFang = v end)
XYZ.Toggle("Ore ESP", "เห็นก้อนแร่ทะลุ", function() return Cfg.ESPOre end, function(v) Cfg.ESPOre = v end)
XYZ.Toggle("Herb ESP", "เห็นสมุนไพรทะลุ", function() return Cfg.ESPHerb end, function(v) Cfg.ESPHerb = v end)
XYZ.Toggle("Pine Tree ESP", "เห็นต้นสนทะลุ", function() return Cfg.ESPTree end, function(v) Cfg.ESPTree = v end)
end)
XYZ.RegisterPageBuilder(pTitle, function()
XYZ.SetCategoryTarget("TITLEFARM")
XYZ.Section("AUTO TITLE FARM (DEMON PATH · PVE ONLY)", "ปั้มฉายาเส้นทางอสูรคลั่ง (มอนสเตอร์ & บอสเท่านั้น)", "TITLEFARM")
XYZ.Toggle("Auto Farm Demon Titles (I-V)", "เปิดปั้มฉายาเส้นทางอสูรอัตโนมัติ (แยกส่วน · ไม่กระทบเมนูอื่น)", function() return Cfg.TitleDemonAuto end, function(v)
Cfg.TitleDemonAuto = v
if v then
if S.mode then S.setMode(S.mode, false) end
Cfg.AutoFish = false
Cfg.FishBoat = false
Cfg.AutoCastNet = false
Cfg.NagaFangAuto = false
Cfg.NagaScaleAuto = false
Cfg.NagaDropsAuto = false
Cfg.AutoFindMonk = false
if S.clearHuntToggles then S.clearHuntToggles(false) end
S.State.travelCancel = false
S.VUI.setStatus("เริ่มทำงาน: ปั้มฉายาเส้นทางอสูร (มอนสเตอร์ & บอส)")
task.spawn(function()
if S.TitleFarm then S.TitleFarm.refresh(true) end
end)
else
S.Travel.stop(true)
S.VUI.setStatus("พร้อมใช้งาน")
end
S.VUI.refreshAll()
end)
XYZ.Info("Demon Title Progress", "ความคืบหน้าฉายาอสูร", function()
return S.TitleFarm and S.TitleFarm.getSummary() or "-"
end)
XYZ.Info("All Tiers (I - V)", "สรุปเงื่อนไขทั้ง 5 ขั้น", function()
return S.TitleFarm and S.TitleFarm.getBreakdownText() or "-"
end)
XYZ.Dropdown("Progression Mode", "ลำดับความสำคัญในการฟาร์ม", {
{ key = "Auto", label = "อัตโนมัติตามขั้น (เควสก่อน + แวะบอสเมื่อเกิด)" },
{ key = "BossFirst", label = "เน้นล้มบอสเมื่อเกิด (แล้วค่อยตีมอนระหว่างรอ)" },
{ key = "MonstersOnly", label = "ตีแต่มอนสเตอร์อย่างเดียว (ไม่แวะบอส)" },
}, function() return Cfg.TitleFarmFocus or "Auto" end, function(k) Cfg.TitleFarmFocus = k end)
XYZ.Dropdown("Monster Farm Pool", "เลือกมอนสเตอร์สำหรับเก็บยอดฆ่า", {
{ key = "All", label = "ทุกชนิด (ใกล้สุดก่อน: เสือ · จระเข้ · หมู · กวาง · งู)" },
{ key = "tiger", label = "เน้นเสือ (Tiger)" },
{ key = "croc", label = "เน้นจระเข้ (Crocodile)" },
{ key = "boar", label = "เน้นหมูป่า (Boar)" },
{ key = "deer", label = "เน้นกวางป่า (Deer)" },
{ key = "snake", label = "เน้นงู (Snake)" },
}, function() return Cfg.TitleMonsterPool or "All" end, function(k) Cfg.TitleMonsterPool = k end)
XYZ.Toggle("Auto Hunt World Bosses When Spawned", "แวะตีบอสโลก (เปรต · ราชากระดูก · จระเข้ดี ฯลฯ) ทันทีที่เกิด", function() return Cfg.TitleHuntBoss ~= false end, function(v) Cfg.TitleHuntBoss = v end)
XYZ.Toggle("Use Horse While Title Farming", "เรียกม้า & ขี่ม้าไปล่าฉายา", function() return Cfg.TitleUseHorse ~= false end, function(v) Cfg.TitleUseHorse = v end)
XYZ.Toggle("Auto Equip Highest Demon Title", "สวมใส่ฉายาอสูรขั้นสูงสุดให้เองเมื่อปลดล็อก", function() return Cfg.TitleDemonAutoEquip ~= false end, function(v) Cfg.TitleDemonAutoEquip = v end)
XYZ.Button("Refresh Title Progress", "รีเฟรชยอดฉายาจากเซิร์ฟเวอร์", "pulse", function()
if S.TitleFarm then
task.spawn(function()
S.TitleFarm.refresh(true)
S.VUI.refreshAll(true)
S.VUI.notify("อัปเดตสถานะฉายาล่าสุดแล้ว", 2.5)
end)
end
end)
XYZ.Button("Equip Best Unlocked Demon Title", "สวมใส่ฉายาอสูรสูงสุดที่ปลดแล้วทันที", "star", function()
if S.TitleFarm then task.spawn(S.TitleFarm.equipBestDemon, true) end
end)
XYZ.Button("Stop Title Farm Now", "หยุดปั้มฉายาทันที", "close", function()
Cfg.TitleDemonAuto = false
S.Travel.stop(true)
S.VUI.setStatus("พร้อมใช้งาน")
S.VUI.refreshAll(true)
end, true)
end)
XYZ.RegisterPageBuilder(pShop, function()
XYZ.SetCategoryTarget("SHOPCODE")
XYZ.Section("AUTO SELL & GEAR", "ขายของอัตโนมัติ · อัปเกรดย่าม · รางวัล", "SHOPCODE")
XYZ.Info("Current Money", "เงินปัจจุบันในตัว", function() return "฿" .. tostring(S.getMoney()) end)
XYZ.Button("Sell Items Now", "ไปขายของตอนนี้ (เก็บข้าว/น้ำไว้)", "bolt", function() task.spawn(S.doSell, true) end)
XYZ.Toggle("Timed Auto Sell", "ขายของอัตโนมัติตามรอบเวลา", function() return Cfg.AutoSell end, function(v) Cfg.AutoSell = v end)
XYZ.Slider("Sell Interval (s)", "รอบเวลาขายของ (วินาที)", 30, 600, function() return Cfg.SellEvery end, " วิ", function(v) Cfg.SellEvery = v end, 10)
local selNoSell = S.NoSellCatalog[1].id
local noSellOpts = {}
for _, cat in ipairs(S.NoSellCatalog) do table.insert(noSellOpts, { key = cat.id, label = cat.label }) end
XYZ.Dropdown("No-Sell Item Filter", "เลือกของที่ไม่ขาย", noSellOpts, function() return selNoSell end, function(k) selNoSell = k end)
XYZ.Button("Add to No-Sell List", "เพิ่มเข้ารายการไม่ขาย", "shield", function()
Cfg.NoSell = Cfg.NoSell or {}
for _, id in ipairs(Cfg.NoSell) do if id == selNoSell then return end end
table.insert(Cfg.NoSell, selNoSell)
S.save()
S.VUI.notify("เพิ่ม " .. tostring(selNoSell) .. " เข้ารายการไม่ขายแล้ว", 2.5)
end)
XYZ.Button("Remove from No-Sell List", "ลบออกจากรายการไม่ขาย", "close", function()
Cfg.NoSell = Cfg.NoSell or {}
for i = #Cfg.NoSell, 1, -1 do if Cfg.NoSell[i] == selNoSell then table.remove(Cfg.NoSell, i) end end
S.save()
S.VUI.notify("ลบ " .. tostring(selNoSell) .. " ออกจากรายการไม่ขายแล้ว", 2.5)
end)
XYZ.Toggle("Auto Buy Missing Gear", "ไม่มีอุปกรณ์แล้วซื้อเองอัตโนมัติ", function() return Cfg.AutoBuyGear end, function(v) Cfg.AutoBuyGear = v end)
XYZ.Slider("Keep Minimum Money (k)", "เงินติดตัวขั้นต่ำ (พัน)", 0, 100, function() return Cfg.MoneyKeepK end, "k", function(v) Cfg.MoneyKeepK = v end, 1)
XYZ.Button("Upgrade Bag (Next Level)", "ซื้อ/อัปเกรดย่ามขั้นถัดไปทันที", "star", function() task.spawn(S.Eco.buyBagNext) end)
XYZ.Toggle("Auto Daily Rewards", "รับรางวัลรายวันอัตโนมัติ", function() return Cfg.AutoDaily end, function(v) Cfg.AutoDaily = v end)
XYZ.Button("Claim Daily Rewards Now", "กดรับรางวัลรายวันทันที", "star", function() task.spawn(S.Eco.claimAllRewards, true) end)
XYZ.Section("LOTTERY SYSTEM (หวย 10 ตัว)", "ซื้อหวย & เช็คข้อมูลงวดอัตโนมัติ", "SHOP_LOTTO")
XYZ.Info("Lottery Round Info", "สถานะหวยงวดปัจจุบัน", function()
return S.Lottery and S.Lottery.getSummary() or "-"
end)
XYZ.Toggle("Auto Buy Lottery Each Round", "ซื้อหวยสุ่มอัตโนมัติทุกงวดใหม่", function() return Cfg.AutoLottery end, function(v) Cfg.AutoLottery = v end)
XYZ.Slider("Lottery Ticket Qty", "จำนวนใบที่ซื้อต่อครั้ง (2,000/ใบ)", 1, 20, function() return Cfg.LotteryQty or 5 end, " ใบ", function(v) Cfg.LotteryQty = v end, 1)
XYZ.Button("Buy Random Lottery Now", "กดซื้อหวยสุ่มตามจำนวนทันที", "star", function()
if S.Lottery then task.spawn(S.Lottery.buyTickets, Cfg.LotteryQty or 5, true) end
end)
XYZ.Button("Refresh Lottery State", "อัปเดตผลรางวัล & เวลางวดล่าสุด", "pulse", function()
if S.Lottery then task.spawn(function() S.Lottery.refresh(true); S.VUI.refreshAll(true) end) end
end)
XYZ.Section("REDEEM CODES", "ใส่โค้ดรับรางวัลทั้งหมดอัตโนมัติ", "SHOP_CODES")
XYZ.Button("Redeem All Known Codes", "ใส่โค้ดฟรีทั้งหมดที่ยังไม่ได้รับ", "bolt", function()
task.spawn(function()
if not S.R.Rewards then S.R.Rewards = S.rem("PlayerRewards", "Remotes", "Request") end
if not S.R.Rewards then S.VUI.notify("ไม่พบระบบใส่โค้ด", 2.5); return end
local codes = {
"RELEASE", "SORRY", "1KPLAYER", "10KVISITS", "BETAGAME", "100KVISITS",
"SHUTDOWN", "100KMONEY", "UPDATE1", "IMSORRYAIYA", "SORRYSLOW",
"1000JOINS", "SORRYX2", "99REROLL", "DEMONHORSE", "ILOVEAIYA", "SORRYAIYA2",
}
Cfg.RedeemedCodes = type(Cfg.RedeemedCodes) == "table" and Cfg.RedeemedCodes or {}
local cnt = 0
for _, code in ipairs(codes) do
if not Cfg.RedeemedCodes[code] then
local ok = pcall(function() return S.R.Rewards:InvokeServer("redeem", code) end)
if ok then Cfg.RedeemedCodes[code] = true; cnt += 1 end
task.wait(0.15)
end
end
S.save()
S.VUI.notify("เช็กโค้ดครบแล้ว (" .. cnt .. " โค้ด)", 3)
end)
end)
XYZ.Input("Redeem Custom Code", "ใส่โค้ดเพิ่มเติม", "พิมพ์โค้ดที่นี่...", function() return "" end, "Redeem", "แลก", function(txt, box)
local code = tostring(txt or ""):gsub("^%s+", ""):gsub("%s+$", "")
if code == "" or not S.R.Rewards then return end
local ok, res = pcall(function() return S.R.Rewards:InvokeServer("redeem", code) end)
if ok and res ~= false then
if box then box.Text = "" end
S.VUI.notify("ส่งโค้ด: " .. code .. " แล้ว", 3)
else
S.VUI.notify("ใส่โค้ดไม่สำเร็จ: " .. tostring(res), 3)
end
end)
end)
XYZ.RegisterPageBuilder(pGacha, function()
XYZ.SetCategoryTarget("GACHA")
XYZ.Section("AMULET GACHA (เซียนพระ)", "สุ่มพระเครื่องอัตโนมัติ", "GACHA")
XYZ.Toggle("Auto Roll Amulet", "เปิดสุ่มพระเครื่องอัตโนมัติ", function() return Cfg.AmuletAuto end, function(v) Cfg.AmuletAuto = v end)
XYZ.Slider("Amulet Slot", "ช่องสุ่มพระเครื่อง (1-3)", 1, 3, function() return Cfg.AmuletSlot or 1 end, "", function(v) Cfg.AmuletSlot = v end, 1)
XYZ.Dropdown("Stop At Amulet Tier", "หยุดเมื่อสุ่มได้ระดับ", {
{ key = "Common", label = "Common" },
{ key = "Uncommon", label = "Uncommon" },
{ key = "Rare", label = "Rare" },
{ key = "Epic", label = "Epic" },
{ key = "Legendary", label = "Legendary" },
{ key = "Mythical", label = "Mythical" },
}, function() return Cfg.AmuletStopTier or "Legendary" end, function(k) Cfg.AmuletStopTier = k end)
XYZ.Info("Amulet Gacha Status", "ผลสุ่มพระล่าสุด", function()
local st = S.Gacha and S.Gacha.amuletState
return st and string.format("#%d · %s [%s] (Pity %d)", st.rolls, tostring(st.lastName), tostring(st.lastTier), tonumber(st.pityLeft) or 0) or "-"
end)
XYZ.Button("Roll Amulet Once", "เดินทางไปสุ่มพระ 1 ครั้งทันที", "bolt", function()
if S.Gacha then task.spawn(S.Gacha.rollAmuletOnce, true) end
end)
XYZ.Section("NAGA MOUNTAIN SHRINE (ภูเขานาคา)", "สุ่มแท่นอัญเชิญภูเขานาคา (เลือกจำนวนสุ่ม & หยุดเมื่อได้ของแรร์ดีที่สุด)", "GACHA_NAGA")
XYZ.Toggle("Auto Summon Naga Shrine", "เปิดสุ่มภูเขานาคาอัตโนมัติ", function() return Cfg.NagaGachaAuto end, function(v)
Cfg.NagaGachaAuto = v
if S.Gacha and S.Gacha.nagaState then S.Gacha.nagaState.batchDone = 0 end
if not v then S.Travel.stop(true) end
end)
XYZ.Dropdown("Summon Pack Size", "จำนวนการสุ่มต่อ 1 รอบกด (แพ็ค)", {
{ key = 1, label = "ทีละ 1 ครั้ง (50,000)" },
{ key = 3, label = "ทีละ 3 ครั้ง (150,000)" },
{ key = 10, label = "ทีละ 10 ครั้ง (500,000)" },
}, function() return tonumber(Cfg.NagaGachaCount) or 1 end, function(k) Cfg.NagaGachaCount = tonumber(k) or 1 end)
XYZ.Slider("Auto Rounds Per Run (0 = Loop)", "สุ่มอัตโนมัติทีละกี่รอบ (0 = วนเรื่อยๆ จนได้ของแรร์)", 0, 50, function() return math.clamp(tonumber(Cfg.NagaGachaRounds) or 0, 0, 50) end, " รอบ", function(v) Cfg.NagaGachaRounds = v end, 1)
XYZ.Dropdown("Stop When Rare Obtained", "เงื่อนไขหยุดเมื่อได้ของแรร์", {
{ key = "BestMythic", label = "ของแรร์ที่ดีที่สุด (ม้านิลมังกร · Mythic)" },
{ key = "BothSpecial", label = "ได้ครบทั้ง ม้านิลมังกร + ดาบเสือยศ" },
{ key = "AnySpecial", label = "ได้ของแรร์พิเศษใดก็ได้ (Mythic / Legendary)" },
{ key = "Never", label = "ไม่หยุดอัตโนมัติ (สุ่มจนครบรอบ / เงินหมด)" },
}, function() return Cfg.NagaGachaStopMode or "BestMythic" end, function(k)
Cfg.NagaGachaStopMode = k
Cfg.NagaGachaStopSpecial = (k ~= "Never")
end)
XYZ.Info("Naga Shrine Status", "สถานะแท่นภูเขานาคา", function()
local st = S.Gacha and S.Gacha.nagaState
local rLim = tonumber(Cfg.NagaGachaRounds) or 0
local bTxt = (rLim > 0 and st) and string.format(" · รอบ %d/%d", st.batchDone or 0, rLim) or ""
return st and string.format("#%d%s · %s (Pity %d/100)", st.rolls, bTxt, tostring(st.lastReward), tonumber(st.pity) or 0) or "-"
end)
XYZ.Button("Summon Naga Once", "ไปสุ่มภูเขานาคาตอนนี้", "bolt", function()
if S.Gacha then task.spawn(S.Gacha.summonNagaOnce, true) end
end)
XYZ.Section("SACRED SCRIPTURE (คัมภีร์ศักดิ์สิทธิ์)", "ตรวจสอบวัตถุดิบ & ตราปราบบอส · เดินไปตีคัมภีร์ที่เมืองร้างปล่องฟ้า", "GACHA_SACRED")
XYZ.Info("Sacred Scripture Status", "สถานะคัมภีร์ศักดิ์สิทธิ์", function()
return (S.Eco and S.Eco.getSacredSummary) and S.Eco.getSacredSummary() or "-"
end)
XYZ.Button("Go & Craft Sacred Scripture", "เดินทางไปทั่งโบราณ (เมืองร้างปล่องฟ้า) + ตีคัมภีร์ศักดิ์สิทธิ์ทันที", "star", function()
if S.Eco then task.spawn(S.Eco.craftSacredScripture) end
end)
XYZ.Section("WANDERING MERCHANT (พ่อค้าเร่)", "ลงทุนพ่อค้าเร่ (ตลาดม้า)", "GACHA_MERCH")
XYZ.Toggle("Auto Visit & Invest Merchant", "ไปคุย/ลงทุนพ่อค้าเร่อัตโนมัติ", function() return Cfg.MerchantAuto end, function(v) Cfg.MerchantAuto = v end)
XYZ.Slider("Minimum Money To Invest (K)", "เงินขั้นต่ำก่อนไปลงทุน (x1,000)", 100, 5000, function() return math.floor((tonumber(Cfg.MerchantThreshold) or 1000000) / 1000) end, "K", function(v) Cfg.MerchantThreshold = v * 1000 end, 50)
XYZ.Button("Visit Merchant Now", "ไปหาพ่อค้าเร่ทันที", "bolt", function()
if S.Eco then task.spawn(S.Eco.doMerchantVisit) end
end)
end)
XYZ.RegisterPageBuilder(pTravel, function()
XYZ.SetCategoryTarget("TRAVEL")
XYZ.Section("HORSE, BOAT & RESPAWN", "ม้า · เรือพาย · ความเร็วเดินทาง · จุดเกิด", "TRAVEL")
XYZ.Dropdown("Travel Mode", "โหมดเดินทางหลัก", {
{ key = "ride", label = "Ride (ขี่ม้าเดินตามพื้น — ปลอดภัยสุด)" },
{ key = "tween", label = "Safe Tween (ความเร็วควบคุมกันเตะ)" },
}, function() return Cfg.TravelMode or "ride" end, function(k) Cfg.TravelMode = k end)
XYZ.Slider("Tween Travel Speed", "ความเร็ว Tween เดินทาง (Safe Max 48)", 20, 48, function() return math.clamp(Cfg.TweenSpeed or 44, 20, 48) end, "", function(v) Cfg.TweenSpeed = v end, 2)
XYZ.Toggle("Use Horse On Long Trips", "เรียกม้าขี่เมื่อระยะไกล", function() return Cfg.HorseRide end, function(v) Cfg.HorseRide = v end)
XYZ.Slider("Min Horse Distance", "ระยะเริ่มเรียกม้า (studs)", 40, 300, function() return Cfg.HorseMinDist or 120 end, " m", function(v) Cfg.HorseMinDist = v end, 10)
XYZ.Toggle("Horse Speed Boost", "เร่งความเร็วม้า", function() return Cfg.HorseBoost end, function(v) Cfg.HorseBoost = v end)
XYZ.Slider("Horse Speed (%)", "ความเร็วม้า (%)", 80, 140, function() return Cfg.HorseSpeed end, "%", function(v) Cfg.HorseSpeed = v end, 5)
XYZ.Toggle("Horse Water Walk", "เปิด/ปิด ม้าวิ่งบนน้ำ (กันตรวจจับ)", function() return Cfg.DragonWater == true end, function(v) Cfg.DragonWater = v; S.save() end)
XYZ.Toggle("Horse Noclip (Safe)", "เปิด/ปิด ม้า Noclip ทะลุสิ่งกีดขวาง (กันเตะ)", function() return Cfg.HorseNoclip == true end, function(v) Cfg.HorseNoclip = v; if not v and S.Travel.restoreHorseNoclip then S.Travel.restoreHorseNoclip() end; S.save() end)
XYZ.Toggle("Player Walk on Water", "เปิด/ปิด ตัวละครเดินบนน้ำ", function() return Cfg.WalkOnWater == true end, function(v) Cfg.WalkOnWater = v; S.save() end)
XYZ.Dropdown("Client Horse Skin", "สกินม้า (เห็นแค่เรา)", {
{ key = "default", label = "ม้าเดิมของเรา" },
{ key = "demon", label = "ม้าปีศาจ" },
{ key = "nilmangkorn", label = "ม้านิลมังกร" },
{ key = "royal", label = "ม้าหลวง" },
{ key = "war", label = "ม้าศึก" },
{ key = "village", label = "ม้าบ้าน" },
}, function() return Cfg.HorseSkin end, function(k) Cfg.HorseSkin = k; S.QoL.applyHorseSkin() end)
XYZ.Toggle("Boat Speed Boost", "เร่งความเร็วเรือพาย", function() return Cfg.BoatBoost end, function(v) Cfg.BoatBoost = v end)
XYZ.Slider("Boat Speed (%)", "ความเร็วเรือพาย (%)", 100, 170, function() return Cfg.BoatSpeed end, "%", function(v) Cfg.BoatSpeed = v end, 5)
XYZ.Button("Set Spawn to Nearest Town", "ตั้งจุดเกิดที่เมืองใกล้ตัว", "pin", function()
local r = S.hrp()
if not r then return end
local town = S.Travel.nearestTown(r.Position)
if town then
Cfg.PreferredSpawnTown = town.id
if S.R.SpawnSelect then pcall(function() S.R.SpawnSelect:FireServer("Choose", town.id) end) end
S.save()
S.VUI.notify("ตั้งจุดเกิดเป็น " .. town.name, 3)
end
end)
XYZ.Button("Reset Character (Respawn)", "รีตัวละคร (กลับจุดเกิด)", "alert", function()
local hum = S.hum(); if hum then hum.Health = 0 end
end)
XYZ.Section("WANDERING MONK FINDER (หาพระธุดงค์)", "ตรวจจับ แจ้งเตือน และเดินทางไปหาพระธุดงค์อัตโนมัติ", "TRAVEL_MONK")
XYZ.Info("Wandering Monk Status", "สถานะพระธุดงค์", function()
return S.MonkFinder and S.MonkFinder.getSummary() or "กำลังโหลด..."
end)
XYZ.Toggle("Auto Find Wandering Monk", "วิ่งไปหาพระธุดงค์อัตโนมัติเมื่อเกิดในแมพ", function() return Cfg.AutoFindMonk end, function(v)
Cfg.AutoFindMonk = v
if v then
if S.mode then S.setMode(S.mode, false) end
Cfg.NagaFangAuto = false
Cfg.NagaScaleAuto = false
Cfg.NagaDropsAuto = false
Cfg.AutoFish = false
Cfg.FishBoat = false
Cfg.AutoCastNet = false
Cfg.TitleDemonAuto = false
if S.clearHuntToggles then S.clearHuntToggles(false) end
S.State.travelCancel = false
S.VUI.setStatus("เริ่มทำงาน: หาพระธุดงค์อัตโนมัติ")
else
S.Travel.stop(true)
S.VUI.setStatus("หยุดหาพระธุดงค์แล้ว")
end
S.VUI.refreshAll(true)
S.save()
end)
XYZ.Toggle("Auto Talk When Arrived", "กดสนทนา (MonkTalk) อัตโนมัติเมื่อถึงตัวพระธุดงค์", function() return Cfg.MonkAutoTalk end, function(v) Cfg.MonkAutoTalk = v; S.save() end)
XYZ.Toggle("Auto Talk ALL Choices", "สนทนากับพระธุดงค์ให้ครบทุกช้อยอัตโนมัติ", function() return Cfg.MonkAutoTalkAll ~= false end, function(v) Cfg.MonkAutoTalkAll = v; S.save() end)
XYZ.Toggle("Auto Learn Monk Skill", "กดเรียนวิชาพระธุดงค์อัตโนมัติ (เมื่อมีคัมภีร์ศักดิ์สิทธิ์)", function() return Cfg.MonkAutoLearn end, function(v) Cfg.MonkAutoLearn = v; S.save() end)
XYZ.Dropdown("Monk Skill Line", "สายวิชาพระธุดงค์ที่จะเรียน", {
{ key = "naga", label = "สายพญานาค (Naga)" },
{ key = "garuda", label = "สายพญาครุฑ (Garuda)" },
{ key = "tiger", label = "สายพยัคฆ์/เสือ (Tiger)" },
}, function() return Cfg.MonkLearnLine or "naga" end, function(k) Cfg.MonkLearnLine = k; S.save() end)
XYZ.Toggle("Wandering Monk ESP", "แสดงป้ายชื่อ + เมือง + ระยะของพระธุดงค์ทะลุกำแพง", function() return Cfg.ESPMonk end, function(v) Cfg.ESPMonk = v; S.VUI.refreshAll(true); S.save() end)
XYZ.Toggle("Monk Spawn Alert", "แจ้งเตือนทันทีเมื่อพระธุดงค์เกิดในเซิร์ฟเวอร์", function() return Cfg.MonkAlert end, function(v) Cfg.MonkAlert = v; S.save() end)
XYZ.Button("Go & Learn Monk Skill Now", "เดินไปหาพระธุดงค์ + เรียนวิชาทันที (1 ครั้ง)", "primary", function()
if S.MonkFinder then
task.spawn(S.MonkFinder.goToMonkOnce, true)
end
end)
XYZ.Section("SEARCH & SAFE TRAVEL POIS", "ค้นหา & เดินทางไปจุดสำคัญตามหมวดหมู่ (Safe Route)", "TRAVEL_POI")
XYZ.Input("Search Location & Travel", "ค้นหาชื่อสถานที่", "พิมพ์ เช่น พรานป่า, เกลือ...", function() return "" end, "Go", "เดินทาง", function(query)
local q = string.lower(tostring(query or ""):gsub("^%s+", ""):gsub("%s+$", ""))
if q == "" then return end
for _, grp in ipairs(S.POI_Groups) do
for _, entry in ipairs(grp.items) do
if string.find(string.lower(entry.name), q, 1, true) then
S.Travel.stop(true)
task.wait(0.05)
task.spawn(S.Travel.goTo, S.resolvePOI(entry), 8, entry.name)
return
end
end
end
S.VUI.notify("ไม่พบสถานที่ชื่อ: " .. tostring(query), 2.5)
end)
for _, grp in ipairs(S.POI_Groups) do
local opts = {}
for idx, entry in ipairs(grp.items) do
table.insert(opts, { key = idx, label = entry.name, entry = entry })
end
XYZ.Dropdown("POI: " .. grp.cat, grp.cat, opts, nil, function(_, _, opt)
local entry = opt and opt.entry
if not entry then return end
if S.State.travelBusy and S.State.travelGoal == entry.name then
S.Travel.stop()
return
end
S.Travel.stop(true)
task.wait(0.05)
task.spawn(S.Travel.goTo, S.resolvePOI(entry), 8, entry.name)
end, { actionMode = true, placeholder = string.format("เลือกจุดเดินทาง (%d)", #opts) })
end
end)
XYZ.RegisterPageBuilder(pVisuals, function()
XYZ.SetCategoryTarget("VISUALS")
XYZ.Section("WORLD VISUALS & CAMERA", "ภาพ · แสงสว่าง · มุมกล้อง", "VISUALS")
XYZ.Toggle("Boost FPS (Smooth Mode)", "โหมดลื่น (ลดแลค / Boost FPS)", function() return Cfg.BoostFPS end, function(v) Cfg.BoostFPS = v; S.QoL.applySmoothMode(v) end)
XYZ.Toggle("Fullbright", "แมพสว่างตลอดเวลา (Fullbright)", function() return Cfg.Fullbright end, function(v) Cfg.Fullbright = v; S.QoL.applyWorldVisuals() end)
XYZ.Toggle("No Blur", "ปิดภาพเบลอ (No Blur)", function() return Cfg.NoBlur end, function(v) Cfg.NoBlur = v end)
XYZ.Toggle("No Rain & Puddles", "ปิดฝน (No Rain)", function() return Cfg.NoRain end, function(v) Cfg.NoRain = v; S.QoL.applyWorldVisuals() end)
XYZ.Toggle("Custom Camera FOV", "ปรับมุมกล้อง (Custom FOV)", function() return Cfg.CustomFOV end, function(v) Cfg.CustomFOV = v; S.QoL.applyWorldVisuals() end)
XYZ.Slider("Camera FOV", "มุมกล้อง (FOV)", 40, 120, function() return Cfg.ViewFOV end, "", function(v) Cfg.ViewFOV = v; S.QoL.applyWorldVisuals() end, 1)
XYZ.Toggle("Unlock Camera Zoom", "ซูมออกได้ไกล (Unlock Zoom)", function() return Cfg.UnlockZoom end, function(v) Cfg.UnlockZoom = v; S.QoL.applyWorldVisuals() end)
XYZ.Slider("Max Camera Zoom", "ซูมไกลสุด", 20, 400, function() return Cfg.MaxZoom end, "", function(v) Cfg.MaxZoom = v; S.QoL.applyWorldVisuals() end, 10)
XYZ.Section("MOVEMENT, IDENTITY & SECURITY", "ความเร็ว · ปลอมชื่อ · ความปลอดภัย", "VIS_SEC")
XYZ.Slider("WalkSpeed Boost", "ความเร็วเดิน/วิ่ง (Safe Max 26)", 16, 26, function() return math.clamp(Cfg.WalkBoost or 16, 16, 26) end, "", function(v) Cfg.WalkBoost = v end, 1)
XYZ.Toggle("Infinite Stamina (Player & Horse)", "วิ่งไม่เหนื่อย (Inf Stamina)", function() return Cfg.InfStamina end, function(v) Cfg.InfStamina = v; if S.QoL and S.QoL.applyInfStamina then S.QoL.applyInfStamina() end end)
XYZ.Toggle("Auto Sprint While Farming", "กด Shift วิ่งอัตโนมัติขณะฟาร์ม", function() return Cfg.Sprint end, function(v) Cfg.Sprint = v end)
XYZ.Toggle("Auto Run Always (All Time)", "วิ่งอัตโนมัติตลอดเวลาที่เดิน (เหมือนเปิดฟาร์ม)", function() return Cfg.AutoSprintAlways end, function(v) Cfg.AutoSprintAlways = v end)
XYZ.Toggle("Stand / Walk on Water", "เปิด/ปิด เดินบนผิวน้ำ (คน)", function() return Cfg.WalkOnWater == true end, function(v) Cfg.WalkOnWater = v; S.save() end)
XYZ.Toggle("Auto Login (PLAY + ประชาชน + สุวรรณ)", "เข้าหน้า Login ออโต้: PLAY -> ประชาชน -> เมืองสุวรรณ", function() return Cfg.AutoLogin == true end, function(v) Cfg.AutoLogin = v end)
XYZ.Toggle("Auto Login: Keep Current Side", "หน้าเลือกฝั่ง: เลือกฝั่งเดิมแทนประชาชน (ถ้าปิด = เลือกประชาชนตลอด)", function() return Cfg.AutoLoginKeepSide == true end, function(v) Cfg.AutoLoginKeepSide = v; S.save() end)
XYZ.Toggle("Hop Server: Spawn Nearest Town to Boss", "ตอน Hop: เลือกเมืองใกล้บอสแทนสุวรรณ (ถ้าปิด = เลือกสุวรรณตลอด)", function() return Cfg.AutoLoginNearestBossTown == true end, function(v) Cfg.AutoLoginNearestBossTown = v; S.save() end)
XYZ.Toggle("Hide @Username & Nameplate", "ซ่อนชื่อจริงบนหัว (@Roblox + ชื่อตัวละคร)", function() return Cfg.HideUsername end, function(v) Cfg.HideUsername = v; if S.QoL and S.QoL.applyNameplate then S.QoL.applyNameplate() end end)
XYZ.Toggle("Fake Nameplate", "ปลอมชื่อในเกม (Fake Name)", function() return Cfg.FakeName end, function(v) Cfg.FakeName = v; if S.QoL and S.QoL.applyNameplate then S.QoL.applyNameplate() end end)
XYZ.Input("Fake Name Text", "ตั้งชื่อปลอม", "พิมพ์ชื่อที่ต้องการ...", function() return Cfg.FakeNameText end, "Set", "ตั้งชื่อ", function(txt)
Cfg.FakeNameText = tostring(txt or "")
if Cfg.FakeNameText ~= "" then Cfg.FakeName = true end
if S.QoL and S.QoL.applyNameplate then S.QoL.applyNameplate() end
end)
XYZ.Toggle("Check Nearby Players (300 st)", "เช็คคนใกล้ก่อนวาป (300 studs)", function() return Cfg.WarpNearCheck end, function(v) Cfg.WarpNearCheck = v end)
XYZ.Toggle("Auto Server Hop on Admin", "เจอแอดมิน = ออกเซิร์ฟทันที", function() return Cfg.AdminHop end, function(v) Cfg.AdminHop = v end)
XYZ.Toggle("Auto Anti-AFK (PC & Mobile 30m+ Safe)", "กันโดนเตะ AFK แม้พับจอ 30+ นาที (แตะจอ/คลิกอัตโนมัติทั้ง PC และมือถือ)", function() return Cfg.AntiAFK end, function(v) Cfg.AntiAFK = v; S.save() end)
XYZ.Slider("Anti-AFK Tap Interval (min)", "ตั้งเวลาแตะจออัตโนมัติ (เช่น 5 หรือ 20 นาที — ระบบยิงก่อนตัด 20 นาทีเสมอ)", 1, 20, function() return math.clamp(tonumber(Cfg.AntiAfkMinutes) or 5, 1, 20) end, " นาที", function(v) Cfg.AntiAfkMinutes = v; S.save() end, 1)
XYZ.Info("Anti-AFK Status", "สถานะระบบกันหลุด AFK", function()
return S.getAntiAfkStatusText and S.getAntiAfkStatusText() or "-"
end)
XYZ.Button("Test Anti-AFK Tap Now", "ทดสอบแตะจอ/คลิกกัน AFK ทันที", "bolt", function()
if S.pulseAntiAfk then
local ok = S.pulseAntiAfk("manual")
S.VUI.notify(ok and "ส่งสัญญาณแตะจอ/คลิก Anti-AFK แล้ว!" or "ไม่สามารถส่งสัญญาณได้ (เช็กเปิด Anti-AFK)", 3)
S.VUI.refreshAll(true)
end
end)
XYZ.Section("FOOD & WATER SURVIVAL", "กินข้าว/ดื่มน้ำ & เติมเสบียงอัตโนมัติ", "VIS_FOOD")
XYZ.Toggle("Auto Eat & Drink", "กินข้าว/น้ำอัตโนมัติจากย่าม", function() return Cfg.AutoEat end, function(v) Cfg.AutoEat = v end)
XYZ.Toggle("Auto Buy Food/Water", "ซื้อข้าว/น้ำอัตโนมัติเมื่อหมด", function() return Cfg.AutoBuyFood end, function(v) Cfg.AutoBuyFood = v end)
XYZ.Slider("Eat Below Hunger", "กินข้าวเมื่อหิว <", 10, 100, function() return Cfg.EatBelow end, "%", function(v) Cfg.EatBelow = v end, 5)
XYZ.Slider("Drink Below Thirst", "ดื่มน้ำเมื่อกระหาย <", 20, 95, function() return Cfg.DrinkBelow end, "%", function(v) Cfg.DrinkBelow = v end, 5)
XYZ.Button("Buy Food & Water Now", "ไปซื้อข้าว & น้ำตอนนี้", "bolt", function() task.spawn(S.Eco.buyFood, true) end)
end)
XYZ.RegisterPageBuilder(pUI, function()
XYZ.SetCategoryTarget("INTERFACE")
XYZ.Section("INTERFACE & APPEARANCE", "ภาษา · ไฟขอบรุ้ง · ขนาด & ปุ่มลัด", "INTERFACE")
local _, setLangSel = XYZ.Selector("Language / ภาษา", "เลือกภาษา UI (ไทย / English)", { "ภาษาไทย (TH)", "English (EN)" }, Core.Lang == "TH" and 1 or 2, function(_, idx)
XYZ.SetLanguage(idx == 1 and "TH" or "EN")
end)
XYZ.SyncLangSelector = setLangSel
XYZ.Slider("Border Speed", "ความเร็วหมุนไฟขอบ UI", 0, 360, function() return Cfg.BorderSpeed end, "°/s", function(v)
Cfg.BorderSpeed = v
Core.BorderSpeed = v
end, 5)
XYZ.Slider("UI Scale", "ปรับขนาด UI", 60, 140, function() return Cfg.UIScalePct end, "%", function(v)
Cfg.UIScalePct = v
Core.UserScale = v / 100
if XYZ.Main.Visible then XYZ.MainScale.Scale = h.fitScale() end
end, 5)
XYZ.Keybind("Menu Toggle Key", "ปุ่มลัดเปิด/ปิดเมนู", function() return Cfg.MenuToggleKeyName or "RightShift" end, function(kcName)
Cfg.MenuToggleKeyName = kcName
S.VUI.notify("เปลี่ยนปุ่มเมนูเป็น " .. tostring(kcName), 2.5)
end)
XYZ.Section("CONFIG & SYSTEM", "บันทึก · โหลดอัตโนมัติ · รีเซ็ตค่า Default · ปิดระบบ", "UI_CONFIG")
XYZ.Button("Save Menu Settings", "เซฟการตั้งค่าเมนู (บันทึก & โหลดอัตโนมัติ)", "notes", function()
S.saveMenuSettings()
S.VUI.notify("เซฟการตั้งค่าเมนูแล้ว! (เปิดรอบหน้าจะโหลดค่านี้ให้อัตโนมัติ)", 3)
end)
XYZ.Toggle("Auto Load Saved Settings", "โหลดค่าที่เซฟไว้อัตโนมัติเมื่อเปิดสคริปต์", function() return Cfg.AutoLoadSavedCfg == true end, function(v)
Cfg.AutoLoadSavedCfg = v
S.save()
S.VUI.notify(v and "เปิดโหลดค่าที่เซฟอัตโนมัติแล้ว" or "ปิดโหลดค่าอัตโนมัติ (เริ่มเป็น Default ทุกครั้ง)", 2.5)
end)
local shareBoxRef = nil
XYZ.Button("Export Config (Copy Code)", "แชร์ Config (คัดลอกโค้ด)", "bolt", function()
local code = S.exportConfig()
if not code then S.VUI.notify("สร้างโค้ด Config ไม่สำเร็จ", 2.5); return end
if shareBoxRef then shareBoxRef.Text = code end
if Exec.setclipboard(code) then
S.VUI.notify("คัดลอกโค้ด Config แล้ว! นำไปแชร์ได้เลย", 3)
else
S.VUI.notify("สร้างโค้ด Config แล้ว! ก๊อปจากช่องด้านล่างได้เลย", 3.5)
end
end)
shareBoxRef = XYZ.Input("Import Config", "นำเข้า Config (วางโค้ด)", "วาง REZERO1:... หรือ JSON", function() return "" end, "Import", "นำเข้า", function(txt, box)
local ok, info = S.importConfig(txt)
if ok then
if box then box.Text = "" end
S.VUI.notify("นำเข้า Config สำเร็จ (" .. tostring(info) .. " ค่า)!", 3)
else
S.VUI.notify("นำเข้าไม่สำเร็จ: " .. tostring(info), 3.5)
end
end)
XYZ.Button("Reset to Default Settings", "รีเซ็ตกลับเป็นค่า Default", "alert", function()
S.resetConfig(true)
S.VUI.notify("รีเซ็ตการตั้งค่าทั้งหมดกลับเป็นค่า Default แล้ว!", 3)
end, true)
XYZ.Button("Copy JobId", "คัดลอก JobId เซิร์ฟเวอร์", "notes", function()
if Exec.setclipboard(game.JobId) then
XYZ.Notify("Copied", trText("JobId copied", "คัดลอก JobId แล้ว"), T.Accent)
else
XYZ.Notify("Unavailable", "setclipboard not supported", T.Red)
end
end)
XYZ.Button("Reset Window Position", "รีเซ็ตตำแหน่งหน้าต่าง UI", "expand", function()
h.tween(XYZ.Main, .5, { Position = UDim2.fromScale(.5, .5) })
end)
XYZ.Button("Shutdown REZERO HUB", "ปิดสคริปต์ทั้งหมด", "close", function()
if typeof(_G.__XYZHUB_SUWANA_SHUTDOWN) == "function" then
_G.__XYZHUB_SUWANA_SHUTDOWN()
end
end, true)
end)
function XYZ.ApplyConfig()
Core.Rainbow = true
Cfg.RainbowBorder = true
Core.BorderSpeed = tonumber(Cfg.BorderSpeed) or 250
Core.UserScale = math.clamp((tonumber(Cfg.UIScalePct) or 100) / 100, 0.6, 1.4)
if XYZ.Main and XYZ.Main.Visible and XYZ.MainScale then
XYZ.MainScale.Scale = h.fitScale()
end
XYZ.SetLanguage(Cfg.UILang == "EN" and "EN" or "TH", true)
end
end)()
;(function()
local h = XYZ._h
local T, Core = XYZ.Theme, XYZ.Core
local new, corner, stroke, tween = h.new, h.corner, h.stroke, h.tween
local trText, mkLabel, icon, iconButton = h.trText, h.mkLabel, h.icon, h.iconButton
local renderXLogo, fitScale = h.renderXLogo, h.fitScale
local Regular, W, H, START = h.Regular, h.W, h.H, h.START
local StatusBar = new("Frame", {
Position = UDim2.fromOffset(222, 580), Size = UDim2.fromOffset(806, 48),
BackgroundColor3 = T.Bar, BackgroundTransparency = .46, Parent = XYZ.Main,
}, { corner(12), stroke(T.Accent, 1, .75) })
local sClose = iconButton(StatusBar, "close", 28, UDim2.fromOffset(12, 10), T.Red, nil, .62)
icon("alert", StatusBar, 22, T.Accent, UDim2.fromOffset(50, 13))
XYZ.MemLbl = mkLabel(StatusBar, "Memory: -- MB", 14, T.Text, Regular, { Position = UDim2.fromOffset(88, 14) })
XYZ.APingLbl = mkLabel(StatusBar, "Avg. Ping: -- ms", 14, T.Text, Regular, { Position = UDim2.fromOffset(282, 14) })
XYZ.FpsLbl = mkLabel(StatusBar, "FPS: --", 14, T.Text, Regular, { Position = UDim2.fromOffset(556, 14), Size = UDim2.fromOffset(110, 20) })
XYZ.RegLbl = mkLabel(StatusBar, "Region: --", 14, T.Text, Regular, {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 14),
Size = UDim2.fromOffset(150, 20), TextXAlignment = Enum.TextXAlignment.Right,
})
new("Frame", { Position = UDim2.new(1, -10, 1, -30), Size = UDim2.fromOffset(4, 22), BackgroundColor3 = T.Accent, BorderSizePixel = 0, Parent = XYZ.Content }, { corner(2) })
new("Frame", { Position = UDim2.new(1, -30, 1, -10), Size = UDim2.fromOffset(24, 4), BackgroundColor3 = T.Accent, BorderSizePixel = 0, Parent = XYZ.Content }, { corner(2) })
local Handle = new("TextButton", {
Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(204, 262),
Size = UDim2.fromOffset(24, 86), BackgroundColor3 = T.Dark, Parent = XYZ.Main,
}, { corner(12), stroke(T.Accent, 1.5, .35) })
local HandleIcon = icon("chevLeft", Handle, 14, T.Accent, UDim2.fromOffset(5, 14))
for i = 0, 2 do
new("Frame", { Position = UDim2.fromOffset(10, 44 + i * 7), Size = UDim2.fromOffset(4, 4), BackgroundColor3 = T.White, Parent = Handle }, { corner(2) })
end
local function makeDraggable(handle, target, clampTarget)
local dragging, moved, startPos, startInput, dragInput = false, false, nil, Vector3.zero, nil
local function endDrag()
if not dragging then return end
dragging = false; dragInput = nil
if clampTarget and h.clampRestoreBounds then h.clampRestoreBounds() end
end
handle.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging, moved, startInput, startPos, dragInput = true, false, input.Position, target.Position, input
input.Changed:Connect(function()
if (input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel) and dragInput == input then
endDrag()
end
end)
end
end)
XYZ.Bind(UserInputService.InputEnded, function(input)
if dragging and (input == dragInput or (dragInput and dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then
endDrag()
end
end)
XYZ.Bind(UserInputService.WindowFocusReleased, endDrag)
XYZ.Bind(XYZ.Main:GetPropertyChangedSignal("Visible"), function()
if not XYZ.Main.Visible and not clampTarget then endDrag() end
end)
XYZ.Bind(UserInputService.InputChanged, function(input)
if dragging and (input == dragInput or (dragInput and dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
local d = input.Position - startInput
local moveThresh = UserInputService.TouchEnabled and 14 or 8
if d.Magnitude > moveThresh then moved = true end
local nextX = startPos.X.Offset + d.X
local nextY = startPos.Y.Offset + d.Y
if clampTarget then
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
if vp.X >= 100 and vp.Y >= 100 then
local minY = math.max(46, (h.getTopInset and h.getTopInset() or 36) + 38)
local absX = math.clamp(startPos.X.Scale * vp.X + nextX, 40, math.max(40, vp.X - 40))
local absY = math.clamp(startPos.Y.Scale * vp.Y + nextY, minY, math.max(minY, vp.Y - 42))
tween(target, .12, { Position = UDim2.fromOffset(math.floor(absX + 0.5), math.floor(absY + 0.5)) }, Enum.EasingStyle.Sine)
return
end
end
tween(target, .12, {
Position = UDim2.new(startPos.X.Scale, nextX, startPos.Y.Scale, nextY),
}, Enum.EasingStyle.Sine)
end
end)
return function() return moved end
end
makeDraggable(XYZ.TopBar, XYZ.Main, false)
makeDraggable(XYZ.LogoCard, XYZ.Main, false)
local vpConn = nil
local function bindViewportResize()
if vpConn then pcall(function() vpConn:Disconnect() end); vpConn = nil end
local cam = workspace.CurrentCamera
if cam then
vpConn = XYZ.Bind(cam:GetPropertyChangedSignal("ViewportSize"), function()
if h.applyResponsiveScale then h.applyResponsiveScale() end
end)
end
end
bindViewportResize()
XYZ.Bind(workspace:GetPropertyChangedSignal("CurrentCamera"), function()
bindViewportResize()
if h.applyResponsiveScale then h.applyResponsiveScale() end
end)
local function toggleSidebar()
Core.Collapsed = not Core.Collapsed
local off = Core.Collapsed and -210 or 0
local ti = .55
tween(XYZ.Sidebar, ti, { Position = UDim2.fromOffset(12 + off, 12) })
tween(XYZ.Content, ti, { Position = UDim2.fromOffset(222 + off, 12) })
tween(StatusBar, ti, { Position = UDim2.fromOffset(222 + off, 580) })
tween(Handle, ti, { Position = UDim2.fromOffset(Core.Collapsed and 2 or 204, 262) })
tween(HandleIcon, ti, { Rotation = Core.Collapsed and 180 or 0 })
tween(XYZ.Main, ti, { Size = UDim2.fromOffset(W + off, H) })
end
Handle.MouseButton1Click:Connect(toggleSidebar)
XYZ.tSidebar.MouseButton1Click:Connect(toggleSidebar)
XYZ.tPrev.MouseButton1Click:Connect(function() XYZ.SwitchTab(Core.CurrentTab - 1) end)
XYZ.tNext.MouseButton1Click:Connect(function() XYZ.SwitchTab(Core.CurrentTab + 1) end)
local isTouchRestore = UserInputService.TouchEnabled
local restoreSz = isTouchRestore and 46 or 58
local restoreLogoSz = isTouchRestore and 38 or 48
local restoreRad = isTouchRestore and 11 or 13
local Restore = new("TextButton", {
Name = "XYZRestoreLogo", Text = "", AutoButtonColor = false,
AnchorPoint = Vector2.new(.5, .5),
Position = isTouchRestore and UDim2.fromOffset(38, math.max(82, (h.getTopInset and h.getTopInset() or 36) + 46)) or UDim2.new(0, 54, .5, 0),
Size = UDim2.fromOffset(restoreSz, restoreSz), BackgroundColor3 = Color3.fromRGB(9, 13, 22),
Visible = false, Parent = XYZ.Gui,
}, { corner(restoreRad) })
local RestoreStroke = new("UIStroke", { Thickness = isTouchRestore and 2.4 or 2.8, Color = T.White, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = Restore })
XYZ.RestoreRGBGrad = new("UIGradient", {
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 60, 120)),
ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 190, 50)),
ColorSequenceKeypoint.new(0.40, Color3.fromRGB(60, 255, 130)),
ColorSequenceKeypoint.new(0.60, Color3.fromRGB(40, 210, 255)),
ColorSequenceKeypoint.new(0.80, Color3.fromRGB(130, 90, 255)),
ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 60, 120)),
}),
Parent = RestoreStroke,
})
local RestoreScale = new("UIScale", { Scale = 0, Parent = Restore })
renderXLogo(Restore, restoreLogoSz, UDim2.fromScale(.5, .5), Vector2.new(.5, .5))
local restoreWasDragged = makeDraggable(Restore, Restore, true)
XYZ.Restore = Restore
function XYZ.SetVisible(v)
if not Core.SplashDone or Core.Busy or v == Core.Visible then return end
Core.Busy, Core.Visible = true, v
task.delay(0.75, function() if Core.Visible == v then Core.Busy = false end end)
if v then
tween(RestoreScale, .25, { Scale = 0 }).Completed:Connect(function() Restore.Visible = false end)
XYZ.Main.Visible = true
tween(XYZ.MainScale, .55, { Scale = fitScale() }, Enum.EasingStyle.Back).Completed:Wait()
else
tween(XYZ.MainScale, .35, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In).Completed:Wait()
XYZ.Main.Visible = false
Restore.Visible = true
tween(RestoreScale, .4, { Scale = 1 }, Enum.EasingStyle.Back)
end
Core.Busy = false
end
Restore.MouseButton1Click:Connect(function()
if not restoreWasDragged() then XYZ.SetVisible(true) end
end)
XYZ.Tools.compress.MouseButton1Click:Connect(function() XYZ.SetVisible(false) end)
sClose.MouseButton1Click:Connect(function() XYZ.SetVisible(false) end)
XYZ.Bind(UserInputService.InputBegan, function(input, gp)
if gp or not XYZ.IsAlive() then return end
local okKc, kc = pcall(function() return Enum.KeyCode[tostring(S.Cfg.MenuToggleKeyName or "RightShift")] end)
if not okKc or not kc then kc = Enum.KeyCode.RightShift end
if input.KeyCode == kc then XYZ.SetVisible(not Core.Visible) end
end)
XYZ.Tools.gear.MouseButton1Click:Connect(function() XYZ.JumpToSection("INTERFACE") end)
XYZ.LangPill.MouseButton1Click:Connect(function() XYZ.SetLanguage(Core.Lang == "TH" and "EN" or "TH") end)
XYZ.bHome.MouseButton1Click:Connect(function() XYZ.SwitchTab(1) end)
XYZ.bLang.MouseButton1Click:Connect(function() XYZ.SetLanguage(Core.Lang == "TH" and "EN" or "TH") end)
XYZ.bGear.MouseButton1Click:Connect(function() XYZ.JumpToSection("INTERFACE") end)
local frames, lastT, spaceAcc = 0, os.clock(), 0
local defaultBorder = XYZ.BorderGrad.Color
XYZ.Bind(RunService.RenderStepped, function(dt)
frames += 1
local now = os.clock()
if now - lastT >= 1 then Core.FpsNow = frames / (now - lastT); frames = 0; lastT = now end
if XYZ.Main.Visible then
local spd = Core.BorderSpeed or 250
local rot = (XYZ.BorderGrad.Rotation + dt * spd) % 360
XYZ.BorderGrad.Rotation = rot
local hue = (now * .18) % 1
local seq = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromHSV(hue, .85, 1)),
ColorSequenceKeypoint.new(.5, Color3.fromHSV((hue + .33) % 1, .85, 1)),
ColorSequenceKeypoint.new(1, Color3.fromHSV((hue + .66) % 1, .85, 1)),
})
XYZ.BorderGrad.Color = seq
if XYZ.MainBorderGrad then
XYZ.MainBorderGrad.Rotation = rot
XYZ.MainBorderGrad.Color = seq
end
if not S.Cfg.BoostFPS then
spaceAcc += dt
if spaceAcc >= 0.085 then
spaceAcc = 0
local ox, oy = math.sin(now * 0.25) * 0.09, math.cos(now * 0.20) * 0.09
for _, g in ipairs(XYZ.SpaceGrads) do g.Offset = Vector2.new(ox, oy) end
for _, st in ipairs(XYZ.SpaceStars) do
local x = (st.bx + now * st.speed) % 1
local y = st.by + math.sin(now * 0.6 + st.phase) * 0.008
st.obj.Position = UDim2.fromScale(x, y)
st.obj.BackgroundTransparency = 0.25 + (math.sin(now * 2.1 + st.phase) * 0.5 + 0.5) * 0.62
end
end
end
elseif XYZ.Restore and XYZ.Restore.Visible and XYZ.RestoreRGBGrad then
XYZ.RestoreRGBGrad.Rotation = (XYZ.RestoreRGBGrad.Rotation + dt * (Core.BorderSpeed or 250)) % 360
end
end)
task.spawn(function()
local mIdx = 0
while XYZ.IsAlive() do
task.wait(4.5 + (mIdx % 3) * 1.3)
mIdx += 1
if XYZ.Main.Visible and not S.Cfg.BoostFPS and XYZ.Meteor and XYZ.Meteor.Parent then
local startY = 0.06 + ((mIdx * 17) % 38) / 100
local startX = 0.05 + ((mIdx * 23) % 45) / 100
XYZ.Meteor.Position = UDim2.fromScale(startX, startY)
XYZ.Meteor.BackgroundTransparency = 0.05
XYZ.Meteor.Visible = true
local tw = TweenService:Create(XYZ.Meteor, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Position = UDim2.fromScale(startX + 0.45, startY + 0.24),
BackgroundTransparency = 1,
})
tw:Play()
tw.Completed:Wait()
if XYZ.Meteor then XYZ.Meteor.Visible = false end
end
end
end)
local function getPing()
local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
if ok and v and v > 0 then return v end
ok, v = pcall(function() return lp:GetNetworkPing() * 2000 end)
return ok and v or 0
end
local function fmtTime(sec)
sec = math.floor(sec)
return ("%02d:%02d:%02d"):format(sec // 3600, (sec % 3600) // 60, sec % 60)
end
local device = (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled) and "Mobile"
or (UserInputService.GamepadEnabled and not UserInputService.KeyboardEnabled) and "Console" or "PC"
local executor = "Unknown"
pcall(function() if identifyexecutor then executor = (identifyexecutor()) end end)
local country, gameName = "--", "Loading..."
task.spawn(function()
local ok, c = pcall(function() return LocalizationService:GetCountryRegionForPlayerAsync(lp) end)
if ok and c then country = c end
local ok2, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
gameName = (ok2 and info and info.Name) or "Unknown"
local ok3, img = pcall(function()
return Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
end)
if ok3 and XYZ.WelcomeAvatar.Parent then XYZ.WelcomeAvatar.Image = img; XYZ.ProfileAvatar.Image = img end
end)
task.spawn(function()
while XYZ.IsAlive() do
local ping = getPing(); Core.PingNow = ping
table.insert(XYZ.PingHist, ping)
if #XYZ.PingHist > XYZ.BARS then table.remove(XYZ.PingHist, 1) end
if XYZ.Main.Visible then
if XYZ.ProfileDisplayLbl and XYZ.ProfileUserLbl then
local fakeName = (S.Cfg.FakeName == true and tostring(S.Cfg.FakeNameText or "") ~= "") and tostring(S.Cfg.FakeNameText) or (S.Cfg.HideUsername and "Player" or lp.DisplayName)
XYZ.ProfileDisplayLbl.Text = fakeName
XYZ.ProfileUserLbl.Text = S.Cfg.HideUsername and "@██████" or ("@" .. lp.Name)
if XYZ.WelcomeTitleLbl then
XYZ.WelcomeTitleLbl.Text = trText("Welcome, " .. fakeName, "ยินดีต้อนรับ, " .. fakeName)
end
end
local sum = 0 for _, v in ipairs(XYZ.PingHist) do sum += v end
local avg = sum / #XYZ.PingHist
local okMem, mem = pcall(function() return Stats:GetTotalMemoryUsageMb() end)
mem = okMem and mem or 0
XYZ.MemLbl.Text = (trText("Memory: %d MB", "แรมที่ใช้: %d MB")):format(math.floor(mem))
XYZ.APingLbl.Text = (trText("Avg. Ping: %d ms", "ปิงเฉลี่ย: %d ms")):format(math.floor(avg))
XYZ.FpsLbl.Text = ("FPS: %.1f/s"):format(Core.FpsNow)
XYZ.RegLbl.Text = trText("Region: ", "โซน: ") .. country
if Core.CurrentTab == 1 then
local plrs = #Players:GetPlayers()
local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
local clock = Lighting.ClockTime
XYZ.TimeLbl.Text = os.date("%I:%M:%S %p")
XYZ.PingLbl.Text = ("%dms PING"):format(math.floor(ping))
XYZ.L.Session[1].Text = trText("Players: ", "ผู้เล่น: ") .. plrs
XYZ.L.Session[2].Text = trText("Device: ", "อุปกรณ์: ") .. device
XYZ.L.Session[3].Text = "Executor: " .. tostring(executor)
local usedBag, capBag = S.bagUsed()
XYZ.L.Location[1].Text = trText("Money: ฿", "เงิน: ฿") .. tostring(S.getMoney())
XYZ.L.Location[2].Text = trText("Bag: ", "ย่าม: ") .. string.format("%d / %d", usedBag, capBag)
XYZ.L.Location[3].Text = trText("Status: ", "สถานะ: ") .. tostring(S.status or "พร้อมใช้งาน")
XYZ.L.Weather[1].Text = trText("Condition: ", "ช่วงเวลา: ") .. ((clock >= 6 and clock < 18) and trText("Daytime", "กลางวัน") or trText("Night", "กลางคืน"))
XYZ.L.Weather[2].Text = ("Clock: %02d:%02d"):format(math.floor(clock), math.floor((clock % 1) * 60))
XYZ.L.Weather[3].Text = ("Brightness: %.1f  |  Fog: %d"):format(Lighting.Brightness, math.floor(Lighting.FogEnd))
XYZ.L.Details[1].Text = trText("Game: ", "แมพ: ") .. gameName
XYZ.L.Details[2].Text = "PlaceId: " .. game.PlaceId
XYZ.L.Details[3].Text = trText("Session: ", "เวลาเปิดสคริปต์: ") .. fmtTime(os.clock() - START)
XYZ.L.Character[1].Text = hum and (trText("Health: %d / %d", "เลือด: %d / %d")):format(hum.Health, hum.MaxHealth) or "Health: --"
XYZ.L.Character[2].Text = hum and (trText("WalkSpeed: %d", "ความเร็วเดิน: %d")):format(hum.WalkSpeed) or "WalkSpeed: --"
XYZ.L.Character[3].Text = hum and (trText("JumpPower: %d", "แรงกระโดด: %d")):format(hum.JumpPower) or "JumpPower: --"
XYZ.L.Performance[1].Text = ("FPS: %d"):format(math.floor(Core.FpsNow))
XYZ.L.Performance[2].Text = ("Memory: %d MB"):format(math.floor(mem))
local okInst, instCnt = pcall(function() return Stats.InstanceCount end)
XYZ.L.Performance[3].Text = "Instances: " .. tostring(okInst and instCnt or "--")
elseif Core.CurrentTab == 2 then
local plrs = #Players:GetPlayers()
local okS, sKbps, rKbps, pKbps = pcall(function()
return Stats.DataSendKbps, Stats.DataReceiveKbps, Stats.PhysicsReceiveKbps
end)
XYZ.NL.Connection[1].Text = ("Ping: %d ms"):format(math.floor(ping))
XYZ.NL.Connection[2].Text = (trText("Average: %d ms", "เฉลี่ย: %d ms")):format(math.floor(avg))
XYZ.NL.Connection[3].Text = trText("Quality: ", "คุณภาพ: ") .. (ping < 80 and "Excellent" or ping < 150 and "Good" or "Poor")
XYZ.NL.Traffic[1].Text = ("Send: %.1f KB/s"):format(okS and sKbps or 0)
XYZ.NL.Traffic[2].Text = ("Receive: %.1f KB/s"):format(okS and rKbps or 0)
XYZ.NL.Traffic[3].Text = ("Physics: %.1f KB/s"):format(okS and pKbps or 0)
XYZ.NL.Server[1].Text = (trText("Players: %d / %d", "ผู้เล่น: %d / %d")):format(plrs, Players.MaxPlayers)
XYZ.NL.Server[2].Text = trText("Uptime: ", "เปิดเซิร์ฟมาแล้ว: ") .. fmtTime(workspace.DistributedGameTime)
XYZ.NL.Server[3].Text = "JobId: " .. (game.JobId ~= "" and game.JobId:sub(1, 18) .. "..." or "Studio")
XYZ.NL.Client[1].Text = trText("Device: ", "อุปกรณ์: ") .. device
XYZ.NL.Client[2].Text = "Executor: " .. tostring(executor)
XYZ.NL.Client[3].Text = trText("Region: ", "โซน: ") .. country
XYZ.GraphPing.Text = ("%d ms"):format(math.floor(ping))
local offset = XYZ.BARS - #XYZ.PingHist
for i = 1, XYZ.BARS do
local v = XYZ.PingHist[i - offset]
local hgt = v and math.clamp(v / 250, .04, 1) or .04
local col = not v and T.Dark or v < 80 and T.Accent or v < 150 and T.Orange or T.Red
tween(XYZ.Bars[i], .35, { Size = UDim2.new(1 / XYZ.BARS, -4, hgt, 0), BackgroundColor3 = col })
end
elseif Core.CurrentTab >= 3 then
S.VUI.refreshAll(false)
if XYZ.SubLbl and XYZ.SubLbl.Parent and h.getSubTextForTab then
XYZ.SubLbl.Text = h.getSubTextForTab(Core.CurrentTab)
end
end
end
task.wait(1)
end
end)
do
local Splash = new("Frame", {
AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
Size = UDim2.fromOffset(386, 170), BackgroundColor3 = T.Side, BackgroundTransparency = .14,
Active = true, ClipsDescendants = true, Parent = XYZ.Gui,
}, { corner(20), h.gradient(Color3.fromRGB(14, 24, 50), Color3.fromRGB(6, 10, 22), 135) })
local SplashScale = new("UIScale", { Scale = 0, Parent = Splash })
local sStroke = new("UIStroke", { Thickness = 2.2, Color = T.White, Transparency = .08, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = Splash })
local sBorderGrad = new("UIGradient", {
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0.00, Color3.fromRGB(56, 189, 248)),
ColorSequenceKeypoint.new(0.33, Color3.fromRGB(130, 90, 255)),
ColorSequenceKeypoint.new(0.66, Color3.fromRGB(255, 80, 165)),
ColorSequenceKeypoint.new(1.00, Color3.fromRGB(56, 189, 248)),
}),
Parent = sStroke,
})
local splashDots = {}
for i = 1, 10 do
local bx = ((i * 31 + 7) % 92) / 100 + 0.04
local by = ((i * 47 + 11) % 86) / 100 + 0.07
local sz = (i % 3 == 0) and 3 or 2
local dot = new("Frame", {
AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(bx, by),
Size = UDim2.fromOffset(sz, sz), BorderSizePixel = 0, ZIndex = 1,
BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(165, 225, 255) or T.White,
BackgroundTransparency = 0.35, Parent = Splash,
}, { corner(999) })
splashDots[i] = { obj = dot, bx = bx, by = by, sp = 0.06 + (i % 4) * 0.025, ph = i * 0.9 }
end
local halo = new("Frame", {
AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(56, 58),
Size = UDim2.fromOffset(66, 66), BackgroundTransparency = 1, ZIndex = 2, Parent = Splash,
}, { corner(999) })
local haloStroke = new("UIStroke", { Thickness = 2, Color = T.White, Transparency = .25, Parent = halo })
local haloGrad = new("UIGradient", {
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, T.Accent),
ColorSequenceKeypoint.new(.5, Color3.fromRGB(160, 110, 255)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
}),
Parent = haloStroke,
})
local sIcon = renderXLogo(Splash, 50, UDim2.fromOffset(56, 58), Vector2.new(.5, .5))
sIcon.ZIndex = 3
mkLabel(Splash, "REZERO HUB", 22, T.Text, h.Bold, { Position = UDim2.fromOffset(102, 30), ZIndex = 3 })
local pill = new("Frame", {
Position = UDim2.fromOffset(204, 34), Size = UDim2.fromOffset(74, 18),
BackgroundColor3 = T.Accent, BackgroundTransparency = .82, ZIndex = 3, Parent = Splash,
}, { corner(9), stroke(T.Accent, 1, .45) })
mkLabel(pill, "SUWANA", 10, T.Accent, h.Bold, {
Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4,
})
local SplashStatus = mkLabel(Splash, trText("Initializing REZERO HUB...", "กำลังเตรียมระบบ REZERO HUB..."), 12, T.Sub, Regular, {
Position = UDim2.fromOffset(102, 58), Size = UDim2.fromOffset(214, 18), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3,
})
local SplashPct = mkLabel(Splash, "0%", 12, T.Accent, h.Bold, {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 58),
Size = UDim2.fromOffset(48, 18), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3,
})
local barBg = new("Frame", {
Position = UDim2.fromOffset(26, 120), Size = UDim2.new(1, -52, 0, 7),
BackgroundColor3 = T.Dark, BackgroundTransparency = .2, ClipsDescendants = true, ZIndex = 3, Parent = Splash,
}, { corner(99) })
local SplashBar = new("Frame", {
Size = UDim2.fromScale(0, 1), BackgroundColor3 = T.White, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 4, Parent = barBg,
}, {
corner(99),
h.gradient(Color3.fromRGB(56, 189, 248), Color3.fromRGB(130, 95, 255), 0),
})
local shimmer = new("Frame", {
AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(-0.2, .5),
Size = UDim2.fromOffset(54, 14), Rotation = 18, BorderSizePixel = 0,
BackgroundColor3 = T.White, BackgroundTransparency = .45, ZIndex = 5, Parent = SplashBar,
}, {
new("UIGradient", {
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(.5, 0.15),
NumberSequenceKeypoint.new(1, 1),
}),
}),
})
local subHint = mkLabel(Splash, trText("Clean UI · Space Edition", "โหลดเร็ว · พร้อมใช้งานทุกโหมด"), 11, T.Dim, Regular, {
Position = UDim2.fromOffset(26, 136), Size = UDim2.new(1, -52, 0, 16), ZIndex = 3,
})
subHint.TextXAlignment = Enum.TextXAlignment.Center
local splashActive = true
local splashAnimConn = XYZ.Bind(RunService.RenderStepped, function(dt)
if not splashActive or not Splash.Parent then return end
local t = os.clock()
sBorderGrad.Rotation = (sBorderGrad.Rotation + dt * (Core.BorderSpeed or 250)) % 360
haloGrad.Rotation = (haloGrad.Rotation - dt * 210) % 360
local pulse = 1 + math.sin(t * 5.2) * 0.055
halo.Size = UDim2.fromOffset(math.floor(66 * pulse), math.floor(66 * pulse))
sIcon.Rotation = math.sin(t * 3.4) * 6
shimmer.Position = UDim2.fromScale(((t * 1.45) % 1.4) - 0.2, 0.5)
for _, d in ipairs(splashDots) do
local nx = (d.bx + t * d.sp) % 1
local ny = d.by + math.sin(t * 2.2 + d.ph) * 0.025
d.obj.Position = UDim2.fromScale(nx, ny)
d.obj.BackgroundTransparency = 0.25 + (math.sin(t * 3.5 + d.ph) * 0.5 + 0.5) * 0.55
end
end)
local pagesReady = false
task.spawn(function()
for idx = 3, #XYZ.Pages do
if not XYZ.IsAlive() then return end
if not XYZ.PageBuilt[idx] then
XYZ.EnsurePageBuilt(idx)
task.wait()
end
end
pagesReady = true
end)
task.spawn(function()
local camNow = workspace.CurrentCamera
local vpNow = camNow and camNow.ViewportSize or Vector2.new(1280, 720)
if vpNow.X < 100 or vpNow.Y < 100 then vpNow = Vector2.new(1280, 720) end
local spTarget = (vpNow.X < 440 or vpNow.Y < 260) and math.max(0.55, math.min(1, vpNow.X * 0.9 / 386, vpNow.Y * 0.85 / 170)) or 1
tween(SplashScale, .32, { Scale = spTarget }, Enum.EasingStyle.Back)
local steps = {
{ 0.28, "Loading REZERO HUB UI...", "กำลังสร้างหน้าต่าง REZERO HUB..." },
{ 0.62, "Preparing Suwana modules...", "กำลังเตรียมระบบฟาร์ม & ล่าสัตว์..." },
{ 0.88, "Applying defaults...", "กำลังตั้งค่าเริ่มต้นให้พร้อมใช้..." },
{ 1.00, "Ready!", "พร้อมใช้งานแล้ว!" },
}
for _, st in ipairs(steps) do
if not XYZ.IsAlive() then splashActive = false; if splashAnimConn.Connected then splashAnimConn:Disconnect() end; return end
SplashStatus.Text = trText(st[2], st[3])
SplashPct.Text = string.format("%d%%", math.floor(st[1] * 100))
tween(SplashBar, .20, { Size = UDim2.fromScale(st[1], 1) })
task.wait(.19)
end
local w0 = os.clock()
while not pagesReady and XYZ.IsAlive() and os.clock() - w0 < 1.2 do
task.wait()
end
splashActive = false
if splashAnimConn.Connected then splashAnimConn:Disconnect() end
if not XYZ.IsAlive() then return end
local hideTw = tween(SplashScale, .22, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
if hideTw and hideTw.Completed then
local twDone = false
pcall(function() hideTw.Completed:Connect(function() twDone = true end) end)
local tw0 = os.clock()
while not twDone and os.clock() - tw0 < 0.35 do task.wait(0.03) end
end
if Splash.Parent then Splash:Destroy() end
Core.SplashDone = true
Core.Visible = true
XYZ.TitleLbl.Text = "REZERO HUB • SUWANA (Keyless)"
local targetScale = fitScale()
XYZ.MainScale.Scale = targetScale * 0.85
XYZ.Main.Visible = true
XYZ.SetNav(XYZ.DefaultNav[1])
tween(XYZ.MainScale, .28, { Scale = targetScale }, Enum.EasingStyle.Back)
if S.VUI and S.VUI.refreshAll then pcall(S.VUI.refreshAll, true) end
local readyEn = (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled)
and "Suwana Ready! Tap the floating REZERO icon to toggle UI"
or ("Suwana Ready! Press " .. tostring(S.Cfg.MenuToggleKeyName or "RightShift") .. " to toggle")
local readyTh = (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled)
and "REZERO HUB • SUWANA พร้อมใช้งาน! แตะไอคอนด้านซ้ายเพื่อพับ/เปิด UI"
or ("REZERO HUB • SUWANA พร้อมใช้งาน! กด " .. tostring(S.Cfg.MenuToggleKeyName or "RightShift") .. " เพื่อพับ/เปิด UI")
XYZ.Notify("REZERO HUB", trText(readyEn, readyTh), T.Accent)
end)
end
end)()
do
local function shutdown()
if not S.alive then return end
S.alive = false
if XYZ and XYZ.Core then XYZ.Core.Running = false end
S.State.travelCancel = true
if S.Fish and S.Fish.auto and S.Fish.auto.release then pcall(S.Fish.auto.release) end
if S.Fish and S.Fish.boat and S.Fish.boat.keys then pcall(S.Fish.boat.keys) end
pcall(function() Exec.mouse1(false) end)
for _, c in ipairs(S.conns) do pcall(function() c:Disconnect() end) end
table.clear(S.conns)
for _, fn in ipairs(S.cleanup) do pcall(fn) end
local ma = workspace:FindFirstChild("__XYZ_MONK_ESP_ANCHOR")
if ma then pcall(function() ma:Destroy() end) end
if S.espFolder then pcall(function() S.espFolder:Destroy() end) end
if S.guiRefs.mainGui then pcall(function() S.guiRefs.mainGui:Destroy() end) end
if S.guiRefs.notifyGui then pcall(function() S.guiRefs.notifyGui:Destroy() end) end
S.save()
end
S.shutdown = shutdown
_G.__XYZ_SUWANA_STOP = shutdown
_G.__XYZHUB_SUWANA_SHUTDOWN = shutdown
local ge = Exec.getgenv()
if type(ge) == "table" then
ge.__XYZ_SUWANA_STOP = shutdown
ge.__XYZHUB_SUWANA_SHUTDOWN = shutdown
ge.XYZS = S
end
end