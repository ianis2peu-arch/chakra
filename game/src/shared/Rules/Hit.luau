-- Hit shapes as plain math on positions. No physics queries: with about 100 fighters in a server a loop is cheaper,
-- and the result does not depend on animation or on parts the client could move.
local Hit = {}

-- Box in front of `from`: `reach` long, `width` wide.
function Hit.inBox(from: CFrame, to: Vector3, reach: number, width: number, radius: number): boolean
	local p = from:PointToObjectSpace(to)
	return -p.Z >= -radius and -p.Z <= reach + radius and math.abs(p.X) <= width / 2 + radius and math.abs(p.Y) <= 9 + radius
end

function Hit.inCircle(center: Vector3, to: Vector3, radius: number, bodyRadius: number): boolean
	local d = to - center
	return math.abs(d.Y) <= 14 and d.X * d.X + d.Z * d.Z <= (radius + bodyRadius) ^ 2
end

-- Distance from a point to the segment a-b, for projectiles and dashes that move far in one step.
function Hit.segmentDistance(a: Vector3, b: Vector3, p: Vector3): number
	local ab = b - a
	local len = ab:Dot(ab)
	local t = if len > 0 then math.clamp((p - a):Dot(ab) / len, 0, 1) else 0
	return (a + ab * t - p).Magnitude
end

-- True if `attacker` stands behind `target`.
function Hit.isBehind(target: CFrame, attacker: Vector3, backDot: number): boolean
	local d = (attacker - target.Position) * Vector3.new(1, 0, 1)
	return d.Magnitude > 0.1 and target.LookVector:Dot(d.Unit) < backDot
end

return Hit
