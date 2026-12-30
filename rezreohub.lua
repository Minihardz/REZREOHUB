--[[
	REZREOHUB - Roblox Studio Developer Debug UI
	Location: StarterPlayer > StarterPlayerScripts (LocalScript)
	Purpose:  Map inspection & movement testing overlay for Roblox Studio (PC & Mobile Emulator)
	Note:     Restricted to Roblox Studio via RunService:IsStudio()
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

-- Only run inside Roblox Studio testing sessions
if not RunService:IsStudio() then
	warn("[REZREOHUB] Developer Debug UI is restricted to Roblox Studio.")
	return
end

local localPlayer = Players.LocalPlayer
if not localPlayer then
	return
end

local playerGui = localPlayer:WaitForChild("PlayerGui")

-- Remove any existing instance before creating a fresh UI
local existingGui = playerGui:FindFirstChild("REZREOHUB_StudioDebug")
if existingGui then
	existingGui:Destroy()
end

--------------------------------------------------------------------------------
-- Theme & Configuration
--------------------------------------------------------------------------------

local THEME = {
	WindowBg = Color3.fromRGB(14, 18, 25),
	SidebarBg = Color3.fromRGB(18, 23, 32),
	CardBg = Color3.fromRGB(22, 28, 39),
	CardHover = Color3.fromRGB(27, 34, 48),
	InputBg = Color3.fromRGB(24, 30, 42),
	Divider = Color3.fromRGB(33, 42, 58),
	Border = Color3.fromRGB(40, 52, 72),
	Accent = Color3.fromRGB(52, 138, 255),
	AccentDark = Color3.fromRGB(24, 49, 82),
	AccentSoft = Color3.fromRGB(96, 174, 255),
	Success = Color3.fromRGB(58, 204, 130),
	Danger = Color3.fromRGB(224, 78, 88),
	TextPrimary = Color3.fromRGB(240, 245, 252),
	TextSecondary = Color3.fromRGB(148, 163, 186),
	TextMuted = Color3.fromRGB(102, 117, 140),
	ToggleOff = Color3.fromRGB(46, 56, 74),
	Knob = Color3.fromRGB(245, 248, 255),
}

local CONFIG = {
	DefaultFlySpeed = 60,
	MinFlySpeed = 10,
	MaxFlySpeed = 300,
	FlySpeedStep = 10,

	DefaultWalkSpeed = 16,
	InitialCustomWalkSpeed = 32,
	MinWalkSpeed = 4,
	MaxWalkSpeed = 200,
	WalkSpeedStep = 4,

	BaseWidth = 540,
	BaseHeight = 340,
	ToggleKey = Enum.KeyCode.RightShift,
}

--------------------------------------------------------------------------------
-- State Management
--------------------------------------------------------------------------------

local state = {
	isOpen = true,
	activeTab = "Movement",
	searchQuery = "",

	flyEnabled = false,
	flySpeed = CONFIG.DefaultFlySpeed,
	touchFlyUp = false,
	touchFlyDown = false,

	walkSpeedEnabled = false,
	customWalkSpeed = CONFIG.InitialCustomWalkSpeed,
	defaultWalkSpeed = CONFIG.DefaultWalkSpeed,

	uiScaleMultiplier = 1.0,
	destroyed = false,
}

local connections = {}
local charConnections = {}
local currentCharacter = nil
local currentHumanoid = nil
local currentRootPart = nil

local flyAttachment = nil
local flyLinearVelocity = nil
local flyAlignOrientation = nil
local flyVelocityCurrent = Vector3.zero
local applyingWalkSpeed = false

-- UI element references updated dynamically
local uiRefs = {
	screenGui = nil,
	mainFrame = nil,
	uiScale = nil,
	floatButton = nil,
	floatStatusDot = nil,
	contentTitle = nil,
	emptySearchLabel = nil,
	touchControlsFrame = nil,
	tabs = {},
	cards = {},
	sectionHeaders = {},
	statusLabels = {},
	refreshCallbacks = {},
}

--------------------------------------------------------------------------------
-- Helper Utilities
--------------------------------------------------------------------------------

local function trackConnection(conn)
	table.insert(connections, conn)
	return conn
end

local function clearCharacterConnections()
	for _, conn in ipairs(charConnections) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(charConnections)
end

local function trackCharConnection(conn)
	table.insert(charConnections, conn)
	return conn
end

local function tweenObject(instance, props, duration, style, direction)
	local info = TweenInfo.new(
		duration or 0.18,
		style or Enum.EasingStyle.Quad,
		direction or Enum.EasingDirection.Out
	)
	local tween = TweenService:Create(instance, info, props)
	tween:Play()
	return tween
end

local function addCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 10)
	corner.Parent = parent
	return corner
end

local function addStroke(parent, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or THEME.Border
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency or 0
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
	return stroke
end

local function addPadding(parent, top, bottom, left, right)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, top or 0)
	pad.PaddingBottom = UDim.new(0, bottom or top or 0)
	pad.PaddingLeft = UDim.new(0, left or top or 0)
	pad.PaddingRight = UDim.new(0, right or left or top or 0)
	pad.Parent = parent
	return pad
end

local function getViewportSize()
	local camera = Workspace.CurrentCamera
	if camera then
		return camera.ViewportSize
	end
	return Vector2.new(1280, 720)
end

local function clampPositionToScreen(x, y, objWidth, objHeight, margin)
	local vp = getViewportSize()
	local pad = margin or 8
	local maxX = math.max(pad, vp.X - objWidth - pad)
	local maxY = math.max(pad, vp.Y - objHeight - pad)
	return math.clamp(x, pad, maxX), math.clamp(y, pad, maxY)
end

local function updateResponsiveScale()
	if not uiRefs.uiScale then
		return
	end
	local vp = getViewportSize()
	local fitX = (vp.X - 36) / CONFIG.BaseWidth
	local fitY = (vp.Y - 48) / CONFIG.BaseHeight
	local autoScale = math.min(1, fitX, fitY)
	uiRefs.uiScale.Scale = math.clamp(autoScale * state.uiScaleMultiplier, 0.55, 1.25)
end

--------------------------------------------------------------------------------
-- Developer Movement & Map Inspection Logic
--------------------------------------------------------------------------------

local function destroyFlyMovers()
	if flyLinearVelocity then
		flyLinearVelocity:Destroy()
		flyLinearVelocity = nil
	end
	if flyAlignOrientation then
		flyAlignOrientation:Destroy()
		flyAlignOrientation = nil
	end
	if flyAttachment then
		flyAttachment:Destroy()
		flyAttachment = nil
	end
	flyVelocityCurrent = Vector3.zero
end

local function setupFlyMovers()
	destroyFlyMovers()
	if not currentRootPart or not currentRootPart.Parent then
		return
	end

	local att = Instance.new("Attachment")
	att.Name = "REZREO_FlightAttachment"
	att.Parent = currentRootPart
	flyAttachment = att

	local lv = Instance.new("LinearVelocity")
	lv.Name = "REZREO_FlightVelocity"
	lv.Attachment0 = att
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.MaxForce = math.huge
	lv.VectorVelocity = Vector3.zero
	lv.Parent = currentRootPart
	flyLinearVelocity = lv

	local ao = Instance.new("AlignOrientation")
	ao.Name = "REZREO_FlightOrientation"
	ao.Attachment0 = att
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.MaxTorque = math.huge
	ao.Responsiveness = 45
	ao.CFrame = currentRootPart.CFrame
	ao.Parent = currentRootPart
	flyAlignOrientation = ao
end

local function updateTouchControlsVisibility()
	if uiRefs.touchControlsFrame then
		uiRefs.touchControlsFrame.Visible = state.flyEnabled and UserInputService.TouchEnabled
	end
end

local function setFlyEnabled(enabled)
	state.flyEnabled = enabled

	if enabled then
		if currentHumanoid and currentRootPart then
			currentHumanoid.PlatformStand = true
			setupFlyMovers()
		end
	else
		state.touchFlyUp = false
		state.touchFlyDown = false
		destroyFlyMovers()
		if currentHumanoid and currentHumanoid.Parent then
			currentHumanoid.PlatformStand = false
			currentHumanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end

	updateTouchControlsVisibility()
	for _, cb in ipairs(uiRefs.refreshCallbacks) do
		cb()
	end
end

local function applyWalkSpeed()
	if not currentHumanoid or not currentHumanoid.Parent then
		return
	end
	applyingWalkSpeed = true
	if state.walkSpeedEnabled then
		currentHumanoid.WalkSpeed = state.customWalkSpeed
	else
		currentHumanoid.WalkSpeed = state.defaultWalkSpeed
	end
	applyingWalkSpeed = false
end

local function setWalkSpeedEnabled(enabled)
	state.walkSpeedEnabled = enabled
	applyWalkSpeed()
	for _, cb in ipairs(uiRefs.refreshCallbacks) do
		cb()
	end
end

local function setCustomWalkSpeed(value)
	state.customWalkSpeed = math.clamp(math.floor(value + 0.5), CONFIG.MinWalkSpeed, CONFIG.MaxWalkSpeed)
	if state.walkSpeedEnabled then
		applyWalkSpeed()
	end
	for _, cb in ipairs(uiRefs.refreshCallbacks) do
		cb()
	end
end

local function setFlySpeed(value)
	state.flySpeed = math.clamp(math.floor(value + 0.5), CONFIG.MinFlySpeed, CONFIG.MaxFlySpeed)
	for _, cb in ipairs(uiRefs.refreshCallbacks) do
		cb()
	end
end

local function bindCharacter(character)
	clearCharacterConnections()
	destroyFlyMovers()

	currentCharacter = character
	currentHumanoid = character:WaitForChild("Humanoid", 10)
	currentRootPart = character:WaitForChild("HumanoidRootPart", 10)

	if not currentHumanoid or not currentRootPart or state.destroyed then
		return
	end

	if not state.walkSpeedEnabled and currentHumanoid.WalkSpeed > 0 then
		state.defaultWalkSpeed = currentHumanoid.WalkSpeed
	end

	applyWalkSpeed()

	if state.flyEnabled then
		currentHumanoid.PlatformStand = true
		setupFlyMovers()
	end

	trackCharConnection(currentHumanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
		if state.destroyed or applyingWalkSpeed then
			return
		end
		if state.walkSpeedEnabled and currentHumanoid and currentHumanoid.WalkSpeed ~= state.customWalkSpeed then
			applyWalkSpeed()
		end
	end))

	trackCharConnection(currentHumanoid.Died:Connect(function()
		destroyFlyMovers()
	end))
