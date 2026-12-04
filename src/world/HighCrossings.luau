local S=require(script.Parent.Stonework)
local Cross=require(script.Parent.Crossings)
local Art=require(script.Parent.Scenery)
local H={}
local up=Vector3.yAxis
local ice=Color3.fromRGB(155,186,197)
function H.describe(deck)
	return {pos=deck:FindFirstChildOfClass("AlignPosition"),rot=deck:FindFirstChildOfClass("AlignOrientation"),
		base=deck:GetAttribute("Mooring"),delta=deck:GetAttribute("Travel"),swing=deck:GetAttribute("Pendulum"),phase=deck:GetAttribute("Phase")}
end
local function lift(parent,a,b,swing,moves)
	local d=b-a
	local f=Vector3.new(d.X,0,d.Z).Unit
	local right=f:Cross(up)
	local mid=(a+b)/2
	for _,p in {a,b} do Cross.step(parent,p,9,10,"moss",0) end
	local deck
	if swing then
		deck=S.part(parent,"Gondola",Vector3.new(8.3,0.85,7.6),CFrame.lookAt(mid,mid+f),S.wood,Enum.Material.WoodPlanks,true)
	else
		deck=S.disc(parent,"Drifting monolith",mid,10.5,10.5,2.5,S.rock,Enum.Material.Rock,true)
	end
	deck.CustomPhysicalProperties=PhysicalProperties.new(0.7,0.92,0,100,10)
	local base=deck.CFrame
	local pin=S.attachment(deck)
	local pos=Instance.new("AlignPosition")
	pos.Mode,pos.Attachment0,pos.MaxForce,pos.MaxVelocity,pos.Responsiveness=Enum.PositionAlignmentMode.OneAttachment,pin,1900000,40,34
	pos.ApplyAtCenterOfMass,pos.Position,pos.Parent=true,base.Position,deck
	local rot=Instance.new("AlignOrientation")
	rot.Mode,rot.Attachment0,rot.MaxTorque,rot.MaxAngularVelocity,rot.Responsiveness=Enum.OrientationAlignmentMode.OneAttachment,pin,1900000,12,34
	rot.CFrame,rot.Parent=base.Rotation,deck
	if swing then
		local crown=mid+up*25
		local foot=a+right*6
		S.rod(parent,"Windlass tower",foot-up*3,foot+up*23,0.7,S.bark,Enum.Material.Wood,true)
		S.rod(parent,"Cantilever",foot+up*22,crown,0.52,S.wood,Enum.Material.Wood,false)
		S.rod(parent,"Brace",foot+up*11,crown-right,0.31,S.wood,Enum.Material.Wood,false)
		local crossbar=S.rod(parent,"Gondola crossbar",crown-right*4,crown+right*4,0.3,S.bark,Enum.Material.Wood,false)
		for _,side in {-1,1} do
			local fixed=S.attachment(crossbar,crossbar.CFrame:PointToObjectSpace(crown+right*side*3.5))
			for _,endSign in {-1,1} do
				S.ropeBetween(fixed,S.attachment(deck,Vector3.new(side*3.6,0.32,endSign*3)),0.16,S.rope)
			end
		end
	end
	deck.Anchored=false; deck:SetNetworkOwner(nil)
	deck:SetAttribute("Mooring",base); deck:SetAttribute("Travel",d*math.max(0,0.5-5.2/d.Magnitude))
	deck:SetAttribute("Pendulum",swing); deck:SetAttribute("Phase",#moves*1.72)
	table.insert(moves,H.describe(deck))
end
function H.update(moves,t)
	for _,m in moves do
		local v=math.sin(t*(if m.swing then 0.56 else 0.43)+m.phase)
		local rise=if m.swing then (v*v-1)*3.2 else math.cos(t*0.8+m.phase)*0.35
		m.pos.Position=m.base.Position+m.delta*v+up*rise
		m.rot.CFrame=if m.swing then m.base.Rotation*CFrame.Angles(v*0.085,0,0) else m.base.Rotation
	end
end
function H.build(parent,a,b,kind,_,moves)
	if kind=="ferry" or kind=="swing" then lift(parent,a,b,kind=="swing",moves); return true end
	if kind~="climb" and kind~="wall" and kind~="ledges" and kind~="ridge" and kind~="skystones" then return false end
	local d=b-a
	local f=Vector3.new(d.X,0,d.Z).Unit
	local right=f:Cross(up)
	local n=math.ceil(d.Magnitude/(if kind=="skystones" then 11.7 else 10))
	for j=0,n do
		local t=j/n
		local wave=if kind=="ridge" then math.sin(t*math.pi)*2 else math.sin(t*math.pi*2)*2.7
		local p=a:Lerp(b,t)+right*wave
		if kind=="wall" or kind=="climb" or kind=="ledges" then
			local width=if kind=="ledges" then 10.2 else 8.6
			local cap=S.part(parent,"Limestone ledge",Vector3.new(width,6.4,8.2),CFrame.lookAt(p-up*3.2,p-up*3.2+f),
				if kind=="ledges" then S.rock else ice,Enum.Material.Limestone,true)
			cap:AddTag("ClimbFace")
			S.ball(parent,"Glacial fracture",p-up*4+right*2.1,Vector3.new(width,7.3,8.6),S.rock,Enum.Material.Slate,false)
			if j>0 and j<n and kind~="ledges" then
				local side=if j%2==0 then 1 else -1
				local cf=CFrame.lookAt(p+right*side*6.6+up*3,p+right*side*6.6+up*3+f)
				local wall=S.part(parent,"Climbing face",Vector3.new(2.4,12,10),cf,S.rock,Enum.Material.Slate,true)
				wall:AddTag("WallJump"); wall:AddTag("ClimbFace")
				for k=1,2 do
					S.part(parent,"Ochre route stripe",Vector3.new(0.13,0.31,3.2),cf*CFrame.new(-side*1.24,k*0.75,0),S.gold,Enum.Material.Sandstone,false)
				end
			end
		else
			local w=if kind=="ridge" then 4.6 else 7.6
			Cross.step(parent,p,w,if kind=="ridge" then 10.9 else 7.9,kind,j*0.3)
		end
	end
	return true
end
return H
