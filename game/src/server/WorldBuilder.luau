-- Builds the first region from code: Lowmere Crossing, the Drownwood, the ruins, the lake and the sunken chapel.
-- Runs once in Studio to bake the map into the place (then edit it by hand), or at server start when the map is missing.
-- Everything is deterministic: the same seed always gives the same map.
local Lighting = game:GetService("Lighting")

local WorldBuilder = {}

local SEED = 7411
local X0, X1, Z0, Z1 = -448, 448, -768, 256 -- multiples of 64
local WATER = 4
local rng: Random
local world: Model
local v, rgb, rad = Vector3.new, Color3.fromRGB, math.rad
local M = Enum.Material

local function smooth(a: number, b: number, x: number): number
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
local function lerp(a, b, t) return a + (b - a) * t end

-- flat places: x, z, radius, height
local Flats = {
	{ 0, 0, 105, 10 }, { 60, -300, 38, 15 }, { -255, -330, 72, 24 }, { 30, -640, 86, 7 }, { 170, -170, 24, 7 }, { -70, 150, 46, 10 },
}
local Paths = {
	{ v(0, 0, -60), v(0, 0, -130), v(35, 0, -210), v(60, 0, -300), v(50, 0, -400), v(20, 0, -480), v(28, 0, -560) },
	{ v(20, 0, -180), v(-80, 0, -230), v(-170, 0, -290), v(-240, 0, -320) },
	{ v(40, 0, -20), v(110, 0, -60), v(165, 0, -165) },
	{ v(-10, 0, 40), v(-60, 0, 130) },
}

