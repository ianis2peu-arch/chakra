-- The last state the server sent, and who wants to know when it changes. Read-only by habit: only the server decides.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Net = require(ReplicatedStorage.Shared.Net)

local Store = { Char = nil :: any, Extra = {} :: any, Ready = false, Settings = { Shake = true, Numbers = true, Beat = true } }
local listeners = {}

function Store.onChange(fn: () -> ())
	table.insert(listeners, fn)
	if Store.Ready then fn() end
end

-- Asks the server. Returns ok and a message for the player.
function Store.request(name: string, ...): (boolean, string?)
	local sent, ok, why = pcall(function(...) return Net.Request:InvokeServer(name, ...) end, ...)
	if not sent then return false, "The server did not answer" end
	if not ok and why and Store.Toast then Store.Toast(why, "Bad") end
	return ok, why
end

function Store.start()
	Net.State.OnClientEvent:Connect(function(char, extra)
		Store.Char, Store.Extra, Store.Ready = char, extra, true
		for _, fn in listeners do fn() end
	end)
	task.spawn(function() -- the first push can be sent before this script listens
		while not Store.Ready do
			pcall(function() Net.Request:InvokeServer("Hello") end)
			task.wait(1)
		end
	end)
end

return Store
