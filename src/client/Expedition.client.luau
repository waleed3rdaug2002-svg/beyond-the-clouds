local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local Core=game:GetService("StarterGui")
local Prompts=game:GetService("ProximityPromptService")
local Sound=game:GetService("SoundService")
local Tags=game:GetService("CollectionService")
local Atlas=require(RS.Clouds.Atlas)
local C=require(RS.Clouds.Coordinates)
local Interface=require(script.Parent.Interface)
local Traversal=require(script.Parent.Traversal)
local air=require(script.Parent.Atmospherics).new()
require(script.Parent.Wildlife).start(air)
local p=Players.LocalPlayer
local action,update=RS.JourneyNetwork.Action,RS.JourneyNetwork.Update
local mode="menu"
local packet,ui,move
local began=false
local startShot=os.clock()
local levels={0,0.35,0.65,1}
local pref={music=3,sound=3,quality=2,camera=1}
local qualityNames={"Light","Balanced","Cinematic"}
local controls=require(p:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls()
local savedCore={}
local touchEnabled,mouseIcon
local function coreVisible(show)
	local g=p:FindFirstChild("PlayerGui")
	local touch=g and g:FindFirstChild("TouchGui")
	if not show then
		mouseIcon=UIS.MouseIconEnabled; UIS.MouseIconEnabled=false
		table.clear(savedCore)
		for _,t in Enum.CoreGuiType:GetEnumItems() do
			if t~=Enum.CoreGuiType.All then
				local ok,value=pcall(Core.GetCoreGuiEnabled,Core,t)
				if ok then savedCore[t]=value; pcall(Core.SetCoreGuiEnabled,Core,t,false) end
			end
		end
		if touch then touchEnabled=touch.Enabled; touch.Enabled=false end
	else
		if mouseIcon~=nil then UIS.MouseIconEnabled=mouseIcon end
		for t,v in savedCore do pcall(Core.SetCoreGuiEnabled,Core,t,v) end
		if touch and touchEnabled~=nil then touch.Enabled=touchEnabled end
	end
end
local function inputMode()
	local walking=mode=="play" and not ui.page
	if walking then controls:Enable() else controls:Disable() end
	Prompts.Enabled=walking
	if not walking and move then move.release(); move.sprint(false) end
end
local function setMode(nextMode)
	if mode=="photo" or mode=="film" then coreVisible(true) end
	mode=nextMode
	ui:mode(mode)
	if mode=="photo" or mode=="film" then coreVisible(false) end
	air:portrait(mode=="photo" or mode=="film" or mode=="menu")
	local cam=workspace.CurrentCamera
	if cam then
		if mode=="menu" or mode=="film" then
			cam.CameraType=Enum.CameraType.Scriptable; startShot=os.clock()
		else
			cam.CameraType=Enum.CameraType.Custom
			local hum=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
			if hum then cam.CameraSubject=hum end
			p.CameraMode=if pref.camera==2 then Enum.CameraMode.LockFirstPerson else Enum.CameraMode.Classic
			cam.FieldOfView=70
		end
	end
	inputMode()
end
local function play()
	if not packet then return end
	local first=not began
	if first then began=true; action:FireServer("play") end
	setMode("play")
	if first and packet.data.trail==1 and packet.data.stop==1 then ui:notify("Follow the amber waylights to Otter Ford.") end
end
local function page(name)
	if mode=="film" or mode=="photo" then return end
	ui:showPage(name); inputMode()
end
local function close()
	ui:closePage(); inputMode()
end
local function photo()
	if mode=="play" then setMode("photo") elseif mode=="photo" then setMode("play") end
end
local function setting(key)
	if key=="music" or key=="sound" then
		pref[key]=pref[key]%#levels+1
		local group=if key=="music" then Sound.Score else Sound.Landscape
		group.Volume=levels[pref[key]]
	elseif key=="quality" then
		pref.quality=pref.quality%3+1; air:graphics(pref.quality)
	elseif key=="camera" then
		pref.camera=3-pref.camera
		if mode=="play" then p.CameraMode=if pref.camera==2 then Enum.CameraMode.LockFirstPerson else Enum.CameraMode.Classic end
	end
end
ui=Interface.new({
	play=play,page=page,close=close,photo=photo,setting=setting,menu=function() setMode("menu") end,
	travel=function(i) play(); action:FireServer("travel",i) end,
	recover=function() play(); action:FireServer("recover") end,
	sprint=function() if move then move.sprint() end end,jump=function() if move then move.jump() end end,
	gear=function(key) if not began then began=true; action:FireServer("play") end; action:FireServer("gear",key) end,
	endFilm=function() setMode("play") end,
	settings=function() return {music=math.round(levels[pref.music]*100).."%",sound=math.round(levels[pref.sound]*100).."%",
		quality=qualityNames[pref.quality],camera=if pref.camera==2 then "First person" else "Third person"} end,
})
move=Traversal.new(function() return mode=="play" and not ui.page end,action)
local function crystal(model)
	if not packet then return end
	local collected=packet.data.crystals[model:GetAttribute("GemId")]==true
	for _,o in model:GetDescendants() do
		if o:IsA("BasePart") then o.LocalTransparencyModifier=if collected then 0.73 else 0
		elseif o:IsA("ProximityPrompt") or o:IsA("PointLight") then o.Enabled=not collected end
	end
end
Tags:GetInstanceAddedSignal("JournalCrystal"):Connect(crystal)
update.OnClientEvent:Connect(function(kind,value)
	if kind=="journal" then
		packet=value; air.trail=value.data.trail; ui:update(value)
		for _,m in Tags:GetTagged("JournalCrystal") do crystal(m) end
		if value.notice then ui:notify(value.notice) end
	elseif kind=="award" then ui:notify("◆  "..value)
	elseif kind=="summit" then setMode("film"); air:celebrate() end
end)
UIS.InputBegan:Connect(function(input,processed)
	if UIS:GetFocusedTextBox() then return end
	local key=input.KeyCode
	if key==Enum.KeyCode.ButtonB then
		if mode=="photo" or mode=="film" then setMode("play") elseif ui.page then close() end
		return
	end
	if processed then return end
	if key==Enum.KeyCode.P then photo()
	elseif key==Enum.KeyCode.J or key==Enum.KeyCode.ButtonY then
		if ui.page then close() elseif mode=="play" then page("Trail Selection") end
	elseif key==Enum.KeyCode.V and mode=="play" then setting("camera") end
end)
UIS.TouchTap:Connect(function(points) if mode=="photo" and #points>=2 then photo() end end)
local bearings={"↑","↗","→","↘","↓","↙","←","↖"}
local nextBearing=0
Run:BindToRenderStep("CloudsVista",Enum.RenderPriority.Camera.Value+1,function()
	local cam=workspace.CurrentCamera
	if not cam or not packet then return end
	local t=os.clock()-startShot
	if mode=="menu" then
		local i,n=packet.data.trail,packet.data.stop
		local from=C.at(i,n,24+math.sin(t*0.075)*6,14,-24+math.sin(t*0.05)*3)
		cam.CameraType=Enum.CameraType.Scriptable; cam.FieldOfView=54
		cam.CFrame=CFrame.lookAt(from,C.at(i,n,-2,4,33))
	elseif mode=="film" then
		local i=#Atlas.trails; local n=#Atlas.trails[i].stops
		local f=math.clamp(t/9,0,1); local eased=f*f*(3-2*f)
		local pos=C.at(i,n,20-64*eased,13+27*eased,-23+45*eased)
		local focus=C.at(i,n,0,4,0):Lerp(C.at(2,3),0.16*eased)
		cam.CFrame=CFrame.lookAt(pos,focus); cam.FieldOfView=57+8*eased
		if t>11 then setMode("play") end
	elseif mode=="play" and os.clock()>=nextBearing then
		nextBearing=os.clock()+0.23
		local i,n=packet.data.trail,packet.data.stop+1
		if n>#Atlas.trails[i].stops then i,n=i+1,1 end
		local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if not Atlas.trails[i] then ui:wayfinder("Summit reached")
		elseif root then
			local delta=C.at(i,n)-root.Position
			local ahead=cam.CFrame.LookVector
			local yaw=math.atan2(delta.X,-delta.Z)-math.atan2(ahead.X,-ahead.Z)
			local arrow=bearings[(math.floor(yaw/(math.pi/4)+0.5)%8)+1]
			ui:wayfinder(arrow.."  "..Atlas.trails[i].stops[n][1])
		end
	end
end)
setMode("menu")
repeat action:FireServer("sync"); task.wait(0.75) until packet and workspace:GetAttribute("JourneyReady")
p:SetAttribute("FieldGuideReady",true)
