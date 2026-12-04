local Atlas=require(game.ReplicatedStorage.Clouds.Atlas)
local C=require(game.ReplicatedStorage.Clouds.Coordinates)
local S=require(script.Parent.Stonework)
local L=require(script.Parent.Landforms)
local Art=require(script.Parent.Scenery)
local Crossings=require(script.Parent.Crossings)
local Emerald=require(script.Parent.Emerald)
local Upper=require(script.Parent.UpperBiomes)
local High=require(script.Parent.HighCrossings)
local World={}
local biomes={forest=Emerald,valley=Upper.valley,sky=Upper.sky,mountain=Upper.mountain,summit=Upper.summit}

-- Park–Miller keeps the packaged landscape and a fresh Studio build in step.
local function landscapeRandom(seed)
	return {NextNumber=function(_,low,high)
		seed=(seed*16807)%2147483647
		return low+(high-low)*seed/2147483647
	end}
end
function World.build(parent,terrain)
	local root=Instance.new("Folder")
	root.Name,root.Parent="Beyond the Clouds",parent
	root:SetAttribute("LandscapeFormat",1)
	local sites={seats={},gems={},views={},moves={}}
	local systems={specialCrossing=function(m,a,b,kind,index) return High.build(m,a,b,kind,index,sites.moves) end}
	local function seat(seatPart,prompt)
		table.insert(sites.seats,{part=seatPart,prompt=prompt})
	end
	for i,trail in ipairs(Atlas.trails) do
		local rng=landscapeRandom(7783+i*311)
		local folder=S.model(root,trail.name)
		local frame=C.frame(i)
		local biome=assert(biomes[trail.kind],"Unknown biome "..trail.kind)
		local surface=if trail.kind=="mountain" then Enum.Material.Snow else Enum.Material.Grass
		if biome.water then biome.water(terrain,i) end
		for n,node in ipairs(trail.stops) do
			local center=C.at(i,n)
			L.island(terrain,center,21,20,if i<=2 then 29 else 19+n*2,surface,17*i+n)
			-- A flush fieldstone identifies the precise checkpoint under its marker.
			S.disc(folder,"Waystone",center+Vector3.yAxis*0.12,5,5,0.44,S.rock,Enum.Material.Cobblestone,true,n)
			Art.marker(folder,C.at(i,n,-5.5,0,0),node[1],-frame.LookVector)
			if n%2==1 then Art.bench(folder,C.at(i,n,7,0,-4),frame.RightVector,seat) end
			if n>1 then Crossings.build(folder,C.at(i,n-1),center,trail.crossings[n-1],systems,i) end
		end
		-- A narrow side spur puts the last crystal and the journal view off the main path.
		local v=trail.view
		local vp=C.at(i,v.stop,v.side,0,v.along)
		L.island(terrain,vp,12,13,16,surface,91+i)
		Crossings.bridge(folder,C.at(i,v.stop,v.side>0 and 8 or -8,0,1),vp,false)
		Art.bench(folder,vp+frame.LookVector*5,frame.RightVector*(v.side>0 and 1 or -1),seat)
		local post=Art.anchor(folder,"View • "..v.name,vp+Vector3.yAxis*2)
		post:SetAttribute("ScenicTrail",i)
		local token=S.disc(folder,"Brass survey disc",vp+Vector3.yAxis*0.34,4,4,0.45,S.gold,Enum.Material.Metal,true,0)
		sites.views[i]={part=post,prompt=S.prompt(post,"Record view",v.name),disc=token}
		for j,g in ipairs(trail.gems) do
			local p=C.at(i,g[1],g[2],0.1,g[3])
			if math.abs(g[2])>17 then L.island(terrain,p-Vector3.yAxis*0.3,6,7,9,surface,134+j) end
			local m=Art.crystal(folder,p,1.9,Color3.fromRGB(151,219,202),"Memory crystal")
			local key=Atlas.key(i,j)
			m:SetAttribute("GemId",key)
			m:SetAttribute("ScenicTrail",i)
			m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
			m:AddTag("JournalCrystal")
			sites.gems[key]={part=m.PrimaryPart,prompt=S.prompt(m.PrimaryPart,"Collect","Memory crystal"),trail=i}
		end
		biome.dress(folder,terrain,i,rng)
		if i>1 then
			local prev=Atlas.trails[i-1]
			local p=C.at(i-1,#prev.stops)
			local q=C.at(i,1)
			local dir=Vector3.new(q.X-p.X,0,q.Z-p.Z).Unit
			Crossings.bridge(folder,p+dir*8,q-dir*8,true)
		end
		task.wait()
	end
	local spawn=Instance.new("SpawnLocation")
	spawn.Name,spawn.Size,spawn.CFrame="Fernwood arrival",Vector3.new(7,0.4,7),CFrame.new(C.at(1,1,0,-0.27,0))
	spawn.Transparency,spawn.Anchored,spawn.CanCollide,spawn.Neutral,spawn.Duration=1,true,true,true,0
	spawn.Parent=root
	return sites
end
function World.bind(root)
	local sites={seats={},gems={},views={},moves={}}
	for _,o in root:GetDescendants() do
		if o:IsA("Seat") then
			table.insert(sites.seats,{part=o,prompt=o:FindFirstChildOfClass("ProximityPrompt")})
		elseif o:IsA("Model") and o:GetAttribute("GemId") then
			local part=o.PrimaryPart
			sites.gems[o:GetAttribute("GemId")]={part=part,prompt=part:FindFirstChildOfClass("ProximityPrompt"),trail=o:GetAttribute("ScenicTrail")}
		elseif o:IsA("BasePart") and o:GetAttribute("ScenicTrail") then
			sites.views[o:GetAttribute("ScenicTrail")]={part=o,prompt=o:FindFirstChildOfClass("ProximityPrompt")}
		elseif o:IsA("BasePart") and o:GetAttribute("Mooring") then
			o:SetNetworkOwner(nil); table.insert(sites.moves,High.describe(o))
		elseif o:IsA("Sound") then o:Play() end
	end
	table.sort(sites.moves,function(a,b) return a.phase<b.phase end)
	return sites
end
function World.open(parent,terrain)
	local snapshot=parent:FindFirstChild("Beyond the Clouds")
	if snapshot and snapshot:GetAttribute("LandscapeFormat")==1 then
		local params=RaycastParams.new()
		params.FilterType,params.FilterDescendantsInstances,params.IgnoreWater=Enum.RaycastFilterType.Include,{terrain},true
		local ready=true
		for i,trail in ipairs(Atlas.trails) do
			for j in ipairs(trail.stops) do
				local pt=C.at(i,j)
				local hit=parent:Raycast(pt+Vector3.yAxis*8,-Vector3.yAxis*16,params)
				if not hit or math.abs(hit.Position.Y-pt.Y)>5 then ready=false; break end
			end
			if not ready then break end
		end
		if ready then return World.bind(snapshot) end
		snapshot:Destroy()
	end
	return World.build(parent,terrain)
end
return World
