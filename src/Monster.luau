local PathfindingService = game:GetService('PathfindingService')
local Players = game:GetService('Players')
local Monster = {}
function Monster.start(map, config, isActive, emit)
 local model = Instance.new('Model'); model.Name='TheListener'; model.Parent=map.root
 local root = Instance.new('Part'); root.Name='HumanoidRootPart'; root.Size=Vector3.new(2,2,1); root.Position=Vector3.new(95,4,70); root.Transparency=1; root.CanCollide=true; root.Parent=model
 local torso=Instance.new('Part'); torso.Name='Torso'; torso.Size=Vector3.new(3,5,1.5); torso.Color=Color3.fromRGB(36,32,37); torso.Material=Enum.Material.Slate; torso.CanCollide=false; torso.Parent=model
 local head=Instance.new('Part'); head.Name='Head'; head.Size=Vector3.new(2.2,2.2,2.2); head.Color=Color3.fromRGB(184,176,160); head.Material=Enum.Material.Slate; head.CanCollide=false; head.Parent=model
 for _, spec in ipairs({{torso,Vector3.new(0,1,0)},{head,Vector3.new(0,4.3,0)}}) do
  spec[1].CFrame=root.CFrame*CFrame.new(spec[2]); local w=Instance.new('WeldConstraint'); w.Part0=root; w.Part1=spec[1]; w.Parent=root
 end
 local arms={}
 for _, side in ipairs({-1,1}) do
  local limb=Instance.new('Part'); limb.Name='Arm'; limb.Size=Vector3.new(.8,6,.8); limb.Color=torso.Color; limb.CanCollide=false; limb.CFrame=root.CFrame*CFrame.new(side*2,-.2,0); limb.Parent=model
  local joint=Instance.new('Motor6D'); joint.Name=side<0 and 'LeftArmJoint' or 'RightArmJoint'; joint.Part0=root; joint.Part1=limb; joint.C0=CFrame.new(side*2,-.2,0); joint.Parent=root; table.insert(arms,joint)
 end
 for _,side in ipairs({-1,1}) do
  local limb=Instance.new('Part'); limb.Name=side<0 and 'LeftLeg' or 'RightLeg'; limb.Size=Vector3.new(1,3,1); limb.Color=torso.Color; limb.CanCollide=false; limb.CFrame=root.CFrame*CFrame.new(side*.75,-1.5,0); limb.Parent=model
  local joint=Instance.new('Motor6D'); joint.Name=side<0 and 'LeftLegJoint' or 'RightLegJoint'; joint.Part0=root; joint.Part1=limb; joint.C0=CFrame.new(side*.75,-1.5,0); joint.Parent=root
 end
 local hum=Instance.new('Humanoid'); hum.HipHeight=2; hum.MaxHealth=100000; hum.Health=100000; hum.WalkSpeed=config.MonsterSpeed; hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None; hum.Parent=model
 model.PrimaryPart=root; root:SetNetworkOwner(nil)
 local noisePos, noiseTime, nextAttack, nextPath = nil,0,0,0
 local target, lastSeen, lastSeenTime = nil,nil,0
 local function hear(pos, strength)
  if (root.Position-pos).Magnitude < strength then noisePos=pos; noiseTime=os.clock() end
 end
 local function visible(player)
  local char=player.Character; local pr=char and char:FindFirstChild('HumanoidRootPart'); local hp=char and char:FindFirstChildOfClass('Humanoid')
  if not pr or not hp or hp.Health<=0 or player:GetAttribute('Status')~='Alive' or player:GetAttribute('Hidden') then return false end
  local delta=pr.Position-root.Position; if delta.Magnitude>85 then return false end
  if delta.Magnitude>12 and root.CFrame.LookVector:Dot(delta.Unit)<0.15 then return false end
  local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances={model}
  local hit=workspace:Raycast(root.Position,delta,params)
  return hit and hit.Instance:IsDescendantOf(char)
 end
 task.spawn(function()
  local waypointIndex=1; local pathPoints={}; local patrolIndex=1
  while model.Parent and isActive() do
   local now=os.clock(); local nearest,dist=nil,math.huge
   for _, player in ipairs(Players:GetPlayers()) do
    if visible(player) then local d=(player.Character.HumanoidRootPart.Position-root.Position).Magnitude; if d<dist then nearest=player; dist=d end end
   end
   if nearest then target=nearest; lastSeen=nearest.Character.HumanoidRootPart.Position; lastSeenTime=now end
   if target and (not target.Parent or target:GetAttribute('Status')~='Alive' or now-lastSeenTime>8) then target=nil end
   local destination
   if target and lastSeen then destination=lastSeen; hum.WalkSpeed=config.ChaseSpeed
   elseif noisePos and now-noiseTime<9 then destination=noisePos; hum.WalkSpeed=config.MonsterSpeed
   else destination=map.patrol[patrolIndex]; hum.WalkSpeed=config.MonsterSpeed; if (root.Position-destination).Magnitude<8 then patrolIndex=patrolIndex%#map.patrol+1 end end
   if nearest and dist<5 and now>nextAttack then
    nextAttack=now+2; model:SetAttribute('AttackUntil',workspace:GetServerTimeNow()+.5); emit('attack',nearest)
   end
   if now>=nextPath and destination then
    nextPath=now+2.5; local path=PathfindingService:CreatePath({AgentRadius=2,AgentHeight=6,AgentCanJump=true})
    local ok=pcall(function() path:ComputeAsync(root.Position,destination) end)
    if ok and path.Status==Enum.PathStatus.Success then pathPoints=path:GetWaypoints(); waypointIndex=math.min(2,#pathPoints) else pathPoints={} end
   end
   local wp=pathPoints[waypointIndex]
   if wp then if (root.Position-wp.Position).Magnitude<5 then waypointIndex+=1 else if wp.Action==Enum.PathWaypointAction.Jump then hum.Jump=true end; hum:MoveTo(wp.Position) end end
   task.wait(.25)
  end
  if model.Parent then model:Destroy() end
 end)
 return hear
end
return Monster
