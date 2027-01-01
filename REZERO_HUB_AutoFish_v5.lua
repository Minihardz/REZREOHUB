--[[
    REZERØ HUB | Auto Fish & Auto Sell v5
    UI Template: REZERØ HUB Standard (Keyless)
    Ready for GitHub Raw / loadstring
]]--

local REZERO_CONFIG = {
	HubName = "REZERØ HUB | Auto Fish v5",
	SubTitle = "REZERØ HUB · ตกปลาอัตโนมัติ v5",
	CreditTitle = "ผู้พัฒนา: REZERØ HUB",
	CreditBadge = "REZERØ HUB",
	Discord = "https://discord.gg/rezerohub", -- ใส่ลิงก์ดิสคอร์ดของคุณตรงนี้
	LogoAsset = "rbxassetid://10723414902",
	LogoUrl = "", -- ใส่ลิงก์รูปโลโก้ (.png) ตรงนี้ถ้าต้องการเปลี่ยนโลโก้
}

if not game:IsLoaded() then
	pcall(function() game.Loaded:Wait() end)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")
local Stats = game:GetService("Stats")

local LP = Players.LocalPlayer or Players.PlayerAdded:Wait()
local PlayerGui = LP:WaitForChild("PlayerGui")
local Camera = Workspace.CurrentCamera

-- ================= GAME MODULES (v5) =================
local Shared = ReplicatedStorage:WaitForChild("_Shared")
local ClientServices = LP:WaitForChild("PlayerScripts"):WaitForChild("_CoreClient"):WaitForChild("ClientServices")
local FishingController = require(ClientServices:WaitForChild("FishingController"))
local FishShop = require(ClientServices:WaitForChild("UIController"):WaitForChild("FishShop"))
local RodsRegistry = require(Shared:WaitForChild("_Registry"):WaitForChild("Fishing"):WaitForChild("Rods"))
local Networks = require(Shared:WaitForChild("_Network"):WaitForChild("Networks"))
local Remotes = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Remotes"))

-- ================= HELPER: GUI PARENT & CLEANUP =================
local function getGuiParent()
	local ok, hui = pcall(function()
		if type(gethui) == "function" then
			return gethui()
		end
		return nil
	end)
	if ok and hui then return hui end

	local ok2, cg = pcall(function()
		local f = Instance.new("Folder")
		f.Parent = CoreGui
		f:Destroy()
		return CoreGui
	end)
	if ok2 and cg then return cg end

	return PlayerGui
end

local function cleanupOld()
	pcall(function()
		local env = (getgenv and getgenv()) or _G
		if env.REZEROHUB_FISH_UNLOAD then
			env.REZEROHUB_FISH_UNLOAD()
		end
	end)
	local containers = { PlayerGui }
	pcall(function()
		if type(gethui) == "function" and gethui() then
			table.insert(containers, gethui())
		end
	end)
	pcall(function() table.insert(containers, CoreGui) end)
	for _, c in ipairs(containers) do
		pcall(function()
			if c and c:FindFirstChild("RezeroHubFishUI") then
				c.RezeroHubFishUI:Destroy()
			end
		end)
	end
	if Lighting:FindFirstChild("RezeroHubFishBlur") then
		Lighting.RezeroHubFishBlur:Destroy()
	end
end

cleanupOld()
local GuiParent = getGuiParent()

local Connections = {}
local function addConn(conn)
	if conn then
		Connections[#Connections + 1] = conn
	end
	return conn
end

-- ================= STATE & CONFIG =================
local ROD_CONFIG = {
	NORMAL_NAME = "FishingRod",
	GOLD_NAMES = { "GoldenFishingRod", "GoldFishingRod", "GoldRod", "GoldenRod" },
	PREFER_GOLD = true,
}

local State = {
	AutoFish = false,
	AutoSell = false,
	AutoRod = true,
	AntiAFK = true,
	FPSBoost = false,
	Disable3D = false,
	UIBlur = false,
	UITransparency = 0.04,
	LightSoftTheme = false,
	UIFontScale = 100,
}

local caughtCount = 0
local activeRodName = "-"
local lastCastTry = 0
local lastReelFire = 0
local lastReelState = nil
local lastSessionId = nil

-- ================= CORE FISHING LOGIC (v5) =================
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

	if not chosenRod and State.AutoRod then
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

-- ================= REZERØ HUB UI THEME & SYSTEM =================
local Theme = {
	Background = Color3.fromRGB(11, 14, 22),
	Sidebar = Color3.fromRGB(15, 20, 31),
	ColumnBg = Color3.fromRGB(18, 24, 37),
	CardBg = Color3.fromRGB(24, 32, 48),
	CardHover = Color3.fromRGB(32, 43, 64),
	CardStroke = Color3.fromRGB(45, 62, 92),
	AccentLight = Color3.fromRGB(56, 189, 248),
	AccentDark = Color3.fromRGB(14, 165, 233),
	Stroke = Color3.fromRGB(50, 75, 110),
	TextPrimary = Color3.fromRGB(240, 246, 255),
	TextSecondary = Color3.fromRGB(148, 175, 208),
	DangerBg = Color3.fromRGB(64, 22, 28),
	DangerHover = Color3.fromRGB(220, 48, 60),
	DangerStroke = Color3.fromRGB(235, 75, 85),
	DangerIcon = Color3.fromRGB(255, 105, 115),
}

local Fonts = {
	FontHeading = Enum.Font.GothamBlack,
	FontBold = Enum.Font.GothamBold,
	FontMedium = Enum.Font.GothamMedium,
	TitleSize = 17,
	SubTitleSize = 12,
	SectionHeader = 15,
	TabText = 14,
	ItemTitle = 14,
	ItemDesc = 12,
	ControlText = 12,
	ProfileTitle = 13,
	ProfileSub = 11,
}

local TweenQuart = TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local TweenQuad = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function tween(inst, info, props)
	local t = TweenService:Create(inst, info, props)
	t:Play()
	return t
end

local Blur = Instance.new("BlurEffect")
Blur.Name = "RezeroHubFishBlur"
Blur.Size = 12
Blur.Enabled = State.UIBlur
Blur.Parent = Lighting

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RezeroHubFishUI"
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999999
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
pcall(function()
	if syn and syn.protect_gui then syn.protect_gui(ScreenGui) end
end)
ScreenGui.Parent = GuiParent

local function makeDraggable(handle, target, onTap)
	local dragging = false
	local dragInput, dragStart, startPos
	local dragDist = 0

	addConn(handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position
			dragDist = 0
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					if dragging then
						dragging = false
						if onTap and dragDist < 22 then
							onTap()
						end
					end
				end
			end)
		end
	end))

	addConn(handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end))

	addConn(UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			dragDist = delta.Magnitude
			tween(target, TweenInfo.new(0.06, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			})
		end
	end))
end

local ThemeBuckets = { Main = {}, Sub = {}, Cards = {} }
local FontRegistry = {}

local function registerFont(label, baseSize)
	label.TextSize = baseSize
	table.insert(FontRegistry, { Instance = label, BaseSize = baseSize })
