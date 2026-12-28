-- Token bucket for each player: short bursts pass, sustained spam does not.
local Players = game:GetService("Players")

return function(perSecond: number, burst: number): (player: Player) -> boolean
	local buckets: { [Player]: { left: number, at: number } } = {}
	Players.PlayerRemoving:Connect(function(player) buckets[player] = nil end)
	return function(player)
		local now = os.clock()
		local bucket = buckets[player]
		if not bucket then
			bucket = { left = burst, at = now }
			buckets[player] = bucket
		end
		bucket.left = math.min(burst, bucket.left + (now - bucket.at) * perSecond)
		bucket.at = now
		if bucket.left < 1 then return false end
		bucket.left -= 1
		return true
	end
end
