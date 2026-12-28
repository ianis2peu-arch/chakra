-- Builds the first region: Lowmere Crossing, the Drownwood, the ruins, the lake and the sunken chapel under the Hanged Bell.
-- The shape of the land and the place of every piece come from the Blender build (ServerStorage.WorldData); the things a player
-- can use (markers, prompts, camps, mission sets, people) are placed here.
local Lighting = game:GetService("Lighting")
local ServerStorage = game:GetService("ServerStorage")

local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local Looks = require(game:GetService("ReplicatedStorage").Shared.Looks)
local KitLoader = require(script.Parent.KitLoader)

local WorldBuilder = {}

-- the grid of map.py
local X0, Z0, NX, NZ, RES, WATER = -448, -768, 224, 256, 4, 4
local TERRAIN = { "LeafyGrass", "Grass", "Ground", "Mud", "Rock", "Slate", "Cobblestone", "Basalt", "Pavement", "Sand" }
-- these stay loaded everywhere, so the bell hangs over every view
local FAR = { Bell = true, Chain = true, ChapelPier = true, ChapelArch = true, Cliff_A = true, Cliff_B = true, Tower = true, Gatehouse = true }
local NO_SHADOW = { Fern = true, Reeds = true, Rubble = true, LanternString = true }
local v, rgb, rad = Vector3.new, Color3.fromRGB, math.rad
local M = Enum.Material

local world: Model
local ground_: buffer
local index: any

local function cell(i: number, j: number): number
	return buffer.readu16(ground_, (math.clamp(i, 0, NX - 1) * NZ + math.clamp(j, 0, NZ - 1)) * 2) / 64 - 64
end
local function height(x: number, z: number): number
	local a, b = (x - X0) / RES - 0.5, (z - Z0) / RES - 0.5
	local i, j = a // 1, b // 1
	local u, w = a - i, b - j
	return (cell(i, j) * (1 - u) + cell(i + 1, j) * u) * (1 - w) + (cell(i, j + 1) * (1 - u) + cell(i + 1, j + 1) * u) * w
end
local function ground(x: number, z: number, up: number?): Vector3 return v(x, height(x, z) + (up or 0), z) end

local function readGround()
	local text, i = "", 1
	while ServerStorage.WorldData:FindFirstChild("Ground" .. i) do
		text ..= require(ServerStorage.WorldData["Ground" .. i]) :: any
		i += 1
	end
	ground_ = KitLoader.unpack(text)
end

local function buildTerrain()
	local terrain = workspace.Terrain
	terrain:Clear()
	local low, high = -32, 256
	local layers = (high - low) / RES
	for ci = 0, NX - 16, 16 do
		for cj = 0, NZ - 16, 16 do
			local material, occupancy = table.create(16), table.create(16)
			for i = 1, 16 do
				material[i], occupancy[i] = table.create(layers), table.create(layers)
				for k = 1, layers do material[i][k], occupancy[i][k] = table.create(16, M.Air), table.create(16, 0) end
			end
			for i = 1, 16 do
				for j = 1, 16 do
					local gi, gj = ci + i - 1, cj + j - 1
					local h = cell(gi, gj)
					local top = M[TERRAIN[buffer.readu8(ground_, NX * NZ * 2 + gi * NZ + gj) + 1]]
					for k = 1, layers do
						local bottom = low + (k - 1) * RES
						local fill = math.clamp((h - 2 - bottom) / RES, 0, 1) -- the surface is drawn half a voxel above its fill
						if fill > 0 then
							material[i][k][j], occupancy[i][k][j] = if h - bottom > 12 then M.Rock else top, fill
							if fill < 1 and h < WATER and bottom < WATER then material[i][k][j], occupancy[i][k][j] = M.Water, 1 end
						elseif h < WATER and bottom < WATER then
							material[i][k][j], occupancy[i][k][j] = M.Water, math.clamp((WATER - bottom) / RES, 0, 1)
						end
					end
				end
			end
			local corner = v(X0 + ci * RES, low, Z0 + cj * RES)
			terrain:WriteVoxels(Region3.new(corner, corner + v(64, high - low, 64)), RES, material, occupancy)
		end
		task.wait()
	end
	for name, color in {
		LeafyGrass = rgb(44, 56, 42), Grass = rgb(54, 60, 46), Ground = rgb(58, 48, 38), Mud = rgb(44, 38, 32), Rock = rgb(58, 62, 66), Slate = rgb(56, 66, 70),
		Cobblestone = rgb(74, 76, 78), Basalt = rgb(44, 47, 52), Pavement = rgb(72, 74, 74), Sand = rgb(92, 82, 64),
	} do
		terrain:SetMaterialColor(M[name], color)
	end
	terrain.WaterColor = rgb(14, 34, 38)
	terrain.WaterTransparency, terrain.WaterReflectance = 0.25, 0.6
	terrain.WaterWaveSize, terrain.WaterWaveSpeed = 0.06, 5
end