end

local function applyFontScale(pct)
	State.UIFontScale = pct
	local mult = pct / 100
	for _, entry in ipairs(FontRegistry) do
		if entry.Instance and entry.Instance.Parent then
			entry.Instance.TextSize = math.clamp(math.floor(entry.BaseSize * mult + 0.5), 10, 26)
		end
	end
end

local function applyTransparency(val)
	State.UITransparency = val
	local subT = math.clamp(val * 0.85, 0, 0.88)
	local cardT = math.clamp(val * 0.65, 0, 0.82)
	for _, f in ipairs(ThemeBuckets.Main) do
		tween(f, TweenQuad, { BackgroundTransparency = val })
	end
	for _, f in ipairs(ThemeBuckets.Sub) do
		tween(f, TweenQuad, { BackgroundTransparency = subT })
	end
	for _, f in ipairs(ThemeBuckets.Cards) do
		tween(f, TweenQuad, { BackgroundTransparency = cardT })
	end
end

-- ================= FLOATING OPEN BUTTON =================
local DefaultOpenPos = UDim2.new(0.16, 0, 0.14, 0)
local OpenButton = Instance.new("TextButton")
OpenButton.Name = "OpenButton"
OpenButton.Parent = ScreenGui
OpenButton.AnchorPoint = Vector2.new(0.5, 0.5)
OpenButton.BackgroundColor3 = Theme.Background
OpenButton.BackgroundTransparency = 0.04
OpenButton.Position = DefaultOpenPos
OpenButton.Size = UDim2.new(0, 56, 0, 56)
OpenButton.AutoButtonColor = false
OpenButton.Text = ""
OpenButton.ZIndex = 200
Instance.new("UICorner", OpenButton).CornerRadius = UDim.new(1, 0)

local OpenStroke = Instance.new("UIStroke", OpenButton)
OpenStroke.Color = Theme.AccentLight
OpenStroke.Thickness = 2.2
OpenStroke.Transparency = 0.08

local OpenLogo = Instance.new("ImageLabel")
OpenLogo.Parent = OpenButton
OpenLogo.BackgroundTransparency = 1
OpenLogo.Position = UDim2.new(0, 3, 0, 3)
OpenLogo.Size = UDim2.new(1, -6, 1, -6)
OpenLogo.Image = REZERO_CONFIG.LogoAsset
OpenLogo.ScaleType = Enum.ScaleType.Fit
OpenLogo.ZIndex = 201
Instance.new("UICorner", OpenLogo).CornerRadius = UDim.new(1, 0)

local StatusDot = Instance.new("Frame")
StatusDot.Parent = OpenButton
StatusDot.BackgroundColor3 = Theme.AccentLight
StatusDot.Position = UDim2.new(1, -14, 1, -14)
StatusDot.Size = UDim2.new(0, 12, 0, 12)
StatusDot.ZIndex = 202
Instance.new("UICorner", StatusDot).CornerRadius = UDim.new(1, 0)
local DotStroke = Instance.new("UIStroke", StatusDot)
DotStroke.Color = Theme.Background
DotStroke.Thickness = 2

-- ================= MAIN WINDOW =================
local StdW, StdH = 735, 455
local MinW, MinH = 560, 340
local MaxW, MaxH = 960, 600

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Theme.Background
MainFrame.BackgroundTransparency = State.UITransparency
MainFrame.BorderSizePixel = 0
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.Size = UDim2.new(0, StdW, 0, StdH)
MainFrame.ClipsDescendants = true
MainFrame.Visible = true
MainFrame.Active = true
MainFrame.ZIndex = 100
table.insert(ThemeBuckets.Main, MainFrame)

local MainScale = Instance.new("UIScale", MainFrame)
local function calcViewportScale()
	local vp = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
	if vp.Y < 430 then
		return math.clamp(vp.Y / 490, 0.76, 1)
	elseif vp.Y < 540 then
		return math.clamp(vp.Y / 515, 0.85, 1)
	end
	return 1
end

local CurrentScale = calcViewportScale()
MainScale.Scale = CurrentScale
addConn(Camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	CurrentScale = calcViewportScale()
	if MainFrame.Visible then
		MainScale.Scale = CurrentScale
	end
end))

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 14)
local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = Theme.Stroke
MainStroke.Thickness = 1.8
MainStroke.Transparency = 0.15

local isVisible = true
local isMinimized = false

local function setVisible(vis)
	isVisible = vis
	CurrentScale = calcViewportScale()
	if vis then
		MainFrame.Visible = true
		MainScale.Scale = CurrentScale * 0.92
		tween(MainScale, TweenQuart, { Scale = CurrentScale })
		tween(OpenButton, TweenQuad, { Size = UDim2.new(0, 56, 0, 56) })
		tween(StatusDot, TweenQuad, { BackgroundColor3 = Theme.AccentLight })
		if State.UIBlur and not isMinimized then
			Blur.Enabled = true
			tween(Blur, TweenQuart, { Size = 12 })
		end
	else
		tween(MainScale, TweenQuad, { Scale = CurrentScale * 0.92 })
		tween(OpenButton, TweenQuad, { Size = UDim2.new(0, 50, 0, 50) })
		tween(StatusDot, TweenQuad, { BackgroundColor3 = Theme.DangerHover })
		if State.UIBlur then
			tween(Blur, TweenQuad, { Size = 0 })
			task.delay(0.16, function()
				if not isVisible then Blur.Enabled = false end
			end)
		end
		task.delay(0.15, function()
			if not isVisible then MainFrame.Visible = false end
		end)
	end
end

makeDraggable(OpenButton, OpenButton, function()
	setVisible(not isVisible)
end)

local BodyFrame = Instance.new("Frame")
BodyFrame.Name = "BodyFrame"
BodyFrame.Parent = MainFrame
BodyFrame.BackgroundTransparency = 1
BodyFrame.Position = UDim2.new(0, 0, 0, 56)
BodyFrame.Size = UDim2.new(1, 0, 1, -56)

local ResizeHandle = Instance.new("TextButton")
ResizeHandle.Name = "ResizeHandle"
ResizeHandle.Parent = MainFrame
ResizeHandle.BackgroundTransparency = 1
ResizeHandle.Position = UDim2.new(1, -24, 1, -24)
ResizeHandle.Size = UDim2.new(0, 24, 0, 24)
ResizeHandle.AutoButtonColor = false
ResizeHandle.Text = ""
ResizeHandle.ZIndex = 115

local SavedSize = UDim2.new(0, StdW, 0, StdH)

