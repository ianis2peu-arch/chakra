-- Saving, tested against a pretend data store (real ones do not work in an unpublished place). Needs only a Luau runner with
-- readfile(path) and loadsrc(source, name). Checks: load, save, lock between two servers, crashed server, failed read.
local db, online, kicked = {}, {}, {}
local clock, down = 1000, false
local function copy(t) if type(t) ~= "table" then return t end local o = {} for k, v in t do o[k] = copy(v) end return o end
local guid = 0
local Players = {}
local services = {
	DataStoreService = { GetDataStore = function() return { UpdateAsync = function(_, k, fn)
		if down then error("down") end
		local new = fn(copy(db[k]))
		if new ~= nil then db[k] = copy(new) end
		return copy(new)
	end } end },
	HttpService = { GenerateGUID = function() guid += 1 return "server" .. guid end },
	Players = Players, RunService = { IsStudio = function() return false end },
}
game = { PlaceId = 1, GetService = function(_, n) return services[n] end, BindToClose = function() end }
task = { spawn = function() end, wait = function(s) clock += s or 0 end }
warn = function() end
os = { time = function() return math.floor(clock) end }
local function server() return loadsrc(readfile("src/server/DataService.luau"), "DataService")() end
local function player(id) local p p = { UserId = id, IsDescendantOf = function() return online[id] end, Kick = function() kicked[id] = true online[id] = false end } online[id] = true return p end

local a = server() a.start()
local p = player(1)
local profile = a.load(p)
assert(profile and not profile.Temporary and not profile.Character)
profile.Character = { Name = "Rowan", Level = 3 }
a.save(p, false)
assert(db.User_1.Character.Level == 3 and db.User_1.Lock, "saved and still locked")

local b = server() b.start()
db.User_1.Lock.At = clock + 1e6 -- server A is alive and keeps its lock
assert(b.load(player(1)) == nil and kicked[1], "a second server must not open a save in use")

a.save(p, true)
assert(db.User_1.Lock == nil, "leaving releases the lock")
local again = b.load(player(1))
assert(again.Character.Level == 3, "the next server gets the progress")

again.Character.Level = 9
a.save(p, false)
assert(db.User_1.Character.Level == 3, "a server that let go cannot write")

local c = server() c.start()
clock += 1000 -- server B crashed without releasing
assert(c.load(player(1)).Character.Level == 3, "an old lock is taken over")
b.save(p, false)
kicked[2], down = nil, true
assert(c.load(player(2)) == nil and kicked[2] and db.User_2 == nil, "a failed read never becomes an empty save")
print("saving: all checks passed")
