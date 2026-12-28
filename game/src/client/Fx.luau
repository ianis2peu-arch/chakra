-- The building blocks of every effect: shard meshes that grow and thin out, particle layers, blade trails, afterimages,
-- and what the camera does. Vfx decides which of them belong to which event.
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Kit = require(ReplicatedStorage.Shared.Kit)
local Store = require(script.Parent.Store)
local Ui = require(script.Parent.Ui)

local Fx = {}
local folder = Instance.new("Folder")
folder.Name = "Effects"
folder.Parent = workspace
Fx.Folder = folder
local INK, WHITE = Color3.fromRGB(14, 12, 18), Color3.fromRGB(255, 250, 240)
local MOST = 90 -- shard pieces at once; more than this is only noise
local library = ReplicatedStorage:FindFirstChild("Effects") -- particle layers, not in the public repository, see README

local live: { any } = {}

-- One shard mesh. from/to: size as a number or a Vector3 (per axis). It grows fast, then thins out and fades.
-- o: Color, Core, Time, Move (studs per second), Spin (radians per second around its own up), Delay, Roll
function Fx.piece(name: string, at: CFrame, from: any, to: any, o: any)
	if #live >= MOST then return end
	if o.Delay then
		local delayed = table.clone(o)
		delayed.Delay = nil
		task.delay(o.Delay, Fx.piece, name, at, from, to, delayed)
		return
	end
	local parts = Kit.put(name, at, 1, folder)
	for _, p in parts do
		local channel = p:GetAttribute("Channel")
		p.CastShadow = false
		p.Color = if channel == "Core" then (o.Core or WHITE) elseif channel == "Ink" then (o.Ink or INK) else o.Color
	end
	local bases, centres = {}, {}
	for i, p in parts do bases[i], centres[i] = p.Size, p:GetAttribute("Centre") end
	table.insert(live, {
		parts = parts, bases = bases, centres = centres, at = at, born = os.clock(), time = o.Time or 0.3, move = o.Move or Vector3.zero, spin = o.Spin or 0,
		from = if typeof(from) == "Vector3" then from else Vector3.one * from, to = if typeof(to) == "Vector3" then to else Vector3.one * to, hold = o.Hold or 0.35, clear = o.Clear or 0.08,
	})
end