-- ================= TOPBAR =================
do
	local TopBar = Instance.new("Frame")
	TopBar.Name = "TopBar"
	TopBar.Parent = MainFrame
	TopBar.BackgroundColor3 = Theme.Sidebar
	TopBar.BackgroundTransparency = State.UITransparency * 0.85
	TopBar.BorderSizePixel = 0
	TopBar.Size = UDim2.new(1, 0, 0, 56)
	TopBar.Active = true
	table.insert(ThemeBuckets.Sub, TopBar)
	Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 14)

	local TopBottomFill = Instance.new("Frame")
	TopBottomFill.Parent = TopBar
	TopBottomFill.BackgroundColor3 = Theme.Sidebar
	TopBottomFill.BackgroundTransparency = State.UITransparency * 0.85
	TopBottomFill.BorderSizePixel = 0
	TopBottomFill.Position = UDim2.new(0, 0, 1, -14)
	TopBottomFill.Size = UDim2.new(1, 0, 0, 14)
	table.insert(ThemeBuckets.Sub, TopBottomFill)

	local TopLine = Instance.new("Frame")
	TopLine.Parent = TopBar
	TopLine.BackgroundColor3 = Theme.Stroke
	TopLine.BackgroundTransparency = 0.55
	TopLine.BorderSizePixel = 0
	TopLine.Position = UDim2.new(0, 0, 1, -1)
	TopLine.Size = UDim2.new(1, 0, 0, 1)

	makeDraggable(TopBar, MainFrame)

	local TopLogo = Instance.new("ImageLabel")
	TopLogo.Parent = TopBar
	TopLogo.BackgroundColor3 = Theme.CardBg
	TopLogo.Position = UDim2.new(0, 14, 0.5, -19)
	TopLogo.Size = UDim2.new(0, 38, 0, 38)
	TopLogo.Image = REZERO_CONFIG.LogoAsset
	Instance.new("UICorner", TopLogo).CornerRadius = UDim.new(1, 0)
	local TopLogoStroke = Instance.new("UIStroke", TopLogo)
	TopLogoStroke.Color = Theme.AccentLight
	TopLogoStroke.Thickness = 1.5

	task.spawn(function()
		pcall(function()
			local getAsset = getcustomasset or getsynasset
			if REZERO_CONFIG.LogoUrl and REZERO_CONFIG.LogoUrl ~= "" and type(getAsset) == "function" and type(writefile) == "function" and type(isfile) == "function" then
				local file = "RezeroHub_Logo.png"
				if not isfile(file) then
					local req = (syn and syn.request) or http_request or request
					local data = nil
					if type(req) == "function" then
						local res = req({ Url = REZERO_CONFIG.LogoUrl, Method = "GET" })
						if res and res.Body then data = res.Body end
					else
						data = game:HttpGet(REZERO_CONFIG.LogoUrl)
					end
					if data and #data > 100 then
						writefile(file, data)
					end
				end
				if isfile(file) then
					local asset = getAsset(file)
					if asset then
						OpenLogo.Image = asset
						TopLogo.Image = asset
					end
				end
			end
		end)
	end)

	local TitleLbl = Instance.new("TextLabel")
	TitleLbl.Parent = TopBar
	TitleLbl.BackgroundTransparency = 1
	TitleLbl.Position = UDim2.new(0, 62, 0, 8)
	TitleLbl.Size = UDim2.new(1, -165, 0, 22)
	TitleLbl.Font = Fonts.FontHeading
	TitleLbl.Text = REZERO_CONFIG.HubName
	TitleLbl.TextColor3 = Theme.TextPrimary
	TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
	registerFont(TitleLbl, Fonts.TitleSize)

	local SubLbl = Instance.new("TextButton")
	SubLbl.Parent = TopBar
	SubLbl.BackgroundTransparency = 1
	SubLbl.Position = UDim2.new(0, 62, 0, 30)
	SubLbl.Size = UDim2.new(1, -165, 0, 18)
	SubLbl.Font = Fonts.FontMedium
	SubLbl.Text = REZERO_CONFIG.SubTitle .. " | ดิสคอร์ด: " .. REZERO_CONFIG.Discord
	SubLbl.TextColor3 = Theme.AccentLight
	SubLbl.TextXAlignment = Enum.TextXAlignment.Left
	registerFont(SubLbl, Fonts.SubTitleSize)
	SubLbl.MouseButton1Click:Connect(function()
		pcall(function()
			local clip = (type(setclipboard) == "function" and setclipboard) or (type(toclipboard) == "function" and toclipboard)
			if clip then
				clip(REZERO_CONFIG.Discord)
				SubLbl.Text = "คัดลอกลิงก์ดิสคอร์ดเรียบร้อยแล้ว!"
				task.wait(1.5)
				if SubLbl.Parent then
					SubLbl.Text = REZERO_CONFIG.SubTitle .. " | ดิสคอร์ด: " .. REZERO_CONFIG.Discord
				end
			end
		end)
	end)

	local MinBtn = Instance.new("TextButton")
	MinBtn.Name = "MinimizeButton"
	MinBtn.Parent = TopBar
	MinBtn.BackgroundColor3 = Theme.CardBg
	MinBtn.BackgroundTransparency = 0.1
	MinBtn.Position = UDim2.new(1, -92, 0.5, -17)
	MinBtn.Size = UDim2.new(0, 34, 0, 34)
	MinBtn.AutoButtonColor = false
	MinBtn.Text = ""
	Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 9)
	local MinStroke = Instance.new("UIStroke", MinBtn)
	MinStroke.Color = Theme.Stroke
	MinStroke.Thickness = 1.2
	MinStroke.Transparency = 0.25

	local MinBarH = Instance.new("Frame", MinBtn)
	MinBarH.AnchorPoint = Vector2.new(0.5, 0.5)
	MinBarH.BackgroundColor3 = Theme.TextPrimary
	MinBarH.BorderSizePixel = 0
	MinBarH.Position = UDim2.new(0.5, 0, 0.5, 0)
	MinBarH.Size = UDim2.new(0, 14, 0, 2.5)

	local MinBarV = Instance.new("Frame", MinBtn)
	MinBarV.AnchorPoint = Vector2.new(0.5, 0.5)
	MinBarV.BackgroundColor3 = Theme.TextPrimary
	MinBarV.BorderSizePixel = 0
	MinBarV.Position = UDim2.new(0.5, 0, 0.5, 0)
	MinBarV.Size = UDim2.new(0, 2.5, 0, 0)
	MinBarV.Visible = false

	MinBtn.MouseEnter:Connect(function()
		tween(MinBtn, TweenQuad, { BackgroundColor3 = Theme.AccentDark })
		tween(MinBarH, TweenQuad, { BackgroundColor3 = Theme.Background })
		tween(MinBarV, TweenQuad, { BackgroundColor3 = Theme.Background })
	end)
	MinBtn.MouseLeave:Connect(function()
		tween(MinBtn, TweenQuad, { BackgroundColor3 = Theme.CardBg })
		tween(MinBarH, TweenQuad, { BackgroundColor3 = Theme.TextPrimary })
		tween(MinBarV, TweenQuad, { BackgroundColor3 = Theme.TextPrimary })
	end)

	local CloseBtn = Instance.new("TextButton")
	CloseBtn.Name = "CloseButton"
	CloseBtn.Parent = TopBar
	CloseBtn.BackgroundColor3 = Theme.DangerBg
	CloseBtn.BackgroundTransparency = 0.08
	CloseBtn.Position = UDim2.new(1, -48, 0.5, -17)
	CloseBtn.Size = UDim2.new(0, 34, 0, 34)
	CloseBtn.AutoButtonColor = false
	CloseBtn.Text = ""
	Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 9)
	local CloseStroke = Instance.new("UIStroke", CloseBtn)
	CloseStroke.Color = Theme.DangerStroke
	CloseStroke.Thickness = 1.3
	CloseStroke.Transparency = 0.15

	local CloseX1 = Instance.new("Frame", CloseBtn)
	CloseX1.AnchorPoint = Vector2.new(0.5, 0.5)
	CloseX1.BackgroundColor3 = Theme.DangerIcon
	CloseX1.BorderSizePixel = 0
	CloseX1.Position = UDim2.new(0.5, 0, 0.5, 0)
	CloseX1.Size = UDim2.new(0, 16, 0, 2.5)
	CloseX1.Rotation = 45

	local CloseX2 = Instance.new("Frame", CloseBtn)
	CloseX2.AnchorPoint = Vector2.new(0.5, 0.5)
	CloseX2.BackgroundColor3 = Theme.DangerIcon
	CloseX2.BorderSizePixel = 0
	CloseX2.Position = UDim2.new(0.5, 0, 0.5, 0)
	CloseX2.Size = UDim2.new(0, 16, 0, 2.5)
	CloseX2.Rotation = -45

	CloseBtn.MouseEnter:Connect(function()
		tween(CloseBtn, TweenQuad, { BackgroundColor3 = Theme.DangerHover })
		tween(CloseX1, TweenQuad, { BackgroundColor3 = Color3.fromRGB(255, 255, 255) })
		tween(CloseX2, TweenQuad, { BackgroundColor3 = Color3.fromRGB(255, 255, 255) })
	end)
	CloseBtn.MouseLeave:Connect(function()
		tween(CloseBtn, TweenQuad, { BackgroundColor3 = Theme.DangerBg })
		tween(CloseX1, TweenQuad, { BackgroundColor3 = Theme.DangerIcon })
		tween(CloseX2, TweenQuad, { BackgroundColor3 = Theme.DangerIcon })
	end)

	-- Resize Handle Visuals
	local RLine1 = Instance.new("Frame", ResizeHandle)
	RLine1.AnchorPoint = Vector2.new(0.5, 0.5)
	RLine1.BackgroundColor3 = Theme.AccentLight
	RLine1.BorderSizePixel = 0
	RLine1.Position = UDim2.new(0.6, 0, 0.6, 0)
	RLine1.Rotation = -45
	RLine1.Size = UDim2.new(0, 12, 0, 2)

	local RLine2 = Instance.new("Frame", ResizeHandle)
	RLine2.AnchorPoint = Vector2.new(0.5, 0.5)
	RLine2.BackgroundColor3 = Theme.AccentLight
	RLine2.BorderSizePixel = 0
	RLine2.Position = UDim2.new(0.75, 0, 0.75, 0)
	RLine2.Rotation = -45
	RLine2.Size = UDim2.new(0, 6, 0, 2)

	MinBtn.MouseButton1Click:Connect(function()
		isMinimized = not isMinimized
		if isMinimized then
			SavedSize = MainFrame.Size
			BodyFrame.Visible = false
			ResizeHandle.Visible = false
			TopLine.Visible = false
			TopBottomFill.Visible = false
			MinBarV.Visible = true
			tween(MinBarV, TweenQuad, { Size = UDim2.new(0, 2.5, 0, 14) })
			tween(MainFrame, TweenQuart, { Size = UDim2.new(0, SavedSize.X.Offset, 0, 56) })
			if State.UIBlur then tween(Blur, TweenQuad, { Size = 0 }) end
		else
			tween(MinBarV, TweenQuad, { Size = UDim2.new(0, 2.5, 0, 0) })
			task.delay(0.12, function()
				if not isMinimized then MinBarV.Visible = false end
			end)
			TopLine.Visible = true
			TopBottomFill.Visible = true
			tween(MainFrame, TweenQuart, { Size = SavedSize })
			if State.UIBlur then
				Blur.Enabled = true
				tween(Blur, TweenQuart, { Size = 12 })
			end
			task.delay(0.12, function()
				if not isMinimized then
					BodyFrame.Visible = true
					ResizeHandle.Visible = true
				end
			end)
		end
	end)

	CloseBtn.MouseButton1Click:Connect(function()
		tween(CloseBtn, TweenQuad, { BackgroundColor3 = Theme.DangerHover })
		task.delay(0.15, function()
			tween(CloseBtn, TweenQuad, { BackgroundColor3 = Theme.DangerBg })
		end)
		setVisible(false)
	end)
