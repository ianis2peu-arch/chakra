-- Builds every original body in the game out of parts: hair, eyes, clothes, weapons, enemy bodies.
-- Shared, because the creation screen shows the same result the server will make.
local Players = game:GetService("Players")

local Creation = require(script.Parent.Data.Creation)
local Enemies = require(script.Parent.Data.Enemies)

local Looks = {}
local rad = math.rad

-- One welded, weightless part. spec: Shape, Size, At (Vector3), Turn (degrees), Color, Material
local function piece(limb: BasePart, spec, color: Color3, scale: number?): BasePart
	local s = scale or 1
	local part
	if spec.Shape == "Wedge" then
		part = Instance.new("WedgePart")
	else
		part = Instance.new("Part")
		if spec.Shape then part.Shape = Enum.PartType[spec.Shape] end
	end
	part.Size = spec.Size * s
	part.Color = spec.Color or color
	part.Material = spec.Material or Enum.Material.SmoothPlastic
	part.Transparency = spec.Clear or 0
	part.CanCollide, part.CanQuery, part.CanTouch, part.Massless = false, false, false, true
	part.CastShadow = spec.Material ~= Enum.Material.Neon
	local turn = spec.Turn or Vector3.zero
	part.CFrame = limb.CFrame * CFrame.new(spec.At * s) * CFrame.Angles(rad(turn.X), rad(turn.Y), rad(turn.Z))
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1, weld.Parent = limb, part, part
	return part
end

local v = Vector3.new
local Hairs = {
	Shorn = { { Size = v(1.24, 0.34, 1.24), At = v(0, 0.52, 0) } },
	Swept = {
		{ Size = v(1.3, 0.42, 1.3), At = v(0, 0.5, 0.02) }, { Size = v(1.3, 0.7, 0.3), At = v(0, 0.22, 0.56) },
		{ Shape = "Wedge", Size = v(1.1, 0.34, 0.7), At = v(0.14, 0.62, -0.44), Turn = v(-18, 180, 6) },
		{ Shape = "Wedge", Size = v(0.24, 0.6, 0.6), At = v(0.6, 0.2, -0.1), Turn = v(180, 0, 0) },
	},
	Topknot = {
		{ Size = v(1.26, 0.36, 1.26), At = v(0, 0.5, 0) }, { Shape = "Ball", Size = v(0.62, 0.62, 0.62), At = v(0, 0.98, 0.2) },
		{ Size = v(0.3, 0.12, 0.3), At = v(0, 0.7, 0.18), Color = Color3.fromRGB(150, 44, 44) }, { Shape = "Wedge", Size = v(0.2, 0.7, 0.3), At = v(-0.56, 0.1, -0.42), Turn = v(180, 0, 0) },
	},
	Loose = {
		{ Size = v(1.32, 0.44, 1.32), At = v(0, 0.5, 0) }, { Size = v(1.3, 1.9, 0.34), At = v(0, -0.36, 0.56), Turn = v(6, 0, 0) },
		{ Size = v(0.24, 1.2, 0.8), At = v(0.6, -0.1, 0.2) }, { Size = v(0.24, 1.2, 0.8), At = v(-0.6, -0.1, 0.2) },
		{ Shape = "Wedge", Size = v(0.5, 0.5, 0.2), At = v(-0.3, 0.36, -0.62), Turn = v(180, 0, 0) },
	},
	Spined = {
		{ Size = v(1.26, 0.4, 1.26), At = v(0, 0.48, 0) }, { Shape = "Wedge", Size = v(0.34, 0.8, 0.6), At = v(0, 0.9, -0.1), Turn = v(-20, 0, 0) },
		{ Shape = "Wedge", Size = v(0.34, 0.7, 0.6), At = v(0.42, 0.78, 0.1), Turn = v(-26, 0, -26) }, { Shape = "Wedge", Size = v(0.34, 0.7, 0.6), At = v(-0.42, 0.78, 0.1), Turn = v(-26, 0, 26) },
		{ Shape = "Wedge", Size = v(0.4, 0.8, 0.6), At = v(0, 0.6, 0.56), Turn = v(-60, 0, 0) },
	},
	Hooded = {
		{ Size = v(1.44, 0.5, 1.44), At = v(0, 0.52, 0.06) }, { Size = v(0.16, 1.2, 1.3), At = v(0.66, 0, 0.1) }, { Size = v(0.16, 1.2, 1.3), At = v(-0.66, 0, 0.1) },
		{ Size = v(1.44, 1.3, 0.16), At = v(0, -0.02, 0.7) }, { Shape = "Wedge", Size = v(1.44, 0.4, 0.5), At = v(0, 0.86, 0.5), Turn = v(0, 0, 0) },
	},
}
local Brow = { Calm = 0, Stern = 16, Tired = -12, Scarred = 8 }

