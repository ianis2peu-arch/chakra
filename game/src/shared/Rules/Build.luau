-- What a character is made of, and the numbers that follow from it. Pure functions: the server decides with
-- them, the client shows them. Choices are saved, never the finished numbers, so a balance patch reaches everyone.
local Shared = script.Parent.Parent
local Config = require(Shared.Config)
local Creation = require(Shared.Data.Creation)
local Lineages = require(Shared.Data.Lineages)
local Disciplines = require(Shared.Data.Disciplines)
local Stats = require(Shared.Data.Stats)
local Progression = require(script.Parent.Progression)

local Build = {}

local function index(list, key)
	local out = {}
	for _, item in list do out[item[key or "Id"]] = item end
	return out
end

Build.Lineage = index(Lineages)
Build.Origin = index(Creation.Origins)
Build.Boon = index(Creation.Boons)
Build.Burden = index(Creation.Burdens)
Build.Stat = index(Stats)
Build.Art = {} -- every art by id, with Force set for discipline arts
for force, discipline in Disciplines do
	for _, art in discipline.Arts do
		art.Force = force
		Build.Art[art.Id] = art
	end
end
for _, lineage in Lineages do
	lineage.Art.Lineage = lineage.Id
	lineage.Art.Tier = "Lineage"
	lineage.Art.Points = 0
	lineage.Art.Level = 5
	Build.Art[lineage.Art.Id] = lineage.Art
end

function Build.rollLineage(rng: Random): string
	local total = 0
	for _, lineage in Lineages do total += lineage.Weight end
	local pick = rng:NextNumber() * total
	for _, lineage in Lineages do
		pick -= lineage.Weight
		if pick <= 0 then return lineage.Id end
	end
	return Lineages[1].Id
end

-- Returns points left, or nil and the reason.
function Build.checkBudget(lineageId, boons, burdens): (number?, string?)
	local lineage = Build.Lineage[lineageId]
	if not lineage or type(boons) ~= "table" or type(burdens) ~= "table" then return nil, "Unknown choice" end
	local seen, spent, refund = {}, Creation.RarityCost[lineage.Rarity], 0
	for _, id in boons do
		local boon = type(id) == "string" and Build.Boon[id]
		if not boon or seen[id] then return nil, "Unknown or repeated boon" end
		seen[id] = true
		spent += boon.Cost
	end
	for _, id in burdens do
		local burden = type(id) == "string" and Build.Burden[id]
		if not burden or seen[id] then return nil, "Unknown or repeated burden" end
		seen[id] = true
		refund += burden.Refund
	end
	if refund > Config.Create.BurdenMax then return nil, "Burdens can give back at most " .. Config.Create.BurdenMax .. " points" end
	local left = Config.Create.Budget + refund - spent
	if left < 0 then return nil, "That costs " .. -left .. " points too many" end
	return left
end

local function choice(value, list) return type(value) == "number" and list[value] ~= nil end

-- `rolls` are the lineages the server rolled for this player: nothing else may be picked.
function Build.validateCreation(pick: any, rolls: { string }): (boolean, string?)
	if type(pick) ~= "table" then return false, "Bad request" end
	if not table.find(rolls, pick.Lineage) then return false, "That lineage was not rolled" end
	if type(pick.Origin) ~= "string" or not Build.Origin[pick.Origin] then return false, "Choose an origin" end
	if type(pick.Discipline) ~= "string" or not Disciplines[pick.Discipline] then return false, "Choose a discipline" end
	local left, why = Build.checkBudget(pick.Lineage, pick.Boons, pick.Burdens)
	if not left then return false, why end
	local look = pick.Look
	if type(look) ~= "table" then return false, "Choose a look" end
	for key, list in { Skin = Creation.Skins, HairColor = Creation.HairColors, Eyes = Creation.EyeColors, Color = Creation.OutfitColors, Hair = Creation.Hairs, Face = Creation.Faces, Outfit = Creation.Outfits, Accessory = Creation.Accessories } do
		if not choice(look[key], list) then return false, "Choose a look" end
	end
	return true
