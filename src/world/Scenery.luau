local SoundService = game:GetService("SoundService")
local Atlas = require(game.ReplicatedStorage.Clouds.Atlas)
local S = require(script.Parent.Stonework)
local Scenery = {}
local up = Vector3.yAxis
local wood, slate, grass = Enum.Material.Wood, Enum.Material.Slate, Enum.Material.Grass
local rgb = Color3.fromRGB

function Scenery.tree(parent, p, scale, kind, rng)
	local m = S.model(parent, if kind == "cherry" then "Mountain cherry" elseif kind == "pine" then "Silver fir" else "River alder")
	local h = scale
	local lean = Vector3.new(rng:NextNumber(-2,2), 0, rng:NextNumber(-2,2)) * h/22
	local tint = rng:NextNumber(0, 1)
	local leaf = if kind == "cherry" then rgb(209,151,159):Lerp(rgb(245,209,200),tint)
		elseif kind == "pine" then rgb(48,78,69):Lerp(rgb(75,102,85),tint)
		else rgb(57,95,65):Lerp(rgb(108,135,73),tint)
	local fork = p + up*h*0.57 + lean
	S.rod(m, "Trunk", p-up*1.5, fork, h*0.058, S.bark, wood, false)
	if kind == "pine" then
		for j=1,4 do
			local radius = h*(0.65-j*0.11)
			S.ball(m,"Needle whorl",p+up*h*(0.3+j*0.147)+lean,Vector3.new(radius*1.25,h*0.35,radius),leaf,grass,false)
		end
		for j=1,7 do
			local a=j*2.4
			local radius=h*(0.31-j*0.021)
			local start=p+up*(h*(0.33+j*0.066))+lean
			local tip=start+Vector3.new(math.cos(a)*radius,-h*0.065,math.sin(a)*radius)
			S.rod(m,"Fir bough",start,tip,0.16,S.bark,wood,false)
			S.ball(m,"Needled tip",start:Lerp(tip,0.78),Vector3.new(radius*1.25,h*0.12,h*0.14),leaf,grass,false,CFrame.Angles(0,-a,-0.18))
		end
	else
		local phase = rng:NextNumber(0, math.pi*2)
		for j=1,4 do
			local a = phase + j*2.4
			local spread = if j==4 then h*0.08 else h*0.27
			local tip = fork + Vector3.new(math.cos(a)*spread,h*(if j==4 then 0.42 else 0.18+j*0.037),math.sin(a)*spread)
			S.rod(m,"Bough",fork-up*h*0.08,tip,h*0.026,S.bark,wood,false)
			S.ball(m,"Crown",tip,Vector3.new(h*0.56,h*0.34,h*0.53),leaf:Lerp(rgb(189,178,117),j*0.026),grass,false,CFrame.Angles(0,a,0.16))
		end
	end
	return m
end

function Scenery.fern(parent, p, size, rng)
	local phase = rng:NextNumber(-3,3)
	for j=1,5 do
		local a = phase+j*2.4
		local cf = CFrame.new(p)*CFrame.Angles(0,a,0)*CFrame.new(0,size*0.45,-size*0.35)*CFrame.Angles(math.rad(-43),0,0)
		S.part(parent,"Fern frond",Vector3.new(size*0.24,size*1.35,size*0.13),cf,rgb(93+j*4,130+j*3,77),grass,false,Enum.PartType.Ball)
	end
end

