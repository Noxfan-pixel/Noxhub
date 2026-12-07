--// NØX HUB | Snipe for Animals | keyless GUI shell
--// Toggle: Right Shift | Tested nowhere yet, report errors and I'll fix them

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")

local player = Players.LocalPlayer
local alive = true

--==================== CONFIG ====================
local TOGGLE_KEY = Enum.KeyCode.RightShift
local CLICK_SOUND_ID = "rbxassetid://6895079853" -- change if this sound doesn't play
local GAME_NAME = "Snipe for Animals"

local THEME = {
	bg = Color3.fromRGB(8, 8, 12),
	panel = Color3.fromRGB(16, 14, 24),
	item = Color3.fromRGB(26, 22, 40),
	accent = Color3.fromRGB(150, 60, 255),
	text = Color3.fromRGB(238, 228, 255),
	dim = Color3.fromRGB(150, 140, 175),
}

--==================== HOOKS ====================
-- Game-specific logic goes here. Fill these in once you know the game's
-- remote names/paths. Each one runs repeatedly while its toggle is ON
-- (the Spawn ones run once per button press).
local Hooks = {
	AutoTrain   = nil, -- function() ... end
	AutoCollect = nil, -- function() ... end
	AutoSnipe   = nil, -- function() ... end
	SpawnAnimal = nil, -- function() ... end
	SpawnGun    = nil, -- function() ... end
}
local LOOP_DELAY = 0.5

--==================== SETUP ====================
local function getParent()
	local ok, ui = pcall(function() return gethui and gethui() end)
	if ok and ui then return ui end
	ok, ui = pcall(function() return game:GetService("CoreGui") end)
	if ok and ui then return ui end
	return player:WaitForChild("PlayerGui")
end

local old = getParent():FindFirstChild("NOXHUB")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "NOXHUB"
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
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = obj
	return s
end

local function tween(obj, time, props)
	local t = TweenService:Create(obj, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local soundOn = true
local clickSound = Instance.new("Sound")
clickSound.SoundId = CLICK_SOUND_ID
clickSound.Volume = 0.6
clickSound.Parent = gui
local function click()
	if soundOn then pcall(function() clickSound:Play() end) end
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
logo.Text = "NØX"
logo.Font = Enum.Font.GothamBlack
logo.TextSize = 80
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
main.Size = UDim2.fromOffset(640, 400)
main.BackgroundColor3 = THEME.bg
main.BorderSizePixel = 0
main.GroupTransparency = 1
main.Visible = false
main.Parent = gui
corner(main, 12)
local mainStroke = stroke(main, 2, 0.1)

-- title bar (drag handle)
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 40)
titleBar.BackgroundColor3 = THEME.panel
titleBar.BorderSizePixel = 0
titleBar.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 1, 0)
title.Position = UDim2.fromOffset(15, 0)
title.BackgroundTransparency = 1
title.Text = "NØX HUB  |  " .. GAME_NAME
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

-- sidebar
local sidebar = Instance.new("Frame")
sidebar.Position = UDim2.fromOffset(0, 40)
sidebar.Size = UDim2.new(0, 150, 1, -40)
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

-- content area
local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(150, 40)
content.Size = UDim2.new(1, -150, 1, -40)
content.BackgroundTransparency = 1
content.Parent = main

--==================== NOTIFICATIONS ====================
local function notify(text)
	local n = Instance.new("TextLabel")
	n.AnchorPoint = Vector2.new(0.5, 0)
	n.Position = UDim2.new(0.5, 0, 0, -50)
	n.Size = UDim2.fromOffset(360, 36)
	n.BackgroundColor3 = THEME.panel
	n.Text = text
	n.Font = Enum.Font.Gotham
	n.TextSize = 14
	n.TextColor3 = THEME.text
	n.ZIndex = 50
	n.Parent = gui
	corner(n, 8)
	stroke(n, 1.5, 0.2)
	tween(n, 0.3, { Position = UDim2.new(0.5, 0, 0, 20) })
	task.delay(2.5, function()
		tween(n, 0.3, { Position = UDim2.new(0.5, 0, 0, -50) }).Completed:Wait()
		n:Destroy()
	end)
end

--==================== TABS & COMPONENTS ====================
local pages, tabButtons = {}, {}

local function selectTab(name)
	for n, page in pairs(pages) do
		page.Visible = (n == name)
	end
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
	btn.MouseButton1Click:Connect(function()
		click()
		selectTab(name)
	end)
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

