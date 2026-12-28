-- Server-authoritative combat. Players and enemies are both "actors", and use the same rules and the same arts.
-- A client only says "I pressed light". Everything after that is decided here, from positions the server sees.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Weapons = require(Shared.Data.Weapons)
local Statuses = require(Shared.Data.Statuses)
local Reactions = require(Shared.Data.Reactions)
local Build = require(Shared.Rules.Build)
local Traits = require(Shared.Rules.Traits)
local Hit = require(Shared.Rules.Hit)

local C = Config.Combat
local FAR = 1e9
local FX_RANGE = 260

local Combat = {
	Actors = {} :: { [Model]: any },
	OnDeath = {}, -- fn(actor, killer)
	OnHit = {}, -- fn(attacker, target, damage, hit)
	SparringRing = nil :: BasePart?, -- players can fight each other only inside it
}
local actors = Combat.Actors
local projectiles, zones, rings = {}, {}, {}
local mapParams = RaycastParams.new()
mapParams.FilterType = Enum.RaycastFilterType.Include

local flat = Vector3.new(1, 0, 1)
local function clock() return os.clock() end

function Combat.setMap(map: { Instance })
	mapParams.FilterDescendantsInstances = map
end

function Combat.groundAt(position: Vector3): Vector3
	local hit = workspace:Raycast(position + Vector3.new(0, 12, 0), Vector3.new(0, -60, 0), mapParams)
	return if hit then hit.Position else position
end

function Combat.wall(from: Vector3, to: Vector3): RaycastResult?
	return workspace:Raycast(from, to - from, mapParams)
end

-- Cosmetic message to everyone near a place. `except` already showed it to themselves.
function Combat.fx(position: Vector3, except: Player?, ...)
	for _, player in Players:GetPlayers() do
		if player == except then continue end
		local character = player.Character
		local root = character and character.PrimaryPart
		if root and (root.Position - position).Magnitude < FX_RANGE then Net.Fx:FireClient(player, ...) end
	end
end
local fx = Combat.fx

----------------------------------------------------------------------
-- Actors
----------------------------------------------------------------------
-- info: Team, Name, Level, Derived {Health, Chakra, Stamina, Guard, Weapon, Ability, Mods}, and optionally
-- Player, Char, Trait, Boss, OnBroken
function Combat.add(model: Model, info: any): any
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	local d = info.Derived
	local actor = {
		model = model, humanoid = humanoid, root = model.PrimaryPart, info = info, player = info.Player, char = info.Char,
		team = info.Team, trait = info.Trait, derived = d, radius = (info.Scale or 1) * 1.6, baseSpeed = info.Speed or Config.Move.Walk,
		guard = d.Guard, chakra = d.Chakra, stamina = d.Stamina, flow = 0,
		wards = {}, statuses = {}, cooldowns = {}, hurtBy = {},
		stunUntil = 0, stunFrom = 0, proofUntil = 0, iframes = 0, blockAt = 0, lastBlockAt = 0, parryOk = false,
		chain = 0, readyAt = 0, chainReadyAt = 0, beat = 0, dashReady = 0,
		parryAt = -FAR, dashAt = -FAR, artAt = -FAR, hurtAt = -FAR, staminaAt = 0, guardAt = 0, flowAt = 0,
		launchedUntil = 0, launchedFrom = 0, slot = 0, near = 0,
	}
	humanoid.MaxHealth = d.Health
	humanoid.Health = d.Health
	model:SetAttribute("Actor", info.Team)
	model:SetAttribute("Title", info.Name)
	model:SetAttribute("Level", info.Level)
	model:SetAttribute("MaxGuard", d.Guard)
	model:SetAttribute("MaxChakra", d.Chakra)
	model:SetAttribute("MaxStamina", d.Stamina)
	actors[model] = actor
	Combat.sync(actor)
	model.Destroying:Once(function() Combat.remove(actor) end)
	return actor
end

function Combat.remove(actor)
	actor.dead = true
	if actors[actor.model] == actor then actors[actor.model] = nil end
end

function Combat.ofPlayer(player: Player): any
	return player.Character and actors[player.Character]
end

-- New stats without losing the state of the fight.
function Combat.refresh(actor, derived)
	local share = actor.humanoid.Health / actor.humanoid.MaxHealth
	actor.derived = derived
	actor.humanoid.MaxHealth = derived.Health
	actor.humanoid.Health = math.max(1, derived.Health * share)
	actor.model:SetAttribute("MaxGuard", derived.Guard)
	actor.model:SetAttribute("MaxChakra", derived.Chakra)
	actor.model:SetAttribute("MaxStamina", derived.Stamina)
	actor.guard = math.min(actor.guard, derived.Guard)
	actor.chakra = math.min(actor.chakra, derived.Chakra)
	actor.stamina = math.min(actor.stamina, derived.Stamina)
