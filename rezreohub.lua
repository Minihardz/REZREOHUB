--!nocheck
--=============================================================
-- REZREOHUB · AUTO EXAM v3
--=============================================================
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")

local LP = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")

local function waitChild(parent, name, t)
	local ok, obj = pcall(function() return parent:WaitForChild(name, t or 12) end)
	if ok and obj then return obj end
	warn("[RZ] ไม่พบ:", name)
	return parent:FindFirstChild(name)
end

local Remotes = waitChild(RS, "Remotes")
local ExamRequest = Remotes and waitChild(Remotes, "ExamRequest")
local ExamState = Remotes and waitChild(Remotes, "ExamState")
local PhoneRequest = Remotes and waitChild(Remotes, "PhoneRequest")
local PhoneState = Remotes and waitChild(Remotes, "PhoneState")
local RoundState = waitChild(RS, "RoundState")

local CFG = {
	AutoPhoto = false,
	AutoAnswer = false,
	AutoHandIn = false,
	safeSusp = 22,
	minDist = 18,
	lookRange = 55,
}
local FILE = "rezreohub_v3.json"
do
	local ok, data = pcall(function() return readfile and readfile(FILE) end)
	if ok and data then
		local okt, t = pcall(function() return game:GetService("HttpService"):JSONDecode(data) end)
		if okt and type(t) == "table" then
			for k in pairs(CFG) do if type(t[k]) == type(CFG[k]) then CFG[k] = t[k] end end
		end
	end
end
local function saveCfg()
	pcall(function()
		if writefile then
			writefile(FILE, game:GetService("HttpService"):JSONEncode(CFG))
		end
	end)
end

local S = {
	sheetId = nil, current = nil, count = 0, answers = {}, known = {},
	active = false, handedIn = false, readOnly = false,
	seq = 0, busy = false, busyUntil = 0, handPending = false,
	lastPhoto = 0, calm = 0, status = "พร้อมทำงาน", level = "idle",
	debug = { dist = 0, dot = 0, susp = 0 },
}
local cache, cacheAt = {}, 0

local NAMES = {
	GeographyTeacher = true, MathTeacher = true, EnglishLitTeacher = true,
	HistoryTeacher = true, ICTTeacher = true, BiologyTeacher = true,
	SubstituteTeacher = true, PrincipalRIG = true,
}

local function fire(remote, ...)
	if not remote then return end
	pcall(remote.FireServer, remote, ...)
end

local function me()
	local c = LP.Character
	if not c then return nil end
	return c, c:FindFirstChildOfClass("Humanoid"), c:FindFirstChild("HumanoidRootPart")
end

local function equip(name)
	local c, h, _ = me()
	local bp = LP:FindFirstChildOfClass("Backpack")
	if not (c and h and bp) then return false end
	if c:FindFirstChild(name) then return true end
	local t = bp:FindFirstChild(name)
	if not t then return false end
	pcall(function() h:EquipTool(t) end)
	return true
end

local function seated()
	local _, h = me()
	return h and h.SeatPart and h.SeatPart:GetAttribute("ExamSeat") == true
end

local function lookAtPaper()
	local sid = LP:GetAttribute("SeatId")
	local sheets = workspace:FindFirstChild("ExamSheets")
	if not (sid and sheets) then return end
	for _, s in ipairs(sheets:GetChildren()) do
		if s:GetAttribute("SeatId") == sid then
			local ps = LP:FindFirstChild("PlayerScripts")
			local cam = ps and ps:FindFirstChild("FirstPersonCamera")
			local look = cam and cam:FindFirstChild("LookAt")
			if look then
				if look:IsA("BindableFunction") then
					pcall(function() look:Invoke(s.Position, 0.25) end)
				else
					pcall(function() look:Fire(s.Position, 0.25) end)
				end
			end
			return
		end
	end
end

local function stow(msg)
	equip("Pencil")
	lookAtPaper()
	S.busy = false
	if msg then S.status = msg end
