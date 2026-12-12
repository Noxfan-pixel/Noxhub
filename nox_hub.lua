--// RIVALS HUB | quality-of-life shell (no aimbot/ESP/skin unlocks)
--// Toggle: Right Shift

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local alive = true

--==================== THEME ====================
local THEME = {
	bg = Color3.fromRGB(10, 10, 14),
	panel = Color3.fromRGB(18, 16, 26),
	item = Color3.fromRGB(28, 26, 38),
	accent = Color3.fromRGB(90, 140, 255),
	text = Color3.fromRGB(230, 235, 245),
	dim = Color3.fromRGB(150, 155, 170),
}

local function getParent()
	local ok, ui = pcall(function() return gethui and gethui() end)
	if ok and ui then return ui end
	ok, ui = pcall(function() return game:GetService("CoreGui") end)
	if ok and ui then return ui end
	return player:WaitForChild("PlayerGui")
end

local old = getParent():FindFirstChild("RivalsHub")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "RivalsHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = getParent()

local function corner(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = obj
end

local function stroke(obj, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = THEME.accent
	s.Thickness = thickness or 1.5
	s.Transparency = transparency or 0.3
	s.Parent = obj
	return s
end

local function tween(obj, time, props)
	local t = TweenService:Create(obj, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function notify(text)
	local n = Instance.new("TextLabel")
	n.AnchorPoint = Vector2.new(0.5, 0)
	n.Position = UDim2.new(0.5, 0, 0, -50)
	n.Size = UDim2.fromOffset(340, 34)
	n.BackgroundColor3 = THEME.panel
	n.Text = text
	n.Font = Enum.Font.Gotham
	n.TextSize = 13
	n.TextColor3 = THEME.text
	n.ZIndex = 50
	n.Parent = gui
	corner(n, 8)
	stroke(n, 1.5, 0.2)
	tween(n, 0.3, { Position = UDim2.new(0.5, 0, 0, 20) })
	task.delay(2.2, function()
		tween(n, 0.3, { Position = UDim2.new(0.5, 0, 0, -50) }).Completed:Wait()
		n:Destroy()
	end)
end

--==================== LOADING SCREEN ====================
local loading = Instance.new("Frame")
loading.Size = UDim2.fromScale(1, 1)
loading.BackgroundColor3 = Color3.new(0, 0, 0)
loading.BorderSizePixel = 0
loading.ZIndex = 100
loading.Parent = gui

local logo = Instance.new("TextLabel")
logo.AnchorPoint = Vector2.new(0.5, 0.5)
logo.Position = UDim2.fromScale(0.5, 0.45)
logo.Size = UDim2.fromOffset(400, 100)
logo.BackgroundTransparency = 1
logo.Text = "RIVALS HUB"
logo.Font = Enum.Font.GothamBlack
logo.TextSize = 50
logo.TextColor3 = THEME.accent
logo.ZIndex = 101
logo.Parent = loading
local logoStroke = stroke(logo, 3, 0.2)

local loadText = Instance.new("TextLabel")
loadText.AnchorPoint = Vector2.new(0.5, 0.5)
loadText.Position = UDim2.fromScale(0.5, 0.56)
loadText.Size = UDim2.fromOffset(300, 24)
loadText.BackgroundTransparency = 1
loadText.Text = "loading..."
loadText.Font = Enum.Font.Gotham
loadText.TextSize = 16
loadText.TextColor3 = THEME.dim
loadText.ZIndex = 101
loadText.Parent = loading

--==================== MAIN WINDOW ====================
local main = Instance.new("CanvasGroup")
main.Name = "Main"
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.fromScale(0.5, 0.5)
main.Size = UDim2.fromOffset(560, 360)
main.BackgroundColor3 = THEME.bg
main.BorderSizePixel = 0
main.GroupTransparency = 1
main.Visible = false
main.Parent = gui
corner(main, 12)
stroke(main, 2, 0.1)

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 40)
titleBar.BackgroundColor3 = THEME.panel
titleBar.BorderSizePixel = 0
titleBar.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 1, 0)
title.Position = UDim2.fromOffset(15, 0)
title.BackgroundTransparency = 1
title.Text = "RIVALS HUB"
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = THEME.text
title.Parent = titleBar

do -- dragging
	local dragging, dragStart, startPos
	titleBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = main.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

local sidebar = Instance.new("Frame")
sidebar.Position = UDim2.fromOffset(0, 40)
sidebar.Size = UDim2.new(0, 140, 1, -40)
sidebar.BackgroundColor3 = THEME.panel
sidebar.BorderSizePixel = 0
sidebar.Parent = main
local sideLayout = Instance.new("UIListLayout")
sideLayout.Padding = UDim.new(0, 6)
sideLayout.Parent = sidebar
local sidePad = Instance.new("UIPadding")
sidePad.PaddingTop = UDim.new(0, 10)
sidePad.PaddingLeft = UDim.new(0, 10)
sidePad.PaddingRight = UDim.new(0, 10)
sidePad.Parent = sidebar

local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(140, 40)
content.Size = UDim2.new(1, -140, 1, -40)
content.BackgroundTransparency = 1
content.Parent = main

--==================== TABS ====================
local pages, tabButtons = {}, {}

local function selectTab(name)
	for n, page in pairs(pages) do page.Visible = (n == name) end
	for n, btn in pairs(tabButtons) do
		local active = (n == name)
		tween(btn, 0.2, {
			BackgroundColor3 = active and THEME.accent or THEME.item,
			TextColor3 = active and Color3.new(1, 1, 1) or THEME.dim,
		})
	end
end

local function createTab(name)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 36)
	btn.BackgroundColor3 = THEME.item
	btn.Text = name
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 14
	btn.TextColor3 = THEME.dim
	btn.AutoButtonColor = false
	btn.Parent = sidebar
	corner(btn, 8)
	btn.MouseButton1Click:Connect(function() selectTab(name) end)
	tabButtons[name] = btn

	local page = Instance.new("ScrollingFrame")
	page.Size = UDim2.fromScale(1, 1)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.ScrollBarImageColor3 = THEME.accent
	page.CanvasSize = UDim2.new()
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.Parent = content
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 8)
	l.Parent = page
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, 12)
	p.PaddingLeft = UDim.new(0, 12)
	p.PaddingRight = UDim.new(0, 14)
	p.PaddingBottom = UDim.new(0, 12)
	p.Parent = page
	pages[name] = page
	return page