end

-- ================= SIDEBAR & PROFILE =================
local TabList = Instance.new("ScrollingFrame")
do
	local Sidebar = Instance.new("Frame")
	Sidebar.Name = "Sidebar"
	Sidebar.Parent = BodyFrame
	Sidebar.BackgroundColor3 = Theme.Sidebar
	Sidebar.BackgroundTransparency = State.UITransparency * 0.85
	Sidebar.BorderSizePixel = 0
	Sidebar.Position = UDim2.new(0, 10, 0, 10)
	Sidebar.Size = UDim2.new(0, 176, 1, -20)
	table.insert(ThemeBuckets.Sub, Sidebar)
	Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 11)
	local SStroke = Instance.new("UIStroke", Sidebar)
	SStroke.Color = Theme.Stroke
	SStroke.Thickness = 1.1
	SStroke.Transparency = 0.3

	TabList.Parent = Sidebar
	TabList.Active = true
	TabList.BackgroundTransparency = 1
	TabList.BorderSizePixel = 0
	TabList.Position = UDim2.new(0, 8, 0, 8)
	TabList.Size = UDim2.new(1, -16, 1, -68)
	TabList.CanvasSize = UDim2.new(0, 0, 0, 200)
	TabList.ScrollBarThickness = 2
	TabList.ScrollBarImageColor3 = Theme.AccentLight

	local ListLayout = Instance.new("UIListLayout", TabList)
	ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	ListLayout.Padding = UDim.new(0, 6)
	ListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		TabList.CanvasSize = UDim2.new(0, 0, 0, ListLayout.AbsoluteContentSize.Y + 12)
	end)

	local ProfileCard = Instance.new("Frame")
	ProfileCard.Parent = Sidebar
	ProfileCard.BackgroundColor3 = Theme.CardBg
	ProfileCard.BackgroundTransparency = State.UITransparency * 0.65
	ProfileCard.Position = UDim2.new(0, 8, 1, -54)
	ProfileCard.Size = UDim2.new(1, -16, 0, 46)
	table.insert(ThemeBuckets.Cards, ProfileCard)
	Instance.new("UICorner", ProfileCard).CornerRadius = UDim.new(0, 9)
	local PStroke = Instance.new("UIStroke", ProfileCard)
	PStroke.Color = Theme.CardStroke
	PStroke.Thickness = 1
	PStroke.Transparency = 0.35

	local Avatar = Instance.new("ImageLabel")
	Avatar.Parent = ProfileCard
	Avatar.BackgroundColor3 = Theme.Background
	Avatar.Position = UDim2.new(0, 7, 0.5, -16)
	Avatar.Size = UDim2.new(0, 32, 0, 32)
	Avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LP.UserId) .. "&w=150&h=150"
	Instance.new("UICorner", Avatar).CornerRadius = UDim.new(1, 0)

	local NameLbl = Instance.new("TextLabel")
	NameLbl.Parent = ProfileCard
	NameLbl.BackgroundTransparency = 1
	NameLbl.Position = UDim2.new(0, 46, 0, 6)
	NameLbl.Size = UDim2.new(1, -52, 0, 17)
	NameLbl.Font = Fonts.FontBold
	NameLbl.Text = string.sub(LP.Name, 1, 5) .. "***"
	NameLbl.TextColor3 = Theme.TextPrimary
	NameLbl.TextXAlignment = Enum.TextXAlignment.Left
	registerFont(NameLbl, Fonts.ProfileTitle)

	local StatusLbl = Instance.new("TextLabel")
	StatusLbl.Parent = ProfileCard
	StatusLbl.BackgroundTransparency = 1
	StatusLbl.Position = UDim2.new(0, 46, 0, 23)
	StatusLbl.Size = UDim2.new(1, -52, 0, 16)
	StatusLbl.Font = Fonts.FontMedium
	StatusLbl.Text = "สถานะ: พร้อมใช้งาน"
	StatusLbl.TextColor3 = Theme.AccentLight
	StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
	registerFont(StatusLbl, Fonts.ProfileSub)