end

-- Camera-relative flight step (supports PC keyboard & mobile thumbstick)
local function stepFlight(dt)
	if not state.flyEnabled then
		return
	end
	if not currentHumanoid or not currentRootPart or not currentRootPart.Parent then
		return
	end
	if not flyLinearVelocity or not flyAlignOrientation then
		setupFlyMovers()
		if not flyLinearVelocity or not flyAlignOrientation then
			return
		end
	end

	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end

	local camCF = camera.CFrame
	local forwardInput = 0
	local rightInput = 0
	local verticalInput = 0

	local isTyping = UserInputService:GetFocusedTextBox() ~= nil
	local usedKeyboardMove = false

	if not isTyping then
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then
			forwardInput += 1
			usedKeyboardMove = true
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then
			forwardInput -= 1
			usedKeyboardMove = true
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then
			rightInput += 1
			usedKeyboardMove = true
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then
			rightInput -= 1
			usedKeyboardMove = true
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			verticalInput += 1
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
			verticalInput -= 1
		end
	end

	-- Mobile joystick / gamepad analog fallback via Humanoid.MoveDirection
	if not usedKeyboardMove then
		local moveDir = currentHumanoid.MoveDirection
		if moveDir.Magnitude > 0.01 then
			local flatLook = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
			if flatLook.Magnitude > 0.001 then
				flatLook = flatLook.Unit
			else
				flatLook = Vector3.new(0, 0, -1)
			end

			local flatRight = Vector3.new(camCF.RightVector.X, 0, camCF.RightVector.Z)
			if flatRight.Magnitude > 0.001 then
				flatRight = flatRight.Unit
			else
				flatRight = Vector3.new(1, 0, 0)
			end

			forwardInput = math.clamp(moveDir:Dot(flatLook), -1, 1)
			rightInput = math.clamp(moveDir:Dot(flatRight), -1, 1)
		end
	end

	if state.touchFlyUp then
		verticalInput += 1
	end
	if state.touchFlyDown then
		verticalInput -= 1
	end
	verticalInput = math.clamp(verticalInput, -1, 1)

	local moveVector = (camCF.LookVector * forwardInput)
		+ (camCF.RightVector * rightInput)
		+ (Vector3.yAxis * verticalInput)

	if moveVector.Magnitude > 1 then
		moveVector = moveVector.Unit
	end

	local targetVelocity = moveVector * state.flySpeed
	local alpha = math.clamp(dt * 14, 0, 1)
	flyVelocityCurrent = flyVelocityCurrent:Lerp(targetVelocity, alpha)

	currentHumanoid.PlatformStand = true
	flyLinearVelocity.VectorVelocity = flyVelocityCurrent
	flyAlignOrientation.CFrame = camCF.Rotation
end

--------------------------------------------------------------------------------
-- Drag Utility (Supports Mouse & Touch + Tap/Drag Separation)
--------------------------------------------------------------------------------

