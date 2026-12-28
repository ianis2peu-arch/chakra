-- Checks for the rules and the content tables. In Studio's command bar:  print(require(game.ServerStorage.Tests)())
local Shared = game:GetService("ReplicatedStorage").Shared
local Creation = require(Shared.Data.Creation)
local Disciplines = require(Shared.Data.Disciplines)
local Enemies = require(Shared.Data.Enemies)
local Lineages = require(Shared.Data.Lineages)
local Missions = require(Shared.Data.Missions)
local Ranks = require(Shared.Data.Ranks)
local Reactions = require(Shared.Data.Reactions)
local Statuses = require(Shared.Data.Statuses)
local Available = require(Shared.Rules.Available)
local Build = require(Shared.Rules.Build)
local Hit = require(Shared.Rules.Hit)
local Progression = require(Shared.Rules.Progression)

local Look = { Skin = 1, HairColor = 1, Eyes = 1, Color = 1, Hair = 1, Face = 1, Outfit = 1, Accessory = 1 }
local function pick(change)
	local p = { Name = "Test", Origin = "Foundling", Lineage = "Ostrel", Discipline = "Flame", Boons = {}, Burdens = {}, Look = table.clone(Look) }
	for key, value in change or {} do p[key] = value end
	return p
end
local rolls = { "Ostrel", "Brannic", "Quillon" }

local Tests = {}