end

local function put(model, name, value)
	if model:GetAttribute(name) ~= value then model:SetAttribute(name, value) end
end

local function stateOf(actor, now): string
	if now < actor.launchedUntil then return "Launched" end
	if now < actor.stunUntil then return "Stunned" end
	if actor.blocking then return "Blocking" end
	if actor.action then return "Acting" end
	return "Ready"
end

-- HUD values travel as attributes, rounded, ten times a second.
function Combat.sync(actor)
	local model, now = actor.model, clock()
	put(model, "Guard", math.floor(actor.guard))
	put(model, "State", stateOf(actor, now))
	local names = {}
	for id in actor.statuses do table.insert(names, id) end
	table.sort(names)
	put(model, "Statuses", table.concat(names, ","))
	if actor.player then
		put(model, "Chakra", math.floor(actor.chakra))
		put(model, "Stamina", math.floor(actor.stamina))
		put(model, "Flow", math.floor(actor.flow))
		put(model, "InCombat", now - actor.hurtAt < Config.Regen.HealthDelay)
	end
end

function Combat.hostile(a, b): boolean
	if a == b or a.dead or b.dead then return false end
	if a.team ~= b.team then return true end
	local ring = Combat.SparringRing
	if not (ring and a.player and b.player) then return false end
	local r = ring.Size.Z / 2
	return Hit.inCircle(ring.Position, a.root.Position, r, 0) and Hit.inCircle(ring.Position, b.root.Position, r, 0)
end

local function context(actor, target, now): any
	return {
		health = actor.humanoid.Health / actor.humanoid.MaxHealth,
		sinceParry = now - actor.parryAt, sinceDash = now - actor.dashAt, sinceArt = now - actor.artAt,
		flow = actor.flow, near = actor.near,
		targetLaunched = target and now < target.launchedUntil,
		targetStatus = target and target.statuses,
		behind = target and Hit.isBehind(target.root.CFrame, actor.root.Position, C.BackDot),
	}
end

local function mod(actor, key: string, ctx): number
	return Traits.value(key, actor.derived.Mods, actor.wards, actor.trait, ctx)
end

function Combat.heal(actor, amount: number)
	if actor.dead or amount <= 0 then return end
	if actor.humanoid.Health <= 0 then return end -- fell or reset: healing now would undo the death
	actor.humanoid.Health = math.min(actor.humanoid.MaxHealth, actor.humanoid.Health + amount)
end

local function gainFlow(actor, amount, now)
	if not actor.player then return end
	actor.flow = math.clamp(actor.flow + amount * (1 + math.max(0, mod(actor, "flow", context(actor, nil, now)))), 0, Config.Flow.Max)
	actor.flowAt = now
end

----------------------------------------------------------------------
-- Being moved and being stopped
----------------------------------------------------------------------
-- Players own their character's physics, so they are asked to move. Enemies are moved here.
local function shove(target, velocity: Vector3, time: number)
	if target.info.Boss then return end
	if target.player then
		Net.Push:FireClient(target.player, "Impulse", velocity, time)
	else
		target.push = { velocity = velocity, from = clock(), time = time }
	end
end
Combat.shove = shove

local function interrupt(actor)
	actor.action = nil
	actor.buffered = nil
	actor.blocking = false
end

local function stun(target, time: number, now: number, sure: boolean?): boolean
	if not sure then
		if target.info.Boss or now < target.proofUntil then return false end
		for _, ward in target.wards do if ward.Armor then return false end end
	end
	if now > target.stunUntil + 0.25 then target.stunFrom = now end
	if not sure and now - target.stunFrom > C.StunBudget then
		target.proofUntil = now + C.StunProof
		target.stunUntil, target.launchedUntil = 0, 0
		return false
	end
	interrupt(target)
	target.beat, target.chain = 0, 0
	target.stunUntil = math.max(target.stunUntil, now + time)
	return true
end

function Combat.applyStatus(attacker, target, id: string, time: number, now: number)
	local bonus = mod(attacker, "status", context(attacker, target, now))
	if target.info.Boss and id == "Root" then time *= 0.35 end
	local current = target.statuses[id]
	local ends = now + time * (1 + bonus)
	if current and current.ends > ends then return end
	target.statuses[id] = { ends = ends, by = attacker, tick = if current then current.tick else now + 1 }
end

local function kill(target, killer)
	if target.dead then return end
	interrupt(target)
	target.dead = true
	for _, fn in Combat.OnDeath do task.spawn(fn, target, killer) end
	Combat.remove(target)
end

