-- The book: one window with seven tabs. Every button sends a request; the page redraws when the server answers with new state.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Disciplines = require(Shared.Data.Disciplines)
local Missions = require(Shared.Data.Missions)
local Ranks = require(Shared.Data.Ranks)
local Settlements = require(Shared.Data.Settlements)
local Stats = require(Shared.Data.Stats)
local Weapons = require(Shared.Data.Weapons)
local Available = require(Shared.Rules.Available)
local Build = require(Shared.Rules.Build)
local Progression = require(Shared.Rules.Progression)
local Controls = require(script.Parent.Controls)
local Hud = require(script.Parent.Hud)
local Store = require(script.Parent.Store)
local Ui = require(script.Parent.Ui)
local Vfx = require(script.Parent.Vfx)

local Menus = {}
local C, make, text = Ui.C, Ui.make, Ui.text
local gui, page
local tab, giver, chosenArt = "Character", nil :: string?, nil :: string?
local TABS = { "Character", "Arts", "Contracts", "World", "Lineage", "Weapons", "Settings" }
local tabButtons = {}
local center = Enum.TextXAlignment.Center

local function column(x: number, width: number, gap: number?): ScrollingFrame
	return make("ScrollingFrame", {
		Position = UDim2.fromOffset(x, 0), Size = UDim2.new(0, width, 1, 0), BackgroundTransparency = 1, ScrollBarThickness = 5, ScrollBarImageColor3 = C.Line,
		AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = page,
	}, { Ui.list(gap or 8), make("UIPadding", { PaddingRight = UDim.new(0, 12), PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 8) }) })
end
local function heading(parent, words: string) text(words, 21, { FontFace = Ui.Title, TextColor3 = C.Gold, Parent = parent }) end
local function note(parent, words: string, color: Color3?) return text(words, 15, { TextColor3 = color or C.Dim, Parent = parent }) end
local function card(parent, color: Color3?): Frame
	local frame = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.Raised, BackgroundTransparency = 0.35, Parent = parent }, { Ui.pad(14, 11), Ui.list(5), make("UIStroke", { Color = color or C.Line, Thickness = 1, Transparency = 0.4 }) })
	return frame
end
local function pair(parent, left: string, right: string, color: Color3?)
	local row = make("Frame", { Size = UDim2.new(1, 0, 0, 20), Parent = parent })
	text(left, 16, { TextColor3 = C.Dim, Parent = row })
	text(right, 16, { FontFace = Ui.Strong, TextColor3 = color or C.Bone, TextXAlignment = Enum.TextXAlignment.Right, Parent = row })
end
local function confirmButton(words: string, props, run: () -> ())
	local armed = false
	local button
	button = Ui.button(words, props, function()
		if armed then return run() end
		armed = true
		button.Text = "Press again to confirm"
		task.delay(3, function() if button.Parent then armed, button.Text = false, words end end)
	end)
	return button
end

-- Damage, chakra, cooldown and so on, from the art's own data.
local function artFacts(art): string
	local out = {}
	if art.Damage then table.insert(out, art.Damage .. " damage") end
	table.insert(out, art.Cost .. " chakra")
	table.insert(out, art.Cooldown .. "s cooldown")
	if art.Flow then table.insert(out, "needs " .. art.Flow .. " Flow") end
	if art.Status then table.insert(out, art.Status .. " " .. (art.StatusTime or "") .. "s") end
	if art.Unblockable then table.insert(out, "cannot be blocked") end
	return table.concat(out, "   ")
end
Menus.artFacts = artFacts

----------------------------------------------------------------------
local Draw = {}