local function pathDistance(x: number, z: number): number
	local best = math.huge
	for _, line in Paths do
		for i = 1, #line - 1 do
			local ax, az, bx, bz = line[i].X, line[i].Z, line[i + 1].X, line[i + 1].Z
			local dx, dz = bx - ax, bz - az
			local t = math.clamp(((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz), 0, 1)
			best = math.min(best, (x - ax - dx * t) ^ 2 + (z - az - dz * t) ^ 2)
		end
	end
	return math.sqrt(best)
end

local function lakeDepth(x: number, z: number): number -- 0 on land, 1 in the middle
	local d = math.sqrt(((x - 300) / 165) ^ 2 + ((z + 90) / 250) ^ 2)
	return 1 - smooth(0.72, 1.06, d + math.noise(x / 60, z / 60, 3) * 0.12)
end

local function height(x: number, z: number): number
	local h = 13 + math.noise(x / 130, z / 130, SEED * 0.01) * 13 + math.noise(x / 38, z / 38, 9.7) * 4
	h = lerp(h, 11 + math.noise(x / 90, z / 90, 2) * 5, 1 - smooth(6, 22, pathDistance(x, z)))
	h = lerp(h, -16, lakeDepth(x, z))
	-- the rim: mountains that close the region
	local edge = math.min(x - X0, X1 - x, z - Z0, Z1 - z)
	local rim = 1 - smooth(20, 120, edge)
	h += rim * (95 + math.noise(x / 45, z / 45, 5) * 60) * (1 - lakeDepth(x, z) * 0.55)
	for _, flat in Flats do
		local d = math.sqrt((x - flat[1]) ^ 2 + (z - flat[2]) ^ 2)
		h = lerp(flat[4], h, smooth(flat[3], flat[3] + 40, d))
	end
	-- the chapel sits in a bowl
	local d = math.sqrt((x - 30) ^ 2 + (z + 640) ^ 2)
	local gate = math.abs(x - 30) < 16 and z > -640
	if not gate then h += 34 * smooth(84, 104, d) * (1 - smooth(104, 150, d)) end
	return h
end

local function buildTerrain()
	local terrain = workspace.Terrain
	terrain:Clear()
	local res, low, high = 4, -32, 192
	local layers = (high - low) / res
	for cx = X0, X1 - 64, 64 do
		for cz = Z0, Z1 - 64, 64 do
			local material, occupancy = table.create(16), table.create(16)
			for i = 1, 16 do
				material[i], occupancy[i] = table.create(layers), table.create(layers)
				for j = 1, layers do material[i][j], occupancy[i][j] = table.create(16), table.create(16) end
			end
			for i = 1, 16 do
				for k = 1, 16 do
					local x, z = cx + (i - 0.5) * res, cz + (k - 0.5) * res
					local h = height(x, z)
					local slope = math.max(math.abs(height(x + 4, z) - h), math.abs(height(x, z + 4) - h))
					local path = pathDistance(x, z)
					local hamlet = math.sqrt(x * x + z * z)
					local top = M.LeafyGrass
					if h < WATER + 2.5 then top = M.Mud
					elseif slope > 4.6 then top = M.Rock
					elseif path < 6 then top = M.Ground
					elseif hamlet < 62 and math.noise(x / 14, z / 14, 1) > -0.05 then top = M.Cobblestone
					elseif math.noise(x / 26, z / 26, 4) > 0.18 then top = M.Grass
					elseif math.sqrt((x - 30) ^ 2 + (z + 640) ^ 2) < 84 then top = M.Slate end
					for j = 1, layers do
						local bottom = low + (j - 1) * res
						local fill = math.clamp((h - 2 - bottom) / res, 0, 1) -- the surface is drawn half a voxel above its fill
						if fill > 0 then
							material[i][j][k] = if h - bottom > 12 then M.Rock else top
							occupancy[i][j][k] = fill
							if fill < 1 and bottom < WATER and lakeDepth(x, z) > 0 then
								material[i][j][k], occupancy[i][j][k] = M.Water, 1
							end
						elseif bottom < WATER and lakeDepth(x, z) > 0 then
							material[i][j][k], occupancy[i][j][k] = M.Water, math.clamp((WATER - bottom) / res, 0, 1)
						else
							material[i][j][k], occupancy[i][j][k] = M.Air, 0
						end
					end
				end
			end
			terrain:WriteVoxels(Region3.new(v(cx, low, cz), v(cx + 64, high, cz + 64)), res, material, occupancy)
		end
		task.wait()
	end
	terrain:SetMaterialColor(M.LeafyGrass, rgb(62, 82, 66))
	terrain:SetMaterialColor(M.Grass, rgb(78, 94, 70))
	terrain:SetMaterialColor(M.Ground, rgb(96, 82, 66))
	terrain:SetMaterialColor(M.Cobblestone, rgb(112, 112, 108))
	terrain:SetMaterialColor(M.Rock, rgb(84, 92, 96))
	terrain:SetMaterialColor(M.Slate, rgb(74, 92, 98))
	terrain:SetMaterialColor(M.Mud, rgb(76, 70, 60))
	terrain.WaterColor = rgb(38, 78, 86)
	terrain.WaterTransparency, terrain.WaterReflectance = 0.35, 0.4
	terrain.WaterWaveSize, terrain.WaterWaveSpeed = 0.08, 6
end

----------------------------------------------------------------------
-- Parts
----------------------------------------------------------------------
local function part(parent: Instance, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, soft: boolean?): Part
	local p = Instance.new("Part")
	p.Size, p.CFrame, p.Color, p.Material, p.Anchored = size, cf, color, material or M.WoodPlanks, true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if soft then p.CanCollide, p.CanQuery, p.CanTouch = false, false, false end
	p.Parent = parent
	return p
end
local function cylinder(parent, tall: number, wide: number, cf: CFrame, color, material, soft)
	local p = part(parent, v(tall, wide, wide), cf * CFrame.Angles(0, 0, rad(90)), color, material, soft)
	p.Shape = Enum.PartType.Cylinder
	return p
end
local function light(p: BasePart, color: Color3, range: number, brightness: number)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = color, range, brightness, false, p
end
local function group(name: string): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = world.Props
	return m
end
local function ground(x: number, z: number, up: number?): Vector3 return v(x, height(x, z) + (up or 0), z) end

local Tar, Timber, Plaster, Glow = rgb(38, 42, 48), rgb(74, 56, 44), rgb(186, 178, 160), rgb(255, 196, 120)
local StoneC, Moss = rgb(118, 122, 120), rgb(72, 92, 70)

-- A ferry-folk house: plaster and timber under a roof shaped like an overturned boat.
local function house(x: number, z: number, w: number, d: number, h: number)
	local m = group("House")
	local base = CFrame.lookAt(ground(x, z), v(0, height(x, z), 0)) -- doors face the wheelstone
	part(m, v(w + 2, 3, d + 2), base * CFrame.new(0, 0, 0), StoneC, M.Cobblestone)
	part(m, v(w, h, d), base * CFrame.new(0, 1.5 + h / 2, 0), Plaster, M.Plaster)
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do part(m, v(1, h, 1), base * CFrame.new(sx * w / 2, 1.5 + h / 2, sz * d / 2), Timber) end
		part(m, v(0.7, 0.8, d + 0.6), base * CFrame.new(sx * (w / 2 + 0.05), 1.5 + h * 0.52, 0), Timber)
	end
	for sz = -1, 1, 2 do part(m, v(w + 0.6, 0.8, 0.7), base * CFrame.new(0, 1.5 + h * 0.52, sz * (d / 2 + 0.05)), Timber) end
	-- hull: slabs around an arc, ribs, and a keel that sticks out at both ends
	local r, length, y = w / 2 + 1.6, d + 6, 1.5 + h
	for i = 0, 6 do
		local a = rad(i * 30)
		part(m, v(r * 0.54, 0.7, length), base * CFrame.new(math.cos(a) * r, y + math.sin(a) * r * 0.82, 0) * CFrame.Angles(0, 0, a + rad(90)), if i % 2 == 0 then Tar else Tar:Lerp(Timber, 0.25), M.WoodPlanks)
	end
	for sz = -1, 1, 2 do
		local wall = part(m, v(w - 0.4, r * 0.8, 0.6), base * CFrame.new(0, y + r * 0.34, sz * (d / 2 - 0.3)), Timber:Lerp(Tar, 0.4))
		wall.CanQuery = false
		part(m, v(1, 1.4, 5), base * CFrame.new(0, y + r * 0.88, sz * (length / 2 + 1)) * CFrame.Angles(rad(24 * sz), 0, 0), Timber)
	end
	part(m, v(0.9, 1, length + 2), base * CFrame.new(0, y + r * 0.88, 0), Timber)
	-- door and lit windows
	part(m, v(4, 6.4, 0.4), base * CFrame.new(0, 4.6, -d / 2 - 0.15), Timber:Lerp(Tar, 0.3))
	part(m, v(5.4, 0.8, 1.6), base * CFrame.new(0, 1.2, -d / 2 - 1.8), StoneC, M.Slate)
	for sx = -1, 1, 2 do
		local window = part(m, v(2.6, 2.6, 0.3), base * CFrame.new(sx * w * 0.32, 6, -d / 2 - 0.1), Glow, M.Neon)
		window.Transparency = 0.25
		part(m, v(0.25, 2.8, 0.4), window.CFrame, Timber)
		part(m, v(2.8, 0.25, 0.4), window.CFrame, Timber)
		light(window, Glow, 14, 0.7)
	end
end

local function lantern(x: number, z: number, y: number?)
	local m = group("Lantern")
	local at = CFrame.new(if y then v(x, y, z) else ground(x, z))
	part(m, v(0.7, 9, 0.7), at * CFrame.new(0, 4.5, 0), Timber)
	part(m, v(3, 0.4, 0.4), at * CFrame.new(1.1, 8.4, 0), Timber)
	local lamp = part(m, v(1.1, 1.5, 1.1), at * CFrame.new(2.2, 7.2, 0), Glow, M.Neon, true)
	part(m, v(1.5, 0.25, 1.5), at * CFrame.new(2.2, 8.05, 0), Tar, M.Wood, true)
	light(lamp, Glow, 26, 1.1)
end

local function pine(x: number, z: number, s: number)
	local m = group("Pine")
	local at = CFrame.new(ground(x, z, -1)) * CFrame.Angles(rad(rng:NextNumber(-3, 3)), rng:NextNumber(0, 6), rad(rng:NextNumber(-3, 3)))
	cylinder(m, 34 * s, 2.6 * s, at * CFrame.new(0, 17 * s, 0), rgb(58, 48, 44), M.Wood)
	local shade = rng:NextNumber(-0.12, 0.12)
	for i = 0, 3 do
		local size = (15 - i * 3.3) * s
		local leaf = part(m, v(size, 5.5 * s, size), at * CFrame.new(0, (15 + i * 6.4) * s, 0) * CFrame.Angles(0, rad(i * 38), rad(rng:NextNumber(-5, 5))), rgb(40, 70, 64):Lerp(rgb(70, 96, 78), 0.4 + shade), M.LeafyGrass, true)
		leaf.CastShadow = i < 2
	end
end

-- The Drownwood's own tree: a trunk that leans away from the lake, with hanging moss.
local function drownTree(x: number, z: number, s: number)
	local m = group("DrownTree")
	local at = CFrame.new(ground(x, z, -1)) * CFrame.Angles(0, rng:NextNumber(0, 6), 0)
	local cf = at
	for i = 1, 3 do
		cf = cf * CFrame.Angles(rad(rng:NextNumber(4, 11)), 0, rad(rng:NextNumber(-6, 6)))
		cylinder(m, 13 * s, (5 - i) * s, cf * CFrame.new(0, 6 * s, 0), rgb(70, 66, 62), M.Wood)
		cf = cf * CFrame.new(0, 12 * s, 0)
	end
	for i = 1, 3 do
		local branch = cf * CFrame.Angles(0, rad(i * 120), 0) * CFrame.new(0, rng:NextNumber(-3, 2), 5 * s)
		local leaf = part(m, v(13, 4, 11) * s, branch * CFrame.Angles(rad(rng:NextNumber(-12, 12)), 0, rad(rng:NextNumber(-12, 12))), rgb(56, 84, 74), M.LeafyGrass, true)
		leaf.CastShadow = i == 1
		part(m, v(0.5, rng:NextNumber(6, 11), 3) * s, branch * CFrame.new(rng:NextNumber(-4, 4), -5 * s, 2), Moss, M.Fabric, true)
	end
	for i = 1, 3 do part(m, v(1.4, 1.6, 6) * s, at * CFrame.Angles(0, rad(i * 115), 0) * CFrame.new(0, 1.2 * s, 2.6 * s) * CFrame.Angles(rad(-20), 0, 0), rgb(70, 66, 62), M.Wood) end
end

local function rock(x: number, z: number, s: number)
	local p = part(world.Props, v(5, 3.6, 4.4) * s, CFrame.new(ground(x, z, 0.4 * s)) * CFrame.Angles(rng:NextNumber(-0.4, 0.4), rng:NextNumber(0, 6), rng:NextNumber(-0.4, 0.4)), rgb(96, 102, 104), M.Slate)
	p.Name = "Rock"
end

local function reeds(x: number, z: number)
	local at = ground(x, z)
	for _ = 1, 4 do
		part(world.Props, v(0.22, rng:NextNumber(3, 6), 0.22), CFrame.new(at + v(rng:NextNumber(-2, 2), 1.8, rng:NextNumber(-2, 2))) * CFrame.Angles(rad(rng:NextNumber(-10, 10)), 0, rad(rng:NextNumber(-10, 10))), rgb(122, 124, 78), M.Grass, true)
	end
end

local function prompt(p: BasePart, action: string, object: string, hold: number?)
	local q = Instance.new("ProximityPrompt")
	q.ActionText, q.ObjectText, q.HoldDuration, q.MaxActivationDistance, q.RequiresLineOfSight = action, object, hold or 0, 11, false
	q.KeyboardKeyCode = Enum.KeyCode.E
	q.Parent = p
end

local function marker(name: string, x: number, z: number, size: number?, up: number?): Part
	local p = part(world.Markers, v(size or 6, 6, size or 6), CFrame.new(ground(x, z, up or 3)), rgb(255, 255, 255), M.SmoothPlastic, true)
	p.Name, p.Transparency, p.CastShadow = name, 1, false
	return p
end

-- A wheelstone: a broken spoked ring that still turns something.
local function wheelstone(name: string, x: number, z: number, turn: number)
	local m = group("Wheelstone")
	local at = CFrame.new(ground(x, z)) * CFrame.Angles(0, rad(turn), 0)
	for i = 0, 2 do cylinder(m, 1, 17 - i * 3, at * CFrame.new(0, 0.3 + i * 0.9, 0), StoneC, M.Slate) end
	local center = at * CFrame.new(0, 10.5, 0)
	for i = 0, 15 do
		if i ~= 2 and i ~= 3 then -- the missing piece of the rim
			part(m, v(2, 3.1, 2), center * CFrame.Angles(0, 0, rad(i * 22.5)) * CFrame.new(7, 0, 0), if i % 4 == 0 then Moss else StoneC, M.Slate)
		end
	end
	for i = 0, 5 do
		local spoke = part(m, v(6, 0.7, 0.8), center * CFrame.Angles(0, 0, rad(i * 60 + 10)) * CFrame.new(3.2, 0, 0), rgb(150, 232, 222), M.Neon, true)
		spoke.Transparency = 0.35
	end
	local hub = part(m, v(2.4, 2.4, 2.4), center, rgb(206, 250, 240), M.Neon, true)
	hub.Shape = Enum.PartType.Ball
	light(hub, rgb(140, 230, 220), 34, 1.6)
	local mark = marker("Wheelstone_" .. name, x, z, 6, 4)
	mark.CFrame *= CFrame.Angles(0, rad(turn), 0)
	prompt(mark, "Touch", "Wheelstone")
	mark.ProximityPrompt.MaxActivationDistance = 16
end

local function person(name: string, x: number, z: number, turn: number, coat: Color3, sash: Color3)
	local m = group(name)
	local at = CFrame.new(ground(x, z)) * CFrame.Angles(0, rad(turn), 0)
	local skin = rgb(206, 160, 122)
	for s = -1, 1, 2 do
		part(m, v(0.95, 2.6, 1), at * CFrame.new(0.52 * s, 1.3, 0), coat:Lerp(Tar, 0.5), M.SmoothPlastic)
		part(m, v(0.95, 2.7, 1), at * CFrame.new(1.5 * s, 3.7, -0.25) * CFrame.Angles(rad(18), 0, rad(-4 * s)), coat, M.SmoothPlastic)
		part(m, v(0.26, 0.18, 0.06), at * CFrame.new(0.27 * s, 5.7, -0.61), Tar, M.SmoothPlastic, true)
	end
	part(m, v(2, 2.3, 1.05), at * CFrame.new(0, 3.75, 0), coat, M.SmoothPlastic)
	part(m, v(2.1, 0.5, 1.15), at * CFrame.new(0, 2.8, 0), sash, M.SmoothPlastic)
	part(m, v(1.2, 1.2, 1.2), at * CFrame.new(0, 5.6, 0), skin, M.SmoothPlastic)
	part(m, v(1.3, 0.45, 1.3), at * CFrame.new(0, 6.2, 0.02), rgb(196, 196, 202), M.SmoothPlastic)
	part(m, v(1.2, 0.8, 0.3), at * CFrame.new(0, 5.8, 0.6), rgb(196, 196, 202), M.SmoothPlastic)
end

local function buildHamlet()
	for _, h in { { -52, -38, 18, 22, 11 }, { -74, 12, 16, 20, 10 }, { 50, -46, 20, 24, 12 }, { 72, 8, 18, 22, 11 }, { 34, 62, 20, 26, 12 }, { -26, 78, 16, 20, 10 } } do house(h[1], h[2], h[3], h[4], h[5]) end
	for _, l in { { -14, -24 }, { 16, -24 }, { -30, 24 }, { 32, 26 }, { 0, -74 }, { -8, -112 }, { 26, -190 }, { 58, -262 }, { 84, -44 }, { 134, -108 }, { -46, 108 }, { -60, -222 }, { -160, -282 } } do lantern(l[1], l[2]) end
	-- gate
	local gate = group("Gate")
	local at = CFrame.new(ground(0, -88))
	for s = -1, 1, 2 do
		part(gate, v(3, 20, 3), at * CFrame.new(11 * s, 10, 0), Timber)
		part(gate, v(26, 9, 2), at * CFrame.new(26 * s, 4.5, 0), Timber:Lerp(Tar, 0.4))
	end
	part(gate, v(32, 2, 3.4), at * CFrame.new(0, 19, 0), Tar)
	part(gate, v(24, 1.2, 2.2), at * CFrame.new(0, 15.6, 0), Timber)
	for i = -2, 2 do part(gate, v(1.6, 3.6, 0.2), at * CFrame.new(i * 4, 13, 0), if i % 2 == 0 then rgb(150, 60, 52) else Plaster, M.Fabric, true) end
	marker("HamletGate", 0, -88, 28)

	wheelstone("Hamlet", 0, 0, 180)

	-- notice board
	local board = group("Board")
	local b = CFrame.new(ground(-24, -14)) * CFrame.Angles(0, rad(-60), 0)
	for s = -1, 1, 2 do part(board, v(0.7, 8, 0.7), b * CFrame.new(3.6 * s, 4, 0), Timber) end
	part(board, v(7.6, 4.2, 0.4), b * CFrame.new(0, 5, 0), Timber:Lerp(Plaster, 0.2))
	part(board, v(9.4, 0.5, 2.6), b * CFrame.new(0, 8, 0), Tar)
	for i = 1, 7 do part(board, v(1.2, 1.6, 0.06), b * CFrame.new(-2.9 + (i - 1) % 4 * 1.9, 5.9 - math.floor((i - 1) / 4) * 1.9, -0.25) * CFrame.Angles(0, 0, rad(rng:NextNumber(-6, 6))), rgb(222, 212, 184), M.Fabric, true) end
	local m1 = marker("Board", -24, -14, 5, 4)
	m1:SetAttribute("Opens", "Missions")
	m1:SetAttribute("Giver", "Board")
	prompt(m1, "Read", "Contract board")

	-- smithy
	local smith = group("Smithy")
	local s0 = CFrame.new(ground(26, -8)) * CFrame.Angles(0, rad(50), 0)
	for x = -1, 1, 2 do for z = -1, 1, 2 do part(smith, v(0.9, 9, 0.9), s0 * CFrame.new(6 * x, 4.5, 5 * z), Timber) end end
	part(smith, v(15, 0.6, 7.4), s0 * CFrame.new(0, 10, 3) * CFrame.Angles(rad(22), 0, 0), Tar)
	part(smith, v(15, 0.6, 7.4), s0 * CFrame.new(0, 10, -3) * CFrame.Angles(rad(-22), 0, 0), Tar)
	part(smith, v(4, 3.4, 3), s0 * CFrame.new(-3, 1.7, 3), StoneC, M.Cobblestone)
	light(part(smith, v(3, 0.4, 2), s0 * CFrame.new(-3, 3.5, 3), rgb(255, 120, 50), M.Neon), rgb(255, 130, 60), 20, 1.6)
	part(smith, v(2.4, 1, 1), s0 * CFrame.new(1, 2.6, 0), rgb(60, 62, 68), M.Metal)
	part(smith, v(1.4, 2, 1.2), s0 * CFrame.new(1, 1, 0), Timber, M.Wood)
	person("Smith", 27, -4, 60, rgb(92, 70, 58), rgb(50, 44, 40))
	local m2 = marker("Smith", 26, -8, 6, 4)
	m2:SetAttribute("Opens", "Weapons")
	prompt(m2, "Trade", "Orla, smith")

	-- well, crates
	local well = group("Well")
	cylinder(well, 3, 7, CFrame.new(ground(12, 36, 1.4)), StoneC, M.Cobblestone)
	cylinder(well, 0.2, 5.4, CFrame.new(ground(12, 36, 2.95)), rgb(30, 54, 62), M.Glass)
	for _ = 1, 14 do
		local x, z = rng:NextNumber(-60, 60), rng:NextNumber(30, 66)
		part(world.Props, v(3, 3, 3), CFrame.new(ground(x, z, 1.4)) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), Timber:Lerp(Plaster, rng:NextNumber(0, 0.25)))
	end

	-- training yard
	local yard = CFrame.new(ground(-70, 150))
	cylinder(world.Props, 0.6, 76, yard * CFrame.new(0, 0.05, 0), rgb(158, 142, 112), M.Sand)
	for i = 0, 23 do
		if i ~= 17 and i ~= 18 then part(world.Props, v(9.6, 3, 0.7), yard * CFrame.Angles(0, rad(i * 15), 0) * CFrame.new(0, 1.8, 40), Timber) end
	end
	local ring = marker("SparringRing", -52, 160, 26, 1)
	cylinder(world.Props, 0.3, 26, CFrame.new(ground(-52, 160, 0.35)), rgb(120, 66, 58), M.Fabric).CanCollide = false
	cylinder(world.Props, 0.34, 24.6, CFrame.new(ground(-52, 160, 0.35)), rgb(158, 142, 112), M.Sand).CanCollide = false
	ring.Size = v(26, 6, 26)
	marker("TrainingYard", -70, 150, 60)
	marker("DuelSpot", -78, 144)
	person("Halvane", -44, 122, 20, rgb(64, 58, 80), rgb(150, 146, 138))
	local m3 = marker("Halvane", -44, 122, 5, 4)
	m3:SetAttribute("Opens", "Missions")
	m3:SetAttribute("Giver", "Halvane")
	prompt(m3, "Talk", "Instructor Halvane")
	for i = 0, 2 do
		local camp = part(world.Camps, v(1, 1, 1), CFrame.new(ground(-94 + i * 9, 170 - i * 3)), rgb(255, 255, 255), nil, true)
		camp.Transparency = 1
		for key, value in { Enemy = "Dummy", Count = 1, Radius = 0, Respawn = 2 } do camp:SetAttribute(key, value) end
	end

	-- dock and boats
	local dock = group("Dock")
	for i = 0, 11 do
		part(dock, v(9, 0.6, 5.6), CFrame.new(150 + i * 5.2, 6, -60) * CFrame.Angles(0, rad(90), 0), Timber:Lerp(Plaster, rng:NextNumber(0.05, 0.2)))
		if i % 3 == 0 then for s = -1, 1, 2 do cylinder(dock, 18, 1.1, CFrame.new(150 + i * 5.2, 0, -60 + 4.4 * s), Timber, M.Wood) end end
	end
	for _, b2 in { { 196, -50, 20 }, { 212, -72, -65 }, { 182, -76, 100 } } do
		local boat = group("Boat")
		local cf = CFrame.new(b2[1], WATER + 0.6, b2[2]) * CFrame.Angles(0, rad(b2[3]), 0)
		part(boat, v(4, 0.5, 13), cf, Timber)
		for s = -1, 1, 2 do
			part(boat, v(0.4, 2.2, 13), cf * CFrame.new(2.3 * s, 0.9, 0) * CFrame.Angles(0, 0, rad(-16 * s)), Tar)
			part(boat, v(3.6, 0.4, 5), cf * CFrame.new(0, 1.2, 8.2 * s) * CFrame.Angles(rad(-26 * s), 0, 0), Tar)
		end
	end
