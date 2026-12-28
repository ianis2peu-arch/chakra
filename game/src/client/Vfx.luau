-- Everything cosmetic: hit sparks, trails, warnings on the ground, projectiles, rings, numbers, shake, sound.
-- Nothing here decides anything. If a message is lost, the game is still correct.
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage.Shared
local Disciplines = require(Shared.Data.Disciplines)
local Statuses = require(Shared.Data.Statuses)
local Net = require(Shared.Net)
local Poses = require(script.Parent.Poses)
local Store = require(script.Parent.Store)
local Ui = require(script.Parent.Ui)

local Vfx = { OnMyHit = nil :: any }
local player = Players.LocalPlayer
local folder = Instance.new("Folder")
folder.Name = "Effects"
folder.Parent = workspace
local PLAIN = Color3.fromRGB(240, 232, 214)

local function colorOf(force: string?): Color3
	return if force and Disciplines[force] then Disciplines[force].Color else PLAIN
end

-- Placeholder sounds that ship with every Roblox client. Swap the ids for authored sounds later.
local Sounds = {
	Swing = { "rbxasset://sounds/swordslash.wav", 0.25 }, Hit = { "rbxasset://sounds/snap.mp3", 0.5 }, Heavy = { "rbxasset://sounds/collide.wav", 0.6 },
	Block = { "rbxasset://sounds/unsheath.wav", 0.35 }, Parry = { "rbxasset://sounds/electronicpingshort.wav", 0.6 }, Dash = { "rbxasset://sounds/swoosh.wav", 0.4 },
	Art = { "rbxasset://sounds/swordlunge.wav", 0.35 }, Click = { "rbxasset://sounds/clickfast.wav", 0.3 }, Gain = { "rbxasset://sounds/electronicpingshort.wav", 0.25 },
}
function Vfx.sound(name: string, at: BasePart?, pitch: number?)
	local data = Sounds[name]
	local sound = Instance.new("Sound")
	sound.SoundId, sound.Volume, sound.PlaybackSpeed, sound.RollOffMaxDistance = data[1], data[2], (pitch or 1) * (0.94 + math.random() * 0.12), 120
	sound.Parent = at or SoundService
	sound:Play()
	Debris:AddItem(sound, 2)
end

local function neon(size: Vector3, cf: CFrame, color: Color3, clear: number, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material, p.Color, p.Transparency, p.Size, p.CFrame = Enum.Material.Neon, color, clear, size, cf
	if shape then p.Shape = shape end
	p.Parent = folder
	return p
end
local function grow(p: Instance, time: number, goal: any, style: Enum.EasingStyle?)
	TweenService:Create(p, TweenInfo.new(time, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
	Debris:AddItem(p, time + 0.05)
end
local flatTurn = CFrame.Angles(0, 0, math.rad(90))
local function disc(at: Vector3, radius: number, color: Color3, clear: number, thick: number?): Part
	return neon(Vector3.new(thick or 0.12, radius * 2, radius * 2), CFrame.new(at) * flatTurn, color, clear, Enum.PartType.Cylinder)
end

local shake, offset = 0, Vector3.zero
function Vfx.shake(power: number)
	if Store.Settings.Shake and not Ui.reduced() then shake = math.min(1.6, math.max(shake, power)) end
end

local function sparks(at: Vector3, color: Color3, count: number, reach: number)
	for _ = 1, count do
		local direction = Vector3.new(math.random() - 0.5, math.random() - 0.25, math.random() - 0.5).Unit
		local p = neon(Vector3.new(0.18, 0.18, 1.5 + math.random()), CFrame.lookAlong(at + direction * 0.8, direction), color, 0)
		grow(p, 0.22, { CFrame = CFrame.lookAlong(at + direction * reach, direction), Size = Vector3.new(0.02, 0.02, 0.2), Transparency = 0.4 })
	end
end

local function flash(at: Vector3, color: Color3, size: number)
	local p = neon(Vector3.one * size * 0.4, CFrame.new(at), color, 0.15, Enum.PartType.Ball)
	grow(p, 0.16, { Size = Vector3.one * size, Transparency = 1 })
end

function Vfx.trail(model: Model, time: number, color: Color3)
	local weapon = model:FindFirstChild("Weapon")
	local hand = model:FindFirstChild("RightHand")
	if not hand then return end
	local long = weapon and #weapon:GetChildren() > 0
	for _, limb in if long then { hand } else { hand, model:FindFirstChild("LeftHand") } do
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position = Vector3.new(0, 0, if long then -1.4 else 0.5)
		b.Position = Vector3.new(0, 0, if long then -5 else -0.6)
		a.Parent, b.Parent = limb, limb
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1, trail.Lifetime, trail.LightEmission, trail.FaceCamera = a, b, 0.16, 0.6, false
		trail.Color = ColorSequence.new(color)
		trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) })
		trail.Parent = limb
		task.delay(time, function() trail.Enabled = false end)
		for _, item in { a, b, trail } do Debris:AddItem(item, time + 0.3) end
	end
