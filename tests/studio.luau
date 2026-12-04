-- Pass this file to Studio's RunScript task against a local build.
-- Test instances exist only in this open local test session.
local tests=game:GetService("StudioTestService")
local ping=Instance.new("RemoteEvent")
ping.Name,ping.Parent="FieldJournalSmoke",game:GetService("ReplicatedStorage")
local probe=Instance.new("LocalScript")
probe.Name="JournalClientSmoke"
probe.Source=[[
local p=game:GetService("Players").LocalPlayer
while not p:GetAttribute("FieldGuideReady") do task.wait(0.15) end
local pg=p:WaitForChild("PlayerGui")
local ui=pg:WaitForChild("FieldJournal")
assert(ui:FindFirstChild("Field guide") and ui["Field guide"].Visible,"Opening menu")
local net=game.ReplicatedStorage.JourneyNetwork
local ready=false
net.Update.OnClientEvent:Connect(function(kind,v)
	if kind=="journal" then assert(v.data.trail==1,"Locked trail request accepted"); ready=true end
end)
net.Action:FireServer("play")
net.Action:FireServer("travel",5)
while not ready do task.wait() end
task.wait(0.5)
game.ReplicatedStorage.FieldJournalSmoke:FireServer("client ready")
]]
probe.Parent=game:GetService("StarterPlayer").StarterPlayerScripts
local server=Instance.new("Script")
server.Name="JournalServerSmoke"
server.Source=[[
local tests=game:GetService("StudioTestService")
local players=game:GetService("Players")
local target=tests:GetTestArgs()
local clients={}
game.ReplicatedStorage.FieldJournalSmoke.OnServerEvent:Connect(function(p,v) if v=="client ready" then clients[p]=true end end)
task.delay(85,function() tests:EndTest("FAIL: client, avatar or world readiness timed out") end)
local ok,err=pcall(function()
	while not workspace:GetAttribute("JourneyReady") do task.wait(0.1) end
	local atlas=require(game.ReplicatedStorage.Clouds.Atlas)
	local c=require(game.ReplicatedStorage.Clouds.Coordinates)
	local rp=RaycastParams.new()
	rp.FilterType=Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances={workspace.Terrain}; rp.IgnoreWater=true
	for i,trail in atlas.trails do for j in trail.stops do
		local pt=c.at(i,j)
		local hit=workspace:Raycast(pt+Vector3.yAxis*7,-Vector3.yAxis*15,rp)
		assert(hit and math.abs(hit.Position.Y-pt.Y)<5,trail.name.." station "..j.." is missing terrain collision")
	end end
	assert(#game:GetService("CollectionService"):GetTagged("JournalCrystal")==15)
	repeat
		task.wait(0.1)
		local count=0; for _ in clients do count+=1 end
	until count>=target
	for p in clients do
		local hum=p.Character:FindFirstChildOfClass("Humanoid")
		assert(hum and hum.Health>0 and hum.UseJumpPower)
		assert((p.Character.HumanoidRootPart.Position-c.at(1,1)).Magnitude<15,"Incorrect first spawn")
		assert(p.leaderstats.Trail.Value=="Emerald Forest" and p.leaderstats.Explored.Value==0)
	end
end)
tests:EndTest(if ok then "PASS" else "FAIL: "..tostring(err))
]]
server.Parent=game:GetService("ServerScriptService")
local solo=tests:ExecutePlayModeAsync(1)
print("Beyond the Clouds solo",solo)
assert(solo=="PASS",tostring(solo))
local dual=tests:ExecuteMultiplayerTestAsync(2,2)
print("Beyond the Clouds two clients",dual)
assert(dual=="PASS",tostring(dual))