local function makeDraggable(handle, target, onClickCallback)
	local dragging = false
	local activeInput = nil
	local dragStartPos = Vector2.zero
	local startOffset = Vector2.zero
	local movedBeyondThreshold = false

	trackConnection(handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = true
			activeInput = input
			dragStartPos = Vector2.new(input.Position.X, input.Position.Y)
			startOffset = Vector2.new(target.AbsolutePosition.X, target.AbsolutePosition.Y)
			movedBeyondThreshold = false

			-- Normalize AnchorPoint to top-left while dragging using offset
			target.AnchorPoint = Vector2.new(0, 0)
			target.Position = UDim2.fromOffset(startOffset.X, startOffset.Y)
		end
	end))

	trackConnection(UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end

		local isMatchingMouse = activeInput
			and activeInput.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseMovement
		local isMatchingTouch = input == activeInput
			and input.UserInputType == Enum.UserInputType.Touch

		if not isMatchingMouse and not isMatchingTouch then
			return
		end

		local currentPos = Vector2.new(input.Position.X, input.Position.Y)
		local delta = currentPos - dragStartPos

		if delta.Magnitude >= 8 then
			movedBeyondThreshold = true
		end

		local targetW = target.AbsoluteSize.X
		local targetH = target.AbsoluteSize.Y
		local clampedX, clampedY = clampPositionToScreen(
			startOffset.X + delta.X,
			startOffset.Y + delta.Y,
			targetW,
			targetH,
			6
		)
		target.Position = UDim2.fromOffset(clampedX, clampedY)
	end))

	trackConnection(UserInputService.InputEnded:Connect(function(input)
		if not dragging then
			return
		end
		if input == activeInput
			or (activeInput
				and activeInput.UserInputType == Enum.UserInputType.MouseButton1
				and input.UserInputType == Enum.UserInputType.MouseButton1)
		then
			dragging = false
			activeInput = nil
			if not movedBeyondThreshold and onClickCallback then
				onClickCallback()
			end
		end
	end))
end

--------------------------------------------------------------------------------
-- UI Construction
--------------------------------------------------------------------------------

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "REZREOHUB_StudioDebug"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui
uiRefs.screenGui = screenGui

-- Floating Toggle Button ("RZ")
local floatButton = Instance.new("TextButton")
floatButton.Name = "FloatingToggleRZ"
floatButton.Size = UDim2.fromOffset(52, 52)
floatButton.Position = UDim2.fromOffset(18, 74)
floatButton.BackgroundColor3 = THEME.WindowBg
floatButton.Text = ""
floatButton.AutoButtonColor = false
floatButton.ZIndex = 20
floatButton.Parent = screenGui
addCorner(floatButton, 14)
local floatStroke = addStroke(floatButton, THEME.Accent, 1.5, 0.25)
uiRefs.floatButton = floatButton

local floatGradient = Instance.new("UIGradient")
floatGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 36, 52)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 20, 30)),
})
floatGradient.Rotation = 135
floatGradient.Parent = floatButton

local floatLabel = Instance.new("TextLabel")
floatLabel.Name = "LogoText"
floatLabel.Size = UDim2.fromScale(1, 1)
floatLabel.BackgroundTransparency = 1
floatLabel.Font = Enum.Font.GothamBold
floatLabel.Text = "RZ"
floatLabel.TextColor3 = THEME.AccentSoft
floatLabel.TextSize = 19
floatLabel.ZIndex = 21
floatLabel.Parent = floatButton

local floatStatusDot = Instance.new("Frame")
floatStatusDot.Name = "StatusDot"
floatStatusDot.Size = UDim2.fromOffset(9, 9)
floatStatusDot.Position = UDim2.new(1, -12, 0, 5)
floatStatusDot.BackgroundColor3 = THEME.Success
floatStatusDot.BorderSizePixel = 0
floatStatusDot.ZIndex = 22
floatStatusDot.Parent = floatButton
addCorner(floatStatusDot, 99)
uiRefs.floatStatusDot = floatStatusDot

-- Main Hub Window
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainWindow"
mainFrame.Size = UDim2.fromOffset(CONFIG.BaseWidth, CONFIG.BaseHeight)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Position = UDim2.fromScale(0.5, 0.5)
mainFrame.BackgroundColor3 = THEME.WindowBg
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.ZIndex = 10
mainFrame.Parent = screenGui
addCorner(mainFrame, 14)
addStroke(mainFrame, THEME.Border, 1, 0.15)
uiRefs.mainFrame = mainFrame

local uiScale = Instance.new("UIScale")
uiScale.Scale = 1
uiScale.Parent = mainFrame
uiRefs.uiScale = uiScale
updateResponsiveScale()

-- Top Header Bar (Drag Handle)
local headerBar = Instance.new("Frame")
headerBar.Name = "HeaderBar"
headerBar.Size = UDim2.new(1, 0, 0, 46)
headerBar.BackgroundColor3 = THEME.WindowBg
headerBar.BorderSizePixel = 0
headerBar.ZIndex = 12
headerBar.Parent = mainFrame

local headerDivider = Instance.new("Frame")
headerDivider.Name = "Divider"
headerDivider.Size = UDim2.new(1, 0, 0, 1)
headerDivider.Position = UDim2.new(0, 0, 1, -1)
headerDivider.BackgroundColor3 = THEME.Divider
headerDivider.BorderSizePixel = 0
headerDivider.ZIndex = 13
headerDivider.Parent = headerBar

local headerIconBadge = Instance.new("Frame")
headerIconBadge.Name = "IconBadge"
headerIconBadge.Size = UDim2.fromOffset(28, 28)
headerIconBadge.Position = UDim2.new(0, 12, 0.5, -14)
headerIconBadge.BackgroundColor3 = THEME.AccentDark
headerIconBadge.BorderSizePixel = 0
headerIconBadge.ZIndex = 13
headerIconBadge.Parent = headerBar
addCorner(headerIconBadge, 8)
addStroke(headerIconBadge, THEME.Accent, 1, 0.45)

local headerIconText = Instance.new("TextLabel")
headerIconText.Size = UDim2.fromScale(1, 1)
headerIconText.BackgroundTransparency = 1
headerIconText.Font = Enum.Font.GothamBold
headerIconText.Text = "RZ"
headerIconText.TextColor3 = THEME.AccentSoft
headerIconText.TextSize = 12
headerIconText.ZIndex = 14
headerIconText.Parent = headerIconBadge

local headerTitle = Instance.new("TextLabel")
headerTitle.Name = "Title"
headerTitle.Size = UDim2.fromOffset(115, 24)
headerTitle.Position = UDim2.new(0, 48, 0.5, -12)
headerTitle.BackgroundTransparency = 1
headerTitle.Font = Enum.Font.GothamBold
headerTitle.Text = "REZREOHUB"
headerTitle.TextColor3 = THEME.TextPrimary
headerTitle.TextSize = 15
headerTitle.TextXAlignment = Enum.TextXAlignment.Left
headerTitle.ZIndex = 13
headerTitle.Parent = headerBar