end

local function buildRuins()
	local cx, cz = -255, -330
	for i = 0, 17 do
		local a, r = rad(i * 20), if i % 2 == 0 then 56 else 38
		local x, z = cx + math.cos(a) * r, cz + math.sin(a) * r
		local tall = rng:NextNumber(5, 22)
		cylinder(world.Props, tall, 4, CFrame.new(ground(x, z, tall / 2 - 1)) * CFrame.Angles(rad(rng:NextNumber(-4, 4)), 0, rad(rng:NextNumber(-4, 4))), if i % 3 == 0 then Moss else StoneC, M.Slate)
		if i % 4 == 0 then cylinder(world.Props, 11, 3.6, CFrame.new(ground(x + 8, z + 5, 1.4)) * CFrame.Angles(0, a, rad(88)), StoneC, M.Slate) end
	end
	for i = 0, 5 do
		local a = rad(i * 60 + 12)
		part(world.Props, v(18, rng:NextNumber(6, 15), 2.6), CFrame.new(ground(cx + math.cos(a) * 47, cz + math.sin(a) * 47, 4)) * CFrame.Angles(0, -a + rad(90), rad(rng:NextNumber(-3, 3))), StoneC:Lerp(Moss, rng:NextNumber(0, 0.5)), M.Cobblestone)
	end
	cylinder(world.Props, 1, 44, CFrame.new(ground(cx, cz, 0.1)), rgb(98, 104, 104), M.Slate)
	wheelstone("Ruins", cx + 4, cz + 52, 160)
	marker("Ruins", cx, cz, 90)