end

local function remember(m)
	if m and m.Parent and NAMES[m.Name] and not table.find(cache, m) then
		table.insert(cache, m)
	end
end

local function refreshCache()
	cacheAt = os.clock()
	for _, o in ipairs(workspace:GetChildren()) do remember(o) end
	if #cache == 0 then
		for _, o in ipairs(workspace:GetDescendants()) do remember(o) end
	end
end
refreshCache()
workspace.DescendantAdded:Connect(function(o)
	if o:IsA("Model") and NAMES[o.Name] then table.insert(cache, o) end
end)

-- คืน danger, debug
local function scan()
	local _, _, r = me()
	if not r then return true end
	local p = r.Position
	local now = workspace:GetServerTimeNow()
	local danger, nd, bd = false, math.huge, -2
	if os.clock() - cacheAt > 4 then refreshCache() end

	for i = #cache, 1, -1 do
		local m = cache[i]
		if not (m and m.Parent) then
			table.remove(cache, i)
		else
			local tr = m:FindFirstChild("HumanoidRootPart")
			local th = m:FindFirstChild("Head") or tr
			if tr and th then
				local d = (p - th.Position).Magnitude
				if d < nd then nd = d end
				local fz = m:GetAttribute("FrozenUntil")
				if not (type(fz) == "number" and now < fz) then
					local v = p - th.Position
					if v.Magnitude > 0.05 then
						local u = v.Unit
						local dot = math.max(th.CFrame.LookVector:Dot(u), tr.CFrame.LookVector:Dot(u) * 0.6)
						if dot > bd then bd = dot end
						if d < CFG.minDist then danger = true end
						if d < CFG.lookRange and dot > 0.15 then danger = true end
					end
					local g = m:GetAttribute("Gaze")
					if typeof(g) == "Vector3" and (g - p).Magnitude < 14 then danger = true end
				end
			end
		end
	end
	S.debug.dist, S.debug.dot = nd, bd
	return danger
end

local function hasAnswer(n)
	return S.known[n] ~= nil
end

local function answeredCount()
	local seen, n = {}, 0
	for k in pairs(S.answers) do
		local num = tonumber(k)
		if num and not seen[num] then seen[num] = true; n += 1 end
	end
	return n
end

local function markAnswer(n, a)
	S.answers[tostring(n)] = a
	S.answers[n] = a
end

--=============================================================
-- รับข้อมูล
--=============================================================
if ExamState then
	ExamState.OnClientEvent:Connect(function(d)
		if type(d) ~= "table" then return end
		if d.sheetId ~= nil and d.sheetId ~= S.sheetId then
			S.sheetId, S.known, S.handPending, S.seq = d.sheetId, {}, false, 0
		end
		if d.current ~= nil then S.current = d.current end
		if tonumber(d.questionCount) then S.count = d.questionCount end
		if type(d.answers) == "table" then S.answers = d.answers end
		if d.active ~= nil then S.active = d.active == true end
		if d.handedIn ~= nil then S.handedIn = d.handedIn == true; if S.handedIn then S.handPending = false end end
		if d.readOnly ~= nil then S.readOnly = d.readOnly == true end
	end)
end

if PhoneState then
	PhoneState.OnClientEvent:Connect(function(cmd, p1)
		if cmd == "Started" then
			S.busy = true
			S.busyUntil = os.clock() + 10
		elseif cmd == "Answers" and type(p1) == "table" then
			for _, it in ipairs(p1) do
				if type(it) == "table" and tonumber(it.number) and type(it.answer) == "string" then
					S.known[tonumber(it.number)] = it.answer
				end
			end
			task.delay(0.05, function()
				fire(PhoneRequest, "Dismiss")
				task.wait(0.1)
				stow("ได้เฉลยแล้ว กลับไปตอบ")
			end)
		elseif cmd == "Closed" or cmd == "Rejected" then
			stow(cmd == "Rejected" and "ถูกปฏิเสธ รอใหม่" or "เก็บมือถือแล้ว")
		elseif cmd == "Busy" then
			S.busy = true
			S.busyUntil = os.clock() + 3
		elseif cmd == "Forget" then
			S.known = {}
		end
	end)
