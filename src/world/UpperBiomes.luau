local Atlas=require(game.ReplicatedStorage.Clouds.Atlas)
local C=require(game.ReplicatedStorage.Clouds.Coordinates)
local S=require(script.Parent.Stonework)
local L=require(script.Parent.Landforms)
local Art=require(script.Parent.Scenery)
local Build=require(script.Parent.Architecture)
local U={valley={},sky={},mountain={},summit={}}
local up=Vector3.yAxis
local rgb=Color3.fromRGB
local grass,snow,rock=Enum.Material.Grass,Enum.Material.Snow,Enum.Material.Rock
local function cloudBank(parent,p,rng)
	local part=Art.anchor(parent,"Cloud bank",p)
	part.Size=Vector3.new(47,2,43)
	local e=Art.particles(part,"Cloud drift",rgb(240,226,211),rng:NextNumber(37,53),0.5,1.7,14)
	e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.2,0.52),
		NumberSequenceKeypoint.new(0.8,0.57),NumberSequenceKeypoint.new(1,1)})
	e.Drag,e.LightInfluence,e.Acceleration=0.8,0.8,Vector3.new(1.4,0,0)
end
local function peak(terrain,i,x,h,s,rx,rz,height,seed)
	local shoulder=C.point(i,x+rx*0.41,h-6,s+rz*0.39)
	L.island(terrain,shoulder,rx*0.83,rz*0.88,rx*0.88,snow,seed+49,height*0.67)
	L.island(terrain,C.point(i,x,h,s),rx,rz,rx*0.85,snow,seed,height)
end
function U.valley.water(terrain,i)
	local f=C.frame(i)
	L.island(terrain,C.point(i,0,-33,71),90,115,31,Enum.Material.Ground,222)
	L.island(terrain,C.point(i,22,-2,164),49,52,43,rock,223)
	L.pool(terrain,C.point(i,0,-11,85),119,203,19,f)
	L.pool(terrain,C.point(i,22,16,164),79,85,16,f)
	for j=1,3 do L.pool(terrain,C.point(i,13+j*2,29,155+j*16),19,39,7,f) end
end
function U.valley.dress(parent,terrain,i,rng)
	local f=C.frame(i)
	for j=1,7 do
		local x=if j%2==0 then -59 else 63
		local p=C.point(i,x,10+j*3.1,j*32-12)
		L.island(terrain,p,27,30,44,grass,j*31,16+j%3*5)
		for k=1,2 do Art.tree(parent,p+f.RightVector*(k*3)+up*16,rng:NextNumber(12,18),"pine",rng) end
	end
	-- Split cataract on the opposite wall of the basin.
	for j=1,3 do
		local toe=C.point(i,-34-j*1.8,-10,72+j*13)
		local h=34+j*6
		L.island(terrain,toe-f.RightVector*12+up*h,15,18,h+9,grass,61+j)
		Art.waterfall(parent,toe,h,10+j,f.LookVector,j==2)
	end
	local v=Atlas.trails[i].view
	local p=C.at(i,v.stop,v.side,0,v.along)
	Build.grotto(parent,p,f,1,false)
	Art.waterfall(parent,p-f.RightVector*7.2-up*9,23,17,-f.LookVector,true)
	Build.deck(parent,C.at(i,3,9,0.12,2),f)
	Build.deck(parent,C.at(i,5,7,0.12,2),f)
	Art.sound(Art.anchor(parent,"Lake outlet",C.at(i,2,6,-9,8)),"Lake outlet",Atlas.audio.river,0.31,90)
