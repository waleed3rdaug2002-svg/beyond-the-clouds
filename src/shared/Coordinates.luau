local Atlas = require(script.Parent.Atlas)
local Coordinates = {}
local start = Vector3.new(0, 52, 120)
local frames = {}
for i, trail in ipairs(Atlas.trails) do
	local frame = CFrame.new(start) * CFrame.Angles(0, math.rad(trail.heading), 0)
	frames[i] = frame
	local last = trail.stops[#trail.stops]
	start = frame:PointToWorldSpace(Vector3.new(last[2], last[3] + 4, -last[4] - 37))
end
function Coordinates.point(i, x, h, s)
	return frames[i]:PointToWorldSpace(Vector3.new(x, h, -s))
end
function Coordinates.at(i, stop, x, h, s)
	local node = Atlas.trails[i].stops[stop]
	return Coordinates.point(i, node[2] + (x or 0), node[3] + (h or 0), node[4] + (s or 0))
end
function Coordinates.spawn(i, stop)
	local p = Coordinates.at(i, stop, 0, 4, 0)
	local nextNode = Atlas.trails[i].stops[stop + 1]
	local look = if nextNode then Coordinates.at(i, stop + 1) - p else frames[i].LookVector
	return CFrame.lookAt(p, p + Vector3.new(look.X, 0, look.Z))
end
function Coordinates.frame(i)
	return frames[i]
end
local segments={}
for i,t in Atlas.trails do
	for n=1,#t.stops-1 do
		local a,b=Coordinates.at(i,n),Coordinates.at(i,n+1)
		local d=b-a
		table.insert(segments,{trail=i,a=a,d=d,lengthSquared=d:Dot(d)})
	end
end
function Coordinates.nearestTrail(p)
	local closest,distance=nil,math.huge
	for _,s in segments do
		local fraction=math.clamp((p-s.a):Dot(s.d)/s.lengthSquared,0,1)
		local gap=(p-(s.a+s.d*fraction)).Magnitude
		if gap<distance then closest,distance=s.trail,gap end
	end
	return closest,distance
end
return Coordinates