end

local function addLabel(page, text, size, color)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 0, size or 22)
	l.BackgroundTransparency = 1
	l.Text = text
	l.Font = Enum.Font.Gotham
	l.TextSize = 14
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextColor3 = color or THEME.text
	l.Parent = page
	return l
end

local function addToggle(page, text, callback)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 38)
	b.BackgroundColor3 = THEME.item
	b.Text = "  " .. text
	b.Font = Enum.Font.GothamMedium
	b.TextSize = 14
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.TextColor3 = THEME.text
	b.AutoButtonColor = false
	b.Parent = page
	corner(b, 8)
	stroke(b, 1, 0.7)

	local pill = Instance.new("Frame")
	pill.AnchorPoint = Vector2.new(1, 0.5)
	pill.Position = UDim2.new(1, -10, 0.5, 0)
	pill.Size = UDim2.fromOffset(40, 20)
	pill.BackgroundColor3 = Color3.fromRGB(50, 48, 65)
	pill.Parent = b
	corner(pill, 10)
	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(16, 16)
	knob.Position = UDim2.fromOffset(2, 2)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.Parent = pill
	corner(knob, 8)

	local state = false
	local function set(v)
		state = v
		tween(pill, 0.2, { BackgroundColor3 = state and THEME.accent or Color3.fromRGB(50, 48, 65) })
		tween(knob, 0.2, { Position = state and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2) })
		pcall(callback, state)
	end
	b.MouseButton1Click:Connect(function() set(not state) end)
	return b
end

local function addSliderRow(page, label, min, max, default, onChange)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 50)
	row.BackgroundTransparency = 1
	row.Parent = page

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 18)
	lbl.BackgroundTransparency = 1
	lbl.Text = label .. ": " .. tostring(default)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = THEME.text
	lbl.Parent = row

	local track = Instance.new("Frame")
	track.Position = UDim2.fromOffset(0, 24)
	track.Size = UDim2.new(1, 0, 0, 14)
	track.BackgroundColor3 = THEME.item
	track.Parent = row
	corner(track, 7)

	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = THEME.accent
	fill.BorderSizePixel = 0
	fill.Parent = track
	corner(fill, 7)

	local alpha0 = (default - min) / (max - min)
	fill.Size = UDim2.new(alpha0, 0, 1, 0)

	local dragging = false
	local function update(input)
		local relX = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		fill.Size = UDim2.new(relX, 0, 1, 0)
		local val = math.floor(min + (max - min) * relX)
		lbl.Text = label .. ": " .. tostring(val)
		pcall(onChange, val)
	end
	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			update(input)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			update(input)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	return row
end

--==================== PAGES ====================
local home = createTab("Home")
local display = createTab("Display")
local performance = createTab("Performance")
local settings = createTab("Settings")

-- Home
local homeLogo = addLabel(home, "RIVALS HUB", 36, THEME.accent)
homeLogo.Font = Enum.Font.GothamBlack
homeLogo.TextSize = 28
addLabel(home, "Player: " .. player.Name)
local fpsLabel = addLabel(home, "FPS: --")
addLabel(home, "Quality-of-life tools only.\nNo aimbot, ESP, or unlocks.", 36, THEME.dim)

do
	local frames, last = 0, os.clock()
	RunService.RenderStepped:Connect(function()
		frames += 1
		local now = os.clock()
		if now - last >= 1 then
			fpsLabel.Text = "FPS: " .. frames
			frames, last = 0, now
		end
	end)
end