end
function U.sky.dress(parent,terrain,i,rng)
	local f=C.frame(i)
	for j=0,8 do
		local side=if j%2==0 then 1 else -1
		local p=C.point(i,side*(37+rng:NextNumber(2,28)),j*5+rng:NextNumber(-12,5),j*31)
		local radius=rng:NextNumber(8,16)
		L.island(terrain,p,radius,radius*0.88,17+j%3*6,grass,90+j)
		if j%2==0 then Art.tree(parent,p,rng:NextNumber(9,17),"alder",rng) end
		cloudBank(parent,p-up*(24+j%3*4),rng)
		for k=1,3 do
			local root=p+f.RightVector*(k-2)*2.6-up*5
			S.rod(parent,"Exposed root",root,root+Vector3.new(1+k,-10-k*2,2-k),0.2,S.bark,Enum.Material.Wood,false)
		end
	end
	peak(terrain,i,-126,-42,40,38,42,75,100)
	peak(terrain,i,-148,-38,150,52,48,100,101)
	local mast=C.at(i,2,8,0,3)
	S.rod(parent,"Weather mast",mast,mast+up*14,0.35,S.bark,Enum.Material.Wood,true)
	for k=1,3 do
		S.part(parent,"Wind pennant",Vector3.new(3.2,0.83,0.12),CFrame.new(mast+up*(13-k)+f.RightVector*(k*1.4))*f.Rotation,
			rgb(181+k*8,142+k*7,93),Enum.Material.Fabric,false)
	end
end
function U.mountain.dress(parent,terrain,i,rng)
	local f=C.frame(i)
	for n,stop in ipairs(Atlas.trails[i].stops) do
		local p=C.at(i,n,0,-19,0)
		L.island(terrain,p,37,43,64,rock,207+n,3)
		if n>1 then
			local q=C.at(i,n-1,0,-19,0)
			L.island(terrain,p:Lerp(q,0.5),30,37,55,Enum.Material.Slate,229+n,2)
		end
	end
	for j=0,6 do
		local side=if j%2==0 then -1 else 1
		local x=side*(80+j%3*16)
		peak(terrain,i,x,j*5-27,j*41-8,36+j%3*6,40+j%2*11,54+j%4*15,107+j)
	end
	for j=1,5 do
		local p=C.at(i,j,-12,0,-7)
		Art.tree(parent,p,13+j%3*3.4,"pine",rng)
		Art.crystal(parent,C.at(i,j,9,0,6),2+j%3*0.6,rgb(142,184,207))
	end
	local refuge=C.at(i,1,30,0,1)
	L.island(terrain,refuge,15,16,20,snow,143)
	require(script.Parent.Crossings).bridge(parent,C.at(i,1,9,0,2),refuge+f.LookVector*7,false)
	Build.cabin(parent,refuge,f)
	Art.camp(parent,refuge+f.LookVector*8-f.RightVector*3)
	local v=Atlas.trails[i].view
	Build.grotto(parent,C.at(i,v.stop,v.side,0,v.along),f,-1,true)
end
function U.summit.dress(parent,terrain,i,rng)
	local f=C.frame(i)
	local garden=C.at(i,5,0,-0.7,4)
	L.island(terrain,garden,32,30,33,grass,281)
	for j=1,3 do
		local p=C.at(i,5,-10-j*2.3,-0.4,j*6-11)
		Art.tree(parent,p,12+j*1.8,"cherry",rng)
		Art.fern(parent,p+f.RightVector*2.4,2.3,rng)
	end
	for j=1,5 do
		local side=if j%2==0 then 1 else -1
		local p=C.at(i,j,side*13,0,4)
		Art.tree(parent,p,16+j%3*3,"cherry",rng)
		Art.fern(parent,C.at(i,j,side*9,0,6),2.3,rng)
		local island=C.at(i,j,-side*(34+j*2),-1,9)
		L.island(terrain,island,13,14,20,grass,j+141)
		Art.tree(parent,island,13+j%3*2.4,"cherry",rng)
		cloudBank(parent,island-up*27,rng)
		if j%2==0 then
			local lip=island+f.LookVector*9
			L.pool(terrain,island+up*0.15,9,14,4,f)
			Art.waterfall(parent,lip-up*27,27,6.5,f.RightVector,j==2)
		end
	end
	Build.arch(parent,C.at(i,1,0,0,4),f,false)
	Build.arch(parent,C.at(i,5,0,0,3),f,true)
	Build.deck(parent,C.at(i,5,7,0.2,7),f)
	local far=C.at(i,5,-8,0,9)
	Art.camp(parent,far)
	peak(terrain,i,-142,-58,143,48,53,91,158)
	peak(terrain,i,-182,-61,237,46,39,85,159)
end
return U