local function description(skin: Color3, top: Color3, legs: Color3): HumanoidDescription
	local d = Instance.new("HumanoidDescription")
	d.HeadColor, d.LeftArmColor, d.RightArmColor = skin, skin, skin
	d.TorsoColor, d.LeftLegColor, d.RightLegColor = top, legs, legs
	return d
end

function Looks.describe(look): HumanoidDescription
	local color = Creation.OutfitColors[look.Color]
	return description(Creation.Skins[look.Skin], color, color:Lerp(Color3.new(0, 0, 0), 0.35))
end

local function limbs(model: Model): (BasePart?, BasePart?, BasePart?)
	return model:FindFirstChild("Head") :: any, model:FindFirstChild("UpperTorso") :: any, model:FindFirstChild("LowerTorso") :: any
end

-- Dresses a rig that already has the right body colours. Everything goes in one folder, so it can be redone.
function Looks.dress(model: Model, look, mark: Color3?)
	local old = model:FindFirstChild("Look")
	if old then old:Destroy() end
	local head, torso, hips = limbs(model)
	if not (head and torso and hips) then return end
	local folder = Instance.new("Folder")
	folder.Name = "Look"
	local function add(limb, spec, color) piece(limb, spec, color).Parent = folder end

	for _, item in head:GetChildren() do if item:IsA("Decal") then item:Destroy() end end
	if head:IsA("MeshPart") then head.TextureID = "" end -- newer heads have the default face painted on
	local hair, eyes = Creation.HairColors[look.HairColor], Creation.EyeColors[look.Eyes]
	local color = Creation.OutfitColors[look.Color]
	local dark, light = color:Lerp(Color3.new(0, 0, 0), 0.4), color:Lerp(Color3.new(1, 1, 1), 0.35)
	local face = Creation.Faces[look.Face]
	for _, side in { -1, 1 } do
		add(head, { Size = v(0.26, 0.2, 0.06), At = v(0.27 * side, 0.02, -0.6) }, Color3.fromRGB(238, 236, 230))
		add(head, { Size = v(0.13, 0.2, 0.07), At = v(0.25 * side, 0.02, -0.605) }, eyes)
		add(head, { Size = v(0.34, 0.07, 0.08), At = v(0.27 * side, 0.2, -0.6), Turn = v(0, 0, Brow[face] * side) }, hair)
	end
	add(head, { Size = v(0.22, 0.04, 0.05), At = v(0, -0.3, -0.6) }, Color3.fromRGB(110, 62, 56))
	if face == "Scarred" then add(head, { Size = v(0.05, 0.6, 0.05), At = v(0.3, 0, -0.62), Turn = v(0, 0, -14) }, Color3.fromRGB(170, 90, 84)) end
	if face == "Tired" then for _, side in { -1, 1 } do add(head, { Size = v(0.24, 0.05, 0.05), At = v(0.27 * side, -0.13, -0.6) }, Color3.fromRGB(120, 92, 104)) end end

	local style = Creation.Hairs[look.Hair]
	for _, spec in Hairs[style] do add(head, spec, if style == "Hooded" then dark else hair) end

	-- clothes: a crossed collar, sash and skirt, and one part for each outfit
	add(torso, { Size = v(0.3, 1.5, 0.1), At = v(0.24, 0.05, -0.53), Turn = v(0, 0, 24) }, light)
	add(torso, { Size = v(0.3, 1.5, 0.1), At = v(-0.24, 0.05, -0.55), Turn = v(0, 0, -24) }, light)
	add(hips, { Size = v(2.08, 0.42, 1.12), At = v(0, 0.2, 0) }, mark or Color3.fromRGB(150, 44, 44))
	add(hips, { Size = v(0.3, 1.1, 0.1), At = v(0.55, -0.45, -0.56), Turn = v(-6, 0, 4) }, mark or Color3.fromRGB(150, 44, 44))
	local outfit = Creation.Outfits[look.Outfit]
	if outfit == "Long Coat" then
		add(hips, { Size = v(2.1, 1.9, 0.14), At = v(0, -0.85, 0.52), Turn = v(8, 0, 0) }, dark)
		add(hips, { Size = v(0.14, 1.7, 0.9), At = v(1.06, -0.75, 0.08) }, dark)
		add(hips, { Size = v(0.14, 1.7, 0.9), At = v(-1.06, -0.75, 0.08) }, dark)
	elseif outfit == "Pauldron" then
		add(torso, { Size = v(0.86, 0.3, 1.2), At = v(1.35, 0.78, 0), Turn = v(0, 0, -16), Material = Enum.Material.Metal }, light)
		add(torso, { Size = v(0.74, 0.26, 1.1), At = v(1.5, 0.52, 0), Turn = v(0, 0, -24), Material = Enum.Material.Metal }, dark)
		add(torso, { Size = v(2.3, 0.2, 1.1), At = v(0, 0.2, 0), Turn = v(0, 0, 34) }, dark)
	else
		add(torso, { Size = v(2.06, 0.3, 1.1), At = v(0, -0.5, 0) }, dark)
	end
	local extra = Creation.Accessories[look.Accessory]
	if extra == "Half Mask" then
		add(head, { Size = v(1.22, 0.5, 0.12), At = v(0, -0.34, -0.58) }, dark)
	elseif extra == "Reed Hat" then
		add(head, { Shape = "Cylinder", Size = v(0.16, 2.9, 2.9), At = v(0, 0.66, 0), Turn = v(0, 0, 90) }, Color3.fromRGB(178, 150, 96))
		add(head, { Shape = "Cylinder", Size = v(0.3, 1.5, 1.5), At = v(0, 0.86, 0), Turn = v(0, 0, 90) }, Color3.fromRGB(160, 132, 82))
	elseif extra == "Scarf" then
		add(torso, { Size = v(1.5, 0.42, 1.3), At = v(0, 0.94, 0) }, mark or light)
		add(torso, { Size = v(0.4, 1.7, 0.12), At = v(-0.5, 0.1, 0.62), Turn = v(-10, 0, 8) }, mark or light)
	end
	folder.Parent = model