end

local function buildChapel()
	local cx, cz = 30, -640
	cylinder(world.Props, 1, 150, CFrame.new(ground(cx, cz, 0)), rgb(70, 88, 94), M.Slate)
	local pool = cylinder(world.Props, 0.3, 150, CFrame.new(ground(cx, cz, 0.9)), rgb(70, 130, 136), M.Glass, true) -- ankle-deep
	pool.Transparency = 0.55
	for i = 0, 19 do
		local a = rad(i * 18 + 9)
		local tall = if i % 5 == 0 then 12 else 30
		local base = ground(cx + math.cos(a) * 74, cz + math.sin(a) * 74)
		if math.abs(math.cos(a) * 74) < 14 and math.sin(a) > 0 then continue end -- the way in
		cylinder(world.Props, tall, 5, CFrame.new(base + v(0, tall / 2, 0)), StoneC:Lerp(rgb(80, 120, 120), 0.4), M.Slate)
		part(world.Props, v(7, 1.6, 7), CFrame.new(base + v(0, tall, 0)) * CFrame.Angles(0, -a, 0), StoneC, M.Slate)
		if i % 2 == 0 then
			local flame = part(world.Props, v(1, 1.4, 1), CFrame.new(base + v(0, 7, 0)) * CFrame.new(-math.cos(a) * 3.4, 0, -math.sin(a) * 3.4), rgb(130, 236, 226), M.Neon, true)
			light(flame, rgb(130, 236, 226), 30, 1.4)
		end
	end
	-- the bell, half sunk, under a broken arch
	local at = CFrame.new(ground(cx, cz - 60))
	for s = -1, 1, 2 do part(world.Props, v(7, 44, 7), at * CFrame.new(18 * s, 21, 0) * CFrame.Angles(0, 0, rad(3 * s)), StoneC, M.Slate) end
	part(world.Props, v(48, 6, 8), at * CFrame.new(0, 43, 0) * CFrame.Angles(0, 0, rad(-3)), StoneC, M.Slate)
	local bronze = rgb(96, 104, 84)
	for i = 0, 11 do -- a bell profile: wide lip, narrow waist, round crown
		local t = i / 11
		local wide = if t < 0.2 then lerp(24, 17, t / 0.2) elseif t < 0.75 then lerp(17, 13, (t - 0.2) / 0.55) else 13 * math.sqrt(1 - ((t - 0.75) / 0.27) ^ 2)
		cylinder(world.Props, 2.2, wide, at * CFrame.Angles(rad(9), 0, rad(5)) * CFrame.new(0, 1 + i * 2, 0), bronze, M.CorrodedMetal)
	end
	for _ = 1, 26 do
		local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(60, 74)
		rock(cx + math.cos(a) * r, cz + math.sin(a) * r, rng:NextNumber(0.4, 1))
	end
	marker("BellGate", 28, -548, 34)
	marker("BellArena", cx, cz, 130)