local studioBadge = Instance.new("TextLabel")
studioBadge.Name = "StudioBadge"
studioBadge.Size = UDim2.fromOffset(102, 22)
studioBadge.Position = UDim2.new(0, 162, 0.5, -11)
studioBadge.BackgroundColor3 = THEME.AccentDark
studioBadge.Font = Enum.Font.GothamMedium
studioBadge.Text = "[ Studio Debug ]"
studioBadge.TextColor3 = THEME.AccentSoft
studioBadge.TextSize = 11
studioBadge.ZIndex = 13
studioBadge.Parent = headerBar
addCorner(studioBadge, 6)
addStroke(studioBadge, THEME.Accent, 1, 0.65)

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Name = "MinimizeButton"
minimizeBtn.Size = UDim2.fromOffset(28, 28)
minimizeBtn.Position = UDim2.new(1, -40, 0.5, -14)
minimizeBtn.BackgroundColor3 = THEME.CardBg
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.Text = "—"
minimizeBtn.TextColor3 = THEME.TextSecondary
minimizeBtn.TextSize = 13
minimizeBtn.AutoButtonColor = false
minimizeBtn.ZIndex = 13
minimizeBtn.Parent = headerBar
addCorner(minimizeBtn, 8)
addStroke(minimizeBtn, THEME.Divider, 1, 0.2)

-- Body Area (Left Sidebar + Right Content)
local bodyFrame = Instance.new("Frame")
bodyFrame.Name = "Body"
bodyFrame.Size = UDim2.new(1, 0, 1, -46)
bodyFrame.Position = UDim2.fromOffset(0, 46)
bodyFrame.BackgroundTransparency = 1
bodyFrame.ZIndex = 11
bodyFrame.Parent = mainFrame

-- Left Sidebar
local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, 164, 1, 0)
sidebar.BackgroundColor3 = THEME.SidebarBg
sidebar.BorderSizePixel = 0
sidebar.ZIndex = 11
sidebar.Parent = bodyFrame

local sidebarDivider = Instance.new("Frame")
sidebarDivider.Name = "RightDivider"
sidebarDivider.Size = UDim2.new(0, 1, 1, 0)
sidebarDivider.Position = UDim2.new(1, -1, 0, 0)
sidebarDivider.BackgroundColor3 = THEME.Divider
sidebarDivider.BorderSizePixel = 0
sidebarDivider.ZIndex = 12
sidebarDivider.Parent = sidebar

-- Search Bar in Sidebar
local searchContainer = Instance.new("Frame")
searchContainer.Name = "SearchContainer"
searchContainer.Size = UDim2.new(1, -20, 0, 34)
searchContainer.Position = UDim2.fromOffset(10, 12)
searchContainer.BackgroundColor3 = THEME.InputBg
searchContainer.BorderSizePixel = 0
searchContainer.ZIndex = 12
searchContainer.Parent = sidebar
addCorner(searchContainer, 9)
addStroke(searchContainer, THEME.Divider, 1, 0.25)

local searchIconWrap = Instance.new("Frame")
searchIconWrap.Name = "SearchIcon"
searchIconWrap.Size = UDim2.fromOffset(26, 34)
searchIconWrap.BackgroundTransparency = 1
searchIconWrap.ZIndex = 13
searchIconWrap.Parent = searchContainer

local searchGlass = Instance.new("Frame")
searchGlass.Size = UDim2.fromOffset(10, 10)
searchGlass.Position = UDim2.fromOffset(8, 10)
searchGlass.BackgroundTransparency = 1
searchGlass.ZIndex = 14
searchGlass.Parent = searchIconWrap
addCorner(searchGlass, 99)
addStroke(searchGlass, THEME.TextMuted, 1.5, 0)

local searchHandle = Instance.new("Frame")
searchHandle.Size = UDim2.fromOffset(5, 2)
searchHandle.Position = UDim2.fromOffset(16, 19)
searchHandle.Rotation = 45
searchHandle.BackgroundColor3 = THEME.TextMuted
searchHandle.BorderSizePixel = 0
searchHandle.ZIndex = 14
searchHandle.Parent = searchIconWrap
addCorner(searchHandle, 1)

local searchBox = Instance.new("TextBox")
searchBox.Name = "SearchBox"
searchBox.Size = UDim2.new(1, -30, 1, 0)
searchBox.Position = UDim2.fromOffset(26, 0)
searchBox.BackgroundTransparency = 1
searchBox.Font = Enum.Font.Gotham
searchBox.PlaceholderText = "Search..."
searchBox.PlaceholderColor3 = THEME.TextMuted
searchBox.Text = ""
searchBox.TextColor3 = THEME.TextPrimary
searchBox.TextSize = 13
searchBox.TextXAlignment = Enum.TextXAlignment.Left
searchBox.ClearTextOnFocus = false
searchBox.ZIndex = 13
searchBox.Parent = searchContainer

-- Sidebar Tab List
local tabListFrame = Instance.new("ScrollingFrame")
tabListFrame.Name = "TabList"
tabListFrame.Size = UDim2.new(1, -16, 1, -60)
tabListFrame.Position = UDim2.fromOffset(8, 56)
tabListFrame.BackgroundTransparency = 1
tabListFrame.BorderSizePixel = 0
tabListFrame.ScrollBarThickness = 2
tabListFrame.ScrollBarImageColor3 = THEME.Divider
tabListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
tabListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
tabListFrame.ZIndex = 12
tabListFrame.Parent = sidebar

local tabListLayout = Instance.new("UIListLayout")
tabListLayout.FillDirection = Enum.FillDirection.Vertical
tabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabListLayout.Padding = UDim.new(0, 6)
tabListLayout.Parent = tabListFrame

-- Right Content Panel
local contentArea = Instance.new("Frame")
contentArea.Name = "ContentArea"
contentArea.Size = UDim2.new(1, -164, 1, 0)
contentArea.Position = UDim2.fromOffset(164, 0)
contentArea.BackgroundTransparency = 1
contentArea.ZIndex = 11
contentArea.Parent = bodyFrame

local contentTitle = Instance.new("TextLabel")
contentTitle.Name = "ContentTitle"
contentTitle.Size = UDim2.new(1, -28, 0, 28)
contentTitle.Position = UDim2.fromOffset(16, 12)
contentTitle.BackgroundTransparency = 1
contentTitle.Font = Enum.Font.GothamBold
contentTitle.Text = "Map Flight & Movement"
contentTitle.TextColor3 = THEME.TextPrimary
contentTitle.TextSize = 18
contentTitle.TextXAlignment = Enum.TextXAlignment.Left
contentTitle.ZIndex = 12
contentTitle.Parent = contentArea
uiRefs.contentTitle = contentTitle