end

local Steel, Wood = Color3.fromRGB(186, 194, 204), Color3.fromRGB(84, 62, 46)
local WeaponParts = {
	Blade = {
		{ Size = v(0.18, 0.9, 0.26), At = v(0, -0.2, -0.1), Turn = v(90, 0, 0), Color = Wood }, { Size = v(0.5, 0.12, 0.5), At = v(0, -0.2, -0.6), Turn = v(90, 0, 0), Color = Color3.fromRGB(150, 120, 66), Material = Enum.Material.Metal },
		{ Size = v(0.1, 3.4, 0.34), At = v(0, -0.2, -2.3), Turn = v(90, 0, 0), Color = Steel, Material = Enum.Material.Metal }, { Shape = "Wedge", Size = v(0.1, 0.34, 0.6), At = v(0, -0.2, -4.28), Turn = v(0, 0, 0), Color = Steel, Material = Enum.Material.Metal },
	},
	Spear = {
		{ Size = v(0.2, 7, 0.2), At = v(0, -0.2, -1.2), Turn = v(90, 0, 0), Color = Wood }, { Size = v(0.14, 1.2, 0.42), At = v(0, -0.2, -5.1), Turn = v(90, 0, 0), Color = Steel, Material = Enum.Material.Metal },
		{ Size = v(0.34, 0.4, 0.34), At = v(0, -0.2, -4.4), Turn = v(90, 0, 0), Color = Color3.fromRGB(150, 44, 44) },
	},
	Fists = {},
}

function Looks.arm(model: Model, weapon: string)
	local old = model:FindFirstChild("Weapon")
	if old then old:Destroy() end
	local hand = model:FindFirstChild("RightHand") :: BasePart?
	if not hand then return end
	local folder = Instance.new("Folder")
	folder.Name = "Weapon"
	for _, spec in WeaponParts[weapon] do piece(hand, spec, Steel).Parent = folder end
	folder.Parent = model
