local First=game:GetService("ReplicatedFirst")
local player=game:GetService("Players").LocalPlayer
local Tween=game:GetService("TweenService")
local screen=Instance.new("ScreenGui")
screen.Name,screen.IgnoreGuiInset,screen.DisplayOrder,screen.ResetOnSpawn="Arrival",true,200,false
local field=Instance.new("CanvasGroup")
field.Size,field.BackgroundColor3,field.BorderSizePixel=UDim2.fromScale(1,1),Color3.fromRGB(21,39,37),0
field.Parent=screen
local wash=Instance.new("UIGradient")
wash.Color,wash.Rotation,wash.Parent=ColorSequence.new(Color3.fromRGB(108,135,115),Color3.fromRGB(37,53,58)),32,field
local title=Instance.new("TextLabel")
title.AnchorPoint,title.Position,title.Size=Vector2.new(0.5,0.5),UDim2.fromScale(0.5,0.45),UDim2.fromScale(0.82,0.15)
title.BackgroundTransparency,title.Font,title.TextScaled,title.TextColor3,title.Text=1,Enum.Font.Garamond,true,Color3.fromRGB(249,241,217),"Beyond the Clouds"
title.Parent=field
local cap=Instance.new("UITextSizeConstraint"); cap.MaxTextSize,cap.Parent=76,title
local status=Instance.new("TextLabel")
status.AnchorPoint,status.Position,status.Size=Vector2.new(0.5,0),UDim2.fromScale(0.5,0.57),UDim2.fromOffset(290,32)
status.BackgroundTransparency,status.TextColor3,status.Font,status.TextSize=1,Color3.fromRGB(214,218,197),Enum.Font.GothamMedium,13
status.Text,status.Parent="Opening your field journal…",field
local line=Instance.new("Frame")
line.AnchorPoint,line.Position,line.Size=Vector2.new(0.5,0),UDim2.fromScale(0.5,0.55),UDim2.fromOffset(48,2)
line.BorderSizePixel,line.BackgroundColor3,line.Parent=0,Color3.fromRGB(211,185,127),field
screen.Parent=player:WaitForChild("PlayerGui")
First:RemoveDefaultLoadingScreen()
local pulse=Tween:Create(line,TweenInfo.new(1.8,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Size=UDim2.fromOffset(120,2)})
pulse:Play()
while not player:GetAttribute("FieldGuideReady") do
	task.wait(0.2)
	if workspace:GetAttribute("JourneyReady") then status.Text="Finding your trailhead…" end
end
pulse:Cancel()
local fade=Tween:Create(field,TweenInfo.new(0.6),{GroupTransparency=1})
fade:Play(); fade.Completed:Wait(); screen:Destroy()
