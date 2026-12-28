-- Which effect belongs to which event. Everything here is cosmetic: if a message is lost, the game is still correct.
-- A hit is never one layer: a hard shard shape, sparks, dark ink, a light, a sound with body, and a moment of stillness.
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage.Shared
local Disciplines = require(Shared.Data.Disciplines)
local Enemies = require(Shared.Data.Enemies)
local Statuses = require(Shared.Data.Statuses)
local Weapons = require(Shared.Data.Weapons)
local Net = require(Shared.Net)
local Build = require(Shared.Rules.Build)
local Fx = require(script.Parent.Fx)
local Poses = require(script.Parent.Poses)
local Sounds = require(script.Parent.Sounds)
local Store = require(script.Parent.Store)
local Ui = require(script.Parent.Ui)

local Vfx = { OnMyHit = nil :: any, OnMyUltimate = nil :: any }
local player = Players.LocalPlayer
local rgb = Color3.fromRGB
local PALE, WHITE_HOT, GOLD, EMBER, BLOOD, DUST = rgb(226, 226, 220), rgb(255, 250, 240), rgb(255, 176, 74), rgb(255, 112, 40), rgb(196, 28, 34), rgb(120, 108, 96)
local up, flatTurn = Vector3.yAxis, CFrame.Angles(0, 0, math.rad(90))
local flat = Vector3.new(1, 0, 1)
local STEEL = { Blade = true, Spear = true, Katana = true, Great = true }

-- one deep colour for each force, so that a glance tells who did what
local Tone = { Flame = rgb(255, 92, 30), Tide = rgb(38, 130, 200), Gale = rgb(196, 226, 220), Stone = rgb(176, 128, 78), Storm = rgb(132, 92, 255), Nature = rgb(104, 160, 60) }
local function colorOf(force: string?): Color3
	return if force then Tone[force] or (Disciplines[force] and Disciplines[force].Color) or PALE else PALE
end

function Vfx.sound(name: string, at: BasePart?, pitch: number?) Sounds.play(name, at, pitch) end
Vfx.shake = Fx.shake

local function rootOf(model: any): BasePart?
	return typeof(model) == "Instance" and model:IsA("Model") and model.PrimaryPart or nil
end
local function isMe(model): boolean return model ~= nil and model == player.Character end
local function spin(): number return math.random() * math.pi * 2 end

