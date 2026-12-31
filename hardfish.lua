-- REZREOHUB : Auto Fish & Auto Sell v5 (Gold Rod Priority + Maru Thai UI)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Stats = game:GetService("Stats")

local LP = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")

local Shared = ReplicatedStorage:WaitForChild("_Shared")
local ClientServices = LP:WaitForChild("PlayerScripts"):WaitForChild("_CoreClient"):WaitForChild("ClientServices")
local FishingController = require(ClientServices:WaitForChild("FishingController"))
local FishShop = require(ClientServices:WaitForChild("UIController"):WaitForChild("FishShop"))
local RodsRegistry = require(Shared:WaitForChild("_Registry"):WaitForChild("Fishing"):WaitForChild("Rods"))
local Networks = require(Shared:WaitForChild("_Network"):WaitForChild("Networks"))
local Remotes = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Remotes"))

-- ตั้งค่าชื่อเบ็ด (รองรับทั้งชื่อตรงและ auto-detect คำว่า gold/ทอง)
local ROD_CONFIG = {
	NORMAL_NAME = "FishingRod",
	GOLD_NAMES = { "GoldenFishingRod", "GoldFishingRod", "GoldRod", "GoldenRod" },
	PREFER_GOLD = true,
}

local AUTO_FISH = false
local AUTO_SELL = false
local AUTO_ROD = true
local caughtCount = 0
local activeRodName = "-"
local lastCastTry = 0
local lastReelFire = 0
local lastReelState = nil
local lastSessionId = nil

local function getPing()
	local ok, val = pcall(function()
		return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() / 1000
	end)
	return (ok and type(val) == "number") and math.clamp(val, 0.02, 0.35) or 0.08
end

local function isGoldRodName(name)
	if type(name) ~= "string" then return false end
	local low = name:lower()
	for _, g in ipairs(ROD_CONFIG.GOLD_NAMES) do
		if name == g or low == g:lower() then
			return true
		end
	end
	if low:find("gold", 1, true) or name:find("ทอง", 1, true) then
		local ok, isRod = pcall(function()
			return RodsRegistry:IsRod(name)
		end)
		if ok and isRod then
			return true
		end
	end
	return false
end

local function findRodInContainers(wantGold)
	local char = LP.Character
	local bp = LP:FindFirstChildOfClass("Backpack")

	local function scan(container)
		if not container then return nil end
		for _, item in ipairs(container:GetChildren()) do
			if item:IsA("Tool") then
				local isGold = isGoldRodName(item.Name)
				if wantGold and isGold then
					return item
				end
				if not wantGold and (item.Name == ROD_CONFIG.NORMAL_NAME or (not isGold and (pcall(function() return RodsRegistry:IsRod(item.Name) end) and RodsRegistry:IsRod(item.Name)))) then
					return item
				end
			end
		end
		return nil
	end

	return scan(char) or scan(bp)
end

local function unequipOtherRods(keepTool)
	local char = LP.Character
	local bp = LP:FindFirstChildOfClass("Backpack")
	if not (char and bp) then return end

	for _, item in ipairs(char:GetChildren()) do
		if item:IsA("Tool") and item ~= keepTool then
			local isRod = item.Name == ROD_CONFIG.NORMAL_NAME or isGoldRodName(item.Name) or (pcall(function() return RodsRegistry:IsRod(item.Name) end) and RodsRegistry:IsRod(item.Name))
			if isRod then
				item.Parent = bp
			end
		end
	end
end

local function ensureRod()
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local bp = LP:FindFirstChildOfClass("Backpack")
	if not (char and hum and bp) then return false end

	local chosenRod = nil
	if ROD_CONFIG.PREFER_GOLD then
		chosenRod = findRodInContainers(true)
	end
	if not chosenRod then
		chosenRod = findRodInContainers(false)
	end

	-- ถ้าไม่มีเบ็ดธรรมดาในตัว และเปิดออโต้รับเบ็ดฟรี ให้กดรับเบ็ดธรรมดา
	if not chosenRod and AUTO_ROD then
		pcall(function()
			Remotes:getRemoteEvent("GearRemote"):FireServer("Fishing", ROD_CONFIG.NORMAL_NAME)
		end)
		activeRodName = "กำลังรับเบ็ด..."
		return false
	end

	if not chosenRod then
		activeRodName = "ไม่พบเบ็ด"
		return false
	end

	-- เก็บเบ็ดอีกชนิดออกจากมือ ก่อนหยิบเบ็ดที่ต้องการ
	unequipOtherRods(chosenRod)

	if chosenRod.Parent ~= char then
		activeRodName = (isGoldRodName(chosenRod.Name) and "ทอง: " or "ธรรมดา: ") .. chosenRod.Name
		hum:EquipTool(chosenRod)
		return false
	end

	activeRodName = (isGoldRodName(chosenRod.Name) and "ทอง: " or "ธรรมดา: ") .. chosenRod.Name
	return true