local cardsScroll = Instance.new("ScrollingFrame")
cardsScroll.Name = "CardsScroll"
cardsScroll.Size = UDim2.new(1, -20, 1, -50)
cardsScroll.Position = UDim2.fromOffset(10, 44)
cardsScroll.BackgroundTransparency = 1
cardsScroll.BorderSizePixel = 0
cardsScroll.ScrollBarThickness = 3
cardsScroll.ScrollBarImageColor3 = THEME.Border
cardsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
cardsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
cardsScroll.ZIndex = 12
cardsScroll.Parent = contentArea
addPadding(cardsScroll, 2, 12, 6, 8)

local cardsLayout = Instance.new("UIListLayout")
cardsLayout.FillDirection = Enum.FillDirection.Vertical
cardsLayout.SortOrder = Enum.SortOrder.LayoutOrder
cardsLayout.Padding = UDim.new(0, 8)
cardsLayout.Parent = cardsScroll

local emptySearchLabel = Instance.new("TextLabel")
emptySearchLabel.Name = "EmptySearch"
emptySearchLabel.Size = UDim2.new(1, 0, 0, 48)
emptySearchLabel.BackgroundTransparency = 1
emptySearchLabel.Font = Enum.Font.GothamMedium
emptySearchLabel.Text = "No matching debug controls found."
emptySearchLabel.TextColor3 = THEME.TextMuted
emptySearchLabel.TextSize = 13
emptySearchLabel.Visible = false
emptySearchLabel.LayoutOrder = 999
emptySearchLabel.ZIndex = 13
emptySearchLabel.Parent = cardsScroll
uiRefs.emptySearchLabel = emptySearchLabel

-- Optional Mobile Touch Vertical Flight Buttons (Only visible on Touch devices while Flying)
local touchControlsFrame = Instance.new("Frame")
touchControlsFrame.Name = "MobileFlightVertical"
touchControlsFrame.Size = UDim2.fromOffset(54, 118)
touchControlsFrame.Position = UDim2.new(1, -72, 0.5, -59)
touchControlsFrame.BackgroundTransparency = 1
touchControlsFrame.Visible = false
touchControlsFrame.ZIndex = 18
touchControlsFrame.Parent = screenGui
uiRefs.touchControlsFrame = touchControlsFrame

local function createTouchFlyBtn(name, text, yOffset, onStateChange)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.fromOffset(52, 52)
	btn.Position = UDim2.fromOffset(0, yOffset)
	btn.BackgroundColor3 = THEME.WindowBg
	btn.BackgroundTransparency = 0.15
	btn.Font = Enum.Font.GothamBold
	btn.Text = text
	btn.TextColor3 = THEME.AccentSoft
	btn.TextSize = 15
	btn.AutoButtonColor = false
	btn.ZIndex = 19
	btn.Parent = touchControlsFrame
	addCorner(btn, 14)
	addStroke(btn, THEME.Accent, 1.5, 0.35)

	trackConnection(btn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1
		then
			onStateChange(true)
			tweenObject(btn, { BackgroundColor3 = THEME.AccentDark }, 0.1)
		end
	end))

	trackConnection(btn.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1
		then
			onStateChange(false)
			tweenObject(btn, { BackgroundColor3 = THEME.WindowBg }, 0.1)
		end
	end))

	return btn
end

createTouchFlyBtn("AscendBtn", "UP", 0, function(pressed)
	state.touchFlyUp = pressed
end)
createTouchFlyBtn("DescendBtn", "DN", 64, function(pressed)
	state.touchFlyDown = pressed
end)

--------------------------------------------------------------------------------
-- Reusable UI Component Builders
--------------------------------------------------------------------------------

local nextLayoutOrder = 1
local function takeOrder()
	local current = nextLayoutOrder
	nextLayoutOrder += 1
	return current
end

local function createSectionHeader(tabId, labelText)
	local row = Instance.new("Frame")
	row.Name = "Section_" .. labelText
	row.Size = UDim2.new(1, 0, 0, 22)
	row.BackgroundTransparency = 1
	row.LayoutOrder = takeOrder()
	row.ZIndex = 13
	row.Parent = cardsScroll

	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(7, 7)
	dot.Position = UDim2.new(0, 2, 0.5, -3)
	dot.BackgroundColor3 = THEME.Accent
	dot.BorderSizePixel = 0
	dot.ZIndex = 14
	dot.Parent = row
	addCorner(dot, 99)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -18, 1, 0)
	label.Position = UDim2.fromOffset(15, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.Text = labelText
	label.TextColor3 = THEME.TextSecondary
	label.TextSize = 12
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.ZIndex = 14
	label.Parent = row

	table.insert(uiRefs.sectionHeaders, {
		tabId = tabId,
		frame = row,
	})
	return row
end

local function createBaseCard(tabId, titleText, subtitleText, keywords, height, rightReserve)
	local card = Instance.new("Frame")
	card.Name = "Card_" .. titleText
	card.Size = UDim2.new(1, 0, 0, height or 62)
	card.BackgroundColor3 = THEME.CardBg
	card.BorderSizePixel = 0
	card.LayoutOrder = takeOrder()
	card.ZIndex = 13
	card.Parent = cardsScroll
	addCorner(card, 11)
	addStroke(card, THEME.Divider, 1, 0.25)

	local reserve = rightReserve or 135
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, -(reserve + 14), 0, 20)
	title.Position = UDim2.fromOffset(14, 11)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.Text = titleText
	title.TextColor3 = THEME.TextPrimary
	title.TextSize = 14
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.ZIndex = 14
	title.Parent = card

	local subtitle = Instance.new("TextLabel")
	subtitle.Name = "Subtitle"
	subtitle.Size = UDim2.new(1, -(reserve + 14), 0, 18)
	subtitle.Position = UDim2.fromOffset(14, 33)
	subtitle.BackgroundTransparency = 1
	subtitle.Font = Enum.Font.Gotham
	subtitle.Text = subtitleText
	subtitle.TextColor3 = THEME.TextSecondary
	subtitle.TextSize = 11
	subtitle.TextXAlignment = Enum.TextXAlignment.Left
	subtitle.TextTruncate = Enum.TextTruncate.AtEnd
	subtitle.ZIndex = 14
	subtitle.Parent = card

	local searchBlob = string.lower(titleText .. " " .. subtitleText .. " " .. (keywords or ""))
	table.insert(uiRefs.cards, {
		tabId = tabId,
		frame = card,
		searchText = searchBlob,
	})

	return card, title, subtitle
end