local function stepPieces()
	local now = os.clock()
	for i = #live, 1, -1 do
		local p = live[i]
		local u = (now - p.born) / p.time
		if u >= 1 then
			for _, part in p.parts do part:Destroy() end
			live[i] = live[#live]
			live[#live] = nil
			continue
		end
		local size = p.from:Lerp(p.to, 1 - (1 - u) ^ 3)
		local fade = math.clamp((u - p.hold) / (1 - p.hold), 0, 1)
		size *= Vector3.new(1, 1 - fade * 0.7, 1)
		local at = p.at * CFrame.Angles(0, p.spin * (now - p.born), 0) + p.move * (now - p.born) * (1 - u * 0.5)
		for k, part in p.parts do
			part.Size = p.bases[k] * size
			part.CFrame = at * CFrame.new(p.centres[k] * size)
			part.Transparency = p.clear + (1 - p.clear) * fade * fade
		end
	end
end

-- Sharp splinters flying out of a point. `along`: only roughly in this direction.
function Fx.shards(at: Vector3, color: Color3, count: number, reach: number, along: Vector3?)
	for i = 1, count do
		local d = Vector3.new(math.random() - 0.5, math.random() - 0.3, math.random() - 0.5).Unit
		if along then d = (along + d * 0.75).Unit end
		local turn = CFrame.lookAlong(at + d * 0.5, d) * CFrame.Angles(-math.pi / 2, math.random() * 6, 0)
		local long = 0.7 + math.random() * 0.9
		Fx.piece("Fx_Shard", turn, Vector3.new(0.5, 0.3, 0.5), Vector3.new(0.14, long, 0.14), { Color = if i % 3 == 0 then INK else color, Time = 0.2 + math.random() * 0.14, Move = d * reach * 3.4, Hold = 0.2 })
	end
end

----------------------------------------------------------------------
-- Particle layers (the finished effects of the cutscene kit), reused instead of created again
----------------------------------------------------------------------
local pool: { [string]: { any } } = {}
local function recolor(e: ParticleEmitter, color: Color3)
	local hue, strength = color:ToHSV()
	local keys = {}
	for i, k in e.Color.Keypoints do
		local _, s, v = k.Value:ToHSV()
		keys[i] = ColorSequenceKeypoint.new(k.Time, if s < 0.06 then k.Value else Color3.fromHSV(hue, math.min(s, strength + 0.15), v))
	end
	e.Color = ColorSequence.new(keys)
end
local function take(name: string, scale: number, color: Color3?): any
	local source = library and library:FindFirstChild(name)
	if not source then return nil end
	local key = name .. scale .. (if color then color:ToHex() else "")
	local list = pool[key] or {}
	pool[key] = list
	local now = os.clock()
	for _, item in list do if item.free < now then return item end end
	if #list >= 6 then return nil end
	local model = Instance.new("Model")
	local core = source:Clone()
	core.Parent = model
	model.PrimaryPart = core
	model:ScaleTo(scale)
	local item = { model = model, emitters = {}, free = 0, new = true }
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow, d.Transparency = true, false, false, false, false, 1
		elseif d:IsA("ParticleEmitter") then
			if d.Name:lower():find("pixel") then d:Destroy() continue end
			d.Enabled, d.LightInfluence, d.Brightness = false, 0, math.min(d.Brightness, 2.2)
			if color then recolor(d, color) end
			table.insert(item.emitters, d)
		end
	end
	model.Parent = folder
	table.insert(list, item)
	return item
end

-- Plays an effect once. `time` keeps it running for that long instead. amount: 0 to 1.
function Fx.emit(name: string, at: CFrame, scale: number, color: Color3?, time: number?, amount: number?)
	scale = math.max(0.05, math.round(scale * 20) / 20)
	local item = take(name, scale, color)
	if not item then return end
	item.model:PivotTo(at)
	item.free = os.clock() + (time or 0) + 2.5
	task.delay(if item.new then 0.04 else 0, function() -- a new emitter cannot emit in the frame it appears
		item.new = false
		for _, e in item.emitters do
			local speed = math.max(e.TimeScale, 0.1)
			local lasts = if time then time else (e:GetAttribute("EmitDuration") or 0) / speed
			task.delay(if time then 0 else (e:GetAttribute("EmitDelay") or 0) / speed, function()
				if lasts > 0 then
					e.Enabled = true
					task.delay(lasts, function() e.Enabled = false end)
				end
				if not time then e:Emit(math.max(1, math.floor((e:GetAttribute("EmitCount") or math.max(1, e.Rate * 0.2)) * (amount or 1) + 0.5))) end
			end)
		end
	end)
end

function Fx.light(at: Vector3, color: Color3, range: number, time: number)
	local holder = Instance.new("Attachment")
	holder.WorldPosition = at
	holder.Parent = workspace.Terrain
	local lamp = Instance.new("PointLight")
	lamp.Color, lamp.Range, lamp.Brightness = color, range, 3
	lamp.Parent = holder
	TweenService:Create(lamp, TweenInfo.new(time), { Brightness = 0 }):Play()
	Debris:AddItem(holder, time)
end

----------------------------------------------------------------------
-- Trails and afterimages
----------------------------------------------------------------------
local PALE = Color3.fromRGB(226, 226, 220)
local trails = setmetatable({}, { __mode = "k" }) :: any
local function ribbon(a: Attachment, b: Attachment, parent: Instance, life: number): Trail
	local t = Instance.new("Trail")
	t.Attachment0, t.Attachment1, t.Lifetime, t.LightInfluence, t.FaceCamera, t.Enabled, t.MinLength = a, b, life, 0, false, false, 0.05
	t.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.25) })
	t.Parent = parent
	return t
end
local function trailsOf(model: Model): any
	local weapon = model:FindFirstChild("Weapon")
	local handle = weapon and weapon:FindFirstChild("Handle")
	local found = trails[model]
	if found and found.handle == handle and found[1].Parent then return found end
	found = { handle = handle }
	if handle then
		local a, b = handle:FindFirstChild("Trail1"), handle:FindFirstChild("Trail2")
		if not a or not b then return found end
		found[1], found[2] = ribbon(a, b, handle, 0.24), ribbon(a, b, handle, 0.13)
	else
		for _, limb in { "Right Arm", "Left Arm", "Right Leg" } do
			local part = model:FindFirstChild(limb)
			if not part then continue end
			local a, b = Instance.new("Attachment"), Instance.new("Attachment")
			a.Position, b.Position = Vector3.new(0, -0.35, 0), Vector3.new(0, -1.15, 0)
			a.Parent, b.Parent = part, part
			table.insert(found, ribbon(a, b, part, 0.22))
			table.insert(found, ribbon(a, b, part, 0.1))
		end
	end
	trails[model] = found
	return found
end
-- A dark edge that stays a little longer than the pale cut.
function Fx.trail(model: Model, time: number, color: Color3?)
	local list = trailsOf(model)
	local token = {}
	list.token = token
	for i, t in list do
		if typeof(i) ~= "number" then continue end
		local dark = i % 2 == 1
		t.Color = ColorSequence.new(if dark then INK:Lerp(color or INK, 0.45) else PALE:Lerp(color or PALE, 0.35), if dark then INK else color or PALE)
		t.Transparency = NumberSequence.new(if dark then 0.45 else 0.35, 1)
		t.LightEmission = if dark then 0 else 0.35
		t.Enabled = true
	end
	task.delay(time, function()
		if list.token ~= token then return end
		for i, t in list do if typeof(i) == "number" then t.Enabled = false end end
	end)