end

-- ================= PAGES & CONTROLS BUILDER =================
local PagesHolder = Instance.new("Frame")
PagesHolder.Name = "PagesHolder"
PagesHolder.Parent = BodyFrame
PagesHolder.BackgroundTransparency = 1
PagesHolder.Position = UDim2.new(0, 196, 0, 10)
PagesHolder.Size = UDim2.new(1, -206, 1, -20)

local Tabs = {}
local ActiveTab = nil

local function createTab(name, order, leftTitle, rightTitle)
	local btn = Instance.new("TextButton")
	btn.Name = name .. "Tab"
	btn.Parent = TabList
	btn.BackgroundColor3 = Theme.CardBg
	btn.BackgroundTransparency = State.UITransparency * 0.65
	btn.BorderSizePixel = 0
	btn.Size = UDim2.new(1, 0, 0, 40)
	btn.AutoButtonColor = false
	btn.Text = ""
	btn.LayoutOrder = order
	table.insert(ThemeBuckets.Cards, btn)
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

	local pill = Instance.new("Frame", btn)
	pill.AnchorPoint = Vector2.new(0, 0.5)
	pill.BackgroundColor3 = Theme.TextSecondary
	pill.Position = UDim2.new(0, 10, 0.5, 0)
	pill.Size = UDim2.new(0, 4, 0, 14)
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

	local lbl = Instance.new("TextLabel", btn)
	lbl.BackgroundTransparency = 1
	lbl.Position = UDim2.new(0, 22, 0, 0)
	lbl.Size = UDim2.new(1, -28, 1, 0)
	lbl.Font = Fonts.FontBold
	lbl.Text = name
	lbl.TextColor3 = Theme.TextSecondary
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	registerFont(lbl, Fonts.TabText)

	local page = Instance.new("Frame")
	page.Name = name .. "Page"
	page.Parent = PagesHolder
	page.BackgroundTransparency = 1
	page.Size = UDim2.new(1, 0, 1, 0)
	page.Visible = false

	local function makeColumn(title, pos, size)
		local col = Instance.new("Frame", page)
		col.BackgroundColor3 = Theme.ColumnBg
		col.BackgroundTransparency = State.UITransparency * 0.85
		col.Position = pos
		col.Size = size
		table.insert(ThemeBuckets.Sub, col)
		Instance.new("UICorner", col).CornerRadius = UDim.new(0, 11)
		local st = Instance.new("UIStroke", col)
		st.Color = Theme.Stroke
		st.Thickness = 1.1
		st.Transparency = 0.3

		local hdr = Instance.new("TextLabel", col)
		hdr.BackgroundTransparency = 1
		hdr.Position = UDim2.new(0, 14, 0, 9)
		hdr.Size = UDim2.new(1, -28, 0, 22)
		hdr.Font = Fonts.FontHeading
		hdr.Text = title
		hdr.TextColor3 = Theme.AccentLight
		hdr.TextXAlignment = Enum.TextXAlignment.Left
		registerFont(hdr, Fonts.SectionHeader)

		local line = Instance.new("Frame", col)
		line.BackgroundColor3 = Theme.Stroke
		line.BackgroundTransparency = 0.55
		line.BorderSizePixel = 0
		line.Position = UDim2.new(0, 12, 0, 34)
		line.Size = UDim2.new(1, -24, 0, 1)

		local sc = Instance.new("ScrollingFrame", col)
		sc.Active = true
		sc.BackgroundTransparency = 1
		sc.BorderSizePixel = 0
		sc.Position = UDim2.new(0, 8, 0, 40)
		sc.Size = UDim2.new(1, -16, 1, -48)
		sc.CanvasSize = UDim2.new(0, 0, 0, 0)
		sc.ScrollBarThickness = 2
		sc.ScrollBarImageColor3 = Theme.AccentLight

		local lay = Instance.new("UIListLayout", sc)
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Padding = UDim.new(0, 7)
		lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			sc.CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 14)
		end)
		return sc
	end

	local leftCol = makeColumn(leftTitle, UDim2.new(0, 0, 0, 0), UDim2.new(0.5, -5, 1, 0))
	local rightCol = makeColumn(rightTitle, UDim2.new(0.5, 5, 0, 0), UDim2.new(0.5, -5, 1, 0))

	local tabObj = { Button = btn, Label = lbl, Pill = pill, Page = page, Left = leftCol, Right = rightCol }
	table.insert(Tabs, tabObj)

	btn.MouseButton1Click:Connect(function()
		ActiveTab = tabObj
		for _, t in ipairs(Tabs) do
			t.Page.Visible = false
			tween(t.Button, TweenQuad, { BackgroundColor3 = Theme.CardBg })
			tween(t.Label, TweenQuad, { TextColor3 = Theme.TextSecondary })
			tween(t.Pill, TweenQuad, { BackgroundColor3 = Theme.TextSecondary, Size = UDim2.new(0, 4, 0, 14) })
		end
		page.Visible = true
		page.Position = UDim2.new(0, 0, 0, 5)
		tween(page, TweenQuart, { Position = UDim2.new(0, 0, 0, 0) })
		tween(btn, TweenQuad, { BackgroundColor3 = Theme.AccentDark })
		tween(lbl, TweenQuad, { TextColor3 = Theme.Background })
		tween(pill, TweenQuad, { BackgroundColor3 = Theme.Background, Size = UDim2.new(0, 4, 0, 22) })
	end)

	return tabObj