end

local function placeSets()
	local function thing(set: string, x: number, z: number, action: string, object: string, line: string?, make: (Model, CFrame) -> ())
		local folder = world.Sets:FindFirstChild(set)
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = set
			folder.Parent = world.Sets
		end
		local at = CFrame.new(ground(x, z)) * CFrame.Angles(0, rng:NextNumber(0, 6), 0)
		local anchor = part(folder, v(2, 2, 2), at * CFrame.new(0, 1.4, 0), rgb(255, 255, 255), nil, true)
		anchor.Name = set .. #folder:GetChildren()
		anchor.Transparency = 1
		if line then anchor:SetAttribute("Line", line) end
		prompt(anchor, action, object, 0.4)
		local m = Instance.new("Model")
		m.Parent = anchor
		make(m, at)
	end
	for _, p in { { 34, -236 }, { 62, -222 }, { 12, -226 }, { 40, -262 }, { -6, -250 }, { 74, -246 } } do
		thing("OilFlask", p[1], p[2], "Take", "Oil flask", nil, function(m, at)
			local jar = cylinder(m, 1.5, 1.1, at * CFrame.new(0, 0.7, 0), rgb(150, 96, 60), M.Glass, true)
			light(jar, Glow, 8, 0.8)
			cylinder(m, 0.4, 0.5, at * CFrame.new(0, 1.6, 0), Plaster, M.Wood, true)
		end)
	end
	local cart = group("BrokenCart")
	local c = CFrame.new(ground(40, -240)) * CFrame.Angles(0, rad(50), rad(14))
	part(cart, v(6, 0.6, 11), c * CFrame.new(0, 2.2, 0), Timber)
	for s = -1, 1, 2 do part(cart, v(0.5, 2.4, 11), c * CFrame.new(3 * s, 3.4, 0), Timber) end
	cylinder(cart, 0.6, 5, c * CFrame.new(3.6, 1.6, 2) * CFrame.Angles(0, 0, rad(90)), Timber, M.Wood)
	cylinder(cart, 0.6, 5, c * CFrame.new(-6, 0.6, 4), Timber, M.Wood)
	marker("BrokenCart", 40, -240, 30)

	local clues = {
		{ 152, -150, "Wet rope, still swinging. Something heavy was pulled in, not out." },
		{ 160, -196, "Footprints leave the water. None go back." },
		{ 146, -240, "A bell-ringer's glove. The hand inside is mostly lake." },
	}
	for _, clue in clues do
		thing("BellClue", clue[1], clue[2], "Examine", "Trace", clue[3], function(m, at)
			local glow = part(m, v(3, 0.15, 2), at * CFrame.new(0, 0.3, 0), rgb(130, 236, 226), M.Neon, true)
			glow.Transparency = 0.4
			light(glow, rgb(130, 236, 226), 10, 0.9)
		end)
	end
	marker("LakeShore", 152, -196, 60)
