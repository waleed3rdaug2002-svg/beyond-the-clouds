local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Badges=game:GetService("BadgeService")
local Physics=game:GetService("PhysicsService")
local Atlas=require(RS.Clouds.Atlas)
local C=require(RS.Clouds.Coordinates)
local World=require(game.ServerStorage.Landscape.World)
local Journal=require(script.Parent.Journal)
local Store=require(script.Parent.Store)
local Equipment=require(script.Parent.Equipment)
local action,update=RS.JourneyNetwork.Action,RS.JourneyNetwork.Update
local sessions,closing,joining={},{},{}
local ready=false
Players.CharacterAutoLoads=false
if not Physics:IsCollisionGroupRegistered("Hikers") then Physics:RegisterCollisionGroup("Hikers") end
Physics:CollisionGroupSetCollidable("Hikers","Hikers",false)
workspace:SetAttribute("WeatherEpoch",workspace:GetServerTimeNow())
local function send(player,s,notice)
	local stats=Journal.stats(s.data)
	player:SetAttribute("TrailName",Atlas.trails[s.data.trail].name)
	player:SetAttribute("Explored",stats.percent)
	local board=player:FindFirstChild("leaderstats")
	if board then board.Trail.Value=Atlas.trails[s.data.trail].name; board.Explored.Value=stats.percent end
	update:FireClient(player,"journal",{data=s.data,stats=stats,persistent=s.writable,notice=notice})
end
local function official(player,s,id)
	local badge=Atlas.badgeIds[id]
	if not badge or badge<=0 or s.badges[id] then return end
	s.badges[id]=true
	task.spawn(function()
		local ok=pcall(function()
			if not Badges:UserHasBadgeAsync(player.UserId,badge) then Badges:AwardBadgeAsync(player.UserId,badge) end
		end)
		if not ok then s.badges[id]=nil end
	end)
end
local function changed(player,s,before,notice)
	Store.changed(s)
	send(player,s,notice)
	local stats=Journal.stats(s.data)
	for _,award in ipairs(Atlas.awards) do
		if stats.awards[award.id] and not before.awards[award.id] then
			update:FireClient(player,"award",award.name)
			official(player,s,award.id)
		end
	end
	if stats.canAura and not before.canAura then update:FireClient(player,"award","River wisp trail unlocked") end
	if stats.canCompass and not before.canCompass then update:FireClient(player,"award","Survey compass unlocked") end
end
local function body(player)
	local ch=player.Character
	if not ch then return end
	local hum,root=ch:FindFirstChildOfClass("Humanoid"),ch:FindFirstChild("HumanoidRootPart")
	if hum and root and hum.Health>0 then return hum,root end
end
local function place(player,s)
	local hum,root=body(player)
	if not hum then return end
	if hum.SeatPart then
		local link=hum.SeatPart:FindFirstChild("SeatWeld")
		if link and link:IsA("Weld") and link.Part1 and link.Part1:IsDescendantOf(player.Character) then link:Destroy() end
	end
	hum.Sit=false
	local cf=C.spawn(s.data.trail,s.data.stop)
	local far=(root.Position-cf.Position).Magnitude>96
	s.trip=(s.trip or 0)+1
	local trip=s.trip
	s.transit=far
	root.Anchored=far
	root.AssemblyLinearVelocity,root.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
	player.Character:PivotTo(cf)
	s.lastStation,s.lastSample,s.position=os.clock(),os.clock(),cf.Position
	if far then
		task.spawn(function()
			pcall(player.RequestStreamAroundAsync,player,cf.Position,3)
			if s.trip==trip and root.Parent then root.Anchored=false; s.transit=false end
		end)
	end
end
local function loadCharacter(p,s)
	if sessions[p]~=s or p.Parent~=Players then return end
	local ok,err=pcall(function() p:LoadCharacterAsync() end)
	if ok and sessions[p]==s then place(p,s)
	elseif not ok and sessions[p]==s then
		warn("Character load will retry",err)
		task.delay(3,loadCharacter,p,s)
	end