local function createToggleCard(tabId, titleText, subtitleText, keywords, getValue, onToggle)
	local card = createBaseCard(tabId, titleText, subtitleText, keywords, 62, 74)

	local switchTrack = Instance.new("TextButton")
	switchTrack.Name = "ToggleSwitch"
	switchTrack.Size = UDim2.fromOffset(48, 26)
	switchTrack.Position = UDim2.new(1, -62, 0.5, -13)
	switchTrack.BackgroundColor3 = THEME.ToggleOff
	switchTrack.Text = ""
	switchTrack.AutoButtonColor = false
	switchTrack.ZIndex = 14
	switchTrack.Parent = card
	addCorner(switchTrack, 99)

	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.Size = UDim2.fromOffset(20, 20)
	knob.Position = UDim2.fromOffset(3, 3)
	knob.BackgroundColor3 = THEME.Knob
	knob.BorderSizePixel = 0
	knob.ZIndex = 15
	knob.Parent = switchTrack
	addCorner(knob, 99)

	local function refreshVisual(instant)
		local isOn = getValue()
		local targetColor = isOn and THEME.Accent or THEME.ToggleOff
		local targetPos = isOn and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3)
		if instant then
			switchTrack.BackgroundColor3 = targetColor
			knob.Position = targetPos
		else
			tweenObject(switchTrack, { BackgroundColor3 = targetColor }, 0.16)
			tweenObject(knob, { Position = targetPos }, 0.16)
		end
	end

	trackConnection(switchTrack.MouseButton1Click:Connect(function()
		onToggle(not getValue())
		refreshVisual(false)
	end))

	table.insert(uiRefs.refreshCallbacks, function()
		refreshVisual(false)
	end)
	refreshVisual(true)

	return card
end

local function createStepperCard(tabId, titleText, subtitleText, keywords, getValue, step, minVal, maxVal, unitSuffix, onChange)
	local card = createBaseCard(tabId, titleText, subtitleText, keywords, 64, 146)

	local controlHolder = Instance.new("Frame")
	controlHolder.Name = "StepperControls"
	controlHolder.Size = UDim2.fromOffset(122, 30)
	controlHolder.Position = UDim2.new(1, -134, 0.5, -15)
	controlHolder.BackgroundTransparency = 1
	controlHolder.ZIndex = 14
	controlHolder.Parent = card

	local minusBtn = Instance.new("TextButton")
	minusBtn.Name = "Minus"
	minusBtn.Size = UDim2.fromOffset(30, 30)
	minusBtn.Position = UDim2.fromOffset(0, 0)
	minusBtn.BackgroundColor3 = THEME.InputBg
	minusBtn.Font = Enum.Font.GothamBold
	minusBtn.Text = "-"
	minusBtn.TextColor3 = THEME.TextPrimary
	minusBtn.TextSize = 16
	minusBtn.AutoButtonColor = false
	minusBtn.ZIndex = 15
	minusBtn.Parent = controlHolder
	addCorner(minusBtn, 8)
	addStroke(minusBtn, THEME.Border, 1, 0.3)

	local valueLabel = Instance.new("TextLabel")
	valueLabel.Name = "ValueLabel"
	valueLabel.Size = UDim2.fromOffset(54, 30)
	valueLabel.Position = UDim2.fromOffset(34, 0)
	valueLabel.BackgroundColor3 = THEME.WindowBg
	valueLabel.Font = Enum.Font.GothamBold
	valueLabel.Text = tostring(getValue()) .. (unitSuffix or "")
	valueLabel.TextColor3 = THEME.AccentSoft
	valueLabel.TextSize = 13
	valueLabel.ZIndex = 15
	valueLabel.Parent = controlHolder
	addCorner(valueLabel, 8)
	addStroke(valueLabel, THEME.Divider, 1, 0.3)

	local plusBtn = Instance.new("TextButton")
	plusBtn.Name = "Plus"
	plusBtn.Size = UDim2.fromOffset(30, 30)
	plusBtn.Position = UDim2.fromOffset(92, 0)
	plusBtn.BackgroundColor3 = THEME.InputBg
	plusBtn.Font = Enum.Font.GothamBold
	plusBtn.Text = "+"
	plusBtn.TextColor3 = THEME.TextPrimary
	plusBtn.TextSize = 16
	plusBtn.AutoButtonColor = false
	plusBtn.ZIndex = 15
	plusBtn.Parent = controlHolder
	addCorner(plusBtn, 8)
	addStroke(plusBtn, THEME.Border, 1, 0.3)

	local function refreshValue()
		valueLabel.Text = tostring(getValue()) .. (unitSuffix or "")
	end

	local function pulseButton(btn)
		tweenObject(btn, { BackgroundColor3 = THEME.AccentDark }, 0.08)
		task.delay(0.1, function()
			if btn and btn.Parent then
				tweenObject(btn, { BackgroundColor3 = THEME.InputBg }, 0.14)
			end
		end)
	end

	trackConnection(minusBtn.MouseButton1Click:Connect(function()
		pulseButton(minusBtn)
		local nextVal = math.clamp(getValue() - step, minVal, maxVal)
		onChange(nextVal)
		refreshValue()
	end))

	trackConnection(plusBtn.MouseButton1Click:Connect(function()
		pulseButton(plusBtn)
		local nextVal = math.clamp(getValue() + step, minVal, maxVal)
		onChange(nextVal)
		refreshValue()
	end))

	table.insert(uiRefs.refreshCallbacks, refreshValue)
	return card
end

local function createActionCard(tabId, titleText, subtitleText, keywords, buttonText, buttonColor, onClick)
	local card = createBaseCard(tabId, titleText, subtitleText, keywords, 60, 122)

	local actionBtn = Instance.new("TextButton")
	actionBtn.Name = "ActionButton"
	actionBtn.Size = UDim2.fromOffset(96, 30)
	actionBtn.Position = UDim2.new(1, -110, 0.5, -15)
	actionBtn.BackgroundColor3 = buttonColor or THEME.AccentDark
	actionBtn.Font = Enum.Font.GothamBold
	actionBtn.Text = buttonText
	actionBtn.TextColor3 = THEME.TextPrimary
	actionBtn.TextSize = 12
	actionBtn.AutoButtonColor = false
	actionBtn.ZIndex = 15
	actionBtn.Parent = card
	addCorner(actionBtn, 8)
	addStroke(actionBtn, buttonColor or THEME.Accent, 1, 0.4)

	trackConnection(actionBtn.MouseButton1Click:Connect(function()
		onClick()
	end))

	return card
end

local function createInfoCard(tabId, titleText, initialValue, keywords)
	local card, _, subtitle = createBaseCard(tabId, titleText, initialValue, keywords, 56, 14)
	return card, subtitle
end

--------------------------------------------------------------------------------
-- Sidebar Tabs & Content Visibility / Search
--------------------------------------------------------------------------------