end

--=============================================================
-- ตอบ + ส่งกระดาษ
--=============================================================
task.spawn(function()
	while true do
		task.wait(0.2)
		if not RoundState or RoundState:GetAttribute("Phase") ~= "Exam" then continue end
		if not (S.active and S.sheetId) or S.handedIn or S.readOnly then continue end
		if LP:GetAttribute("BeingCaught") == true then continue end

		local done = answeredCount()
		if S.count > 0 and done >= S.count then
			if CFG.AutoHandIn and not S.handPending then
				S.handPending = true
				fire(ExamRequest, "HandIn")
				task.delay(4, function() S.handPending = false end)
			end
			continue
		end
		if CFG.AutoAnswer and S.current and not hasAnswer(S.current) == false then
			local a = S.known[S.current]
			if a and not S.answers[tostring(S.current)] then
				S.seq += 1
				markAnswer(S.current, a)
				fire(ExamRequest, "Select", S.current, a, S.sheetId, S.seq)
			end
		end
	end
end)

--=============================================================
-- Emergency bail
--=============================================================
task.spawn(function()
	while true do
		task.wait(0.15)
		if not CFG.AutoPhoto then continue end
		local c = LP.Character
		if not (c and c:FindFirstChild("Phone")) then continue end
		local susp = tonumber(LP:GetAttribute("Suspicion")) or 0
		if scan() or susp >= CFG.safeSusp + 25 then
			stow("หลบ! เก็บมือถือ")
		end
	end
end)

--=============================================================
-- Auto ถ่ายรูป
--=============================================================
task.spawn(function()
	while true do
		task.wait(0.3)
		if not CFG.AutoPhoto then S.status, S.level = "ปิด Auto ถ่ายรูป", "off" continue end
		if not RoundState or RoundState:GetAttribute("Phase") ~= "Exam" then S.status, S.level = "รอช่วงสอบ...", "idle" continue end
		if not (S.active and S.sheetId) or S.handedIn or S.readOnly then S.status, S.level = "ยังไม่ถึงคิวสอบ", "idle" continue end
		if not seated() or LP:GetAttribute("BeingCaught") == true then S.status, S.level = "ไม่ได้นั่งโต๊ะสอบ", "idle" continue end
		if S.busy and os.clock() < S.busyUntil then S.status, S.level = "กำลังถ่าย / รอเฉลย...", "wait" continue end
		S.busy = false

		if S.current and hasAnswer(S.current) then stow("มีเฉลยแล้ว กำลังตอบ") S.level = "ok" continue end
		if os.clock() - S.lastPhoto < 2.5 then S.status, S.level = "พักก่อนถ่ายใหม่", "wait" continue end

		if scan() then S.calm = 0 stow("ครูมองอยู่ รอหันหนี") S.level = "bad" continue end
		local susp = tonumber(LP:GetAttribute("Suspicion")) or 0
		if susp >= CFG.safeSusp then
			S.calm = 0
			stow(string.format("รอหลอดลด (%d%% / %d%%)", math.floor(susp), CFG.safeSusp))
			S.level = "wait"
			continue
		end

		S.calm += 1
		if S.calm < 2 then S.status, S.level = "เช็กความปลอดภัยรอบ 2...", "wait" continue end

		S.status, S.level = "ปลอดภัย กำลังถ่าย...", "ok"
		if equip("Phone") then
			task.wait(0.45)
			if CFG.AutoPhoto and not scan() and not S.busy and LP:GetAttribute("BeingCaught") ~= true then
				S.busy, S.busyUntil, S.lastPhoto = true, os.clock() + 10, os.clock()
				fire(PhoneRequest, "Photo")
			else
				stow("ยกเลิกกระทันหัน")
			end
		else
			S.status, S.level = "ไม่พบมือถือในกระเป๋า", "bad"
		end
	end
end)