end
local function join(p)
	if sessions[p] or joining[p] then return end
	joining[p]=true
	local s=Store.open(p.UserId)
	joining[p]=nil
	if p.Parent~=Players then return end
	sessions[p]=s
	s.badges,s.active,s.lastStation,s.lastAction={},false,os.clock(),{}
	local board=Instance.new("Folder")
	board.Name,board.Parent="leaderstats",p
	for _,spec in {{"StringValue","Trail"},{"IntValue","Explored"}} do
		local value=Instance.new(spec[1]); value.Name,value.Parent=spec[2],board
	end
	p.CharacterAdded:Connect(function(ch)
		local hum=ch:WaitForChild("Humanoid",12)
		local root=ch:WaitForChild("HumanoidRootPart",12)
		if not hum or not root or p.Character~=ch or sessions[p]~=s then return end
		local function group(part) if part:IsA("BasePart") then part.CollisionGroup="Hikers" end end
		ch.DescendantAdded:Connect(group)
		for _,part in ch:GetDescendants() do group(part) end
		hum.UseJumpPower,hum.JumpPower,hum.WalkSpeed=true,Atlas.jump,Atlas.walk
		place(p,s)
		Equipment.apply(ch,s.data,Journal.stats(s.data))
		hum.Died:Once(function() task.delay(2,loadCharacter,p,s) end)
	end)
	while not ready and p.Parent==Players do task.wait(0.1) end
	if p.Parent~=Players then return end
	send(p,s)
	for id,earned in Journal.stats(s.data).awards do if earned then official(p,s,id) end end
	loadCharacter(p,s)
end
Players.PlayerAdded:Connect(join)
for _,p in Players:GetPlayers() do task.spawn(join,p) end
Players.PlayerRemoving:Connect(function(p)
	local s=sessions[p]; sessions[p]=nil
	if s then closing[s]=true; Store.save(s,true); closing[s]=nil end
end)
game:BindToClose(function()
	local pending=0
	for _,s in sessions do
		pending+=1
		task.spawn(function() Store.save(s,true); pending-=1 end)
	end
	local deadline=os.clock()+27
	while (pending>0 or next(closing)) and os.clock()<deadline do task.wait(0.1) end
end)
local function usable(p,part,range,trail)
	local s=sessions[p]
	local hum,root=body(p)
	if s and s.active and not s.transit and hum and (not trail or s.data.trail==trail) and (root.Position-part.Position).Magnitude<=range then
		if not s.position or (root.Position-s.position).Magnitude<math.max(22,(os.clock()-s.lastSample)*75+10) then return s,hum end
	end
end
local sites=World.open(workspace,workspace.Terrain)
local high=require(game.ServerStorage.Landscape.HighCrossings)
local clock=0
game:GetService("RunService").Heartbeat:Connect(function(dt)
	clock+=dt
	if clock>=1/30 then clock=0; high.update(sites.moves,workspace:GetServerTimeNow()) end
end)
for _,bench in sites.seats do
	bench.prompt.Triggered:Connect(function(p)
		local _,hum=usable(p,bench.part,10)
		if hum and not bench.part.Occupant and not hum.SeatPart then bench.part:Sit(hum) end
	end)
	bench.part:GetPropertyChangedSignal("Occupant"):Connect(function() bench.prompt.Enabled=bench.part.Occupant==nil end)
end
local function bind(item,trail,kind,key,notice)
	item.prompt.Triggered:Connect(function(p)
		local s=usable(p,item.part,10,trail)
		if not s then return end
		local before=Journal.stats(s.data)
		if Journal.collect(s.data,trail,kind,key) then changed(p,s,before,notice) end
	end)
