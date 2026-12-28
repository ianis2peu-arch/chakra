-- Turns the packed mesh data in ServerStorage.KitData into real MeshParts, once, when the server starts.
-- They live in ReplicatedStorage.Kit, so clients get finished meshes and never build one (their memory budget is far too small).
-- A published game needs "Allow Mesh / Image APIs" in its security settings, otherwise CreateEditableMesh fails.
local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local KitLoader = {}
-- the order in kitlib.py; the sixth is cloth: these meshes carry no UVs and the Fabric texture draws them black
local MATERIALS = { "Slate", "Wood", "WoodPlanks", "Metal", "CorrodedMetal", "SmoothPlastic", "Basalt", "Cobblestone", "Brick", "SmoothPlastic", "Neon", "Rock", "LeafyGrass", "Ground", "Leather", "Marble", "Limestone", "Pavement", "Glass", "Mud", "ClayRoofTiles", "RoofShingles", "Granite", "Foil", "Plaster", "Concrete", "Grass" }
local BUDGET = 1 / 40 -- seconds of work before the server gets to breathe

local pause = os.clock()
local function breathe()
	if os.clock() - pause > BUDGET then
		task.wait()
		pause = os.clock()
	end
end

function KitLoader.unpack(text: string): buffer
	return EncodingService:DecompressBuffer(EncodingService:Base64Decode(buffer.fromstring(text)), Enum.CompressionAlgorithm.Zstd)
end

local function build(b: buffer, folder: Folder, isMap: boolean)
	local at = 0
	local function u8() at += 1 return buffer.readu8(b, at - 1) end
	local function u16() at += 2 return buffer.readu16(b, at - 2) end
	local function f32() at += 4 return buffer.readf32(b, at - 4) end
	for _ = 1, u8() do
		local kind, _tint, length = u8() + 1, u8(), u8()
		local material = MATERIALS[kind]
		local group = buffer.readstring(b, at, length)
		at += length
		local lo, hi = Vector3.new(f32(), f32(), f32()), Vector3.new(f32(), f32(), f32())
		local vertices, triangles = u16(), u16()
		local step, centre = (hi - lo) / 65535, (lo + hi) / 2
		local mesh = AssetService:CreateEditableMesh()
		local vertex, color, seen = table.create(vertices), table.create(vertices), {}
		for i = 1, vertices do vertex[i] = mesh:AddVertex(lo + Vector3.new(u16(), u16(), u16()) * step - centre) end
		local lift = if not isMap or material == "Neon" then nil elseif kind == 6 then 45 else 38
		local keep = if kind == 6 then 0.4 else 0.85
		for i = 1, vertices do
			local r, g, bl = u8(), u8(), u8()
			if lift then -- the baked shading is almost black in corners, too deep for dusk: raise the dark end, keep the hue
				local most = math.max(r, g, bl, 1)
				local k = (lift + most * keep) / most
				r, g, bl = r * k, g * k, bl * k
			end
			r, g, bl = r // 4 * 4, g // 4 * 4, bl // 4 * 4
			local key = r * 65536 + g * 256 + bl
			local id = seen[key]
			if not id then
				id = mesh:AddColor(Color3.fromRGB(r, g, bl), 1)
				seen[key] = id
			end
			color[i] = id
		end
		for i = 1, triangles do
			local x, y, z = u16() + 1, u16() + 1, u16() + 1
			mesh:SetFaceColors(mesh:AddTriangle(vertex[x], vertex[y], vertex[z]), { color[x], color[y], color[z] })
			if i % 500 == 0 then breathe() end
		end
		local result, content = AssetService:CreateDataModelContentAsync(Content.fromObject(mesh))
		if result ~= Enum.CreateContentResult.Success then error("mesh content: " .. tostring(result)) end
		local part = AssetService:CreateMeshPartAsync(content, { CollisionFidelity = Enum.CollisionFidelity.Box })
		mesh:Destroy()
		local limb, channel = group:match("^([^|]*)|?(.*)$")
		part.Name = if limb ~= "" then limb else "Mesh"
		part.Material, part.Color, part.Anchored = Enum.Material[material], if material == "Neon" then Color3.new(0.6, 0.6, 0.6) else Color3.new(1, 1, 1), true
		part.CanCollide, part.CanQuery, part.CanTouch, part.Massless = false, false, false, true
		part.CastShadow = material ~= "Neon"
		part:SetAttribute("Centre", centre)
		if channel ~= "" then part:SetAttribute("Channel", channel) end
		part.Parent = folder
		breathe()
	end
end

-- Fighters and effects first: they are what the creation screen needs.
function KitLoader.load(onStep: (number) -> ())
	local data = ServerStorage:WaitForChild("KitData")
	local index = require(data.Index) :: any
	local store = Instance.new("Folder")
	store.Name = "Kit"
	store.Parent = ReplicatedStorage
	local names = {}
	for name in index do table.insert(names, name) end
	local function rank(name) return if name:find("_") and not name:find("^[%a]+_[ABCD]$") then 0 else 1 end
	table.sort(names, function(a, b)
		if rank(a) ~= rank(b) then return rank(a) < rank(b) end
		return a < b
	end)
	for i, name in names do
		local text = ""
		for _, pack in index[name].Pack do text ..= require(data["Pack" .. pack])[name] end
		local folder = Instance.new("Folder")
		folder.Name = name
		build(KitLoader.unpack(text), folder, rank(name) == 1)
		folder.Parent = store
		onStep(i / #names)
	end
	return index
end

return KitLoader
