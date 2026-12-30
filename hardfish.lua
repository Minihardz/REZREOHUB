-- REZREOHUB : Auto Fish & Auto Sell v3 (Maru-Style Thai UI + Floating Toggle)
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
local FishingConfig = require(Shared:WaitForChild("_Registry"):WaitForChild("Fishing"):WaitForChild("FishingConfig"))
local Networks = require(Shared:WaitForChild("_Network"):WaitForChild("Networks"))
local Remotes = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Remotes"))

local ReelCfg = FishingConfig.Reel
local PUSH_A = ReelCfg.PUSH_ACCEL or 1.5
local PULL_A = ReelCfg.PULL_ACCEL or 1.5
local DRAG = ReelCfg.DRAG or 0

local AUTO_FISH = false
local AUTO_SELL = false
local AUTO_ROD = true
local caughtCount = 0
local lastCastTry = 0

local function getPing()
	local ok, val = pcall(function()
		return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() / 1000
	end)
	return (ok and type(val) == "number") and math.clamp(val, 0.02, 0.35) or 0.08
end

local function ensureRod()
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local bp = LP:FindFirstChildOfClass("Backpack")
	if not (char and hum and bp) then return false end

	local rod = char:FindFirstChild("FishingRod")
	if rod then return true end

	rod = bp:FindFirstChild("FishingRod")
	if not rod then
		if AUTO_ROD then
			pcall(function()
				Remotes:getRemoteEvent("GearRemote"):FireServer("Fishing", "FishingRod")
			end)
		end
		return false
	end

	hum:EquipTool(rod)
	return false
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

FishingController.signals.OnCatch:Connect(function()
	caughtCount = caughtCount + 1
	if AUTO_SELL then
		task.delay(0.5, sellAllFish)
	end
end)

RunService.RenderStepped:Connect(function()
	if not AUTO_FISH then return end

	local st = FishingController.state
	local phase = st.phase

	-- 1. ช่วงดึงปลา (v3: ใช้ตำแหน่งหลอดเรียลไทม์ + คิดค่า DRAG + พุ่งตามทันทีเมื่อปลากระชาก)
	if phase == "Reeling" and st.reel then
		local reel = st.reel
		local buf = reel.buffer
		local n = buf and #buf or 0

		local barPos = reel.barPos
		local barVel = reel.barVel
		local halfGate = (reel.gateWidth or 0.2) * 0.5

		local fishPos = reel.fishPos
		local fishVel = 0
		if n >= 1 then
			local last = buf[n]
			fishPos = last.fish
			if n >= 2 then
				local prev = buf[n - 1]
				local dt = last.t - prev.t
				if dt > 0.01 then
					fishVel = math.clamp((last.fish - prev.fish) / dt, -1.2, 1.2)
				end
			end
		end

		local lead = math.clamp(getPing() * 0.45, 0.02, 0.12)
		local targetFish = math.clamp(fishPos + fishVel * lead, halfGate, 1 - halfGate)

		local dist = targetFish - barPos
		local shouldHold

		if math.abs(dist) > halfGate * 0.45 then
			shouldHold = dist > 0
		else
			local stopPos
			if barVel > 0 then
				local effPull = PULL_A + DRAG * barVel * 0.65
				stopPos = barPos + (barVel * barVel) / (2 * math.max(effPull, 0.1))
			else
				local effPush = PUSH_A + DRAG * (-barVel) * 0.65
				stopPos = barPos - (barVel * barVel) / (2 * math.max(effPush, 0.1))
			end
			shouldHold = stopPos < targetFish
		end

		if st.buttonHeld ~= shouldHold then
			st.buttonHeld = shouldHold
			FishingController:_refreshHolding()
			if st.sessionId then
				st.sentHolding = shouldHold
				st.inputAccum = 0
				Networks.Fishing.ReelInput:Fire(st.sessionId, shouldHold)
			end
		end
		return
	end

	-- 2. ช่วงว่าง (รับเบ็ด -> หยิบเบ็ด -> เหวี่ยงเบ็ด 100%)
	if phase == "Idle" and os.clock() - lastCastTry >= 0.6 then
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

-- ฟังก์ชันลากย้ายลื่นๆ (รองรับทั้งทัชมือถือและเมาส์)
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

-- ปุ่มลอยย่อ/ขยาย (เคลื่อนไหวได้ + ลากได้)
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

-- หน้าต่างหลัก (ธีมเข้มขอบมนแบบ Maru Hub)
local main = Instance.new("Frame")
main.Name = "MainWindow"
main.Size = UDim2.fromOffset(540, 310)
main.Position = UDim2.new(0.5, -270, 0.5, -155)
main.BackgroundColor3 = Color3.fromRGB(16, 19, 27)
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = Color3.fromRGB(38, 46, 64)
mainStroke.Thickness = 1

-- แถบหัวด้านบน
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
titleLbl.Text = "REZREOHUB · ตกปลาอัตโนมัติ v3"
titleLbl.TextColor3 = Color3.fromRGB(238, 242, 252)
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 14
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = topBar

local badge = Instance.new("TextLabel")
badge.Size = UDim2.fromOffset(82, 22)
badge.Position = UDim2.new(0, 232, 0.5, -11)
badge.BackgroundColor3 = Color3.fromRGB(34, 62, 110)
badge.Text = "ไทย · v3"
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

-- แถบเมนูด้านซ้าย (มีช่องค้นหา + แท็บ)
local sideBar = Instance.new("Frame")
sideBar.Size = UDim2.fromOffset(148, 310 - 42)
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

-- พื้นที่เนื้อหาด้านขวา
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

-- หน้าแท็บ 1: สวิตช์เปิด-ปิด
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
farmLayout.Padding = UDim.new(0, 8)

local cards = {}
local function createSwitchCard(key, titleText, descText, initialState, onToggle)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -6, 0, 58)
	card.BackgroundColor3 = Color3.fromRGB(24, 29, 41)
	card.BorderSizePixel = 0
	card.Parent = farmPage
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)

	local stroke = Instance.new("UIStroke", card)
	stroke.Color = Color3.fromRGB(40, 48, 66)
	stroke.Thickness = 1

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -86, 0, 22)
	t.Position = UDim2.fromOffset(12, 8)
	t.BackgroundTransparency = 1
	t.Text = titleText
	t.TextColor3 = Color3.fromRGB(235, 240, 250)
	t.Font = Enum.Font.GothamSemibold
	t.TextSize = 13
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Parent = card

	local d = Instance.new("TextLabel")
	d.Size = UDim2.new(1, -86, 0, 18)
	d.Position = UDim2.fromOffset(12, 30)
	d.BackgroundTransparency = 1
	d.Text = descText
	d.TextColor3 = Color3.fromRGB(130, 142, 166)
	d.Font = Enum.Font.Gotham
	d.TextSize = 11
	d.TextXAlignment = Enum.TextXAlignment.Left
	d.TextTruncate = Enum.TextTruncate.AtEnd
	d.Parent = card

	-- สวิตช์เลื่อนแบบในรูป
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
	"ออโต้ตกปลา (v3)",
	"เหวี่ยงเบ็ด 100% และดึงปลาตามความเร็วอัตโนมัติ",
	false,
	function(on)
		AUTO_FISH = on
		if not AUTO_FISH then
			FishingController.state.buttonHeld = false
			FishingController:_refreshHolding()
		end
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
	"กดรับเบ็ด FishingRod และหยิบถือให้อัตโนมัติ",
	true,
	function(on)
		AUTO_ROD = on
	end
)