end

local Bodies = {
	Mournling = function(add, head, torso, _, data)
		add(torso, { Size = v(2.3, 1.2, 1.3), At = v(0, 0.35, 0.12), Turn = v(-10, 0, 0) })
		add(head, { Size = v(1.5, 1.5, 1.5), At = v(0, 0.12, 0.1) })
		add(head, { Size = v(0.9, 0.62, 0.1), At = v(0, -0.05, -0.68), Color = Color3.fromRGB(14, 16, 22) })
		for _, side in { -1, 1 } do add(head, { Size = v(0.12, 0.34, 0.06), At = v(0.2 * side, 0, -0.75), Color = data.Glow, Material = Enum.Material.Neon }) end
		for i = -1, 1 do add(torso, { Shape = "Wedge", Size = v(0.5, 1.9, 0.3), At = v(0.6 * i, -1.2, 0.5), Turn = v(180, 0, 6 * i) }) end
	end,
	LanternWretch = function(add, head, torso, _, data)
		add(head, { Size = v(1.3, 0.24, 1.3), At = v(0, 0.66, 0), Color = Wood })
		add(head, { Size = v(1.1, 1.05, 1.1), At = v(0, 0, 0), Color = data.Glow, Material = Enum.Material.Neon })
		for x = -1, 1, 2 do for z = -1, 1, 2 do add(head, { Size = v(0.14, 1.3, 0.14), At = v(0.58 * x, 0, 0.58 * z), Color = Wood }) end end
		add(head, { Size = v(1.3, 0.2, 1.3), At = v(0, -0.62, 0), Color = Wood })
		add(torso, { Size = v(2.2, 1.7, 1.2), At = v(0, 0, 0.1) })
	end,
	HuskSentinel = function(add, head, torso, hips, data)
		add(head, { Size = v(1.34, 1.3, 1.34), At = v(0, 0.06, 0), Material = Enum.Material.CorrodedMetal })
		add(head, { Size = v(0.9, 0.12, 0.1), At = v(0, 0.06, -0.68), Color = data.Glow, Material = Enum.Material.Neon })
		add(head, { Shape = "Wedge", Size = v(0.2, 0.9, 0.9), At = v(0, 0.96, 0.1), Material = Enum.Material.CorrodedMetal })
		add(torso, { Size = v(2.5, 1.9, 1.5), At = v(0, 0, 0), Material = Enum.Material.CorrodedMetal })
		for _, side in { -1, 1 } do add(torso, { Size = v(1.2, 0.8, 1.5), At = v(1.5 * side, 0.7, 0), Turn = v(0, 0, -14 * side), Material = Enum.Material.CorrodedMetal }) end
		add(hips, { Size = v(2.3, 1.1, 1.4), At = v(0, -0.5, 0), Material = Enum.Material.CorrodedMetal })
	end,
	Dummy = function(add, head, torso, hips)
		local straw, rope = Color3.fromRGB(196, 168, 104), Color3.fromRGB(96, 70, 48)
		add(head, { Shape = "Ball", Size = v(1.5, 1.5, 1.5), At = v(0, 0.05, 0), Color = straw, Material = Enum.Material.Grass })
		add(torso, { Size = v(2.2, 1.8, 1.4), At = v(0, 0, 0), Color = straw, Material = Enum.Material.Grass })
		add(torso, { Size = v(2.3, 0.2, 1.5), At = v(0, 0.3, 0), Color = rope })
		add(torso, { Size = v(2.3, 0.2, 1.5), At = v(0, -0.4, 0), Color = rope })
		add(torso, { Shape = "Cylinder", Size = v(0.1, 0.9, 0.9), At = v(0, 0, -0.72), Turn = v(0, 90, 0), Color = Color3.fromRGB(150, 44, 44) })
		add(hips, { Size = v(2, 0.8, 1.3), At = v(0, -0.2, 0), Color = straw, Material = Enum.Material.Grass })
	end,
	Instructor = function(add, head, torso, hips)
		local cloth, hair = Color3.fromRGB(150, 146, 138), Color3.fromRGB(206, 206, 212)
		add(head, { Size = v(1.28, 0.36, 1.28), At = v(0, 0.5, 0), Color = hair })
		add(head, { Size = v(0.4, 0.9, 0.3), At = v(0, 0.1, 0.66), Color = hair })
		add(head, { Size = v(0.5, 0.5, 0.2), At = v(0, -0.42, -0.6), Color = hair })
		for _, side in { -1, 1 } do add(head, { Size = v(0.24, 0.08, 0.06), At = v(0.27 * side, 0.02, -0.6), Color = Color3.fromRGB(40, 34, 34) }) end
		add(torso, { Size = v(2.1, 0.4, 1.12), At = v(0, 0.7, 0), Color = cloth })
		add(hips, { Size = v(2.1, 1.8, 0.14), At = v(0, -0.8, 0.52), Turn = v(8, 0, 0) })
		add(hips, { Size = v(2.08, 0.36, 1.12), At = v(0, 0.2, 0), Color = cloth })
	end,
	Ossuin = function(add, head, torso, hips, data)
		add(head, { Shape = "Cylinder", Size = v(1.7, 1.9, 1.9), At = v(0, 0.2, 0), Turn = v(0, 0, 90), Color = Color3.fromRGB(96, 104, 84), Material = Enum.Material.CorrodedMetal })
		add(head, { Shape = "Cylinder", Size = v(0.3, 2.4, 2.4), At = v(0, -0.62, 0), Turn = v(0, 0, 90), Color = Color3.fromRGB(80, 90, 74), Material = Enum.Material.CorrodedMetal })
		for _, side in { -1, 1 } do add(head, { Size = v(0.2, 0.34, 0.1), At = v(0.3 * side, 0.1, -0.95), Color = data.Glow, Material = Enum.Material.Neon }) end
		add(torso, { Size = v(2.6, 1.9, 1.7), At = v(0, 0, 0) })
		for i = -2, 2 do add(torso, { Size = v(0.2, 1.4, 0.2), At = v(0.42 * i, 0.1, -0.9), Color = Color3.fromRGB(196, 192, 172) }) end
		for i = -2, 2 do add(hips, { Shape = "Wedge", Size = v(0.5, 2.2, 0.4), At = v(0.45 * i, -1.1, 0.55), Turn = v(180, 0, 5 * i) }) end
		for _, side in { -1, 1 } do add(torso, { Shape = "Ball", Size = v(1.5, 1.5, 1.5), At = v(1.5 * side, 0.8, 0), Color = Color3.fromRGB(96, 104, 84), Material = Enum.Material.CorrodedMetal }) end
	end,
}