local function addButton(page, text, callback)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 38)
	b.BackgroundColor3 = THEME.item
	b.Text = text
	b.Font = Enum.Font.GothamMedium
	b.TextSize = 14
	b.TextColor3 = THEME.text
	b.AutoButtonColor = false
	b.Parent = page
	corner(b, 8)
	local s = stroke(b, 1, 0.7)
	b.MouseEnter:Connect(function() tween(s, 0.15, { Transparency = 0.1 }) end)
	b.MouseLeave:Connect(function() tween(s, 0.15, { Transparency = 0.7 }) end)
	b.MouseButton1Click:Connect(function()
		click()
		pcall(callback)
	end)
	return b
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
	pill.BackgroundColor3 = Color3.fromRGB(50, 45, 70)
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
		tween(pill, 0.2, { BackgroundColor3 = state and THEME.accent or Color3.fromRGB(50, 45, 70) })
		tween(knob, 0.2, { Position = state and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2) })
		pcall(callback, state)
	end
	b.MouseButton1Click:Connect(function()
		click()
		set(not state)
	end)
	return b
end

-- run a hook in a loop while its toggle is ON
local running = {}
local function loopToggle(page, label, hookName)
	addToggle(page, label, function(on)
		running[hookName] = on
		if not on then return end
		if not Hooks[hookName] then
			notify(label .. ": no hook linked yet (see HOOKS)")
			return
		end
		task.spawn(function()
			while running[hookName] and alive do
				pcall(Hooks[hookName])
				task.wait(LOOP_DELAY)
			end
		end)
	end)
end

local function hookButton(page, label, hookName)
	addButton(page, label, function()
		if not Hooks[hookName] then
			notify(label .. ": no hook linked yet (see HOOKS)")
			return
		end
		Hooks[hookName]()
	end)
end

--==================== AUTO TRAIN (clicks the real x2 train button) ====================
local function findTrainButton()
	for _, v in ipairs(player.PlayerGui:GetDescendants()) do
		if (v:IsA("TextButton") or v:IsA("ImageButton")) then
			local label = v:IsA("TextButton") and v.Text or ""
			if label:lower():find("x2") or v.Name:lower():find("train") or v.Name:lower():find("tap") then
				return v
			end
		end
	end
	return nil
end

local VirtualInputManager = game:GetService("VirtualInputManager")

local function clickButton(btn)
	local pos = btn.AbsolutePosition
	local size = btn.AbsoluteSize
	local x = pos.X + size.X / 2
	local y = pos.Y + size.Y / 2
	VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
	task.wait()
	VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
end

Hooks.AutoTrain = function()
	local btn = findTrainButton()
	if btn then
		clickButton(btn)
	else
		notify("Train button not found, check the GUI")
	end
end

--==================== PAGES ====================
local home = createTab("Home")
local farm = createTab("Auto Farm")
local pets = createTab("Pets")
local snipe = createTab("Snipe")
local spawner = createTab("Spawner")
local settings = createTab("Settings")

-- Home
local homeLogo = addLabel(home, "NØX HUB", 44, THEME.accent)
homeLogo.Font = Enum.Font.GothamBlack
homeLogo.TextSize = 36
local hs = stroke(homeLogo, 1.5, 0.5)
hs.Parent = homeLogo

local gameName = GAME_NAME
pcall(function()
	gameName = MarketplaceService:GetProductInfo(game.PlaceId).Name
end)
addLabel(home, "Game: " .. gameName)
addLabel(home, "Player: " .. player.Name)
local fpsLabel = addLabel(home, "FPS: --")
local statusLabel = addLabel(home, "Status: Active", 22, Color3.fromRGB(120, 255, 160))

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

-- Auto Farm
addLabel(farm, "Auto Farm", 24, THEME.accent)
loopToggle(farm, "Auto Train 2x", "AutoTrain")

-- Pets
addLabel(pets, "Pets", 24, THEME.accent)
loopToggle(pets, "Auto Collect Pets", "AutoCollect")

-- Snipe
addLabel(snipe, "Snipe", 24, THEME.accent)
loopToggle(snipe, "Auto Snipe", "AutoSnipe")

-- Spawner
addLabel(spawner, "Spawner", 24, THEME.accent)
addLabel(spawner, "Choose an animal", 20, THEME.text)

-- Animal names reported for Snipe for Animals.
-- This is a UI selector only; it does not create animals or call game remotes.
local animalNames = {
    "Chick", "Bunny", "Pig", "Sheep", "Horse", "Cow",
    "Fox", "Owl", "Deer", "Bear", "Moose",
    "Zebra", "Hyena", "Rhino", "Giraffe", "Lion",
    "Monkey", "Sloth", "Tapir", "Jaguar", "Gorilla",
    "Fennec", "Vulture", "Mummy", "Cobra",
    "Walrus", "Polar Bear", "Mammoth", "Wendigo",
    "Crocodile", "Witch", "Basilisk"
}

local selectedAnimal = animalNames[1]
local selectedLabel = addLabel(spawner, "Selected: " .. selectedAnimal, 26, THEME.dim)

local animalList = Instance.new("ScrollingFrame")
animalList.Name = "AnimalList"
animalList.Size = UDim2.new(1, 0, 0, 190)
animalList.BackgroundColor3 = THEME.panel
animalList.BorderSizePixel = 0
animalList.ScrollBarThickness = 4
animalList.ScrollBarImageColor3 = THEME.accent
animalList.AutomaticCanvasSize = Enum.AutomaticSize.Y
animalList.CanvasSize = UDim2.new()
animalList.Parent = spawner
corner(animalList, 8)
stroke(animalList, 1, 0.55)

