-- Run with Lune against an actual Rojo build. The terrain adapter preserves voxel
-- overlaps; engine physics, rendering and network scheduling still need Studio.
local fs=require("@lune/fs")
local r=require("@lune/roblox")
local luau=require("@lune/luau")
local args=require("@lune/process").args
local game=r.deserializePlace(fs.readFile(assert(args[1],"Pass a built .rbxl or .rbxlx")))
local ws=game:GetService("Workspace")
local rs=game:GetService("ReplicatedStorage")
local lib=game:GetService("ServerStorage").Landscape
local server=game:GetService("ServerScriptService").Expedition
local cells={}
local materialsWritten={}
local air=r.Enum.Material.Air
local terrainFile=require("../tools/TerrainFile")
local key=terrainFile.key
local function bounds(region)
	local low=(region.CFrame.Position-region.Size/2)/4
	return math.round(low.X),math.round(low.Y),math.round(low.Z),region.Size/4
end
r.implementMethod("Terrain","ReadVoxels",function(_,region,res)
	assert(res==4)
	local x,y,z,size=bounds(region)
	local mats,occ={},{}
	for i=1,size.X do
		mats[i],occ[i]={},{}
		for j=1,size.Y do
			local m,o=table.create(size.Z,air),table.create(size.Z,0)
			for k=1,size.Z do
				local cell=cells[key(x+i-1,y+j-1,z+k-1)]
				if cell then m[k],o[k]=cell[1],cell[2] end
			end
			mats[i][j],occ[i][j]=m,o
		end
	end
	return mats,occ
end)
r.implementMethod("Terrain","WriteVoxels",function(_,region,res,mat,occ)
	assert(res==4)
	local x,y,z=bounds(region)
	for i,col in ipairs(mat) do for j,row in ipairs(col) do for k,m in ipairs(row) do
		local density=occ[i][j][k]
		assert(density>=0 and density<=1)
		if m~=air and density>0 then cells[key(x+i-1,y+j-1,z+k-1)]={m,density}; materialsWritten[m.Name]=true end
	end end end
end)
r.implementMethod("Sound","Play",function(sound) assert(sound.SoundId~="") end)
r.implementMethod("BasePart","SetNetworkOwner",function(part,owner) assert(not part.Anchored and owner==nil) end)
local cache={}
local function import(mod)
	local name=mod:GetFullName()
	if cache[name] then return cache[name] end
	local env=table.clone(r)
	env.game,env.workspace,env.script,env.require=game,ws,mod,import
	env.task={wait=function() end}
	local fn=luau.load(mod.Source,{debugName=name,environment=env,injectGlobals=true})
	cache[name]=fn()
	return cache[name]
