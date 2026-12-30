-- REZREOHUB : Player Teleport System (Config + Events + UI)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")

-- ================= 1. TELEPORT CONFIG =================
local TeleportConfig = {
	OFFSET = CFrame.new(0, 0.5, 3.5), -- วาร์ปไปด้านหลังเป้าหมาย 3.5 studs กันตัวซ้อน
	COOLDOWN = 0.25,                  -- คูลดาวน์กันกดรัว (วินาที)
	RESET_VELOCITY = true,            -- ล้างแรงเหวี่ยงตอนวาร์ปกันกระเด็น
	FOLLOW_RATE = 0.05,               -- ความถี่ตอนเปิดโหมดวาร์ปติดตัว (วินาที)
	SAVE_LAST_POS = true,             -- เซฟจุดเดิมก่อนวาร์ปไว้ให้กดกลับได้
}

-- ================= 2. TELEPORT EVENTS (รองรับสคริปต์อื่นมาดักฟัง) =================
local function newSignal()
	local ev = Instance.new("BindableEvent")
	return {
		Fire = function(_, ...) ev:Fire(...) end,
		Connect = function(_, fn) return ev.Event:Connect(fn) end,
		Once = function(_, fn) return ev.Event:Once(fn) end,
		Destroy = function(_) ev:Destroy() end,
	}
end

local TeleportService = {
	Config = TeleportConfig,
	Events = {
		BeforeTeleport = newSignal(),   -- ยิงก่อนวาร์ป (targetPlayer, destCFrame)
		OnTeleport = newSignal(),       -- ยิงหลังวาร์ปสำเร็จ (targetPlayer, destCFrame)
		OnTeleportFailed = newSignal(), -- ยิงเมื่อวาร์ปไม่สำเร็จ (reason)
		OnTargetChanged = newSignal(),  -- ยิงเมื่อเปลี่ยนเป้าหมาย (targetPlayer)
	},
	State = {
		selectedPlayer = nil,
		following = false,
		lastCFrame = nil,
		lastTpAt = 0,
	}
}

-- เปิดให้สคริปต์อื่นเรียกใช้หรือดักฟัง Event ได้ผ่าน _G.REZREOHUB_TP
_G.REZREOHUB_TP = TeleportService

-- ================= 3. CORE TELEPORT LOGIC =================
local function getRoot(plr)
	local char = plr and plr.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

function TeleportService:SetTarget(plr)
	if self.State.selectedPlayer ~= plr then
		self.State.selectedPlayer = plr
		self.Events.OnTargetChanged:Fire(plr)
	end
end

function TeleportService:TeleportTo(targetPlr)
	if os.clock() - self.State.lastTpAt < self.Config.COOLDOWN then
		return false, "Cooldown"
	end

	local myRoot = getRoot(LP)
	if not myRoot then
		self.Events.OnTeleportFailed:Fire("ไม่พบตัวละครของคุณ")
		return false, "NoLocalRoot"
	end

	local targetRoot = getRoot(targetPlr)
	if not targetRoot then
		self.Events.OnTeleportFailed:Fire("ไม่พบตัวละครเป้าหมาย")
		return false, "NoTargetRoot"
	end

	local destCF = targetRoot.CFrame * self.Config.OFFSET

	if self.Config.SAVE_LAST_POS and not self.State.following then
		self.State.lastCFrame = myRoot.CFrame
	end

	self.Events.BeforeTeleport:Fire(targetPlr, destCF)

	-- ลุกจากเก้าอี้ก่อนวาร์ป (กันติดเบาะ)
	local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if hum and hum.Sit then
		hum.Sit = false
	end

	myRoot.CFrame = destCF
	if self.Config.RESET_VELOCITY then
		myRoot.AssemblyLinearVelocity = Vector3.zero
		myRoot.AssemblyAngularVelocity = Vector3.zero
	end

	self.State.lastTpAt = os.clock()
	self.Events.OnTeleport:Fire(targetPlr, destCF)
	return true
end

function TeleportService:ReturnBack()
	local myRoot = getRoot(LP)
	if not (myRoot and self.State.lastCFrame) then
		self.Events.OnTeleportFailed:Fire("ยังไม่มีจุดเดิมที่เซฟไว้")
		return false
	end
	myRoot.CFrame = self.State.lastCFrame
	if self.Config.RESET_VELOCITY then
		myRoot.AssemblyLinearVelocity = Vector3.zero
	end
	return true
end

-- ลูปโหมดวาร์ปติดตัว (Follow)
local followAccum = 0
RunService.Heartbeat:Connect(function(dt)
	if not TeleportService.State.following then return end
	followAccum = followAccum + dt
	if followAccum < TeleportConfig.FOLLOW_RATE then return end
	followAccum = 0

	local target = TeleportService.State.selectedPlayer
	if target and target.Parent == Players then
		local myRoot = getRoot(LP)
		local tRoot = getRoot(target)
		if myRoot and tRoot then
			myRoot.CFrame = tRoot.CFrame * TeleportConfig.OFFSET
			if TeleportConfig.RESET_VELOCITY then
				myRoot.AssemblyLinearVelocity = Vector3.zero
			end
		end
	else
		TeleportService.State.following = false
	end
end)

