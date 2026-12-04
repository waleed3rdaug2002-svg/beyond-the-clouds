local Players=game:GetService("Players")
local Tween=game:GetService("TweenService")
local UIS=game:GetService("UserInputService")
local Atlas=require(game.ReplicatedStorage.Clouds.Atlas)
local UI={}
local rgb=Color3.fromRGB
local ink,paper,dim,green,gold=rgb(25,46,43),rgb(247,241,219),rgb(188,206,188),rgb(58,86,73),rgb(227,197,135)
local serif,sans=Enum.Font.Garamond,Enum.Font.GothamMedium
local function node(class,parent,props)
	local item=Instance.new(class)
	for k,v in props do item[k]=v end
	item.Parent=parent
	return item
end
local function corner(obj,r) node("UICorner",obj,{CornerRadius=UDim.new(0,r)}) end
local function label(parent,value,x,y,w,h,size,font,color)
	return node("TextLabel",parent,{Text=value,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),TextSize=size,
		Font=font or sans,TextColor3=color or paper,TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1})
end
local function button(parent,value,x,y,w,h,callback,primary)
	local b=node("TextButton",parent,{Text=value,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
		BackgroundColor3=if primary then paper else green,BackgroundTransparency=if primary then 0 else 0.18,
		BorderSizePixel=0,TextColor3=if primary then ink else paper,Font=sans,TextSize=14,AutoButtonColor=true,Selectable=true})
	corner(b,7)
	b.Activated:Connect(callback)
	return b
end
local function frame(parent,name,x,y,w,h,color,alpha)
	return node("Frame",parent,{Name=name,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
		BackgroundColor3=color or ink,BackgroundTransparency=alpha or 0,BorderSizePixel=0})
end
local function full(parent,name,color,alpha)
	return node("Frame",parent,{Name=name,Size=UDim2.fromScale(1,1),BackgroundColor3=color,BackgroundTransparency=alpha,BorderSizePixel=0})
