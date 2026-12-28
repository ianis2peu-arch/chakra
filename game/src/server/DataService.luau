-- Player saves: one key per player, one table inside, with a session lock so two servers never both write it.
-- Rules: a save that did not load is never written; every write checks that this server still holds the lock.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local DataService = {}

local LOCK_TIME = 180 -- a lock this old belongs to a crashed server
local AUTOSAVE = 60
local SESSION = HttpService:GenerateGUID(false)

local profiles: { [Player]: any } = {}
local store -- nil in an unpublished place

local function key(player) return "User_" .. player.UserId end

local function retry(tries: number, fn): (boolean, any)
	local ok, result
	for i = 1, tries do
		ok, result = pcall(fn)
		if ok then return true, result end
		if i < tries then task.wait(2 ^ i * 0.5 + math.random() * 0.5) end
	end
	return false, result
end

function DataService.start()
	local ok, result = pcall(function() return DataStoreService:GetDataStore("Chakra_v1") end)
	store = if ok and game.PlaceId ~= 0 then result else nil
	if not store then warn("[Chakra] This place is not published, so progress is kept only until the server stops.") end

	task.spawn(function()
		while true do
			task.wait(AUTOSAVE)
			for player in profiles do task.spawn(DataService.save, player, false) end
		end
	end)
	game:BindToClose(function()
		local left = 0
		for player in profiles do
			left += 1
			task.spawn(function()
				DataService.save(player, true)
				left -= 1
			end)
		end
		while left > 0 do task.wait() end
	end)
end

-- Returns the profile, or nil when the player was sent away because the save could not be read safely.
function DataService.load(player: Player): any
	local profile = { Version = 1, Character = nil }
	if store then
		local busy = false
		local ok, result
		for attempt = 1, 6 do
			busy = false
			ok, result = retry(3, function()
				return store:UpdateAsync(key(player), function(old)
					local save = old or { Version = 1 }
					local lock = save.Lock
					if lock and lock.Id ~= SESSION and os.time() - lock.At < LOCK_TIME then
						busy = true
						return nil -- cancels the write
					end
					busy = false
					save.Lock = { Id = SESSION, At = os.time() }
					return save, { player.UserId }
				end)
			end)
			if not (ok and busy) or not player:IsDescendantOf(Players) then break end
			task.wait(5) -- the last server is still saving
		end
		if ok and not busy and result then
			profile = result
		elseif RunService:IsStudio() and not busy then
			warn("[Chakra] Data stores are off in Studio (Game Settings > Security). Progress is not saved.")
			profile.Temporary = true
		else
			player:Kick("Your progress could not be opened safely. Please rejoin in a minute.")
			return nil
		end
	else
		profile.Temporary = true
	end
	if not player:IsDescendantOf(Players) then
		profiles[player] = profile
		DataService.save(player, true) -- release the lock
		return nil
	end
	profiles[player] = profile
	return profile
end

function DataService.get(player: Player): any return profiles[player] end

-- The save function drops `Temporary` profiles, and gives up when another server took the lock.
function DataService.save(player: Player, release: boolean)
	local profile = profiles[player]
	if release then profiles[player] = nil end
	if not profile or profile.Temporary or not store then return end
	local ok, err = retry(3, function()
		store:UpdateAsync(key(player), function(old)
			if old and old.Lock and old.Lock.Id ~= SESSION then return nil end
			profile.Lock = if release then nil else { Id = SESSION, At = os.time() }
			return profile, { player.UserId }
		end)
	end)
	if not ok then warn("[Chakra] Save failed for " .. player.UserId .. ": " .. tostring(err)) end
end

return DataService