LP.CharacterAdded:Connect(function()
	task.wait(1)
	S.busy, S.calm, cacheAt = false, 0, 0
	refreshCache()
end)
--=============================================================
-- UI
--=============================================================
local old = PlayerGui:FindFirstChild("RZ_AutoExam")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "RZ_AutoExam"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = PlayerGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(238, 268)
main.Position = UDim2.new(0, 18, 0.5, -134)
main.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(48, 54, 68)
stroke.Thickness = 1

local head = Instance.new("Frame")
head.Size = UDim2.new(1, 0, 0, 34)
head.BackgroundTransparency = 1
head.Active = true
head.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 1, 0)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Text = "REZREOHUB · v3"
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(238, 240, 246)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.Parent = head

local function iconBtn(txt, x, fn)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(24, 24)
	b.Position = UDim2.new(1, x, 0, 5)
	b.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
	b.Text = txt
	b.TextColor3 = Color3.fromRGB(200, 205, 215)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.Parent = head
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	b.Activated:Connect(fn)
	return b
end

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -20, 1, -44)
body.Position = UDim2.fromOffset(10, 38)
body.BackgroundTransparency = 1
body.Parent = main
local layout = Instance.new("UIListLayout", body)
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder

local pill = Instance.new("TextLabel")
pill.Size = UDim2.new(1, 0, 0, 24)
pill.BackgroundColor3 = Color3.fromRGB(28, 32, 41)
pill.Text = "สถานะ: พร้อมทำงาน"
pill.TextColor3 = Color3.fromRGB(150, 200, 250)
pill.Font = Enum.Font.GothamMedium
pill.TextSize = 11
pill.TextXAlignment = Enum.TextXAlignment.Left
pill.Parent = body
Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 6)
local pad = Instance.new("UIPadding", pill)
pad.PaddingLeft = UDim.new(0, 8)

local dbg = Instance.new("TextLabel")
dbg.Size = UDim2.new(1, 0, 0, 16)
dbg.BackgroundTransparency = 1
dbg.Text = "ครูใกล้สุด: - | มอง: - | หลอด: -"
dbg.TextColor3 = Color3.fromRGB(120, 128, 145)
dbg.Font = Enum.Font.Code
dbg.TextSize = 10
dbg.TextXAlignment = Enum.TextXAlignment.Left
dbg.Parent = body

local function toggle(text, key)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 30)
	b.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
	b.TextColor3 = Color3.fromRGB(215, 218, 226)
	b.Font = Enum.Font.GothamSemibold
	b.TextSize = 12
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.Text = text .. ": OFF"
	b.Parent = body
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	local p = Instance.new("UIPadding", b)
	p.PaddingLeft = UDim.new(0, 9)

	local function render()
		b.Text = text .. (CFG[key] and ": ON" or ": OFF")
		b.BackgroundColor3 = CFG[key] and Color3.fromRGB(32, 122, 68) or Color3.fromRGB(34, 38, 48)
	end
	render()
	b.Activated:Connect(function()
		CFG[key] = not CFG[key]
		render()
		saveCfg()
		if key == "AutoPhoto" and not CFG[key] then stow("ปิด Auto ถ่ายรูป") end
	end)
	return b
end