-- Display: crosshair color + size (cosmetic, client-only overlay, doesn't touch the game's own gun models)
addLabel(display, "Custom Crosshair Overlay", 24, THEME.accent)
addLabel(display, "Draws an extra crosshair dot on your screen. Purely cosmetic, doesn't change aim or hit detection.", 34, THEME.dim)

local crosshairDot = Instance.new("Frame")
crosshairDot.AnchorPoint = Vector2.new(0.5, 0.5)
crosshairDot.Size = UDim2.fromOffset(6, 6)
crosshairDot.BackgroundColor3 = THEME.accent
crosshairDot.BorderSizePixel = 0
crosshairDot.Visible = false
crosshairDot.ZIndex = 5
crosshairDot.Parent = gui
corner(crosshairDot, 3)

RunService.RenderStepped:Connect(function()
	if crosshairDot.Visible then
		local mouse = player:GetMouse()
		crosshairDot.Position = UDim2.fromOffset(mouse.X, mouse.Y)
	end
end)

addToggle(display, "Show custom crosshair dot", function(on)
	crosshairDot.Visible = on
end)

addSliderRow(display, "Crosshair size", 2, 14, 6, function(val)
	crosshairDot.Size = UDim2.fromOffset(val, val)
end)

-- Performance: FPS boost (lowers client-side rendering quality, legitimate Roblox settings)
addLabel(performance, "Performance", 24, THEME.accent)
addLabel(performance, "Lowers graphics-heavy effects on your client to help FPS in busy matches.", 34, THEME.dim)

local fpsBoostOn = false
local savedSettings = {}

addToggle(performance, "FPS Boost", function(on)
	fpsBoostOn = on
	if on then
		pcall(function()
			savedSettings.globalShadows = Lighting.GlobalShadows
			savedSettings.brightness = Lighting.Brightness
			savedSettings.fog = Lighting.FogEnd
		end)
		pcall(function() Lighting.GlobalShadows = false end)
		pcall(function() settings_SetQuality and nil end)
		pcall(function()
			local sg = game:GetService("StarterGui")
		end)
		for _, v in ipairs(workspace:GetDescendants()) do
			if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") then
				pcall(function() v.Enabled = false end)
			end
		end
		notify("FPS Boost enabled")
	else
		pcall(function()
			if savedSettings.globalShadows ~= nil then Lighting.GlobalShadows = savedSettings.globalShadows end
		end)
		for _, v in ipairs(workspace:GetDescendants()) do
			if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") then
				pcall(function() v.Enabled = true end)
			end
		end
		notify("FPS Boost disabled")
	end
end)

-- Settings: Anti-AFK
addLabel(settings, "Settings", 24, THEME.accent)

local VirtualUser = game:GetService("VirtualUser")
local antiAfkConn
addToggle(settings, "Anti-AFK", function(on)
	if antiAfkConn then
		antiAfkConn:Disconnect()
		antiAfkConn = nil
	end
	if on then
		antiAfkConn = player.Idled:Connect(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
		notify("Anti-AFK enabled")
	else
		notify("Anti-AFK disabled")
	end
end)

local destroyBtn = Instance.new("TextButton")
destroyBtn.Size = UDim2.new(1, 0, 0, 38)
destroyBtn.BackgroundColor3 = THEME.item
destroyBtn.Text = "Destroy GUI"
destroyBtn.Font = Enum.Font.GothamMedium
destroyBtn.TextSize = 14
destroyBtn.TextColor3 = THEME.text
destroyBtn.AutoButtonColor = false
destroyBtn.Parent = settings
corner(destroyBtn, 8)
stroke(destroyBtn, 1, 0.7)
destroyBtn.MouseButton1Click:Connect(function()
	alive = false
	gui:Destroy()
end)

--==================== OPEN / CLOSE ====================
local open = false
local function setOpen(v)
	open = v
	if v then
		main.Visible = true
		tween(main, 0.3, { GroupTransparency = 0 })
	else
		tween(main, 0.25, { GroupTransparency = 1 }).Completed:Connect(function()
			if not open then main.Visible = false end
		end)
	end
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not alive then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		setOpen(not open)
	end
end)

--==================== LAUNCH SEQUENCE ====================
selectTab("Home")

task.spawn(function()
	local pulsing = true
	task.spawn(function()
		while pulsing do
			tween(logoStroke, 0.7, { Thickness = 6, Transparency = 0.5 }).Completed:Wait()
			tween(logoStroke, 0.7, { Thickness = 2, Transparency = 0.1 }).Completed:Wait()
		end
	end)

	task.wait(2)
	pulsing = false

	tween(logo, 0.6, { TextTransparency = 1 })
	tween(logoStroke, 0.6, { Transparency = 1 })
	tween(loadText, 0.6, { TextTransparency = 1 })
	tween(loading, 0.8, { BackgroundTransparency = 1 }).Completed:Wait()
	loading:Destroy()

	setOpen(true)
	notify("RIVALS HUB loaded. Right Shift to toggle.")
end)
