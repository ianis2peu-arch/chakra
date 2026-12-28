-- One player's character: creation, spawning, growth, and every menu request. All prices and limits come from Shared data.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Looks = require(Shared.Looks)
local Ranks = require(Shared.Data.Ranks)
local Weapons = require(Shared.Data.Weapons)
local Build = require(Shared.Rules.Build)
local Progression = require(Shared.Rules.Progression)
local Combat = require(script.Parent.CombatService)
local DataService = require(script.Parent.DataService)
local Limiter = require(script.Parent.Limiter)

local PlayerService = {}
PlayerService.Extra = nil -- fn(player) -> table of extra state (missions), set by MissionService
PlayerService.OnSpawn = {} -- fn(player, actor)
PlayerService.Requests = {} -- name -> fn(player, character, ...) -> ok, message

local rolls: { [Player]: { string } } = {}
local dirty: { [Player]: boolean } = {}
local rng = Random.new()
local world: any
local Requests = PlayerService.Requests

function PlayerService.character(player: Player): any
	local profile = DataService.get(player)
	return profile and profile.Character
end
local character = PlayerService.character

-- Sends the saved character to its owner, at most once a frame.
function PlayerService.push(player: Player)
	if dirty[player] then return end
	dirty[player] = true
	task.defer(function()
		dirty[player] = nil
		local profile = DataService.get(player)
		if not profile then return end
		local extra = if PlayerService.Extra then PlayerService.Extra(player) else {}
		extra.Rolls = rolls[player]
		extra.Temporary = profile.Temporary
		Net.State:FireClient(player, profile.Character, extra)
	end)
end
local push = PlayerService.push

function PlayerService.toast(player: Player, text: string, tone: string?) Net.Push:FireClient(player, "Toast", text, tone or "Plain") end
local toast = PlayerService.toast

local function refresh(player)
	local actor, char = Combat.ofPlayer(player), character(player)
	if actor and char then
		Combat.refresh(actor, Build.derive(char))
		actor.trait = Build.Lineage[char.Lineage].Trait
		actor.model:SetAttribute("Level", char.Level)
	end
	push(player)
end

----------------------------------------------------------------------
-- Growth
----------------------------------------------------------------------
function PlayerService.reward(player: Player, reward: { XP: number?, Marks: number?, Renown: number? }, quiet: boolean?)
	local char = character(player)
	if not char then return end
	local actor = Combat.ofPlayer(player)
	local xp = math.floor((reward.XP or 0) * (1 + (Build.mods(char).xp or 0)))
	local level, rest, gained = Progression.addXP(char.Level, char.XP, xp, char.Rank)
	char.Level, char.XP = level, rest
	char.Marks += reward.Marks or 0
	char.Renown += reward.Renown or 0
	if gained > 0 then
		char.StatPoints += gained * Config.Points.PerLevel
		char.ArtPoints += gained
		refresh(player)
		if actor and not actor.dead then
			Combat.heal(actor, 1e9)
			Combat.fx(actor.root.Position, nil, "LevelUp", actor.model)
		end
		Net.Push:FireClient(player, "Level", level)
	end
	if not quiet then
		local parts = {}
		if xp > 0 then table.insert(parts, "+" .. xp .. " XP") end
		if (reward.Marks or 0) > 0 then table.insert(parts, "+" .. reward.Marks .. " marks") end
		if (reward.Renown or 0) > 0 then table.insert(parts, "+" .. reward.Renown .. " renown") end
		if #parts > 0 then toast(player, table.concat(parts, "   "), "Gain") end
	end
	push(player)
end

function PlayerService.rankUp(player: Player, rank: number)
	local char = character(player)
	if not char or rank ~= char.Rank + 1 or not Ranks[rank] then return end
	char.Rank = rank
	refresh(player)
	Net.Push:FireClient(player, "Rank", rank)
end

local function masteryGain(player: Player, art)
	local char = character(player)
	if not char or not art.Force then return end
	char.MasteryXP += 1
	if char.MasteryXP >= Progression.masteryFor(char.Mastery) then
		char.MasteryXP = 0
		char.Mastery += 1
		toast(player, art.Force .. " mastery " .. char.Mastery, "Gain")
		push(player)
	end
end

----------------------------------------------------------------------
-- Spawning
----------------------------------------------------------------------
function PlayerService.stonePosition(stone: string): Vector3
	local marker = world.Markers:FindFirstChild("Wheelstone_" .. stone) or world.Markers.Wheelstone_Hamlet
	return marker.Position + marker.CFrame.LookVector * 9 + Vector3.new(0, 4, 0)
end

function PlayerService.moveTo(player: Player, at: Vector3)
	local actor = Combat.ofPlayer(player)
	actor.model:PivotTo(CFrame.new(at))
	actor.lastAt = nil
end

