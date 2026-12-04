local Atlas=require(game.ReplicatedStorage.Clouds.Atlas)
local Journal={}
local function integer(value,default,maximum)
	if type(value)~="number" or value~=value then return default end
	return math.clamp(math.floor(value),0,maximum)
end
function Journal.read(raw)
	local data=if type(raw)=="table" then raw else {}
	local best=if type(data.best)=="table" then data.best else {}
	local crystals=if type(data.crystals)=="table" then data.crystals else {}
	local views=if type(data.views)=="table" then data.views else {}
	local out={version=1,best={},crystals={},views={},trail=1,stop=1,stamp=0,aura=false,compass=false}
	for i,t in ipairs(Atlas.trails) do
		local unlocked=i==1 or out.best[i-1]==#Atlas.trails[i-1].stops
		out.best[i]=if unlocked then math.max(1,integer(best[i],1,#t.stops)) else 0
		if unlocked then
			if views[tostring(i)]==true then out.views[tostring(i)]=true end
			for j in ipairs(t.gems) do
				local key=Atlas.key(i,j)
				if crystals[key]==true then out.crystals[key]=true end
			end
		end
	end
	local trail=math.max(1,integer(data.trail,1,#Atlas.trails))
	out.trail=if out.best[trail]>0 then trail else 1
	out.stop=math.max(1,integer(data.stop,1,out.best[out.trail]))
	out.stamp=integer(data.stamp,0,9e15)
	out.aura,out.compass=data.aura==true,data.compass==true
	return out
end
function Journal.merge(remote,localData)
	local a,b=Journal.read(remote),Journal.read(localData)
	local out=if b.stamp>=a.stamp then b else a
	for i in ipairs(Atlas.trails) do out.best[i]=math.max(a.best[i],b.best[i]) end
	for _,source in {a,b} do
		for k in pairs(source.crystals) do out.crystals[k]=true end
		for k in pairs(source.views) do out.views[k]=true end
	end
	return out
end
function Journal.count(map)
	local n=0
	for _ in pairs(map) do n+=1 end
	return n
end
function Journal.stats(data)
	local gems,views=Journal.count(data.crystals),Journal.count(data.views)
	local earned,total=gems+views,0
	for i,t in ipairs(Atlas.trails) do
		earned+=math.max(0,data.best[i]-1)
		total+=#t.stops-1+#t.gems+1
	end
	local last=#Atlas.trails
	return {gems=gems,views=views,percent=math.floor(100*earned/total+0.5),
		awards={firstLight=data.best[1]==#Atlas.trails[1].stops,wanderer=views>=3,collector=gems>=10,
			summit=data.best[last]==#Atlas.trails[last].stops},canAura=gems>=3,canCompass=views>=2}
end
function Journal.reach(data,trail,stop)
	local def=Atlas.trails[trail]
	if not def or not def.stops[stop] or data.best[trail]==0 then return false end
	if trail~=data.trail then
		local forward=trail==data.trail+1 and stop==1 and data.stop==#Atlas.trails[data.trail].stops
		local back=trail==data.trail-1 and stop==#def.stops and data.stop==1
		if not (forward or back) then return false end
	elseif math.abs(stop-data.stop)~=1 then return false end
	if stop>data.best[trail]+1 then return false end
	local fresh=stop>data.best[trail]
	data.trail,data.stop,data.best[trail]=trail,stop,math.max(data.best[trail],stop)
	if stop==#def.stops and Atlas.trails[trail+1] then data.best[trail+1]=math.max(1,data.best[trail+1]) end
	return true,fresh
end
function Journal.collect(data,trail,kind,key)
	if trail~=data.trail or data.best[trail]==0 then return false end
	if kind=="views" then
		if key~=tostring(trail) then return false end
	elseif kind=="crystals" then
		local allowed=false
		for j in ipairs(Atlas.trails[trail].gems) do if key==Atlas.key(trail,j) then allowed=true; break end end
		if not allowed then return false end
	else return false end
	if data[kind][key] then return false end
	data[kind][key]=true
	return true
end
return Journal