end

local function sellAllFish()
	local sold = 0
	pcall(function()
		local inv = FishShop.network:FetchInventory()
		for _, item in ipairs(inv) do
			if item.count and item.count > 0 then
				Networks.FishShop.Sell:Fire(item.name, item.count)
				sold = sold + item.count
				task.wait(0.12)
			end
		end
	end)
	return sold
end

local function resetReelInput()
	local st = FishingController.state
	st.buttonHeld = false
	st.holding = false
	st.sentHolding = nil
	lastReelState = nil
	lastSessionId = nil
	pcall(function()
		FishingController:_refreshHolding()
	end)
end

FishingController.signals.OnCatch:Connect(function()
	caughtCount = caughtCount + 1
	resetReelInput()
	if AUTO_SELL then
		task.delay(0.5, sellAllFish)
	end
end)

FishingController.signals.OnMiss:Connect(function()
	resetReelInput()
end)

RunService.RenderStepped:Connect(function()
	if not AUTO_FISH then return end

	local st = FishingController.state
	local phase = st.phase

	-- 1. ช่วงดึงปลา
	if phase == "Reeling" and st.reel and st.sessionId then
		local reel = st.reel
		local buf = reel.buffer
		local halfGate = math.clamp((reel.gateWidth or 0.2) * 0.5, 0.05, 0.45)

		local fishPos = reel.fishPos or 0.5
		local barPos = reel.barPos or 0.5
		if buf and #buf > 0 then
			local latest = buf[#buf]
			if type(latest.fish) == "number" then
				fishPos = latest.fish
			end
			if type(latest.bar) == "number" then
				barPos = (barPos * 0.65) + (latest.bar * 0.35)
			end
		end

		fishPos = math.clamp(fishPos, halfGate, 1 - halfGate)
		barPos = math.clamp(barPos, halfGate, 1 - halfGate)

		local diff = fishPos - barPos
		local deadzone = math.min(0.025, halfGate * 0.2)
		local shouldHold
		if diff > deadzone then
			shouldHold = true
		elseif diff < -deadzone then
			shouldHold = false
		else
			shouldHold = (lastReelState == true)
		end

		if st.sessionId ~= lastSessionId then
			lastSessionId = st.sessionId
			lastReelState = nil
			lastReelFire = 0
		end

		st.buttonHeld = shouldHold
		st.holding = shouldHold

		local now = os.clock()
		if shouldHold ~= lastReelState or (now - lastReelFire) >= 0.09 then
			lastReelState = shouldHold
			lastReelFire = now
			st.sentHolding = shouldHold
			st.inputAccum = 0
			pcall(function()
				Networks.Fishing.ReelInput:Fire(st.sessionId, shouldHold)
			end)
		end
		return
	else
		if lastSessionId ~= nil then
			resetReelInput()
		end
	end

	-- 2. ช่วงว่าง: เช็กเบ็ดทองก่อน -> ไม่มีค่อยสลับเบ็ดธรรมดา -> เหวี่ยง 100%
	if phase == "Idle" and os.clock() - lastCastTry >= 0.65 then
		lastCastTry = os.clock()
		if ensureRod() and st.tool and FishingController:_castReady() then
			st.meter = {
				GetPower = function() return 1 end,
				Finish = function() end
			}
			pcall(function()
				FishingController:_releaseCast()
			end)
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(15)
		if AUTO_SELL then
			sellAllFish()
		end
	end
end)

-- ================= UI : MARU STYLE THAI + FLOATING =================
local old = PlayerGui:FindFirstChild("RZ_MaruAutoFish")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "RZ_MaruAutoFish"
gui.ResetOnSpawn = false
gui.DisplayOrder = 200
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = PlayerGui

local function makeDraggable(target, handle)
	handle = handle or target
	local dragging = false
	local dragInput, dragStart, startPos

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			target.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

local floatBtn = Instance.new("TextButton")
floatBtn.Name = "FloatingToggle"
floatBtn.Size = UDim2.fromOffset(52, 52)
floatBtn.Position = UDim2.new(0, 18, 0.25, 0)
floatBtn.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
floatBtn.Text = "RZ"
floatBtn.TextColor3 = Color3.fromRGB(110, 195, 255)
floatBtn.Font = Enum.Font.GothamBlack
floatBtn.TextSize = 18
floatBtn.AutoButtonColor = false
floatBtn.Parent = gui
Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(0, 14)

local floatStroke = Instance.new("UIStroke", floatBtn)
floatStroke.Color = Color3.fromRGB(65, 130, 220)
floatStroke.Thickness = 1.5
makeDraggable(floatBtn, floatBtn)

local main = Instance.new("Frame")
main.Name = "MainWindow"
main.Size = UDim2.fromOffset(540, 326)
main.Position = UDim2.new(0.5, -270, 0.5, -163)
main.BackgroundColor3 = Color3.fromRGB(16, 19, 27)
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = Color3.fromRGB(38, 46, 64)
mainStroke.Thickness = 1

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 42)
topBar.BackgroundColor3 = Color3.fromRGB(21, 25, 36)
topBar.BorderSizePixel = 0
topBar.Parent = main
makeDraggable(main, topBar)

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(0.65, -14, 1, 0)
titleLbl.Position = UDim2.fromOffset(14, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "REZREOHUB · ตกปลาอัตโนมัติ v5"
titleLbl.TextColor3 = Color3.fromRGB(238, 242, 252)
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 14
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = topBar

local badge = Instance.new("TextLabel")
badge.Size = UDim2.fromOffset(82, 22)
badge.Position = UDim2.new(0, 236, 0.5, -11)
badge.BackgroundColor3 = Color3.fromRGB(34, 62, 110)
badge.Text = "ไทย · v5"
badge.TextColor3 = Color3.fromRGB(150, 210, 255)
badge.Font = Enum.Font.GothamBold
badge.TextSize = 11
badge.Parent = topBar
Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 6)

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(30, 26)
minBtn.Position = UDim2.new(1, -72, 0.5, -13)
minBtn.BackgroundColor3 = Color3.fromRGB(34, 40, 56)
minBtn.Text = "—"
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 13
minBtn.Parent = topBar
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(30, 26)
closeBtn.Position = UDim2.new(1, -38, 0.5, -13)
closeBtn.BackgroundColor3 = Color3.fromRGB(130, 42, 52)
closeBtn.Text = "×"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 16
closeBtn.Parent = topBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