end

local function placeCamps()
	marker("Drownwood", 30, -330, 120)
	for _, c in {
		{ "Mournling", 3, 18, 60, -190 }, { "Mournling", 3, 20, -30, -290 }, { "Mournling", 4, 22, 110, -350 }, { "Mournling", 3, 18, -20, -420 }, { "LanternWretch", 1, 10, 100, -400 },
		{ "LanternWretch", 2, 16, 150, -215 }, { "LanternWretch", 1, 12, 140, -150 }, { "Mournling", 2, 14, -150, -250 },
		{ "HuskSentinel", 2, 18, -262, -345, 40 }, { "HuskSentinel", 1, 8, -225, -305, 40 }, { "LanternWretch", 2, 20, -280, -300 }, { "HuskSentinel", 1, 6, 30, -520, 45 },
	} do
		local p = part(world.Camps, v(1, 1, 1), CFrame.new(ground(c[4], c[5])), rgb(255, 255, 255), nil, true)
		p.Transparency = 1
		p:SetAttribute("Enemy", c[1])
		p:SetAttribute("Count", c[2])
		p:SetAttribute("Radius", c[3])
		p:SetAttribute("Respawn", c[6] or 25)
	end
	wheelstone("Wood", 60, -300, 200)
end

local function clearOf(x: number, z: number): boolean
	if pathDistance(x, z) < 11 or lakeDepth(x, z) > 0.15 or height(x, z) > 70 then return false end
	for _, flat in Flats do
		if (x - flat[1]) ^ 2 + (z - flat[2]) ^ 2 < (flat[3] + 6) ^ 2 then return false end
	end
	return true
