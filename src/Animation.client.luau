-- Procedural poses are rendered locally for every player; gameplay remains server-authoritative.
local Players=game:GetService('Players')
local RunService=game:GetService('RunService')
local cache={}
local function motors(character)
 local result={}
 for _,object in ipairs(character:GetDescendants()) do if object:IsA('Motor6D') then result[object.Name]=object end end
 return result
end
local function joint(set, names, transform)
 for _,name in ipairs(names) do local m=set[name]; if m and m.Parent then m.Transform=transform; return end end
end
local rootNames={'Waist','RootJoint'}
local rightNames={'RightShoulder','Right Shoulder'}
local leftNames={'LeftShoulder','Left Shoulder'}
local rightHip={'RightHip','Right Hip'}
local leftHip={'LeftHip','Left Hip'}
local function clearPose(set)
 local identity=CFrame.new()
 for _,names in ipairs({rootNames,rightNames,leftNames,rightHip,leftHip}) do joint(set,names,identity) end
end
Players.PlayerRemoving:Connect(function(player) cache[player]=nil end)
RunService.PreSimulation:Connect(function()
 local now=workspace:GetServerTimeNow()
 for _,player in ipairs(Players:GetPlayers()) do
  local character=player.Character; local entry=cache[player]
  if character and (not entry or entry.character~=character) then entry={character=character,joints=motors(character),posed=false,refresh=0}; cache[player]=entry end
  if entry and character and character.Parent then
   -- Rigs can arrive after CharacterAdded; retry while they stream in.
   if not entry.joints.RightShoulder and not entry.joints['Right Shoulder'] and now>entry.refresh then entry.joints=motors(character); entry.refresh=now+1 end
   local status=player:GetAttribute('Status'); local mode=player:GetAttribute('MoveMode')
   local attacking=player:GetAttribute('Role')=='Monster' and (player:GetAttribute('AttackUntil') or 0)>now
   local crouching=status=='Alive' and mode=='crouch' and not player:GetAttribute('Hidden')
   local down=status=='Downed'
   local interacting=status=='Alive' and (player:GetAttribute('InteractionUntil') or 0)>now and not player:GetAttribute('Hidden')
   if attacking or crouching or down or interacting then
    local root=character:FindFirstChild('HumanoidRootPart'); local moving=root and root.AssemblyLinearVelocity.Magnitude>2
    local step=moving and math.sin(now*8)*.25 or 0
    if down then
     joint(entry.joints,rootNames,CFrame.Angles(math.rad(65),0,0))
     joint(entry.joints,rightNames,CFrame.Angles(math.rad(-55)+step,0,math.rad(18)))
     joint(entry.joints,leftNames,CFrame.Angles(math.rad(-55)-step,0,math.rad(-18)))
     joint(entry.joints,rightHip,CFrame.Angles(math.rad(-22)+step,0,0)); joint(entry.joints,leftHip,CFrame.Angles(math.rad(-22)-step,0,0))
    elseif crouching then
     joint(entry.joints,rootNames,CFrame.Angles(math.rad(22),0,0))
     joint(entry.joints,rightHip,CFrame.Angles(math.rad(-28)+step,0,0)); joint(entry.joints,leftHip,CFrame.Angles(math.rad(-28)-step,0,0))
    end
    if interacting and not down then
     joint(entry.joints,rightNames,CFrame.Angles(math.rad(-75)+math.sin(now*10)*.12,0,math.rad(12)))
     joint(entry.joints,leftNames,CFrame.Angles(math.rad(-75)-math.sin(now*10)*.12,0,math.rad(-12)))
    end
    if attacking then joint(entry.joints,rightNames,CFrame.Angles(math.rad(-110),0,math.rad(25))) end
    entry.posed=true
   elseif entry.posed then clearPose(entry.joints); entry.posed=false end
  end
 end
 local map=workspace:FindFirstChild('SilenceMap'); local model=map and map:FindFirstChild('TheListener'); local root=model and model:FindFirstChild('HumanoidRootPart')
 if root then
  local moving=root.AssemblyLinearVelocity.Magnitude>2; local swing=moving and math.sin(now*8)*.45 or math.sin(now*2)*.04
  local attacking=(model:GetAttribute('AttackUntil') or 0)>now
  local la=root:FindFirstChild('LeftArmJoint'); local ra=root:FindFirstChild('RightArmJoint'); local ll=root:FindFirstChild('LeftLegJoint'); local rl=root:FindFirstChild('RightLegJoint')
  if la then la.Transform=CFrame.Angles(swing,0,0) end
  if ra then ra.Transform=CFrame.Angles(attacking and -1.5 or -swing,0,attacking and .3 or 0) end
  if ll then ll.Transform=CFrame.Angles(-swing,0,0) end; if rl then rl.Transform=CFrame.Angles(swing,0,0) end
 end
end)