local templates: { [string]: Model } = {}

function Looks.rig(d: HumanoidDescription): Model
	return Players:CreateHumanoidModelFromDescriptionAsync(d, Enum.HumanoidRigType.R15)
end

function Looks.enemy(id: string): Model
	local template = templates[id]
	if not template then
		local data = Enemies[id]
		local skin = if data.Human then Color3.fromRGB(206, 154, 112) else data.Color
		template = Looks.rig(description(skin, data.Color, data.Color:Lerp(Color3.new(0, 0, 0), 0.3)))
		template.Name = data.Name
		local head, torso, hips = limbs(template)
		local animate = template:FindFirstChild("Animate") -- keep the two default motions, drop the player script
		for name, set in { Run = "run", Idle = "idle" } do
			local source = animate and animate:FindFirstChild(set)
			local animation = source and source:FindFirstChildOfClass("Animation")
			if animation then
				animation.Name = name
				animation.Parent = template
			end
		end
		for _, item in template:GetDescendants() do
			if item:IsA("Decal") or item:IsA("LuaSourceContainer") then item:Destroy() end
		end
		local folder = Instance.new("Folder")
		folder.Name = "Look"
		Bodies[id](function(limb, spec) piece(limb, spec, data.Color).Parent = folder end, head, torso, hips, data)
		folder.Parent = template
		template:ScaleTo(data.Scale)
		local humanoid = template:FindFirstChildOfClass("Humanoid") :: Humanoid
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.BreakJointsOnDeath = false
		templates[id] = template
	end
	return template:Clone()
end

return Looks