local animalLayout = Instance.new("UIListLayout")
animalLayout.Padding = UDim.new(0, 4)
animalLayout.Parent = animalList

local animalPadding = Instance.new("UIPadding")
animalPadding.PaddingTop = UDim.new(0, 6)
animalPadding.PaddingBottom = UDim.new(0, 6)
animalPadding.PaddingLeft = UDim.new(0, 6)
animalPadding.PaddingRight = UDim.new(0, 6)
animalPadding.Parent = animalList

for _, animalName in ipairs(animalNames) do
    local animalButton = Instance.new("TextButton")
    animalButton.Name = "Animal_" .. animalName:gsub("%W", "")
    animalButton.Size = UDim2.new(1, -4, 0, 30)
    animalButton.BackgroundColor3 = THEME.item
    animalButton.Text = animalName
    animalButton.Font = Enum.Font.GothamMedium
    animalButton.TextSize = 13
    animalButton.TextColor3 = THEME.text
    animalButton.AutoButtonColor = false
    animalButton.Parent = animalList
    corner(animalButton, 6)

    animalButton.MouseButton1Click:Connect(function()
        click()
        selectedAnimal = animalName
        selectedLabel.Text = "Selected: " .. selectedAnimal
        notify("Selected " .. selectedAnimal)
    end)
end

addButton(spawner, "Spawn Selected Animal", function()
    notify("Selected " .. selectedAnimal .. " — spawning needs an authorized server-side function")
end)

-- Settings
addLabel(settings, "Settings", 24, THEME.accent)
addLabel(settings, "Toggle GUI: Right Shift", 22, THEME.dim)
local soundToggle = addToggle(settings, "UI Sounds", function(on) soundOn = on end)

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

local function pathOf(v)
	local path = v.Name
	local p = v.Parent
	local depth = 0
	while p and p ~= player.PlayerGui and depth < 4 do
		path = p.Name .. "/" .. path
		p = p.Parent
		depth += 1
	end
	return path
end

local function hitTest(px, py)
	local hits = {}
	for _, v in ipairs(player.PlayerGui:GetDescendants()) do
		if v:IsA("GuiObject") and v.Visible then
			local ok, visible = pcall(function() return v.Visible and v.AbsoluteSize.X > 0 end)
			if ok and visible then
				local pos, size = v.AbsolutePosition, v.AbsoluteSize
				if px >= pos.X and px <= pos.X + size.X and py >= pos.Y and py <= pos.Y + size.Y then
					table.insert(hits, v)
				end
			end
		end
	end
	table.sort(hits, function(a, b)
		local okA, zA = pcall(function() return a.ZIndex end)
		local okB, zB = pcall(function() return b.ZIndex end)
		return (okA and zA or 0) > (okB and zB or 0)
	end)
	return hits
end

local pickingPosition = false
addButton(settings, "Find Train Button (click it next)", function()
	if pickingPosition then return end
	pickingPosition = true
	notify("Now click the TRAIN button in-game")
	local conn
	conn = UserInputService.InputBegan:Connect(function(input, processed)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			conn:Disconnect()
			pickingPosition = false
			local pos = input.Position
			local hits = hitTest(pos.X, pos.Y)

			if #hits > 0 then
				local lines = {}
				for i = 1, math.min(#hits, 6) do
					local v = hits[i]
					table.insert(lines, v.ClassName .. ": " .. pathOf(v))
				end
				notify(lines[1] or "nothing found")
				print("=== Train button candidates (topmost first) ===")
				print(table.concat(lines, "\n"))
			else
				notify("No visible GUI object found at that click")
				print("No hits at", pos.X, pos.Y)
			end
		end
	end)
end)

addButton(settings, "Destroy GUI", function()
	alive = false
	for k in pairs(running) do running[k] = false end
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
	if input.KeyCode == TOGGLE_KEY then
		click()
		setOpen(not open)
	end
end)

--==================== LAUNCH SEQUENCE ====================
selectTab("Home")

task.spawn(function()
	-- glow pulse on the logo while loading
	local pulsing = true
	task.spawn(function()
		while pulsing do
			tween(logoStroke, 0.7, { Thickness = 6, Transparency = 0.5 }).Completed:Wait()
			tween(logoStroke, 0.7, { Thickness = 2, Transparency = 0.1 }).Completed:Wait()
		end
	end)

	task.wait(2.5)
	pulsing = false

	tween(logo, 0.6, { TextTransparency = 1 })
	tween(logoStroke, 0.6, { Transparency = 1 })
	tween(loadText, 0.6, { TextTransparency = 1 })
	tween(loading, 0.8, { BackgroundTransparency = 1 }).Completed:Wait()
	loading:Destroy()

	setOpen(true)
	notify("NØX HUB loaded. Right Shift to toggle.")
end)
