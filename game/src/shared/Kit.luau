-- Clones the 3D pieces of the game. The server builds each piece once into ReplicatedStorage.Kit (server/KitLoader);
-- after that both sides clone from there. Every mesh carries Centre (its place in the piece), and maybe Limb and Channel.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Kit = {}

function Kit.get(name: string): Instance
	return ReplicatedStorage:WaitForChild("Kit"):WaitForChild(name, 30) or error("no kit piece " .. name)
end

-- Clones all meshes of a piece. `at` is where the zero point of the piece goes.
function Kit.put(name: string, at: CFrame, scale: number, parent: Instance): { MeshPart }
	local out = {}
	for _, template in Kit.get(name):GetChildren() do
		local p = template:Clone() :: MeshPart
		if scale ~= 1 then p.Size *= scale end
		p.CFrame = at * CFrame.new(p:GetAttribute("Centre") * scale)
		p.Parent = parent
		table.insert(out, p)
	end
	return out
end

return Kit
