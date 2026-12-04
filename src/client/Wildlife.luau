local Run=game:GetService("RunService")
local Tags=game:GetService("CollectionService")
local Wildlife={}
local function wing(parent,color,size,bird)
	local p=Instance.new(if bird then "WedgePart" else "Part")
	if not bird then p.Shape=Enum.PartType.Ball end
	p.Name,p.Size,p.Color,p.Material="Wing",size,color,Enum.Material.SmoothPlastic
	p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=true,false,false,false,false
	p.Parent=parent
	return p
end
function Wildlife.start(air)
	local active={}
	local elapsed,refresh=0,0
	local function remove(anchor)
		local flock=active[anchor]
		if flock then flock.model:Destroy(); active[anchor]=nil end
	end
	local function add(anchor,bird)
		local m=Instance.new("Model"); m.Name=if bird then "Canopy swifts" else "Meadow butterflies"; m.Parent=workspace
		local flock={model=m,bird=bird,animals={}}; active[anchor]=flock
		local count=if air.quality==1 then 2 else (bird and 4 or 5)
		for j=1,count do
			local color=if bird then Color3.fromRGB(56,69,71) elseif j%2==0 then Color3.fromRGB(226,172,99) else Color3.fromRGB(183,209,161)
			local size=if bird then Vector3.new(1.05,0.18,0.45) else Vector3.new(0.36,0.09,0.48)
			table.insert(flock.animals,{wing(m,color,size,bird),wing(m,color,size,bird)})
		end
	end
	for _,tag in {"SwiftFlock","ButterflyMeadow"} do Tags:GetInstanceRemovedSignal(tag):Connect(remove) end
	Run.Heartbeat:Connect(function(dt)
		elapsed+=dt; refresh+=dt
		local cam=workspace.CurrentCamera
		if not cam then return end
		if refresh>1 then
			refresh=0
			for _,tag in {"SwiftFlock","ButterflyMeadow"} do
				for _,anchor in Tags:GetTagged(tag) do
					local nearby=(cam.CFrame.Position-anchor.Position).Magnitude<(tag=="SwiftFlock" and 150 or 77)
					if nearby and not active[anchor] then add(anchor,tag=="SwiftFlock")
					elseif not nearby then remove(anchor) end
				end
			end
		end
		if elapsed<(air.quality==1 and 1/15 or 1/24) then return end
		elapsed=0
		local time=os.clock()
		for anchor,flock in active do
			for j,pair in ipairs(flock.animals) do
				local bird=flock.bird
				local t=time*(bird and 0.38 or 0.67)+j*2.4
				local r=if bird then 9+j*1.7 else 1+j*0.46
				local pos=anchor.Position+Vector3.new(math.cos(t)*r,math.sin(t*1.7)*1.1+(bird and j or 2.5),math.sin(t)*r*0.65)
				local dir=Vector3.new(-math.sin(t),0.08*math.cos(t*1.7),math.cos(t)*0.65)
				local cf=CFrame.lookAt(pos,pos+dir)
				local flap=math.sin(time*(bird and 7.2 or 17)+j)*(bird and 0.48 or 0.78)+0.16
				for k,w in ipairs(pair) do
					local side=if k==1 then -1 else 1
					w.CFrame=cf*CFrame.Angles(0,0,side*flap)*CFrame.new(side*w.Size.X*0.44,0,0)
				end
			end
		end
	end)
end
return Wildlife