-- The only place where anything loses health.
local function wound(attacker, target, damage: number, now: number)
	target.hurtAt = now
	if attacker.player then
		attacker.hurtAt = math.max(attacker.hurtAt, now - 3) -- fighting delays healing, but less than being hit
		target.hurtBy[attacker.player] = (target.hurtBy[attacker.player] or 0) + damage
	end
	local health = target.humanoid.Health - damage
	local yield = target.info.Yield
	if yield and health <= target.humanoid.MaxHealth * yield then
		target.humanoid.Health = target.humanoid.MaxHealth * yield
		kill(target, attacker)
	elseif health <= 0 then
		target.humanoid.Health = 0
		kill(target, attacker)
	else
		target.humanoid.Health = health
	end
end

----------------------------------------------------------------------
-- Strike: one hit of one attacker on one target. Returns what happened.
----------------------------------------------------------------------
-- hit: Damage, Scale "weapon"|"ability", and optionally Force, Guard, Status, StatusTime, Knock, Launch, Slam,
-- Unblockable, Ranged, Leech, From (Vector3)
function Combat.strike(attacker, target, hit): string
	local now = clock()
	if not Combat.hostile(attacker, target) then return "None" end
	local at = target.root.Position
	if now < target.iframes then
		fx(at, nil, "Miss", target.model)
		return "Dodged"
	end
	for i, ward in target.wards do
		if ward.Evade and ward.Evade > 0 then
			ward.Evade -= 1
			if ward.Evade <= 0 then table.remove(target.wards, i) end
			fx(at, nil, "Miss", target.model)
			return "Dodged"
		end
	end

	local ctx = context(attacker, target, now)
	local from = hit.From or attacker.root.Position
	local behind = Hit.isBehind(target.root.CFrame, from, C.BackDot)

	if target.blocking and not hit.Unblockable and not behind then
		local window = C.ParryWindow + (target.derived.Mods.parry or 0)
		if target.parryOk and now - target.blockAt <= window then
			target.parryAt = now
			target.parryOk = false
			target.blockAt = now -- the next hit of the same flurry can be parried again only after a new press
			gainFlow(target, Config.Flow.Parry, now)
			if not hit.Ranged then
				attacker.guard -= C.ParryGuardDamage
				attacker.guardAt = now
				if attacker.info.Boss then
					if attacker.guard <= 0 then Combat.breakGuard(attacker, now) end
				else
					stun(attacker, C.ParryStun, now, true)
				end
			end
			fx(at, nil, "Parry", target.model, attacker.model)
			return "Parried"
		end
		local cost = (hit.Guard or hit.Damage * 0.9) * (if target.statuses.Fracture then 1 + Statuses.Fracture.GuardTaken else 1)
		target.guard -= cost
		target.guardAt = now
		if target.guard <= 0 then
			Combat.breakGuard(target, now)
			return "Broken"
		end
		fx(at, nil, "Block", target.model)
		return "Blocked"
	end

	-- damage
	local scale = if hit.Scale == "weapon" then attacker.derived.Weapon else attacker.derived.Ability
	local bonus = 1 + mod(attacker, "damage", ctx) + mod(attacker, if hit.Scale == "weapon" then "weapon" else "ability", ctx)
	local taken = 1 + mod(target, "taken", context(target, attacker, now)) + (if target.statuses.Shock then Statuses.Shock.Taken else 0)
	local damage = hit.Damage * scale * math.max(0.2, bonus) * math.max(0.2, taken)
	if hit.Beat then damage *= 1 + hit.Beat * C.BeatBonus end
	if attacker.player and target.player then damage *= C.SparringDamage end

	-- element reactions
	local reacted
	if hit.Force then
		for _, reaction in Reactions do
			if reaction.Force == hit.Force and target.statuses[reaction.Has] then
				reacted = reaction
				damage *= reaction.Damage
				if reaction.Clear then target.statuses[reaction.Has] = nil end
				if reaction.Add then Combat.applyStatus(attacker, target, reaction.Add, reaction.Time, now) end
				if reaction.Spread then
					for _, other in actors do
						if other ~= target and Combat.hostile(attacker, other) and Hit.inCircle(at, other.root.Position, reaction.Spread, other.radius) then
							Combat.applyStatus(attacker, other, reaction.Add, reaction.Time, now)
						end
					end
				end
				break
			end
		end
	end

	damage = math.max(1, math.floor(damage + 0.5))
	if hit.Status then Combat.applyStatus(attacker, target, hit.Status, hit.StatusTime or 3, now) end
	for _, ward in target.wards do
		if ward.Thorns and not hit.Ranged then Combat.applyStatus(target, attacker, ward.Thorns, 3, now) end
	end

	-- bosses have no hit stun: hits wear down their guard, and a broken guard is the opening
	if target.info.Boss then
		target.guard -= hit.Guard or hit.Damage * 0.35
		target.guardAt = now
		if target.guard <= 0 and now >= target.stunUntil then Combat.breakGuard(target, now) end
	end
	if reacted and reacted.GuardBreak and not target.info.Boss then Combat.breakGuard(target, now) end

	local airborne = now < target.launchedUntil
	local held = not hit.Soft and stun(target, C.HitStun, now)
	local away = (at - from) * flat
	away = if away.Magnitude > 0.1 then away.Unit else attacker.root.CFrame.LookVector
	if held then
		if hit.Launch and not airborne then
			target.launchedFrom = now
			target.launchedUntil = now + C.LaunchTime
			target.stunUntil = target.launchedUntil + 0.2
			shove(target, Vector3.new(0, C.LaunchHeight * 4.2, 0), 0.24)
		elseif airborne and hit.Slam then
			target.launchedUntil = 0
			target.stunUntil = now + 0.9
			shove(target, away * 14 + Vector3.new(0, -90, 0), 0.3)
		elseif airborne then
			target.launchedUntil = math.min(now + 0.55, target.launchedFrom + 3)
			target.stunUntil = target.launchedUntil + 0.2
		end
	end
	if hit.Knock and not airborne and (held or hit.Soft or target.stunUntil <= now) then
		local pull = hit.Knock < 0
		local room = ((at - from) * flat).Magnitude
		local speed = if pull then -math.min(-hit.Knock, room * 3) else hit.Knock
		shove(target, away * speed + Vector3.new(0, if pull then 0 else 14, 0), 0.26)
	end

	gainFlow(attacker, Config.Flow.Hit + (if hit.Beat and hit.Beat > 0 then Config.Flow.Beat else 0), now)
	if target.player then target.flow = math.max(0, target.flow - Config.Flow.Lost) end
	local leech = (hit.Leech or 0) + mod(attacker, "leech", ctx)
	Combat.heal(attacker, damage * leech)

	fx(at, nil, "Hit", target.model, attacker.model, damage, hit.Force or "", reacted and reacted.Name or "", hit.Beat or 0, held)
	for _, fn in Combat.OnHit do fn(attacker, target, damage, hit) end
	wound(attacker, target, damage, now)
	return "Hit"