local function plate(size: Vector3, cf: CFrame, color: Color3, clear: number, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material, p.Color, p.Transparency, p.Size, p.CFrame = Enum.Material.Neon, color, clear, size, cf
	if shape then p.Shape = shape end
	p.Parent = Fx.Folder
	return p
end
local function tween(p: Instance, time: number, goal: any, style: Enum.EasingStyle?)
	TweenService:Create(p, TweenInfo.new(time, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
	Debris:AddItem(p, time + 0.05)
end

local function number(at: Vector3, words: string, color: Color3, size: number)
	if not Store.Settings.Numbers then return end
	local anchor = plate(Vector3.one * 0.1, CFrame.new(at + Vector3.new(math.random() * 3 - 1.5, 2 + math.random(), math.random() * 3 - 1.5)), color, 1)
	local gui = Ui.make("BillboardGui", { Size = UDim2.fromOffset(260, 80), AlwaysOnTop = true, LightInfluence = 0, Parent = anchor })
	local label = Ui.make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = words, TextSize = size * 1.7, FontFace = Font.new(Ui.Title.Family, Enum.FontWeight.Bold, Enum.FontStyle.Italic), TextColor3 = color, Rotation = -4, Parent = gui },
		{ Ui.make("UIStroke", { Color = rgb(16, 12, 14), Thickness = 2.5 }) })
	TweenService:Create(label, TweenInfo.new(0.14, Enum.EasingStyle.Back), { TextSize = size }):Play()
	task.delay(0.5, function() TweenService:Create(label, TweenInfo.new(0.3), { TextTransparency = 1 }):Play() end)
	tween(anchor, 0.85, { CFrame = anchor.CFrame + Vector3.new(0, 2.2, 0) })
end

----------------------------------------------------------------------
-- Swings
----------------------------------------------------------------------
local More = {} -- the later cuts of a move, by its clip
for _, weapon in Weapons do
	for _, step in weapon.Chain do More[step.Pose] = step.More end
	More[weapon.Heavy.Pose] = weapon.Heavy.More
end
local swings = setmetatable({}, { __mode = "k" }) :: any -- the swing a body is in, so that a feint can call it off

-- The crescent lies in the plane the blade really moved through: two looks at its tip give that plane.
local function cut(model: Model, windup: number, color: Color3?, token: any)
	local root = rootOf(model)
	if not root then return end
	local style = model:GetAttribute("Style") or "Fists"
	local steel = STEEL[style] == true
	local heavy = windup > 0.36
	task.delay(windup * 0.62, function()
		if not root.Parent or swings[model] ~= token or model:GetAttribute("State") == "Stunned" then return end
		Fx.trail(model, windup * 0.38 + 0.14, color)
		Sounds.play(if heavy then "SwingHeavy" elseif steel then "Steel" else "Swing", root)
		local weapon = model:FindFirstChild("Weapon")
		local tip = weapon and weapon:FindFirstChild("Trail2", true) :: Attachment?
		if not tip then return end
		local a = tip.WorldPosition - root.Position
		task.wait(math.max(0.05, windup * 0.38))
		if not tip.Parent or not root.Parent or swings[model] ~= token then return end
		local b = tip.WorldPosition - root.Position
		local reach = math.max(a.Magnitude, b.Magnitude)
		local normal = a:Cross(b)
		if normal.Magnitude < reach * reach * 0.35 then -- hardly turned: a thrust
			local d = root.CFrame.LookVector
			Fx.piece("Fx_Shard", CFrame.lookAlong(root.Position + d * 2 + up * 0.4, d) * CFrame.Angles(-math.pi / 2, 0, 0), Vector3.new(1, 1, 1), Vector3.new(0.3, reach * 0.62, 0.3), { Color = color or PALE, Time = 0.16 })
			return
		end
		normal = normal.Unit
		local front = (a.Unit + b.Unit)
		front = (front - normal * front:Dot(normal))
		if front.Magnitude < 0.1 then return end
		local at = CFrame.fromMatrix(root.Position + up * 0.3, front.Unit:Cross(normal), normal, -front.Unit)
		local size = reach / 5.4
		Fx.piece("Fx_Slash", at, size * 0.9, size * 1.15, { Color = color or PALE, Core = PALE, Clear = 0.25, Time = if heavy then 0.24 else 0.17, Spin = if math.random() < 0.5 then 2 else -2, Hold = 0.1 })
	end)
end

function Vfx.swing(model: Model, pose: string, windup: number, color: Color3?)
	local token = {}
	swings[model] = token
	cut(model, windup, color, token)
	local at = windup
	for _, gap in More[pose] or {} do
		task.delay(at, cut, model, gap, color, token)
		at += gap
	end
end

function Vfx.dash(model: Model, direction: Vector3)
	local root = rootOf(model) :: BasePart
	Poses.dodge(model, direction)
	Sounds.play("Dash", root)
	local back = CFrame.lookAlong(root.Position, direction)
	Fx.piece("Fx_Vortex", back * CFrame.new(0, 0, 1), 0.5, 1.15, { Color = PALE, Core = PALE, Time = 0.26, Hold = 0.05 })
	Fx.piece("Fx_Ink", CFrame.new(root.Position - up * 2.6) * CFrame.Angles(0, spin(), 0), 0.2, Vector3.new(0.8, 0.25, 0.8), { Color = DUST, Ink = DUST, Time = 0.4 })
	for i = 0, 2 do task.delay(i * 0.05, function() if root.Parent then Fx.ghost(model, rgb(60, 64, 78), 0.28, 0.45) end end) end
end

function Vfx.feint(model: Model)
	Poses.stop(model)
	swings[model] = nil
	local root = rootOf(model)
	if root then
		Sounds.play("Feint", root)
		Fx.emit("flash_small", CFrame.new(root.Position + up), 0.25, PALE)
	end
end

local On = {}
function On.Pose(model, pose, windup, recover)
	if not rootOf(model) then return end
	Poses.play(model, pose, windup, recover)
	Vfx.swing(model, pose, windup)
end
function On.Dash(model, direction)
	if rootOf(model) and typeof(direction) == "Vector3" and direction.Magnitude > 0.1 then Vfx.dash(model, direction) end
end
function On.Feint(model) if rootOf(model) then Vfx.feint(model) end end

----------------------------------------------------------------------
-- What a strike did
----------------------------------------------------------------------
function On.Miss(model)
	local root = rootOf(model)
	if not root then return end
	Fx.ghost(model, rgb(70, 76, 92), 0.35, 0.3)
	number(root.Position, "dodged", Ui.C.Dim, 20)
end
function On.Block(model)
	local root = rootOf(model)
	if not root then return end
	local look = root.CFrame.LookVector
	local at = root.Position + look * 1.8 + up * 0.8
	Sounds.play("Block", root)
	Fx.piece("Fx_Star", CFrame.lookAlong(at, look) * CFrame.Angles(0, 0, spin()), 0.2, 0.5, { Color = PALE, Time = 0.16 })
	Fx.shards(at, PALE, 5, 3, look)
	Fx.emit("spark_burst", CFrame.lookAlong(at, look), 0.25, GOLD)
end
function On.Parry(model, attacker)
	local root = rootOf(model)
	if not root then return end
	local look = root.CFrame.LookVector
	local at = root.Position + look * 2.2 + up
	local other = rootOf(attacker)
	local face = CFrame.lookAt(at, workspace.CurrentCamera.CFrame.Position)
	Sounds.play("Parry", root)
	Fx.piece("Fx_Star", face * CFrame.Angles(0, 0, spin()), 0.3, 1.7, { Color = EMBER, Time = 0.3, Hold = 0.25 })
	Fx.piece("Fx_Star", face * CFrame.Angles(0, 0, spin()), 0.2, 0.9, { Color = GOLD, Time = 0.2 })
	Fx.piece("Fx_Ring", face * CFrame.Angles(math.pi / 2, 0, 0), 0.1, 1.1, { Color = EMBER, Time = 0.32, Hold = 0.1 })
	Fx.piece("Fx_Ink", CFrame.new(at) * CFrame.Angles(spin(), spin(), 0), 0.2, 1, { Color = EMBER, Time = 0.3 })
	Fx.shards(at, EMBER, 9, 8)
	Fx.emit("gold_clash", CFrame.new(at), 0.25, GOLD)
	Fx.emit("spark_burst", CFrame.lookAlong(at, look), 0.55, EMBER)
	Fx.emit("embers", CFrame.new(at), 0.2, EMBER, 0.5)
	Fx.light(at, EMBER, 16, 0.35)
	number(root.Position + up, "PARRY", GOLD, 30)
	Poses.pause(model, 0.14)
	if attacker then Poses.pause(attacker, 0.2) end
	if other then Fx.glow(attacker, WHITE_HOT, 0.3) end
	if isMe(model) or isMe(attacker) then
		Fx.shake(0.75)
		Fx.punch(0.7)
	end
end
function On.Break(model)
	local root = rootOf(model)
	if not root then return end
	local floor = CFrame.new(root.Position - up * 2.8) * CFrame.Angles(0, spin(), 0)
	Sounds.play("Break", root)
	Fx.piece("Fx_Rocks", floor, Vector3.new(0.4, 0.2, 0.4), Vector3.new(1.3, 1.5, 1.3), { Color = rgb(52, 48, 50), Core = rgb(84, 76, 74), Time = 0.9, Hold = 0.6 })
	Fx.piece("Fx_Star", CFrame.lookAt(root.Position, workspace.CurrentCamera.CFrame.Position) * CFrame.Angles(0, 0, spin()), 0.4, 2, { Color = BLOOD, Time = 0.3 })
	Fx.piece("Fx_Ink", CFrame.new(root.Position) * CFrame.Angles(spin(), spin(), 0), 0.3, 1.6, { Color = BLOOD, Time = 0.4 })
	Fx.emit("shard_explosion", CFrame.new(root.Position), 0.22, BLOOD)
	Fx.shards(root.Position, BLOOD, 12, 9)
	Fx.light(root.Position, BLOOD, 20, 0.5)
	number(root.Position + up, "GUARD BROKEN", BLOOD:Lerp(PALE, 0.15), 30)
	if isMe(model) or (root.Position - workspace.CurrentCamera.CFrame.Position).Magnitude < 40 then
		Fx.shake(1)
		Fx.punch(0.6)
	end
end

-- Music follows the fight: InCombat comes from the server, a boss near you wins over everything.
local function mood()
	local character = player.Character
	local boss = nil
	local enemies = workspace:FindFirstChild("Enemies")
	local root = rootOf(character)
	if enemies and root then
		for _, model in enemies:GetChildren() do
			if model:GetAttribute("Boss") and model.PrimaryPart and (model.PrimaryPart.Position - root.Position).Magnitude < 90 then boss = model end
		end
	end
	Fx.Boss = boss
	player.CameraMinZoomDistance = if boss then 19 else 0.5
	Sounds.mood(if boss then "Boss" elseif character and character:GetAttribute("InCombat") then "Fight" else "Air")
end

local lastMine: { [any]: number } = setmetatable({}, { __mode = "k" }) :: any
function On.Hit(model, attacker, damage, force, reaction, beat, held)
	local root = rootOf(model)
	if not root then return end
	local from = rootOf(attacker)
	local away = if from then (root.Position - from.Position) * flat else -root.CFrame.LookVector
	away = if away.Magnitude > 0.1 then away.Unit else -root.CFrame.LookVector
	local colored = force ~= ""
	local color = if colored then colorOf(force) else PALE
	local steel = from ~= nil and STEEL[attacker:GetAttribute("Style") or ""] == true
	local heavy = damage >= 24
	local at = root.Position - away * 0.6 + up * 0.5
	local face = CFrame.lookAt(at, workspace.CurrentCamera.CFrame.Position)
	local onBeat = beat and beat > 0

	Sounds.play(if heavy then "Heavy" elseif steel and not colored then "Cut" else "Hit", root, 1 + (beat or 0) * 0.05)
	Fx.piece("Fx_Star", face * CFrame.Angles(0, 0, spin()), 0.25, if heavy then 1.35 else 0.7, { Color = if onBeat then GOLD else color, Time = if heavy then 0.26 else 0.16 })
	if steel and not colored then
		Fx.piece("Fx_Shard", face * CFrame.Angles(0, 0, spin()) * CFrame.new(0, -2.6, 0), Vector3.new(1.2, 0.5, 1), Vector3.new(0.25, if heavy then 4 else 2.8, 0.2), { Color = PALE, Time = 0.18 })
	end
	Fx.piece("Fx_Ink", CFrame.lookAlong(at, away) * CFrame.Angles(spin(), 0, 0), 0.15, if heavy then 0.85 else 0.45, { Color = color, Time = 0.28 })
	Fx.shards(at, if onBeat then GOLD else color, math.clamp(3 + damage // 7, 3, 12), 3 + damage / 9, away)
	Fx.emit("spark_burst", CFrame.lookAlong(at, away), if heavy then 0.5 else 0.3, if colored then color else GOLD)
	if heavy then
		Fx.emit("spiked_hit", CFrame.new(at), 0.2, color)
		Fx.emit("ground_burst", CFrame.new(root.Position - up * 2.8), 0.2, DUST)
		Fx.light(at, color, 14, 0.3)
	end
	Fx.glow(model, if isMe(model) then BLOOD else WHITE_HOT, 0.16)

	local stop = if heavy then 0.16 else 0.08
	if held and model:GetAttribute("Style") ~= "Bell" then Poses.react(model) end
	Poses.pause(model, stop)
	if from then Poses.pause(attacker, stop) end

	local mine, me = isMe(attacker), isMe(model)
	number(root.Position, tostring(damage), if me then BLOOD:Lerp(PALE, 0.2) elseif onBeat then GOLD else color:Lerp(PALE, 0.35), math.clamp(20 + damage / 2.2, 20, 48))
	if reaction and reaction ~= "" then
		number(root.Position + up * 2, string.upper(reaction), color, 26)
		Fx.emit("nebula_burst", CFrame.new(at), 0.6, color)
	end
	if mine or me then
		Fx.shake(math.clamp(damage / 38, 0.18, 1.1))
		if heavy then Fx.punch(0.55) end
	end
	if mine then
		lastMine[model] = damage
		if Vfx.OnMyHit then Vfx.OnMyHit(model, damage) end
	end
end
function On.Tick(model, damage, status)
	local root = rootOf(model)
	if root then number(root.Position, tostring(damage), Statuses[status].Color, 17) end
end

-- The end of somebody. When it was your heavy blow, the world stops for it.
function On.Fade(model, yielded)
	local root = rootOf(model)
	if not root then return end
	local mine = lastMine[model]
	if mine and mine >= 13 then
		Sounds.duck(0.6)
		Sounds.play("Finisher", root)
		Fx.freeze(0.16)
		Fx.punch(1)
		Fx.shake(0.9)
		if player.Character then
			for i = 0, 2 do task.delay(i * 0.05, function() if player.Character then Fx.ghost(player.Character, PALE, 0.4, 0.4) end end) end
		end
		Fx.emit("star_flash", CFrame.new(root.Position), 0.22, PALE)
	end
	if yielded then return end
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") and item.Transparency < 1 then TweenService:Create(item, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 }):Play() end
	end
	for i = 0, 5 do
		Fx.piece("Fx_Ink", CFrame.new(root.Position + Vector3.new(math.random() * 3 - 1.5, i * 0.8 - 2, math.random() * 3 - 1.5)) * CFrame.Angles(0, spin(), 0), 0.1, Vector3.new(0.5, 0.8, 0.5), { Color = Ui.C.Teal, Time = 0.9, Move = up * 5, Delay = i * 0.13, Spin = 3 })
	end
	Fx.emit("embers", CFrame.new(root.Position - up * 2), 0.15, Ui.C.Teal, 1)
end

function On.LevelUp(model)
	local root = rootOf(model)
	if not root then return end
	local floor = CFrame.new(root.Position - up * 2.8)
	Sounds.play("Rank", root)
	Fx.piece("Fx_Bolt", floor, Vector3.new(0.6, 1, 0.6), Vector3.new(0.25, 1.1, 0.25), { Color = GOLD, Time = 0.7 })
	Fx.piece("Fx_Ring", floor, 0.2, 2.4, { Color = GOLD, Time = 0.6 })
	Fx.piece("Fx_Swirl", floor, 0.5, Vector3.new(1.2, 2.6, 1.2), { Color = GOLD, Time = 0.8, Spin = 7 })
	Fx.emit("sun_burst", CFrame.new(root.Position), 0.8, GOLD)
	Fx.light(root.Position, GOLD, 24, 0.9)
end
Vfx.burst = On.LevelUp

----------------------------------------------------------------------
-- Arts
----------------------------------------------------------------------
-- how each force breaks out of the ground, and what goes with it
local Break = {
	Flame = function(at: CFrame, size: number, color)
		Fx.piece("Fx_Ink", at * CFrame.new(0, size, 0), size * 0.15, size * 0.45, { Color = color, Time = 0.4, Spin = 4 })
		Fx.emit("burning_cracks", at, size * 0.16, color)
		Fx.shards((at * CFrame.new(0, 1, 0)).Position, color, 5, size * 1.4, up)
	end,
	Tide = function(at, size, color)
		Fx.piece("Fx_Swirl", at, size * 0.12, Vector3.new(size * 0.34, size * 0.4, size * 0.34), { Color = color, Core = rgb(210, 236, 246), Time = 0.5, Spin = 9 })
		Fx.emit("spin_wave", at * CFrame.new(0, 1, 0), size * 0.045, color)
	end,
	Gale = function(at, size, color)
		Fx.piece("Fx_Swirl", at, size * 0.1, Vector3.new(size * 0.32, size * 0.55, size * 0.32), { Color = color, Core = PALE, Time = 0.45, Spin = -12 })
		Fx.emit("spin_wave", at * CFrame.new(0, 1.5, 0), size * 0.045, color)
	end,
	Stone = function(at, size, color)
		Fx.piece("Fx_Spikes", at, Vector3.new(size * 0.24, size * 0.02, size * 0.24), Vector3.one * size * 0.3, { Color = rgb(74, 64, 58), Core = rgb(126, 108, 90), Time = 0.85, Hold = 0.6 })
		Fx.piece("Fx_Rocks", at, size * 0.08, size * 0.2, { Color = rgb(58, 52, 50), Core = rgb(96, 84, 76), Time = 0.8, Hold = 0.5 })
		Fx.emit("ground_burst", at, size * 0.035, color)
	end,
	Storm = function(at, size, color)
		Fx.piece("Fx_Bolt", at, Vector3.new(0.8, 0.8, 0.8), Vector3.new(0.35, 0.85, 0.35), { Color = color, Time = 0.3 })
		Fx.piece("Fx_Star", at * CFrame.new(0, 0.6, 0) * CFrame.Angles(math.pi / 2, 0, spin()), size * 0.05, size * 0.24, { Color = color, Time = 0.22 })
		Fx.emit("lightning_strike", at, size * 0.07, color)
	end,
	Nature = function(at, size, color)
		Fx.piece("Fx_Spikes", at, Vector3.new(size * 0.2, size * 0.02, size * 0.2), Vector3.new(size * 0.24, size * 0.34, size * 0.24), { Color = rgb(44, 52, 32), Core = color, Time = 0.85, Hold = 0.6 })
		Fx.shards((at * CFrame.new(0, 1, 0)).Position, color, 5, size * 0.9, up)
	end,
}
local function breakOut(force: string, at: Vector3, size: number, delay: number?)
	local function run()
		local fn = Break[force]
		local floor = CFrame.new(at) * CFrame.Angles(0, spin(), 0)
		if fn then fn(floor, size, colorOf(force))
		else
			Fx.piece("Fx_Ink", floor, size * 0.1, size * 0.4, { Color = PALE, Time = 0.4 })
			Fx.emit("ground_burst", floor, size * 0.03, DUST)
		end
	end
	if delay and delay > 0 then task.delay(delay, run) else run() end
end

local ArtFx = {}
function ArtFx.Cone(root: BasePart, art, force, color)
	local look = CFrame.lookAlong(root.Position, root.CFrame.LookVector * flat)
	if art.Range > 13 or force == "Stone" or force == "Nature" then
		local steps = math.clamp(art.Range // 5, 2, 10)
		for i = 1, steps do
			breakOut(force, (look * CFrame.new((math.random() - 0.5) * art.Width * 0.3, -2.8, -art.Range * i / steps)).Position, art.Width * (0.6 + 0.5 * i / steps), (i - 1) * 0.035)
		end
	end
	for i = 0, 1 do
		Fx.piece("Fx_Slash", look * CFrame.Angles(0, 0, math.rad(14 - 28 * i)), art.Range * 0.06, art.Range * 0.17, { Color = color, Time = 0.3, Delay = i * 0.05, Hold = 0.1 })
	end
	Fx.shards((look * CFrame.new(0, 0, -3)).Position, color, 8, art.Range * 0.6, look.LookVector)
end
function ArtFx.Burst(root, art, force, color)
	local centre = (CFrame.lookAlong(root.Position, root.CFrame.LookVector * flat) * CFrame.new(0, -2.8, -(art.Offset or 0))).Position
	local r = art.Radius
	Fx.piece("Fx_Ring", CFrame.new(centre + up * 0.4), r * 0.03, r * 0.2, { Color = color, Time = 0.45, Hold = 0.2 })
	Fx.piece("Fx_Rocks", CFrame.new(centre) * CFrame.Angles(0, spin(), 0), r * 0.05, r * 0.15, { Color = rgb(50, 46, 48), Core = rgb(80, 72, 70), Time = 1, Hold = 0.6 })
	breakOut(force, centre, r * 0.9)
	for i = 1, 6 do
		local d = CFrame.Angles(0, i * math.pi / 3 + 0.4, 0).LookVector
		breakOut(force, centre + d * r * 0.62, r * 0.4, 0.05 + i * 0.012)
	end
	Fx.emit("blast_shock", CFrame.new(centre + up), r / 32, color)
	Fx.light(centre + up * 3, color, r * 2, 0.6)
end
function ArtFx.Projectile(root, _, _, color)
	local at = root.Position + root.CFrame.LookVector * 2.4 + up * 0.4
	Fx.piece("Fx_Star", CFrame.lookAlong(at, root.CFrame.LookVector) * CFrame.Angles(0, 0, spin()), 0.2, 0.8, { Color = color, Time = 0.2 })
	Fx.emit("flash_small", CFrame.new(at), 0.35, color)
end
function ArtFx.Dash(root, art, force, color)
	local look = CFrame.lookAlong(root.Position, root.CFrame.LookVector * flat)
	breakOut(force, root.Position - up * 2.8, 4)
	for i = 0, 3 do
		Fx.piece("Fx_Vortex", look * CFrame.new(0, 0, -art.Range * i / 4) * CFrame.Angles(0, 0, spin()), 0.5, 1.4, { Color = color, Time = 0.3, Delay = i * 0.045, Hold = 0.05 })
		task.delay(i * 0.05, function() if root.Parent then Fx.ghost(root.Parent :: Model, color, 0.4, 0.35) end end)
	end
end
function ArtFx.Ward(root, _, _, color)
	local floor = CFrame.new(root.Position - up * 2.8)
	Fx.piece("Fx_Ring", floor, 1.6, 0.5, { Color = color, Time = 0.5 })
	Fx.piece("Fx_Swirl", floor, Vector3.new(1.3, 0.4, 1.3), Vector3.new(0.8, 2.4, 0.8), { Color = color, Time = 0.6, Spin = 8 })
	Fx.emit("rage", CFrame.new(root.Position), 0.2, color)
	Fx.glow(root.Parent :: Model, color, 0.5)
end
function ArtFx.Zone(root, _, _, color)
	Fx.piece("Fx_Star", CFrame.new(root.Position - up * 2.6) * CFrame.Angles(math.pi / 2, 0, spin()), 0.3, 1.4, { Color = color, Time = 0.3 })
end

-- enemies use the same shapes, each with the force it looks like
local Nature = { HuskSentinel = "Stone", LanternWretch = "Flame", Ossuin = "Tide" }
local Theirs = {}
for id, data in Enemies do
	for _, art in data.Attacks do Theirs[art.Id] = { art = art, force = Nature[id] or "" } end
end

function On.Art(model, id, force)
	local root = rootOf(model)
	if not root then return end
	local art = Build.Art[id]
	if not art and Theirs[id] then art, force = Theirs[id].art, Theirs[id].force end
	local color = colorOf(force)
	Sounds.play(if Tone[force] then force else "Art", root)
	Fx.trail(model, 0.3, color)
	if art and ArtFx[art.Kind] then ArtFx[art.Kind](root, art, force, color) end
	if art and art.Flow then -- an ultimate: a dark beat, a pillar, then everything at once
		local centre = (CFrame.lookAlong(root.Position, root.CFrame.LookVector * flat) * CFrame.new(0, -2.8, -(art.Offset or 0))).Position
		Sounds.duck(1)
		Sounds.play("Finisher", root)
		Fx.emit("light_needle", CFrame.new(centre + up * 8), 1.6, color)
		Fx.emit("star_flash", CFrame.new(centre + up * 3), 0.6, color)
		Fx.emit("blast_core", CFrame.new(centre + up * 3), 0.6, color)
		Fx.emit("blast_smoke", CFrame.new(centre + up * 3), 0.5)
		if (centre - workspace.CurrentCamera.CFrame.Position).Magnitude < 90 then
			Fx.freeze(0.1)
			Fx.shake(1.5)
			Fx.punch(1)
		end
	end
end
-- the gathering before an ultimate
function On.Charge(model, id, time)
	local root = rootOf(model)
	if not root then return end
	local art = Build.Art[id]
	local color = colorOf(art and art.Force)
	Sounds.play("Charge", root)
	Fx.emit("charge_in", CFrame.new(root.Position + up), 0.8, color, time)
	Fx.emit("crackle", CFrame.new(root.Position), 0.8, color, time)
	for i = 0, 2 do Fx.piece("Fx_Ring", CFrame.new(root.Position - up * 2.6), 2.2, 0.2, { Color = color, Time = time / 2, Delay = time * i / 5 }) end
	Fx.light(root.Position, color, 20, time)
	if isMe(model) and Vfx.OnMyUltimate then Vfx.OnMyUltimate(model, id, time) end
end

----------------------------------------------------------------------
-- Things that stay in the world for a while
----------------------------------------------------------------------
local shots: { [number]: any } = {}
function On.Shot(id, at, direction, speed, radius, range, force)
	local color = colorOf(force)
	local core = plate(Vector3.one * 0.2, CFrame.lookAlong(at, direction), color, 1)
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position, b.Position = up * radius * 0.45, -up * radius * 0.45
	a.Parent, b.Parent = core, core
	Ui.make("Trail", { Attachment0 = a, Attachment1 = b, Lifetime = 0.22, LightEmission = 0.2, LightInfluence = 0, FaceCamera = true, WidthScale = NumberSequence.new(1, 0), Color = ColorSequence.new(color, rgb(16, 12, 20)), Transparency = NumberSequence.new(0.15, 1), Parent = core })
	Ui.make("PointLight", { Color = color, Range = 11, Brightness = 1.6, Parent = core })
	shots[id] = { part = core, dir = direction, speed = speed, ends = os.clock() + range / speed + 0.3, color = color, radius = radius, force = force, drop = 0 }
end
function On.ShotEnd(id, at)
	local shot = shots[id]
	if not shot then return end
	shots[id] = nil
	shot.part:Destroy()
	Fx.piece("Fx_Star", CFrame.lookAt(at, workspace.CurrentCamera.CFrame.Position) * CFrame.Angles(0, 0, spin()), 0.2, shot.radius * 0.4, { Color = shot.color, Time = 0.22 })
	Fx.piece("Fx_Ink", CFrame.new(at) * CFrame.Angles(spin(), spin(), 0), 0.1, shot.radius * 0.28, { Color = shot.color, Time = 0.3 })
	Fx.shards(at, shot.color, 7, 5)
	Fx.emit("spark_burst", CFrame.new(at), 0.4, shot.color)
	Sounds.play(if Tone[shot.force] then shot.force else "Hit", at, 1.2)
end

local zones = {}
function On.Zone(at, radius, duration, force)
	local color = if force ~= "" then colorOf(force) else Ui.C.Teal
	local floor = plate(Vector3.new(0.1, 1, 1), CFrame.new(at + up * 0.12) * flatTurn, color:Lerp(Color3.new(), 0.7), 0.6, Enum.PartType.Cylinder)
	TweenService:Create(floor, TweenInfo.new(0.3), { Size = Vector3.new(0.1, radius * 2, radius * 2) }):Play()
	Sounds.play(if Tone[force] then force else "Art", at)
	breakOut(force, at, radius * 0.8)
	Fx.emit(if force == "Flame" then "lava_floor" else "embers", CFrame.new(at + up * 0.4), if force == "Flame" then radius / 12 else radius / 24, color, duration)
	table.insert(zones, { at = at, r = radius, force = force, ends = os.clock() + duration, next = os.clock() + 0.4, color = color })
	task.delay(duration, function() tween(floor, 0.7, { Transparency = 1 }) end)
end

local rings = {}
function On.Ring(centre, range, speed)
	table.insert(rings, { centre = centre, r = 4, range = range, speed = speed, step = 0 })
	Sounds.play("Bell", centre, 1.1)
	Fx.emit("blast_shock", CFrame.new(centre + up), 0.7, Ui.C.Teal)
	Fx.shake(0.9)
end

-- Where an enemy is about to hit. Fills up during the windup. Violet means blocking will not help.
function On.Warn(shape, cf, a, b, time, unblockable)
	local color = if unblockable then rgb(140, 50, 220) else BLOOD
	local lift = CFrame.new(0, 0.2, 0)
	if shape == "Circle" then
		local at = CFrame.new((cf * lift).Position)
		tween(plate(Vector3.new(0.1, a * 2, a * 2), at * flatTurn, color, 0.86, Enum.PartType.Cylinder), time, { Transparency = 0.78 })
		tween(plate(Vector3.new(0.12, 0.8, 0.8), at * CFrame.new(0, 0.05, 0) * flatTurn, color, 0.6, Enum.PartType.Cylinder), time, { Size = Vector3.new(0.12, a * 2, a * 2) }, Enum.EasingStyle.Linear)
		Fx.piece("Fx_Ring", at * CFrame.new(0, 0.1, 0), Vector3.new(a / 5, 1, a / 5), Vector3.new(a / 5, 1, a / 5), { Color = color, Core = color, Time = time, Hold = 0.9 })
	else
		tween(plate(Vector3.new(a, 0.1, b), cf * lift, color, 0.86), time, { Transparency = 0.78 })
		for side = -1, 1, 2 do tween(plate(Vector3.new(0.18, 0.12, b), cf * lift * CFrame.new(side * a / 2, 0, 0), color, 0.15), time, { Transparency = 0 }) end
		local fill = plate(Vector3.new(a, 0.12, 0.2), cf * lift * CFrame.new(0, 0.05, b / 2), color, 0.6)
		tween(fill, time, { Size = Vector3.new(a, 0.12, b), CFrame = cf * lift * CFrame.new(0, 0.05, 0) }, Enum.EasingStyle.Linear)
	end
	Sounds.play("Warn", cf.Position, if unblockable then 0.7 else 1)
end

function Vfx.hurtFlash()
	local effect = Lighting:FindFirstChild("HurtTint") or Ui.make("ColorCorrectionEffect", { Name = "HurtTint", Parent = Lighting })
	effect.TintColor = rgb(255, 150, 140)
	Ui.tween(effect, 0.35, { TintColor = Color3.new(1, 1, 1) })
end

function Vfx.start()
	Fx.start()
	task.spawn(function()
		while true do
			mood()
			task.wait(0.7)
		end
	end)
	Net.Fx.OnClientEvent:Connect(function(kind, ...)
		if On[kind] then On[kind](...) end
	end)
	RunService.PreRender:Connect(function(dt)
		local now = os.clock()
		for id, shot in shots do
			shot.part.CFrame += shot.dir * shot.speed * dt
			shot.drop -= dt
			if shot.drop <= 0 then -- the body of a shot is a stream of short shard pieces
				shot.drop = 0.045
				local at = shot.part.CFrame
				Fx.piece("Fx_Vortex", at * CFrame.Angles(0, 0, spin()), shot.radius * 0.24, shot.radius * 0.36, { Color = shot.color, Time = 0.14, Move = shot.dir * shot.speed * 0.8 })
				Fx.piece("Fx_Shard", at * CFrame.Angles(-math.pi / 2, 0, 0), Vector3.new(shot.radius * 0.7, shot.radius * 0.7, shot.radius * 0.7), Vector3.new(0.3, shot.radius * 1.1, 0.3), { Color = shot.color, Time = 0.13, Move = shot.dir * shot.speed })
			end
			if now > shot.ends then
				shot.part:Destroy()
				shots[id] = nil
			end
		end
		for i = #zones, 1, -1 do
			local z = zones[i]
			if now > z.ends then table.remove(zones, i) continue end
			if now >= z.next then
				z.next = now + (if z.force == "Storm" then 0.5 else 0.32)
				local angle, far = spin(), math.sqrt(math.random()) * z.r * 0.85
				breakOut(z.force, z.at + Vector3.new(math.cos(angle) * far, 0, math.sin(angle) * far), 3 + math.random() * 2.5)
			end
		end
		for i = #rings, 1, -1 do
			local ring = rings[i]
			ring.r += ring.speed * dt
			ring.step -= dt
			if ring.step <= 0 then
				ring.step = 0.07
				local turn = spin()
				for k = 1, 14 do
					local d = CFrame.Angles(0, turn + k * math.pi / 7, 0)
					Fx.piece("Fx_Shard", CFrame.new(ring.centre + d.LookVector * ring.r) * d * CFrame.Angles(-0.35, 0, 0), Vector3.new(2, 0.5, 2), Vector3.new(1.1, 1.7, 1.1), { Color = if k % 2 == 0 then rgb(18, 40, 44) else rgb(40, 128, 126), Time = 0.3 })
				end
				Fx.piece("Fx_Ring", CFrame.new(ring.centre + up * 0.4), Vector3.new(ring.r / 5, 0.7, ring.r / 5), Vector3.new(ring.r / 5 + ring.speed * 0.02, 0.7, ring.r / 5 + ring.speed * 0.02), { Color = rgb(20, 74, 78), Core = rgb(60, 140, 138), Clear = 0.4, Time = 0.12 })
			end
			if ring.r > ring.range then table.remove(rings, i) end
		end
	end)
end

return Vfx