end

function Build.newCharacter(pick)
	local origin = Build.Origin[pick.Origin]
	local stats = {}
	for _, stat in Stats do stats[stat.Id] = origin.Stats[stat.Id] or 0 end
	local look = {}
	for _, key in { "Skin", "HairColor", "Eyes", "Color", "Hair", "Face", "Outfit", "Accessory" } do look[key] = pick.Look[key] end
	return {
		Name = pick.Name, Look = look, Origin = pick.Origin, Lineage = pick.Lineage, Discipline = pick.Discipline,
		Boons = table.clone(pick.Boons), Burdens = table.clone(pick.Burdens),
		Rank = 1, Level = 1, XP = 0, Renown = 0, Marks = 50 + (origin.Marks or 0),
		Stats = stats, StatPoints = Config.Points.Start, ArtPoints = 1 + (origin.ArtPoints or 0),
		Arts = {}, Loadout = { "", "", "", "", "" }, Mastery = 1, MasteryXP = 0,
		Weapons = if origin.Weapon then { "Fists", origin.Weapon } else { "Fists" }, Weapon = origin.Weapon or "Fists",
		Done = {}, Stones = { "Hamlet" }, Titles = {}, Title = "", Kills = 0,
	}
end

function Build.mods(char): { [string]: number }
	local sum = {}
	local function add(mods)
		for key, value in mods do sum[key] = (sum[key] or 0) + value end
	end
	add(Build.Lineage[char.Lineage].Mods)
	for _, id in char.Boons do add(Build.Boon[id].Mods) end
	for _, id in char.Burdens do add(Build.Burden[id].Mods) end
	return sum
end

function Build.derive(char)
	local mods = Build.mods(char)
	local function m(key) return 1 + (mods[key] or 0) end
	local s, base, per = char.Stats, Config.Base, Config.PerStat
	return {
		Mods = mods,
		Health = math.floor((base.Health + s.Vigor * per.Health) * m("health")),
		Chakra = math.floor((base.Chakra + s.Depth * per.Chakra) * m("chakra")),
		Stamina = math.floor((base.Stamina + s.Grace * per.Stamina) * m("stamina")),
		Guard = math.floor((base.Guard + s.Will * per.Guard) * m("guard")),
		Weapon = 1 + s.Might * per.Damage,
		Ability = 1 + s.Focus * per.Damage,
	}
end

-- Can this character learn the art now? Returns true, or false and what is missing.
function Build.canLearn(char, id: string): (boolean, string?)
	local art = Build.Art[id]
	if not art then return false, "Unknown art" end
	if table.find(char.Arts, id) then return false, "Already learned" end
	if art.Lineage and art.Lineage ~= char.Lineage then return false, "Another lineage's art" end
	if art.Force and art.Force ~= char.Discipline then return false, "Another discipline" end
	if art.Rank and char.Rank < art.Rank then return false, "Needs a higher rank" end
	if char.Level < art.Level then return false, "Needs level " .. art.Level end
	if art.Mastery and char.Mastery < art.Mastery then return false, "Needs mastery " .. art.Mastery end
	if art.Needs and not table.find(char.Arts, art.Needs) then return false, "Learn " .. Build.Art[art.Needs].Name .. " first" end
	if char.ArtPoints < art.Points then return false, "Needs " .. art.Points .. " art points" end
	return true
end

function Build.canSpend(char, stat: string, amount: number): (boolean, string?)
	if not Build.Stat[stat] then return false, "Unknown stat" end
	if type(amount) ~= "number" or amount ~= math.floor(amount) or amount < 1 or amount > 150 then return false, "Bad amount" end
	if char.StatPoints < amount then return false, "Not enough points" end
	if char.Stats[stat] + amount > Progression.statCap(char.Rank) then return false, "Your rank stops this stat at " .. Progression.statCap(char.Rank) end
	return true
end

return Build