end

function Combat.breakGuard(target, now: number)
	target.guard = target.derived.Guard * (if target.info.Boss then 1 else 0.5)
	target.guardAt = now
	if target.info.OnBroken then target.info.OnBroken(target) end
	stun(target, if target.info.Boss then 3.5 else C.GuardBreakStun, now, true)
	fx(target.root.Position, nil, "Break", target.model)
end

-- Everyone the test accepts, if no wall stands between.
local function sweep(attacker, hit, test: (any) -> boolean): number
	local count = 0
	local eye = attacker.root.Position
	local found = {}
	for _, other in actors do
		if Combat.hostile(attacker, other) and test(other) then table.insert(found, other) end
	end
	for _, other in found do -- a strike can remove actors, so never while iterating the registry
		if hit.Through or not Combat.wall(eye, other.root.Position) then
			local result = Combat.strike(attacker, other, hit)
			if result == "Hit" or result == "Broken" then count += 1 end
			if result == "Parried" and not hit.Ranged then break end
		end
	end
	return count
end

----------------------------------------------------------------------
-- Arts: one runner for each Kind
----------------------------------------------------------------------
local function hitOf(art): any
	return {
		Damage = art.Damage or 0, Scale = "ability", Force = art.Force, Guard = art.Guard, Status = art.Status, StatusTime = art.StatusTime,
		Knock = art.Knock, Launch = art.Launch, Unblockable = art.Unblockable, Leech = art.Leech, Ranged = art.Ranged,
	}
end

local function look(actor): CFrame
	local d = actor.root.CFrame.LookVector * flat
	return CFrame.lookAlong(actor.root.Position, if d.Magnitude > 0.01 then d.Unit else Vector3.zAxis)
end

local Kinds = {}

function Kinds.Cone(actor, art)
	local from = look(actor)
	local hit = hitOf(art)
	hit.Slam = art.Pose == "Overhead"
	return sweep(actor, hit, function(other)
		return Hit.inBox(from, other.root.Position, art.Range + C.ReachSlack, art.Width, other.radius)
	end)
end

function Kinds.Burst(actor, art)
	local center = (look(actor) * CFrame.new(0, 0, -(art.Offset or 0))).Position
	local hit = hitOf(art)
	hit.From = center
	return sweep(actor, hit, function(other)
		return Hit.inCircle(center, other.root.Position, art.Radius, other.radius)
	end)
end