function Tests.lineage_content()
	local weight, ids, count = 0, {}, {}
	for _, l in Lineages do
		assert(not ids[l.Id], "twice: " .. l.Id)
		ids[l.Id] = true
		weight += l.Weight
		count[l.Rarity] = (count[l.Rarity] or 0) + 1
		assert(l.Awakening.Name and l.Awakening.Deed and l.Awakening.Change and l.Art.Name and l.Trait.Text and l.Sign, l.Id)
	end
	assert(#Lineages >= 20 and math.abs(weight - 100) < 1e-6, "weights add up to " .. weight)
	for _, rarity in Creation.RarityOrder do assert(count[rarity], "no " .. rarity) end
end

function Tests.arts_are_complete()
	local n = 0
	for id, art in Build.Art do
		n += 1
		assert(art.Name and art.Text and art.Kind and art.Cost and art.Cooldown and art.Windup and art.Pose, id)
		assert(not art.Status or Statuses[art.Status], id)
		assert(not art.Needs or Build.Art[art.Needs], id)
		if art.Kind == "Cone" or art.Kind == "Dash" then assert(art.Range and art.Width, id) end
		if art.Kind == "Burst" or art.Kind == "Zone" then assert(art.Radius, id) end
		if art.Kind == "Projectile" then assert(art.Range and art.Speed and art.Radius, id) end
		if art.Kind == "Ward" then assert(art.Duration, id) end
	end
	assert(n == 30 + #Lineages, "ids clash: " .. n)
	for _, r in Reactions do assert(Disciplines[r.Force] and Statuses[r.Has] and (not r.Add or Statuses[r.Add]), r.Name) end
end

function Tests.missions_point_at_real_things()
	local world = workspace:FindFirstChild("World")
	for id, m in Missions do
		for _, step in m.Steps do
			assert(not step.Enemy or Enemies[step.Enemy], id)
			if step.Kind == "Kill" or step.Kind == "Collect" or step.Kind == "Examine" then assert(step.Count, id .. " needs a count") end
			for _, enemy in step.Enemies or {} do assert(Enemies[enemy], id) end
			if world and step.Marker then assert(world.Markers:FindFirstChild(step.Marker), id .. " marker " .. step.Marker) end
			if world and step.Set then assert(#world.Sets[step.Set]:GetChildren() >= step.Count, id .. " set " .. step.Set) end
		end
	end
end

function Tests.creation_refuses_bad_picks()
	assert(Build.validateCreation(pick(), rolls))
	for name, bad in {
		notRolled = { Lineage = "Vantrel" }, origin = { Origin = "King" }, originType = { Origin = {} }, discipline = { Discipline = "Void" }, noBoons = { Boons = 5 }, noLook = { Look = "x" },
		lookRange = { Look = { Skin = 99 } }, repeated = { Boons = { "DeepWell", "DeepWell" } }, tooMany = { Boons = { "ThickSkin", "SteadyEye", "HeavyHands" } },
		burdens = { Burdens = { "GlassJaw", "LeakyVessel" } }, unknown = { Boons = { "GodMode" } }, nonText = { Boons = { {} } },
	} do assert(not Build.validateCreation(pick(bad), rolls), name .. " was accepted") end
	assert(not Build.validateCreation(nil, rolls))
	local c = Build.newCharacter(pick({ Admin = true }))
	assert(c.Admin == nil and c.Level == 1 and c.Rank == 1)
end

function Tests.rarity_costs_boons()
	assert(Build.checkBudget("Ostrel", {}, {}) == 10)
	assert(Build.checkBudget("Vantrel", {}, {}) == 10 - Creation.RarityCost.Rare)
	assert(Build.checkBudget("Ostrel", { "DeepWell" }, { "OldWound" }) == 10)
end

function Tests.levels_stop_at_rank_cap()
	local level, xp, gained = Progression.addXP(1, 0, 1e9, 1)
	assert(level == Ranks[1].LevelCap and gained == level - 1 and xp < Progression.xpFor(level))
	assert(select(1, Progression.addXP(1, 0, Progression.xpFor(1), 1)) == 2)
end

function Tests.spending_is_limited()
	local c = Build.newCharacter(pick())
	for _, amount in { 0, -5, 1.5, 0 / 0, math.huge, "3", 999 } do assert(not Build.canSpend(c, "Might", amount), tostring(amount)) end
	assert(not Build.canSpend(c, "Luck", 1) and Build.canSpend(c, "Might", 10) and not Build.canSpend(c, "Might", 11))
	c.StatPoints = 100
	assert(not Build.canSpend(c, "Might", Ranks[1].StatCap + 1))
end

function Tests.learning_follows_the_tree()
	local c = Build.newCharacter(pick())
	assert(Build.canLearn(c, "CinderFan"))
	assert(not Build.canLearn(c, "UndertowLine") and not Build.canLearn(c, "KilnBreath") and not Build.canLearn(c, "Nothing"))
	c.Level, c.ArtPoints, c.Mastery = 10, 50, 10
	assert(not Build.canLearn(c, "KilnBreath"), "needs Cinder Fan first")
	table.insert(c.Arts, "CinderFan")
	assert(Build.canLearn(c, "KilnBreath") and not Build.canLearn(c, "CinderFan"))
	table.insert(c.Arts, "KilnBreath")
	assert(not Build.canLearn(c, "NoonWithoutShade"), "needs rank 2")
	c.Rank = 2
	assert(Build.canLearn(c, "NoonWithoutShade"))
end

function Tests.contracts_follow_level_and_rank()
	local c = Build.newCharacter(pick())
	assert(Available(c, "FirstLight") and not Available(c, "DrownedBell") and not Available(c, "TrialThreaded") and not Available(c, "x"))
	c.Done.FirstLight = 1
	assert(not Available(c, "FirstLight"))
	c.Level, c.Renown = 8, Ranks[2].Renown
	assert(Available(c, "TrialThreaded"))
end

function Tests.hit_shapes()
	local at = CFrame.new(0, 5, 0)
	assert(Hit.inBox(at, Vector3.new(0, 5, -6), 8, 6, 0) and not Hit.inBox(at, Vector3.new(0, 5, 6), 8, 6, 0) and not Hit.inBox(at, Vector3.new(9, 5, -4), 8, 6, 0))
	assert(Hit.inCircle(at.Position, Vector3.new(9, 5, 0), 10, 0) and not Hit.inCircle(at.Position, Vector3.new(13, 5, 0), 10, 0))
end

function Tests.rolls_match_the_weights()
	local rng, seen = Random.new(1), {}
	for _ = 1, 40000 do
		local rarity = Build.Lineage[Build.rollLineage(rng)].Rarity
		seen[rarity] = (seen[rarity] or 0) + 1
	end
	for _, rarity in Creation.RarityOrder do
		local want = 0
		for _, l in Lineages do if l.Rarity == rarity then want += l.Weight / 100 end end
		assert(math.abs(seen[rarity] / 40000 - want) < 0.012, rarity)
	end
end

return function(): string
	local failed, passed = {}, 0
	for name, test in Tests do
		local ok, err = pcall(test)
		if ok then passed += 1 else table.insert(failed, name .. ": " .. tostring(err)) end
	end
	return if #failed == 0 then passed .. " checks passed" else passed .. " passed, " .. #failed .. " FAILED\n" .. table.concat(failed, "\n")
end
