-- Everything on screen during play: vitals, the Flow wheel, art slots, what to do next, boss bar, nameplates, waypoint, messages.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Disciplines = require(Shared.Data.Disciplines)
local Missions = require(Shared.Data.Missions)
local Ranks = require(Shared.Data.Ranks)
local Statuses = require(Shared.Data.Statuses)
local Net = require(Shared.Net)
local Available = require(Shared.Rules.Available)
local Build = require(Shared.Rules.Build)
local Progression = require(Shared.Rules.Progression)
local Controls = require(script.Parent.Controls)
local Store = require(script.Parent.Store)
local Ui = require(script.Parent.Ui)
local Vfx = require(script.Parent.Vfx)

local Hud = { Track = nil :: string? } -- Track: a marker the player chose with Locate
local C, make, text = Ui.C, Ui.make, Ui.text
local player = Players.LocalPlayer
local world: any
local gui: ScreenGui

local MarkerNames = { Board = "Contract board", Smith = "Smith", Halvane = "Instructor Halvane", Wheelstone_Hamlet = "Hamlet wheelstone", Wheelstone_Wood = "Wood wheelstone", Wheelstone_Chapel = "Chapel wheelstone",
	TrainingYard = "Training yard", SparringRing = "Sparring ring", HamletGate = "Hamlet gate", Ruins = "The ruins", BellGate = "Sunken chapel", BellArena = "The Drowned Bell", BrokenCart = "Broken cart", LakeShore = "Lake shore", Drownwood = "The Drownwood" }
Hud.MarkerNames = MarkerNames

local function character(): Model?
	local model = player.Character
	return if model and model:GetAttribute("Actor") and model.PrimaryPart then model else nil
end

----------------------------------------------------------------------
-- What should I do now? The most useful thing first.
----------------------------------------------------------------------
local function nextSteps(): { { Text: string, Marker: string?, Urgent: boolean? } }
	local char, list = Store.Char, {}
	local run = Store.Extra.Mission
	if run then
		local step = Missions[run.Id].Steps[run.Step]
		local count = if step.Count and step.Count > 1 then "  " .. run.Count .. "/" .. step.Count elseif step.Waves and run.Wave > 0 then "  wave " .. run.Wave .. "/" .. step.Waves else ""
		table.insert(list, { Text = step.Text .. count, Marker = step.Marker or "TrainingYard", Urgent = true })
	end
	if char.StatPoints > 0 then table.insert(list, { Text = "Spend " .. char.StatPoints .. " stat points  [M]" }) end
	local learnable = false
	for id in Build.Art do if Build.canLearn(char, id) then learnable = true break end end
	if learnable then table.insert(list, { Text = "Learn a new art  [M]" }) end
	local up = Ranks[char.Rank + 1]
	if not run then
		if (char.Done.FirstLight or 0) == 0 then
			table.insert(list, { Text = "Speak with Instructor Halvane", Marker = "Halvane", Urgent = true })
		elseif up and up.Trial and Available(char, up.Trial) then
			table.insert(list, { Text = "Take the trial for rank " .. up.Name, Marker = "Halvane", Urgent = true })
		else
			table.insert(list, { Text = "Take a contract from the board", Marker = "Board", Urgent = true })
		end
	end
	if up and up.Trial and not Available(char, up.Trial) then
		local need = {}
		if char.Level < up.TrialLevel then table.insert(need, "level " .. up.TrialLevel) end
		if char.Renown < up.Renown then table.insert(need, char.Renown .. "/" .. up.Renown .. " renown") end
		table.insert(list, { Text = "Next rank, " .. up.Name .. ": " .. table.concat(need, ", ") })
	end
	return list
end