end

local function number(at: Vector3, text: string, color: Color3, size: number)
	if not Store.Settings.Numbers then return end
	local anchor = neon(Vector3.one * 0.1, CFrame.new(at + Vector3.new(math.random() * 2 - 1, 2.4, math.random() * 2 - 1)), color, 1)
	local gui = Ui.make("BillboardGui", { Size = UDim2.fromOffset(160, 40), AlwaysOnTop = true, LightInfluence = 0, Parent = anchor })
	Ui.make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = text, TextSize = size, FontFace = Ui.Title, TextColor3 = color, TextStrokeTransparency = 0.4, Parent = gui })
	grow(anchor, 0.75, { CFrame = anchor.CFrame + Vector3.new(0, 3, 0) })
end

local function rootOf(model: any): BasePart?
	return typeof(model) == "Instance" and model:IsA("Model") and model.PrimaryPart or nil
end

local On = {}

function On.Pose(model, pose, windup, recover)
	if not rootOf(model) then return end
	Poses.play(model, pose, windup, recover)
	task.delay(windup * 0.7, function()
		if model.Parent then Vfx.trail(model, windup * 0.3 + 0.1, PLAIN) end
	end)
end
function On.Dash(model)
	local root = rootOf(model)
	if root then Vfx.dash(model) end
end
function Vfx.dash(model: Model)
	local root = rootOf(model) :: BasePart
	Poses.play(model, "Dash", 0.05, 0.25)
	Vfx.sound("Dash", root)
	for i = 1, 3 do
		task.delay(i * 0.04, function()
			if root.Parent then grow(neon(Vector3.new(1.6, 3.4, 0.3), root.CFrame, PLAIN, 0.6), 0.25, { Transparency = 1, Size = Vector3.new(0.4, 2.6, 0.1) }) end
		end)
	end
end
function On.Miss(model)
	local root = rootOf(model)
	if root then number(root.Position, "dodged", Ui.C.Dim, 18) end
end
function On.Block(model)
	local root = rootOf(model)
	if not root then return end
	Vfx.sound("Block", root)
	sparks(root.Position + root.CFrame.LookVector * 1.6 + Vector3.new(0, 1, 0), PLAIN, 4, 3)
end
function On.Parry(model, attacker)
	local root = rootOf(model)
	if not root then return end
	local at = root.Position + root.CFrame.LookVector * 2 + Vector3.new(0, 1, 0)
	Vfx.sound("Parry", root)
	flash(at, Ui.C.Gold, 6)
	sparks(at, Ui.C.Gold, 10, 7)
	number(root.Position, "PERFECT", Ui.C.Gold, 26)
	if model == player.Character or attacker == player.Character then Vfx.shake(0.7) end
end
function On.Break(model)
	local root = rootOf(model)
	if not root then return end
	Vfx.sound("Heavy", root, 0.7)
	flash(root.Position, Ui.C.Blood, 9)
	sparks(root.Position, Ui.C.Blood, 12, 8)
	number(root.Position, "GUARD BROKEN", Ui.C.Blood, 26)
	if model == player.Character then Vfx.shake(1) end