local sideBar = Instance.new("Frame")
sideBar.Size = UDim2.fromOffset(148, 326 - 42)
sideBar.Position = UDim2.fromOffset(0, 42)
sideBar.BackgroundColor3 = Color3.fromRGB(19, 23, 33)
sideBar.BorderSizePixel = 0
sideBar.Parent = main

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -16, 0, 30)
searchBox.Position = UDim2.fromOffset(8, 10)
searchBox.BackgroundColor3 = Color3.fromRGB(28, 33, 47)
searchBox.PlaceholderText = "ค้นหา..."
searchBox.PlaceholderColor3 = Color3.fromRGB(125, 136, 160)
searchBox.Text = ""
searchBox.TextColor3 = Color3.new(1, 1, 1)
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.ClearTextOnFocus = false
searchBox.Parent = sideBar
Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 7)

local function makeTab(text, y, active)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -16, 0, 34)
	b.Position = UDim2.fromOffset(8, y)
	b.BackgroundColor3 = active and Color3.fromRGB(36, 68, 122) or Color3.fromRGB(24, 29, 41)
	b.Text = "  " .. text
	b.TextColor3 = active and Color3.new(1, 1, 1) or Color3.fromRGB(165, 176, 198)
	b.Font = Enum.Font.GothamSemibold
	b.TextSize = 12
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.Parent = sideBar
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	return b
end

local tabFarm = makeTab("ตั้งค่าตกปลา", 50, true)
local tabStatus = makeTab("สถานะ & ร้าน", 90, false)

local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -148, 1, -42)
contentArea.Position = UDim2.fromOffset(148, 42)
contentArea.BackgroundTransparency = 1
contentArea.Parent = main

local sectionTitle = Instance.new("TextLabel")
sectionTitle.Size = UDim2.new(1, -24, 0, 28)
sectionTitle.Position = UDim2.fromOffset(14, 8)
sectionTitle.BackgroundTransparency = 1
sectionTitle.Text = "ตั้งค่าตกปลาอัตโนมัติ"
sectionTitle.TextColor3 = Color3.fromRGB(235, 240, 250)
sectionTitle.Font = Enum.Font.GothamBold
sectionTitle.TextSize = 15
sectionTitle.TextXAlignment = Enum.TextXAlignment.Left
sectionTitle.Parent = contentArea