end

local function addToggle(parent, title, desc, default, callback)
	local card = Instance.new("Frame", parent)
	card.BackgroundColor3 = Theme.CardBg
	card.BackgroundTransparency = State.UITransparency * 0.65
	card.Size = UDim2.new(1, 0, 0, 62)
	table.insert(ThemeBuckets.Cards, card)
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
	local st = Instance.new("UIStroke", card)
	st.Color = Theme.CardStroke
	st.Thickness = 1
	st.Transparency = 0.4

	local tLbl = Instance.new("TextLabel", card)
	tLbl.BackgroundTransparency = 1
	tLbl.Position = UDim2.new(0, 12, 0, 7)
	tLbl.Size = UDim2.new(1, -66, 0, 20)
	tLbl.Font = Fonts.FontBold
	tLbl.Text = title
	tLbl.TextColor3 = Theme.TextPrimary
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	registerFont(tLbl, Fonts.ItemTitle)

	local dLbl = Instance.new("TextLabel", card)
	dLbl.BackgroundTransparency = 1
	dLbl.Position = UDim2.new(0, 12, 0, 28)
	dLbl.Size = UDim2.new(1, -66, 0, 28)
	dLbl.Font = Fonts.FontMedium
	dLbl.Text = desc
	dLbl.TextColor3 = Theme.TextSecondary
	dLbl.TextWrapped = true
	dLbl.TextXAlignment = Enum.TextXAlignment.Left
	dLbl.TextYAlignment = Enum.TextYAlignment.Top
	registerFont(dLbl, Fonts.ItemDesc)

	local sw = Instance.new("TextButton", card)
	sw.BackgroundColor3 = default and Theme.AccentDark or Theme.Sidebar
	sw.Position = UDim2.new(1, -50, 0.5, -11)
	sw.Size = UDim2.new(0, 40, 0, 22)
	sw.AutoButtonColor = false
	sw.Text = ""
	Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)
	local swStroke = Instance.new("UIStroke", sw)
	swStroke.Color = default and Theme.AccentLight or Theme.Stroke
	swStroke.Thickness = 1
	swStroke.Transparency = 0.35

	local knob = Instance.new("Frame", sw)
	knob.BackgroundColor3 = default and Theme.Background or Theme.TextSecondary
	knob.Position = default and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
	knob.Size = UDim2.new(0, 18, 0, 18)
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local hit = Instance.new("TextButton", card)
	hit.BackgroundTransparency = 1
	hit.Size = UDim2.new(1, 0, 1, 0)
	hit.Text = ""
	hit.ZIndex = sw.ZIndex + 1

	local val = default or false
	hit.MouseButton1Click:Connect(function()
		val = not val
		tween(sw, TweenQuart, { BackgroundColor3 = val and Theme.AccentDark or Theme.Sidebar })
		tween(swStroke, TweenQuart, { Color = val and Theme.AccentLight or Theme.Stroke })
		tween(knob, TweenQuart, {
			Position = val and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9),
			BackgroundColor3 = val and Theme.Background or Theme.TextSecondary
		})
		if callback then callback(val) end
	end)
end

local function addSlider(parent, title, minV, maxV, default, callback)
	local card = Instance.new("Frame", parent)
	card.BackgroundColor3 = Theme.CardBg
	card.BackgroundTransparency = State.UITransparency * 0.65
	card.Size = UDim2.new(1, 0, 0, 58)
	table.insert(ThemeBuckets.Cards, card)
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
	local st = Instance.new("UIStroke", card)
	st.Color = Theme.CardStroke
	st.Thickness = 1
	st.Transparency = 0.4

	local tLbl = Instance.new("TextLabel", card)
	tLbl.BackgroundTransparency = 1
	tLbl.Position = UDim2.new(0, 12, 0, 7)
	tLbl.Size = UDim2.new(0.68, 0, 0, 20)
	tLbl.Font = Fonts.FontBold
	tLbl.Text = title
	tLbl.TextColor3 = Theme.TextPrimary
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	registerFont(tLbl, Fonts.ItemTitle)

	local vLbl = Instance.new("TextLabel", card)
	vLbl.BackgroundTransparency = 1
	vLbl.Position = UDim2.new(0.68, 0, 0, 7)
	vLbl.Size = UDim2.new(0.32, -12, 0, 20)
	vLbl.Font = Fonts.FontHeading
	vLbl.Text = tostring(default)
	vLbl.TextColor3 = Theme.AccentLight
	vLbl.TextXAlignment = Enum.TextXAlignment.Right
	registerFont(vLbl, Fonts.ItemTitle)

	local bar = Instance.new("TextButton", card)
	bar.BackgroundColor3 = Theme.Sidebar
	bar.Position = UDim2.new(0, 12, 0, 36)
	bar.Size = UDim2.new(1, -24, 0, 8)
	bar.AutoButtonColor = false
	bar.Text = ""
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local ratio = math.clamp((default - minV) / (maxV - minV), 0, 1)
	local fill = Instance.new("Frame", bar)
	fill.BackgroundColor3 = Theme.AccentDark
	fill.Size = UDim2.new(ratio, 0, 1, 0)
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame", bar)
	knob.BackgroundColor3 = Theme.AccentLight
	knob.Position = UDim2.new(ratio, -7, 0.5, -7)
	knob.Size = UDim2.new(0, 14, 0, 14)
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local sliding = false
	local function update(input)
		local x0 = bar.AbsolutePosition.X
		local w = bar.AbsoluteSize.X
		if w <= 0 then return end
		local r = math.clamp((input.Position.X - x0) / w, 0, 1)
		local val = math.floor(minV + (maxV - minV) * r + 0.5)
		vLbl.Text = tostring(val)
		tween(fill, TweenInfo.new(0.06, Enum.EasingStyle.Sine), { Size = UDim2.new(r, 0, 1, 0) })
		tween(knob, TweenInfo.new(0.06, Enum.EasingStyle.Sine), { Position = UDim2.new(r, -7, 0.5, -7) })
		if callback then callback(val) end
	end

	addConn(bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			parent.ScrollingEnabled = false
			update(input)
		end
	end))
	addConn(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if sliding then
				sliding = false
				parent.ScrollingEnabled = true
			end
		end
	end))
	addConn(UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			update(input)
		end
	end))
end