local TAB_META = {
	{ id = "Movement", label = "Map Flight", icon = "FL", title = "Map Flight & Movement" },
	{ id = "Diagnostics", label = "Diagnostics", icon = "ST", title = "Studio Diagnostics" },
	{ id = "Settings", label = "Settings", icon = "CF", title = "Debug UI Settings" },
}

local function updateContentVisibility()
	local query = string.lower(state.searchQuery or "")
	local isSearching = query ~= ""

	if isSearching then
		uiRefs.contentTitle.Text = 'Search: "' .. state.searchQuery .. '"'
	else
		for _, meta in ipairs(TAB_META) do
			if meta.id == state.activeTab then
				uiRefs.contentTitle.Text = meta.title
				break
			end
		end
	end

	for _, header in ipairs(uiRefs.sectionHeaders) do
		header.frame.Visible = (not isSearching) and (header.tabId == state.activeTab)
	end

	local visibleCount = 0
	for _, cardData in ipairs(uiRefs.cards) do
		local shouldShow
		if isSearching then
			shouldShow = string.find(cardData.searchText, query, 1, true) ~= nil
		else
			shouldShow = cardData.tabId == state.activeTab
		end
		cardData.frame.Visible = shouldShow
		if shouldShow then
			visibleCount += 1
		end
	end

	uiRefs.emptySearchLabel.Visible = isSearching and visibleCount == 0
end

local function selectTab(tabId)
	state.activeTab = tabId
	if searchBox.Text ~= "" then
		searchBox.Text = ""
		state.searchQuery = ""
	end

	for id, tabObj in pairs(uiRefs.tabs) do
		local active = (id == tabId)
		tweenObject(tabObj.button, {
			BackgroundColor3 = active and THEME.AccentDark or THEME.SidebarBg,
			BackgroundTransparency = active and 0 or 1,
		}, 0.15)
		tweenObject(tabObj.stroke, {
			Transparency = active and 0.35 or 1,
		}, 0.15)
		tabObj.label.TextColor3 = active and THEME.TextPrimary or THEME.TextSecondary
		tabObj.iconBg.BackgroundColor3 = active and THEME.Accent or THEME.InputBg
		tabObj.iconText.TextColor3 = active and THEME.TextPrimary or THEME.AccentSoft
	end

	updateContentVisibility()
end

for index, meta in ipairs(TAB_META) do
	local tabBtn = Instance.new("TextButton")
	tabBtn.Name = "Tab_" .. meta.id
	tabBtn.Size = UDim2.new(1, 0, 0, 38)
	tabBtn.BackgroundColor3 = THEME.SidebarBg
	tabBtn.BackgroundTransparency = 1
	tabBtn.Text = ""
	tabBtn.AutoButtonColor = false
	tabBtn.LayoutOrder = index
	tabBtn.ZIndex = 13
	tabBtn.Parent = tabListFrame
	addCorner(tabBtn, 10)
	local tabStroke = addStroke(tabBtn, THEME.Accent, 1, 1)

	local iconBg = Instance.new("Frame")
	iconBg.Size = UDim2.fromOffset(24, 24)
	iconBg.Position = UDim2.new(0, 8, 0.5, -12)
	iconBg.BackgroundColor3 = THEME.InputBg
	iconBg.BorderSizePixel = 0
	iconBg.ZIndex = 14
	iconBg.Parent = tabBtn
	addCorner(iconBg, 7)

	local iconText = Instance.new("TextLabel")
	iconText.Size = UDim2.fromScale(1, 1)
	iconText.BackgroundTransparency = 1
	iconText.Font = Enum.Font.GothamBold
	iconText.Text = meta.icon
	iconText.TextColor3 = THEME.AccentSoft
	iconText.TextSize = 10
	iconText.ZIndex = 15
	iconText.Parent = iconBg

	local tabLabel = Instance.new("TextLabel")
	tabLabel.Size = UDim2.new(1, -44, 1, 0)
	tabLabel.Position = UDim2.fromOffset(40, 0)
	tabLabel.BackgroundTransparency = 1
	tabLabel.Font = Enum.Font.GothamMedium
	tabLabel.Text = meta.label
	tabLabel.TextColor3 = THEME.TextSecondary
	tabLabel.TextSize = 13
	tabLabel.TextXAlignment = Enum.TextXAlignment.Left
	tabLabel.ZIndex = 14
	tabLabel.Parent = tabBtn

	uiRefs.tabs[meta.id] = {
		button = tabBtn,
		stroke = tabStroke,
		iconBg = iconBg,
		iconText = iconText,
		label = tabLabel,
	}

	trackConnection(tabBtn.MouseButton1Click:Connect(function()
		selectTab(meta.id)
	end))
end

--------------------------------------------------------------------------------
-- Build Feature Cards
--------------------------------------------------------------------------------

-- Tab 1: Movement (Map Flight & WalkSpeed)
createSectionHeader("Movement", "Map Inspection Flight")

createToggleCard(
	"Movement",
	"Flight Mode (บินตรวจแมพ)",
	"Camera-relative flight (WASD/Joystick, Space Up, LCtrl Down)",
	"fly flight บิน กล้อง map inspect camera",
	function()
		return state.flyEnabled
	end,
	function(enabled)
		setFlyEnabled(enabled)
	end
)

createStepperCard(
	"Movement",
	"Flight Speed (ความเร็วการบิน)",
	"Adjust inspection flight speed in studs/sec",
	"fly speed ความเร็ว บิน studs",
	function()
		return state.flySpeed
	end,
	CONFIG.FlySpeedStep,
	CONFIG.MinFlySpeed,
	CONFIG.MaxFlySpeed,
	"",
	function(newSpeed)
		setFlySpeed(newSpeed)
	end
)

createSectionHeader("Movement", "Character Movement Testing")

createToggleCard(
	"Movement",
	"Custom WalkSpeed (ปรับความเร็ววิ่ง)",
	"Override Humanoid.WalkSpeed for map pacing tests",
	"walkspeed speed วิ่ง เดิน movement",
	function()
		return state.walkSpeedEnabled
	end,
	function(enabled)
		setWalkSpeedEnabled(enabled)
	end
)

createStepperCard(
	"Movement",
	"WalkSpeed Value (ค่าความเร็ววิ่ง)",
	"Default Roblox WalkSpeed is 16 studs/sec",
	"walkspeed value ความเร็ว วิ่ง 16",
	function()
		return state.customWalkSpeed
	end,
	CONFIG.WalkSpeedStep,
	CONFIG.MinWalkSpeed,
	CONFIG.MaxWalkSpeed,
	"",
	function(newSpeed)
		setCustomWalkSpeed(newSpeed)
	end
)

createActionCard(
	"Movement",
	"Reset Movement Defaults",
	"Disable Flight Mode and restore default WalkSpeed (16)",
	"reset default คืนค่า บิน วิ่ง",
	"Reset",
	THEME.AccentDark,
	function()
		setFlyEnabled(false)
		setFlySpeed(CONFIG.DefaultFlySpeed)
		setCustomWalkSpeed(CONFIG.DefaultWalkSpeed)
		setWalkSpeedEnabled(false)
	end
)

