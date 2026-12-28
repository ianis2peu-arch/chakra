-- Plays the motion clips on every fighter in sight by writing the Motor6D transforms, so nothing has to be uploaded and any
-- moment can be sped up, frozen or blended. A body is always in one source: a move (attack, dodge, hit) or a base clip
-- (stand, walk, run, air, block). When the source changes, the last pose fades into the new one.
local EncodingService = game:GetService("EncodingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Poses = {}
local FPS = 60
local JOINTS = { "RootJoint", "Neck", "Right Shoulder", "Left Shoulder", "Right Hip", "Left Hip", "SwordMotor" }
local data = ReplicatedStorage:WaitForChild("Clips", 5) -- not in the public repository, see README
local index = if data then require(data) :: any else {}

-- which standing and moving clips belong to a weapon
local Sets = { Fists = "Free", Claw = "Free", Bell = "Free", Blade = "Katana", Katana = "Katana", Spear = "Spear", Great = "Hammer", Hammer = "Hammer" }
local Guard = { Fists = { "fw_Block", 0.1 }, Claw = { "fw_Block", 0.1 }, Bell = { "fw_Block", 0.1 }, Blade = { "HammerReady", 0 }, Katana = { "HammerReady", 0 }, Spear = { "SpearReady", 0 }, Great = { "HammerReady", 0 } }
-- arts name a kind of motion; every weapon answers with its own clip
local Moves = {
	Fists = { JabR = "fw_M1_1_Weighty", JabL = "fw_M1_2_Weighty", Elbow = "fw_M1_4", Kick = "fw_SpinKick", HeavyPunch = "fw_ChargedPunch", SlashR = "fw_M1_1_Weighty", SlashL = "fw_M1_2_Weighty", Overhead = "fw_GroundSlam", Thrust = "fw_M1_4", Uppercut = "fw_SpinKick", Focus = "fw_ChargedPunch" },
	Claw = { JabR = "Swift2", JabL = "Swift4", Elbow = "Swift3", Kick = "fw_SpinKick", HeavyPunch = "fw_GroundSlam", SlashR = "Swift2", SlashL = "Swift4", Overhead = "fw_GroundSlam", Thrust = "fw_M1_4", Uppercut = "fw_SpinKick", Focus = "fw_ChargedPunch" },
	Bell = { JabR = "Axe1", JabL = "Axe2", Elbow = "Axe2", Kick = "Axe3", HeavyPunch = "AxeH2", SlashR = "Axe1", SlashL = "Axe2", Overhead = "AxeH2", Thrust = "Axe3", Uppercut = "Axe2", Focus = "AxeH1" },
	Blade = { JabR = "Slash1", JabL = "Slash2", Elbow = "Slash2", Kick = "Slash4", HeavyPunch = "Heavy1", SlashR = "Slash1", SlashL = "Slash2", Overhead = "Slash5", Thrust = "Slash4", Uppercut = "Heavy3", Focus = "Heavy3" },
	Katana = { JabR = "Katana1", JabL = "Katana3", Elbow = "Katana4", Kick = "Katana2", HeavyPunch = "Katana7", SlashR = "Katana1", SlashL = "Katana3", Overhead = "Katana7", Thrust = "Katana4", Uppercut = "Katana5", Focus = "KatanaH2" },
	Spear = { JabR = "Spear1", JabL = "Spear2", Elbow = "Spear2", Kick = "Spear3", HeavyPunch = "Spear5", SlashR = "Spear3", SlashL = "Spear2", Overhead = "Spear5", Thrust = "Spear1", Uppercut = "Spear4", Focus = "SpearH2" },
	Great = { JabR = "Great2", JabL = "Great1", Elbow = "Great3", Kick = "Great3", HeavyPunch = "Great4", SlashR = "Great2", SlashL = "Great1", Overhead = "Great4", Thrust = "Great3", Uppercut = "Great3", Focus = "GreatH2" },
}

local clips: { [string]: any } = {}
local function clip(name: string): any
	local found = clips[name]
	if found then return found end
	local info = index[name]
	if not info then return nil end
	local b = EncodingService:DecompressBuffer(EncodingService:Base64Decode(buffer.fromstring(require(data["Pack" .. info[1]])[name])), Enum.CompressionAlgorithm.Zstd)
	local frames, joints = info[2], info[3]
	found = { frames = frames, length = (frames - 1) / FPS, hit = info[4][1], joints = {} }
	local at = 0
	for j = 1, joints do -- each number is stored as the change from the frame before
		local column = table.create(7)
		for k = 1, 7 do
			local list, value = table.create(frames), 0
			for f = 1, frames do
				value = (value + buffer.readi16(b, at) + 32768) % 65536 - 32768
				at += 2
				list[f] = value
			end
			column[k] = list
		end
		local out = table.create(frames)
		for f = 1, frames do
			out[f] = CFrame.new(column[1][f] / 2000, column[2][f] / 2000, column[3][f] / 2000, column[4][f] / 32767, column[5][f] / 32767, column[6][f] / 32767, column[7][f] / 32767)
		end
		found.joints[j] = out
	end
	clips[name] = found
	return found
end
Poses.clip = clip

-- fills `out` with the pose at a time in seconds
local function sample(c: any, t: number, loop: boolean, out: { CFrame })
	local x = if loop then (t % c.length) * FPS else math.clamp(t, 0, c.length) * FPS
	local i = math.min(x // 1, c.frames - 1)
	local j, u = math.min(i + 1, c.frames - 1), x - i
	for k = 1, 7 do
		local list = c.joints[k]
		out[k] = if list then (if u < 0.02 then list[i + 1] else list[i + 1]:Lerp(list[j + 1], u)) else CFrame.identity
	end
end
Poses.sample = sample

local rigs: { [Model]: any } = {}

local function rigOf(model: Model): any
	local rig = rigs[model]
	if rig then return rig end
	rig = { joints = {}, out = table.create(7, CFrame.identity), from = table.create(7, CFrame.identity), fadeAt = 0, fade = 0.01, base = nil, time = math.random() * 2, air = 0 }
	rigs[model] = rig
	model.Destroying:Once(function() rigs[model] = nil end)
	return rig
end

local function findJoints(model: Model, rig)
	for i, name in JOINTS do
		local joint = rig.joints[i]
		if not joint or not joint.Parent then rig.joints[i] = model:FindFirstChild(name, true) end
	end
end

local function change(rig, fade: number)
	table.move(rig.out, 1, 7, 1, rig.from)
	rig.fadeAt, rig.fade = os.clock(), fade
end

-- hit = the moment in the clip that has to fall on the end of the windup
local function begin(model: Model, name: string, windup: number, recover: number, hit: number?, fade: number?)
	local c = clip(name)
	if not c or not model.Parent then return end
	local rig = rigOf(model)
	change(rig, fade or 0.07)
	rig.move = { clip = c, name = name, from = os.clock(), windup = math.max(windup, 0.03), recover = recover, hit = hit or c.hit or 0.1, frozen = 0 }
end

function Poses.play(model: Model, pose: string, windup: number, recover: number)
	local moves = Moves[model:GetAttribute("Style") or "Fists"] or Moves.Fists
	begin(model, if index[pose] then pose elseif pose == "Dash" then "fw_Dash" else (moves[pose] or "fw_M1_1_Weighty"), windup, recover)
end

function Poses.dodge(model: Model, direction: Vector3)
	local root = model.PrimaryPart
	if not root then return end
	local d = root.CFrame:VectorToObjectSpace(direction)
	local set = Sets[model:GetAttribute("Style") or "Fists"] or "Free"
	if set == "Hammer" then set = "Katana" end
	if d.Z < -0.5 then begin(model, "fw_Dash", 0.05, 0.22, 0.05)
	elseif d.Z > 0.5 then begin(model, set .. "Back", 0.26, 0.3, 0.42)
	else begin(model, set .. (if d.X > 0 then "SideR" else "SideL"), 0.26, 0.3, 0.42) end
end

function Poses.react(model: Model) begin(model, "fw_HitReact", 0.03, 0.3, 0.033, 0.03) end
function Poses.stop(model: Model)
	local rig = rigs[model]
	if rig and rig.move then
		change(rig, 0.12)
		rig.move = nil
	end
end

-- Hit stop: the move stands still for a moment and then goes on.
function Poses.pause(model: Model, time: number)
	local rig = rigs[model]
	local move = rig and rig.move
	if not move then return end
	local now = os.clock()
	if now < move.frozen then return end
	move.stoppedAt = now - move.from
	move.frozen = now + time
	move.from += time
end

-- clip time for the seconds since the press. A long warning is played as: raise, hold, strike.
local function clock(move, t: number): number
	local h, w = move.hit, move.windup
	local rate = h / w
	if rate >= 0.72 then return t * rate end
	if t >= w then return h + (t - w) end
	local raise = h * 0.5
	if t < raise * 1.3 then return t / 1.3 end
	return math.max(raise, h - (w - t))
end

local function baseOf(model: Model, rig, root: BasePart, humanoid: Humanoid, now: number): (string?, number, boolean, number)
	local style = model:GetAttribute("Style") or "Fists"
	local set = Sets[style]
	if not set then return nil, 0, true, 0.2 end -- the straw man only reacts
	local state, scale = model:GetAttribute("State"), rig.scale
	if state == "Launched" then return "fw_Fall", 1, true, 0.12 end
	if state == "Stunned" then return "fw_HitReact", 0, false, 0.08 end
	local velocity = root.AssemblyLinearVelocity
	local flat = Vector3.new(velocity.X, 0, velocity.Z)
	local speed = flat.Magnitude / scale
	local mine = humanoid.Parent == Players.LocalPlayer.Character
	local airborne = if mine then humanoid.FloorMaterial == Enum.Material.Air else math.abs(velocity.Y) > 9
	if airborne then
		if rig.air == 0 then rig.air = now end
		if velocity.Y > 4 and now - rig.air < 0.6 then return set .. "Jump", 1.4, false, 0.08 end
		if now - rig.air > 0.12 then return set .. "Fall", 1, true, 0.2 end
	else
		if rig.air ~= 0 and now - rig.air > 0.35 and speed < 6 then begin(model, set .. "Land", 0.03, 0.12, 0.05, 0.06) end
		rig.air = 0
	end
	if state == "Blocking" and speed < 1 then return Guard[style][1], 0, false, 0.08 end
	if speed < 1 then return (if style == "Fists" and model:GetAttribute("InCombat") then "fw_Idle" else set .. "Ready"), 1, true, 0.22 end
	local way = if flat.Unit:Dot(root.CFrame.LookVector) < -0.3 then -1 else 1
	if speed < 11 then return set .. "Walk", way * math.clamp(speed / 7.5, 0.5, 1.6), true, 0.18 end
	return set .. "Run", way * math.clamp(speed / 19, 0.7, 1.5), true, 0.16
end

local pose = table.create(7, CFrame.identity)
local tick_ = 0
local function step(dt: number)
	local now = os.clock()
	local eye = workspace.CurrentCamera.CFrame.Position
	tick_ += 1
	for model, rig in rigs do
		local root = model.PrimaryPart
		local humanoid = model:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid then continue end
		local far = (root.Position - eye).Magnitude
		if far > 260 then continue end
		if far > 120 and tick_ % 2 == 0 then
			rig.late = dt
			continue
		end
		local delta = dt + (rig.late or 0)
		rig.late = 0
		findJoints(model, rig)
		rig.scale = model:GetScale()
		local state = model:GetAttribute("State")
		local name, rate, loop, fade = baseOf(model, rig, root, humanoid, now)
		local move = rig.move
		if move then
			local t = if now < move.frozen then move.stoppedAt else now - move.from
			local at = clock(move, t)
			local over = t > move.windup + move.recover
			if at >= move.clip.length or (over and (rate ~= 1 or name ~= rig.base)) or (state == "Launched" and move.name ~= "fw_HitReact") then
				change(rig, if over then 0.2 else 0.1)
				rig.move, move = nil, nil
			else
				sample(move.clip, at, false, pose)
			end
		end
		if name ~= rig.base then
			if not move then change(rig, fade) end
			rig.base = name
			if name and not name:find("Walk") and not name:find("Run") then rig.time = if rate == 0 then 0.15 else 0 end
		end
		if not move then
			local c = name and clip(name)
			if not c then
				for k = 1, 7 do pose[k] = CFrame.identity end
			else
				rig.time += delta * rate
				sample(c, rig.time, loop, pose)
			end
		end
		local u = math.clamp((now - rig.fadeAt) / rig.fade, 0, 1)
		u = u * u * (3 - 2 * u)
		for k = 1, 7 do
			local goal = if u >= 1 then pose[k] else rig.from[k]:Lerp(pose[k], u)
			rig.out[k] = goal
			local joint = rig.joints[k]
			if joint then joint.Transform = if rig.scale == 1 then goal else goal.Rotation + goal.Position * rig.scale end
		end
	end
end

-- Bodies made for a cutscene or the creation screen are not in the fight, so they are added by hand.
function Poses.watch(model: Model) rigOf(model) end
function Poses.freeze(model: Model, on: boolean) -- gives the joints to somebody else (a cutscene) and back
	if on then rigs[model] = nil else rigOf(model) end
end

function Poses.start()
	if not data then warn("[Chakra] The motion clips are missing. Fighters will not move their limbs; see README.") end
	local function watch(item: Instance)
		if item:IsA("Humanoid") and item.Parent then
			local model = item.Parent :: Model
			task.defer(function() if model.Parent and model:GetAttribute("Style") then rigOf(model) end end)
		end
	end
	workspace.DescendantAdded:Connect(watch)
	for _, item in workspace:GetDescendants() do watch(item) end
	RunService.PreSimulation:Connect(step)
end

return Poses
