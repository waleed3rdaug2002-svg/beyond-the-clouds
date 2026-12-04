local Atlas=require(game.ReplicatedStorage.Clouds.Atlas)
local C=require(game.ReplicatedStorage.Clouds.Coordinates)
local L=require(script.Parent.Landforms)
local S=require(script.Parent.Stonework)
local Art=require(script.Parent.Scenery)
local Emerald={}
function Emerald.water(terrain,i)
	local frame=C.frame(i)
	L.island(terrain,C.point(i,0,-22,105),103,174,31,Enum.Material.Ground,219)
	for j=0,6 do
		local x=12*math.sin(j*1.13)
		L.pool(terrain,C.point(i,x,-8,12+j*34),54,74,12,frame)
	end
end
function Emerald.dress(parent,terrain,i,rng)
	local frame=C.frame(i)
	for side=-1,1,2 do
		for j=0,8 do
			local s=-15+j*31
			local x=side*(45+8*math.sin(j*1.4))
			local h=4+j*1.2+rng:NextNumber(-2,3)
			local p=C.point(i,x,h,s)
			L.island(terrain,p,24,27,26,Enum.Material.Grass,31+j+side)
			for k=1,4 do
				local t=frame:VectorToWorldSpace(Vector3.new(rng:NextNumber(-10,10),0,rng:NextNumber(-11,11)))
				Art.tree(parent,p+t,rng:NextNumber(17,31),if k==4 then "pine" else "alder",rng)
				if k==1 then Art.fern(parent,p+t*0.5,2.8,rng) end
			end
		end
	end
	local toe=C.point(i,31,-7,81)
	L.island(terrain,toe+frame.RightVector*11+Vector3.yAxis*23,14,18,28,Enum.Material.Grass,93)
	Art.waterfall(parent,toe,23,11,frame.LookVector,true)
	Art.sound(Art.anchor(parent,"River bend",C.point(i,-4,-6,37)),"Running river",Atlas.audio.river,0.33,83)
	require(script.Parent.Crossings).bridge(parent,C.point(i,-23,-8.4,36),C.at(i,2,-8,-0.3,-5),false)
	for j=1,10 do
		local a=C.point(i,7*math.sin(j*0.6),-7.8,11+j*17)
		local b=a+frame.LookVector*(7+j%4)+frame.RightVector*1.6
		local current=S.ropeBetween(S.attachment(Art.anchor(parent,"Eddy",a)),S.attachment(Art.anchor(parent,"Ripple",b)),0.68,Color3.fromRGB(190,224,216))
		current.Name,current.Transparency="Surface current",NumberSequence.new(0.64)
		current.Texture,current.TextureSpeed,current.TextureLength="rbxasset://textures/particles/smoke_main.dds",0.7,3.6
	end
	Art.camp(parent,C.at(i,1,9,0,-5))
	for _,v in {{2,8,0,1},{4,-28,1,6}} do
		local perch=Art.anchor(parent,"Butterfly meadow",C.at(i,table.unpack(v)))
		perch:AddTag("ButterflyMeadow")
	end
	local perch=Art.anchor(parent,"Canopy swifts",C.at(i,3,7,30,0))
	perch:AddTag("SwiftFlock")
	S.ball(parent,"Hollow shelter",C.at(i,4,-33,6,16),Vector3.new(15,6,9),S.rock,Enum.Material.Slate,true)
end
return Emerald