end
for key,item in sites.gems do bind(item,item.trail,"crystals",key,"Memory crystal collected") end
for i,item in sites.views do bind(item,i,"views",tostring(i),Atlas.trails[i].view.name.." recorded") end
local actionDelays={sync=0.6,play=0.6,travel=1.5,recover=1.2,sprint=0.08,gear=0.4}
action.OnServerEvent:Connect(function(p,verb,arg)
	local s=sessions[p]
	if not s or type(verb)~="string" then return end
	local delay=actionDelays[verb]
	if not delay or os.clock()-(s.lastAction[verb] or -10)<delay then return end
	s.lastAction[verb]=os.clock()
	if verb=="sync" then send(p,s); return end
	if verb=="play" then s.active=true; send(p,s); return end
	if not s.active then return end
	if verb=="recover" then place(p,s); return end
	if verb=="sprint" then
		local hum=body(p)
		if hum and type(arg)=="boolean" then hum.WalkSpeed=if arg then Atlas.sprint else Atlas.walk end
	elseif verb=="travel" and type(arg)=="number" and arg==math.floor(arg) and Atlas.trails[arg] and s.data.best[arg]>0 then
		s.data.trail,s.data.stop=arg,1
		Store.changed(s); place(p,s); send(p,s,"At "..Atlas.trails[arg].stops[1][1])
	elseif verb=="gear" then
		local stats=Journal.stats(s.data)
		if (arg=="aura" and stats.canAura) or (arg=="compass" and stats.canCompass) then
			s.data[arg]=not s.data[arg]
			Store.changed(s); if p.Character then Equipment.apply(p.Character,s.data,stats) end
			send(p,s)
		end
	end
end)
ready=true
workspace:SetAttribute("JourneyReady",true)
task.spawn(function()
	while true do task.wait(60); for _,s in sessions do task.spawn(Store.save,s,false) end end
end)
while true do
	task.wait(0.16)
	for p,s in sessions do
		local hum,root=body(p)
		if not s.active or s.transit or not hum then continue end
		local trail,last=s.data.trail,s.data.stop
		local here=C.at(trail,last)
		if root.Position.Y<here.Y-(if trail<=2 then 42 else 33) then place(p,s); continue end
		local now=os.clock()
		if s.position and (root.Position-s.position).Magnitude>math.max(35,(now-s.lastSample)*85+12) then place(p,s); continue end
		s.lastSample,s.position=now,root.Position
		if not s.nextBoundary or now>=s.nextBoundary then
			s.nextBoundary=now+0.48
			local region,distance=C.nearestTrail(root.Position)
			if s.data.best[region]==0 and distance<42 then
				place(p,s); send(p,s,"Visit each amber waylight to open the next trail."); continue
			end
		end
		if os.clock()-s.lastStation<0.72 then continue end
		local candidates={{trail,last+1},{trail,last-1}}
		if last==#Atlas.trails[trail].stops then table.insert(candidates,{trail+1,1}) end
		if last==1 and trail>1 then table.insert(candidates,{trail-1,#Atlas.trails[trail-1].stops}) end
		for _,candidate in candidates do
			local i,n=candidate[1],candidate[2]
			if not Atlas.trails[i] or not Atlas.trails[i].stops[n] then continue end
			local d=root.Position-C.at(i,n)
			if math.abs(d.Y)>8 or Vector2.new(d.X,d.Z).Magnitude>10 then continue end
			if now-s.lastStation<math.max(0.72,((C.at(i,n)-here).Magnitude-20)/32) then continue end
			local before=Journal.stats(s.data)
			local ok,fresh=Journal.reach(s.data,i,n)
			if ok then
				s.lastStation=os.clock()
				local finish=fresh and n==#Atlas.trails[i].stops
				local title=if finish then Atlas.trails[i].name.." complete" else Atlas.trails[i].stops[n][1]
				changed(p,s,before,title)
				if finish and i==#Atlas.trails then update:FireClient(p,"summit") end
				break
			end
		end
	end
end