----------------------------------------------------------------------
local toasts, line, lineToken
function Hud.toast(message: string, tone: string?)
	local color = ({ Gain = C.Gold, Bad = C.Blood, Dim = C.Dim })[tone or ""] or C.Bone
	for _, old in toasts:GetChildren() do
		if old:IsA("CanvasGroup") and old:GetAttribute("Text") == message then old:Destroy() end
	end
	local holder = make("CanvasGroup", { AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, GroupTransparency = 1, Parent = toasts })
	holder:SetAttribute("Text", message)
	local box = make("Frame", { AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = C.Ink, BackgroundTransparency = 0.25, Parent = holder }, { Ui.pad(14, 8) })
	make("Frame", { Size = UDim2.new(0, 3, 1, 16), Position = UDim2.fromOffset(-14, -8), BackgroundColor3 = color, Parent = box })
	text(message, 16, { FontFace = Ui.Strong, TextColor3 = color, Parent = box })
	Ui.tween(holder, 0.15, { GroupTransparency = 0 })
	Vfx.sound(if tone == "Gain" then "Gain" else "Click")
	task.delay(3.6, function()
		if not holder.Parent then return end
		Ui.tween(holder, 0.4, { GroupTransparency = 1 })
		task.wait(0.4)
		holder:Destroy()
	end)
end

function Hud.say(message: string)
	lineToken = (lineToken or 0) + 1
	local token = lineToken
	line.Text = message
	Ui.tween(line, 0.2, { TextTransparency = 0, TextStrokeTransparency = 0.5 })
	task.delay(2.5 + #message * 0.045, function()
		if token == lineToken then Ui.tween(line, 0.5, { TextTransparency = 1, TextStrokeTransparency = 1 }) end
	end)
end

local banner
local function announce(title: string, sub: string, color: Color3)
	banner.Title.Text, banner.Sub.Text, banner.Title.TextColor3 = title, sub, color
	banner.GroupTransparency = 1
	Ui.tween(banner, 0.3, { GroupTransparency = 0 })
	local mine = os.clock()
	banner:SetAttribute("At", mine)
	task.delay(3.4, function()
		if banner:GetAttribute("At") == mine then Ui.tween(banner, 0.6, { GroupTransparency = 1 }) end
	end)
end