----------------------------------------------------------------------
-- Pieces
----------------------------------------------------------------------
local function solid(size: Vector3, cf: CFrame, round: boolean)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Transparency, p.Anchored, p.CastShadow = "Solid", size, 1, true, false
	if round then -- cylinders lie along X in Roblox
		p.Shape, p.Size = Enum.PartType.Cylinder, v(size.Y, size.X, size.Z)
		cf *= CFrame.Angles(0, 0, rad(90))
	end
	p.CFrame = cf
	p.Parent = world.Solids
end

local function piece(name: string, at: CFrame, scale: number, parent: Instance?): { MeshPart }
	local data = index[name]
	local parts = Kit.put(name, at, scale, parent or (if FAR[name] then world.Skyline else world.Props))
	for _, p in parts do if NO_SHADOW[name] then p.CastShadow = false end end
	for _, s in data.Solid or {} do
		solid(v(s[2], s[3], s[4]) * scale, at * CFrame.new(s[5] * scale, s[6] * scale, s[7] * scale, s[8], s[9], s[10], s[11]), s[1] == "c")
	end
	for _, l in data.Lights or {} do
		local a = Instance.new("Attachment")
		a.Parent = parts[1]
		a.WorldPosition = at * (v(l[1], l[2], l[3]) * scale)
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness = Color3.fromHex(l[4]), math.min(60, l[5] * scale), l[6] * 0.6
		light.Parent = a
	end
	return parts
end

local function prompt(p: BasePart, action: string, object: string, hold: number?, reach: number?)
	local q = Instance.new("ProximityPrompt")
	q.ActionText, q.ObjectText, q.HoldDuration, q.MaxActivationDistance, q.RequiresLineOfSight = action, object, hold or 0, reach or 11, false
	q.KeyboardKeyCode = Enum.KeyCode.E
	q.Parent = p
end

local function ghost(parent: Instance, name: string, size: Vector3, cf: CFrame): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Transparency, p.Anchored = name, size, cf, 1, true
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	p.Parent = parent
	return p
end

local function marker(name: string, x: number, z: number, size: number?, up: number?, yaw: number?): Part
	return ghost(world.Markers, name, v(size or 6, 6, size or 6), CFrame.new(ground(x, z, up or 3)) * CFrame.Angles(0, rad(yaw or 0), 0))
end

local function person(name: string, id: string, x: number, z: number, yaw: number)
	local body = Looks.enemy(id)
	body.Name = name
	body:PivotTo(CFrame.new(ground(x, z, 3 * body:GetScale())) * CFrame.Angles(0, rad(yaw), 0))
	body.PrimaryPart.Anchored = true
	for _, p in body:GetDescendants() do if p:IsA("BasePart") then p.CanQuery = false end end
	body.Parent = world.People
end

local function placeMarkers()
	marker("HamletGate", 0, -88, 28)
	for _, w in { { "Hamlet", 0, 0, 180 }, { "Ruins", -249, -280, 160 }, { "Wood", 78, -306, 60 } } do
		local mark = marker("Wheelstone_" .. w[1], w[2], w[3], 6, 4, w[4])
		prompt(mark, "Touch", "Wheelstone", 0, 16)
	end
	local board = marker("Board", -24, -14, 5, 4)
	board:SetAttribute("Opens", "Missions")
	board:SetAttribute("Giver", "Board")
	prompt(board, "Read", "Contract board")
	local smith = marker("Smith", 26, -8, 6, 4)
	smith:SetAttribute("Opens", "Weapons")
	prompt(smith, "Trade", "Orla, smith")
	local halvane = marker("Halvane", -55, 134, 5, 4)
	halvane:SetAttribute("Opens", "Missions")
	halvane:SetAttribute("Giver", "Halvane")
	prompt(halvane, "Talk", "Instructor Halvane")
	person("Orla", "Smith", 27, -5, 60)
	person("HalvaneStands", "Instructor", -55, 134, 200)
	ghost(world.Markers, "SparringRing", v(26, 6, 26), CFrame.new(ground(-52, 160, 1)))
	marker("TrainingYard", -70, 150, 60)
	marker("DuelSpot", -78, 144)
	marker("Ruins", -255, -330, 90)
	marker("Drownwood", 30, -330, 120)
	marker("BrokenCart", 40, -240, 30)
	marker("LakeShore", 152, -196, 60)
	marker("BellGate", 28, -548, 34)
	marker("BellArena", 30, -640, 130)
end

