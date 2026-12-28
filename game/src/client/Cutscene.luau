-- Short scenes inside the world: the boss wakes, a new rank, the breath before an ultimate. A scene is data: camera shots,
-- camera kicks, and cues at fixed times. The camera itself is the CameraRig of the KomaCutscenes kit (see README);
-- without the kit the game simply plays on.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage.Shared
local Net = require(Shared.Net)
local Ranks = require(Shared.Data.Ranks)
local Build = require(Shared.Rules.Build)
local Fx = require(script.Parent.Fx)
local Poses = require(script.Parent.Poses)
local Sounds = require(script.Parent.Sounds)
local Ui = require(script.Parent.Ui)
local Vfx = require(script.Parent.Vfx)

local Cutscene = { Playing = false }
local player = Players.LocalPlayer
local kit = ReplicatedStorage:FindFirstChild("CutsceneKit")
local Rig = if kit then require(kit.CameraRig) :: any else nil
local v, up = Vector3.new, Vector3.yAxis
local flat = v(1, 0, 1)
local gui, top, bottom, title, sub, skip, veil

local function controls(on: boolean)
	local module = player.PlayerScripts:FindFirstChild("PlayerModule")
	if not module then return end
	local c = (require(module) :: any):GetControls()
	if on then c:Enable() else c:Disable() end
end

local function hideHud(hidden: boolean)
	for _, name in { "Hud", "Touch" } do
		local screen = player.PlayerGui:FindFirstChild(name)
		if screen then screen.Enabled = not hidden end
	end
end

local function bars(size: number)
	TweenService:Create(top, TweenInfo.new(0.3), { Size = UDim2.fromScale(1, size) }):Play()
	TweenService:Create(bottom, TweenInfo.new(0.3), { Size = UDim2.fromScale(1, size) }):Play()
end