local farmPage = Instance.new("ScrollingFrame")
farmPage.Size = UDim2.new(1, -20, 1, -44)
farmPage.Position = UDim2.fromOffset(12, 40)
farmPage.BackgroundTransparency = 1
farmPage.BorderSizePixel = 0
farmPage.ScrollBarThickness = 3
farmPage.CanvasSize = UDim2.fromOffset(0, 0)
farmPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
farmPage.Parent = contentArea

local farmLayout = Instance.new("UIListLayout", farmPage)
farmLayout.Padding = UDim.new(0, 7)

local cards = {}
local function createSwitchCard(key, titleText, descText, initialState, onToggle)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -6, 0, 56)
	card.BackgroundColor3 = Color3.fromRGB(24, 29, 41)
	card.BorderSizePixel = 0
	card.Parent = farmPage
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)

	local stroke = Instance.new("UIStroke", card)
	stroke.Color = Color3.fromRGB(40, 48, 66)
	stroke.Thickness = 1

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -86, 0, 22)
	t.Position = UDim2.fromOffset(12, 7)
	t.BackgroundTransparency = 1
	t.Text = titleText
	t.TextColor3 = Color3.fromRGB(235, 240, 250)
	t.Font = Enum.Font.GothamSemibold
	t.TextSize = 13
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Parent = card

	local d = Instance.new("TextLabel")
	d.Size = UDim2.new(1, -86, 0, 18)
	d.Position = UDim2.fromOffset(12, 29)
	d.BackgroundTransparency = 1
	d.Text = descText
	d.TextColor3 = Color3.fromRGB(130, 142, 166)
	d.Font = Enum.Font.Gotham
	d.TextSize = 11
	d.TextXAlignment = Enum.TextXAlignment.Left
	d.TextTruncate = Enum.TextTruncate.AtEnd
	d.Parent = card

	local pill = Instance.new("TextButton")
	pill.Size = UDim2.fromOffset(52, 28)
	pill.Position = UDim2.new(1, -66, 0.5, -14)
	pill.BackgroundColor3 = initialState and Color3.fromRGB(58, 130, 246) or Color3.fromRGB(55, 62, 78)
	pill.Text = ""
	pill.AutoButtonColor = false
	pill.Parent = card
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(22, 22)
	knob.Position = initialState and UDim2.fromOffset(27, 3) or UDim2.fromOffset(3, 3)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.Parent = pill
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local state = initialState
	local function applyState(v)
		state = v
		TweenService:Create(pill, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = state and Color3.fromRGB(58, 130, 246) or Color3.fromRGB(55, 62, 78)
		}):Play()
		TweenService:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = state and UDim2.fromOffset(27, 3) or UDim2.fromOffset(3, 3)
		}):Play()
		onToggle(state)
	end

	pill.Activated:Connect(function()
		applyState(not state)
	end)

	cards[key] = { frame = card, search = (titleText .. " " .. descText):lower() }
end

createSwitchCard(
	"fish",
	"ออโต้ตกปลา (v5)",
	"เหวี่ยงเบ็ด 100% และล็อกตัวปลาอัตโนมัติ",
	false,
	function(on)
		AUTO_FISH = on
		if not AUTO_FISH then
			resetReelInput()
		end
	end
)

createSwitchCard(
	"gold",
	"ใช้เบ็ดทองก่อน (Auto Gold)",
	"มีเบ็ดทองให้เก็บเบ็ดธรรมดาแล้วใช้ทอง หมดค่อยสลับกลับ",
	true,
	function(on)
		ROD_CONFIG.PREFER_GOLD = on
	end
)

createSwitchCard(
	"sell",
	"ออโต้ขายปลา",
	"ขายปลาในกระเป๋าอัตโนมัติหลังจับได้และทุก 15 วิ",
	false,
	function(on)
		AUTO_SELL = on
	end
)

createSwitchCard(
	"rod",
	"ออโต้รับเบ็ดฟรี",
	"ไม่มีเบ็ดธรรมดาในตัวให้กดรับฟรีและหยิบถืออัตโนมัติ",
	true,
	function(on)
		AUTO_ROD = on
	end
)

local statusPage = Instance.new("Frame")
statusPage.Size = UDim2.new(1, -24, 1, -44)
statusPage.Position = UDim2.fromOffset(12, 40)
statusPage.BackgroundTransparency = 1
statusPage.Visible = false
statusPage.Parent = contentArea