end

local function plant()
	local placed = 0
	for _ = 1, 1400 do
		local x, z = rng:NextNumber(X0 + 40, X1 - 40), rng:NextNumber(Z0 + 40, Z1 - 30)
		if not clearOf(x, z) then continue end
		placed += 1
		if z < -120 and z > -500 and x > -200 and math.noise(x / 80, z / 80, 8) > -0.12 then
			drownTree(x, z, rng:NextNumber(0.8, 1.35))
		else
			pine(x, z, rng:NextNumber(0.8, 1.4))
		end
		if placed % 60 == 0 then task.wait() end
		if placed >= 330 then break end
	end
	for _ = 1, 150 do
		local x, z = rng:NextNumber(X0 + 40, X1 - 40), rng:NextNumber(Z0 + 40, Z1 - 30)
		if clearOf(x, z) then rock(x, z, rng:NextNumber(0.5, 2.2)) end
	end
	for _ = 1, 260 do
		local x, z = rng:NextNumber(90, 200), rng:NextNumber(-330, 130)
		local h = height(x, z)
		if h > 1 and h < 7 then reeds(x, z) end
	end
end

local function mood()
	Lighting.ClockTime, Lighting.GeographicLatitude = 17.3, 28
	Lighting.Brightness, Lighting.ExposureCompensation = 2.5, 0.2
	Lighting.Ambient, Lighting.OutdoorAmbient = rgb(84, 80, 92), rgb(124, 118, 124)
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = 0.7, 0.5
	Lighting.GlobalShadows = true
	local function effect(class: string, props)
		local e = Lighting:FindFirstChildOfClass(class) or Instance.new(class)
		for key, value in props do e[key] = value end
		e.Parent = Lighting
	end
	effect("Atmosphere", { Density = 0.34, Offset = 0.15, Color = rgb(198, 182, 162), Decay = rgb(104, 92, 104), Glare = 0.25, Haze = 1.7 })
	effect("ColorCorrectionEffect", { Contrast = 0.1, Saturation = -0.04, TintColor = rgb(250, 242, 232) })
	effect("BloomEffect", { Intensity = 0.7, Size = 26, Threshold = 1.3 })
	effect("SunRaysEffect", { Intensity = 0.06, Spread = 0.6 })
	local blur = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
	if blur then blur.Enabled = false end
end

function WorldBuilder.build(): Model
	pcall(function() workspace.Terrain.GrassLength = 0.25 end) -- writable from the command bar only
	rng = Random.new(SEED)
	local old = workspace:FindFirstChild("World")
	if old then old:Destroy() end
	world = Instance.new("Model")
	world.Name = "World"
	for _, name in { "Props", "Camps" } do
		local folder = Instance.new("Folder")
		folder.Name = name
		folder.Parent = world
	end
	for _, name in { "Markers", "Sets" } do -- the client needs these from anywhere, for the waypoint
		local model = Instance.new("Model")
		model.Name = name
		model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		model.Parent = world
	end
	buildTerrain()
	buildHamlet()
	buildRuins()
	buildChapel()
	placeSets()
	placeCamps()
	world.Parent = workspace
	plant()
	mood()
	for _, name in { "Baseplate", "SpawnLocation" } do
		local default = workspace:FindFirstChild(name)
		if default then default:Destroy() end
	end
	return world
end

return WorldBuilder
