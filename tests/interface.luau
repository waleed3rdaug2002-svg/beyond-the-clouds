return function(r,luau,src,atlas,journal)
	local function signal()
		local listeners={}
		return {Connect=function(_,fn) table.insert(listeners,fn); return {} end,
			fire=function(...) for _,fn in listeners do fn(...) end end}
	end
	local activation={}
	r.implementProperty("TextButton","Activated",function(button)
		local id=button:GetDebugId()
		if not activation[id] then activation[id]=signal() end
		return activation[id]
	end)
	r.implementMethod("ScreenGui","GetPropertyChangedSignal",function() return signal() end)
	local function check(width,height,touchEnabled)
		local gui=r.Instance.new("ScreenGui"); gui.AbsoluteSize=r.Vector2.new(width,height)
		local player={WaitForChild=function() return {WaitForChild=function() return gui end} end}
		local services={Players={LocalPlayer=player},UserInputService={TouchEnabled=touchEnabled},TweenService={
			Create=function(_,item,_,props) return {Play=function() for k,v in props do item[k]=v end end} end}}
		local env=table.clone(r)
		env.game={ReplicatedStorage={Clouds={Atlas=atlas}},GetService=function(_,name) return assert(services[name],name) end}
		env.require=function(mod) return mod end
		env.TweenInfo={new=function() return {} end}
		local uiModule=luau.load(src,{debugName="Field journal UI",environment=env,injectGlobals=true})()
		local ui
		local played,visits=false,0
		local noop=function() end
		local callbacks={play=function() played=true; ui:mode("play") end,page=function(n) ui:showPage(n) end,
			close=function() ui:closePage() end,travel=function() visits+=1 end,
			settings=function() return {music="65%",sound="65%",camera="Third person",quality="Balanced"} end,
			setting=noop,menu=noop,gear=noop,photo=noop,sprint=noop,jump=noop,endFilm=noop,recover=noop}
		ui=uiModule.new(callbacks)
		local data=journal.read(nil)
		ui:update({data=data,stats=journal.stats(data),persistent=false})
		ui:mode("menu")
		local cover=gui["Field guide"].Cover
		local function findButton(parent,prefix)
			for _,b in parent:GetDescendants() do
				if b:IsA("TextButton") and b.Text:sub(1,#prefix)==prefix then return b end
			end
			error("Missing button "..prefix)
		end
		findButton(cover,"Play").Activated.fire(); assert(played and gui["Trail instruments"].Visible)
		ui:showPage("Trail Selection")
		local page=gui["Journal shade"]["Journal page"]
		local locked=findButton(page,"Waterfall Valley")
		assert(not locked.Active); locked.Activated.fire(); assert(visits==0)
		findButton(page,"Emerald Forest").Activated.fire(); assert(visits==1)
		local scale=page:FindFirstChildOfClass("UIScale").Scale
		assert(380*scale<=width and 406*scale<=height,"Journal is clipped")
		ui:showPage("Settings"); assert(findButton(page,"Graphics").Text:find("Balanced"))
		ui:showPage("Credits"); assert(ui.page=="Credits")
		ui:mode("photo")
		for _,g in gui:GetChildren() do if g:IsA("GuiObject") then assert(not g.Visible,"Photo mode left visible UI") end end
		ui:mode("film"); assert(gui["Summit dedication"].Visible)
		ui:mode("play"); assert(gui["Trail instruments"]["Touch actions"].Visible==touchEnabled)
		gui:Destroy()
	end
	check(1280,720,false); check(360,640,true); check(740,360,true); check(1024,768,true)
	print("PASS | desktop, phone portrait/landscape and tablet menu layouts, locked selection, settings, credits, photo and finale states")
end
