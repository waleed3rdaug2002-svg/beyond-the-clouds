local UIS=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local Tags=game:GetService("CollectionService")
local Players=game:GetService("Players")
local Atlas=require(game.ReplicatedStorage.Clouds.Atlas)
local Traversal={}
function Traversal.new(canMove,action)
	local p=Players.LocalPlayer
	local hum,root,grip,gripTop,gripNormal
	local used,airSince,lastPress,lastRelease,sprinting=false,0,-10,-10,false
	local params=RaycastParams.new()
	params.FilterType=Enum.RaycastFilterType.Exclude
	params.IgnoreWater=true
	local function release()
		if grip then
			grip:Destroy(); grip=nil
			local pin=root and root:FindFirstChild("ClimberGrip")
			if pin then pin:Destroy() end
			if hum then hum.AutoRotate=true end
			lastRelease=os.clock()
		end
	end
	local function bind(ch)
		release()
		local h=ch:WaitForChild("Humanoid")
		local r=ch:WaitForChild("HumanoidRootPart")
		if p.Character~=ch then return end
		hum,root=h,r
		params.FilterDescendantsInstances={ch}
		used,airSince,sprinting=false,os.clock(),false
		h.StateChanged:Connect(function(_,state)
			if h~=hum then return end
			if state==Enum.HumanoidStateType.Landed or state==Enum.HumanoidStateType.Swimming or state==Enum.HumanoidStateType.Climbing then
				used=false; release()
			elseif state==Enum.HumanoidStateType.Jumping then airSince=os.clock()
			elseif state==Enum.HumanoidStateType.Dead then release() end
		end)
	end
	p.CharacterAdded:Connect(bind); if p.Character then task.spawn(bind,p.Character) end
	local function face()
		local dir=root.CFrame.LookVector
		return workspace:Raycast(root.Position+Vector3.yAxis*0.25,Vector3.new(dir.X,0,dir.Z).Unit*3.4,params)
	end
	local function push(velocity)
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
		root.AssemblyLinearVelocity=velocity
	end
	local function jump()
		if not canMove() or not hum or not root or hum.Health<=0 or hum.Sit or os.clock()-lastPress<0.13 then return end
		lastPress=os.clock()
		if grip then
			local height=hum.HipHeight+root.Size.Y/2
			if hum.RigType==Enum.HumanoidRigType.R6 then
				local leg=root.Parent:FindFirstChild("Left Leg")
				if leg then height+=leg.Size.Y end
			end
			local landing=gripTop-gripNormal*1.5+Vector3.yAxis*(height+0.35)
			release()
			root.CFrame=CFrame.lookAt(landing,landing-gripNormal)
			root.AssemblyLinearVelocity=Vector3.zero
			return
		end
		if hum.FloorMaterial~=Enum.Material.Air then hum.Jump=true; return end
		if os.clock()-airSince<0.1 then return end
		local state=hum:GetState()
		if state~=Enum.HumanoidStateType.Freefall and state~=Enum.HumanoidStateType.Jumping then return end
		local hit=face()
		if hit and math.abs(hit.Normal.Y)<0.35 and Tags:HasTag(hit.Instance,"WallJump") then
			used=true
			push(hit.Normal*28+Vector3.yAxis*Atlas.jump+hum.MoveDirection*5)
		elseif not used then
			used=true
			local vel=root.AssemblyLinearVelocity
			push(Vector3.new(vel.X,Atlas.jump*0.9,vel.Z))
		end
	end
	local function sprint(value)
		if not hum then return end
		sprinting=if value==nil then not sprinting else value
		if not canMove() then sprinting=false end
		hum.WalkSpeed=if sprinting then Atlas.sprint else Atlas.walk
		action:FireServer("sprint",sprinting)
	end
	UIS.InputBegan:Connect(function(input,processed)
		if UIS:GetFocusedTextBox() or not canMove() then return end
		if input.KeyCode==Enum.KeyCode.Space or input.KeyCode==Enum.KeyCode.ButtonA then jump()
		elseif not processed and (input.KeyCode==Enum.KeyCode.LeftShift or input.KeyCode==Enum.KeyCode.ButtonL3) then sprint(true)
		elseif input.KeyCode==Enum.KeyCode.LeftControl then release() end
	end)
	UIS.InputEnded:Connect(function(input)
		if sprinting and (input.KeyCode==Enum.KeyCode.LeftShift or input.KeyCode==Enum.KeyCode.ButtonL3) then sprint(false) end
	end)
	-- The stock touch button still drives the first jump. Its physical press edge
	-- adds the airborne action once, including when a player holds the button.
	local function touchButton(item)
		if item.Name=="JumpButton" and item:IsA("GuiButton") then
			item.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.Touch then jump() end end)
		end
	end
	local pg=p:WaitForChild("PlayerGui")
	pg.DescendantAdded:Connect(touchButton)
	for _,item in pg:GetDescendants() do touchButton(item) end
	local accum=0
	Run.Heartbeat:Connect(function(dt)
		accum+=dt; if accum<0.045 then return end; accum=0
		if not canMove() or not hum or not root or not root.Parent or hum.Health<=0 then release(); return end
		if hum.FloorMaterial~=Enum.Material.Air or hum.Sit then used=false; airSince=os.clock(); release(); return end
		if grip then
			if (root.Position-grip.Position).Magnitude>7 or os.clock()-lastRelease>4 then release() end
			return
		end
		if os.clock()-lastRelease<0.38 or root.AssemblyLinearVelocity.Y>9 or hum.MoveDirection.Magnitude<0.12 then return end
		local hit=face()
		if not hit or not Tags:HasTag(hit.Instance,"ClimbFace") then return end
		local probe=hit.Position-hit.Normal*0.8+Vector3.yAxis*5
		local top=workspace:Raycast(probe,-Vector3.yAxis*5.5,params)
		if not top or top.Instance~=hit.Instance or top.Normal.Y<0.75 or top.Position.Y-root.Position.Y>4.6 then return end
		if workspace:Raycast(top.Position+Vector3.yAxis*0.15,Vector3.yAxis*5,params) then return end
		gripTop,gripNormal=top.Position,hit.Normal
		local pin=Instance.new("Attachment"); pin.Name,pin.Parent="ClimberGrip",root
		grip=Instance.new("AlignPosition")
		grip.Mode,grip.Attachment0,grip.MaxForce,grip.Responsiveness=Enum.PositionAlignmentMode.OneAttachment,pin,100000,72
		grip.Position,grip.Parent=top.Position+hit.Normal*1.55-Vector3.yAxis*1.65,root
		root.AssemblyLinearVelocity=Vector3.zero; hum.AutoRotate=false
		lastRelease=os.clock()
	end)
	return {jump=jump,sprint=sprint,release=release}
end
return Traversal
