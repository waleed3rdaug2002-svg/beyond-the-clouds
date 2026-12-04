local Run=game:GetService("RunService")
local Lighting=game:GetService("Lighting")
local Sound=game:GetService("SoundService")
local Tags=game:GetService("CollectionService")
local Atlas=require(game.ReplicatedStorage.Clouds.Atlas)
local A={}
local rgb=Color3.fromRGB
local palettes={
	forest={rgb(204,222,208),rgb(131,152,153),rgb(251,244,223),0.30,0},
	valley={rgb(195,224,224),rgb(110,154,165),rgb(233,249,245),0.31,-0.6},
	sky={rgb(246,221,182),rgb(177,140,132),rgb(255,231,197),0.23,1.65},
	mountain={rgb(208,223,239),rgb(132,147,174),rgb(226,239,255),0.34,-0.5},
	summit={rgb(255,231,196),rgb(188,152,157),rgb(255,236,211),0.24,1.55},
}
local function sound(name,asset,group,volume)
	local s=Instance.new("Sound")
	s.Name,s.SoundId,s.SoundGroup,s.Looped,s.Volume=name,asset,group,true,volume
	s.Parent=Sound; s:Play(); return s
end
function A.new()
	sound("Secret Waterfall",Atlas.audio.score,Sound.Score,0.38)
	local birds=sound("Morning birds",Atlas.audio.birds,Sound.Landscape,0.24)
	local wind=sound("Wind in the trees",Atlas.audio.wind,Sound.Landscape,0.1)
	local carrier=Instance.new("Part")
	carrier.Name,carrier.Transparency,carrier.Anchored,carrier.CanCollide,carrier.CanTouch,carrier.CanQuery="Local weather",1,true,false,false,false
	carrier.Size,carrier.Parent=Vector3.new(50,1,50),workspace
	local rain=Instance.new("ParticleEmitter")
	rain.Name,rain.EmissionDirection,rain.Speed="Rain",Enum.NormalId.Bottom,NumberRange.new(45,55)
	rain.Texture="rbxasset://textures/particles/sparkles_main.dds"
	rain.Color,rain.Transparency,rain.LightInfluence=ColorSequence.new(rgb(177,201,209)),NumberSequence.new(0.62),0.8
	rain.Orientation,rain.Squash=Enum.ParticleOrientation.VelocityParallel,NumberSequence.new(-0.86)
	rain.Size,rain.Lifetime,rain.Rate,rain.Parent=NumberSequence.new(0.3),NumberRange.new(0.75,1),0,carrier
	local snow=rain:Clone()
	snow.Name,snow.Speed,snow.Squash,snow.Size="Snow",NumberRange.new(4,8),NumberSequence.new(0),NumberSequence.new(0.18)
	snow.Lifetime,snow.SpreadAngle,snow.Acceleration,snow.Parent=NumberRange.new(3,4.5),Vector2.new(20,20),Vector3.new(0.6,-0.5,0),carrier
	local petals=snow:Clone()
	petals.Name,petals.Color,petals.Squash,petals.RotSpeed="Blossom",ColorSequence.new(rgb(247,180,183)),NumberSequence.new(0.4),NumberRange.new(-90,110)
	petals.Texture,petals.Size,petals.Parent="rbxasset://textures/particles/smoke_main.dds",NumberSequence.new(0.44),carrier
	local self={trail=1,quality=2,focus=false,weather="Clear"}
	local bell=Instance.new("Sound")
	bell.Name,bell.SoundId,bell.SoundGroup,bell.Volume,bell.PlaybackSpeed="Summit bell",Atlas.audio.bell,Sound.Landscape,0.56,0.76
	bell.Parent=Sound
	function self:celebrate()
		bell:Play()
		petals:Emit(if self.quality==1 then 14 else 36)
	end
	local air,film=Lighting:WaitForChild("Air"),Lighting:WaitForChild("Film")
	local density,mixClock=air.Density,0
	local qualityFactor={0.32,0.68,1}
	local function apply(e)
		if e:IsA("ParticleEmitter") then e.Rate=(e:GetAttribute("FullRate") or 4)*qualityFactor[self.quality] end
	end
	Tags:GetInstanceAddedSignal("ScenicParticles"):Connect(apply)
	function self:graphics(n)
		self.quality=n
		Lighting.GlobalShadows=n~=1
		Lighting.Sunlight.Enabled=n~=1; Lighting.Halation.Enabled=n~=1
		Lighting.PortraitFocus.Enabled=n==3 and self.focus
		for _,e in Tags:GetTagged("ScenicParticles") do apply(e) end
	end
	function self:portrait(on) self.focus=on; Lighting.PortraitFocus.Enabled=on and self.quality==3 end
	local t=0
	Run.Heartbeat:Connect(function(dt)
		local cam=workspace.CurrentCamera
		if not cam then return end
		carrier.CFrame=CFrame.new(cam.CFrame.Position+Vector3.new(0,16,0))
		t+=dt; if t<0.25 then return end
		local k=1-math.exp(-t*0.65); t=0
		local trail=Atlas.trails[self.trail]
		local pal=palettes[trail.kind]
		local now=workspace:GetServerTimeNow()
		local elapsed=math.max(0,now-(workspace:GetAttribute("WeatherEpoch") or now))
		self.weather=trail.weather[math.floor(elapsed/92)%#trail.weather+1]
		local fog=self.weather=="Mist" or self.weather=="Snow"
		density+=(pal[4]+(fog and 0.105 or 0)-density)*k
		air.Density=density; air.Color=air.Color:Lerp(pal[1],k); air.Decay=air.Decay:Lerp(pal[2],k)
		air.Haze+=((fog and 2.5 or 1.12)-air.Haze)*k
		film.TintColor=film.TintColor:Lerp(pal[3],k)
		mixClock+=(pal[5]-mixClock)*k
		Lighting.ClockTime=(15.7+24*elapsed/Atlas.dayLength+mixClock)%24
		local daylight=math.clamp((math.cos((Lighting.ClockTime-13)*math.pi/12)+0.68)*1.2,0,1)
		birds.Volume+=(((trail.kind=="forest" or trail.kind=="valley" or trail.kind=="summit") and 0.27*daylight or 0)-birds.Volume)*k
		wind.Volume+=((self.trail>=3 and 0.42 or 0.1)-wind.Volume)*k
		local cover=workspace:Raycast(cam.CFrame.Position+Vector3.yAxis*2,Vector3.yAxis*38)
		local factor=if cover then 0 else qualityFactor[self.quality]
		rain.Rate=if self.weather=="Rain" then 92*factor else 0
		snow.Rate=if self.weather=="Snow" then 36*factor else 0
		petals.Rate=if trail.kind=="summit" then 13*factor else 0
	end)
	self:graphics(2)
	return self
end
return A
