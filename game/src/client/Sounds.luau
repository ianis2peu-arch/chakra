-- One place for every sound. Ids are from the licensed libraries on Roblox (Pro Sound Effects and APM), free in any experience.
-- A name is a list of layers; a layer is a list of takes. Takes change every time and pitch moves a little, so nothing repeats.
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Sounds = {}
local LOCAL = "rbxasset://sounds/"
local SWISH = { 9126012986, 9126013302, 9126013477, 9126013382, 9126014020 }
local ROCK = { 9118608146, 9118588165, 9118587493 }
local WET = { 9125703168, 9125702803, 9125702439, 9125703162 }
-- each layer: takes, volume, pitch, delay
local Bank: { [string]: { any } } = {
	Swing = { { SWISH, 0.4, 1.05 } },
	Steel = { { SWISH, 0.35, 0.95 }, { { 9119749263 }, 0.16, 1.15 } },
	SwingHeavy = { { SWISH, 0.6, 0.62 }, { { 9120723767 }, 0.25, 1.5 } },
	Hit = { { { LOCAL .. "collide.wav" }, 0.5, 0.9 }, { ROCK, 0.35, 0.75 } },
	Cut = { { { 9113834018, 9113644423 }, 0.35, 1.25 }, { WET, 0.35, 1.1 }, { { LOCAL .. "collide.wav" }, 0.25, 1.1 } },
	Heavy = { { ROCK, 0.7, 0.6 }, { { 9114362625, 9114362918 }, 0.7, 1.25 }, { WET, 0.3, 0.8 } },
	Block = { { { 9120888261, 9120888161 }, 0.45, 1.15 }, { { LOCAL .. "unsheath.wav" }, 0.2, 1 } },
	Parry = { { { 9119749145 }, 0.75, 1.3 }, { { 9116684884 }, 0.45, 1.5 }, { { 1837830050 }, 0.35, 1.4 } },
	Break = { { ROCK, 0.9, 0.8 }, { { 9118690959 }, 0.5, 1.2 }, { { 9125484367 }, 0.6, 1.2 } },
	Dash = { { SWISH, 0.35, 0.72 }, { { LOCAL .. "swoosh.wav" }, 0.2, 0.9 } },
	Feint = { { SWISH, 0.25, 1.4 } },
	Art = { { SWISH, 0.4, 0.55 }, { { 9120723767 }, 0.35, 1.3 } },
	Flame = { { { 9114362625, 9114361853 }, 0.55, 1.35 }, { { 9120723767 }, 0.35, 1.6 } },
	Tide = { { WET, 0.8, 0.6 }, { { 9120723767 }, 0.3, 1.1 } },
	Gale = { { { 9120723767 }, 0.6, 1.4 }, { SWISH, 0.4, 0.7 } },
	Stone = { { ROCK, 0.9, 0.55 }, { { 9118690959 }, 0.5, 0.9 } },
	Storm = { { { 9114277757, 9114277402, 9114277338 }, 0.45, 1 }, { { 9114362918 }, 0.4, 1.5 } },
	Nature = { { { 9113644423, 9113834018 }, 0.5, 0.6 }, { ROCK, 0.35, 0.9 } },
	Charge = { { { 9119749145 }, 0.3, 0.45 }, { { 1837830050 }, 0.4, 0.7 } },
	Finisher = { { { 9125484367 }, 1, 1 }, { { 1837830050 }, 0.9, 1 }, { ROCK, 0.7, 0.5 } },
	Bell = { { { 9114352428 }, 0.9, 0.8 } },
	Warn = { { { 9119749145 }, 0.22, 0.8 } },
	Click = { { { LOCAL .. "clickfast.wav" }, 0.22, 1 } },
	Gain = { { { LOCAL .. "electronicpingshort.wav" }, 0.2, 0.8 }, { { 9119749145 }, 0.15, 1.6 } },
	Rank = { { { 9114352428 }, 0.6, 1.3 }, { { 9125484367 }, 0.7, 1 } },
}
local Loops = { Air = { 9125351530, 0.16 }, Fight = { 1841476670, 0.22 }, Boss = { 9044584220, 0.34 } }

local function group(name: string, volume: number): SoundGroup
	local g = Instance.new("SoundGroup")
	g.Name, g.Volume, g.Parent = name, volume, SoundService
	return g
end
local world, interface, music = group("World", 1), group("Interface", 0.8), group("Music", 1)
local last: { [any]: number } = {}
local playing = 0

local function id(take: any): string return if typeof(take) == "number" then "rbxassetid://" .. take else take end

function Sounds.play(name: string, at: (BasePart | Vector3)?, pitch: number?)
	if playing > 40 then return end -- a crowd of hits is mud, not power
	local parent: Instance, holder = SoundService, nil
	if typeof(at) == "Vector3" then
		holder = Instance.new("Attachment")
		holder.WorldPosition = at
		holder.Parent = workspace.Terrain
		parent = holder
		Debris:AddItem(holder, 9)
	elseif at then
		parent = at :: BasePart
	end
	for _, layer in Bank[name] do
		local takes = layer[1]
		local i = math.random(#takes)
		if #takes > 1 and i == last[takes] then i = i % #takes + 1 end
		last[takes] = i
		local s = Instance.new("Sound")
		s.SoundId, s.Volume, s.PlaybackSpeed = id(takes[i]), layer[2] * (0.92 + math.random() * 0.16), layer[3] * (pitch or 1) * (0.95 + math.random() * 0.1)
		s.RollOffMaxDistance, s.RollOffMinDistance, s.RollOffMode = 170, 12, Enum.RollOffMode.InverseTapered
		s.SoundGroup = if at then world else interface
		s.Parent = parent
		playing += 1
		s.Destroying:Once(function() playing -= 1 end)
		s:Play()
		Debris:AddItem(s, 6)
	end
end

-- Everything else steps back, so one sound can be the only one.
function Sounds.duck(time: number)
	world.Volume = 0.35
	music.Volume = 0.3
	task.delay(time, function()
		TweenService:Create(world, TweenInfo.new(0.5), { Volume = 1 }):Play()
		TweenService:Create(music, TweenInfo.new(0.8), { Volume = 1 }):Play()
	end)
end

local loops = {}
local now
-- "Air", "Fight" or "Boss". The old one fades out while the new one fades in.
function Sounds.mood(name: string)
	if now == name then return end
	now = name
	for key, data in Loops do
		local s = loops[key]
		if not s then
			s = Instance.new("Sound")
			s.Name, s.SoundId, s.Looped, s.Volume, s.SoundGroup, s.Parent = key, id(data[1]), true, 0, music, SoundService
			loops[key] = s
		end
		local on = key == name or key == "Air"
		if on and not s.Playing then s:Play() end
		local fade = TweenService:Create(s, TweenInfo.new(if on then 1.2 else 3), { Volume = if key == name then data[2] elseif on then data[2] * 0.4 else 0 })
		fade:Play()
		if not on then fade.Completed:Once(function(state) if state == Enum.PlaybackState.Completed and now ~= key then s:Stop() end end) end
	end
end

return Sounds
