-- The five remotes, in one place. The server makes them; clients wait for them.
--   Act      client -> server   combat input: "Light", "Heavy", "Block", "Dash", "Art", "Sprint"
--   Request  client -> server   menu actions that need an answer
--   State    server -> client   the player's own saved character, after a change
--   Fx       server -> clients  cosmetic, may be dropped
--   Push     server -> client   must arrive: impulses, toasts, boss bar
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Classes = { Act = "RemoteEvent", Request = "RemoteFunction", State = "RemoteEvent", Fx = "UnreliableRemoteEvent", Push = "RemoteEvent" }
local Net = {}

if RunService:IsServer() then
	local folder = Instance.new("Folder")
	folder.Name = "Remotes"
	for name, class in Classes do
		local remote = Instance.new(class)
		remote.Name = name
		remote.Parent = folder
		Net[name] = remote
	end
	folder.Parent = ReplicatedStorage
else
	local folder = ReplicatedStorage:WaitForChild("Remotes")
	for name in Classes do Net[name] = folder:WaitForChild(name) end
end

return Net