local function addButton(parent, title, btnText, callback)
	local card = Instance.new("Frame", parent)
	card.BackgroundColor3 = Theme.CardBg
	card.BackgroundTransparency = State.UITransparency * 0.65
	card.Size = UDim2.new(1, 0, 0, 48)
	table.insert(ThemeBuckets.Cards, card)
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
	local st = Instance.new("UIStroke", card)
	st.Color = Theme.CardStroke
	st.Thickness = 1
	st.Transparency = 0.4

	local tLbl = Instance.new("TextLabel", card)
	tLbl.BackgroundTransparency = 1
	tLbl.Position = UDim2.new(0, 12, 0, 0)
	tLbl.Size = UDim2.new(0.56, 0, 1, 0)
	tLbl.Font = Fonts.FontBold
	tLbl.Text = title
	tLbl.TextColor3 = Theme.TextPrimary
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	registerFont(tLbl, Fonts.ItemTitle)

	local b = Instance.new("TextButton", card)
	b.BackgroundColor3 = Theme.AccentDark
	b.Position = UDim2.new(0.58, 0, 0.5, -14)
	b.Size = UDim2.new(0.42, -12, 0, 28)
	b.AutoButtonColor = false
	b.Font = Fonts.FontBold
	b.Text = btnText
	b.TextColor3 = Theme.Background
	registerFont(b, Fonts.ControlText)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

	b.MouseButton1Click:Connect(function()
		tween(b, TweenQuad, { BackgroundColor3 = Theme.AccentLight })
		task.delay(0.14, function()
			if b.Parent then tween(b, TweenQuad, { BackgroundColor3 = Theme.AccentDark }) end
		end)
		if callback then callback(b) end
	end)
	return b
end

-- ================= BUILD TABS =================
local TabFish = createTab("ตกปลา (Auto Fish)", 1, "ระบบตกปลาอัตโนมัติ (v5)", "สถานะเรียลไทม์ & ร้านขายปลา")
local TabSettings = createTab("ตั้งค่าเมนู", 2, "ปรับแต่ง UI & ประสิทธิภาพ", "เครดิต & จัดการหน้าต่าง")

-- TAB 1: LEFT (Auto Fish Controls)
addToggle(TabFish.Left, "ออโต้ตกปลา (v5)", "เหวี่ยงเบ็ด 100% และล็อกแถบดึงปลาอัตโนมัติ", State.AutoFish, function(on)
	State.AutoFish = on
	if not on then resetReelInput() end
end)

addToggle(TabFish.Left, "ใช้เบ็ดทองก่อน (Auto Gold)", "มีเบ็ดทองให้เก็บเบ็ดธรรมดาแล้วใช้ทอง หมดค่อยสลับกลับ", ROD_CONFIG.PREFER_GOLD, function(on)
	ROD_CONFIG.PREFER_GOLD = on
end)

addToggle(TabFish.Left, "ออโต้ขายปลา (Auto Sell)", "ขายปลาในกระเป๋าอัตโนมัติหลังจับได้และทุก 15 วินาที", State.AutoSell, function(on)
	State.AutoSell = on
end)

addToggle(TabFish.Left, "ออโต้รับเบ็ดฟรี (Auto Rod)", "ไม่มีเบ็ดธรรมดาในตัวให้กดรับฟรีและหยิบถืออัตโนมัติ", State.AutoRod, function(on)
	State.AutoRod = on
end)

addToggle(TabFish.Left, "กันหลุดเกม (Anti-AFK)", "ป้องกันโดนเตะออกจากเซิร์ฟเวอร์เมื่อเปิดตกปลาทิ้งไว้", State.AntiAFK, function(on)
	State.AntiAFK = on
end)

-- TAB 1: RIGHT (Live Status Card + Actions)
local StatusCard = Instance.new("Frame", TabFish.Right)
StatusCard.BackgroundColor3 = Theme.CardBg
StatusCard.BackgroundTransparency = State.UITransparency * 0.65
StatusCard.Size = UDim2.new(1, 0, 0, 128)
table.insert(ThemeBuckets.Cards, StatusCard)
Instance.new("UICorner", StatusCard).CornerRadius = UDim.new(0, 8)
local StatusStroke = Instance.new("UIStroke", StatusCard)
StatusStroke.Color = Theme.CardStroke
StatusStroke.Thickness = 1
StatusStroke.Transparency = 0.4

local StatusInfoLbl = Instance.new("TextLabel", StatusCard)
StatusInfoLbl.BackgroundTransparency = 1
StatusInfoLbl.Position = UDim2.new(0, 12, 0, 10)
StatusInfoLbl.Size = UDim2.new(1, -24, 1, -20)
StatusInfoLbl.Font = Fonts.FontMedium
StatusInfoLbl.Text = "สถานะ: Idle\nเบ็ดที่ใช้อยู่: -\nจับได้ทั้งหมด: 0 ตัว\nปิง: -- ms\nอินพุตดึงปลา: -"
StatusInfoLbl.TextColor3 = Theme.TextPrimary
StatusInfoLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusInfoLbl.TextYAlignment = Enum.TextYAlignment.Top
StatusInfoLbl.LineHeight = 1.25
registerFont(StatusInfoLbl, 13)

addButton(TabFish.Right, "ขายปลาทั้งหมดในกระเป๋า", "ขายทันที", function(btn)
	btn.Text = "กำลังขาย..."
	task.spawn(function()
		local n = sellAllFish()
		if btn.Parent then btn.Text = "ขายแล้ว " .. tostring(n) .. " ตัว!" end
		task.wait(1.2)
		if btn.Parent then btn.Text = "ขายทันที" end
	end)
end)

addButton(TabFish.Right, "หยิบเบ็ดตกปลาตอนนี้", "หยิบเบ็ด", function(btn)
	ensureRod()
	btn.Text = "เรียบร้อย!"
	task.wait(1)
	if btn.Parent then btn.Text = "หยิบเบ็ด" end
end)

addButton(TabFish.Right, "รีเซ็ตตัวนับจำนวนปลา", "รีเซ็ต", function(btn)
	caughtCount = 0
	btn.Text = "รีเซ็ตแล้ว!"
	task.wait(1)
	if btn.Parent then btn.Text = "รีเซ็ต" end
end)

-- TAB 2: LEFT (UI & Performance)
addSlider(TabSettings.Left, "ขนาดตัวอักษร (%)", 90, 125, State.UIFontScale, function(v)
	applyFontScale(v)
end)

addSlider(TabSettings.Left, "ความโปร่งใสพื้นหลัง (%)", 0, 80, 4, function(v)
	applyTransparency(v / 100)
end)

addToggle(TabSettings.Left, "เบลอฉากหลังขณะเปิดเมนู", "เปิดเอฟเฟกต์เบลอภาพพื้นหลังเพื่อความสมูทสบายตา", State.UIBlur, function(on)
	State.UIBlur = on
	Blur.Enabled = on and isVisible and not isMinimized
	if Blur.Enabled then tween(Blur, TweenQuart, { Size = 12 }) end
end)

