return function(luau,source,atlas,journal)
	local remote,reads,writes=nil,0,0
	local failRead,failWrites,duringWrite=false,0,nil
	local backend={}
	function backend:GetAsync(_)
		reads+=1
		if failRead then error("Read unavailable") end
		return remote
	end
	function backend:UpdateAsync(_,transform)
		writes+=1
		if failWrites>0 then failWrites-=1; error("Throttled") end
		if duringWrite then local callback=duringWrite; duringWrite=nil; callback() end
		remote=transform(remote)
	end
	local fakeGame={GameId=0,ReplicatedStorage={Clouds={Atlas=atlas}},GetService=function()
		return {GetDataStore=function() return backend end}
	end}
	local store=luau.load(source,{debugName="Store simulation",injectGlobals=true,environment={
		game=fakeGame,script={Parent={Journal=journal}},require=function(mod) return mod end,
		task={wait=function() end},DateTime={now=function() return {UnixTimestampMillis=1000} end},warn=function() end,
	}})()
	local localOnly=store.open(41); store.changed(localOnly); store.save(localOnly,true)
	assert(not localOnly.writable and reads==0 and writes==0)
	fakeGame.GameId=77
	failRead=true
	local failed=store.open(41)
	store.changed(failed); store.save(failed,true)
	assert(not failed.writable and reads==3 and writes==0,"Default journal could overwrite a failed read")
	failRead=false
	remote=journal.read(nil); remote.crystals["1.1"]=true
	local a,b=store.open(41),store.open(41)
	assert(a.data.crystals["1.1"] and a.writable)
	a.data.crystals["1.2"]=true; store.changed(a)
	failWrites=3; store.save(a,false)
	assert(a.saved==0 and not a.writing and not remote.crystals["1.2"])
	store.save(a,false)
	assert(a.saved==a.version and remote.crystals["1.2"])
	b.data.views["1"]=true; store.changed(b)
	duringWrite=function()
		b.data.crystals["1.3"]=true; store.changed(b)
		store.save(b,false)
	end
	store.save(b,true)
	assert(b.saved==b.version and journal.count(remote.crystals)==3 and remote.views["1"])
	local rejoin=store.open(41)
	assert(rejoin.data.views["1"] and journal.count(rejoin.data.crystals)==3)
	print("PASS | offline journal, read failure, throttled writes, overlapping saves, final flush and rejoin")
end
