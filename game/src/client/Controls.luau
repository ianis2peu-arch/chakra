-- Input. One InputAction for each intent, with keyboard, gamepad and touch bindings.
-- The client answers its own presses at once (pose, turn, dash) and tells the server what was pressed. If the server
-- disagrees, nothing happened: no damage, no cost.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Weapons = require(Shared.Data.Weapons)
local Build = require(Shared.Rules.Build)
local Poses = require(script.Parent.Poses)
local Store = require(script.Parent.Store)
local Vfx = require(script.Parent.Vfx)

local Controls = {
	Actions = {} :: { [string]: InputAction },
	Cooldowns = {} :: { [string]: { from: number, ends: number } },
	OnReady = nil :: any, -- fn(readyAt, windup+recover): draws the beat ring
	Menu = nil :: any,
	Sense = nil :: any,
	OnCombo = nil :: any,
	Blocked = false, -- true while a menu is open
}
local C = Config.Combat
local player = Players.LocalPlayer
local flat = Vector3.new(1, 0, 1)

-- keys for prompts on screen
Controls.Keys = { Light = "LMB", Heavy = "R", Block = "F", Dash = "Q", Sprint = "Shift", Menu = "M", Sense = "J", Art1 = "1", Art2 = "2", Art3 = "3", Art4 = "4", Art5 = "5" }
local K = Enum.KeyCode
local Bindings = {
	Light = { K.MouseLeftButton, K.ButtonX }, Heavy = { K.R, K.ButtonY }, Block = { K.F, K.ButtonL1 }, Dash = { K.Q, K.ButtonB }, Sprint = { K.LeftShift, K.ButtonL3 },
	Menu = { K.M, K.ButtonSelect }, Sense = { K.J, K.DPadUp },
	Art1 = { K.One, K.ButtonR1 }, Art2 = { K.Two, K.ButtonR2 }, Art3 = { K.Three, K.ButtonL2 }, Art4 = { K.Four, K.DPadRight }, Art5 = { K.Five, K.DPadLeft },
}

local chain, readyAt, chainReadyAt, dashReady = 0, 0, 0, 0
local push: { velocity: Vector3, from: number, time: number }? = nil
local hoverUntil = 0
local busyUntil = 0

local function parts(): (Model?, BasePart?, Humanoid?)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 or not character:GetAttribute("Actor") then return nil end
	return character, root, humanoid
end

local function canAct(character: Model): boolean
	local state = character:GetAttribute("State")
	return state ~= "Stunned" and state ~= "Launched"
end

-- Turn to the camera, or to an enemy close to where the camera looks. The server reads this facing for its hit test.
local function face(root: BasePart)
	local look = (workspace.CurrentCamera.CFrame.LookVector * flat).Unit
	local best, score = nil, 0.55
	local enemies = workspace:FindFirstChild("Enemies")
	for _, model in if enemies then enemies:GetChildren() else {} do
		local other = model.PrimaryPart
		if not other then continue end
		local d = (other.Position - root.Position) * flat
		if d.Magnitude > 16 or d.Magnitude < 0.1 then continue end
		local s = look:Dot(d.Unit) - d.Magnitude / 60
		if s > score then best, score = d.Unit, s end
	end
	root.CFrame = CFrame.lookAlong(root.Position, best or look)
end

local function swing(pose: string, windup: number, recover: number, lunge: number)
	local character, root, humanoid = parts()
	if not character then return end
	face(root)
	humanoid.AutoRotate = false
	busyUntil = os.clock() + windup + recover * 0.6
	Poses.play(character, pose, windup, recover)
	task.delay(windup * 0.7, function()
		if root.Parent then
			Vfx.trail(character, windup * 0.3 + 0.1, Color3.fromRGB(240, 232, 214))
			Vfx.sound("Swing", root)
		end
	end)
	if lunge > 0 and not push then push = { velocity = root.CFrame.LookVector * lunge, from = os.clock(), time = windup } end
end

local function light(up: boolean)
	local now = os.clock()
	local steps = Weapons[Store.Char.Weapon].Chain
	if now < chainReadyAt or now > readyAt + C.ChainReset then chain = 0 end
	if now < chainReadyAt then return end
	chain += 1
	local step = steps[chain]
	local launch = up and chain >= 2
	swing(if launch then "Uppercut" else step.Pose, step.Windup, step.Recover, 14)
	readyAt = now + step.Windup + step.Recover
	if chain >= #steps or launch then
		chain = 0
		chainReadyAt = readyAt + (if launch then 0.1 else C.ChainCooldown)
		if launch then
			task.delay(step.Windup, function()
				local _, root = parts()
				if root then push = { velocity = Vector3.new(0, C.LaunchHeight * 4, 0), from = os.clock(), time = 0.24 } end
			end)
		end
	elseif Controls.OnReady then
		Controls.OnReady(readyAt, step.Windup + step.Recover)
	end
end

-- Runs now, or when the current swing ends if it was pressed a little early. The server has the same buffer.
local function buffered(run: () -> ())
	local now = os.clock()
	if now >= readyAt then
		run()
	elseif readyAt - now <= C.Buffer then
		local at = readyAt
		task.delay(at - now, function() if readyAt == at then run() end end)
	end
