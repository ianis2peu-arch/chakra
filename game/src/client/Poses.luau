-- Attack, block and stagger motion, written on the joints from code. No uploaded animation is needed, and it works for
-- players and enemies alike. Each pose has a windup (W) and a strike (S), in degrees for each joint.
-- Replace a pose with an authored animation later by playing a track in Poses.play instead.
local RunService = game:GetService("RunService")

local Poses = {}
local JOINTS = { "RightShoulder", "RightElbow", "LeftShoulder", "LeftElbow", "Waist", "Neck", "Root", "RightHip", "LeftHip", "RightKnee", "LeftKnee" }

local Data = {
	JabR = { W = { RightShoulder = { -35, 0, 18 }, RightElbow = { 115 }, LeftShoulder = { 60, 0, -6 }, LeftElbow = { 95 }, Waist = { 0, -28 } }, S = { RightShoulder = { 96, 0, -6 }, RightElbow = { 4 }, LeftShoulder = { 30, 0, -14 }, LeftElbow = { 115 }, Waist = { -6, 34 }, RightHip = { -14 }, LeftHip = { 22 }, LeftKnee = { -20 } } },
	JabL = { W = { LeftShoulder = { -35, 0, -18 }, LeftElbow = { 115 }, RightShoulder = { 60, 0, 6 }, RightElbow = { 95 }, Waist = { 0, 28 } }, S = { LeftShoulder = { 96, 0, 6 }, LeftElbow = { 4 }, RightShoulder = { 30, 0, 14 }, RightElbow = { 115 }, Waist = { -6, -34 }, LeftHip = { -14 }, RightHip = { 22 }, RightKnee = { -20 } } },
	Elbow = { W = { RightShoulder = { 20, 0, 60 }, RightElbow = { 130 }, Waist = { 0, -42 } }, S = { RightShoulder = { 92, 0, -40 }, RightElbow = { 135 }, LeftShoulder = { -20, 0, -20 }, Waist = { -8, 48 }, RightHip = { -10 }, LeftHip = { 26 }, LeftKnee = { -26 } } },
	Kick = { W = { RightHip = { 30, 0, 10 }, RightKnee = { -95 }, Waist = { 8, -30 }, LeftShoulder = { 50, 0, -30 }, RightShoulder = { -20, 0, 30 } }, S = { RightHip = { 98, 0, 14 }, RightKnee = { -4 }, Waist = { 18, 34 }, LeftShoulder = { -30, 0, -50 }, RightShoulder = { 20, 0, 55 }, LeftKnee = { -10 } } },
	HeavyPunch = { W = { RightShoulder = { -60, 0, 30 }, RightElbow = { 90 }, LeftShoulder = { 80, 0, 0 }, LeftElbow = { 30 }, Waist = { 0, -55 }, LeftHip = { 20 }, RightHip = { -20 } }, S = { RightShoulder = { 100, 0, -10 }, RightElbow = { 0 }, LeftShoulder = { -40, 0, -20 }, LeftElbow = { 80 }, Waist = { -14, 52 }, LeftHip = { 42 }, LeftKnee = { -46 }, RightHip = { -30 } } },
	SlashR = { W = { RightShoulder = { 110, 0, 70 }, RightElbow = { 60 }, LeftShoulder = { 40, 0, -10 }, LeftElbow = { 70 }, Waist = { 0, -46 } }, S = { RightShoulder = { 62, 0, -58 }, RightElbow = { 10 }, LeftShoulder = { -10, 0, -30 }, Waist = { -8, 48 }, LeftHip = { 28 }, LeftKnee = { -28 }, RightHip = { -18 } } },
	SlashL = { W = { RightShoulder = { 90, 0, -70 }, RightElbow = { 70 }, Waist = { 0, 48 }, LeftShoulder = { 10, 0, -20 } }, S = { RightShoulder = { 78, 0, 74 }, RightElbow = { 8 }, LeftShoulder = { 30, 0, -30 }, LeftElbow = { 60 }, Waist = { -4, -40 }, RightHip = { 28 }, RightKnee = { -28 }, LeftHip = { -18 } } },
	Overhead = { W = { RightShoulder = { 188, 0, 8 }, RightElbow = { 45 }, LeftShoulder = { 184, 0, -8 }, LeftElbow = { 45 }, Waist = { 16, 0 }, Neck = { 10 } }, S = { RightShoulder = { 42, 0, -8 }, RightElbow = { 6 }, LeftShoulder = { 42, 0, 8 }, LeftElbow = { 6 }, Waist = { -36, 0 }, LeftHip = { 48 }, LeftKnee = { -58 }, RightHip = { 8 }, RightKnee = { -28 } } },
	Thrust = { W = { RightShoulder = { -40, 0, 24 }, RightElbow = { 95 }, LeftShoulder = { 82, 0, 4 }, LeftElbow = { 14 }, Waist = { 0, -44 } }, S = { RightShoulder = { 92, 0, -4 }, RightElbow = { 0 }, LeftShoulder = { -20, 0, -34 }, LeftElbow = { 30 }, Waist = { -12, 42 }, LeftHip = { 46 }, LeftKnee = { -44 }, RightHip = { -34 } } },
	Uppercut = { W = { RightShoulder = { -30, 0, 14 }, RightElbow = { 60 }, Waist = { -26, -34 }, LeftHip = { 40 }, LeftKnee = { -60 }, RightHip = { 30 }, RightKnee = { -56 } }, S = { RightShoulder = { 176, 0, 6 }, RightElbow = { 18 }, LeftShoulder = { -24, 0, -24 }, Waist = { 18, 26 }, RightHip = { -12 }, LeftHip = { 30 }, LeftKnee = { -50 } } },
	Focus = { W = { RightShoulder = { 66, 0, -26 }, RightElbow = { 96 }, LeftShoulder = { 66, 0, 26 }, LeftElbow = { 96 }, Neck = { -14 }, Waist = { -6 } }, S = { RightShoulder = { 74, 0, 52 }, RightElbow = { 22 }, LeftShoulder = { 74, 0, -52 }, LeftElbow = { 22 }, Neck = { 12 }, Waist = { 8 } } },
	Dash = { W = { Waist = { -20 }, RightShoulder = { -30, 0, 14 }, LeftShoulder = { -30, 0, -14 } }, S = { Waist = { -38 }, Neck = { 26 }, RightShoulder = { -62, 0, 18 }, LeftShoulder = { -62, 0, -18 }, RightHip = { 52 }, RightKnee = { -76 }, LeftHip = { -22 }, LeftKnee = { -20 } } },
}
-- held while an actor is in that state
local Held = {
	Blocking = { RightShoulder = { 78, 0, -34 }, RightElbow = { 104 }, LeftShoulder = { 78, 0, 34 }, LeftElbow = { 104 }, Waist = { -10 }, LeftHip = { 14 }, LeftKnee = { -22 }, RightHip = { -8 }, RightKnee = { -14 } },
	Stunned = { RightShoulder = { -16, 0, 24 }, LeftShoulder = { -16, 0, -24 }, RightElbow = { 34 }, LeftElbow = { 34 }, Waist = { 20, 10 }, Neck = { 20 }, LeftHip = { 20 }, LeftKnee = { -30 }, RightKnee = { -14 } },
	Launched = { RightShoulder = { 60, 0, 50 }, LeftShoulder = { 60, 0, -50 }, Waist = { 34 }, Neck = { 26 }, RightHip = { 40 }, LeftHip = { 54 }, RightKnee = { -40 }, LeftKnee = { -62 } },
}