-- ================= 4. UI REZREOHUB · TELEPORT =================
local old = PlayerGui:FindFirstChild("RZ_PlayerTP")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "RZ_PlayerTP"
gui.ResetOnSpawn = false
gui.DisplayOrder = 105
gui.Parent = PlayerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(230, 310)
frame.Position = UDim2.new(0, 20, 0.5, -155)
frame.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 28)
title.BackgroundTransparency = 1
title.Text = "REZREOHUB · PLAYER TP"
title.TextColor3 = Color3.fromRGB(240, 242, 250)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.Parent = frame

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -16, 0, 18)
statusLabel.Position = UDim2.fromOffset(8, 26)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "เป้าหมาย: ยังไม่ได้เลือก"
statusLabel.TextColor3 = Color3.fromRGB(160, 175, 200)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 11
statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
statusLabel.Parent = frame

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -20, 0, 28)
searchBox.Position = UDim2.fromOffset(10, 48)
searchBox.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
searchBox.TextColor3 = Color3.new(1, 1, 1)
searchBox.PlaceholderText = "ค้นหาชื่อผู้เล่น..."
searchBox.PlaceholderColor3 = Color3.fromRGB(120, 130, 150)
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.Text = ""
searchBox.ClearTextOnFocus = false
searchBox.Parent = frame
Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 6)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -20, 0, 136)
scroll.Position = UDim2.fromOffset(10, 82)
scroll.BackgroundColor3 = Color3.fromRGB(24, 27, 36)
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.CanvasSize = UDim2.fromOffset(0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = frame
Instance.new("UICorner", scroll).CornerRadius = UDim.new(0, 6)

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 4)
listLayout.Parent = scroll

local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 4)
pad.PaddingBottom = UDim.new(0, 4)
pad.PaddingLeft = UDim.new(0, 4)
pad.PaddingRight = UDim.new(0, 4)
pad.Parent = scroll

local function makeBtn(text, x, y, w, h, color)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(w, h)
	b.Position = UDim2.fromOffset(x, y)
	b.BackgroundColor3 = color
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamSemibold
	b.TextSize = 12
	b.Text = text
	b.Parent = frame
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	return b
end

local tpBtn = makeBtn("วาร์ปไปหา (TP)", 10, 226, 102, 34, Color3.fromRGB(35, 115, 185))
local backBtn = makeBtn("กลับจุดเดิม", 118, 226, 102, 34, Color3.fromRGB(70, 75, 90))
local followBtn = makeBtn("วาร์ปติดตัว (Follow): OFF", 10, 266, 210, 34, Color3.fromRGB(40, 44, 56))

-- สร้างรายชื่อผู้เล่นในลิสต์
local function rebuildList()
	for _, c in ipairs(scroll:GetChildren()) do
		if c:IsA("TextButton") then c:Destroy() end
	end

	local query = searchBox.Text:lower()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr == LP then continue end
		local nameLower = plr.Name:lower()
		local dispLower = plr.DisplayName:lower()
		if query ~= "" and not (nameLower:find(query, 1, true) or dispLower:find(query, 1, true)) then
			continue
		end

		local isSel = (TeleportService.State.selectedPlayer == plr)
		local row = Instance.new("TextButton")
		row.Size = UDim2.new(1, -4, 0, 28)
		row.BackgroundColor3 = isSel and Color3.fromRGB(45, 130, 80) or Color3.fromRGB(34, 38, 50)
		row.TextColor3 = Color3.new(1, 1, 1)
		row.Font = Enum.Font.Gotham
		row.TextSize = 12
		row.TextXAlignment = Enum.TextXAlignment.Left
		row.Text = ("  %s (@%s)"):format(plr.DisplayName, plr.Name)
		row.TextTruncate = Enum.TextTruncate.AtEnd
		row.Parent = scroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 5)

		row.Activated:Connect(function()
			TeleportService:SetTarget(plr)
			rebuildList()
		end)
	end
end

-- ผูก Event ของระบบเข้ากับ UI
TeleportService.Events.OnTargetChanged:Connect(function(plr)
	statusLabel.Text = plr and ("เป้าหมาย: " .. plr.DisplayName) or "เป้าหมาย: ยังไม่ได้เลือก"
end)

TeleportService.Events.OnTeleport:Connect(function(plr)
	statusLabel.Text = "วาร์ปไปหา " .. plr.DisplayName .. " แล้ว!"
end)

TeleportService.Events.OnTeleportFailed:Connect(function(reason)
	statusLabel.Text = "พลาด: " .. tostring(reason)
end)

tpBtn.Activated:Connect(function()
	if TeleportService.State.selectedPlayer then
		TeleportService:TeleportTo(TeleportService.State.selectedPlayer)
	else
		statusLabel.Text = "กรุณาเลือกผู้เล่นก่อน!"
	end
end)

backBtn.Activated:Connect(function()
	TeleportService:ReturnBack()
end)

followBtn.Activated:Connect(function()
	if not TeleportService.State.selectedPlayer then
		statusLabel.Text = "กรุณาเลือกผู้เล่นก่อน!"
		return
	end
	TeleportService.State.following = not TeleportService.State.following
	local on = TeleportService.State.following
	followBtn.Text = on and "วาร์ปติดตัว (Follow): ON" or "วาร์ปติดตัว (Follow): OFF"
	followBtn.BackgroundColor3 = on and Color3.fromRGB(40, 145, 75) or Color3.fromRGB(40, 44, 56)
end)

searchBox:GetPropertyChangedSignal("Text"):Connect(rebuildList)
Players.PlayerAdded:Connect(rebuildList)
Players.PlayerRemoving:Connect(function(plr)
	if TeleportService.State.selectedPlayer == plr then
		TeleportService.State.following = false
		followBtn.Text = "วาร์ปติดตัว (Follow): OFF"
		followBtn.BackgroundColor3 = Color3.fromRGB(40, 44, 56)
		TeleportService:SetTarget(nil)
	end
	rebuildList()
end)

rebuildList()
