-- The creation screen: seven steps, a live body to look at, and a point budget. The server rolls the lineages and checks every choice again.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local Data = require(Shared.Data.Creation)
local Disciplines = require(Shared.Data.Disciplines)
local Looks = require(Shared.Looks)
local Build = require(Shared.Rules.Build)
local Menus = require(script.Parent.Menus)
local Store = require(script.Parent.Store)
local Ui = require(script.Parent.Ui)

local Creation = {}
local C, make, text = Ui.C, Ui.make, Ui.text
local STEPS = { "Lineage", "Discipline", "Origin", "Appearance", "Boons", "Burdens", "Name" }
local HINTS = {
	Lineage = "Three bloodlines answered. Rarer ones cost points you could spend on boons.",
	Discipline = "The force you shape. You can hold a second one much later.",
	Origin = "What you did before the road.",
	Appearance = "How the Lowmere will know you.",
	Boons = "Small advantages, bought with points.",
	Burdens = "Weaknesses that give points back, up to six.",
	Name = "The last thing to choose.",
}
local STAGE = CFrame.new(0, 4000, 0)
local gui, left, right, budget, stepRow, stage, camera
local step, pick, model, nameBox, busy = 1, nil :: any, nil :: Model?, nil :: any, false
local redraw

local function randomLook()
	local rng = Random.new()
	local function one(list) return rng:NextInteger(1, #list) end
	return { Skin = one(Data.Skins), HairColor = one(Data.HairColors), Eyes = one(Data.EyeColors), Color = one(Data.OutfitColors), Hair = one(Data.Hairs), Face = one(Data.Faces), Outfit = one(Data.Outfits), Accessory = 1 }
end

local bodyToken = 0
local function body()
	bodyToken += 1
	local token = bodyToken
	task.spawn(function()
		task.wait(0.05) -- several choices in one frame make one body
		if token ~= bodyToken then return end
		local new = Looks.rig(Looks.describe(pick.Look))
		if token ~= bodyToken or not gui.Enabled then return new:Destroy() end
		Looks.dress(new, pick.Look, Build.Lineage[pick.Lineage].Mark)
		if pick.Origin == "Deserter" then Looks.arm(new, "Blade") end
		new.PrimaryPart.Anchored = true
		new:FindFirstChildOfClass("Humanoid").DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		if model then model:Destroy() end
		model = new
		new:PivotTo(STAGE * CFrame.new(0, 3.2, 0))
		new.Parent = stage
		local animate = new:FindFirstChild("Animate")
		local idle = animate and animate:FindFirstChild("idle")
		local animation = idle and idle:FindFirstChildOfClass("Animation")
		if animation then new:FindFirstChildOfClass("Humanoid"):FindFirstChildOfClass("Animator"):LoadAnimation(animation):Play() end
	end)
end

local function light()
	local color = Disciplines[pick.Discipline].Color
	for _, item in stage:GetDescendants() do if item:IsA("PointLight") and item.Name == "Force" then item.Color = color end end
	stage.Ring.Color = color
end

-- One option in the left list. The title is the whole choice, the details are on the right.
local function option(title: string, sub: string, color: Color3?, on: boolean, run: () -> ())
	local button = make("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 62), BackgroundColor3 = if on then C.Raised else C.Ink, BackgroundTransparency = if on then 0 else 0.35, Parent = left })
	make("UIStroke", { Color = if on then C.Gold else C.Line, Thickness = if on then 2 else 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = button })
	make("Frame", { Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = color or C.Line, Parent = button })
	text(title, 18, { FontFace = Ui.Strong, Position = UDim2.fromOffset(16, 9), Size = UDim2.new(1, -24, 0, 20), Parent = button })
	text(sub, 14, { TextColor3 = C.Dim, Position = UDim2.fromOffset(16, 33), Size = UDim2.new(1, -24, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false, Parent = button })
	button.Activated:Connect(function()
		run()
		redraw()
	end)
end

local function toggles(list, chosen, prefix: string, key: string, color: Color3)
	for _, item in list do
		local at = table.find(chosen, item.Id)
		option(item.Name .. "   " .. prefix .. item[key], item.Text, color, at ~= nil, function()
			if at then table.remove(chosen, at) return end
			table.insert(chosen, item.Id)
			local ok, why = Build.checkBudget(pick.Lineage, pick.Boons, pick.Burdens)
			if not ok then
				table.remove(chosen)
				Store.Toast(why, "Bad")
			end
		end)
	end
end

local Steps = {}
function Steps.Lineage()
	for _, id in Store.Extra.Rolls do
		local lineage = Build.Lineage[id]
		option(id, lineage.Rarity .. ", costs " .. Data.RarityCost[lineage.Rarity], Ui.Rarity[lineage.Rarity], pick.Lineage == id, function()
			pick.Lineage = id
			pick.Boons, pick.Burdens = {}, {}
			body()
		end)
	end
end
function Steps.Discipline()
	for _, force in { "Flame", "Tide", "Gale", "Stone", "Storm", "Nature" } do
		option(force, Disciplines[force].Text, Disciplines[force].Color, pick.Discipline == force, function()
			pick.Discipline = force
			light()
		end)
	end
end
function Steps.Origin()
	for _, origin in Data.Origins do
		option(origin.Id, origin.Text, C.Line, pick.Origin == origin.Id, function()
			pick.Origin = origin.Id
			body()
		end)
	end
end
function Steps.Appearance()
	for _, row in { { "Hair", "Hair", Data.Hairs }, { "HairColor", "Hair colour", Data.HairColors }, { "Face", "Face", Data.Faces }, { "Eyes", "Eyes", Data.EyeColors }, { "Skin", "Skin", Data.Skins }, { "Outfit", "Clothes", Data.Outfits }, { "Color", "Cloth", Data.OutfitColors }, { "Accessory", "Accessory", Data.Accessories } } do
		local key, name, list = row[1], row[2], row[3]
		local frame = make("Frame", { Size = UDim2.new(1, 0, 0, 48), Parent = left })
		text(name, 16, { FontFace = Ui.Strong, Size = UDim2.fromOffset(100, 48), AutomaticSize = Enum.AutomaticSize.None, TextYAlignment = Enum.TextYAlignment.Center, Parent = frame })
		local value = list[pick.Look[key]]
		local function turn(by) return function()
			pick.Look[key] = (pick.Look[key] - 1 + by) % #list + 1
			body()
			redraw()
		end end
		Ui.button("<", { Size = UDim2.fromOffset(40, 40), Position = UDim2.fromOffset(104, 4), Parent = frame }, turn(-1))
		if typeof(value) == "Color3" then
			make("Frame", { Size = UDim2.fromOffset(120, 28), Position = UDim2.fromOffset(152, 10), BackgroundColor3 = value, Parent = frame }, { make("UIStroke", { Color = C.Line }) })
		else
			text(value, 16, { TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromOffset(120, 48), Position = UDim2.fromOffset(152, 0), AutomaticSize = Enum.AutomaticSize.None, TextYAlignment = Enum.TextYAlignment.Center, Parent = frame })
		end
		Ui.button(">", { Size = UDim2.fromOffset(40, 40), Position = UDim2.fromOffset(280, 4), Parent = frame }, turn(1))
	end
	Ui.button("Surprise me", { Size = UDim2.fromOffset(180, 38), Parent = left }, function()
		pick.Look = randomLook()
		body()
		redraw()
	end)
end
function Steps.Boons() toggles(Data.Boons, pick.Boons, "costs ", "Cost", C.Good) end
function Steps.Burdens() toggles(Data.Burdens, pick.Burdens, "gives ", "Refund", C.Blood) end
function Steps.Name()
	nameBox = make("TextBox", { Size = UDim2.new(1, 0, 0, 50), BackgroundColor3 = C.Ink, BackgroundTransparency = 0.2, TextColor3 = C.Bone, PlaceholderText = "3 to 16 letters", PlaceholderColor3 = C.Dim, Text = pick.Name, TextSize = 22, FontFace = Ui.Title, ClearTextOnFocus = false, Parent = left }, { make("UIStroke", { Color = C.Gold, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })
	nameBox:GetPropertyChangedSignal("Text"):Connect(function() pick.Name = nameBox.Text end)
	text("Other players will see this name. You can delete the character and start again from Settings.", 15, { TextColor3 = C.Dim, Parent = left })
end

local function detail()
	Ui.clear(right)
	local current = STEPS[step]
	local lineage, discipline = Build.Lineage[pick.Lineage], Disciplines[pick.Discipline]
	if current == "Discipline" then
		text(pick.Discipline, 26, { FontFace = Ui.Title, TextColor3 = discipline.Color, Parent = right })
		text(discipline.Text, 16, { Parent = right })
		for _, art in discipline.Arts do
			text("<b>" .. art.Name .. "</b>  <font color='#a09688'>" .. art.Tier .. "</font>\n" .. art.Text, 15, { Parent = right })
		end
	elseif current == "Lineage" then
		text(lineage.Id, 26, { FontFace = Ui.Title, TextColor3 = Ui.Rarity[lineage.Rarity], Parent = right })
		text("<i>" .. lineage.Epithet .. "</i>", 16, { TextColor3 = C.Dim, Parent = right })
		text("<b>Always</b>  " .. Menus.modText(lineage.Mods), 16, { Parent = right })
		text("<b>Trait</b>  " .. lineage.Trait.Text, 16, { Parent = right })
		text("<b>" .. lineage.Art.Name .. "</b>  " .. lineage.Art.Text, 16, { Parent = right })
		text("<b>Sign</b>  " .. lineage.Sign, 16, { Parent = right })
		text("<b>Awakening</b>  " .. lineage.Awakening.Name .. ". " .. lineage.Awakening.Change .. ". Comes in a later milestone.", 16, { TextColor3 = C.Dim, Parent = right })
	else
		text("Your build", 24, { FontFace = Ui.Title, TextColor3 = C.Gold, Parent = right })
		text("<b>Lineage</b>  " .. pick.Lineage .. ", " .. lineage.Rarity, 16, { Parent = right })
		text("<b>Discipline</b>  " .. pick.Discipline, 16, { Parent = right })
		text("<b>Origin</b>  " .. pick.Origin, 16, { Parent = right })
		for _, id in pick.Boons do text(Build.Boon[id].Name .. "  " .. Build.Boon[id].Text, 15, { TextColor3 = C.Good, Parent = right }) end
		for _, id in pick.Burdens do text(Build.Burden[id].Name .. "  " .. Build.Burden[id].Text, 15, { TextColor3 = C.Blood, Parent = right }) end
		local d = Build.derive(Build.newCharacter(pick))
		text(string.format("Health %d   Chakra %d   Stamina %d   Guard %d", d.Health, d.Chakra, d.Stamina, d.Guard), 16, { TextColor3 = C.Dim, Parent = right })
	end
end

local nextButton
function redraw()
	Ui.clear(left)
	Ui.clear(stepRow)
	text(HINTS[STEPS[step]], 16, { TextColor3 = C.Dim, Parent = left })
	Steps[STEPS[step]]()
	detail()
	local points = Build.checkBudget(pick.Lineage, pick.Boons, pick.Burdens) or 0
	budget.Text = points .. (if points == 1 then " point left" else " points left")
	for i, name in STEPS do
		make("TextButton", { Text = i .. "  " .. name, TextSize = 16, FontFace = Ui.Strong, TextColor3 = if i == step then C.Gold elseif i < step then C.Bone else C.Dim, BackgroundTransparency = 1, Size = UDim2.fromOffset(118, 36), LayoutOrder = i, Parent = stepRow }).Activated:Connect(function()
			step = i
			redraw()
		end)
	end
	nextButton.Text = if step == #STEPS then "Begin" else "Next"
end

local function finish()
	if busy then return end
	busy = true
	nextButton.Text = "Waking up..."
	local ok = Store.request("Create", pick)
	busy = false
	if not ok then nextButton.Text = "Begin" end
end

local function buildStage()
	stage = make("Model", { Name = "CreationStage" })
	local function part(name, size, cf, color, material, shape)
		return make("Part", { Name = name, Anchored = true, CanCollide = false, Size = size, CFrame = STAGE * cf, Color = color, Material = material, Shape = shape or Enum.PartType.Block, TopSurface = Enum.SurfaceType.Smooth, Parent = stage })
	end
	local turn = CFrame.Angles(0, 0, math.rad(90))
	part("Floor", Vector3.new(1, 26, 26), CFrame.new(0, -0.5, 0) * turn, Color3.fromRGB(44, 40, 48), Enum.Material.Slate, Enum.PartType.Cylinder)
	part("Ring", Vector3.new(0.3, 9, 9), CFrame.new(0, -0.05, 0) * turn, C.Teal, Enum.Material.Neon, Enum.PartType.Cylinder)
	part("Disc", Vector3.new(0.3, 8.6, 8.6), CFrame.new(0, 0, 0) * turn, Color3.fromRGB(54, 50, 58), Enum.Material.Slate, Enum.PartType.Cylinder)
	part("Back", Vector3.new(90, 60, 1), CFrame.new(0, 14, 24), Color3.fromRGB(16, 15, 21), Enum.Material.SmoothPlastic).CastShadow = false
	for i = 0, 11 do -- the broken wheel behind the character
		if i ~= 2 then part("Rim", Vector3.new(4.4, 1.6, 1.2), CFrame.new(0, 7, 14) * CFrame.Angles(0, 0, math.rad(i * 30)) * CFrame.new(0, 8, 0), Color3.fromRGB(70, 64, 70), Enum.Material.Slate) end
		if i % 2 == 0 then part("Spoke", Vector3.new(0.5, 7, 0.5), CFrame.new(0, 7, 14) * CFrame.Angles(0, 0, math.rad(i * 30)) * CFrame.new(0, 4, 0), Color3.fromRGB(96, 84, 70), Enum.Material.Wood) end
	end
	for _, spec in { { "Key", Vector3.new(-6, 8, -9), Color3.fromRGB(255, 226, 190), 0.6 }, { "Force", Vector3.new(7, 6, 6), C.Teal, 1.1 }, { "Force", Vector3.new(-7, 5, 7), C.Teal, 0.9 } } do
		local lamp = part("Lamp", Vector3.one, CFrame.new(spec[2]), Color3.new(), Enum.Material.SmoothPlastic)
		lamp.Transparency = 1
		make("PointLight", { Name = spec[1], Color = spec[3], Range = 26, Brightness = spec[4], Parent = lamp })
	end
end

local function open()
	pick = { Name = "", Origin = "Ferryborn", Lineage = Store.Extra.Rolls[1], Discipline = "Flame", Boons = {}, Burdens = {}, Look = randomLook() }
	step = 1
	gui.Enabled = true
	stage.Parent = workspace
	body()
	light()
	redraw()
	if camera then camera:Disconnect() end
	local from = os.clock()
	camera = RunService.RenderStepped:Connect(function()
		local cam = workspace.CurrentCamera
		cam.CameraType = Enum.CameraType.Scriptable
		cam.FieldOfView = 40
		local near = STEPS[step] == "Appearance"
		local goal = STAGE * CFrame.lookAt(Vector3.new(0, if near then 5 else 4.6, if near then -8.5 else -13), Vector3.new(0, if near then 4.4 else 3.6, 0))
		cam.CFrame = if os.clock() - from < 0.1 then goal else cam.CFrame:Lerp(goal, 0.12)
		if model and model.PrimaryPart then model:PivotTo(STAGE * CFrame.new(0, model.PrimaryPart.Size.Y / 2 + model:FindFirstChildOfClass("Humanoid").HipHeight + 0.15, 0) * CFrame.Angles(0, math.sin((os.clock() - from) * 0.4) * 0.5, 0)) end
	end)
end

local function close()
	gui.Enabled = false
	bodyToken += 1
	if camera then camera:Disconnect() end
	camera = nil
	if model then model:Destroy() end
	model = nil
	stage.Parent = nil
	local cam = workspace.CurrentCamera
	cam.CameraType, cam.FieldOfView = Enum.CameraType.Custom, 70
end

function Creation.start()
	gui = Ui.screen("Creation", 10)
	gui.Enabled = false
	buildStage()
	local top = make("Frame", { Size = UDim2.new(1, 0, 0, 92), BackgroundColor3 = C.Ink, BackgroundTransparency = 0.25, Parent = gui })
	text("CHAKRA", 30, { FontFace = Ui.Title, TextColor3 = C.Gold, Position = UDim2.fromOffset(34, 46), Size = UDim2.fromOffset(180, 34), Parent = top })
	stepRow = make("Frame", { Size = UDim2.fromOffset(840, 36), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 10, 0, 48), Parent = top }, { Ui.list(2, Enum.FillDirection.Horizontal) })
	budget = text("", 20, { FontFace = Ui.Strong, TextColor3 = C.Gold, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -34, 0, 54), Size = UDim2.fromOffset(160, 24), Parent = top })
	local function side(props)
		local panel = Ui.panel(props)
		return make("ScrollingFrame", { Size = UDim2.new(1, -32, 1, -32), Position = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, ScrollBarThickness = 5, ScrollBarImageColor3 = C.Line, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = panel }, { Ui.list(9), make("UIPadding", { PaddingRight = UDim.new(0, 10), PaddingLeft = UDim.new(0, 3), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 6) }) })
	end
	left = side({ Size = UDim2.fromOffset(372, 520), Position = UDim2.fromOffset(30, 112), Parent = gui })
	right = side({ Size = UDim2.fromOffset(350, 452), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -30, 0, 112), Parent = gui })
	Ui.button("Back", { Size = UDim2.fromOffset(110, 48), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -270, 0, 584), Parent = gui }, function()
		step = math.max(1, step - 1)
		redraw()
	end)
	nextButton = Ui.button("Next", { Size = UDim2.fromOffset(230, 48), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -30, 0, 584), Tone = C.Gold:Lerp(C.Ink, 0.4), TextSize = 19, Parent = gui }, function()
		if step == #STEPS then return finish() end
		step += 1
		redraw()
	end)
	Store.onChange(function()
		if Store.Char then
			if gui.Enabled then close() end
		elseif Store.Extra.Rolls and not gui.Enabled then
			open()
		end
	end)
end

return Creation