local function placeSets()
	local function thing(set: string, kit: string, x: number, z: number, yaw: number, action: string, object: string, line: string?)
		local folder = world.Sets:FindFirstChild(set)
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = set
			folder.Parent = world.Sets
		end
		local at = CFrame.new(ground(x, z)) * CFrame.Angles(0, rad(yaw), 0)
		local anchor = ghost(folder, set .. #folder:GetChildren(), v(2, 2, 2), at * CFrame.new(0, 1.4, 0))
		if line then anchor:SetAttribute("Line", line) end
		prompt(anchor, action, object, 0.4)
		piece(kit, at, 1, anchor)
	end
	for i, p in { { 34, -236 }, { 62, -222 }, { 12, -226 }, { 40, -262 }, { -6, -250 }, { 74, -246 } } do
		thing("OilFlask", "OilFlask", p[1], p[2], i * 70, "Take", "Oil flask")
	end
	for i, clue in {
		{ 152, -150, "Wet rope, still swinging. Something heavy was pulled in, not out." },
		{ 160, -196, "Footprints leave the water. None go back." },
		{ 146, -240, "A bell-ringer's glove. The hand inside is mostly lake." },
	} do
		thing("BellClue", "BellClue", clue[1], clue[2], i * 110, "Examine", "Trace", clue[3])
	end
end

local function placeCamps()
	local camps = {
		{ "Mournling", 3, 18, 60, -190 }, { "Mournling", 3, 20, -30, -290 }, { "Mournling", 4, 22, 110, -350 }, { "Mournling", 3, 18, -20, -420 }, { "LanternWretch", 1, 10, 100, -400 },
		{ "LanternWretch", 2, 16, 150, -215 }, { "LanternWretch", 1, 12, 140, -150 }, { "Mournling", 2, 14, -150, -250 },
		{ "HuskSentinel", 2, 18, -262, -345, 40 }, { "HuskSentinel", 1, 8, -225, -305, 40 }, { "LanternWretch", 2, 20, -280, -300 }, { "HuskSentinel", 1, 6, 30, -520, 45 },
	}
	for i = 0, 2 do table.insert(camps, { "Dummy", 1, 0, -94 + 9 * i, 161 + i, 2 }) end
	for _, c in camps do
		local p = ghost(world.Camps, c[1], v(1, 1, 1), CFrame.new(ground(c[4], c[5])))
		p:SetAttribute("Enemy", c[1])
		p:SetAttribute("Count", c[2])
		p:SetAttribute("Radius", c[3])
		p:SetAttribute("Respawn", c[6] or 25)
	end
end

local function pool() -- a hand of still water over the chapel floor
	local p = Instance.new("Part")
	p.Name, p.Shape, p.Size = "Pool", Enum.PartType.Cylinder, v(0.2, 168, 168)
	p.CFrame = CFrame.new(ground(30, -640, 0.6)) * CFrame.Angles(0, 0, rad(90))
	p.Material, p.Color, p.Transparency, p.Reflectance = M.Glass, rgb(12, 40, 44), 0.45, 0.06
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = world.Props
end

local function mood()
	Lighting.ClockTime, Lighting.GeographicLatitude = 17.2, 30
	Lighting.Brightness, Lighting.ExposureCompensation = 2, 0.4
	Lighting.Ambient, Lighting.OutdoorAmbient = rgb(92, 96, 110), rgb(134, 138, 158)
	Lighting.ColorShift_Top = rgb(255, 190, 140)
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = 0.5, 0.4
	Lighting.GlobalShadows = true
	local function effect(class: string, props)
		local e = Lighting:FindFirstChildOfClass(class) or Instance.new(class)
		for key, value in props do e[key] = value end
		e.Parent = Lighting
	end
	effect("Atmosphere", { Density = 0.36, Offset = 0, Color = rgb(140, 144, 158), Decay = rgb(92, 84, 92), Glare = 0, Haze = 2.4 })
	local sky = { SunAngularSize = 6, MoonAngularSize = 0, StarCount = 0 } :: any -- plain grey on every side: the haze above takes its colour from the sky
	for _, side in { "Bk", "Dn", "Ft", "Lf", "Rt", "Up" } do sky["Skybox" .. side] = "rbxasset://textures/ui/Scroll/scroll-middle.png" end
	effect("Sky", sky)
	effect("ColorCorrectionEffect", { Contrast = 0.12, Saturation = -0.1, Brightness = 0, TintColor = rgb(236, 238, 246) })
	effect("BloomEffect", { Intensity = 0.55, Size = 22, Threshold = 1.4 })
	effect("SunRaysEffect", { Intensity = 0.04, Spread = 0.5 })
end

function WorldBuilder.build(kitIndex: any, onStep: (number) -> ()): Model
	index = kitIndex
	world = Instance.new("Model")
	world.Name = "World"
	for _, name in { "Props", "Camps", "Solids", "People" } do
		local folder = Instance.new("Folder")
		folder.Name = name
		folder.Parent = world
	end
	for _, name in { "Markers", "Sets", "Skyline" } do -- needed from anywhere: the waypoint, and what stands on the horizon
		local model = Instance.new("Model")
		model.Name = name
		model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		model.Parent = world
	end
	mood()
	readGround()
	buildTerrain()
	onStep(0.3)
	world.Parent = workspace
	local layout = require(ServerStorage.WorldData.Layout) :: any
	for i, row in layout do
		piece(row[1], CFrame.new(row[2], row[3], row[4]) * CFrame.fromEulerAnglesYXZ(rad(row[7] or 0), rad(row[5]), rad(row[8] or 0)), row[6])
		if i % 25 == 0 then
			onStep(0.3 + 0.7 * i / #layout)
			task.wait()
		end
	end
	pool()
	placeMarkers()
	placeSets()
	placeCamps()
	for _, name in { "Baseplate", "SpawnLocation" } do
		local default = workspace:FindFirstChild(name)
		if default then default:Destroy() end
	end
	return world
end

return WorldBuilder
