-- Studio command bar: pulls the scripts of one commit or branch from GitHub into this place. Needs a public repository.
-- For local work without GitHub, use Rojo with game/default.project.json instead.
local REF = "main"
local Http = game:GetService("HttpService")
local REPO = "ianis2peu-arch/chakra"
local tree = Http:JSONDecode(Http:GetAsync(`https://api.github.com/repos/{REPO}/git/trees/{REF}?recursive=1`)).tree
local roots = {
	shared = { game.ReplicatedStorage, "Shared" },
	server = { game.ServerScriptService, "Server" },
	tests = { game.ServerStorage, "Tests" },
	client = { game.StarterPlayer.StarterPlayerScripts, "Client" },
}
local files = {}
for _, item in tree do
	local path = item.path:match("^game/src/(.+%.luau)$")
	if path then table.insert(files, path) end
end
local source, left = {}, #files
for _, path in files do
	task.spawn(function()
		source[path] = Http:GetAsync(`https://raw.githubusercontent.com/{REPO}/{REF}/game/src/{path}`)
		left -= 1
	end)
end
while left > 0 do task.wait() end
for _, root in roots do
	local old = root[1]:FindFirstChild(root[2])
	if old then old:Destroy() end
end
table.sort(files, function(a, b) -- entry scripts first, because the others live inside them
	local ia, ib = a:find("/init%.") ~= nil, b:find("/init%.") ~= nil
	if ia ~= ib then return ia end
	return a < b
end)
local function make(class, name, parent, text)
	local s = Instance.new(class)
	s.Name = name
	if text then s.Source = text end
	s.Parent = parent
	return s
end
for _, path in files do
	local parts = path:split("/")
	local file = table.remove(parts)
	if #parts == 0 then
		local chars = game.StarterPlayer.StarterCharacterScripts
		if chars:FindFirstChild("Health") then chars.Health:Destroy() end
		make("Script", "Health", chars, source[path])
		continue
	end
	local class = if file:find("%.server%.luau$") then "Script" elseif file:find("%.client%.luau$") then "LocalScript" else "ModuleScript"
	local name = file:gsub("%.server%.luau$", ""):gsub("%.client%.luau$", ""):gsub("%.luau$", "")
	local root = roots[parts[1]]
	if name == "init" then
		make(class, root[2], root[1], source[path])
		continue
	end
	local parent = root[1]:FindFirstChild(root[2]) or make("Folder", root[2], root[1])
	for i = 2, #parts do parent = parent:FindFirstChild(parts[i]) or make("Folder", parts[i], parent) end
	make(class, name, parent, source[path])
end
print("[Chakra] Synced " .. #files .. " scripts from " .. REF)
return #files