function Scenery.bench(parent, p, facing, registerSeat)
	local m = S.model(parent,"Overlook bench")
	local cf = CFrame.lookAt(p,p+facing)
	for _,x in {-3,3} do
		S.part(m,"Stone footing",Vector3.new(1.1,2.0,2.25),cf*CFrame.new(x,0.75,0),S.rock,slate,true)
	end
	for _,z in {-0.65,0.65} do
		S.part(m,"Cedar slat",Vector3.new(9,0.35,1.18),cf*CFrame.new(0,1.75,z),S.wood,Enum.Material.WoodPlanks,true)
	end
	S.part(m,"Back rail",Vector3.new(9,0.85,0.36),cf*CFrame.new(0,3.15,1.22),S.wood,wood,true)
	for _,x in {-3.6,3.6} do
		S.part(m,"Back upright",Vector3.new(0.31,2.7,0.32),cf*CFrame.new(x,2.2,1.2),S.bark,wood,true)
	end
	for _,x in {-2.35,2.35} do
		local seat=Instance.new("Seat")
		seat.Name,seat.Size,seat.CFrame="Seat",Vector3.new(2.15,0.24,1.7),cf*CFrame.new(x,1.99,0)
		seat.Anchored,seat.Transparency,seat.CanCollide,seat.CanTouch=true,1,false,false
		seat.Parent=m
		registerSeat(seat,S.prompt(seat,"Sit","Overlook bench"))
	end
end

function Scenery.crystal(parent, p, scale, color, name)
	local m = S.model(parent,name or "Mineral vein")
	for j=1,3 do
		local f = CFrame.new(p)*CFrame.Angles(0,j*2.26,0)*CFrame.new(j==1 and 0 or scale*0.5,0,0)
			*CFrame.Angles(0,0,j==1 and 0.06 or -0.32)
		local h = (1.8-j*0.27)*scale
		local core = S.part(m,"Quartz",Vector3.new(scale*0.46,h,scale*0.46),f*CFrame.new(0,h*0.49,0),color,Enum.Material.Glass,false)
		core.Transparency=0.1
		S.part(m,"Luminous inclusion",Vector3.new(scale*0.18,h*0.81,scale*0.18),f*CFrame.new(0,h*0.54,0),color,Enum.Material.Neon,false)
		for _,side in {-1,1} do
			local facet=Instance.new("WedgePart")
			facet.Name,facet.Size="Terminated facet",Vector3.new(scale*0.46,scale*0.47,scale*0.23)
			facet.Color,facet.Material=color,Enum.Material.Glass
			facet.Anchored,facet.CanCollide,facet.CanTouch,facet.CanQuery=true,false,false,false
			facet.CFrame=f*CFrame.new(0,h+scale*0.19,side*scale*0.115)*CFrame.Angles(0,side==1 and math.pi or 0,0)
			facet.Parent=m
		end
		if j==1 then m.PrimaryPart=core; S.lamp(core,color,math.min(14,scale*3),0.35) end
	end
	return m
end

function Scenery.marker(parent, p, text, facing)
	local m=S.model(parent,"Waymark • "..text)
	local cf=CFrame.lookAt(p,p+facing)
	S.part(m,"Cedar post",Vector3.new(0.76,5.3,0.76),cf*CFrame.new(0,2.35,0),S.bark,wood,true)
	local plaque=S.part(m,"Enamel plate",Vector3.new(5.7,1.65,0.31),cf*CFrame.new(0,4.52,-0.21),rgb(53,76,66),Enum.Material.Metal,false)
	local gui=Instance.new("SurfaceGui")
	gui.Face,gui.SizingMode,gui.PixelsPerStud,gui.Parent=Enum.NormalId.Front,Enum.SurfaceGuiSizingMode.PixelsPerStud,42,plaque
	local label=Instance.new("TextLabel")
	label.BackgroundTransparency,label.Size,label.Text,label.TextColor3=1,UDim2.fromScale(1,1),text,rgb(248,231,192)
	label.FontFace,label.TextScaled,label.Parent=Font.fromEnum(Enum.Font.Garamond),true,gui
	local lamp=S.ball(m,"Amber waylight",(cf*CFrame.new(0,5.25,0)).Position,Vector3.new(0.6,0.63,0.6),S.gold,Enum.Material.Neon,false)
	S.lamp(lamp,S.gold,10,0.6)
end