function Draw.Character(char)
	local left = column(0, 560, 7)
	heading(left, "Stats")
	local cap = Progression.statCap(char.Rank)
	note(left, string.format("%d points to spend. Your rank stops each stat at %d.", char.StatPoints, cap), if char.StatPoints > 0 then C.Gold else C.Dim)
	for _, stat in Stats do
		local row = make("Frame", { Size = UDim2.new(1, 0, 0, 58), BackgroundColor3 = C.Raised, BackgroundTransparency = 0.45, Parent = left })
		text(stat.Id, 18, { FontFace = Ui.Strong, Position = UDim2.fromOffset(12, 7), Size = UDim2.fromOffset(110, 20), Parent = row })
		text(stat.Text, 13, { TextColor3 = C.Dim, Position = UDim2.fromOffset(12, 32), Size = UDim2.fromOffset(380, 18), Parent = row })
		local value = char.Stats[stat.Id]
		local _, set = Ui.bar({ Size = UDim2.fromOffset(200, 9), Position = UDim2.fromOffset(120, 14), Parent = row }, C.Gold)
		set(value / cap)
		text(value .. " / " .. cap, 14, { FontFace = Ui.Strong, Position = UDim2.fromOffset(332, 9), Size = UDim2.fromOffset(80, 18), Parent = row })
		for i, amount in { 1, 5 } do
			local possible = Build.canSpend(char, stat.Id, amount)
			Ui.button("+" .. amount, { Size = UDim2.fromOffset(48, 34), Position = UDim2.new(1, -110 + (i - 1) * 54, 0, 12), TextTransparency = if possible then 0 else 0.6, Parent = row }, function() Store.request("Spend", stat.Id, amount) end)
		end
	end
	local free = char.Level <= 5
	confirmButton(if free then "Reset stats (free until level 5)" else "Reset stats for " .. Config.Points.StatReset .. " marks", { Size = UDim2.fromOffset(290, 34), Parent = left }, function() Store.request("Reset", "Stats") end)

	local right = column(584, 336, 8)
	local rank = Ranks[char.Rank]
	heading(right, char.Name)
	note(right, string.format("%s of the %s line, %s", rank.Name, char.Lineage, char.Origin))
	local d = Build.derive(char)
	local box = card(right)
	pair(box, "Level", char.Level .. " / " .. rank.LevelCap)
	pair(box, "Experience", char.XP .. " / " .. Progression.xpFor(char.Level))
	pair(box, "Health", tostring(d.Health))
	pair(box, "Chakra", tostring(d.Chakra))
	pair(box, "Stamina", tostring(d.Stamina))
	pair(box, "Guard", tostring(d.Guard))
	pair(box, "Weapon damage", string.format("x%.2f", d.Weapon * (1 + (d.Mods.weapon or 0))))
	pair(box, "Art damage", string.format("x%.2f", d.Ability * (1 + (d.Mods.ability or 0))))
	pair(box, "Enemies laid to rest", tostring(char.Kills))
	local up = Ranks[char.Rank + 1]
	if up then
		local nextBox = card(right, C.Gold)
		text("Next rank: " .. up.Name, 17, { FontFace = Ui.Strong, TextColor3 = C.Gold, Parent = nextBox })
		if up.Open then
			pair(nextBox, "Level", char.Level .. " / " .. up.TrialLevel, if char.Level >= up.TrialLevel then C.Good else nil)
			pair(nextBox, "Renown", char.Renown .. " / " .. up.Renown, if char.Renown >= up.Renown then C.Good else nil)
			note(nextBox, "Then ask Instructor Halvane for the trial. Unlocks: " .. up.Unlocks .. ".")
		else
			note(nextBox, "This trial is not built yet.")
		end
	end
	if #char.Titles > 0 then
		text("Titles", 17, { FontFace = Ui.Strong, Parent = right })
		for _, title in char.Titles do
			local worn = char.Title == title
			Ui.button(title .. (if worn then "  (worn)" else ""), { Size = UDim2.fromOffset(300, 34), Parent = right }, function() Store.request("Honor", if worn then "" else title) end)
		end
	end
end

