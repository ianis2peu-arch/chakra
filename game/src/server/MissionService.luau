-- Missions are data (Shared.Data.Missions). A mission is a list of steps; this service watches the current one.
-- One mission at a time for each player. Kills count for everybody who helped, so playing together never costs anything.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Net = require(Shared.Net)
local Enemies = require(Shared.Data.Enemies)
local Missions = require(Shared.Data.Missions)
local Combat = require(script.Parent.CombatService)
local EnemyService = require(script.Parent.EnemyService)
local PlayerService = require(script.Parent.PlayerService)

local MissionService = {}
local FRESH = 3 -- a contract not among the last three pays more
local FRESH_BONUS = 1.4

local active: { [Player]: any } = {}
local world: any
local bosses: { [string]: any } = {}
local bossReady: { [string]: number } = {}

-- Can this character take the mission? Also used by the client, through the same rules in Shared.Rules.Available.
local available = require(Shared.Rules.Available)

local function marker(name: string): BasePart return world.Markers:FindFirstChild(name) end

local function near(player: Player, name: string): boolean
	local actor, part = Combat.ofPlayer(player), marker(name)
	if not actor or actor.dead or not part then return false end
	return (actor.root.Position - part.Position).Magnitude <= math.max(18, part.Size.X / 2)
end

local function cleanup(run)
	for _, actor in run.spawned do EnemyService.despawn(actor) end
	run.spawned = {}
end

local function finish(player: Player, run)
	local mission = Missions[run.id]
	local char = PlayerService.character(player)
	active[player] = nil
	cleanup(run)
	if not char then return end
	local reward = table.clone(mission.Reward)
	char.Recent = char.Recent or {}
	local fresh = not mission.Once and not mission.Trial and not table.find(char.Recent, run.id)
	if fresh then
		for key, value in reward do reward[key] = math.floor(value * FRESH_BONUS) end
	end
	table.insert(char.Recent, 1, run.id)
	char.Recent[FRESH + 1] = nil
	char.Done[run.id] = (char.Done[run.id] or 0) + 1
	Net.Push:FireClient(player, "Mission", "Done", mission.Name, fresh)
	PlayerService.reward(player, reward)
	if mission.Trial then PlayerService.rankUp(player, mission.Trial) end
	PlayerService.push(player)
end

local function fail(player: Player, why: string)
	local run = active[player]
	if not run then return end
	active[player] = nil
	cleanup(run)
	Net.Push:FireClient(player, "Mission", "Failed", Missions[run.id].Name, false)
	PlayerService.toast(player, why, "Bad")
	PlayerService.push(player)
end

local function nextStep(player: Player, run)
	run.step += 1
	run.count, run.found, run.wave, run.begun = 0, {}, 0, false
	cleanup(run)
	if not Missions[run.id].Steps[run.step] then
		finish(player, run)
	else
		PlayerService.push(player)
	end
end

local function credit(player: Player, kind: string, key: string, amount: number)
	local run = active[player]
	local step = run and Missions[run.id].Steps[run.step]
	if not step or step.Kind ~= kind or (step.Enemy or step.Set) ~= key then return end
	run.count += amount
	if run.count >= (step.Count or 1) then nextStep(player, run) else PlayerService.push(player) end
end

function MissionService.state(player: Player): any
	local run = active[player]
	if not run then return {} end
	local found = {}
	for part in run.found do table.insert(found, part) end
	return { Mission = { Id = run.id, Step = run.step, Count = run.count, Wave = run.wave, Found = found } }
end

----------------------------------------------------------------------
-- Steps that need watching
----------------------------------------------------------------------
local function spawnWave(player: Player, run, step)
	run.wave += 1
	local list = table.clone(step.Enemies)
	for _ = 2, run.wave do table.insert(list, step.Enemies[1]) end
	local center = marker(step.Marker).Position
	for i, id in list do
		local angle = i / #list * math.pi * 2 + run.wave
		table.insert(run.spawned, EnemyService.spawn(id, center + Vector3.new(math.cos(angle) * 34, 0, math.sin(angle) * 34), { Leash = 130 }))
	end
	Net.Push:FireClient(player, "Line", "Wave " .. run.wave .. " of " .. step.Waves)
	PlayerService.push(player)
end

