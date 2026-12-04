local S=require(script.Parent.Stonework)
local Crossings={}
local up=Vector3.yAxis
local wood,rock=Enum.Material.WoodPlanks,Enum.Material.Slate
local function basis(a,b)
	local v=b-a
	local f=Vector3.new(v.X,0,v.Z).Unit
	return f,f:Cross(up)
end
function Crossings.bridge(parent,a,b,ropeBridge)
	local m=S.model(parent,if ropeBridge then "Suspension footbridge" else "Cedar footbridge")
	local f,right=basis(a,b)
	local n=math.max(2,math.ceil((b-a).Magnitude/2.2))
	local width=if ropeBridge then 5.5 else 7.8
	local function at(t)
		return a:Lerp(b,t)-up*math.sin(t*math.pi)*(if ropeBridge then 2.7 else -0.55)
	end
	for j=1,n do
		local p,q=at((j-1)/n),at(j/n)
		local cf=CFrame.lookAt((p+q)/2,(p+q)/2+(q-p))
		S.part(m,"Adzed plank",Vector3.new(width,0.46,(q-p).Magnitude+0.04),cf*CFrame.new(0,-0.23,0),
			S.wood:Lerp(S.bark,(j%5)*0.065),wood,true)
	end
	local bays=math.max(2,math.ceil((b-a).Magnitude/9))
	for _,side in {-1,1} do
		local prev
		for j=0,bays do
			local p=at(j/bays)+right*side*(width/2-0.17)
			local h=if j==0 or j==bays then 3.85 else 3.1
			S.rod(m,"Upright",p-up*0.5,p+up*h,if ropeBridge then 0.14 else 0.23,S.bark,wood,false)
			if prev then S.rod(m,if ropeBridge then "Hand line" else "Handrail",prev,p+up*h,if ropeBridge then 0.13 else 0.18,S.rope,wood,false) end
			prev=p+up*h
		end
		if not ropeBridge then S.rod(m,"Stringer",a+right*side*2.6-up,b+right*side*2.6-up,0.38,S.bark,wood,false) end
	end
	return m
end
function Crossings.step(parent,p,width,depth,style,angle)
	local ice=style=="ice"
	local mat=if ice then Enum.Material.Ice else rock
	local cap=if ice then Color3.fromRGB(164,200,205) else S.moss
	S.ball(parent,"Weathered base",p-up*2.0,Vector3.new(width*1.14,4.5,depth*1.03),S.rock,rock,true,CFrame.Angles(0,angle,0.08))
	return S.disc(parent,if ice then "Glacier plate" else "Moss shelf",p,width,depth,0.95,cap,mat,true,angle)
end
function Crossings.build(parent,a,b,kind,systems,index)
	local f,right=basis(a,b)
	a+=f*9
	b-=f*9
	if kind=="timber" or kind=="ropes" then return Crossings.bridge(parent,a,b,kind=="ropes") end
	local m=S.model(parent,"Crossing • "..kind)
	if kind=="log" then
		S.rod(m,"Windthrown cedar",a-up*1.04,b-up*1.04,1.72,S.bark,Enum.Material.Wood,true)
		S.rod(m,"Exposed heartwood",b-up*1.04,b+f*0.15-up*1.04,1.47,S.wood,Enum.Material.Wood,false)
		for j=1,3 do
			local p=a:Lerp(b,j/4)
			S.rod(m,"Broken branch",p-up,p+right*(j%2==0 and -3.2 or 3.2)+up*0.75,0.32,S.bark,wood,false)
		end
		return
	end
	if systems.specialCrossing and systems.specialCrossing(m,a,b,kind,index) then return end
	local span=(b-a).Magnitude
	local spacing=if kind=="ice" then 10.7 elseif kind=="moss" then 10.1 else 9.1
	local count=math.max(2,math.ceil(span/spacing))
	for j=1,count-1 do
		local t=j/count
		local p=a:Lerp(b,t)+right*math.sin(j*2.18)*1.65
		local width=if kind=="ice" then 7.9 else 8.7
		Crossings.step(m,p,width,width+0.85,kind,j*0.7)
	end
	-- A small flat stone under each transition prevents an eroded voxel lip from making a longer gap.
	Crossings.step(m,a,8.7,8.7,kind,0)
	Crossings.step(m,b,8.7,8.7,kind,1)
end
return Crossings