function Kinds.Projectile(actor, art, target)
	local base = look(actor)
	if target and not target.dead then base = CFrame.lookAt(base.Position, Vector3.new(target.root.Position.X, target.root.Position.Y, target.root.Position.Z)) end
	local count = art.Count or 1
	for i = 1, count do
		local angle = math.rad((i - (count + 1) / 2) * (art.Spread or 0))
		local direction = (base * CFrame.Angles(0, angle, 0)).LookVector
		local shot = { owner = actor, art = art, pos = base.Position + direction * 2, dir = direction, left = art.Range, struck = {}, hit = hitOf(art), id = math.random(1, 1e9) }
		shot.hit.Ranged = true
		table.insert(projectiles, shot)
		fx(shot.pos, nil, "Shot", shot.id, shot.pos, direction, art.Speed, art.Radius, art.Range, art.Force or "", actor.model)
	end
	return 0
end

function Kinds.Dash(actor, art, target)
	local from = look(actor)
	if target and not actor.player then from = CFrame.lookAt(from.Position, Vector3.new(target.root.Position.X, from.Position.Y, target.root.Position.Z)) end
	local reach = art.Range
	local wall = Combat.wall(from.Position, from.Position + from.LookVector * reach)
	if wall then reach = math.max(0, wall.Distance - 2) end
	local a, b = from.Position, from.Position + from.LookVector * reach
	if actor.player then actor.iframes = clock() + C.DashIFrames end
	actor.dashAt = clock()
	shove(actor, from.LookVector * (reach / 0.24) + Vector3.new(0, art.Lift or 0, 0), 0.24)
	if (art.Damage or 0) <= 0 then return 0 end
	return sweep(actor, hitOf(art), function(other)
		return Hit.segmentDistance(a, b, other.root.Position) <= art.Width / 2 + other.radius + 1
	end)
end

function Kinds.Ward(actor, art)
	local now = clock()
	table.insert(actor.wards, { ends = now + art.Duration, Mods = art.Mods, Evade = art.Evade, Armor = art.Armor, Thorns = art.Thorns, Id = art.Id })
	if art.Heal then
		for _, other in actors do
			if other.team == actor.team and (other == actor or (art.Radius and Hit.inCircle(actor.root.Position, other.root.Position, art.Radius, 0))) then
				table.insert(other.wards, { ends = now + art.Duration, HealPerSecond = other.humanoid.MaxHealth * art.Heal / art.Duration, Id = art.Id .. "Heal" })
			end
		end
	end
	return 0
end

function Kinds.Zone(actor, art, target)
	local spot = if art.OnTarget and target and not target.dead then target.root.Position else (look(actor) * CFrame.new(0, 0, -(art.Offset or 0))).Position
	spot = Combat.groundAt(spot)
	local hit = hitOf(art)
	hit.Ranged, hit.Soft, hit.From = true, true, spot
	table.insert(zones, { owner = actor, art = art, pos = spot, ends = clock() + art.Duration + 0.05, tick = clock() + 0.35, hit = hit })
	fx(spot, nil, "Zone", spot, art.Radius, art.Duration, art.Force or "")
	return 0
end

-- A growing circle on the ground. Jump over it or dash through it.
function Kinds.Ring(actor, art)
	local center = Combat.groundAt(actor.root.Position)
	table.insert(rings, { owner = actor, art = art, pos = center, r = 4, struck = {}, hit = hitOf(art) })
	fx(center, nil, "Ring", center, art.Range, art.Speed)
	return 0
end

----------------------------------------------------------------------
-- Actions: windup, hit, recover. Stored on the actor, so a stun cancels them by clearing one field.
----------------------------------------------------------------------
local function begin(actor, pose: string, windup: number, recover: number, onHit: () -> (), now: number, slow: boolean?, more: { number }?)
	actor.blocking = false
	actor.sprinting = false
	local last = now + windup
	for _, gap in more or {} do last += gap end
	actor.action = { hitAt = now + windup, endAt = last + recover, onHit = onHit, slow = slow ~= false, more = more, count = 0 }
	actor.readyAt = last + recover
	fx(actor.root.Position, actor.player, "Pose", actor.model, pose, windup, last - now - windup + recover)
end

local function free(actor, now): boolean
	return not actor.dead and now >= actor.stunUntil and now >= actor.launchedUntil and actor.action == nil
end

local Acts = {}

function Acts.Light(actor, up, now)
	if now < actor.chainReadyAt then return end
	local chain = Weapons[actor.char.Weapon].Chain
	local gap = now - actor.readyAt
	if actor.chain > 0 and gap > C.ChainReset then actor.chain, actor.beat = 0, 0 end
	if actor.chain > 0 then
		local onBeat = not actor.wasBuffered and gap >= -C.BeatEarly and gap <= C.BeatLate
		actor.beat = if onBeat then math.min(C.BeatMax, actor.beat + 1) else 0
		if onBeat then Net.Push:FireClient(actor.player, "Beat", actor.beat) end
	end
	actor.chain += 1
	local step = chain[actor.chain]
	local launch = up == true and actor.chain >= 2
	local last = actor.chain >= #chain or launch
	local hit = {
		Damage = step.Damage, Scale = "weapon", Guard = step.Guard, Status = step.Status, StatusTime = step.StatusTime,
		Knock = if launch then nil else step.Knock, Launch = launch, Beat = actor.beat,
	}
	begin(actor, if launch then "Uppercut" else step.Pose, step.Windup, step.Recover, function()
		local from = look(actor)
		sweep(actor, hit, function(other)
			return Hit.inBox(from, other.root.Position, step.Reach + C.ReachSlack, step.Width, other.radius)
		end)
	end, now, true, step.More)
	actor.action.weapon = true
	if last then
		actor.chain = 0
		actor.chainReadyAt = actor.readyAt + (if launch then 0.1 else C.ChainCooldown)
	end