-- Six places on the wheel: the lineage art at the hub, the discipline's five around it.
function Draw.Arts(char)
	local discipline = Disciplines[char.Discipline]
	local board = make("Frame", { Size = UDim2.new(0, 520, 1, 0), Parent = page })
	text(char.Discipline, 21, { FontFace = Ui.Title, TextColor3 = discipline.Color, Parent = board })
	text(discipline.Text, 15, { TextColor3 = C.Dim, Position = UDim2.fromOffset(0, 28), Parent = board })
	text(string.format("%d art points     mastery %d  (%d / %d hits)", char.ArtPoints, char.Mastery, char.MasteryXP, Progression.masteryFor(char.Mastery)), 15, { FontFace = Ui.Strong, TextColor3 = if char.ArtPoints > 0 then C.Gold else C.Bone, Position = UDim2.fromOffset(0, 50), Parent = board })
	local lineageArt = Build.Lineage[char.Lineage].Art
	local hub = Vector2.new(260, 290)
	local at = { [lineageArt.Id] = hub }
	for i, art in discipline.Arts do
		local angle = math.rad((i - 1) * 72 - 90)
		at[art.Id] = hub + Vector2.new(math.cos(angle) * 196, math.sin(angle) * 172)
	end
	local function join(a: Vector2, b: Vector2, color: Color3, clear: number)
		local mid, d = (a + b) / 2, b - a
		make("Frame", { Size = UDim2.fromOffset(d.Magnitude, 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(mid.X, mid.Y), Rotation = math.deg(math.atan2(d.Y, d.X)), BackgroundColor3 = color, BackgroundTransparency = clear, Parent = board })
	end
	for _, art in discipline.Arts do
		join(hub, at[art.Id], C.Line, 0.6)
		if art.Needs then join(at[art.Needs], at[art.Id], if table.find(char.Arts, art.Needs) then discipline.Color else C.Line, 0.1) end
	end
	if not chosenArt or not at[chosenArt] then chosenArt = discipline.Arts[1].Id end
	for id, place in at do
		local art = Build.Art[id]
		local known, can = table.find(char.Arts, id), Build.canLearn(char, id)
		local color = if art.Lineage then Build.Lineage[char.Lineage].Mark else discipline.Color
		local node = Ui.button(art.Name, {
			Size = UDim2.fromOffset(122, 58), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(place.X, place.Y), TextWrapped = true, ZIndex = 3,
			Tone = if known then color:Lerp(C.Ink, 0.45) else C.Panel, TextColor3 = if known or can then C.Bone else C.Dim, Parent = board,
		}, function()
			chosenArt = id
			Menus.redraw()
		end)
		text(art.Tier, 12, { TextColor3 = color, TextXAlignment = center, Position = UDim2.fromOffset(place.X - 61, place.Y + 32), Size = UDim2.fromOffset(122, 14), Parent = board })
		if chosenArt == id then make("UIStroke", { Color = C.Gold, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = node }) end
	end

	local right = column(560, 360, 10)
	local art = Build.Art[chosenArt]
	heading(right, art.Name)
	note(right, art.Tier .. (if art.Tier == "Lineage" then " art, " .. char.Lineage else " art, " .. char.Discipline))
	note(right, art.Text, C.Bone)
	note(right, artFacts(art))
	if table.find(char.Arts, art.Id) then
		note(right, "Learned. Put it in a slot:", C.Good)
		local row = make("Frame", { Size = UDim2.new(1, 0, 0, 44), Parent = right }, { Ui.list(8, Enum.FillDirection.Horizontal) })
		for slot = 1, Config.Loadout do
			local here = char.Loadout[slot] == art.Id
			Ui.button(tostring(slot), { Size = UDim2.fromOffset(54, 42), LayoutOrder = slot, Tone = if here then C.Gold:Lerp(C.Ink, 0.45) else C.Raised, Parent = row }, function() Store.request("Equip", slot, if here then "" else art.Id) end)
		end
	else
		local box = card(right)
		text("What it needs", 16, { FontFace = Ui.Strong, Parent = box })
		pair(box, "Art points", char.ArtPoints .. " / " .. art.Points, if char.ArtPoints >= art.Points then C.Good else C.Blood)
		pair(box, "Level", char.Level .. " / " .. art.Level, if char.Level >= art.Level then C.Good else C.Blood)
		if art.Mastery then pair(box, "Mastery", char.Mastery .. " / " .. art.Mastery, if char.Mastery >= art.Mastery then C.Good else C.Blood) end
		if art.Rank then pair(box, "Rank", Ranks[art.Rank].Name, if char.Rank >= art.Rank then C.Good else C.Blood) end
		if art.Needs then pair(box, "Art", Build.Art[art.Needs].Name, if table.find(char.Arts, art.Needs) then C.Good else C.Blood) end
		local can, why = Build.canLearn(char, art.Id)
		Ui.button(if can then "Learn" else why, { Size = UDim2.new(1, 0, 0, 42), Tone = if can then C.Gold:Lerp(C.Ink, 0.4) else C.Panel, TextColor3 = if can then C.Bone else C.Dim, Parent = right }, function()
			if can and Store.request("Learn", art.Id) then Vfx.sound("Gain") end
		end)
	end
	confirmButton(if char.Level <= 5 then "Forget all arts (free until level 5)" else "Forget all arts for " .. Config.Points.ArtReset .. " marks", { Size = UDim2.new(1, 0, 0, 34), Parent = right }, function() Store.request("Reset", "Arts") end)
end

local ORDER = { "FirstLight", "QuietTheWood", "LampOil", "WhoRangIt", "HoldTheStone", "EmptyArmour", "TrialThreaded", "DrownedBell" }
function Draw.Contracts(char)
	local run = Store.Extra.Mission
	local list = column(0, 920, 8)
	heading(list, if giver == "Board" then "Contract board" elseif giver then "Instructor Halvane" else "Contracts")
	if run then
		local mission = Missions[run.Id]
		local box = card(list, C.Gold)
		text("Now: " .. mission.Name, 18, { FontFace = Ui.Strong, TextColor3 = C.Gold, Parent = box })
		for i, step in mission.Steps do
			note(box, (if i < run.Step then "Done: " elseif i == run.Step then "Now: " else "Then: ") .. step.Text .. (if i == run.Step and step.Count and step.Count > 1 then "  " .. run.Count .. "/" .. step.Count else ""), if i == run.Step then C.Bone else C.Dim)
		end
		confirmButton("Drop this contract", { Size = UDim2.fromOffset(210, 34), Parent = box }, function() Store.request("Abandon") end)
	end
	for _, id in ORDER do
		local mission = Missions[id]
		if (giver and mission.Giver ~= giver) or (run and run.Id == id) then continue end
		local can, why = Available(char, id)
		local fresh = can and not mission.Once and not mission.Trial and not table.find(char.Recent or {}, id)
		local box = card(list)
		text(mission.Name .. "  <font color='#a09688'>" .. mission.Kind .. ", tier " .. mission.Tier .. ", level " .. mission.Level .. "</font>", 18, { FontFace = Ui.Strong, TextColor3 = if can then C.Bone else C.Dim, Parent = box })
		note(box, mission.Text)
		local r, bonus = mission.Reward, if fresh then 1.4 else 1
		note(box, string.format("%d XP   %d marks   %d renown%s", r.XP * bonus, r.Marks * bonus, r.Renown * bonus, if fresh then "   <font color='#dab46c'>fresh contract: +40% included</font>" else ""), C.Bone)
		if can and giver then
			Ui.button("Accept", { Size = UDim2.fromOffset(160, 36), Tone = C.Gold:Lerp(C.Ink, 0.45), Parent = box }, function()
				if Store.request("Accept", id) then Menus.close() end
			end)
		elseif can then
			Ui.button("Locate the " .. (if mission.Giver == "Board" then "board" else "instructor"), { Size = UDim2.fromOffset(200, 36), Parent = box }, function()
				Hud.Track = mission.Giver
				Menus.close()
			end)
		else
			note(box, why, if why == "Done" then C.Good else C.Blood)
		end
	end
end

function Draw.World(char)
	local left = column(0, 440, 8)
	heading(left, "The Lowmere")
	note(left, "Touch a wheelstone to wake it. You can travel between the ones you woke, when nobody is fighting you.")
	for _, stone in { "Hamlet", "Wood", "Chapel" } do
		local known = table.find(char.Stones, stone)
		local row = make("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = C.Raised, BackgroundTransparency = 0.4, Parent = left })
		text(stone .. " wheelstone", 17, { FontFace = Ui.Strong, TextColor3 = if known then C.Teal else C.Dim, Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(200, 20), Parent = row })
		Ui.button(if known then "Travel" else "Locate", { Position = UDim2.new(1, -138, 0, 5), Parent = row }, function()
			if known then
				if Store.request("Travel", stone) then Menus.close() end
			else
				Hud.Track = "Wheelstone_" .. stone
				Menus.close()
			end
		end)
	end
	text("Places", 18, { FontFace = Ui.Strong, Parent = left })
	local grid = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = left }, { make("UIGridLayout", { CellSize = UDim2.fromOffset(204, 34), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
	for i, name in { "Board", "Halvane", "Smith", "TrainingYard", "SparringRing", "BrokenCart", "LakeShore", "Drownwood", "Ruins", "BellGate" } do
		Ui.button(Hud.MarkerNames[name], { LayoutOrder = i, Parent = grid }, function()
			Hud.Track = name
			Menus.close()
		end)
	end
	local right = column(466, 454, 8)
	heading(right, "The six settlements")
	note(right, "Six powers grew where the Great Wheel cracked. The Lowmere belongs to none of them. Their gates are not built yet.")
	for _, place in Settlements do
		local box = card(right, Disciplines[place.Force].Color)
		text(place.Id .. "  <font color='#" .. Disciplines[place.Force].Color:ToHex() .. "'>" .. place.Force .. "</font>", 18, { FontFace = Ui.Strong, Parent = box })
		note(box, place.Text, C.Bone)
		note(box, place.Leader .. ".  Rival: " .. place.Rival .. ".  Ally: " .. place.Ally .. ".")
	end
end

function Draw.Lineage(char)
	local lineage = Build.Lineage[char.Lineage]
	local color = Ui.Rarity[lineage.Rarity]
	local left = column(0, 450, 9)
	heading(left, lineage.Id)
	note(left, lineage.Rarity .. " lineage", color)
	note(left, "<i>" .. lineage.Epithet .. "</i>", C.Bone)
	local box = card(left, color)
	text("Always", 15, { TextColor3 = C.Dim, Parent = box })
	note(box, Menus.modText(lineage.Mods), C.Bone)
	text("Trait", 15, { TextColor3 = C.Dim, Parent = box })
	note(box, lineage.Trait.Text, C.Bone)
	text("Sign", 15, { TextColor3 = C.Dim, Parent = box })
	note(box, lineage.Sign, C.Bone)
	local art = card(left, lineage.Mark)
	text(lineage.Art.Name, 18, { FontFace = Ui.Strong, Parent = art })
	note(art, lineage.Art.Text, C.Bone)
	note(art, artFacts(lineage.Art))
	note(art, if table.find(char.Arts, lineage.Art.Id) then "Learned" else "Free to learn at level " .. lineage.Art.Level .. ", in Arts", C.Good)
	local right = column(476, 444, 9)
	heading(right, "Awakening: " .. lineage.Awakening.Name)
	note(right, "Deed: " .. lineage.Awakening.Deed, C.Bone)
	note(right, "Change: " .. lineage.Awakening.Change, C.Bone)
	note(right, "Awakenings open at rank Bound, in a later milestone.")
	text("What you chose", 18, { FontFace = Ui.Strong, Parent = right })
	for _, id in char.Boons do note(right, "<b>" .. Build.Boon[id].Name .. "</b>  " .. Build.Boon[id].Text, C.Good) end
	for _, id in char.Burdens do note(right, "<b>" .. Build.Burden[id].Name .. "</b>  " .. Build.Burden[id].Text, C.Blood) end
	if #char.Boons + #char.Burdens == 0 then note(right, "No boons and no burdens.") end
end

local ModNames = { stamina = "stamina", guard = "guard", weapon = "weapon damage", ability = "art damage", health = "health", chakra = "chakra", cooldown = "art cooldowns", taken = "damage taken", flow = "Flow gained", dashCd = "dash wait", chakraRegen = "chakra recovery", status = "effect length", xp = "experience", speed = "movement speed", parry = "s perfect block window", damage = "damage", leech = "of damage returned as health" }
function Menus.modText(mods): string
	local out = {}
	for key, value in mods do
		local sign = if value > 0 then "+" else ""
		table.insert(out, if key == "parry" then sign .. value .. ModNames.parry else sign .. math.round(value * 100) .. "% " .. (ModNames[key] or key))
	end
	return table.concat(out, ", ")
end

function Draw.Weapons(char)
	local list = column(0, 920, 9)
	heading(list, "Weapons")
	note(list, "Buy at the smith in the hamlet. You can change weapon at any time outside a swing.")
	for _, id in { "Fists", "Blade", "Spear", "Katana", "Great" } do
		local weapon = Weapons[id]
		local owned = table.find(char.Weapons, id)
		local total, time = 0, 0
		for _, step in weapon.Chain do
			total += step.Damage
			time += step.Windup + step.Recover
		end
		local box = card(list, if char.Weapon == id then C.Gold else nil)
		text(weapon.Name, 19, { FontFace = Ui.Strong, Parent = box })
		note(box, weapon.Style, C.Bone)
		note(box, string.format("%d strikes, %d damage in %.1fs   heavy %d   reach %d", #weapon.Chain, total, time, weapon.Heavy.Damage, weapon.Chain[1].Reach))
		if char.Weapon == id then
			note(box, "In your hands", C.Gold)
		elseif owned then
			Ui.button("Take it", { Parent = box }, function() Store.request("Weapon", id) end)
		else
			Ui.button("Buy for " .. weapon.Price .. " marks", { Size = UDim2.fromOffset(180, 34), TextTransparency = if char.Marks >= weapon.Price then 0 else 0.5, Parent = box }, function() Store.request("Buy", id) end)
		end
	end
end

function Draw.Settings(char)
	local list = column(0, 560, 9)
	heading(list, "Settings")
	for _, item in { { "Shake", "Camera shake" }, { "Numbers", "Damage numbers" }, { "Beat", "Beat ring while fighting" } } do
		local key = item[1]
		Ui.button(item[2] .. ":  " .. (if Store.Settings[key] then "on" else "off"), { Size = UDim2.fromOffset(300, 38), Parent = list }, function()
			Store.Settings[key] = not Store.Settings[key]
			Menus.redraw()
		end)
	end
	note(list, "Settings last until you leave. If your device asks for less motion, camera shake is always off.")
	heading(list, "Start over")
	note(list, "This deletes " .. char.Name .. " for good, with everything earned. Type the name to confirm.", C.Blood)
	local box = make("TextBox", { Size = UDim2.fromOffset(300, 38), BackgroundColor3 = C.Ink, TextColor3 = C.Bone, PlaceholderText = char.Name, Text = "", TextSize = 17, FontFace = Ui.Body, ClearTextOnFocus = false, Parent = list })
	Ui.button("Delete this character", { Size = UDim2.fromOffset(220, 36), Tone = C.Blood:Lerp(C.Ink, 0.4), Parent = list }, function()
		if Store.request("Retire", box.Text) then Menus.close() end
	end)
end

----------------------------------------------------------------------
function Menus.redraw()
	if not gui.Enabled or not Store.Char then return end
	local old = page:FindFirstChildOfClass("ScrollingFrame")
	local scroll = if old and old:GetAttribute("Tab") == tab then old.CanvasPosition else Vector2.zero
	Ui.clear(page)
	Draw[tab](Store.Char)
	local new = page:FindFirstChildOfClass("ScrollingFrame")
	if new then
		new:SetAttribute("Tab", tab)
		task.defer(function() new.CanvasPosition = scroll end)
	end
	for name, button in tabButtons do button.TextColor3 = if name == tab then C.Gold else C.Dim end
end

function Menus.open(name: string?, from: string?)
	if not Store.Char then return end
	if name == "Missions" then name = "Contracts" end
	tab, giver = if Draw[name] then name else tab, from
	gui.Enabled = true
	Controls.Blocked = true
	Vfx.sound("Click")
	Menus.redraw()
end
function Menus.close()
	gui.Enabled = false
	Controls.Blocked = false
	giver = nil
end

function Menus.start()
	gui = Ui.screen("Book", 5)
	gui.Enabled = false
	make("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Black, BackgroundTransparency = 0.45, Modal = true, Parent = gui }).Activated:Connect(Menus.close)
	local window = Ui.panel({ Size = UDim2.fromOffset(1160, 610), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Active = true, Parent = gui })
	local rail = make("Frame", { Size = UDim2.new(0, 176, 1, 0), BackgroundColor3 = C.Ink, BackgroundTransparency = 0.3, Parent = window }, { Ui.pad(16, 22), Ui.list(6) })
	for i, name in TABS do
		tabButtons[name] = make("TextButton", { Text = name, TextSize = 19, FontFace = Ui.Title, TextColor3 = C.Dim, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = i, Parent = rail })
		tabButtons[name].Activated:Connect(function()
			giver = nil
			Menus.open(name)
		end)
	end
	Ui.button("Close  [M]", { Size = UDim2.new(1, 0, 0, 36), LayoutOrder = 20, Parent = rail }, Menus.close)
	page = make("Frame", { Size = UDim2.new(1, -224, 1, -48), Position = UDim2.fromOffset(200, 24), Parent = window })
	Controls.Menu = function() if gui.Enabled then Menus.close() else Menus.open() end end
	Store.onChange(function() if Store.Char then Menus.redraw() else Menus.close() end end)
	require(Shared.Net).Push.OnClientEvent:Connect(function(kind, name, from)
		if kind == "Open" then Menus.open(name, from) elseif kind == "Died" then Menus.close() end
	end)
end

return Menus