end

function Fx.ghost(model: Model, color: Color3, time: number, clear: number?)
	for _, p in model:GetDescendants() do
		if p.Name ~= "Skin" or not p:IsA("BasePart") then continue end
		local g = p:Clone()
		g:ClearAllChildren()
		g.Anchored, g.CanCollide, g.CanQuery, g.CanTouch, g.CastShadow, g.Massless = true, false, false, false, false, true
		g.Material, g.Color, g.Transparency = Enum.Material.Neon, color, clear or 0.55
		g.Parent = folder
		TweenService:Create(g, TweenInfo.new(time), { Transparency = 1 }):Play()
		Debris:AddItem(g, time)
	end
end

-- The whole body shines for a moment (being hit, a warning).
function Fx.glow(model: Model, color: Color3, time: number)
	local h = Instance.new("Highlight")
	h.FillColor, h.OutlineTransparency, h.FillTransparency, h.DepthMode = color, 1, 0.35, Enum.HighlightDepthMode.Occluded
	h.Adornee, h.Parent = model, folder
	TweenService:Create(h, TweenInfo.new(time), { FillTransparency = 1 }):Play()
	Debris:AddItem(h, time)
end

----------------------------------------------------------------------
-- Camera
----------------------------------------------------------------------
local shake, punch = 0, 0
local solid = RaycastParams.new()
solid.FilterType = Enum.RaycastFilterType.Include
local BASE_FOV = 70
function Fx.calm(): boolean return Ui.reduced() or not Store.Settings.Shake end
function Fx.shake(power: number) if not Fx.calm() then shake = math.min(1.6, math.max(shake, power)) end end
-- The picture jumps closer for a moment.
function Fx.punch(power: number) if not Fx.calm() then punch = math.max(punch, power) end end

-- A boss is taller than the camera is high. While it stands between the camera and the fighter it turns to glass.
local faded: Model? = nil
local function seeThrough(boss: Model?, eye: Vector3, focus: Vector3)
	local at = boss and boss.PrimaryPart and boss.PrimaryPart.Position
	local hide = nil
	if at then
		local ray = focus - eye
		local t = math.clamp((at - eye):Dot(ray) / ray:Dot(ray), 0, 1)
		if t < 0.9 and (eye + ray * t - at).Magnitude < 7 then hide = boss end
	end
	if hide == faded then return end
	for model, clear in { [faded or false] = 0, [hide or false] = 0.75 } :: any do
		if model then
			for _, p in model:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier = clear end end
		end
	end
	faded = hide
end

local grade
-- One black and white moment. Only for the blows that end something.
function Fx.freeze(time: number)
	if Fx.calm() then return end
	grade = grade or Ui.make("ColorCorrectionEffect", { Name = "Impact", Parent = Lighting })
	grade.Saturation, grade.Contrast, grade.Brightness = -1, 0.55, 0.02
	task.delay(time, function() TweenService:Create(grade, TweenInfo.new(0.25), { Saturation = 0, Contrast = 0, Brightness = 0 }):Play() end)
end

function Fx.start()
	RunService.PreRender:Connect(stepPieces)
	-- after the camera script, so that it only moves the picture and never the aim
	RunService:BindToRenderStep("ChakraCamera", Enum.RenderPriority.Camera.Value + 2, function(dt)
		shake, punch = math.max(0, shake - dt * 4.5), math.max(0, punch - dt * 5)
		local camera = workspace.CurrentCamera
		if camera.CameraType == Enum.CameraType.Scriptable then return end
		camera.FieldOfView = BASE_FOV - 14 * punch * punch
		local world = workspace:FindFirstChild("World")
		if world and world:FindFirstChild("Solids") then -- the walls of the map are invisible blocks, which the normal camera looks through
			solid.FilterDescendantsInstances = { world.Solids }
			local eye, focus = camera.CFrame.Position, camera.Focus.Position
			local hit = workspace:Raycast(focus, eye - focus, solid)
			if hit then camera.CFrame = camera.CFrame.Rotation + hit.Position + (focus - hit.Position).Unit * 0.6 end
		end
		seeThrough(Fx.Boss, camera.CFrame.Position, camera.Focus.Position)
		if shake > 0.01 then
			local t, p = os.clock() * 28, shake * shake
			camera.CFrame *= CFrame.new(math.noise(t, 1) * p * 0.9, math.noise(t, 2) * p * 0.9, 0) * CFrame.Angles(0, 0, math.noise(t, 3) * p * 0.05)
		end
	end)
end

return Fx