end
function On.Hit(model, attacker, damage, force, reaction, beat)
	local root = rootOf(model)
	if not root then return end
	local color = colorOf(force)
	Vfx.sound(if damage >= 24 then "Heavy" else "Hit", root, 1 + (beat or 0) * 0.08)
	sparks(root.Position + Vector3.new(0, 0.6, 0), if beat and beat > 0 then Ui.C.Gold else color, math.clamp(3 + damage // 8, 3, 11), 4 + damage / 14)
	flash(root.Position, color, 3 + math.min(5, damage / 10))
	local mine, me = attacker == player.Character, model == player.Character
	number(root.Position, tostring(damage), if me then Ui.C.Blood elseif beat and beat > 0 then Ui.C.Gold else color:Lerp(PLAIN, 0.35), math.clamp(18 + damage / 2.4, 18, 44))
	if reaction and reaction ~= "" then number(root.Position + Vector3.new(0, 2, 0), string.upper(reaction), color, 24) end
	if mine or me then Vfx.shake(math.clamp(damage / 40, 0.15, 1.1)) end
	if mine and Vfx.OnMyHit then Vfx.OnMyHit(model, damage) end
end
function On.Tick(model, damage, status)
	local root = rootOf(model)
	if root then number(root.Position, tostring(damage), Statuses[status].Color, 16) end
end
function On.Art(model, _id, force)
	local root = rootOf(model)
	if not root then return end
	local color = colorOf(force)
	Vfx.sound("Art", root)
	grow(disc(root.Position - Vector3.new(0, 2.6, 0), 2, color, 0.35), 0.4, { Size = Vector3.new(0.05, 16, 16), Transparency = 1 })
	Vfx.trail(model, 0.3, color)
end

local shots: { [number]: any } = {}
function On.Shot(id, at, direction, speed, radius, range, force)
	local color = colorOf(force)
	local core = neon(Vector3.new(radius * 0.7, radius * 0.7, radius * 1.8), CFrame.lookAlong(at, direction), color, 0.1)
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position, b.Position = Vector3.new(0, radius * 0.5, 0), Vector3.new(0, -radius * 0.5, 0)
	a.Parent, b.Parent = core, core
	Ui.make("Trail", { Attachment0 = a, Attachment1 = b, Lifetime = 0.25, LightEmission = 0.7, Color = ColorSequence.new(color), Transparency = NumberSequence.new(0.3, 1), Parent = core })
	Ui.make("PointLight", { Color = color, Range = 12, Brightness = 2, Parent = core })
	shots[id] = { part = core, dir = direction, speed = speed, ends = os.clock() + range / speed + 0.3, color = color }
end
function On.ShotEnd(id, at)
	local shot = shots[id]
	if not shot then return end
	shots[id] = nil
	shot.part:Destroy()
	flash(at, shot.color, 5)
	sparks(at, shot.color, 6, 5)
end

function On.Zone(at, radius, duration, force)
	local color = if force ~= "" then colorOf(force) else Ui.C.Teal
	local floor = disc(at + Vector3.new(0, 0.15, 0), 0.5, color, 0.6)
	TweenService:Create(floor, TweenInfo.new(0.3), { Size = Vector3.new(0.12, radius * 2, radius * 2) }):Play()
	local emitter = Ui.make("ParticleEmitter", {
		Color = ColorSequence.new(color), LightEmission = 0.6, Size = NumberSequence.new(0.7, 0), Lifetime = NumberRange.new(0.7, 1.3), Rate = radius * 9,
		Speed = NumberRange.new(4, 9), EmissionDirection = Enum.NormalId.Right, Transparency = NumberSequence.new(0.2, 1), Parent = floor,
	})
	task.delay(duration, function()
		emitter.Enabled = false
		grow(floor, 0.8, { Transparency = 1 })
	end)
end

local rings = {}
function On.Ring(center, range, speed)
	local parts = {}
	for i = 1, 36 do parts[i] = neon(Vector3.new(1, 3.4, 1), CFrame.new(center), Ui.C.Teal, 0.25) end
	table.insert(rings, { center = center, r = 4, range = range, speed = speed, parts = parts })
	Vfx.sound("Gain", nil, 0.35)
	Vfx.shake(0.8)
end

-- Where an enemy is about to hit. Fills up during the windup. A double border means blocking will not help.
function On.Warn(shape, cf, a, b, time, unblockable)
	local color = if unblockable then Ui.C.Violet else Ui.C.Blood
	local up = CFrame.new(0, 0.25, 0)
	if shape == "Circle" then
		local at = (cf * up).Position
		grow(disc(at, a, color, 0.78), time, { Transparency = 0.7 })
		grow(disc(at + Vector3.new(0, 0.05, 0), 0.4, color, 0.45), time, { Size = Vector3.new(0.12, a * 2, a * 2) }, Enum.EasingStyle.Linear)
	else
		grow(neon(Vector3.new(a, 0.12, b), cf * up, color, 0.8), time, { Transparency = 0.7 })
		local fill = neon(Vector3.new(a, 0.14, 0.2), cf * up * CFrame.new(0, 0.05, b / 2), color, 0.45)
		grow(fill, time, { Size = Vector3.new(a, 0.14, b), CFrame = cf * up * CFrame.new(0, 0.05, 0) }, Enum.EasingStyle.Linear)
	end
end

function On.Fade(model, yielded)
	if not rootOf(model) or yielded then return end
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") and item.Transparency < 1 then TweenService:Create(item, TweenInfo.new(1.1), { Transparency = 1 }):Play() end
	end
	for i = 1, 8 do
		task.delay(i * 0.08, function()
			local root = rootOf(model)
			if not root then return end
			local p = neon(Vector3.one * 0.35, CFrame.new(root.Position + Vector3.new(math.random() * 4 - 2, math.random() * 3 - 1, math.random() * 4 - 2)), Ui.C.Teal, 0.2)
			grow(p, 1.3, { CFrame = p.CFrame + Vector3.new(0, 9, 0), Transparency = 1 })
		end)
	end
end
function On.LevelUp(model)
	local root = rootOf(model)
	if not root then return end
	Vfx.sound("Gain", root)
	local pillar = neon(Vector3.new(24, 5, 5), root.CFrame * CFrame.new(0, 9, 0) * flatTurn, Ui.C.Gold, 0.4, Enum.PartType.Cylinder)
	grow(pillar, 0.9, { Size = Vector3.new(30, 0.2, 0.2), Transparency = 1 })
end

function Vfx.hurtFlash()
	local effect = Lighting:FindFirstChild("HurtTint") or Ui.make("ColorCorrectionEffect", { Name = "HurtTint", Parent = Lighting })
	effect.TintColor = Color3.fromRGB(255, 176, 168)
	Ui.tween(effect, 0.35, { TintColor = Color3.new(1, 1, 1) })
end

function Vfx.start()
	Net.Fx.OnClientEvent:Connect(function(kind, ...)
		if On[kind] then On[kind](...) end
	end)
	RunService.RenderStepped:Connect(function(dt)
		for id, shot in shots do
			shot.part.CFrame += shot.dir * shot.speed * dt
			if os.clock() > shot.ends then
				shot.part:Destroy()
				shots[id] = nil
			end
		end
		for i = #rings, 1, -1 do
			local ring = rings[i]
			ring.r += ring.speed * dt
			local gone = ring.r > ring.range
			for k, p in ring.parts do
				if gone then p:Destroy() continue end
				local angle = k / #ring.parts * math.pi * 2
				local wide = ring.r * math.pi * 2 / #ring.parts * 1.05
				p.Size = Vector3.new(wide, 3.4, 0.9)
				p.CFrame = CFrame.new(ring.center) * CFrame.Angles(0, angle, 0) * CFrame.new(0, 1.7, -ring.r)
				p.Transparency = 0.2 + 0.6 * ring.r / ring.range
			end
			if gone then table.remove(rings, i) end
		end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			shake = math.max(0, shake - dt * 4.5)
			local power = shake * shake * 0.55
			offset = offset:Lerp(Vector3.new(math.random() - 0.5, math.random() - 0.5, 0) * power * 2, math.min(1, dt * 40))
			if shake > 0 or offset.Magnitude > 0.005 then humanoid.CameraOffset = offset end
		end
	end)
end

return Vfx
