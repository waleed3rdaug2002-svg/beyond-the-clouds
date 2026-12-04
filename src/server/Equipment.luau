local Equipment={}
function Equipment.apply(character,data,stats)
	local root=character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local old=character:FindFirstChild("Hiking gear")
	if old then old:Destroy() end
	for _,name in {"WispUpper","WispLower"} do
		local a=root:FindFirstChild(name)
		if a then a:Destroy() end
	end
	local gear=Instance.new("Folder")
	gear.Name,gear.Parent="Hiking gear",character
	if data.aura and stats.canAura then
		local a,b=Instance.new("Attachment"),Instance.new("Attachment")
		a.Name,a.Position,a.Parent="WispUpper",Vector3.new(0,0.65,0.65),root
		b.Name,b.Position,b.Parent="WispLower",Vector3.new(0,-0.55,0.65),root
		local t=Instance.new("Trail")
		t.Name,t.Attachment0,t.Attachment1="River wisp",a,b
		t.Lifetime,t.MinLength,t.FaceCamera,t.LightEmission=0.57,0.18,true,0.35
		t.Color=ColorSequence.new(Color3.fromRGB(196,228,186),Color3.fromRGB(105,172,172))
		t.Transparency=NumberSequence.new(0.43,1)
		t.Parent=gear
	end
	local torso=character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	if data.compass and stats.canCompass and torso then
		local function pin(name,radius,thick,tint,offset)
			local p=Instance.new("Part")
			p.Name,p.Shape,p.Size=name,Enum.PartType.Cylinder,Vector3.new(thick,radius,radius)
			p.Color,p.Material,p.Massless=tint,Enum.Material.Metal,true
			p.CanCollide,p.CanTouch,p.CanQuery=false,false,false
			p.CFrame=torso.CFrame*CFrame.new(0.47,0.25,-torso.Size.Z/2-offset)*CFrame.Angles(0,math.pi/2,0)
			p.Parent=gear
			local weld=Instance.new("WeldConstraint")
			weld.Part0,weld.Part1,weld.Parent=torso,p,p
		end
		pin("Survey compass",0.43,0.10,Color3.fromRGB(211,172,98),0.06)
		pin("Enamel dial",0.31,0.055,Color3.fromRGB(52,91,81),0.13)
	end
end
return Equipment
