local DS=game:GetService("DataStoreService")
local Atlas=require(game.ReplicatedStorage.Clouds.Atlas)
local Journal=require(script.Parent.Journal)
local Store={}
local backend
local function connect()
	if not backend then backend=DS:GetDataStore(Atlas.storeName) end
	return backend
end
function Store.open(userId)
	local s={key="hiker_"..userId,data=Journal.read(nil),writable=false,version=0,saved=0,writing=false}
	if game.GameId==0 or userId<=0 then return s end
	for attempt=1,3 do
		local ok,value=pcall(function() return connect():GetAsync(s.key) end)
		if ok then s.data=Journal.read(value); s.writable=true; return s end
		if attempt<3 then task.wait(attempt) else warn("Journal read unavailable; using a session journal for "..s.key,value) end
	end
	return s
end
function Store.changed(s)
	s.version+=1
	s.data.stamp=math.max(s.data.stamp+1,DateTime.now().UnixTimestampMillis)
end
function Store.save(s,flush)
	if not s.writable then return end
	while s.writing do
		if not flush then return end
		task.wait(0.1)
	end
	if s.version==s.saved then return end
	s.writing=true
	repeat
		local version,snap=s.version,Journal.read(s.data)
		local ok,lastErr
		for attempt=1,3 do
			ok,lastErr=pcall(function()
				connect():UpdateAsync(s.key,function(old) return Journal.merge(old,snap) end)
			end)
			if ok then break end
			if attempt<3 then task.wait(attempt) end
		end
		if ok then s.saved=version else warn("Journal write deferred for "..s.key,lastErr); break end
	until not flush or s.saved==s.version
	s.writing=false
end
return Store
