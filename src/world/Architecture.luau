local S=require(script.Parent.Stonework)
local Art=require(script.Parent.Scenery)
local A={}
local up=Vector3.yAxis
local wood,stone=Enum.Material.WoodPlanks,Enum.Material.Slate
local rgb=Color3.fromRGB
function A.deck(parent,p,frame)
	local m=S.model(parent,"Survey balcony")
	local cf=CFrame.new(p)*frame.Rotation
	for j=-3,3 do
		S.part(m,"Board",Vector3.new(12,0.35,1.32),cf*CFrame.new(0,0.02,j*1.33),S.wood:Lerp(S.bark,(j+3)*0.035),wood,true)
	end
	for _,x in {-5.6,5.6} do
		for _,z in {-4.1,4.1} do
			S.rod(m,"Pile",(cf*CFrame.new(x,-8,z)).Position,(cf*CFrame.new(x,3.3,z)).Position,0.31,S.bark,wood,true)
		end
	end
	S.part(m,"Lookout rail",Vector3.new(0.36,0.5,8.6),cf*CFrame.new(5.6,3.05,0),S.wood,wood,true)
end
function A.grotto(parent,p,frame,side,crystal)
	local m=S.model(parent,if crystal then "Quartz chamber" else "Listening chamber")
	local right,forward=frame.RightVector*side,frame.LookVector
	for _,sign in {-1,1} do
		for j=0,2 do
			local pt=p+forward*(7.7*sign)+right*(j*5-5)
			S.ball(m,"Cave buttress",pt+up*3.5,Vector3.new(8.5,13.5,8.8),S.rock,stone,true)
		end
	end
	S.ball(m,"Rear wall",p+right*10+up*4,Vector3.new(9,14,14),S.rock,stone,true)
	S.ball(m,"Vault",p+up*10.4,Vector3.new(22,5.5,23),S.rock,stone,true)
	for j=1,4 do
		local pos=p+forward*(j%2==0 and 5.4 or -5.4)+right*(j*2.1-5)
		Art.crystal(m,pos,if crystal then 2.6+j*0.3 else 1.1,rgb(143,194,215))
	end
end
function A.cabin(parent,p,f)
	local m=S.model(parent,"Snowline refuge")
	local cf=CFrame.new(p)*f.Rotation
	local function box(name,size,offset,tint,mat,solid)
		return S.part(m,name,size,cf*offset,tint,mat,solid)
	end
	box("Threshold",Vector3.new(13,0.7,11),CFrame.new(0,0.03,0),S.wood,wood,true)
	for j=1,8 do
		local y=0.45+j*0.73
		for _,x in {-6,6} do
			-- Two courses break for the windows.
			if j==5 or j==6 then
				for _,z in {-3.7,3.7} do box("Window jamb",Vector3.new(0.8,0.76,3.5),CFrame.new(x,y,z),S.wood,wood,true) end
			else box("Cedar course",Vector3.new(0.8,0.76,11),CFrame.new(x,y,0),S.wood,wood,true) end
		end
		box("Rear course",Vector3.new(12.6,0.75,0.9),CFrame.new(0,y,5.2),S.bark,wood,true)
		for _,x in {-4.2,4.2} do box("Entry jamb",Vector3.new(3.8,0.76,0.9),CFrame.new(x,y,-5.1),S.wood,wood,true) end
	end
	for _,side in {-1,1} do
		local roof=CFrame.new(side*3.4,7.85,0)*CFrame.Angles(0,0,-side*0.39)
		box("Pitched roof",Vector3.new(8.2,0.68,13.4),roof,S.rock,stone,true)
		box("Snow on shingles",Vector3.new(8.25,0.36,13.55),roof*CFrame.new(0,0.43,0),rgb(222,232,228),Enum.Material.Snow,true)
	end
	box("Chimney",Vector3.new(1.7,5.6,1.7),CFrame.new(3.5,8.1,2.6),S.rock,stone,true)
	local smoke=Art.anchor(m,"Chimney smoke",(cf*CFrame.new(3.5,11.1,2.6)).Position)
	Art.particles(smoke,"Woodsmoke",rgb(197,206,202),2.7,1.3,2,4)
	local lamp=Art.anchor(m,"Stove light",(cf*CFrame.new(1.6,3,1.6)).Position)
	S.lamp(lamp,rgb(255,189,119),16,1.3)
end
function A.arch(parent,p,f,bell)
	local m=S.model(parent,if bell then "Summit belfry" else "Garden gate")
	local cf=CFrame.new(p)*f.Rotation
	local tint=if bell then rgb(130,89,66) else rgb(146,93,79)
	for _,side in {-1,1} do
		local foot=(cf*CFrame.new(side*5,0,0)).Position
		S.disc(m,"Stone shoe",foot+up*0.7,2.1,2.1,1,S.rock,stone,true,0)
		S.rod(m,"Pillar",foot,foot+up*10,0.63,tint,wood,true)
	end
	S.part(m,"Lintel",Vector3.new(14.5,0.9,1.12),cf*CFrame.new(0,9.2,0),tint,wood,true)
	for _,side in {-1,1} do
		S.part(m,"Swept eave",Vector3.new(8.5,0.52,1.85),cf*CFrame.new(side*3.87,10.15,0)*CFrame.Angles(0,0,side*0.065),S.bark,wood,true)
	end
	if bell then
		local bronze=rgb(165,137,87)
		S.rod(m,"Hanger",p+up*8,p+up*9.3,0.18,bronze,Enum.Material.Metal,false)
		S.ball(m,"Bell crown",p+up*7.9,Vector3.new(2.45,2.35,2.45),bronze,Enum.Material.Metal,false)
		S.disc(m,"Bell lip",p+up*7.38,3,3,0.42,bronze,Enum.Material.Metal,false)
		S.rod(m,"Bell rope",p+up*2.5,p+up*7.1,0.085,S.rope,wood,false)
	end
end
return A