local infoBox = Instance.new("Frame")
infoBox.Size = UDim2.new(1, 0, 0, 134)
infoBox.BackgroundColor3 = Color3.fromRGB(24, 29, 41)
infoBox.Parent = statusPage
Instance.new("UICorner", infoBox).CornerRadius = UDim.new(0, 9)

local infoLbl = Instance.new("TextLabel")
infoLbl.Size = UDim2.new(1, -24, 1, -16)
infoLbl.Position = UDim2.fromOffset(12, 8)
infoLbl.BackgroundTransparency = 1
infoLbl.Text = "สถานะ: Idle\nเบ็ดที่ใช้อยู่: -\nจับได้ทั้งหมด: 0 ตัว\nปิง: -- ms\nอินพุตดึงปลา: -"
infoLbl.TextColor3 = Color3.fromRGB(220, 228, 245)
infoLbl.Font = Enum.Font.GothamMedium
infoLbl.TextSize = 13
infoLbl.TextXAlignment = Enum.TextXAlignment.Left
infoLbl.TextYAlignment = Enum.TextYAlignment.Top
infoLbl.Parent = infoBox

local sellNowBtn = Instance.new("TextButton")
sellNowBtn.Size = UDim2.new(1, 0, 0, 42)
sellNowBtn.Position = UDim2.fromOffset(0, 146)
sellNowBtn.BackgroundColor3 = Color3.fromRGB(45, 115, 215)
sellNowBtn.Text = "ขายปลาทั้งหมดตอนนี้"
sellNowBtn.TextColor3 = Color3.new(1, 1, 1)
sellNowBtn.Font = Enum.Font.GothamBold
sellNowBtn.TextSize = 14
sellNowBtn.Parent = statusPage
Instance.new("UICorner", sellNowBtn).CornerRadius = UDim.new(0, 9)

sellNowBtn.Activated:Connect(function()
	sellNowBtn.Text = "กำลังขาย..."
	task.spawn(function()
		local n = sellAllFish()
		sellNowBtn.Text = "ขายแล้ว " .. n .. " ตัว!"
		task.wait(1.2)
		sellNowBtn.Text = "ขายปลาทั้งหมดตอนนี้"
	end)
end)

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local q = searchBox.Text:lower()
	for _, item in pairs(cards) do
		item.frame.Visible = (q == "" or item.search:find(q, 1, true) ~= nil)
	end
end)

local function setTab(isFarm)
	farmPage.Visible = isFarm
	statusPage.Visible = not isFarm
	sectionTitle.Text = isFarm and "ตั้งค่าตกปลาอัตโนมัติ" or "สถานะและร้านขายปลา"
	tabFarm.BackgroundColor3 = isFarm and Color3.fromRGB(36, 68, 122) or Color3.fromRGB(24, 29, 41)
	tabFarm.TextColor3 = isFarm and Color3.new(1, 1, 1) or Color3.fromRGB(165, 176, 198)
	tabStatus.BackgroundColor3 = (not isFarm) and Color3.fromRGB(36, 68, 122) or Color3.fromRGB(24, 29, 41)
	tabStatus.TextColor3 = (not isFarm) and Color3.new(1, 1, 1) or Color3.fromRGB(165, 176, 198)
end

tabFarm.Activated:Connect(function() setTab(true) end)
tabStatus.Activated:Connect(function() setTab(false) end)

local isOpen = true
local function toggleWindow()
	isOpen = not isOpen
	main.Visible = true
	local goalSize = isOpen and UDim2.fromOffset(540, 326) or UDim2.fromOffset(540, 0)
	local tw = TweenService:Create(main, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = goalSize
	})
	tw:Play()
	if not isOpen then
		tw.Completed:Once(function()
			if not isOpen then main.Visible = false end
		end)
	end
end

minBtn.Activated:Connect(toggleWindow)
floatBtn.Activated:Connect(toggleWindow)
closeBtn.Activated:Connect(function()
	AUTO_FISH = false
	AUTO_SELL = false
	resetReelInput()
	gui:Destroy()
end)

task.spawn(function()
	while gui.Parent do
		local pingMs = math.round(getPing() * 1000)
		local holdTxt = (lastReelState == nil) and "-" or (lastReelState and "กดค้าง (True)" or "ปล่อย (False)")
		infoLbl.Text = ("สถานะ: %s\nเบ็ดที่ใช้อยู่: %s\nจับได้ทั้งหมด: %d ตัว\nปิง: %d ms\nอินพุตดึงปลา: %s"):format(
			tostring(FishingController.state.phase),
			activeRodName,
			caughtCount,
			pingMs,
			holdTxt
		)
		task.wait(0.25)
	end
end)


