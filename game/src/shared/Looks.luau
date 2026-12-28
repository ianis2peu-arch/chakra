-- Builds every body in the game: an R6 skeleton with Motor6Ds, dressed in kit pieces. Shared, because the creation screen
-- shows the same body the server will make. The motion clips (client/Poses) drive the joints.
local Creation = require(script.Parent.Data.Creation)
local Kit = require(script.Parent.Kit)

local Looks = {}
local v, cf = Vector3.new, CFrame.new
local c = Color3.fromRGB

-- limb: size, middle seen from the torso; joint: Part0, C0, C1. The standard R6 joints, which the clips were made for.
local BACK, RIGHT, LEFT = CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0), CFrame.new(0, 0, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0), CFrame.new(0, 0, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0)
local Limbs = {
	{ "Torso", v(2, 2, 1), "HumanoidRootPart", "RootJoint", cf() * BACK, cf() * BACK },
	{ "Head", v(1.2, 1.2, 1.2), "Torso", "Neck", cf(0, 1, 0) * BACK, cf(0, -0.5, 0) * BACK },
	{ "Right Arm", v(1, 2, 1), "Torso", "Right Shoulder", cf(1, 0.5, 0) * RIGHT, cf(-0.5, 0.5, 0) * RIGHT },
	{ "Left Arm", v(1, 2, 1), "Torso", "Left Shoulder", cf(-1, 0.5, 0) * LEFT, cf(0.5, 0.5, 0) * LEFT },
	{ "Right Leg", v(1, 2, 1), "Torso", "Right Hip", cf(1, -1, 0) * RIGHT, cf(0.5, 1, 0) * RIGHT },
	{ "Left Leg", v(1, 2, 1), "Torso", "Left Hip", cf(-1, -1, 0) * LEFT, cf(-0.5, 1, 0) * LEFT },
}
local GRIP = cf(0, -0.9, 0) * CFrame.Angles(-math.pi / 2, 0, 0) -- blade along the handle's +Y, edge to -Z
local WEAPONS = { Blade = { 0.6, 4.9 }, Spear = { 3.2, 5.3 }, Katana = { 0.7, 5.1 }, Great = { 0.9, 6.4 }, Hammer = { 1, 2 } } -- where the trail starts and ends

-- style chooses the set of clips
local Bodies = {
	Dummy = { Kits = { "Folk_Dummy" }, Style = "Still" },
	Mournling = { Kits = { "Folk_Mournling" }, Style = "Claw" },
	LanternWretch = { Kits = { "Folk_LanternWretch" }, Style = "Claw" },
	HuskSentinel = { Kits = { "Folk_HuskSentinel" }, Style = "Spear", Weapon = "Spear" },
	Instructor = { Kits = { "Folk_Halvane" }, Style = "Katana", Weapon = "Katana", Colors = { Skin = c(150, 112, 88), Hair = c(118, 122, 128), Eye = c(120, 138, 150) } },
	Ossuin = { Kits = { "Folk_Ossuin" }, Style = "Bell" },
	Smith = { Kits = { "Outfit_Wrap", "Head_Base", "Face_Calm", "Hair_Topknot", "Folk_Apron" }, Style = "Fists", Weapon = "Hammer", Colors = { Skin = c(122, 82, 60), Hair = c(94, 40, 30), Eye = c(110, 150, 90), Coat = c(52, 42, 38), Mark = c(200, 120, 60) } },
}