local function stepper(text, key, min, max)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, 28)
	f.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
	f.Parent = body
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 7)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -70, 1, 0)
	lbl.Position = UDim2.fromOffset(9, 0)
	lbl.BackgroundTransparency = 1
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 11
	lbl.TextColor3 = Color3.fromRGB(190, 195, 205)
	lbl.Parent = f
	local val = Instance.new("TextLabel")
	val.Size = UDim2.fromOffset(30, 28)
	val.Position = UDim2.new(1, -64, 0, 0)
	val.BackgroundTransparency = 1
	val.Font = Enum.Font.GothamBold
	val.TextSize = 12
	val.TextColor3 = Color3.fromRGB(120, 210, 160)
	val.Parent = f
	local function render()
		lbl.Text = text
		val.Text = tostring(CFG[key])
	end
	local function bump(d)
		CFG[key] = math.clamp(CFG[key] + d, min, max)
		render()
		saveCfg()
	end
	local m = Instance.new("TextButton")
	m.Size = UDim2.fromOffset(24, 22)
	m.Position = UDim2.new(1, -30, 0, 3)
	m.Text = "+"
	m.Parent = f
	local n = Instance.new("TextButton")
	n.Size = UDim2.fromOffset(24, 22)
	n.Position = UDim2.new(1, -58, 0, 3)
	n.Text = "-"
	n.Parent = f
	for _, b in ipairs({ m, n }) do
		b.BackgroundColor3 = Color3.fromRGB(44, 49, 60)
		b.TextColor3 = Color3.fromRGB(225, 228, 235)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 13
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
	end
	m.Activated:Connect(function() bump(1) end)
	n.Activated:Connect(function() bump(-1) end)
	render()
end

local s1 = Instance.new("TextLabel")
s1.Size = UDim2.new(1, 0, 0, 14)
s1.BackgroundTransparency = 1
s1.Text = " ความปลอดภัย "
s1.Font = Enum.Font.GothamBold
s1.TextSize = 10
s1.TextColor3 = Color3.fromRGB(110, 118, 135)
s1.TextXAlignment = Enum.TextXAlignment.Left
s1.Parent = body

toggle("Auto ถ่ายรูป (หลบครู)", "AutoPhoto")
toggle("Auto ตอบข้อสอบ", "AutoAnswer")
toggle("Auto ส่งกระดาษ", "AutoHandIn")
stepper("หลอดต้องต่ำกว่า (%)", "safeSusp", 3, 60)
stepper("ระยะครูปกติ (studs)", "minDist", 6, 45)

iconBtn("—", -30, function() body.Visible = not body.Visible; main.Size = UDim2.fromOffset(238, body.Visible and 268 or 44) end)
iconBtn("✕", -58, function() gui:Destroy() end)

-- ลากเฉพาะหัว
local drag, dStart, pStart
head.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		drag, dStart, pStart = true, i.Position, main.Position
		i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End then drag = false end
		end)
	end
end)
UIS.InputChanged:Connect(function(i)
	if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - dStart
		main.Position = UDim2.new(pStart.X.Scale, pStart.X.Offset + d.X, pStart.Y.Scale, pStart.Y.Offset + d.Y)
	end
end)

-- panic + ซ่อน UI
UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	if i.KeyCode == Enum.KeyCode.RightShift then
		gui.Enabled = not gui.Enabled
	elseif i.KeyCode == Enum.KeyCode.P then
		stow("PANIC! เก็บมือถือ")
	end
end)

local COLORS = {
	idle = Color3.fromRGB(150, 200, 250),
	ok = Color3.fromRGB(110, 220, 150),
	wait = Color3.fromRGB(240, 200, 110),
	bad = Color3.fromRGB(240, 120, 120),
	off = Color3.fromRGB(140, 145, 158),
}

task.spawn(function()
	while gui.Parent do
		pill.Text = "สถานะ: " .. S.status
		pill.TextColor3 = COLORS[S.level] or COLORS.idle
		local d = S.debug
		dbg.Text = string.format("ครูใกล้สุด: %s | มอง: %.2f | หลอด: %d%%",
			d.dist == math.huge and "-" or string.format("%.0f", d.dist),
			d.dot, math.floor(tonumber(LP:GetAttribute("Suspicion")) or 0))
		task.wait(0.25)
	end
end)

print("[REZREOHUB] v3 โหลดแล้ว | RightShift = ซ่อน UI | P = panic")