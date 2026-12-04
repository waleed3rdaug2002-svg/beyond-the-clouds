-- Sculpts overlapping four-stud voxel ellipsoids. A flattened core gives each
-- landing a predictable walkable top. The perimeter, strata and underside vary.
local Landforms = {}
local air, water = Enum.Material.Air, Enum.Material.Water
function Landforms.island(terrain, top, rx, rz, depth, surface, seed, peak)
	local margin = 1.22
	local relief = peak or 0
	local lo = top - Vector3.new(rx * margin + 4, depth + 6, rz * margin + 4)
	local hi = top + Vector3.new(rx * margin + 4, relief + 6, rz * margin + 4)
	local region = Region3.new(lo, hi):ExpandToGrid(4)
	local materials, occupancy = terrain:ReadVoxels(region, 4)
	local origin = region.CFrame.Position - region.Size/2 + Vector3.new(2, 2, 2)
	for ix, column in ipairs(materials) do
		local x = (origin.X + (ix-1)*4 - top.X)/rx
		for iz = 1, #column[1] do
			local z = (origin.Z + (iz-1)*4 - top.Z)/rz
			local edge = 1 + 0.15*math.noise(x*2.7 + seed, z*2.7, 0.31) + 0.065*math.sin(math.atan2(z,x)*5 + seed)
			local radius = math.sqrt(x*x + z*z)/edge
			if radius < 1.06 then
				local shoulder = math.max(0, (radius-0.53)/0.47)
				local topY = top.Y - shoulder^1.5 * math.min(depth*0.37, 9)
					+ relief * (1-math.min(radius,1))^1.08 * (1 + 0.34*math.noise(x*6, z*6, seed))
				local bottom = top.Y - depth * math.max(0, 1-radius^1.45)^0.66
				for iy, row in ipairs(column) do
					local y = origin.Y + (iy-1)*4
					local fill = math.clamp(math.min(topY-y+2, y-bottom+2, (1.05-radius)*math.min(rx,rz)+1)/4, 0, 1)
					if fill > 0 and (row[iz] == air or row[iz] == water or fill >= occupancy[ix][iy][iz]) then
						occupancy[ix][iy][iz] = fill
						row[iz] = if y >= topY-4 and radius < 0.94 and (relief<40 or topY>top.Y+relief*0.49) then surface
							elseif y < top.Y-depth*0.48 then Enum.Material.Slate else Enum.Material.Rock
					end
				end
			end
		end
	end
	terrain:WriteVoxels(region, 4, materials, occupancy)
end
function Landforms.pool(terrain, center, width, length, depth, frame)
	local rx,rz=width/2,length/2
	local extent=Vector3.new(math.abs(frame.RightVector.X)*rx+math.abs(frame.LookVector.X)*rz+5,0,
		math.abs(frame.RightVector.Z)*rx+math.abs(frame.LookVector.Z)*rz+5)
	local region=Region3.new(center-extent-Vector3.yAxis*(depth+6),center+extent+Vector3.yAxis*5):ExpandToGrid(4)
	local mats,oc=terrain:ReadVoxels(region,4)
	local origin=region.CFrame.Position-region.Size/2+Vector3.new(2,2,2)
	for ix,col in ipairs(mats) do
		for iz=1,#col[1] do
			local d=frame:VectorToObjectSpace(origin+Vector3.new((ix-1)*4,0,(iz-1)*4)-center)
			local r=math.sqrt((d.X/rx)^2+(d.Z/rz)^2)
			if r<1 then
				local bed=center.Y-depth*(1-r*r)
				for iy,row in ipairs(col) do
					local y=origin.Y+(iy-1)*4
					local material=if y<bed then Enum.Material.Sand else water
					local existing=row[iz]
					if y<center.Y+2 and (existing==air or (material==water and (existing==water or existing==Enum.Material.Sand))) then
						row[iz]=material
						oc[ix][iy][iz]=math.clamp((center.Y-y+2)/4,0,1)
					end
				end
			end
		end
	end
	terrain:WriteVoxels(region,4,mats,oc)
end
return Landforms