end

function Acts.Heavy(actor, _, now)
	if now < actor.chainReadyAt then return end
	local heavy, beat = Weapons[actor.char.Weapon].Heavy, actor.beat
	actor.chain, actor.beat = 0, 0
	begin(actor, heavy.Pose, heavy.Windup, heavy.Recover, function()
		local from = look(actor)
		sweep(actor, { Damage = heavy.Damage, Scale = "weapon", Guard = heavy.Guard, Knock = heavy.Knock, Slam = true, Beat = beat }, function(other)
			return Hit.inBox(from, other.root.Position, heavy.Reach + C.ReachSlack, heavy.Width, other.radius)
		end)
	end, now, true, heavy.More)
	actor.action.weapon = true
	actor.chainReadyAt = actor.readyAt + 0.15
end

-- Calls off a swing before it lands. Costs stamina, keeps the place in the chain, and baits a perfect block.
function Acts.Feint(actor, _, now)
	local action = actor.action
	if not (action and action.onHit and action.count == 0 and action.weapon) or now > action.hitAt - 0.04 or actor.stamina < C.FeintStamina then return end
	actor.stamina -= C.FeintStamina
	actor.staminaAt = now
	actor.action, actor.buffered = nil, nil
	actor.readyAt = now + C.FeintRecover
	actor.chainReadyAt = math.min(actor.chainReadyAt, actor.readyAt)
	fx(actor.root.Position, actor.player, "Feint", actor.model)
end

function Acts.Dash(actor, direction, now)
	if now < actor.dashReady or actor.stamina < C.DashStamina then return end
	actor.stamina -= C.DashStamina
	actor.staminaAt = now
	actor.dashReady = now + C.DashCooldown * (1 + mod(actor, "dashCd", context(actor, nil, now)))
	actor.iframes = now + C.DashIFrames
	actor.dashAt = now
	actor.blocking = false
	fx(actor.root.Position, actor.player, "Dash", actor.model, direction)
end

-- Starts an art for any actor. Returns false and a reason when it cannot start.
function Combat.cast(actor, art, target, now: number): (boolean, string?)
	if now < (actor.cooldowns[art.Id] or 0) then return false, "Not ready" end
	if (art.Cost or 0) > actor.chakra then return false, "Not enough chakra" end
	if art.Flow and actor.flow < art.Flow then return false, "Needs " .. art.Flow .. " Flow" end
	actor.chakra -= art.Cost or 0
	if art.Flow then actor.flow -= art.Flow end
	local cooldown = art.Cooldown * math.max(0.4, 1 + mod(actor, "cooldown", context(actor, nil, now)))
	actor.cooldowns[art.Id] = now + cooldown
	actor.artAt = now
	if art.Flow then fx(actor.root.Position, nil, "Charge", actor.model, art.Id, art.Windup) end
	begin(actor, art.Pose, art.Windup, art.Recover or 0.12, function()
		fx(actor.root.Position, nil, "Art", actor.model, art.Id, art.Force or "")
		local hits = Kinds[art.Kind](actor, art, target)
		if hits > 0 and actor.info.OnArtHit then actor.info.OnArtHit(art) end
	end, now, art.Kind ~= "Dash")
	if actor.player then Net.Push:FireClient(actor.player, "Cooldown", art.Id, cooldown) end
	return true
end

function Acts.Art(actor, slot, now)
	local id = actor.char.Loadout[slot]
	local art = id and Build.Art[id]
	if not art then return end
	local ok, why = Combat.cast(actor, art, nil, now)
	if not ok and why ~= "Not ready" then Net.Push:FireClient(actor.player, "Toast", why, "Dim") end
end

