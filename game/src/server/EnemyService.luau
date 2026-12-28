-- Spawns enemies and thinks for them. One loop, eight times a second. Camps sleep while nobody is near.
-- At most two enemies attack one player at the same time; the others circle. That keeps groups readable.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Enemies = require(Shared.Data.Enemies)
local Looks = require(Shared.Looks)
local Net = require(Shared.Net)
local Combat = require(script.Parent.CombatService)

local EnemyService = {}
local TOKENS = 2
local PRESS_GAP = 1 -- seconds between two attacks on the same player, so a crowd can be read and answered
local WAKE, SLEEP = 170, 230
local LEASH = 95

local folder: Folder
local all: { any } = {}
local camps: { any } = {}
local rng = Random.new()
local flat = Vector3.new(1, 0, 1)

-- opts: Owner (player whose mission this is), Leash, OnDeath
function EnemyService.spawn(id: string, position: Vector3, opts: any?): any
	local data = Enemies[id]
	opts = opts or {}
	local model = Looks.enemy(id, data.Scale)
	local ground = Combat.groundAt(position)
	model:PivotTo(CFrame.new(ground + Vector3.new(0, 3.1 * data.Scale, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0))
	model.Parent = folder
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	for _, state in { "Climbing", "Swimming", "Seated", "FallingDown", "Ragdoll" } do
		humanoid:SetStateEnabled(Enum.HumanoidStateType[state], false)
	end
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then part.CollisionGroup = "Actors" end
	end
	local actor = Combat.add(model, {
		Team = "Unturned", Name = data.Name, Level = data.Level, Scale = data.Scale, Speed = data.Speed, Boss = data.Boss, Yield = data.Yield,
		Derived = { Health = data.Health, Chakra = 1e6, Stamina = 100, Guard = data.Guard, Weapon = data.Damage, Ability = data.Damage, Mods = {} },
	})
	if data.Boss then
		model:SetAttribute("Boss", true)
		local count = 0 -- a bigger group meets a tougher boss
		for _, other in Combat.Actors do
			if other.player and (other.root.Position - position).Magnitude < 140 then count += 1 end
		end
		if count > 1 then
			humanoid.MaxHealth *= 1 + 0.65 * (count - 1)
			humanoid.Health = humanoid.MaxHealth
		end
	end
	if actor.root:CanSetNetworkOwnership() then actor.root:SetNetworkOwner(nil) end
	actor.id, actor.data, actor.opts, actor.home = id, data, opts, ground
	actor.phase, actor.nextMove, actor.nextThink = 0, 0, os.clock() + 0.6
	actor.side = if rng:NextNumber() < 0.5 then 1 else -1
	table.insert(all, actor)
	return actor
end

function EnemyService.despawn(actor)
	if not actor.dead then
		Combat.remove(actor)
		actor.model:Destroy()
	end
end

local function pickTarget(actor)
	local best, bestDistance = nil, actor.data.Aggro
	local leash = actor.opts.Leash or LEASH
	for _, other in Combat.Actors do
		if not other.player or other.dead then continue end
		if actor.opts.Owner and actor.data.Duelist and other.player ~= actor.opts.Owner then continue end
		if ((other.root.Position - actor.home) * flat).Magnitude > leash then continue end
		local distance = (other.root.Position - actor.root.Position).Magnitude
		if other == actor.target then distance *= 0.7 end -- do not switch for a small difference
		if distance < bestDistance then best, bestDistance = other, distance end
	end
	return best
end

local function attackersOf(target): number
	local count = 0
	for _, actor in all do
		if not actor.dead and actor.target == target and actor.action then count += 1 end
	end
	return count
end

local function face(actor, position: Vector3)
	local at = actor.root.Position
	local goal = Vector3.new(position.X, at.Y, position.Z)
	if (goal - at).Magnitude > 0.5 then actor.root.CFrame = CFrame.lookAt(at, goal) end
end

local function telegraph(actor, art, target)
	local at = actor.root.CFrame
	local ground = Combat.groundAt(at.Position)
	if art.Kind == "Cone" or art.Kind == "Dash" then
		Combat.fx(ground, nil, "Warn", "Box", CFrame.new(ground) * at.Rotation * CFrame.new(0, 0, -art.Range / 2), art.Width, art.Range, art.Windup, art.Unblockable == true)
	elseif art.Kind == "Burst" then
		Combat.fx(ground, nil, "Warn", "Circle", CFrame.new(ground), art.Radius, 0, art.Windup, art.Unblockable == true)
	elseif art.Kind == "Zone" then
		Combat.fx(ground, nil, "Warn", "Circle", CFrame.new(Combat.groundAt(target.root.Position)), art.Radius, 0, art.Windup, false)
	end
end

local function chooseAttack(actor, distance: number, now: number)
	local options = {}
	for _, art in actor.data.Attacks do
		if (art.Phase or 0) <= actor.phase and now >= (actor.cooldowns[art.Id] or 0) and distance <= art.Near + actor.radius and distance >= (art.Far or 0) then
			table.insert(options, art)
		end
	end
	return if #options > 0 then options[rng:NextInteger(1, #options)] else nil
end

local function bossPhase(actor)
	local phases = actor.data.Phases
	if not phases then return end
	local share = actor.humanoid.Health / actor.humanoid.MaxHealth
	local nextPhase = phases[actor.phase + 1]
	if not nextPhase or share > nextPhase.At then return end
	actor.phase += 1
	actor.baseSpeed = actor.data.Speed * (nextPhase.Speed or 1)
	actor.haste = nextPhase.Cooldown or 1
	for _, player in Players:GetPlayers() do
		local other = Combat.ofPlayer(player)
		if other and (other.root.Position - actor.root.Position).Magnitude < 160 then Net.Push:FireClient(player, "Line", nextPhase.Line) end
	end
	if nextPhase.Summon then
		for _ = 1, nextPhase.Summon[2] do
			local angle = rng:NextNumber(0, 6.28)
			local minion = EnemyService.spawn(nextPhase.Summon[1], actor.root.Position + Vector3.new(math.cos(angle) * 18, 0, math.sin(angle) * 18), { Leash = 140, Minion = true })
			actor.minions = actor.minions or {}
			table.insert(actor.minions, minion)
		end
	end
end

-- Everyone near sees the boss wake, once per visit to the server. Nobody can be hit until the scene is over.
local seen = setmetatable({}, { __mode = "k" }) :: any
local INTRO = 7.2
local function intro(actor, now: number)
	for _, other in Combat.Actors do
		if not other.player or seen[other.player] or (other.root.Position - actor.root.Position).Magnitude > 130 then continue end
		seen[other.player] = true
		other.iframes = now + INTRO
		actor.introUntil, actor.iframes = now + INTRO, now + INTRO
		face(actor, other.root.Position)
		Net.Push:FireClient(other.player, "Scene", actor.id, actor.model)
	end
end

local function think(actor, now: number)
	local humanoid, root, data = actor.humanoid, actor.root, actor.data
	if not root.Parent then return end
	if root.Position.Y < -80 then
		root.CFrame = CFrame.new(actor.home + Vector3.new(0, 5, 0))
	end
	if data.Speed == 0 then
		if now > actor.stunUntil + 1.5 and ((actor.home - root.Position) * flat).Magnitude > 3 then root.CFrame = CFrame.new(actor.home + Vector3.new(0, 3.2, 0)) end
		return
	end
	bossPhase(actor)
	if now < actor.stunUntil or now < actor.launchedUntil or actor.action then
		if actor.action then humanoid:Move(Vector3.zero) end
		return
	end
	if now < (actor.introUntil or 0) then
		humanoid:Move(Vector3.zero)
		return
	end
	local target = pickTarget(actor)
	actor.target = target
	if data.Boss and target and not actor.met then
		actor.met = true
		intro(actor, now)
	end
	if not target then
		actor.blocking = false
		local away = ((actor.home - root.Position) * flat).Magnitude
		if away > 10 then
			humanoid:MoveTo(actor.home)
		else
			if actor.humanoid.Health < humanoid.MaxHealth and now - actor.hurtAt > 6 then
				humanoid.Health = humanoid.MaxHealth -- nobody wears an enemy down from outside its leash
				actor.hurtBy = {}
			end
			if now > actor.nextMove then
				actor.nextMove = now + rng:NextNumber(4, 9)
				humanoid:MoveTo(actor.home + Vector3.new(rng:NextNumber(-8, 8), 0, rng:NextNumber(-8, 8)))
			end
		end
		return
	end

	local to = (target.root.Position - root.Position) * flat
	local distance = to.Magnitude
	local direction = if distance > 0.1 then to.Unit else root.CFrame.LookVector

	-- guards: hold a block while waiting; a duelist also tries to answer a swing with a perfect block
	if data.Duelist and target.action and target.action.onHit and distance < 13 and not actor.guessed then
		actor.guessed = target.action
		if rng:NextNumber() < 0.38 then
			actor.blocking, actor.parryOk = true, true
			actor.blockAt = target.action.hitAt - 0.12
			face(actor, target.root.Position)
			return
		end
	elseif actor.guessed ~= target.action then
		actor.guessed = nil
	end

	if now >= actor.nextThink and not target.root:GetAttribute("Peace") then
		local art = chooseAttack(actor, distance, now)
		if art and (data.Boss or (attackersOf(target) < TOKENS and now >= (target.pressedAt or 0) + PRESS_GAP)) then
			face(actor, target.root.Position)
			humanoid:Move(Vector3.zero)
			if Combat.cast(actor, art, target, now) then
				if actor.haste then actor.cooldowns[art.Id] = now + art.Cooldown * actor.haste end
				telegraph(actor, art, target)
				target.pressedAt = now
				actor.nextThink = now + art.Windup + (art.Recover or 0.3) + rng:NextNumber(0.2, 0.8)
				return
			end
		end
	end
	actor.blocking = data.Blocks == true and distance < 14 and now % 3 < 1.9
	if actor.blocking then actor.parryOk = false end

	-- walking
	local goal
	if data.Keep then
		if distance < data.Keep * 0.6 then
			goal = root.Position - direction * 12
		elseif distance > data.Keep * 1.3 then
			goal = target.root.Position
		end
	elseif distance > 4.5 + actor.radius then
		if attackersOf(target) >= TOKENS and distance < 13 and not data.Boss then
			local around = direction:Cross(Vector3.yAxis) * actor.side
			goal = root.Position + around * 6 - direction * (10 - distance) * 0.3
		else
			goal = target.root.Position - direction * 3
		end
	end
	if goal then
		-- stuck against something: step sideways for a moment.
		-- shortcut: no pathfinding, fine for open ground; use PathfindingService when enemies live in mazes or houses.
		if actor.lastSpot and (root.Position - actor.lastSpot).Magnitude < 0.25 and humanoid.WalkSpeed > 4 then
			actor.stuck = (actor.stuck or 0) + 1
			if actor.stuck > 5 then
				actor.stuck, actor.detour = 0, now + 0.8
				actor.side = -actor.side
				humanoid.Jump = true
			end
		else
			actor.stuck = 0
		end
		if actor.detour and now < actor.detour then goal = root.Position + direction:Cross(Vector3.yAxis) * actor.side * 10 + direction * 3 end
		humanoid:MoveTo(goal)
	else
		humanoid:Move(Vector3.zero)
		face(actor, target.root.Position)
	end
	actor.lastSpot = root.Position
end

local function stepCamps(now)
	for _, camp in camps do
		local nearest = math.huge
		for _, other in Combat.Actors do
			if other.player then nearest = math.min(nearest, (other.root.Position - camp.position).Magnitude) end
		end
		if nearest < WAKE then
			for i = 1, camp.count do
				local actor = camp.slots[i]
				if actor and actor.dead then
					camp.slots[i] = nil
					camp.readyAt[i] = now + camp.respawn
				elseif not actor and now >= (camp.readyAt[i] or 0) then
					local angle, r = rng:NextNumber(0, 6.28), rng:NextNumber(0, camp.radius)
					camp.slots[i] = EnemyService.spawn(camp.enemy, camp.position + Vector3.new(math.cos(angle) * r, 0, math.sin(angle) * r))
				end
			end
		elseif nearest > SLEEP then
			for i, actor in camp.slots do
				EnemyService.despawn(actor)
				camp.slots[i] = nil
			end
		end
	end
end

function EnemyService.start(world: Instance)
	folder = Instance.new("Folder")
	folder.Name = "Enemies"
	folder.Parent = workspace
	for _, marker in world.Camps:GetChildren() do
		table.insert(camps, {
			position = marker.Position, enemy = marker:GetAttribute("Enemy"), count = marker:GetAttribute("Count"),
			radius = marker:GetAttribute("Radius"), respawn = marker:GetAttribute("Respawn") or 25, slots = {}, readyAt = {},
		})
	end
	table.insert(Combat.OnDeath, function(actor)
		if actor.player or not actor.data then return end
		if actor.minions then for _, minion in actor.minions do EnemyService.despawn(minion) end end
		Combat.fx(actor.root.Position, nil, "Fade", actor.model, actor.data.Yield ~= nil)
		task.wait(1.4)
		actor.model:Destroy()
	end)
	task.spawn(function()
		local beat = 0
		while true do
			task.wait(0.125)
			local now = os.clock()
			for i = #all, 1, -1 do
				local actor = all[i]
				if actor.dead then
					table.remove(all, i)
				else
					local ok, err = pcall(think, actor, now) -- one broken enemy must not stop the rest
					if not ok then warn("[Chakra] Enemy " .. actor.id .. ": " .. tostring(err)) end
				end
			end
			beat += 1
			if beat % 8 == 0 then stepCamps(now) end
		end
	end)
end

return EnemyService