addToggle(TabSettings.Left, "โหมดธีมสีซอฟต์สบายตา", "ปรับสีพื้นหลังเมนูให้สว่างและนุ่มนวลขึ้น", State.LightSoftTheme, function(on)
	State.LightSoftTheme = on
	if on then
		Theme.Background = Color3.fromRGB(20, 26, 40)
		Theme.Sidebar = Color3.fromRGB(25, 33, 50)
		Theme.ColumnBg = Color3.fromRGB(29, 39, 58)
		Theme.CardBg = Color3.fromRGB(36, 48, 72)
	else
		Theme.Background = Color3.fromRGB(11, 14, 22)
		Theme.Sidebar = Color3.fromRGB(15, 20, 31)
		Theme.ColumnBg = Color3.fromRGB(18, 24, 37)
		Theme.CardBg = Color3.fromRGB(24, 32, 48)
	end
	tween(MainFrame, TweenQuart, { BackgroundColor3 = Theme.Background })
	tween(OpenButton, TweenQuart, { BackgroundColor3 = Theme.Background })
	for _, f in ipairs(ThemeBuckets.Sub) do
		tween(f, TweenQuart, { BackgroundColor3 = Theme.Sidebar })
	end
	for _, f in ipairs(ThemeBuckets.Cards) do
		if not ActiveTab or f ~= ActiveTab.Button then
			tween(f, TweenQuart, { BackgroundColor3 = Theme.CardBg })
		end
	end
end)

addToggle(TabSettings.Left, "บูสต์ FPS & ลดแล็กสูงสุด", "ปิดเงาและเอฟเฟกต์ที่ไม่จำเป็นให้ลื่นขึ้น", State.FPSBoost, function(on)
	State.FPSBoost = on
	if on then
		Lighting.GlobalShadows = false
		for _, d in ipairs(Workspace:GetDescendants()) do
			if d:IsA("ParticleEmitter") or d:IsA("Smoke") or d:IsA("Fire") then
				d.Enabled = false
			end
		end
	else
		Lighting.GlobalShadows = true
	end
end)

addToggle(TabSettings.Left, "ปิดเรนเดอร์ 3D (ประหยัดแบตขณะฟาร์ม)", "ปิดภาพ 3D ชั่วคราวตอนเปิดตกปลาทิ้งไว้", State.Disable3D, function(on)
	State.Disable3D = on
	pcall(function() RunService:Set3dRenderingEnabled(not on) end)
end)

-- TAB 2: RIGHT (Credits & Window Management)
local unloadScript
addButton(TabSettings.Right, REZERO_CONFIG.CreditTitle, REZERO_CONFIG.CreditBadge, function() end)

addButton(TabSettings.Right, "ดิสคอร์ดกลุ่มพูดคุย", "คัดลอกลิงก์", function(btn)
	pcall(function()
		local clip = (type(setclipboard) == "function" and setclipboard) or (type(toclipboard) == "function" and toclipboard)
		if clip then
			clip(REZERO_CONFIG.Discord)
			btn.Text = "คัดลอกแล้ว!"
			task.wait(1.5)
			if btn.Parent then btn.Text = "คัดลอกลิงก์" end
		end
	end)
end)

addButton(TabSettings.Right, "รีเซ็ตตำแหน่งปุ่มเปิด/ปิด", "ซ้ายบนกลางๆ", function()
	tween(OpenButton, TweenQuart, { Position = DefaultOpenPos })
end)

addButton(TabSettings.Right, "คืนค่าขนาดหน้าต่าง", "ขนาดมาตรฐาน", function()
	tween(MainFrame, TweenQuart, { Size = UDim2.new(0, StdW, 0, StdH) })
	SavedSize = UDim2.new(0, StdW, 0, StdH)
end)

addButton(TabSettings.Right, "ปิดสคริปต์ถาวร (Unload)", "ลบเมนู", function()
	if unloadScript then unloadScript() end
end)

-- Activate Default Tab
ActiveTab = Tabs[1]
Tabs[1].Page.Visible = true
Tabs[1].Button.BackgroundColor3 = Theme.AccentDark
Tabs[1].Label.TextColor3 = Theme.Background
Tabs[1].Pill.BackgroundColor3 = Theme.Background
Tabs[1].Pill.Size = UDim2.new(0, 4, 0, 22)

-- ================= RESIZE HANDLE LOGIC =================
do
	local resizing = false
	local rInput, rStart, rSize
	addConn(ResizeHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			rStart = input.Position
			rSize = MainFrame.Size
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					resizing = false
				end
			end)
		end
	end))
	addConn(ResizeHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			rInput = input
		end
	end))
	addConn(UserInputService.InputChanged:Connect(function(input)
		if input == rInput and resizing and not isMinimized then
			local delta = input.Position - rStart
			local sc = (MainScale.Scale > 0 and MainScale.Scale) or 1
			local nw = math.clamp(rSize.X.Offset + (delta.X / sc), MinW, MaxW)
			local nh = math.clamp(rSize.Y.Offset + (delta.Y / sc), MinH, MaxH)
			MainFrame.Size = UDim2.new(0, nw, 0, nh)
			SavedSize = MainFrame.Size
		end
	end))
end

-- ================= ANTI-AFK =================
addConn(LP.Idled:Connect(function()
	if State.AntiAFK then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end))

-- ================= FISHING SIGNALS & LOOPS (v5) =================
addConn(FishingController.signals.OnCatch:Connect(function()
	caughtCount = caughtCount + 1
	resetReelInput()
	if State.AutoSell then
		task.delay(0.5, sellAllFish)
	end
end))

addConn(FishingController.signals.OnMiss:Connect(function()
	resetReelInput()
end))

addConn(RunService.RenderStepped:Connect(function()
	if not State.AutoFish then return end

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
end))

-- Auto Sell Periodic Loop (15s)
task.spawn(function()
	while ScreenGui.Parent do
		task.wait(15)
		if ScreenGui.Parent and State.AutoSell then
			sellAllFish()
		end
	end
end)

-- Live Status Updater (0.25s)
task.spawn(function()
	while ScreenGui.Parent do
		pcall(function()
			local st = FishingController.state
			local phase = (st and st.phase) or "Idle"
			local pingMs = math.floor(getPing() * 1000)
			local reelTxt = (lastReelState == true and "กดค้าง (ดึงขึ้น)") or (lastReelState == false and "ปล่อย (ลง)") or "-"
			StatusInfoLbl.Text = string.format(
				"สถานะ: %s\nเบ็ดที่ใช้อยู่: %s\nจับได้ทั้งหมด: %d ตัว\nปิง: %d ms\nอินพุตดึงปลา: %s",
				tostring(phase),
				tostring(activeRodName),
				caughtCount,
				pingMs,
				reelTxt
			)
		end)
		task.wait(0.25)
	end
end)

-- ================= UNLOAD =================
function unloadScript()
	State.AutoFish = false
	State.AutoSell = false
	State.AntiAFK = false
	resetReelInput()
	for _, conn in ipairs(Connections) do
		pcall(function() conn:Disconnect() end)
	end
	pcall(function() RunService:Set3dRenderingEnabled(true) end)
	pcall(function() Lighting.GlobalShadows = true end)
	if Blur then pcall(function() Blur:Destroy() end) end
	if ScreenGui then pcall(function() ScreenGui:Destroy() end) end
	pcall(function()
		local env = (getgenv and getgenv()) or _G
		env.REZEROHUB_FISH_UNLOAD = nil
	end)
end

pcall(function()
	local env = (getgenv and getgenv()) or _G
	env.REZEROHUB_FISH_UNLOAD = unloadScript
end)