end
local atlas=import(rs.Clouds.Atlas)
local coords=import(rs.Clouds.Coordinates)
local journal=import(server.Journal)
local world=import(lib.World)
local snapshot=ws:FindFirstChild("Beyond the Clouds")
local savedGrid,savedPhysics
if snapshot then
	local bindings=world.bind(snapshot)
	assert(#bindings.seats==40 and #bindings.moves==3 and #bindings.views==5)
	for _,s in bindings.seats do assert(s.prompt and s.part:IsDescendantOf(snapshot)) end
	for _,g in bindings.gems do assert(g.prompt and g.part:IsDescendantOf(snapshot)) end
	for _,o in snapshot:GetDescendants() do
		if o:IsA("Beam") and o.Name=="Hemp line" and o.Attachment1.Parent.Name=="Gondola" then
			assert(o.Attachment1.CFrame.Position.Magnitude>3,"Suspension line lost its deck attachment offset")
		end
	end
	savedGrid,savedPhysics=ws.Terrain.SmoothGrid,ws.Terrain.PhysicsGrid
	snapshot:Destroy()
end
local data=journal.read(nil)
local fresh=journal.stats(data)
assert(not fresh.canAura and not fresh.canCompass and not fresh.awards.firstLight and fresh.percent==0)
local companion=journal.read(nil)
local wrong=journal.read({best={1,5,5},crystals={unknown=true},views={["9"]=true},trail=21})
assert(wrong.trail==1 and wrong.best[2]~=5 and not next(wrong.crystals) and not next(wrong.views))
assert(not journal.reach(data,1,3),"Checkpoint skipped")
if #atlas.trails>1 then assert(not journal.reach(data,2,1),"Locked trail entered") end
local sites=world.build(ws,ws.Terrain)
local gemCount,stopCount=0,0
for i,t in ipairs(atlas.trails) do
	assert(#t.crossings==#t.stops-1)
	if i>1 then assert(journal.reach(data,i,1)) end
	for n in ipairs(t.stops) do
		stopCount+=1
		local p=coords.at(i,n)
		assert(coords.nearestTrail(p)==i,"Ambiguous checkpoint region")
		local floor=cells[key(math.floor(p.X/4),math.floor((p.Y-2.1)/4),math.floor(p.Z/4))]
		assert(floor and floor[1]~=r.Enum.Material.Water and floor[2]>0.3,t.name.." station floor "..n)
		if n>1 then assert(journal.reach(data,i,n)) end
	end
	assert(not journal.reach(data,i,#t.stops),"Repeated checkpoint")
	for j in ipairs(t.gems) do
		local id=atlas.key(i,j); gemCount+=1
		assert(sites.gems[id].part:IsDescendantOf(ws) and sites.gems[id].prompt:IsA("ProximityPrompt"))
		assert(journal.collect(data,i,"crystals",id) and not journal.collect(data,i,"crystals",id))
	end
	assert(sites.views[i].prompt.Parent==sites.views[i].part and journal.collect(data,i,"views",tostring(i)))
end
assert(not next(companion.crystals) and companion.stop==1,"Player journals leaked")
assert(journal.stats(data).percent==100 and journal.stats(data).awards.summit)
local stats=journal.stats(data)
assert(stats.canAura and stats.canCompass and stats.awards.firstLight and stats.awards.collector and stats.awards.wanderer)
local thresholds=journal.read(data)
thresholds.crystals={["1.1"]=true,["1.2"]=true}; thresholds.views={["1"]=true}
assert(not journal.stats(thresholds).canAura and not journal.stats(thresholds).canCompass)
thresholds.crystals["1.3"]=true; thresholds.views["2"]=true
assert(journal.stats(thresholds).canAura and journal.stats(thresholds).canCompass)
local equipment=import(server.Equipment)
for _,torsoName in {"Torso","UpperTorso"} do
	local rig=r.Instance.new("Model")
	for _,name in {"HumanoidRootPart",torsoName} do
		local part=r.Instance.new("Part"); part.Name,part.Size,part.CFrame,part.Parent=name,r.Vector3.new(2,2,1),r.CFrame.identity,rig
	end
	thresholds.aura,thresholds.compass=true,true
	equipment.apply(rig,thresholds,journal.stats(thresholds))
	assert(rig["Hiking gear"]:FindFirstChildOfClass("Trail") and rig["Hiking gear"]:FindFirstChild("Survey compass"))
	thresholds.aura,thresholds.compass=false,false
	equipment.apply(rig,thresholds,journal.stats(thresholds))
	assert(#rig["Hiking gear"]:GetChildren()==0 and not rig.HumanoidRootPart:FindFirstChild("WispUpper"))
	rig:Destroy()
end
local stale=journal.read(nil); stale.stamp=10; data.stamp=20
local merged=journal.merge(data,stale)
assert(journal.stats(merged).percent==100 and merged.trail==#atlas.trails)
local concurrent=journal.read(nil); concurrent.crystals[atlas.key(1,1)]=true; concurrent.stamp=50
local session2=journal.read(nil); session2.views["1"]=true; session2.stamp=60
assert(journal.stats(journal.merge(concurrent,session2)).gems==1 and journal.stats(journal.merge(session2,concurrent)).views==1)
local classes,parts,beams=0,0,0
for _,obj in game:GetDescendants() do
	if obj:IsA("LuaSourceContainer") then luau.compile(obj.Source); classes+=1 end
	if obj:IsA("BasePart") and not obj:IsA("Terrain") then
		parts+=1; assert(obj.Size.X>0 and obj.Size.Y>0 and obj.Size.Z>0)
	end
	if obj:IsA("Beam") then assert(obj.Attachment0 and obj.Attachment1); beams+=1 end
end
assert(materialsWritten.Water and materialsWritten.Grass and beams>0 and #sites.seats>=2*#atlas.trails)
local terrainMaterials={Grass=true,Sand=true,Slate=true,Ground=true,Snow=true,Rock=true,Water=true}
for mat in materialsWritten do assert(terrainMaterials[mat],"Unsupported terrain material "..mat) end
require("./routes")(r,ws,atlas,coords,function(x,y,z) return cells[key(x,y,z)] end,sites.moves,import(lib.HighCrossings).update)
require("./storage")(luau,server.Store.Source,atlas,journal)
require("./interface")(r,luau,game.StarterPlayer.StarterPlayerScripts.FieldGuide.Interface.Source,atlas,journal)
require("./traversal")(r,luau,game.StarterPlayer.StarterPlayerScripts.FieldGuide.Traversal.Source,atlas)
print(string.format("PASS | %d trails, %d checkpoint floors, %d crystals, %d discoveries, %d bench seats",#atlas.trails,stopCount,gemCount,#sites.views,#sites.seats))
print(string.format("PASS | %d compiled scripts, %d generated parts, %d connected beams; ordered progression, per-player journal, stale/concurrent merge",classes,parts,beams))
if args[2] or savedGrid then
	local grid,physics=terrainFile.encode(cells)
	if savedGrid then
		assert(physics==savedPhysics,"Packaged terrain collision index differs from generator")
		print("PASS | native place reopened with "..terrainFile.verify(savedGrid,cells).." matching occupied voxels")
	end
	if args[2] then
		local count=terrainFile.verify(grid,cells)
		ws.Terrain.SmoothGrid,ws.Terrain.PhysicsGrid=grid,physics
		local camera=ws:FindFirstChildOfClass("Camera") or r.Instance.new("Camera")
		camera.Name,camera.CameraType,camera.FieldOfView="Camera",r.Enum.CameraType.Custom,55
		local focus=coords.at(1,2,0,3,-7)
		camera.CFrame,camera.Focus=r.CFrame.lookAt(coords.at(1,1,23,16,-24),focus),r.CFrame.new(focus)
		camera.Parent=ws; ws.CurrentCamera=camera
		import(lib.HighCrossings).update(sites.moves,0)
		fs.writeFile(args[2],r.serializePlace(game))
		print("PACKAGED | "..args[2].." with "..count.." native terrain voxels")
	end
end