-- Tab 2: Diagnostics
createSectionHeader("Diagnostics", "Live Studio Telemetry")

local _, envSubtitle = createInfoCard(
	"Diagnostics",
	"Environment & Input Mode",
	"Roblox Studio | Detecting input...",
	"studio environment input pc mobile device"
)
uiRefs.statusLabels.environment = envSubtitle

local _, stateSubtitle = createInfoCard(
	"Diagnostics",
	"Active Debug States",
	"Flight: OFF | WalkSpeed: Default (16)",
	"status flight walkspeed สถานะ"
)
uiRefs.statusLabels.debugState = stateSubtitle

local _, posSubtitle = createInfoCard(
	"Diagnostics",
	"Character Coordinates (HumanoidRootPart)",
	"X: 0.0  Y: 0.0  Z: 0.0",
	"position coordinates พิกัด xyz position"
)
uiRefs.statusLabels.position = posSubtitle

local _, fpsSubtitle = createInfoCard(
	"Diagnostics",
	"Client Frame Rate",
	"FPS: --",
	"fps performance frame rate เฟรมเรต"
)
uiRefs.statusLabels.fps = fpsSubtitle

-- Tab 3: Settings
createSectionHeader("Settings", "Interface & Controls")

createStepperCard(
	"Settings",
	"UI Scale (%)",
	"Scale window size for desktop or mobile emulator screens",
	"scale size ui ขนาด หน้าต่าง",
	function()
		return math.floor(state.uiScaleMultiplier * 100 + 0.5)
	end,
	10,
	70,
	120,
	"%",
	function(percent)
		state.uiScaleMultiplier = percent / 100
		updateResponsiveScale()
	end
)

createActionCard(
	"Settings",
	"Center Main Window",
	"Reset main window position to screen center",
	"center window reset position ตำแหน่ง",
	"Center",
	THEME.AccentDark,
	function()
		mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		mainFrame.Position = UDim2.fromScale(0.5, 0.5)
	end
)

createInfoCard(
	"Settings",
	"Keyboard Shortcuts (PC)",
	"RightShift: Toggle UI | Space: Ascend | LeftControl: Descend",
	"keybind shortcut คีย์ลัด space control rightshift"
)

createActionCard(
	"Settings",
	"Close & Unload Debug UI",
	"Cleanly disable all debug states and remove REZREOHUB",
	"destroy unload close exit ปิด ลบ",
	"Unload",
	THEME.Danger,
	function()
		screenGui:Destroy()
	end
)

--------------------------------------------------------------------------------
-- Window Open / Close & Interactions
--------------------------------------------------------------------------------

local function setWindowOpen(open)
	state.isOpen = open
	mainFrame.Visible = open
	floatStatusDot.BackgroundColor3 = open and THEME.Success or THEME.TextMuted
	tweenObject(floatStroke, {
		Transparency = open and 0.15 or 0.55,
	}, 0.15)
end

makeDraggable(floatButton, floatButton, function()
	setWindowOpen(not state.isOpen)
end)

makeDraggable(headerBar, mainFrame, nil)

trackConnection(minimizeBtn.MouseButton1Click:Connect(function()
	setWindowOpen(false)
end))

trackConnection(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	state.searchQuery = searchBox.Text
	updateContentVisibility()
end))

trackConnection(UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or UserInputService:GetFocusedTextBox() then
		return
	end
	if input.KeyCode == CONFIG.ToggleKey then
		setWindowOpen(not state.isOpen)
	end
end))

--------------------------------------------------------------------------------
-- Runtime Loops & Cleanup
--------------------------------------------------------------------------------

local fpsAccumTime = 0
local fpsFrames = 0

trackConnection(RunService.RenderStepped:Connect(function(dt)
	if state.destroyed then
		return
	end

	stepFlight(dt)

	-- Update diagnostics roughly 4 times per second
	fpsAccumTime += dt
	fpsFrames += 1
	if fpsAccumTime >= 0.25 then
		local fps = math.floor((fpsFrames / fpsAccumTime) + 0.5)
		fpsAccumTime = 0
		fpsFrames = 0

		if uiRefs.statusLabels.fps then
			uiRefs.statusLabels.fps.Text = string.format("FPS: %d", fps)
		end

		if uiRefs.statusLabels.environment then
			local mode = UserInputService.TouchEnabled and "Touch / Mobile" or "Desktop / PC"
			uiRefs.statusLabels.environment.Text = "Roblox Studio  |  " .. mode
		end

		if uiRefs.statusLabels.debugState then
			local flyText = state.flyEnabled
				and string.format("ON (%d)", state.flySpeed)
				or "OFF"
			local speedText = state.walkSpeedEnabled
				and string.format("Custom (%d)", state.customWalkSpeed)
				or string.format("Default (%d)", state.defaultWalkSpeed)
			uiRefs.statusLabels.debugState.Text = string.format("Flight: %s  |  WalkSpeed: %s", flyText, speedText)
		end

		if uiRefs.statusLabels.position then
			if currentRootPart and currentRootPart.Parent then
				local p = currentRootPart.Position
				uiRefs.statusLabels.position.Text = string.format("X: %.1f   Y: %.1f   Z: %.1f", p.X, p.Y, p.Z)
			else
				uiRefs.statusLabels.position.Text = "Waiting for character..."
			end
		end
	end
end))

-- Keep responsive scaling updated when Studio viewport resizes
local function hookCameraViewport(camera)
	if not camera then
		return
	end
	trackConnection(camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale))
end

hookCameraViewport(Workspace.CurrentCamera)
trackConnection(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	hookCameraViewport(Workspace.CurrentCamera)
	updateResponsiveScale()
end))

-- Character binding
if localPlayer.Character then
	task.spawn(bindCharacter, localPlayer.Character)
end
trackConnection(localPlayer.CharacterAdded:Connect(bindCharacter))

-- Full cleanup on GUI destruction
screenGui.Destroying:Connect(function()
	if state.destroyed then
		return
	end
	state.destroyed = true

	if state.flyEnabled then
		state.flyEnabled = false
		destroyFlyMovers()
		if currentHumanoid and currentHumanoid.Parent then
			currentHumanoid.PlatformStand = false
		end
	end

	if state.walkSpeedEnabled and currentHumanoid and currentHumanoid.Parent then
		applyingWalkSpeed = true
		currentHumanoid.WalkSpeed = state.defaultWalkSpeed
		applyingWalkSpeed = false
	end

	clearCharacterConnections()
	for _, conn in ipairs(connections) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(connections)
end)

-- Initial state
selectTab("Movement")
setWindowOpen(true)
