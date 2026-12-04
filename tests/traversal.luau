-- Drive the real controller with recorded input edges, material changes and
-- ray results. The signed-in Studio test remains the check for avatar physics.
return function(r,luau,source,atlas)
	local V,E=r.Vector3,r.Enum
	local function signal()
		local callbacks={}
		return {Connect=function(_,fn) table.insert(callbacks,fn) end,
			fire=function(...) for _,fn in callbacks do fn(...) end end}
	end
	local now,enabled,state=1,true,E.HumanoidStateType.Running
	local instances={}
	local hum={StateChanged=signal(),FloorMaterial=E.Material.Grass,Health=100,MoveDirection=-V.zAxis,
		AutoRotate=true,HipHeight=2,RigType=E.HumanoidRigType.R15}
	function hum:GetState() return state end
	function hum:ChangeState(s) local old=state; state=s; self.StateChanged.fire(old,s) end
	local root={CFrame=r.CFrame.new(0,3,0),Position=V.new(0,3,0),Size=V.new(2,2,1),AssemblyLinearVelocity=V.zero}
	function root:FindFirstChild(name)
		for _,o in instances do if o.Name==name and not o.gone then return o end end
	end
	local ch={WaitForChild=function(_,name) return if name=="Humanoid" then hum else root end}
	root.Parent=ch
	local gui={DescendantAdded=signal(),GetDescendants=function() return {} end}
	local player={Character=ch,CharacterAdded=signal(),WaitForChild=function() return gui end}
	local input={InputBegan=signal(),InputEnded=signal(),GetFocusedTextBox=function() return nil end}
	local run={Heartbeat=signal()}
	local cliffTag=nil
	local face={}
	local services={Players={LocalPlayer=player},RunService=run,UserInputService=input,
		CollectionService={HasTag=function(_,part,tag) return part==face and tag==cliffTag end}}
	local ws={Raycast=function(_,_,dir)
		if not cliffTag or dir.Y>0.5 then return nil end
		if dir.Y< -1 then return {Instance=face,Normal=V.yAxis,Position=V.new(0,5,-2)} end
		return {Instance=face,Normal=V.zAxis,Position=V.new(0,3,-2)}
	end}
	local env=table.clone(r)
	env.game={ReplicatedStorage={Clouds={Atlas=atlas}},GetService=function(_,k) return services[k] end}
	env.require=function(m) return m end
	env.os={clock=function() return now end}
	env.workspace=ws; env.RaycastParams={new=function() return {} end}
	env.task={spawn=function(fn,...) fn(...) end}
	env.Instance={new=function(class)
		local o={ClassName=class,Destroy=function(self) self.gone=true end}
		table.insert(instances,o); return o
	end}
	local traversal=luau.load(source,{environment=env,injectGlobals=true,debugName="Traversal input simulation"})()
	local sent={}
	local controller=traversal.new(function() return enabled end,{FireServer=function(_,verb,v) table.insert(sent,{verb,v}) end})
	local function step(dt) now+=dt; run.Heartbeat.fire(dt) end
	controller.sprint(true); assert(hum.WalkSpeed==atlas.sprint and sent[#sent][2])
	controller.sprint(false); assert(hum.WalkSpeed==atlas.walk and not sent[#sent][2])
	controller.jump(); assert(hum.Jump)
	hum.FloorMaterial=E.Material.Air; hum:ChangeState(E.HumanoidStateType.Freefall)
	step(0.22); controller.jump(); assert(root.AssemblyLinearVelocity.Y>44)
	root.AssemblyLinearVelocity=V.zero; step(0.3); controller.jump()
	assert(root.AssemblyLinearVelocity==V.zero,"Third jump accepted")
	hum.FloorMaterial=E.Material.Grass; hum:ChangeState(E.HumanoidStateType.Landed); step(0.18)
	hum.FloorMaterial=E.Material.Air; hum:ChangeState(E.HumanoidStateType.Freefall); cliffTag="WallJump"
	step(0.23); controller.jump()
	assert(root.AssemblyLinearVelocity.Y==atlas.jump and root.AssemblyLinearVelocity.Z>20)
	cliffTag="ClimbFace"; root.AssemblyLinearVelocity=-V.yAxis*2
	hum:ChangeState(E.HumanoidStateType.Freefall); step(0.5)
	assert(not hum.AutoRotate and root:FindFirstChild("ClimberGrip"),"Ledge failed to latch")
	controller.jump()
	assert(hum.AutoRotate and not root:FindFirstChild("ClimberGrip") and root.CFrame.Position.Y>8,"Mantle failed")
	enabled=false; root.AssemblyLinearVelocity=V.zero; step(0.6); controller.jump()
	assert(root.AssemblyLinearVelocity==V.zero)
	print("PASS | sprint, jump input, airborne reset, third-jump rejection, wall jump, ledge grip and mantle")
end