----------------------------------------------------------------------
-- Names over heads
----------------------------------------------------------------------
local plates: { [Model]: any } = {}
local function plate(model: Model)
	if plates[model] or model == player.Character then return end
	local head = model:FindFirstChild("Head")
	if not head or not model:GetAttribute("Actor") then return end
	local tag = make("BillboardGui", { Name = "Plate", Size = UDim2.fromOffset(170, 46), StudsOffsetWorldSpace = Vector3.new(0, 2.6 * model:GetScale(), 0), AlwaysOnTop = true, LightInfluence = 0, MaxDistance = 90, Adornee = head, ResetOnSpawn = false, Parent = gui.Parent })
	local title = text(string.format("%s  <font color='#a09688'>%d</font>", model:GetAttribute("Title") or "", model:GetAttribute("Level") or 1), 15, { FontFace = Ui.Strong, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.5, Size = UDim2.new(1, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.None, Parent = tag })
	local health, set = Ui.bar({ Size = UDim2.new(0.8, 0, 0, 6), Position = UDim2.new(0.1, 0, 0, 20), Parent = tag }, C.Blood)
	local guard, setGuard = Ui.bar({ Size = UDim2.new(0.8, 0, 0, 3), Position = UDim2.new(0.1, 0, 0, 27), Parent = tag }, C.Bone)
	local marks = text("", 13, { FontFace = Ui.Strong, Position = UDim2.fromOffset(0, 31), TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.5, Parent = tag })
	local item = { tag = tag, title = title, health = health, set = set, guard = guard, setGuard = setGuard, marks = marks, humanoid = model:FindFirstChildOfClass("Humanoid") }
	plates[model] = item
	model.Destroying:Once(function()
		plates[model] = nil
		tag:Destroy()
	end)
end

local function statusText(model: Model): string
	local out = {}
	for id in string.gmatch(model:GetAttribute("Statuses") or "", "[^,]+") do
		if Statuses[id] then table.insert(out, string.format("<font color='#%s'>%s</font>", Statuses[id].Color:ToHex(), id)) end
	end
	return table.concat(out, "  ")
end

----------------------------------------------------------------------
function Hud.start()
	world = workspace:WaitForChild("World")
	gui = Ui.screen("Hud", 1)
	local root = make("Frame", { Name = "Root", Size = UDim2.fromScale(1, 1), Visible = false, Parent = gui })
	local touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

	-- vitals, bottom left (top left on touch, where the thumbstick needs the corner)
	local vitals = make("Frame", { Size = UDim2.fromOffset(370, 116), AnchorPoint = Vector2.new(0, if touch then 0 else 1), Position = if touch then UDim2.fromOffset(20, 52) else UDim2.new(0, 24, 1, -22), Parent = root })
	local wheel = make("Frame", { Size = UDim2.fromOffset(104, 104), Position = UDim2.fromOffset(0, 6), Parent = vitals })
	make("Frame", { Size = UDim2.fromOffset(62, 62), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = C.Ink, BackgroundTransparency = 0.15, Parent = wheel }, { make("UICorner", { CornerRadius = UDim.new(0.5, 0) }), make("UIStroke", { Color = C.Line, Thickness = 2 }) })
	local level = text("1", 27, { FontFace = Ui.Title, Size = UDim2.fromScale(1, 1), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 3, Parent = wheel })
	local spokes = {}
	for i = 1, 10 do
		local angle = (i - 1) * 36
		local r = math.rad(angle)
		spokes[i] = make("Frame", { Size = UDim2.fromOffset(9, 15), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, math.sin(r) * 43, 0.5, -math.cos(r) * 43), Rotation = angle, BackgroundColor3 = C.Raised, Parent = wheel }, { make("UIStroke", { Color = C.Line, Thickness = 1 }) })
	end
	local bars = make("Frame", { Size = UDim2.fromOffset(250, 112), Position = UDim2.fromOffset(116, 4), Parent = vitals }, { Ui.list(5) })
	local nameLabel = text("", 17, { FontFace = Ui.Title, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false, TextStrokeTransparency = 0.7, Parent = bars })
	local healthBar, setHealth = Ui.bar({ Size = UDim2.fromOffset(250, 20), LayoutOrder = 1, Parent = bars }, C.Blood)
	local healthText = text("", 14, { FontFace = Ui.Strong, Size = UDim2.fromScale(1, 1), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, TextStrokeTransparency = 0.6, ZIndex = 4, Parent = healthBar })
	local chakraBar, setChakra = Ui.bar({ Size = UDim2.fromOffset(222, 14), LayoutOrder = 2, Parent = bars }, Color3.fromRGB(92, 146, 214))
	local chakraText = text("", 12, { FontFace = Ui.Strong, Size = UDim2.fromScale(1, 1), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, TextStrokeTransparency = 0.6, ZIndex = 4, Parent = chakraBar })
	local _, setStamina = Ui.bar({ Size = UDim2.fromOffset(194, 7), LayoutOrder = 3, Parent = bars }, C.Good)
	local _, setGuard = Ui.bar({ Size = UDim2.fromOffset(194, 7), LayoutOrder = 4, Parent = bars }, C.Bone)
	local statusLabel = text("", 14, { FontFace = Ui.Strong, LayoutOrder = 5, TextStrokeTransparency = 0.6, Parent = bars })

	-- arts, bottom centre
	local slots = make("Frame", { Size = UDim2.fromOffset(5 * 80 + 4 * 10, 104), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, if touch then -90 else 0, 1, -24), Parent = root })
	local slotItems = {}
	for i = 1, Config.Loadout do
		local button = make("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(80, 80), Position = UDim2.fromOffset((i - 1) * 90, 0), BackgroundColor3 = C.Ink, BackgroundTransparency = 0.2, ClipsDescendants = true, Parent = slots })
		local stroke = make("UIStroke", { Color = C.Line, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = button })
		text(if touch then "" else tostring(i), 13, { FontFace = Ui.Strong, TextColor3 = C.Dim, Position = UDim2.fromOffset(6, 3), Size = UDim2.fromOffset(20, 14), ZIndex = 4, Parent = button })
		local name = text("", 14, { FontFace = Ui.Strong, Size = UDim2.new(1, -8, 1, -16), Position = UDim2.fromOffset(4, 12), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 3, Parent = button })
		local cost = text("", 12, { TextColor3 = Color3.fromRGB(140, 184, 236), Position = UDim2.new(0, 0, 0, 3), Size = UDim2.new(1, -6, 0, 14), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4, Parent = button })
		local base = make("Frame", { Size = UDim2.new(1, 0, 0, 3), Position = UDim2.new(0, 0, 1, -3), BackgroundColor3 = C.Line, ZIndex = 3, Parent = button })
		local cover = make("Frame", { Size = UDim2.fromScale(1, 0), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), BackgroundColor3 = C.Black, BackgroundTransparency = 0.35, ZIndex = 5, Parent = button })
		local wait = text("", 24, { FontFace = Ui.Title, Size = UDim2.fromScale(1, 1), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 6, Parent = button })
		make("InputBinding", { UIButton = button, Parent = Controls.Actions["Art" .. i] })
		slotItems[i] = { button = button, name = name, cost = cost, base = base, cover = cover, wait = wait, stroke = stroke }
	end
	local _, setXp = Ui.bar({ Size = UDim2.new(1, 0, 0, 6), Position = UDim2.fromOffset(0, 88), Parent = slots }, C.Gold)
	if not touch then
		text("LMB strike   R heavy   F block   Q dash   Shift sprint   Space+LMB launch   J sense   M menu", 13, { TextColor3 = C.Dim, TextStrokeTransparency = 0.7, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -24, 1, -22), Size = UDim2.fromOffset(300, 34), Parent = root })
	else
		for _, spec in { { "Light", "Strike", 96, -92, -110 }, { "Heavy", "Heavy", 68, -196, -76 }, { "Block", "Block", 68, -196, -160 }, { "Dash", "Dash", 68, -40, -208 }, { "Sprint", "Run", 56, -128, -224 } } do
			local b = make("TextButton", { Text = spec[2], TextSize = 15, FontFace = Ui.Strong, TextColor3 = C.Bone, BackgroundColor3 = C.Ink, BackgroundTransparency = 0.3, Size = UDim2.fromOffset(spec[3], spec[3]), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, spec[4], 1, spec[5]), Parent = root }, { make("UICorner", { CornerRadius = UDim.new(0.5, 0) }), make("UIStroke", { Color = C.Line, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })
			make("InputBinding", { UIButton = b, Parent = Controls.Actions[spec[1]] })
		end
		for i, spec in { { "Menu", "Menu" }, { "Sense", "Sense" } } do
			local b = Ui.button(spec[2], { Size = UDim2.fromOffset(74, 40), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20 - (i - 1) * 84, 0, 96), Parent = root }, function() end)
			make("InputBinding", { UIButton = b, Parent = Controls.Actions[spec[1]] })
		end
	end

	-- what next, top left
	local todo = make("Frame", { Size = UDim2.fromOffset(330, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = if touch then UDim2.fromOffset(20, 176) else UDim2.fromOffset(24, 64), BackgroundColor3 = C.Ink, BackgroundTransparency = 0.45, Parent = root }, { Ui.pad(14, 10), Ui.list(6) })
	-- purse and rank, top right
	local purse = text("", 16, { FontFace = Ui.Strong, TextXAlignment = Enum.TextXAlignment.Right, TextStrokeTransparency = 0.6, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 52), Size = UDim2.fromOffset(340, 22), Parent = root })

	-- boss, top centre
	local boss = make("Frame", { Size = UDim2.fromOffset(520, 60), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 56), Visible = false, Parent = root })
	local bossName = text("", 22, { FontFace = Ui.Title, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.5, Parent = boss })
	local _, setBoss = Ui.bar({ Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 30), Parent = boss }, C.Blood)
	local _, setBossGuard = Ui.bar({ Size = UDim2.new(0.6, 0, 0, 5), Position = UDim2.new(0.2, 0, 0, 47), Parent = boss }, C.Bone)

	toasts = make("Frame", { Size = UDim2.fromOffset(300, 300), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, if touch then 150 else 96), Parent = gui }, { Ui.list(8) })
	line = text("", 21, { FontFace = Font.fromEnum(Enum.Font.Merriweather), TextTransparency = 1, TextStrokeTransparency = 1, TextXAlignment = Enum.TextXAlignment.Center, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -160), Size = UDim2.fromOffset(680, 0), Parent = gui })
	banner = make("CanvasGroup", { Size = UDim2.fromOffset(760, 110), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3), BackgroundTransparency = 1, GroupTransparency = 1, Parent = gui })
	text("", 44, { Name = "Title", FontFace = Ui.Title, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.6, Parent = banner })
	text("", 18, { Name = "Sub", TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, 62), TextStrokeTransparency = 0.6, Parent = banner })

	-- hits in a row
	local combo = make("Frame", { Size = UDim2.fromOffset(160, 74), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -60, 0.48, 0), Visible = false, Parent = root })
	local comboCount = text("", 42, { FontFace = Ui.Title, TextXAlignment = Enum.TextXAlignment.Right, TextStrokeTransparency = 0.5, Parent = combo })
	local comboText = text("", 15, { FontFace = Ui.Strong, TextColor3 = C.Gold, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.fromOffset(0, 48), TextStrokeTransparency = 0.5, Parent = combo })
	local hits, lastHit, beat = 0, 0, 0
	Controls.OnCombo = function()
		local now = os.clock()
		hits = if now - lastHit < 2 then hits + 1 else 1
		lastHit = now
		comboCount.Text = hits .. (if hits == 1 then " hit" else " hits")
	end

	-- the beat: a ring that closes on the moment the next strike can start
	local ring = make("Frame", { Size = UDim2.fromOffset(30, 30), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.62), Visible = false, Parent = root }, { make("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
	local ringStroke = make("UIStroke", { Color = C.Bone, Thickness = 2, Parent = ring })
	make("Frame", { Size = UDim2.fromOffset(30, 30), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = ring }, { make("UICorner", { CornerRadius = UDim.new(0.5, 0) }), make("UIStroke", { Color = C.Line, Thickness = 1.5 }) })
	local ringAt, ringSpan = 0, 1
	Controls.OnReady = function(at, span) ringAt, ringSpan = at, span end

	-- waypoint
	local way = make("BillboardGui", { Name = "Waypoint", Size = UDim2.fromOffset(200, 54), AlwaysOnTop = true, LightInfluence = 0, ResetOnSpawn = false, Enabled = false, Parent = gui.Parent })
	make("Frame", { Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Rotation = 45, BackgroundColor3 = C.Gold, Parent = way })
	local wayText = text("", 14, { FontFace = Ui.Strong, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.4, Position = UDim2.fromOffset(0, 18), Parent = way })
	local wayMarker: string? = nil

	Store.Toast = Hud.toast
	Store.onChange(function()
		local char = Store.Char
		root.Visible = char ~= nil
		if not char then way.Enabled = false return end
		level.Text, nameLabel.Text = tostring(char.Level), char.Name
		purse.Text = string.format("%s   <font color='#dab46c'>%d marks</font>   <font color='#a09688'>%d renown</font>", Ranks[char.Rank].Name, char.Marks, char.Renown)
		setXp(char.XP / Progression.xpFor(char.Level))
		for i, slot in slotItems do
			local art = Build.Art[char.Loadout[i]]
			slot.name.Text, slot.cost.Text = if art then art.Name else "", if art then tostring(art.Cost) else ""
			slot.base.BackgroundColor3 = if art and art.Force then Disciplines[art.Force].Color elseif art then Build.Lineage[char.Lineage].Mark else C.Line
			slot.button.BackgroundTransparency = if art then 0.2 else 0.6
		end
		Ui.clear(todo)
		local steps = nextSteps()
		text(if Store.Extra.Mission then Missions[Store.Extra.Mission.Id].Name else "Next", 17, { FontFace = Ui.Title, TextColor3 = C.Gold, Parent = todo })
		for i, step in steps do text((if step.Urgent then "" else "<font color='#a09688'>") .. step.Text .. (if step.Urgent then "" else "</font>"), 16, { LayoutOrder = i, Parent = todo }) end
		if Store.Extra.Temporary then text("Not saved: this place has no data store access yet.", 13, { TextColor3 = C.Blood, LayoutOrder = 99, Parent = todo }) end
		wayMarker = nil
		for _, step in steps do if step.Marker then wayMarker = step.Marker break end end
		-- only the things this player still has to find can be used
		local run = Store.Extra.Mission
		local set = run and Missions[run.Id].Steps[run.Step].Set
		for _, folder in world.Sets:GetChildren() do
			for _, part in folder:GetChildren() do
				local prompt = part:FindFirstChildOfClass("ProximityPrompt")
				if prompt then prompt.Enabled = folder.Name == set and not table.find(run.Found, part) end
			end
		end
	end)

	Controls.Sense = function()
		local run = Store.Extra.Mission
		local set = run and Missions[run.Id].Steps[run.Step].Set
		if not set then return Hud.toast("Nothing here is calling to you", "Dim") end
		for _, part in world.Sets[set]:GetChildren() do
			if table.find(run.Found, part) then continue end
			local glow = make("BillboardGui", { Size = UDim2.fromOffset(26, 26), AlwaysOnTop = true, LightInfluence = 0, Adornee = part, MaxDistance = 220, Parent = gui.Parent })
			make("Frame", { Size = UDim2.fromScale(0.6, 0.6), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Rotation = 45, BackgroundColor3 = C.Teal, Parent = glow })
			task.delay(6, glow.Destroy, glow)
		end
		Vfx.sound("Gain", nil, 0.7)
	end

	Net.Push.OnClientEvent:Connect(function(kind, a, b, c)
		if kind == "Toast" then Hud.toast(a, b)
		elseif kind == "Line" then Hud.say(a)
		elseif kind == "Beat" then beat = a
		elseif kind == "Level" then announce("Level " .. a, "+" .. Config.Points.PerLevel .. " stat points   +1 art point", C.Gold)
		elseif kind == "Rank" then task.delay(4.6, announce, Ranks[a].Name, Ranks[a].Unlocks, C.Teal) -- after the scene
		elseif kind == "Died" then announce("The wheel turns", "You wake at the last wheelstone you touched", C.Blood)
		elseif kind == "Mission" then
			if a == "Done" then announce(b, if c then "Contract complete   fresh contract +40%" else "Contract complete", C.Gold) else announce(b, "Contract failed", C.Blood) end
		end
	end)

	local function watch(folder: Instance)
		for _, model in folder:GetChildren() do plate(model) end
		folder.ChildAdded:Connect(function(model) task.delay(0.2, plate, model) end)
	end
	task.spawn(function() watch(workspace:WaitForChild("Enemies")) end)
	local function watchPlayer(other)
		other.CharacterAdded:Connect(function(model) task.delay(1.5, plate, model) end)
		if other.Character then plate(other.Character) end
	end
	for _, other in Players:GetPlayers() do if other ~= player then watchPlayer(other) end end
	Players.PlayerAdded:Connect(watchPlayer)

	local wasHealth = 0
	RunService.RenderStepped:Connect(function()
		local model = character()
		if not model or not Store.Char then return end
		local now = os.clock()
		local humanoid = model:FindFirstChildOfClass("Humanoid")
		if not humanoid then return end
		local health = humanoid.Health
		if health < wasHealth - 3 then Vfx.hurtFlash() end
		wasHealth = health
		setHealth(health / humanoid.MaxHealth)
		healthText.Text = string.format("%d / %d", math.ceil(health), humanoid.MaxHealth)
		local function share(key) return (model:GetAttribute(key) or 0) / (model:GetAttribute("Max" .. key) or 1) end
		setChakra(share("Chakra"))
		chakraText.Text = string.format("%d", model:GetAttribute("Chakra") or 0)
		setStamina(share("Stamina"))
		setGuard(share("Guard"))
		statusLabel.Text = statusText(model)
		local flow = (model:GetAttribute("Flow") or 0) / Config.Flow.Max * 10
		for i, spoke in spokes do spoke.BackgroundColor3 = C.Raised:Lerp(C.Teal, math.clamp(flow - i + 1, 0, 1)) end
		for i, slot in slotItems do
			local art = Build.Art[Store.Char.Loadout[i]]
			local cooldown = art and Controls.Cooldowns[art.Id]
			local left = if cooldown then cooldown.ends - now else 0
			slot.cover.Size = UDim2.fromScale(1, if left > 0 then left / (cooldown.ends - cooldown.from) else 0)
			slot.wait.Text = if left > 0 then (if left > 3 then tostring(math.ceil(left)) else string.format("%.1f", left)) else ""
			local ready = art and left <= 0 and (model:GetAttribute("Chakra") or 0) >= art.Cost and flow * 10 >= (art.Flow or 0)
			slot.name.TextTransparency = if ready then 0 else 0.5
			slot.stroke.Color = if ready then C.Bone else C.Line
		end
		combo.Visible = now - lastHit < 2
		if not combo.Visible then beat = 0 end
		comboText.Text = if beat > 0 then "on the beat x" .. beat else ""
		local wait = ringAt - now
		ring.Visible = Store.Settings.Beat and wait > -Config.Combat.BeatLate and now - lastHit < 1.2
		if ring.Visible then
			ringStroke.Color = if wait <= Config.Combat.BeatEarly then C.Gold else C.Bone
			ring.Size = UDim2.fromOffset(30 + 46 * math.max(0, wait / ringSpan), 30 + 46 * math.max(0, wait / ringSpan))
		end
		-- waypoint
		local target = Hud.Track or wayMarker
		local part = target and world.Markers:FindFirstChild(target)
		way.Enabled = part ~= nil
		if part then
			local distance = (part.Position - model.PrimaryPart.Position).Magnitude
			local close = math.max(18, part.Size.X / 2)
			way.Adornee, way.StudsOffsetWorldSpace = part, Vector3.new(0, 8, 0)
			wayText.Text = (MarkerNames[target] or target) .. "\n" .. math.floor(distance) .. " studs"
			if distance < close then
				way.Enabled = false
				if Hud.Track then Hud.Track = nil end
			end
		end
		-- names, and the nearest boss
		local found
		for other, item in plates do
			local h = item.humanoid
			local isBoss = other:GetAttribute("Boss")
			if isBoss and h.Health > 0 and other.PrimaryPart and (other.PrimaryPart.Position - model.PrimaryPart.Position).Magnitude < 160 then found = item end
			item.tag.Enabled = not isBoss and h.Health > 0
			if not item.tag.Enabled then continue end
			item.set(h.Health / h.MaxHealth)
			item.setGuard((other:GetAttribute("Guard") or 0) / (other:GetAttribute("MaxGuard") or 1))
			local fighting = h.Health < h.MaxHealth or other:GetAttribute("InCombat")
			item.health.Visible, item.guard.Visible = fighting, fighting
			item.marks.Text = statusText(other)
		end
		boss.Visible = found ~= nil
		if found then
			local other = found.humanoid.Parent
			bossName.Text = other:GetAttribute("Title")
			setBoss(found.humanoid.Health / found.humanoid.MaxHealth)
			setBossGuard((other:GetAttribute("Guard") or 0) / (other:GetAttribute("MaxGuard") or 1))
		end
	end)
end

return Hud