local function spawnCharacter(player: Player, at: Vector3?)
	local char = character(player)
	if not char then return end
	player:LoadCharacterWithHumanoidDescriptionAsync(Looks.describe(char.Look))
	local model = player.Character
	if not model then return end
	local humanoid = model:WaitForChild("Humanoid", 10) :: Humanoid
	local root = model:WaitForChild("HumanoidRootPart", 10)
	if not (humanoid and root) or player.Character ~= model then return end
	model.PrimaryPart = root
	local lineage = Build.Lineage[char.Lineage]
	Looks.dress(model, char.Look, lineage.Mark)
	Looks.arm(model, char.Weapon)
	humanoid.DisplayName = char.Name
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.BreakJointsOnDeath = false
	humanoid.UseJumpPower = false
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then part.CollisionGroup = "Actors" end
	end
	model:PivotTo(CFrame.new(at or PlayerService.stonePosition(char.Stones[#char.Stones])))
	local actor = Combat.add(model, {
		Team = "Sworn", Name = char.Name, Level = char.Level, Player = player, Char = char,
		Derived = Build.derive(char), Trait = lineage.Trait,
		OnArtHit = function(art) masteryGain(player, art) end,
	})
	model:SetAttribute("Mark", lineage.Mark)
	model:SetAttribute("Honor", char.Title)
	humanoid.Died:Once(function()
		if not actor.dead then -- fell, or reset from the menu
			for _, fn in Combat.OnDeath do task.spawn(fn, actor, nil) end
			Combat.remove(actor)
		end
		Net.Push:FireClient(player, "Died")
		task.wait(4)
		if player.Parent and player.Character == model then spawnCharacter(player) end
	end)
	for _, fn in PlayerService.OnSpawn do task.spawn(fn, player, actor) end
	push(player)
end

local function roll(player)
	local list = {}
	while #list < Config.Create.Rolls do
		local id = Build.rollLineage(rng)
		if not table.find(list, id) then table.insert(list, id) end
	end
	rolls[player] = list
end

local function join(player: Player)
	local profile = DataService.load(player)
	if not profile then return end
	if profile.Character then
		spawnCharacter(player)
	else
		roll(player)
	end
	push(player)
end

----------------------------------------------------------------------
-- Requests. Each gets the character, already checked to exist (except Create and Hello).
----------------------------------------------------------------------
local function calm(player): (boolean, string?)
	local actor = Combat.ofPlayer(player)
	if not actor or actor.dead then return false, "Not now" end
	if actor.model:GetAttribute("InCombat") then return false, "Not while fighting" end
	return true
end

function Requests.Hello(player)
	push(player)
	return true
end

function Requests.Create(player, char, pick)
	if char or not rolls[player] then return false, "You already have a character" end
	local ok, why = Build.validateCreation(pick, rolls[player])
	if not ok then return false, why end
	local name = pick.Name
	if type(name) ~= "string" or not utf8.len(name) then return false, "Choose a name" end
	name = name:match("^%s*(.-)%s*$")
	if #name < 3 or #name > 16 or name:find("[^%w '%-]") then return false, "A name has 3 to 16 letters" end
	local filtered, result = pcall(function() return TextService:FilterStringAsync(name, player.UserId):GetNonChatStringForBroadcastAsync() end)
	if not filtered then return false, "The name could not be checked. Try again." end
	if result ~= name then return false, "That name is not allowed" end
	local profile = DataService.get(player)
	if not profile or profile.Character then return false, "Not now" end -- the filter yields, so check again
	pick.Name = name
	profile.Character = Build.newCharacter(pick)
	rolls[player] = nil
	task.spawn(spawnCharacter, player)
	task.spawn(DataService.save, player, false)
	return true
end

function Requests.Spend(player, char, stat, amount)
	if type(stat) ~= "string" then return false end
	local ok, why = Build.canSpend(char, stat, amount)
	if not ok then return false, why end
	char.Stats[stat] += amount
	char.StatPoints -= amount
	refresh(player)
	return true
end

function Requests.Learn(player, char, id)
	if type(id) ~= "string" then return false end
	local ok, why = Build.canLearn(char, id)
	if not ok then return false, why end
	char.ArtPoints -= Build.Art[id].Points
	table.insert(char.Arts, id)
	local empty = table.find(char.Loadout, "")
	if empty then char.Loadout[empty] = id end
	push(player)
	return true
end

function Requests.Equip(player, char, slot, id)
	if type(slot) ~= "number" or slot % 1 ~= 0 or slot < 1 or slot > Config.Loadout or type(id) ~= "string" then return false end
	if id ~= "" and not table.find(char.Arts, id) then return false, "Learn it first" end
	local from = if id ~= "" then table.find(char.Loadout, id) else nil
	if from then char.Loadout[from] = char.Loadout[slot] end -- swap
	char.Loadout[slot] = id
	push(player)
	return true
end

function Requests.Weapon(player, char, id)
	if type(id) ~= "string" or not table.find(char.Weapons, id) then return false, "You do not own it" end
	local actor = Combat.ofPlayer(player)
	if not actor or actor.dead or actor.action then return false, "Not now" end
	char.Weapon = id
	actor.chain, actor.beat = 0, 0
	Looks.arm(actor.model, id)
	push(player)
	return true
end

function Requests.Buy(player, char, id)
	local weapon = type(id) == "string" and Weapons[id]
	if not weapon or table.find(char.Weapons, id) then return false, "You already own it" end
	local actor = Combat.ofPlayer(player)
	if not actor or (actor.root.Position - world.Markers.Smith.Position).Magnitude > 22 then return false, "Go to the smith in the hamlet" end
	if char.Marks < weapon.Price then return false, "You need " .. weapon.Price .. " marks" end
	char.Marks -= weapon.Price
	table.insert(char.Weapons, id)
	push(player)
	return true
end

function Requests.Reset(player, char, what)
	local ok, why = calm(player)
	if not ok then return false, why end
	local price = if what == "Stats" then Config.Points.StatReset elseif what == "Arts" then Config.Points.ArtReset else nil
	if not price then return false end
	if char.Level <= 5 then price = 0 end -- mistakes are free while learning
	if char.Marks < price then return false, "You need " .. price .. " marks" end
	char.Marks -= price
	if what == "Stats" then
		local origin = Build.Origin[char.Origin].Stats
		for stat in char.Stats do char.Stats[stat] = origin[stat] or 0 end
		char.StatPoints = Progression.statPoints(char.Level)
	else
		for _, id in char.Arts do char.ArtPoints += Build.Art[id].Points end
		char.Arts, char.Loadout = {}, { "", "", "", "", "" }
	end
	refresh(player)
	return true
end

function Requests.Travel(player, char, stone)
	if type(stone) ~= "string" or not table.find(char.Stones, stone) then return false, "You have not touched that wheelstone" end
	local ok, why = calm(player)
	if not ok then return false, why end
	local actor = Combat.ofPlayer(player)
	player:RequestStreamAroundAsync(PlayerService.stonePosition(stone), 3)
	if actor.dead then return false end
	PlayerService.moveTo(player, PlayerService.stonePosition(stone))
	table.remove(char.Stones, table.find(char.Stones, stone)) -- the last stone used is where you wake up
	table.insert(char.Stones, stone)
	push(player)
	return true
end

function Requests.Honor(player, char, title)
	if title ~= "" and not (type(title) == "string" and table.find(char.Titles, title)) then return false end
	char.Title = title
	if player.Character then player.Character:SetAttribute("Honor", title) end
	push(player)
	return true
end

-- Gives up the character for a new one. The client must send the character's name back as confirmation.
function Requests.Retire(player, char, name)
	if name ~= char.Name then return false, "Type the name to confirm" end
	local ok, why = calm(player)
	if not ok then return false, why end
	local actor = Combat.ofPlayer(player)
	Combat.remove(actor)
	DataService.get(player).Character = nil
	player.Character:Destroy()
	player.Character = nil
	roll(player)
	push(player)
	return true
end

function PlayerService.touchStone(player: Player, stone: string)
	local char, actor = character(player), Combat.ofPlayer(player)
	if not char or not actor then return end
	local known = table.find(char.Stones, stone)
	if known then table.remove(char.Stones, known) else toast(player, "Wheelstone awakened: " .. stone, "Gain") end
	table.insert(char.Stones, stone)
	if not actor.model:GetAttribute("InCombat") then
		Combat.heal(actor, 1e9)
		actor.chakra, actor.stamina, actor.guard = actor.derived.Chakra, actor.derived.Stamina, actor.derived.Guard
	end
	push(player)
end

function PlayerService.start(map)
	world = map
	local allowRequest = Limiter(Config.Rate.Request, Config.Rate.RequestBurst)
	local allowAct = Limiter(Config.Rate.Act, Config.Rate.ActBurst)
	Net.Request.OnServerInvoke = function(player, name, ...)
		if not allowRequest(player) then return false, "Slow down" end
		local fn = type(name) == "string" and Requests[name]
		if not fn then return false end
		local char = character(player)
		if not char and name ~= "Create" and name ~= "Hello" then return false end
		return fn(player, char, ...)
	end
	Net.Act.OnServerEvent:Connect(function(player, kind, arg)
		if allowAct(player) then Combat.act(player, kind, arg) end
	end)
	Players.PlayerAdded:Connect(join)
	for _, player in Players:GetPlayers() do task.spawn(join, player) end
	Players.PlayerRemoving:Connect(function(player)
		rolls[player] = nil
		DataService.save(player, true)
	end)
	-- The client moves its own body, so the server checks the distance: more than any dash or knockback could cover is undone.
	task.spawn(function()
		while true do
			task.wait(0.5)
			for _, actor in Combat.Actors do
				if not actor.player or actor.dead then continue end
				local at = actor.root.CFrame
				if at.Y < -70 then
					actor.humanoid.Health = 0
				elseif actor.lastAt and ((at.Position - actor.lastAt.Position) * Vector3.new(1, 0, 1)).Magnitude > Config.Move.MaxStep then
					actor.model:PivotTo(actor.lastAt)
				else
					actor.lastAt = at
				end
			end
		end
	end)
end

return PlayerService