end

local Press = {}
function Press.Light()
	local character = parts()
	if not character or not canAct(character) then return end
	local up = UserInputService:IsKeyDown(K.Space) or UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, K.ButtonA)
	Net.Act:FireServer("Light", up)
	buffered(function() light(up) end)
end
function Press.Heavy()
	local character = parts()
	if not character or not canAct(character) then return end
	Net.Act:FireServer("Heavy")
	buffered(function()
		local heavy = Weapons[Store.Char.Weapon].Heavy
		if os.clock() < chainReadyAt then return end
		chain = 0
		swing(heavy.Pose, heavy.Windup, heavy.Recover, 10)
		readyAt = os.clock() + heavy.Windup + heavy.Recover
		chainReadyAt = readyAt + 0.15
	end)
end
function Press.Block() Net.Act:FireServer("Block", true) end
function Press.Sprint() Net.Act:FireServer("Sprint", true) end
function Press.Dash()
	local character, root, humanoid = parts()
	if not character or not canAct(character) then return end
	local now = os.clock()
	local direction = humanoid.MoveDirection * flat
	direction = if direction.Magnitude > 0.1 then direction.Unit else -root.CFrame.LookVector
	Net.Act:FireServer("Dash", direction)
	if now < dashReady or (character:GetAttribute("Stamina") or 0) < C.DashStamina then return end
	dashReady = now + C.DashCooldown * (1 + (Build.mods(Store.Char).dashCd or 0))
	readyAt = math.min(readyAt, now)
	push = { velocity = direction * C.DashDistance / C.DashTime, from = now, time = C.DashTime }
	Vfx.dash(character)
end
function Press.Menu() Controls.Menu() end
function Press.Sense() Controls.Sense() end
local function art(slot: number)
	local character, root = parts()
	if not character or not canAct(character) then return end
	local id = Store.Char.Loadout[slot]
	local data = Build.Art[id]
	if not data then return end
	local cooldown = Controls.Cooldowns[id]
	if cooldown and os.clock() < cooldown.ends then return end
	face(root)
	Net.Act:FireServer("Art", slot)
	if (character:GetAttribute("Chakra") or 0) < data.Cost or (data.Flow and (character:GetAttribute("Flow") or 0) < data.Flow) then return end
	if os.clock() < readyAt then return end
	swing(data.Pose, data.Windup, data.Recover or 0.12, 0)
	readyAt = os.clock() + data.Windup + (data.Recover or 0.12)
end
for slot = 1, Config.Loadout do Press["Art" .. slot] = function() art(slot) end end

function Controls.start()
	local context = Instance.new("InputContext")
	context.Name = "Combat"
	for name, keys in Bindings do
		local action = Instance.new("InputAction")
		action.Name, action.Type = name, Enum.InputActionType.Bool
		for _, key in keys do
			local binding = Instance.new("InputBinding")
			binding.KeyCode = key
			binding.Parent = action
		end
		action.Parent = context
		Controls.Actions[name] = action
		action.Pressed:Connect(function()
			if not Store.Char or (Controls.Blocked and name ~= "Menu") then return end
			if UserInputService:GetFocusedTextBox() then return end
			Press[name]()
		end)
	end
	Controls.Actions.Block.Released:Connect(function() Net.Act:FireServer("Block", false) end)
	Controls.Actions.Sprint.Released:Connect(function() Net.Act:FireServer("Sprint", false) end)
	context.Parent = player:WaitForChild("PlayerGui")

	Net.Push.OnClientEvent:Connect(function(kind, a, b)
		if kind == "Impulse" then
			push = { velocity = a, from = os.clock(), time = b }
		elseif kind == "Cooldown" then
			Controls.Cooldowns[a] = { from = os.clock(), ends = os.clock() + b }
		end
	end)
	Vfx.OnMyHit = function(model)
		if Controls.OnCombo then Controls.OnCombo() end
		local _, root, humanoid = parts()
		if root and model:GetAttribute("State") == "Launched" and humanoid.FloorMaterial == Enum.Material.Air then hoverUntil = os.clock() + 0.5 end
	end
	RunService.PreSimulation:Connect(function()
		local character, root, humanoid = parts()
		if not character then return end
		local now = os.clock()
		if not humanoid.AutoRotate and now > busyUntil then humanoid.AutoRotate = true end
		if push then
			local t = (now - push.from) / push.time
			if t >= 1 then
				push = nil
				root.AssemblyLinearVelocity *= Vector3.new(0.35, 1, 0.35)
			else
				local v = push.velocity * (1 - 0.35 * t)
				root.AssemblyLinearVelocity = Vector3.new(v.X, if push.velocity.Y ~= 0 then v.Y else root.AssemblyLinearVelocity.Y, v.Z)
			end
		elseif now < hoverUntil or character:GetAttribute("State") == "Launched" then
			root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X * 0.6, 1.4, root.AssemblyLinearVelocity.Z * 0.6)
		end
	end)
	player.CharacterAdded:Connect(function() push, chain, readyAt, chainReadyAt, busyUntil = nil, 0, 0, 0, 0 end)
end

return Controls