function Scenery.particles(part, name, color, size, rate, speed, lifetime, texture)
	local emitter=Instance.new("ParticleEmitter")
	emitter.Name,emitter.Texture=name,texture or "rbxasset://textures/particles/smoke_main.dds"
	emitter.Color,emitter.Rate,emitter.Lifetime=ColorSequence.new(color),rate,NumberRange.new(lifetime*0.7,lifetime)
	emitter.Speed,emitter.Size=NumberRange.new(speed*0.55,speed),NumberSequence.new({
		NumberSequenceKeypoint.new(0,size*0.28),NumberSequenceKeypoint.new(0.65,size),NumberSequenceKeypoint.new(1,size*1.22)})
	emitter.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.16,0.45),
		NumberSequenceKeypoint.new(0.72,0.64),NumberSequenceKeypoint.new(1,1)})
	emitter.SpreadAngle,emitter.Rotation,emitter.LightInfluence=Vector2.new(28,28),NumberRange.new(-30,30),0.65
	emitter:SetAttribute("FullRate",rate)
	emitter.Parent=part
	emitter:AddTag("ScenicParticles")
	return emitter
end

function Scenery.anchor(parent,name,p)
	local part=S.part(parent,name,Vector3.one,CFrame.new(p),S.rock,slate,false)
	part.Transparency,part.CastShadow=1,false
	return part
end
function Scenery.sound(part, name, asset, level, range)
	local sound=Instance.new("Sound")
	sound.Name,sound.SoundId,sound.Volume,sound.Looped=name,asset,level,true
	sound.RollOffMode,sound.RollOffMinDistance,sound.RollOffMaxDistance=Enum.RollOffMode.InverseTapered,9,range
	sound.SoundGroup,sound.Parent=SoundService.Landscape,part
	sound:Play()
end

function Scenery.waterfall(parent, toe, height, width, right, withSound)
	local m=S.model(parent,"Water veil")
	local normal=right:Cross(up).Unit
	local color=rgb(179,219,215)
	for j=1,5 do
		local lane=(j-3)*width/5
		local high=Scenery.anchor(m,"Spring",toe+up*height+right*lane-normal*2)
		local low=Scenery.anchor(m,"Plunge",toe+right*(lane*1.13)+normal*1.2)
		local a,b=S.attachment(high),S.attachment(low)
		local ribbon=Instance.new("Beam")
		ribbon.Name,ribbon.Attachment0,ribbon.Attachment1="Falling water",a,b
		ribbon.Width0,ribbon.Width1,ribbon.FaceCamera=width*0.25,width*0.31,true
		ribbon.Color=ColorSequence.new(rgb(115,180,182),rgb(223,239,229))
		ribbon.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.43),NumberSequenceKeypoint.new(0.84,0.19),NumberSequenceKeypoint.new(1,0.72)})
		ribbon.Texture="rbxasset://textures/particles/smoke_main.dds"
		ribbon.TextureMode,ribbon.TextureLength,ribbon.TextureSpeed=Enum.TextureMode.Wrap,8+j,1.9+j*0.13
		ribbon.LightInfluence,ribbon.LightEmission,ribbon.Parent=0.55,0.16,high
		if j%2==1 then Scenery.particles(low,"Spindrift",color,width*0.48,4,4,2.3) end
	end
	if withSound then Scenery.sound(Scenery.anchor(m,"Cascade ambience",toe),"Cascade",Atlas.audio.falls,0.48,125) end
end

function Scenery.camp(parent,p)
	local m=S.model(parent,"Ember circle")
	for j=1,8 do
		local a=j*math.pi/4
		S.ball(m,"Fire stone",p+Vector3.new(math.cos(a)*1.6,0.35,math.sin(a)*1.6),Vector3.new(1.05,0.85,1),S.rock,slate,true)
	end
	for j=1,3 do
		local d=Vector3.new(math.cos(j*2.1),0,math.sin(j*2.1))
		S.rod(m,"Split log",p-d*1.35+up*0.35,p+d*1.35+up*0.55,0.29,S.bark,wood,false)
	end
	local coal=Scenery.anchor(m,"Hearth",p+up*0.7)
	local fire=Instance.new("Fire")
	fire.Size,fire.Heat,fire.Color,fire.SecondaryColor,fire.Parent=2.6,3,rgb(245,169,85),rgb(188,81,45),coal
	S.lamp(coal,rgb(255,173,100),14,1.4)
end
return Scenery