local function convert(pose)
	local out = {}
	for joint, a in pose do out[joint] = CFrame.Angles(math.rad(a[1] or 0), math.rad(a[2] or 0), math.rad(a[3] or 0)) end
	return out
end
for _, pose in Data do pose.W, pose.S = convert(pose.W), convert(pose.S) end
for name, pose in Held do Held[name] = convert(pose) end

local rigs: { [Model]: any } = {}

local function rigOf(model: Model): any
	local rig = rigs[model]
	if rig and rig.joints.Waist and rig.joints.Waist.Parent then return rig end
	rig = { joints = {}, held = nil, heldWeight = 0, track = nil }
	for _, item in model:GetDescendants() do -- Motor6D on old rigs, AnimationConstraint on new ones; both have Transform
		if (item:IsA("AnimationConstraint") or item:IsA("Motor6D")) and table.find(JOINTS, item.Name) then rig.joints[item.Name] = item end
	end
	rigs[model] = rig
	model.Destroying:Once(function() rigs[model] = nil end)
	return rig
end

function Poses.play(model: Model, name: string, windup: number, recover: number)
	local pose = Data[name]
	if pose and model.Parent then rigOf(model).track = { pose = pose, from = os.clock(), windup = math.max(windup, 0.03), recover = math.max(recover, 0.12) } end
end

local function ease(t: number): number return 1 - (1 - math.clamp(t, 0, 1)) ^ 2 end

local function apply(joints, pose, weight: number)
	for name, goal in pose do
		local joint = joints[name]
		if joint then joint.Transform = joint.Transform:Lerp(goal, weight) end
	end
end

local function step(dt: number)
	local now = os.clock()
	local eye = workspace.CurrentCamera.CFrame.Position
	for model, rig in rigs do
		local root = model.PrimaryPart
		if not root or (root.Position - eye).Magnitude > 220 then continue end
		local state = model:GetAttribute("State")
		local held = Held[state]
		if held then rig.held = held end
		rig.heldWeight = math.clamp(rig.heldWeight + (if held then dt or 0 else -dt) * 9, 0, 1)
		if rig.heldWeight > 0 and rig.held then apply(rig.joints, rig.held, rig.heldWeight) end
		local track = rig.track
		if track then
			local t, w = now - track.from, track.windup
			if state == "Stunned" or state == "Launched" or t > w + track.recover then
				rig.track = nil
			elseif t < w * 0.72 then
				apply(rig.joints, track.pose.W, ease(t / (w * 0.72)))
			elseif t < w + 0.04 then
				apply(rig.joints, track.pose.W, 1)
				apply(rig.joints, track.pose.S, ease((t - w * 0.72) / (w * 0.28 + 0.04)))
			else
				local out = math.clamp((t - w - track.recover * 0.45) / (track.recover * 0.55), 0, 1)
				apply(rig.joints, track.pose.S, 1 - out * out)
			end
		end
	end
end

function Poses.start()
	local function watch(model: Instance)
		if model:IsA("Model") and model:GetAttribute("Actor") then rigOf(model) end
	end
	workspace.DescendantAdded:Connect(function(item)
		if item:IsA("Humanoid") and item.Parent then task.delay(0.5, function() if item.Parent then watch(item.Parent) end end) end
	end)
	RunService.PreSimulation:Connect(step)
end

return Poses