-- def: Length, Shots, Kicks, Cues = { { time, fn } }, Bars, Free (the player keeps the controls)
local function play(def)
	if not Rig or Cutscene.Playing or Ui.reduced() then return false end
	Cutscene.Playing = true
	local rig = Rig.new({ Shots = def.Shots, Kicks = def.Kicks, Hand = 0.35 })
	local from, cue, done = os.clock(), 1, false
	table.sort(def.Cues, function(a, b) return a[1] < b[1] end)
	bars(def.Bars or 0.11)
	if not def.Free then
		controls(false)
		hideHud(true)
		skip.Visible = true
		ContextActionService:BindActionAtPriority("SkipScene", function(_, state)
			if state == Enum.UserInputState.Begin and os.clock() - from > 0.4 then done = true end
			return Enum.ContextActionResult.Sink
		end, false, 3000, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
	end
	RunService:BindToRenderStep("ChakraScene", Enum.RenderPriority.Camera.Value + 5, function()
		local t = os.clock() - from
		while cue <= #def.Cues and t >= def.Cues[cue][1] and not done do
			task.spawn(def.Cues[cue][2])
			cue += 1
		end
		if t < def.Length and not done then
			rig:update(t)
			return
		end
		RunService:UnbindFromRenderStep("ChakraScene")
		rig:release()
		bars(0)
		skip.Visible = false
		TweenService:Create(title, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
		TweenService:Create(sub, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
		if not def.Free then
			ContextActionService:UnbindAction("SkipScene")
			controls(true)
			hideHud(false)
		end
		Cutscene.Playing = false
		if def.After then task.spawn(def.After) end
	end)
	return true
end

local function card(big: string, small: string, color: Color3, size: number)
	title.Text, sub.Text, title.TextColor3 = big, small, color
	title.TextSize, title.TextTransparency, sub.TextTransparency = size * 1.5, 0, 1
	TweenService:Create(title, TweenInfo.new(0.25, Enum.EasingStyle.Quint), { TextSize = size }):Play()
	task.delay(0.35, function() TweenService:Create(sub, TweenInfo.new(0.4), { TextTransparency = 0 }):Play() end)
end
local function blink(color: Color3, clear: number, time: number)
	veil.BackgroundColor3, veil.BackgroundTransparency = color, clear
	TweenService:Create(veil, TweenInfo.new(time), { BackgroundTransparency = 1 }):Play()
end
local function ease(u: number): number return u * u * (3 - 2 * u) end

----------------------------------------------------------------------
-- The scenes
----------------------------------------------------------------------
-- far and small, then his hands, then all of him
local function ossuin(model: Model)
	local root, mine = model.PrimaryPart, player.Character and player.Character.PrimaryPart
	if not root or not mine then return end
	local at = root.Position
	local toMe = (mine.Position - at) * flat
	toMe = if toMe.Magnitude > 1 then toMe.Unit else v(0, 0, -1)
	local side = toMe:Cross(up)
	local floor = at - up * 6.5
	local teal = Ui.C.Teal
	Sounds.mood("Boss")
	play({
		Length = 7, Bars = 0.13,
		Shots = {
			{ 0, 2.5, function(u) return Rig.look(floor + toMe * (44 - 7 * u) + side * 5 + up * (2.2 + u), at + up * (1 + 2 * u), 2), 46 - 4 * u end },
			{ 2.5, 4.2, function(u) return Rig.look(floor + toMe * 9 + side * (7 - u) + up * (2 + 9 * ease(u)), at + up * (-2 + 6.5 * ease(u)), -7), 50 end },
			{ 4.2, 7, function(u) return Rig.look(floor + toMe * (15 + 5 * u) - side * (4 + 2 * u) + up * 1.6, at + up * 2.5, 4), 68 - 6 * u end },
		},
		Kicks = { { 0.5, 0.35, 0.25 }, { 2.5, 0.3, 0.2 }, { 4.5, 1.15, 0.22 } },
		Cues = {
			{ 0, function() blink(Color3.new(), 0, 0.9) end },
			{ 0.5, function() Sounds.play("Bell", at, 0.85) end },
			{ 0.6, function() Fx.piece("Fx_Ring", CFrame.new(floor + up * 0.5), 1, 7, { Color = teal, Time = 1.4 }) end },
			{ 1.4, function() Fx.emit("embers", CFrame.new(at), 0.6, teal, 4) end },
			{ 2.5, function()
				Sounds.play("Stone", at, 0.8)
				Fx.piece("Fx_Rocks", CFrame.new(floor), 0.5, 1.6, { Color = Color3.fromRGB(40, 48, 52), Core = Color3.fromRGB(70, 82, 86), Time = 1.6, Hold = 0.7 })
			end },
			{ 3.1, function() Poses.play(model, "AxeH2", 1.4, 1.2) end },
			{ 3.3, function() Fx.emit("charge_in", CFrame.new(at + up * 5), 1.6, teal, 1) end },
			{ 4.5, function()
				blink(Color3.new(1, 1, 1), 0.25, 0.25)
				Fx.freeze(0.12)
				Sounds.play("Finisher", at)
				Sounds.play("Bell", at, 0.6)
				Fx.emit("blast_shock", CFrame.new(floor + toMe * 5 + up), 1, teal)
				Fx.emit("ground_burst", CFrame.new(floor + toMe * 5), 0.7, teal)
				Fx.emit("blast_smoke", CFrame.new(floor + up * 3), 0.7)
				Fx.piece("Fx_Rocks", CFrame.new(floor + toMe * 5), 0.4, 2.6, { Color = Color3.fromRGB(36, 42, 46), Core = Color3.fromRGB(64, 76, 80), Time = 2, Hold = 0.7 })
				for i = 1, 7 do Fx.piece("Fx_Shard", CFrame.new(floor + toMe * 5) * CFrame.Angles(0, i * 0.9, 0) * CFrame.new(0, 0, -7) * CFrame.Angles(-0.4, 0, 0), v(3, 0.5, 3), v(2, 4.5, 2), { Color = teal, Time = 0.9, Hold = 0.4 }) end
				card("OSSUIN", "Keeper of the Drowned Bell", Color3.fromRGB(214, 236, 232), 84)
			end },
		},
	})
end

local function rankUp(rank: number)
	local character = player.Character
	local root = character and character.PrimaryPart
	if not root then return end
	local at, floor = root.Position, root.Position - up * 2.9
	local look, side = root.CFrame.LookVector, root.CFrame.RightVector
	local gold = Color3.fromRGB(255, 176, 74)
	play({
		Length = 4.4,
		Shots = {
			{ 0, 1.5, function(u) return Rig.look(floor + look * (4.4 - 0.6 * u) + side * (2.2 - u) + up * (1.2 + 1.4 * u), at + up * 1.3, -6), 44 end },
			{ 1.5, 4.4, function(u) return Rig.look(floor + look * (9 + 6 * ease(u)) - side * (3 + 3 * u) + up * (1.2 + 2 * u), at + up * (1 + 2 * u), 4), 62 end },
		},
		Kicks = { { 1.55, 1.05, 0.25 } },
		Cues = {
			{ 0, function() Sounds.play("Charge", root) Sounds.duck(2) end },
			{ 0.1, function() Fx.emit("charge_in", CFrame.new(at), 0.7, gold, 1.3) Poses.play(character, "Focus", 1.5, 0.8) end },
			{ 0.4, function() Fx.piece("Fx_Swirl", CFrame.new(floor), 0.4, v(1.4, 2.2, 1.4), { Color = gold, Time = 1.1, Spin = 6 }) end },
			{ 1.55, function()
				blink(Color3.new(1, 1, 1), 0.35, 0.2)
				Fx.freeze(0.1)
				Vfx.burst(character)
				Fx.emit("blast_shock", CFrame.new(floor + up), 0.6, gold)
				Fx.emit("light_needle", CFrame.new(at + up * 7), 1.4, gold)
				Fx.piece("Fx_Rocks", CFrame.new(floor), 0.4, 1.7, { Color = Color3.fromRGB(48, 44, 44), Core = Color3.fromRGB(84, 74, 66), Time = 2, Hold = 0.7 })
				card(string.upper(Ranks[rank].Name), Ranks[rank].Unlocks, gold, 70)
			end },
		},
	})
end

-- The breath before an ultimate: the camera is at the caster for exactly the windup.
function Cutscene.breath(model: Model, id: string, time: number)
	local root = model.PrimaryPart
	local art = Build.Art[id]
	if not root or not art or time < 0.6 then return end
	local look, side = root.CFrame.LookVector, root.CFrame.RightVector
	play({
		Length = time + 0.05, Bars = 0.09, Free = true,
		Shots = {
			{ 0, time * 0.45, function(u) return Rig.look(root.Position + look * (4.6 - u) + side * (3 - u) + up * (0.4 + u * 0.5), root.Position + up * 1.2, -9), 46 - 6 * u end },
			{ time * 0.45, time + 0.05, function(u) return Rig.look(root.Position - look * (6 + 7 * u) - side * 4 + up * (1.5 + 2.5 * u), root.Position + look * 5 + up * 1.5, 6), 60 + 14 * u end },
		},
		Cues = { { 0, function() card(string.upper(art.Name), "", Color3.fromRGB(240, 234, 222), 58) end } },
	})
end

function Cutscene.start()
	gui = Ui.screen("Scene", 40)
	local ink = Color3.fromRGB(6, 5, 8)
	local function frame(props) return Ui.make("Frame", props) end
	veil = frame({ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1, Parent = gui })
	top = frame({ Size = UDim2.fromScale(1, 0), BackgroundColor3 = ink, ZIndex = 2, Parent = gui })
	bottom = frame({ Size = UDim2.fromScale(1, 0), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), BackgroundColor3 = ink, ZIndex = 2, Parent = gui })
	local function label(y: number, font: Font, size: number)
		return Ui.make("TextLabel", { BackgroundTransparency = 1, Text = "", TextTransparency = 1, FontFace = font, TextSize = size, TextColor3 = Ui.C.Bone, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, y), Size = UDim2.fromScale(0.9, 0.16), TextStrokeTransparency = 1, ZIndex = 3, Parent = gui })
	end
	title = label(0.72, Font.new(Ui.Title.Family, Enum.FontWeight.Bold, Enum.FontStyle.Italic), 70)
	sub = label(0.8, Ui.Strong, 20)
	skip = Ui.make("TextLabel", { BackgroundTransparency = 1, Text = "Space to skip", FontFace = Ui.Body, TextSize = 15, TextColor3 = Ui.C.Dim, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -24, 1, -18), Size = UDim2.fromOffset(160, 20), TextXAlignment = Enum.TextXAlignment.Right, Visible = false, ZIndex = 3, Parent = gui })
	Vfx.OnMyUltimate = Cutscene.breath
	Net.Push.OnClientEvent:Connect(function(kind, a, b)
		if kind == "Scene" and a == "Ossuin" and typeof(b) == "Instance" then ossuin(b)
		elseif kind == "Rank" then rankUp(a) end
	end)
end

return Cutscene