end
function UI.new(actions)
	local player=Players.LocalPlayer
	local gui=player:WaitForChild("PlayerGui"):WaitForChild("FieldJournal")
	gui.ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets
	local menu=full(gui,"Field guide",ink,0.12)
	local grad=node("UIGradient",menu,{Rotation=0})
	grad.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.03),NumberSequenceKeypoint.new(0.4,0.23),NumberSequenceKeypoint.new(1,1)})
	local cover=frame(menu,"Cover",0,0,355,369,ink,1)
	cover.AnchorPoint,cover.Position=Vector2.new(0,0.5),UDim2.new(0.07,0,0.51,0)
	local insignia=frame(cover,"Compass rose",6,4,18,18,gold,1)
	insignia.Rotation=45
	node("UIStroke",insignia,{Color=gold,Thickness=1.6})
	frame(insignia,"Needle",7,3,3,12,gold,0)
	local region=label(cover,"FERNWOOD WATERSHED",41,-1,300,30,12,sans,gold)
	label(cover,"Beyond the",0,31,355,70,67,serif)
	label(cover,"Clouds",0,92,355,79,82,serif)
	local station=label(cover,"Emerald Forest   /   Fernwood Gate",3,180,345,38,15,sans,dim)
	local play=button(cover,"Play",0,240,280,45,actions.play,true)
	play.Modal=true
	button(cover,"Trail Selection",0,295,139,39,function() actions.page("Trail Selection") end)
	button(cover,"Settings",148,295,132,39,function() actions.page("Settings") end)
	local credits=button(cover,"Credits",0,342,75,27,function() actions.page("Credits") end)
	credits.BackgroundTransparency,credits.TextXAlignment=1,Enum.TextXAlignment.Left
	local coverScale=node("UIScale",cover,{})

	local shade=full(gui,"Journal shade",rgb(12,25,25),0.34)
	shade.Visible,shade.ZIndex,shade.Active=false,10,true
	local panel=frame(shade,"Journal page",0,0,380,406,ink,0.035)
	panel.AnchorPoint,panel.Position=Vector2.new(0.5,0.5),UDim2.fromScale(0.5,0.52)
	corner(panel,13)
	node("UIStroke",panel,{Color=rgb(119,141,118),Transparency=0.48,Thickness=1})
	local panelScale=node("UIScale",panel,{})
	local heading=label(panel,"",22,12,290,44,31,serif)
	button(panel,"Close",297,19,65,32,actions.close).Modal=true
	local list=node("ScrollingFrame",panel,{Name="Page contents",Position=UDim2.fromOffset(18,67),Size=UDim2.fromOffset(346,323),
		BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.fromOffset(0,0),ScrollBarThickness=3,ScrollBarImageColor3=dim,
		ScrollingDirection=Enum.ScrollingDirection.Y,ClipsDescendants=true})
	local hud=full(gui,"Trail instruments",ink,1)
	hud.Visible=false
	local plate=frame(hud,"Route",14,54,209,85,ink,0.17); corner(plate,9)
	local trailName=label(plate,"Emerald Forest",13,4,184,27,23,serif)
	local nextStop=label(plate,"",13,32,181,18,12,sans,paper)
	local progress=label(plate,"",13,52,181,15,11,sans,dim)
	local ticks={}
	for i=1,5 do ticks[i]=frame(plate,"Station",13+(i-1)*37,73,32,3,gold,0) end
	local journal=button(hud,"Journal",0,0,78,36,function() actions.page("Trail Selection") end)
	journal.AnchorPoint,journal.Position=Vector2.new(1,0),UDim2.new(1,-14,0,55)
	local photo=button(hud,"Photo",0,0,66,32,actions.photo)
	photo.AnchorPoint,photo.Position=Vector2.new(1,0),UDim2.new(1,-14,0,96)
	local touch=frame(hud,"Touch actions",0,0,75,90,ink,1)
	touch.AnchorPoint,touch.Position,touch.Visible=Vector2.new(1,1),UDim2.new(1,-12,1,-154),UIS.TouchEnabled
	button(touch,"Sprint",0,0,74,36,actions.sprint)
	button(touch,"Climb / ×2",0,43,74,36,actions.jump)
	local toast=label(gui,"",0,0,325,42,15,sans,paper)
	toast.AnchorPoint,toast.Position,toast.BackgroundColor3,toast.BackgroundTransparency=Vector2.new(0.5,0),UDim2.new(0.5,0,0,51),ink,0.1
	toast.Visible,toast.TextXAlignment,toast.TextWrapped,toast.ZIndex=false,Enum.TextXAlignment.Center,true,4; corner(toast,8)
	local story=full(gui,"Summit dedication",ink,1); story.Visible,story.ZIndex=false,12
	local upper=frame(story,"Top matte",0,0,0,0,ink,0)
	upper.Size=UDim2.fromScale(1,0.12)
	local lower=frame(story,"Bottom matte",0,0,0,0,ink,0)
	lower.Size,lower.Position=UDim2.fromScale(1,0.16),UDim2.fromScale(0,0.84)
	local line=node("TextLabel",story,{Text="Heaven’s Summit",Font=serif,TextColor3=paper,TextScaled=true,BackgroundTransparency=1,
		AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.68),Size=UDim2.fromScale(0.74,0.115)})
	node("UITextSizeConstraint",line,{MaxTextSize=64})
	local skip=button(lower,"Return to the garden",0,0,190,36,actions.endFilm)
	skip.Modal=true
	skip.AnchorPoint,skip.Position=Vector2.new(0.5,0.5),UDim2.fromScale(0.5,0.5)
	local function layout()
		local size=gui.AbsoluteSize
		if size.X<1 then return end
		coverScale.Scale=math.clamp(math.min((size.X-32)/355,(size.Y-48)/369),0.65,1.24)
		panelScale.Scale=math.clamp(math.min((size.X-18)/380,(size.Y-28)/406),0.58,1.2)
		plate.Size=UDim2.fromOffset(209,85)
		touch.Position=if size.Y<470 then UDim2.new(1,-116,1,-26) else UDim2.new(1,-12,1,-154)
		toast.Position=UDim2.new(0.5,0,0,if size.X<760 then 146 else 50)
		toast.Size=UDim2.fromOffset(math.min(325,size.X-20),42)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout); layout()
	local self={screen=gui,page=nil}
	function self:wayfinder(text) nextStop.Text=text end
	local packet
	function self:update(s)
		packet=s
		local d=s.data; local t=Atlas.trails[d.trail]
		region.Text=string.upper(t.region)
		station.Text=t.name.."   /   "..t.stops[d.stop][1]
		play.Text=if s.stats.percent>0 then "Continue journey" else "Play"
		trailName.Text=t.name
		progress.Text=string.format("%d / %d stations    ·    %d crystals",d.stop,#t.stops,s.stats.gems)
		for i,tick in ticks do tick.BackgroundColor3=if i<=d.best[d.trail] then rgb(table.unpack(t.accent)) else green end
		if self.page then self:showPage(self.page) end
	end
	function self:mode(mode)
		menu.Visible,hud.Visible,shade.Visible,story.Visible=mode=="menu",mode=="play",false,mode=="film"
		self.page=nil
		if mode~="play" then toast.Visible=false end
	end
	function self:showPage(name)
		local opening=not shade.Visible
		self.page=name; heading.Text=name; shade.Visible=true
		if opening then
			panel.Position=UDim2.new(0.5,0,0.52,12)
			Tween:Create(panel,TweenInfo.new(0.22,Enum.EasingStyle.Quad),{Position=UDim2.fromScale(0.5,0.52)}):Play()
		end
		for _,child in list:GetChildren() do child:Destroy() end
		local y=0
		local function textRow(txt,size,color,height)
			local l=label(list,txt,5,y,329,height,size,sans,color)
			l.TextWrapped=true; y+=height+5; return l
		end
		local function row(txt,fn,enabled)
			local b=button(list,txt,2,y,334,37,fn); y+=43
			b.Active,b.Selectable=enabled~=false,enabled~=false
			if enabled==false then b.AutoButtonColor,b.TextColor3,b.BackgroundTransparency=false,dim,0.69 end
			return b
		end
		local function tabs()
			for j,t in {"Trail Selection","Settings","Credits"} do
				if t~=name then
					button(list,t,2+(j-1)*113,y,108,30,function() actions.page(t) end)
				end
			end
			y+=38
		end
		if name=="Trail Selection" and packet then
			textRow(string.format("%d%% explored   •   %d crystals   •   %d views",packet.stats.percent,packet.stats.gems,packet.stats.views),13,gold,25)
			for i,t in ipairs(Atlas.trails) do
				local b=packet.data.best[i]
				local suffix=if b==0 then "Locked" elseif b==#t.stops then "Complete" else string.format("%d / %d",b,#t.stops)
				row(t.name.."     ·     "..suffix,function() if b>0 then actions.travel(i) end end,b>0)
			end
			textRow("Field notes",17,paper,29)
			for i,t in ipairs(Atlas.trails) do
				if packet.data.views[tostring(i)] then textRow(t.view.name.."   ·   "..t.name,13,dim,23) end
			end
			for _,award in Atlas.awards do
				textRow((packet.stats.awards[award.id] and "◆  " or "◇  ")..award.name.."   ·   "..award.detail,13,dim,32)
			end
			tabs()
		elseif name=="Settings" then
			local pref=actions.settings()
			for _,v in {{"Music","music"},{"Nature sounds","sound"},{"Graphics","quality"},{"Camera","camera"}} do
				row(v[1].."     ·     "..pref[v[2]],function() actions.setting(v[2]); self:showPage(name) end)
			end
			if packet then
				for _,v in {{"River wisp","aura",packet.stats.canAura,"3 crystals"},{"Survey compass","compass",packet.stats.canCompass,"2 views"}} do
					local suffix=if v[3] then (packet.data[v[2]] and "On" or "Off") else v[4]
					row(v[1].."     ·     "..suffix,function() if v[3] then actions.gear(v[2]) end end,v[3])
				end
				textRow(if packet.persistent then "Journal saving is enabled." else "Session journal • progress lasts for this visit.",12,dim,26)
			end
			row("Return to last checkpoint",actions.recover)
			row("Main menu",actions.menu)
			tabs()
		else
			textRow("Beyond the Clouds",24,paper,37)
			textRow("An original Roblox landscape. Terrain, architecture, plants and field gear are generated in Luau.",14,dim,57)
			textRow("Piano • Secret Waterfall, APM Music. Field recordings • Pro Sound Effects. Audio via the Roblox Creator Store.",13,dim,60)
			textRow("Trail controls",18,gold,32)
			textRow("Shift to sprint. Tap jump again in the air. Face a marked cliff to catch its lip, then jump to climb. Jump against a striped wall to push away.",13,paper,69)
			textRow("J opens the journal. V changes view. P hides or restores the interface. On touchscreens, tap with two fingers to leave photo mode.",13,paper,66)
			tabs()
		end
		list.CanvasSize=UDim2.fromOffset(0,y+6)
		list.CanvasPosition=Vector2.zero
	end
	function self:closePage() shade.Visible=false; self.page=nil end
	local queue={}; local displaying=false
	function self:notify(message)
		table.insert(queue,message)
		if displaying then return end
		displaying=true
		task.spawn(function()
			while #queue>0 do
				local msg=table.remove(queue,1)
				if hud.Visible and not shade.Visible then
					toast.Text,toast.TextTransparency,toast.Visible=msg,1,true
					Tween:Create(toast,TweenInfo.new(0.23),{TextTransparency=0}):Play()
					task.wait(2.15); toast.Visible=false
				end
			end
			displaying=false
		end)
	end
	return self
end
return UI