-- Input from a player. Everything here is untrusted.
function Combat.act(player: Player, kind: any, arg: any)
	local actor = Combat.ofPlayer(player)
	if not actor or actor.dead or type(kind) ~= "string" then return end
	local now = clock()
	if kind == "Block" then
		if arg == true and free(actor, now) and not actor.blocking then
			actor.blocking = true
			actor.sprinting = false
			actor.parryOk = now - actor.lastBlockAt > C.ParryRepress
			actor.blockAt = now
			actor.lastBlockAt = now
		elseif arg ~= true then
			actor.blocking = false
			actor.blockHeld = false
			return
		end
		actor.blockHeld = true
		return
	elseif kind == "Sprint" then
		actor.sprintHeld = arg == true
		return
	end
	if kind == "Feint" then
		return Acts.Feint(actor, nil, now)
	elseif kind == "Light" then
		arg = arg == true
	elseif kind == "Heavy" then
		arg = nil
	elseif kind == "Dash" then
		if typeof(arg) ~= "Vector3" or arg ~= arg or arg.Magnitude < 0.5 or arg.Magnitude > 1.5 then return end
		arg = arg.Unit
	elseif kind == "Art" then
		if type(arg) ~= "number" or arg % 1 ~= 0 or arg < 1 or arg > Config.Loadout then return end
	else
		return
	end
	if free(actor, now) then
		actor.wasBuffered = false
		Acts[kind](actor, arg, now)
	elseif kind == "Dash" and actor.action and now >= actor.action.hitAt then
		actor.action = nil -- a dash cancels the recovery of an attack that already landed or missed
		Acts.Dash(actor, arg, now)
	elseif now + C.Buffer >= math.max(actor.readyAt, actor.stunUntil) then
		actor.buffered = { kind = kind, arg = arg, at = now }
	end
end

function Combat.resetFight(actor)
	actor.wards, actor.statuses, actor.cooldowns = {}, {}, {}
	interrupt(actor)
end

----------------------------------------------------------------------
-- One loop for everything that takes time
----------------------------------------------------------------------
local function stepActor(actor, now: number, dt: number)
	local humanoid, root = actor.humanoid, actor.root
	if not root or not root.Parent then return end

	-- effects
	local slow, noRegen = 0, false
	for id, status in actor.statuses do
		local data = Statuses[id]
		if now >= status.ends then
			actor.statuses[id] = nil
			continue
		end
		slow = math.max(slow, data.Slow or 0)
		noRegen = noRegen or data.NoRegen == true
		if data.Tick and now >= status.tick then
			status.tick = now + 1
			local by = status.by
			local damage = math.max(1, math.floor(data.Tick * by.derived.Ability * (if by.player and actor.player then C.SparringDamage else 1) + 0.5))
			fx(root.Position, nil, "Tick", actor.model, damage, id)
			wound(by, actor, damage, now)
			if actor.dead then return end
		end
	end
	local moveBonus = actor.derived.Mods.speed or 0
	for i = #actor.wards, 1, -1 do
		local ward = actor.wards[i]
		if now >= ward.ends then
			table.remove(actor.wards, i)
		else
			if ward.HealPerSecond then Combat.heal(actor, ward.HealPerSecond * dt) end
			if ward.Mods and ward.Mods.speed then moveBonus += ward.Mods.speed end
		end
	end

	-- the action in progress
	local action = actor.action
	if action then
		if action.onHit and now >= action.hitAt then
			local run, gap = action.onHit, action.more and action.more[action.count + 1]
			if gap then
				action.count += 1
				action.hitAt += gap
			else
				action.onHit = nil
			end
			run()
			if actor.dead then return end
		end
		if actor.action == action and now >= action.endAt then actor.action = nil end
	end
	if actor.buffered and free(actor, now) then
		local b = actor.buffered
		actor.buffered = nil
		if now - b.at <= C.Buffer + 0.1 then
			actor.wasBuffered = true
			Acts[b.kind](actor, b.arg, now)
		end
	elseif actor.blockHeld and not actor.blocking and free(actor, now) then
		actor.blocking = true -- still holding block after an attack: a plain block, no parry
		actor.parryOk = false
		actor.blockAt = now
	end

	-- regeneration
	local regen, d = Config.Regen, actor.derived
	local mods = d.Mods
	if not noRegen and now - actor.hurtAt > regen.HealthDelay and actor.player then Combat.heal(actor, humanoid.MaxHealth * regen.Health * dt) end
	actor.chakra = math.min(d.Chakra, actor.chakra + regen.Chakra * (1 + (mods.chakraRegen or 0)) * dt)
	if now - actor.guardAt > regen.GuardDelay and now >= actor.stunUntil then actor.guard = math.min(d.Guard, actor.guard + regen.Guard * dt) end
	if now - actor.flowAt > Config.Flow.DecayDelay then actor.flow = math.max(0, actor.flow - Config.Flow.Decay * dt) end
	local moving = humanoid.MoveDirection.Magnitude > 0.1
	actor.sprinting = actor.sprintHeld and moving and free(actor, now) and not actor.blocking and actor.stamina > 1
	if actor.sprinting then
		actor.stamina = math.max(0, actor.stamina - Config.Move.SprintStamina * dt)
		actor.staminaAt = now
	elseif now - actor.staminaAt > regen.StaminaDelay then
		actor.stamina = math.min(d.Stamina, actor.stamina + regen.Stamina * dt)
	end

	-- movement
	local speed = actor.baseSpeed
	if now < actor.stunUntil or now < actor.launchedUntil then
		speed = 0
	elseif actor.action and actor.action.slow then
		speed = if actor.player then Config.Move.Attack else 0
	elseif actor.blocking then
		speed = Config.Move.Block
	elseif actor.sprinting then
		speed = Config.Move.Sprint
	end
	speed *= math.max(0, (1 + moveBonus) * (1 - slow))
	if math.abs(humanoid.WalkSpeed - speed) > 0.05 then humanoid.WalkSpeed = speed end
	local jump = if speed == 0 or actor.blocking then 0 else 8.5
	if actor.player and humanoid.JumpHeight ~= jump then humanoid.JumpHeight = jump end

	if not actor.player then
		local push = actor.push
		if push and now - push.from < push.time then
			local v = push.velocity * (1 - 0.6 * (now - push.from) / push.time)
			root.AssemblyLinearVelocity = Vector3.new(v.X, if push.velocity.Y ~= 0 then v.Y else root.AssemblyLinearVelocity.Y, v.Z)
		elseif now < actor.launchedUntil then
			root.AssemblyLinearVelocity = Vector3.new(0, 1.5, 0)
		else
			actor.push = nil
		end
	end
