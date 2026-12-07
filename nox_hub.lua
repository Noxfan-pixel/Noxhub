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
