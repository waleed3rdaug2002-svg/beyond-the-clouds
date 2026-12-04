-- Sample actual collider cross sections along each route. Edges in the search
-- graph obey the walking-speed single-jump parabola from the game's config.
-- Dynamic crossings separately have to dock within boarding distance at both ends.
return function(r,world,atlas,coords,readCell,moves,animate)
	local V=r.Vector3
	local walkable={["Waystone"]=true,["Adzed plank"]=true,["Weathered base"]=true,["Moss shelf"]=true,
		["Glacier plate"]=true,["Windthrown cedar"]=true,["Limestone ledge"]=true}
	local bins={}
	for _,p in world:GetDescendants() do
		if not p:IsA("Part") or not p.CanCollide or not walkable[p.Name] then continue end
		local cf=p.CFrame
		local half=p.Size/2
		local dx=math.abs(cf.RightVector.X)*half.X+math.abs(cf.UpVector.X)*half.Y+math.abs(cf.LookVector.X)*half.Z
		local dz=math.abs(cf.RightVector.Z)*half.X+math.abs(cf.UpVector.Z)*half.Y+math.abs(cf.LookVector.Z)*half.Z
		local item={cf=cf,h=half,dir=cf:VectorToObjectSpace(-V.yAxis),shape=p.Shape.Name}
		for x=math.floor((cf.Position.X-dx)/10),math.floor((cf.Position.X+dx)/10) do
			for z=math.floor((cf.Position.Z-dz)/10),math.floor((cf.Position.Z+dz)/10) do
				local k=x*10000+z
				if not bins[k] then bins[k]={} end
				table.insert(bins[k],item)
			end
		end
	end
	local function slab(origin,direction,radius,lo,hi)
		if math.abs(direction)<0.00001 then
			if math.abs(origin)>radius then return 1,0 end
			return lo,hi
		end
		local a,b=(-radius-origin)/direction,(radius-origin)/direction
		return math.max(lo,math.min(a,b)),math.min(hi,math.max(a,b))
	end
	local function hit(item,ray)
		local h=item.h
		local o=item.cf:PointToObjectSpace(ray)/h
		local d=item.dir/h
		local lo,hi=0,14
		if item.shape~="Ball" then lo,hi=slab(o.X,d.X,1,lo,hi) end
		if item.shape=="Block" then
			lo,hi=slab(o.Y,d.Y,1,lo,hi)
			lo,hi=slab(o.Z,d.Z,1,lo,hi)
		else
			if item.shape=="Cylinder" then o=V.new(0,o.Y,o.Z); d=V.new(0,d.Y,d.Z) end
			local aa,bb,cc=d:Dot(d),2*d:Dot(o),o:Dot(o)-1
			if aa<1e-9 then if cc>0 then return end
			else
				local disc=bb*bb-4*aa*cc
				if disc<0 then return end
				local root=math.sqrt(disc)
				lo,hi=math.max(lo,(-bb-root)/(2*aa)),math.min(hi,(-bb+root)/(2*aa))
			end
		end
		if lo<=hi then return ray.Y-lo end
	end
	local function landing(p)
		local ray=p+V.yAxis*7
		local top=-math.huge
		local candidates=bins[math.floor(p.X/10)*10000+math.floor(p.Z/10)] or {}
		for _,item in candidates do
			local y=hit(item,ray)
			if y then top=math.max(top,y) end
		end
		for y=math.floor(ray.Y/4),math.floor((p.Y-6)/4),-1 do
			local cell=readCell(math.floor(p.X/4),y,math.floor(p.Z/4))
			if cell and cell[1].Name~="Water" and cell[2]>0.25 then
				top=math.max(top,(y+cell[2])*4); break
			end
		end
		if math.abs(top-p.Y)<=6.5 then return V.new(p.X,top,p.Z) end
	end
	local function connected(a,b,name)
		local dir=b-a
		local side=V.new(dir.X,0,dir.Z).Unit:Cross(V.yAxis)
		local steps=math.ceil(dir.Magnitude/1.8)
		local found={}
		for j=0,steps do
			local nodes={}
			for lane=-2,2 do
				local p=landing(a:Lerp(b,j/steps)+side*lane*1.55)
				if not p then continue end
				if j==0 then table.insert(nodes,p); continue end
				local reachable=false
				for k=math.max(1,j-7),j do
					for _,prev in found[k] do
						local d=p-prev
						local disc=atlas.jump^2-2*atlas.gravity*d.Y
						local range=if disc>=0 then atlas.walk*(atlas.jump+math.sqrt(disc))/atlas.gravity-0.55 else 0
						if math.sqrt(d.X^2+d.Z^2)<=range then reachable=true; break end
					end
					if reachable then break end
				end
				if reachable then table.insert(nodes,p) end
			end
			found[j+1]=nodes
		end
		assert(#found[#found]>0,"No walk/single-jump line through "..name)
	end
	local static,moving=0,0
	for i,trail in ipairs(atlas.trails) do
		for n,kind in ipairs(trail.crossings) do
			local a,b=coords.at(i,n),coords.at(i,n+1)
			if kind=="ferry" or kind=="swing" then
				moving+=1; local m=assert(moves[moving])
				local d=b-a; local f=V.new(d.X,0,d.Z).Unit
				local w=if m.swing then 0.56 else 0.43
				for _,sign in {-1,1} do
					animate({m},(sign*math.pi/2-m.phase)/w)
					local goal=if sign<0 then a+f*9 else b-f*9
					assert((m.pos.Position-goal).Magnitude<7.5,trail.name.." mover does not dock")
				end
			else connected(a,b,trail.name.." / "..kind); static+=1 end
		end
		if i>1 then
			connected(coords.at(i-1,#atlas.trails[i-1].stops),coords.at(i,1),"trail link "..i); static+=1
		end
	end
	print(string.format("PASS | %d static route segments under a single-jump model; both docks on %d physical movers",static,moving))
end