local function limbPart(name: string, size: Vector3, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.Transparency, p.CastShadow = name, size, 1, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.CanCollide = name == "HumanoidRootPart" or name == "Torso" or name == "Head"
	p.Parent = parent
	return p
end

-- Clones a piece onto the limbs it was modelled for. `colors` fills the parts that take the player's colours.
local function wear(model: Model, kit: string, colors: any, folder: Instance?)
	for _, p in Kit.put(kit, CFrame.identity, 1, folder or model) do
		local limb = model:FindFirstChild(p.Name) :: BasePart
		if p.Name == "Handle" and folder then limb = folder:FindFirstChild("Handle") :: BasePart end
		local channel = p:GetAttribute("Channel")
		if channel then p.Color = colors[channel] or Color3.new(0.5, 0.5, 0.5) end
		p.Anchored, p.Name = false, "Skin"
		p.CFrame = limb.CFrame * cf(p:GetAttribute("Centre"))
		local weld = Instance.new("Weld")
		weld.Part0, weld.Part1, weld.C0 = limb, p, cf(p:GetAttribute("Centre"))
		weld.Parent = p
	end
end

local function skeleton(): Model
	local model = Instance.new("Model")
	local root = limbPart("HumanoidRootPart", v(2, 2, 1), model)
	model.PrimaryPart = root
	for _, l in Limbs do
		local p = limbPart(l[1], l[2], model)
		local parent = model:FindFirstChild(l[3]) :: BasePart
		local joint = Instance.new("Motor6D")
		joint.Name, joint.Part0, joint.Part1, joint.C0, joint.C1 = l[4], parent, p, l[5], l[6]
		joint.Parent = parent
		p.CFrame = parent.CFrame * l[5] * l[6]:Inverse()
	end
	local humanoid = Instance.new("Humanoid")
	humanoid.RigType = Enum.HumanoidRigType.R6
	humanoid.RequiresNeck, humanoid.BreakJointsOnDeath = false, false
	humanoid.HealthDisplayType, humanoid.DisplayDistanceType = Enum.HumanoidHealthDisplayType.AlwaysOff, Enum.HumanoidDisplayDistanceType.None
	humanoid.Parent = model
	return model
end

-- Puts a weapon into the right hand, or takes it away. Also sets the style, which chooses the motion clips.
function Looks.arm(model: Model, weapon: string)
	local old = model:FindFirstChild("Weapon")
	if old then old:Destroy() end
	model:SetAttribute("Style", weapon)
	local reach = WEAPONS[weapon]
	if not reach then return end
	local scale = model:GetScale()
	if scale ~= 1 then model:ScaleTo(1) end
	local folder = Instance.new("Folder")
	folder.Name = "Weapon"
	folder.Parent = model
	local handle = limbPart("Handle", v(0.2, 0.2, 0.2), folder)
	local arm = model:FindFirstChild("Right Arm") :: BasePart
	handle.CanCollide, handle.CanQuery, handle.Massless = false, false, true
	handle.CFrame = arm.CFrame * GRIP
	local joint = Instance.new("Motor6D")
	joint.Name, joint.Part0, joint.Part1, joint.C0 = "SwordMotor", arm, handle, GRIP
	joint.Parent = handle
	for i, y in reach do
		local a = Instance.new("Attachment")
		a.Name, a.Position = "Trail" .. i, v(0, y, 0)
		a.Parent = handle
	end
	wear(model, "Weapon_" .. weapon, {}, folder)
	for _, p in folder:GetChildren() do if p:IsA("BasePart") then p.CollisionGroup = arm.CollisionGroup end end
	if scale ~= 1 then model:ScaleTo(scale) end
end

-- A player's body from the choices of the creation screen.
function Looks.player(look: any, mark: Color3, weapon: string): Model
	local model = skeleton()
	local colors = {
		Skin = Creation.Skins[look.Skin], Hair = Creation.HairColors[look.HairColor], Eye = Creation.EyeColors[look.Eyes], Coat = Creation.OutfitColors[look.Color], Mark = mark,
	}
	for _, kit in { "Outfit_" .. Creation.Outfits[look.Outfit]:gsub(" ", ""), "Head_Base", "Face_" .. Creation.Faces[look.Face], "Hair_" .. Creation.Hairs[look.Hair] } do wear(model, kit, colors) end
	local accessory = Creation.Accessories[look.Accessory]
	if accessory ~= "None" then wear(model, "Acc_" .. accessory:gsub(" ", ""), colors) end
	Looks.arm(model, weapon)
	return model
end

local templates: { [string]: Model } = {}
function Looks.enemy(id: string, scale: number?): Model
	local model = templates[id]
	if not model then
		local body = Bodies[id]
		model = skeleton()
		model.Name = id
		for _, kit in body.Kits do wear(model, kit, body.Colors or {}) end
		if body.Weapon then Looks.arm(model, body.Weapon) end
		model:SetAttribute("Style", body.Style)
		templates[id] = model
	end
	model = model:Clone()
	if scale and scale ~= 1 then model:ScaleTo(scale) end
	return model
end

return Looks