local function watch(player: Player, run, now: number)
	local step = Missions[run.id].Steps[run.step]
	local kind = step.Kind
	if kind == "Reach" then
		if near(player, step.Marker) then nextStep(player, run) end
	elseif kind == "Hold" then
		if not run.begun then
			if near(player, step.Marker) then
				run.begun = true
				spawnWave(player, run, step)
			end
			return
		end
		local actor = Combat.ofPlayer(player)
		if actor and (actor.root.Position - marker(step.Marker).Position).Magnitude > 110 then return fail(player, "You left the stone") end
		for _, enemy in run.spawned do if not enemy.dead then run.restUntil = now + 2.5 return end end
		if now >= (run.restUntil or 0) then
			run.spawned = {}
			if run.wave >= step.Waves then nextStep(player, run) else spawnWave(player, run, step) end
		end
	elseif kind == "Duel" then
		if not run.begun and near(player, step.Marker) then
			run.begun = true
			table.insert(run.spawned, EnemyService.spawn(step.Enemy, marker("DuelSpot").Position, { Owner = player, Leash = 60 }))
			Net.Push:FireClient(player, "Line", "\"Show me what you kept.\"")
		elseif run.begun then
			local actor = Combat.ofPlayer(player)
			if actor and (actor.root.Position - marker(step.Marker).Position).Magnitude > 75 then fail(player, "You left the yard") end
		end
	elseif kind == "Boss" then
		local boss = bosses[step.Enemy]
		if near(player, step.Marker) and (not boss or boss.dead) and now >= (bossReady[step.Enemy] or 0) then
			bosses[step.Enemy] = EnemyService.spawn(step.Enemy, marker(step.Marker).Position, { Leash = marker(step.Marker).Size.X / 2 + 25 })
		end
	end
end

local function onDeath(actor, _killer)
	if actor.player then
		local run = active[actor.player]
		if run then
			local kind = Missions[run.id].Steps[run.step].Kind
			if kind == "Hold" or kind == "Duel" then fail(actor.player, "You fell. The contract is still on the board.") end
		end
		return
	end
	local data = actor.data
	if not data then return end
	if data.Boss then bossReady[actor.id] = os.clock() + 30 end
	for player, damage in actor.hurtBy do
		local char = PlayerService.character(player)
		if not char or damage < actor.humanoid.MaxHealth * 0.05 then continue end
		local over = char.Level - data.Level
		local scale = if over > 6 then 0.35 elseif over > 3 then 0.7 else 1
		char.Kills += 1
		PlayerService.reward(player, { XP = math.floor(data.XP * scale), Marks = data.Marks, Renown = data.Renown }, not data.Boss)
		if data.Title and not table.find(char.Titles, data.Title) then
			table.insert(char.Titles, data.Title)
			PlayerService.toast(player, "Title earned: " .. data.Title, "Gain")
		end
		credit(player, "Kill", actor.id, 1)
		credit(player, "Boss", actor.id, 1)
		credit(player, "Duel", actor.id, 1)
	end
end

----------------------------------------------------------------------
function PlayerService.Requests.Accept(player, char, id)
	local mission = type(id) == "string" and Missions[id]
	if not mission then return false end
	if active[player] then return false, "Finish or drop your current contract first" end
	if not near(player, mission.Giver) then return false, "Go to " .. (if mission.Giver == "Board" then "the contract board" else "Instructor Halvane") end
	local ok, why = available(char, id)
	if not ok then return false, why end
	active[player] = { id = id, step = 1, count = 0, found = {}, spawned = {}, wave = 0, begun = false }
	PlayerService.push(player)
	return true
end

function PlayerService.Requests.Abandon(player)
	local run = active[player]
	if not run then return false end
	active[player] = nil
	cleanup(run)
	PlayerService.push(player)
	return true
end

function MissionService.start(map)
	world = map
	PlayerService.Extra = MissionService.state
	table.insert(Combat.OnDeath, onDeath)
	table.insert(Combat.OnHit, function(attacker, target)
		if attacker.player and target.id == "Dummy" then credit(attacker.player, "Kill", "Dummy", 1) end
	end)
	Players.PlayerRemoving:Connect(function(player)
		local run = active[player]
		active[player] = nil
		if run then cleanup(run) end
	end)

	-- things to pick up or examine: shared parts, found separately by each player
	for _, set in map.Sets:GetChildren() do
		for _, part in set:GetChildren() do
			local prompt = part:FindFirstChildOfClass("ProximityPrompt")
			prompt.Triggered:Connect(function(player)
				local run = active[player]
				local step = run and Missions[run.id].Steps[run.step]
				if not step or step.Set ~= set.Name or run.found[part] then return end
				run.found[part] = true
				local line = part:GetAttribute("Line")
				if line then Net.Push:FireClient(player, "Line", line) end
				credit(player, step.Kind, set.Name, 1)
			end)
		end
	end
	for _, part in map.Markers:GetChildren() do
		local prompt = part:FindFirstChildOfClass("ProximityPrompt")
		if not prompt then continue end
		prompt.Triggered:Connect(function(player)
			local stone = part.Name:match("^Wheelstone_(.+)$")
			if stone then
				PlayerService.touchStone(player, stone)
				Net.Push:FireClient(player, "Open", "Character")
			else
				Net.Push:FireClient(player, "Open", part:GetAttribute("Opens"), part:GetAttribute("Giver"))
			end
		end)
	end

	task.spawn(function()
		while true do
			task.wait(0.25)
			local now = os.clock()
			for _, player in Players:GetPlayers() do
				local run = active[player]
				if run then
					local ok, err = pcall(watch, player, run, now)
					if not ok then warn("[Chakra] Mission " .. run.id .. ": " .. tostring(err)) end
				end
			end
		end
	end)
end

return MissionService