-- หน้าแท็บ 2: สถานะ & ปุ่มขายทันที
local statusPage = Instance.new("Frame")
statusPage.Size = UDim2.new(1, -24, 1, -44)
statusPage.Position = UDim2.fromOffset(12, 40)
statusPage.BackgroundTransparency = 1
statusPage.Visible = false
statusPage.Parent = contentArea

local infoBox = Instance.new("Frame")
infoBox.Size = UDim2.new(1, 0, 0, 96)
infoBox.BackgroundColor3 = Color3.fromRGB(24, 29, 41)
infoBox.Parent = statusPage
Instance.new("UICorner", infoBox).CornerRadius = UDim.new(0, 9)

local infoLbl = Instance.new("TextLabel")
infoLbl.Size = UDim2.new(1, -24, 1, -16)
infoLbl.Position = UDim2.fromOffset(12, 8)
infoLbl.BackgroundTransparency = 1
infoLbl.Text = "สถานะ: Idle\nจับได้ทั้งหมด: 0 ตัว\nปิง: -- ms"
infoLbl.TextColor3 = Color3.fromRGB(220, 228, 245)
infoLbl.Font = Enum.Font.GothamMedium
infoLbl.TextSize = 13
infoLbl.TextXAlignment = Enum.TextXAlignment.Left
infoLbl.TextYAlignment = Enum.TextYAlignment.Top
infoLbl.Parent = infoBox

local sellNowBtn = Instance.new("TextButton")
sellNowBtn.Size = UDim2.new(1, 0, 0, 42)
sellNowBtn.Position = UDim2.fromOffset(0, 110)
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

-- ค้นหาการ์ดในหน้าตั้งค่า
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local q = searchBox.Text:lower()
	for _, item in pairs(cards) do
		item.frame.Visible = (q == "" or item.search:find(q, 1, true) ~= nil)
	end
end)

-- สลับแท็บ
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

-- ย่อ/ขยายแบบมีแอนิเมชัน (เชื่อมกับปุ่ม — และปุ่มลอย RZ)
local isOpen = true
local function toggleWindow()
	isOpen = not isOpen
	main.Visible = true
	local goalSize = isOpen and UDim2.fromOffset(540, 310) or UDim2.fromOffset(540, 0)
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
	FishingController.state.buttonHeld = false
	FishingController:_refreshHolding()
	gui:Destroy()
end)

-- อัปเดตสถานะเรียลไทม์
task.spawn(function()
	while gui.Parent do
		local pingMs = math.round(getPing() * 1000)
		infoLbl.Text = ("สถานะ: %s\nจับได้ทั้งหมด: %d ตัว\nปิง: %d ms"):format(
			tostring(FishingController.state.phase),
			caughtCount,
			pingMs
		)
		task.wait(0.25)
	end
end)