end

local function stepWorld(now: number, dt: number)
	for i = #projectiles, 1, -1 do
		local shot = projectiles[i]
		local art = shot.art
		local nextPos = shot.pos + shot.dir * math.min(shot.left, art.Speed * dt)
		local wall = Combat.wall(shot.pos, nextPos)
		if wall then nextPos = wall.Position end
		local done = wall ~= nil
		for _, other in actors do
			if shot.struck[other] or not Combat.hostile(shot.owner, other) then continue end
			if Hit.segmentDistance(shot.pos, nextPos, other.root.Position) <= art.Radius + other.radius then
				shot.struck[other] = true
				shot.hit.From = if art.Knock and art.Knock < 0 then shot.owner.root.Position else shot.pos
				local result = Combat.strike(shot.owner, other, shot.hit)
				if result == "Hit" and shot.owner.info.OnArtHit then shot.owner.info.OnArtHit(art) end
				if result ~= "Dodged" then
					done = true
					break
				end
			end
		end
		shot.left -= art.Speed * dt
		shot.pos = nextPos
		if done or shot.left <= 0 or shot.owner.dead then
			table.remove(projectiles, i)
			fx(nextPos, nil, "ShotEnd", shot.id, nextPos)
		end
	end
	for i = #zones, 1, -1 do
		local zone = zones[i]
		if now >= zone.ends or zone.owner.dead then
			table.remove(zones, i)
		elseif now >= zone.tick then
			zone.tick = now + 1
			zone.hit.Through = true
			local count = sweep(zone.owner, zone.hit, function(other)
				return Hit.inCircle(zone.pos, other.root.Position, zone.art.Radius, other.radius)
			end)
			if count > 0 and zone.owner.info.OnArtHit then zone.owner.info.OnArtHit(zone.art) end
		end
	end
	for i = #rings, 1, -1 do
		local ring = rings[i]
		local before = ring.r
		ring.r += ring.art.Speed * dt
		if ring.r > ring.art.Range or ring.owner.dead then
			table.remove(rings, i)
			continue
		end
		local found = {}
		for _, other in actors do
			if ring.struck[other] or not Combat.hostile(ring.owner, other) then continue end
			local d = other.root.Position - ring.pos
			local distance = (d * flat).Magnitude
			if distance >= before - 1.5 and distance <= ring.r + 1 and d.Y < 5.2 and d.Y > -6 then table.insert(found, other) end
		end
		for _, other in found do
			ring.struck[other] = true
			ring.hit.From = ring.pos
			Combat.strike(ring.owner, other, ring.hit)
		end
	end
end

function Combat.start()
	local slow = 0
	RunService.Heartbeat:Connect(function(dt)
		local now = clock()
		local list = {}
		for _, actor in actors do table.insert(list, actor) end
		for _, actor in list do
			if not actor.dead then stepActor(actor, now, dt) end
		end
		stepWorld(now, dt)
		slow += dt
		if slow >= 0.1 then
			slow = 0
			for _, actor in list do
				if actor.dead then continue end
				if actor.player then
					local near = 0
					for _, other in actors do
						if Combat.hostile(actor, other) and (other.root.Position - actor.root.Position).Magnitude < 22 then near += 1 end
					end
					actor.near = near
				end
				Combat.sync(actor)
			end
		end
	end)
end

return Combat
