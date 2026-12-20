-- Paste the entire file into the Roblox Studio command bar in EDIT mode.
local source = {}
source.Config = [=[local Config = {
 Title = "ПАЛАТА ТИШИНЫ", MinimumPlayers = 1, Intermission = 20, RoundDuration = 480,
 WalkSpeed = 12, SprintSpeed = 20, CrouchSpeed = 7, StaminaMax = 100,
 FuseCount = 3, MonsterSpeed = 13, ChaseSpeed = 19,
 PlayerMonsterMinimum = 3, MonsterPlayerSpeed = 17, AttackDamage = 50, AttackRange = 8, AttackCooldown = 1.8,
 BleedoutSeconds = 60, ReviveHealth = 45, RepairSegments = 3,
}
return Config
]=]
source.Map = [=[local Map = {}
local function part(parent, name, size, pos, color, material)
 local p=Instance.new('Part'); p.Name=name; p.Size=size; p.Position=pos; p.Anchored=true
 p.Color=color or Color3.fromRGB(52,55,54); p.Material=material or Enum.Material.Concrete
 p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth; p.Parent=parent
 return p
end
local function prompt(parent, action, object, hold)
 local p=Instance.new('ProximityPrompt'); p.ActionText=action; p.ObjectText=object; p.HoldDuration=hold or .7
 p.MaxActivationDistance=9; p.RequiresLineOfSight=false; p.Parent=parent; return p
end
local function sign(parent, pos, text)
 local board=part(parent,'Sign',Vector3.new(12,3,.2),pos,Color3.fromRGB(39,47,46),Enum.Material.Metal)
 board.CanCollide=false; board.CastShadow=false
 local gui=Instance.new('SurfaceGui'); gui.Face=Enum.NormalId.Front; gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud; gui.PixelsPerStud=24; gui.Parent=board
 local l=Instance.new('TextLabel'); l.Size=UDim2.fromScale(1,1); l.BackgroundTransparency=1; l.Text=text; l.Font=Enum.Font.GothamBold; l.TextScaled=true; l.TextColor3=Color3.fromRGB(193,207,191); l.Parent=gui
end
function Map.build()
 local old=workspace:FindFirstChild('SilenceMap'); if old then old:Destroy() end
 local root=Instance.new('Folder'); root.Name='SilenceMap'; root.Parent=workspace
 local floor=Color3.fromRGB(61,65,61); local wall=Color3.fromRGB(92,96,85)
 part(root,'Ground',Vector3.new(240,2,180),Vector3.new(0,-1,0),floor,Enum.Material.Slate)
 part(root,'Ceiling',Vector3.new(240,2,180),Vector3.new(0,19,0),Color3.fromRGB(35,38,37),Enum.Material.Concrete)
 for _,x in ipairs({-120,120}) do part(root,'OuterWall',Vector3.new(2,20,180),Vector3.new(x,9,0),wall,Enum.Material.Brick) end
 for _,z in ipairs({-90,90}) do part(root,'OuterWall',Vector3.new(240,20,2),Vector3.new(0,9,z),wall,Enum.Material.Brick) end
 for _,z in ipairs({-50,-18,18,50}) do
  for _,x in ipairs({-90,-30,30,90}) do
   part(root,'Partition',Vector3.new(42,20,2),Vector3.new(x,9,z),wall,Enum.Material.Concrete)
   local stripe=part(root,'Paint',Vector3.new(42,1.2,.1),Vector3.new(x,4,z-1.05),Color3.fromRGB(48,70,63),Enum.Material.SmoothPlastic); stripe.CanCollide=false; stripe.CastShadow=false
  end
 end
 for _,x in ipairs({-60,0,60}) do for _,z in ipairs({-70,-34,0,34,70}) do
  part(root,'Divider',Vector3.new(2,20,20),Vector3.new(x,9,z),wall,Enum.Material.Concrete)
 end end
 local patrol={}; local lamps={}
 for _,x in ipairs({-100,-40,20,80}) do for _,z in ipairs({-75,-35,0,35,75}) do table.insert(patrol,Vector3.new(x,2,z)) end end
 -- Only eight real lights: fixtures and non-shadow-casting decoration stay inexpensive.
 for _,x in ipairs({-90,-30,30,90}) do for _,z in ipairs({-45,45}) do
  local lamp=part(root,'Lamp',Vector3.new(7,.3,2),Vector3.new(x,17.7,z),Color3.fromRGB(178,187,162),Enum.Material.Neon); lamp.CanCollide=false; lamp.CastShadow=false
  local light=Instance.new('PointLight'); light.Range=47; light.Brightness=1.15; light.Shadows=false; light.Color=Color3.fromRGB(184,199,168); light.Parent=lamp; table.insert(lamps,light)
 end end
 for i=1,16 do
  local x=((i*47)%206)-103; local z=((i*67)%146)-73
  local desk=part(root,'AbandonedDesk',Vector3.new(7,2.5,3.5),Vector3.new(x,1.25,z),Color3.fromRGB(76,61,49),Enum.Material.WoodPlanks); desk.CastShadow=false
  if i%3==0 then local stain=part(root,'Stain',Vector3.new(5,.04,3),Vector3.new(x,.03,z+4),Color3.fromRGB(83,28,26),Enum.Material.Slate); stain.CanCollide=false; stain.CastShadow=false end
 end
 -- Fixed decorative geometry: no extra lights, collision, shadows or pathfinding obstacles.
 local function decor(name,size,pos,color,material)
  local p=part(root,name,size,pos,color,material); p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; return p
 end
 for _,z in ipairs({-72,-7,63}) do
  decor('CeilingPipe',Vector3.new(234,.6,.6),Vector3.new(0,16,z),Color3.fromRGB(66,70,67),Enum.Material.Metal)
  decor('CableTray',Vector3.new(234,.15,1.4),Vector3.new(0,16.5,z+2),Color3.fromRGB(55,57,54),Enum.Material.CorrodedMetal)
 end
 for _,z in ipairs({-50,-18,18,50}) do for _,x in ipairs({-90,-30,30,90}) do
  decor('WallPanel',Vector3.new(8,5,.14),Vector3.new(x+11,8,z-1.08),Color3.fromRGB(61,69,64),Enum.Material.CorrodedMetal)
  decor('WarningMark',Vector3.new(2,2,.16),Vector3.new(x+11,8,z-1.18),Color3.fromRGB(155,126,69),Enum.Material.Metal)
 end end
 for i=1,18 do
  local x=((i*53)%204)-102; local z=((i*71)%144)-72
  local paper=decor('DiscardedFile',Vector3.new(2,.05,1.4),Vector3.new(x,.04,z),Color3.fromRGB(157,151,124),Enum.Material.SmoothPlastic)
  paper.Orientation=Vector3.new(0,(i*47)%180,0)
 end
 for _,pos in ipairs({Vector3.new(-95,3,-86),Vector3.new(-35,3,86),Vector3.new(25,3,-86),Vector3.new(85,3,86)}) do
  decor('StorageCabinet',Vector3.new(7,6,2),pos,Color3.fromRGB(69,72,65),Enum.Material.CorrodedMetal)
  decor('CabinetSeam',Vector3.new(.08,5.4,.1),pos+Vector3.new(0,0,-1.08),Color3.fromRGB(30,34,31),Enum.Material.Metal)
 end
 sign(root,Vector3.new(-90,10,-51.2),'ПРИЁМНОЕ ОТДЕЛЕНИЕ'); sign(root,Vector3.new(30,10,16.8),'ЛАБОРАТОРИЯ'); sign(root,Vector3.new(90,10,-51.2),'ЭВАКУАЦИЯ')
 local lobby=part(root,'LobbyFloor',Vector3.new(42,2,42),Vector3.new(0,99,0),Color3.fromRGB(38,42,42),Enum.Material.Slate)
 for _,x in ipairs({-21,21}) do part(root,'LobbyWall',Vector3.new(2,12,42),Vector3.new(x,106,0),wall) end
 for _,z in ipairs({-21,21}) do part(root,'LobbyWall',Vector3.new(42,12,2),Vector3.new(0,106,z),wall) end
 local light=Instance.new('PointLight'); light.Range=45; light.Brightness=2; light.Shadows=false; light.Parent=lobby
 local objects=Instance.new('Folder'); objects.Name='Interactive'; objects.Parent=root
 return {root=root,objects=objects,patrol=patrol,lamps=lamps,lobby=Vector3.new(0,103,0),spawn=Vector3.new(-105,3,-75),make=part,prompt=prompt}
end
return Map
]=]
source.Monster = [=[local PathfindingService = game:GetService('PathfindingService')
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
]=]
source.Server = [=[local Players=game:GetService('Players')
local ReplicatedStorage=game:GetService('ReplicatedStorage')
local Lighting=game:GetService('Lighting')
local Config=require(ReplicatedStorage.Silence.Config)
local Map=require(script.Parent.SilenceModules.Map)
local Monster=require(script.Parent.SilenceModules.Monster)
local remote=ReplicatedStorage.Silence.Action
local state=ReplicatedStorage.Silence.State
local map=Map.build()
Lighting.ClockTime=0; Lighting.Brightness=1; Lighting.Ambient=Color3.fromRGB(33,39,38); Lighting.OutdoorAmbient=Color3.fromRGB(25,29,28); Lighting.FogColor=Color3.fromRGB(33,39,38); Lighting.FogStart=20; Lighting.FogEnd=145
local phase='Lobby'; local roundId=0; local hear=function() end; local lastRequest={}; local completed=0; local escapeOpen=false
local hiding={}
local killer=nil; local lastAttack={}; local bleedout={}; local damagePlayer
local function monsterRoot()
 if killer and killer.Parent and killer:GetAttribute('Status')=='Monster' then return killer.Character and killer.Character:FindFirstChild('HumanoidRootPart') end
 local model=map.root:FindFirstChild('TheListener'); return model and model:FindFirstChild('HumanoidRootPart')
end
local function release(player, moveBack)
 local record=hiding[player]; if not record then player:SetAttribute('Hidden',false); return end
 hiding[player]=nil; player:SetAttribute('Hidden',false)
 if record.locker.Parent then record.locker:SetAttribute('Occupied',false); record.prompt.Enabled=true end
 if record.root.Parent then record.root.Anchored=false end
 for object, transparency in pairs(record.visibility) do if object.Parent then object.Transparency=transparency end end
 if moveBack and record.character.Parent and player.Character==record.character then record.character:PivotTo(record.exit) end
end
local function publish(text) state.Value=text end
local function teleport(player, pos)
 local c=player.Character; if c then c:PivotTo(CFrame.new(pos)) end
end
local function setupPlayer(player)
 player:SetAttribute('Status','Lobby'); player:SetAttribute('Role','Waiting'); player:SetAttribute('Stamina',100); player:SetAttribute('Fear',0); player:SetAttribute('Hidden',false); player:SetAttribute('Medkit',1); player:SetAttribute('Noise',2)
 player.CharacterAdded:Connect(function(char)
  local h=char:WaitForChild('Humanoid',10); if not h then return end
  h.WalkSpeed=Config.WalkSpeed
  h.Died:Connect(function() release(player,false); bleedout[player]=nil; local status=player:GetAttribute('Status'); if status=='Alive' or status=='Downed' or status=='Monster' then player:SetAttribute('Status','Dead') end end)
  task.wait(.2); local status=player:GetAttribute('Status'); if status~='Alive' and status~='Downed' and status~='Monster' then teleport(player,map.lobby) end
 end)
 if player.Character then teleport(player,map.lobby) end
end
Players.PlayerAdded:Connect(setupPlayer); for _,p in ipairs(Players:GetPlayers()) do setupPlayer(p) end
Players.PlayerRemoving:Connect(function(p) release(p,false); lastRequest[p]=nil; lastAttack[p]=nil; bleedout[p]=nil end)
-- ProximityPrompt events are client-influenced; validate duration as well as distance.
local function guardedPrompt(prompt, callback)
 local holds={}
 prompt.PromptButtonHoldBegan:Connect(function(player)
  holds[player]=os.clock()
  if player:GetAttribute('Status')=='Alive' and not player:GetAttribute('Hidden') then player:SetAttribute('InteractionUntil',workspace:GetServerTimeNow()+prompt.HoldDuration+1) end
 end)
 prompt.PromptButtonHoldEnded:Connect(function(player)
  player:SetAttribute('InteractionUntil',0)
  local start=holds[player]
  if start and os.clock()-start < prompt.HoldDuration-.25 then holds[player]=nil end
 end)
 prompt.Triggered:Connect(function(player)
  player:SetAttribute('InteractionUntil',0)
  local start=holds[player]; holds[player]=nil
  if prompt.HoldDuration>0 and (not start or os.clock()-start < prompt.HoldDuration-.25) then return end
  callback(player)
 end)
end
local function validAttack(attacker)
 if phase~='Round' or attacker~=killer or attacker:GetAttribute('Status')~='Monster' then return end
 local now=os.clock(); if now-(lastAttack[attacker] or 0)<Config.AttackCooldown then return end
 lastAttack[attacker]=now; attacker:SetAttribute('AttackUntil',workspace:GetServerTimeNow()+.5)
 local character=attacker.Character; local root=character and character:FindFirstChild('HumanoidRootPart'); local hum=character and character:FindFirstChildOfClass('Humanoid')
 if not root or not hum or hum.Health<=0 then return end
 local best,bestDistance=nil,Config.AttackRange
 for _,target in ipairs(Players:GetPlayers()) do
  local c=target.Character; local tr=c and c:FindFirstChild('HumanoidRootPart')
  if target:GetAttribute('Status')=='Alive' and not target:GetAttribute('Hidden') and tr then
   local delta=tr.Position-root.Position; local distance=delta.Magnitude
   if distance>0 and distance<bestDistance and root.CFrame.LookVector:Dot(delta.Unit)>.15 then
    local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances={character}
    local hit=workspace:Raycast(root.Position,delta,params)
    if hit and hit.Instance:IsDescendantOf(c) then best=target; bestDistance=distance end
   end
  end
 end
 if best then damagePlayer(best,Config.AttackDamage) end
end
-- A downed survivor can crawl until the bleed-out timer expires; another survivor can revive them.
damagePlayer=function(player,amount)
 if phase~='Round' or player:GetAttribute('Status')~='Alive' or player:GetAttribute('Hidden') then return end
 local c=player.Character; local h=c and c:FindFirstChildOfClass('Humanoid'); local root=c and c:FindFirstChild('HumanoidRootPart')
 if not h or not root or h.Health<=0 then return end
 if h.Health>amount then h.Health-=amount; return end
 h.Health=1; player:SetAttribute('Status','Downed'); player:SetAttribute('MoveMode','walk'); bleedout[player]=os.clock()+Config.BleedoutSeconds; player:SetAttribute('Bleedout',Config.BleedoutSeconds)
 local pr=Instance.new('ProximityPrompt'); pr.Name='RevivePrompt'; pr.ActionText='Поднять союзника'; pr.ObjectText=player.DisplayName; pr.HoldDuration=4; pr.MaxActivationDistance=8; pr.RequiresLineOfSight=true; pr.Parent=root
 guardedPrompt(pr,function(helper)
  local hc=helper.Character; local hr=hc and hc:FindFirstChild('HumanoidRootPart'); local hh=hc and hc:FindFirstChildOfClass('Humanoid')
  if phase~='Round' or helper==player or helper:GetAttribute('Status')~='Alive' or helper:GetAttribute('Hidden') or not hr or not hh or hh.Health<=0 or not root.Parent or (hr.Position-root.Position).Magnitude>10 or player:GetAttribute('Status')~='Downed' then return end
  bleedout[player]=nil; player:SetAttribute('Bleedout',nil); player:SetAttribute('Status','Alive'); h.Health=math.min(Config.ReviveHealth,h.MaxHealth); pr:Destroy()
 end)
end
remote.OnServerEvent:Connect(function(player, action, value)
 if type(action)~='string' or #action>20 then return end
 local now=os.clock(); local last=lastRequest[player] or 0; if now-last<.02 then return end; lastRequest[player]=now
 if action=='Play' then player:SetAttribute('Ready',true); return end
 if action=='Attack' then validAttack(player); return end
 if phase~='Round' or player:GetAttribute('Status')~='Alive' then return end
 local c=player.Character; local h=c and c:FindFirstChildOfClass('Humanoid'); local r=c and c:FindFirstChild('HumanoidRootPart'); if not h or not r or h.Health<=0 then return end
 if action=='Move' and (value=='walk' or value=='sprint' or value=='crouch') then player:SetAttribute('MoveMode',value)
 elseif action=='Noise' and (player:GetAttribute('Noise') or 0)>0 then
  player:SetAttribute('Noise',player:GetAttribute('Noise')-1); hear(r.Position,110)
 elseif action=='Heal' and (player:GetAttribute('Medkit') or 0)>0 and h.Health<h.MaxHealth then
  player:SetAttribute('Medkit',player:GetAttribute('Medkit')-1); h.Health=math.min(h.MaxHealth,h.Health+45); hear(r.Position,25)
 elseif action=='Unhide' and player:GetAttribute('Hidden') then
  release(player,true)
 end
end)
local function interactPart(name,pos,color,action,hold,callback)
 local p=map.make(map.objects,name,Vector3.new(4,4,4),pos,color,Enum.Material.Metal)
 local pr=map.prompt(p,action,name,hold)
 guardedPrompt(pr,function(player)
  local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
  if phase~='Round' or player:GetAttribute('Status')~='Alive' or not root or (root.Position-p.Position).Magnitude>12 then return end
  callback(player,p,pr)
 end)
 return p
end
local function roundObjects()
 map.objects:ClearAllChildren(); completed=0; escapeOpen=false; state:SetAttribute('Completed',0)
 local candidates={Vector3.new(-95,2,55),Vector3.new(-45,2,-65),Vector3.new(15,2,35),Vector3.new(75,2,-35),Vector3.new(95,2,65),Vector3.new(-90,2,-30),Vector3.new(35,2,-70)}
 for i=#candidates,2,-1 do local j=math.random(i); candidates[i],candidates[j]=candidates[j],candidates[i] end
 for i=1,Config.FuseCount do
  interactPart('Реле '..i,candidates[i],Color3.fromRGB(135,102,50),'Чинить (0/'..Config.RepairSegments..')',3,function(player,p,pr)
   if p:GetAttribute('Done') then return end
   local progress=(p:GetAttribute('Progress') or 0)+1; p:SetAttribute('Progress',progress); hear(p.Position,85)
   if progress<Config.RepairSegments then pr.ActionText='Чинить ('..progress..'/'..Config.RepairSegments..')'; return end
   p:SetAttribute('Done',true); completed+=1; state:SetAttribute('Completed',completed); p.Color=Color3.fromRGB(64,160,115); pr.Enabled=false
   publish('Реле: '..completed..'/'..Config.FuseCount..'  •  '..(completed==Config.FuseCount and 'Откройте эвакуационный шлюз' or 'Восстановите питание'))
  end)
 end
 interactPart('Эвакуационный шлюз',Vector3.new(105,3,-77),Color3.fromRGB(130,45,45),'Открыть / сбежать',3,function(player,p)
  if completed<Config.FuseCount then return end
  escapeOpen=true; p.Color=Color3.fromRGB(55,170,105); player:SetAttribute('Status','Escaped'); teleport(player,map.lobby)
 end)
 -- Low barricades support a deliberate, noisy traversal between chase lanes.
 for _,pos in ipairs({Vector3.new(-105,2,34),Vector3.new(-35,2,-34),Vector3.new(25,2,0),Vector3.new(85,2,34)}) do
  local barrier=interactPart('Завал',pos,Color3.fromRGB(94,73,57),'Перелезть',.6,function(player,p)
   if player:GetAttribute('Hidden') then return end
   local c=player.Character; local root=c and c:FindFirstChild('HumanoidRootPart'); if not root then return end
   local side=root.Position.Z<p.Position.Z and -1 or 1
   local destination=Vector3.new(p.Position.X,3,p.Position.Z-side*6)
   local params=OverlapParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances={c,p}
   for _,obstacle in ipairs(workspace:GetPartBoundsInBox(CFrame.new(destination),Vector3.new(3,5,3),params)) do if obstacle.CanCollide then return end end
   c:PivotTo(CFrame.new(destination)*root.CFrame.Rotation); hear(p.Position,55)
  end)
  barrier.Size=Vector3.new(7,4,2); barrier.Material=Enum.Material.WoodPlanks
 end
 for i,pos in ipairs({Vector3.new(-100,3,0),Vector3.new(-35,3,68),Vector3.new(35,3,-35),Vector3.new(95,3,10)}) do
  interactPart('Шкаф',pos,Color3.fromRGB(70,78,72),'Спрятаться',.7,function(player,p)
   if player:GetAttribute('Hidden') or p:GetAttribute('Occupied') then return end
   local c=player.Character; local r=c and c:FindFirstChild('HumanoidRootPart'); if not r then return end
   local pr=p:FindFirstChildOfClass('ProximityPrompt'); if not pr then return end
   local record={locker=p,prompt=pr,character=c,root=r,exit=c:GetPivot(),visibility={}}
   for _,item in ipairs(c:GetDescendants()) do
    if item:IsA('BasePart') or item:IsA('Decal') then record.visibility[item]=item.Transparency; item.Transparency=1 end
   end
   hiding[player]=record; p:SetAttribute('Occupied',true); pr.Enabled=false; player:SetAttribute('Hidden',true)
   c:PivotTo(p.CFrame*CFrame.new(0,0,-3)); r.Anchored=true
  end)
 end
end
-- A single low-frequency task controls occasional light flickers.
task.spawn(function()
 while map.root.Parent do
  task.wait(math.random(9,18))
  if phase=='Round' and #map.lamps>0 then
   local lamp=map.lamps[math.random(1,#map.lamps)]
   if lamp.Parent then lamp.Enabled=false; task.wait(.16); if lamp.Parent then lamp.Enabled=true end end
  end
 end
end)
-- Server owns movement speed, stamina, fear and noise; clients only request intent.
task.spawn(function()
 while true do
  for _,p in ipairs(Players:GetPlayers()) do
   if phase=='Round' and p:GetAttribute('Status')=='Downed' then
    local c=p.Character; local h=c and c:FindFirstChildOfClass('Humanoid')
    if h then h.WalkSpeed=3; if bleedout[p] then local left=math.max(0,math.ceil(bleedout[p]-os.clock())); p:SetAttribute('Bleedout',left); if left<=0 then bleedout[p]=nil; h.Health=0 end end end
   elseif phase=='Round' and p:GetAttribute('Status')=='Monster' then
    local h=p.Character and p.Character:FindFirstChildOfClass('Humanoid'); if h then h.WalkSpeed=Config.MonsterPlayerSpeed end
   elseif phase=='Round' and p:GetAttribute('Status')=='Alive' then
    local c=p.Character; local h=c and c:FindFirstChildOfClass('Humanoid'); local r=c and c:FindFirstChild('HumanoidRootPart')
    if h and r and h.Health>0 then
     local stamina=p:GetAttribute('Stamina') or 100; local mode=p:GetAttribute('MoveMode'); local moving=h.MoveDirection.Magnitude>.1
     local exhausted=p:GetAttribute('Exhausted') or false
     if exhausted and stamina>=25 then exhausted=false end
     if mode=='sprint' and not exhausted and moving and not p:GetAttribute('Hidden') then
      stamina=math.max(0,stamina-3-((p:GetAttribute('Fear') or 0)>=70 and 1 or 0)); h.WalkSpeed=Config.SprintSpeed; hear(r.Position,45)
      if stamina<=0 then exhausted=true end
     else stamina=math.min(100,stamina+1.7); h.WalkSpeed=mode=='crouch' and Config.CrouchSpeed or Config.WalkSpeed end
     p:SetAttribute('Exhausted',exhausted)
     p:SetAttribute('Stamina',math.floor(stamina*10)/10)
     local mr=monsterRoot(); local fear=p:GetAttribute('Fear') or 0
     fear=math.clamp(fear+(mr and (mr.Position-r.Position).Magnitude<45 and 2 or -1),0,100); p:SetAttribute('Fear',fear)
    end
   end
  end
  task.wait(.25)
 end
end)
task.spawn(function()
 while true do
  phase='Lobby'; for t=Config.Intermission,1,-1 do publish('ЛОББИ  •  Начало через '..t..'  •  Игроков: '..#Players:GetPlayers()); task.wait(1) end
  local ready={}; for _,p in ipairs(Players:GetPlayers()) do if p:GetAttribute('Ready') then table.insert(ready,p) end end
  if #ready>=Config.MinimumPlayers then
   roundId+=1; local thisRound=roundId; phase='Round'; roundObjects()
   killer=#ready>=Config.PlayerMonsterMinimum and ready[math.random(1,#ready)] or nil
   local escaped=0
   for i,p in ipairs(ready) do
    local isKiller=p==killer
    p:SetAttribute('Result',nil); p:SetAttribute('Role',isKiller and 'Monster' or 'Survivor'); p:SetAttribute('Status',isKiller and 'Monster' or 'Alive'); p:SetAttribute('Hidden',false); p:SetAttribute('Stamina',100); p:SetAttribute('Fear',0); p:SetAttribute('Noise',2); p:SetAttribute('Medkit',1); p:SetAttribute('MoveMode','walk'); p:SetAttribute('Exhausted',false)
    if not p.Character or not p.Character:FindFirstChildOfClass('Humanoid') or p.Character:FindFirstChildOfClass('Humanoid').Health<=0 then p:LoadCharacter() end
    teleport(p,isKiller and Vector3.new(95,4,70) or map.spawn+Vector3.new((i-1)*3,0,0))
    if isKiller and p.Character then local mark=Instance.new('Highlight'); mark.Name='MonsterMark'; mark.FillColor=Color3.fromRGB(105,16,20); mark.OutlineColor=Color3.fromRGB(210,50,35); mark.DepthMode=Enum.HighlightDepthMode.Occluded; mark.Parent=p.Character end
   end
   local function startAI()
    hear=Monster.start(map,Config,function() return phase=='Round' and thisRound==roundId end,function(event,victim) if event=='attack' then damagePlayer(victim,Config.AttackDamage) end end)
   end
   if not killer then startAI() else
    local nextNoise=0
    hear=function(pos,strength)
     local root=monsterRoot(); local now=os.clock()
     if killer and killer.Parent and root and now>=nextNoise and (root.Position-pos).Magnitude<strength then
      nextNoise=now+2.5; remote:FireClient(killer,'Noise',pos)
     end
    end
   end
   for t=Config.RoundDuration,1,-1 do
    if killer and (not killer.Parent or killer:GetAttribute('Status')~='Monster') then killer=nil; startAI() end
    local alive=0; escaped=0
    for _,p in ipairs(ready) do if p.Parent then local status=p:GetAttribute('Status'); if status=='Alive' or status=='Downed' then alive+=1 elseif status=='Escaped' then escaped+=1 end end end
    publish('Реле '..completed..'/'..Config.FuseCount..'  •  '..(escapeOpen and 'Шлюз открыт' or 'Найдите реле')..'  •  '..string.format('%02d:%02d',math.floor(t/60),t%60)..'  •  Живы: '..alive)
    if alive==0 then break end; task.wait(1)
   end
   escaped=0; for _,p in ipairs(ready) do if p.Parent and p:GetAttribute('Status')=='Escaped' then escaped+=1 end end
   phase='Results'; hear=function() end
   for _,p in ipairs(ready) do
    release(p,false); bleedout[p]=nil
    if p.Parent then
     local won=p:GetAttribute('Role')=='Monster' and escaped==0 or p:GetAttribute('Status')=='Escaped'; p:SetAttribute('Result',won and 'ПОБЕДА' or 'ПОРАЖЕНИЕ'); p:SetAttribute('Status','Lobby'); p:SetAttribute('Role','Waiting'); p:SetAttribute('Hidden',false); p:SetAttribute('Ready',false)
     local c=p.Character; local r=c and c:FindFirstChild('HumanoidRootPart'); if r then r.Anchored=false end
     p:LoadCharacter()
    end
   end
   killer=nil; publish('РАУНД ЗАВЕРШЁН'); task.wait(8)
  else publish('Нажмите PLAY, чтобы присоединиться'); task.wait(3) end
 end
end)
]=]
source.Client = [=[local Debris=game:GetService('Debris')
local Players=game:GetService('Players')
local UIS=game:GetService('UserInputService')
local RS=game:GetService('ReplicatedStorage')
local RunService=game:GetService('RunService')
local SoundService=game:GetService('SoundService')
local player=Players.LocalPlayer
local shared=RS:WaitForChild('Silence'); local remote=shared:WaitForChild('Action'); local state=shared:WaitForChild('State'); local config=require(shared:WaitForChild('Config'))
local gui=Instance.new('ScreenGui'); gui.Name='SilenceHUD'; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=true; gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling; gui.Parent=player:WaitForChild('PlayerGui')
local white=Color3.fromRGB(229,227,214); local muted=Color3.fromRGB(157,159,151); local red=Color3.fromRGB(165,46,42); local dark=Color3.fromRGB(17,19,18)
local function frame(name,parent,size,pos,color,transparency,z)
 local f=Instance.new('Frame'); f.Name=name; f.Size=size; f.Position=pos; f.BackgroundColor3=color or dark; f.BackgroundTransparency=transparency or 0; f.BorderSizePixel=0; f.ZIndex=z or 1; f.Parent=parent; return f
end
local function label(name,parent,size,pos,text,textSize,z)
 local l=Instance.new('TextLabel'); l.Name=name; l.Size=size; l.Position=pos; l.BackgroundTransparency=1; l.TextColor3=white; l.Font=Enum.Font.Gotham; l.TextSize=textSize or 14; l.Text=text; l.TextWrapped=true; l.TextXAlignment=Enum.TextXAlignment.Left; l.ZIndex=z or 2; l.Parent=parent; return l
end
local function button(name,parent,size,pos,text,z)
 local b=Instance.new('TextButton'); b.Name=name; b.Size=size; b.Position=pos; b.BackgroundColor3=Color3.fromRGB(49,53,48); b.BackgroundTransparency=.12; b.BorderSizePixel=0; b.Text=text; b.Font=Enum.Font.GothamBold; b.TextSize=14; b.TextColor3=white; b.ZIndex=z or 2; b.Parent=parent; return b
end
local hud=frame('HUD',gui,UDim2.fromScale(1,1),UDim2.new(),dark,1)
-- Objective: large count and status on a restrained translucent strip.
local objective=frame('Objective',hud,UDim2.fromOffset(350,80),UDim2.new(0,26,0,40),dark,.22)
local objectiveAccent=frame('Accent',objective,UDim2.fromOffset(3,80),UDim2.new(),red,0)
local objectiveCount=label('Count',objective,UDim2.fromOffset(54,65),UDim2.fromOffset(14,5),'3',36); objectiveCount.Font=Enum.Font.GothamBold
local objectiveName=label('Title',objective,UDim2.fromOffset(258,25),UDim2.fromOffset(72,10),'ВОССТАНОВИТЕ ПИТАНИЕ',14); objectiveName.Font=Enum.Font.GothamBold
local objectiveStatus=label('State',objective,UDim2.fromOffset(260,36),UDim2.fromOffset(72,33),'',12); objectiveStatus.TextColor3=muted
-- Survivor roster uses actual replicated game states, not decorative portraits.
local roster=frame('Roster',hud,UDim2.fromOffset(260,240),UDim2.new(0,26,1,-338),dark,1)
local rosterTitle=label('Title',roster,UDim2.fromOffset(230,20),UDim2.new(), 'ВЫЖИВШИЕ',11); rosterTitle.TextColor3=muted; rosterTitle.Font=Enum.Font.GothamBold
local cards=frame('Cards',roster,UDim2.new(1,0,1,-26),UDim2.fromOffset(0,26),dark,1)
local list=Instance.new('UIListLayout'); list.SortOrder=Enum.SortOrder.LayoutOrder; list.Padding=UDim.new(0,4); list.Parent=cards
local cardByPlayer={}
local function makeCard(other)
 local card=frame('Survivor',cards,UDim2.fromOffset(246,34),UDim2.new(),dark,.3)
 local icon=frame('Icon',card,UDim2.fromOffset(28,28),UDim2.fromOffset(3,3),Color3.fromRGB(92,100,88),.08)
 local iconText=label('Symbol',icon,UDim2.fromScale(1,1),UDim2.new(),'•',21); iconText.TextXAlignment=Enum.TextXAlignment.Center
 local name=label('PlayerName',card,UDim2.fromOffset(128,30),UDim2.fromOffset(40,2),other.DisplayName,13); name.TextTruncate=Enum.TextTruncate.AtEnd
 local status=label('Condition',card,UDim2.fromOffset(74,30),UDim2.fromOffset(167,2),'',10); status.TextXAlignment=Enum.TextXAlignment.Right
 local record={root=card,icon=icon,iconText=iconText,name=name,status=status}; cardByPlayer[other]=record; return record
end
Players.PlayerRemoving:Connect(function(other) local c=cardByPlayer[other]; if c then c.root:Destroy(); cardByPlayer[other]=nil end end)
local bottom=frame('Vitals',hud,UDim2.fromOffset(280,71),UDim2.new(0,26,1,-94),dark,.25)
local hpLabel=label('Health',bottom,UDim2.fromOffset(125,18),UDim2.fromOffset(10,4),'ЗДОРОВЬЕ',10); hpLabel.TextColor3=muted
local hpValue=label('HP',bottom,UDim2.fromOffset(130,18),UDim2.fromOffset(140,4),'',10); hpValue.TextXAlignment=Enum.TextXAlignment.Right
local hpBack=frame('HealthTrack',bottom,UDim2.fromOffset(260,5),UDim2.fromOffset(10,24),Color3.fromRGB(54,56,51),0)
local hpFill=frame('Fill',hpBack,UDim2.fromScale(1,1),UDim2.new(),red,0)
local staminaLabel=label('Stamina',bottom,UDim2.fromOffset(140,18),UDim2.fromOffset(10,31),'ВЫНОСЛИВОСТЬ',10); staminaLabel.TextColor3=muted
local staminaValue=label('StaminaValue',bottom,UDim2.fromOffset(130,18),UDim2.fromOffset(140,31),'',10); staminaValue.TextXAlignment=Enum.TextXAlignment.Right
local staminaBack=frame('StaminaTrack',bottom,UDim2.fromOffset(260,5),UDim2.fromOffset(10,53),Color3.fromRGB(54,56,51),0)
local staminaFill=frame('Fill',staminaBack,UDim2.fromScale(1,1),UDim2.new(),white,0)
local itemPanel=frame('Items',hud,UDim2.fromOffset(260,96),UDim2.new(1,-286,1,-120),dark,.3)
local itemTitle=label('Title',itemPanel,UDim2.fromOffset(236,20),UDim2.fromOffset(12,6),'СНАРЯЖЕНИЕ',11); itemTitle.TextColor3=muted; itemTitle.Font=Enum.Font.GothamBold
local itemText=label('ItemsText',itemPanel,UDim2.fromOffset(236,58),UDim2.fromOffset(12,30),'',13)
local roleLabel=label('Role',hud,UDim2.fromOffset(450,32),UDim2.new(.5,-225,0,24),'',15); roleLabel.TextXAlignment=Enum.TextXAlignment.Center; roleLabel.Font=Enum.Font.GothamBold
local tips=label('Tips',hud,UDim2.new(.62,0,0,40),UDim2.new(.19,0,1,-52),'',11); tips.TextXAlignment=Enum.TextXAlignment.Center; tips.TextColor3=muted
local exitButton=button('LeaveLocker',hud,UDim2.fromOffset(240,44),UDim2.new(.5,-120,.73,0),'ВЫЙТИ ИЗ ШКАФА  [X]'); exitButton.BackgroundColor3=red; exitButton.Visible=false
exitButton.Activated:Connect(function() remote:FireServer('Unhide') end)
local attackButton=button('Attack',hud,UDim2.fromOffset(160,45),UDim2.new(1,-186,1,-173),'АТАКА  [F]'); attackButton.BackgroundColor3=red; attackButton.Visible=false
attackButton.Activated:Connect(function() remote:FireServer('Attack') end)
local soundButton=button('Sound',hud,UDim2.fromOffset(115,32),UDim2.new(1,-141,0,40),'ЗВУК: ВКЛ')
local soundEnabled=true
soundButton.Activated:Connect(function() soundEnabled=not soundEnabled; soundButton.Text=soundEnabled and 'ЗВУК: ВКЛ' or 'ЗВУК: ВЫКЛ' end)
-- Menu is a separate high-Z panel so it cannot hide the result or interfere with the HUD.
local shade=frame('Menu',gui,UDim2.fromScale(1,1),UDim2.new(),Color3.fromRGB(6,8,7),.08,20)
frame('MenuStripe',shade,UDim2.fromOffset(4,160),UDim2.new(.14,0,.29,0),red,0,21)
local eyebrow=label('Eyebrow',shade,UDim2.fromOffset(420,30),UDim2.new(.14,24,.29,0),'МНОГОПОЛЬЗОВАТЕЛЬСКИЙ ХОРРОР',12,21); eyebrow.TextColor3=muted
local title=label('Title',shade,UDim2.new(.7,0,0,100),UDim2.new(.14,24,.34,0),'ПАЛАТА\nТИШИНЫ',40,21); title.Font=Enum.Font.GothamBold
local author=label('Subtitle',shade,UDim2.fromOffset(400,34),UDim2.new(.14,24,.53,0),'Он слышит то, чего не видит.',15,21); author.TextColor3=muted
local play=button('Play',shade,UDim2.fromOffset(210,48),UDim2.new(.14,24,.62,0),'ИГРАТЬ   →',21); play.BackgroundColor3=red
play.Activated:Connect(function() remote:FireServer('Play'); shade.Visible=false end)
local resultBackground=frame('ResultPanel',gui,UDim2.new(1,0,0,140),UDim2.new(0,0,.35,0),dark,.15,30); resultBackground.Visible=false
local result=label('Result',resultBackground,UDim2.fromScale(1,1),UDim2.new(),'',38,31); result.Font=Enum.Font.GothamBold; result.TextXAlignment=Enum.TextXAlignment.Center
local function sound(name,id,speed)
 local s=Instance.new('Sound'); s.Name=name; s.SoundId=id; s.Volume=0; s.Looped=true; s.PlaybackSpeed=speed; s.Parent=SoundService; s:Play(); return s
end
local ambience=sound('SilenceAmbience','rbxasset://sounds/action_falling.ogg',.4)
local footsteps=sound('SilenceThreat','rbxasset://sounds/action_footsteps_plastic.mp3',.65)
remote.OnClientEvent:Connect(function(kind,pos)
 if kind~='Noise' or typeof(pos)~='Vector3' or player:GetAttribute('Role')~='Monster' then return end
 local marker=Instance.new('Part'); marker.Name='NoiseMarker'; marker.Size=Vector3.new(1,1,1); marker.Transparency=1; marker.Anchored=true; marker.CanCollide=false; marker.CanQuery=false; marker.Position=pos+Vector3.new(0,5,0); marker.Parent=workspace
 local b=Instance.new('BillboardGui'); b.Size=UDim2.fromOffset(90,38); b.AlwaysOnTop=true; b.Parent=marker
 local text=label('Noise',b,UDim2.fromScale(1,1),UDim2.new(),'ШУМ',20); text.TextColor3=Color3.fromRGB(255,130,75); text.TextStrokeTransparency=.3; text.Font=Enum.Font.GothamBold; text.TextXAlignment=Enum.TextXAlignment.Center
 Debris:AddItem(marker,2.5)
end)
local function move(mode) remote:FireServer('Move',mode) end
UIS.InputBegan:Connect(function(input,processed)
 if not processed and player:GetAttribute('Role')=='Monster' and (input.KeyCode==Enum.KeyCode.F or input.UserInputType==Enum.UserInputType.MouseButton1) then remote:FireServer('Attack'); return end
 if input.KeyCode==Enum.KeyCode.X and player:GetAttribute('Hidden') then remote:FireServer('Unhide'); return end
 if processed then return end
 if input.KeyCode==Enum.KeyCode.LeftShift then move('sprint') elseif input.KeyCode==Enum.KeyCode.C then move('crouch') elseif input.KeyCode==Enum.KeyCode.H then remote:FireServer('Heal') elseif input.KeyCode==Enum.KeyCode.Q then remote:FireServer('Noise') elseif input.KeyCode==Enum.KeyCode.E and player:GetAttribute('Hidden') then remote:FireServer('Unhide') end
end)
UIS.InputEnded:Connect(function(input) if input.KeyCode==Enum.KeyCode.LeftShift or input.KeyCode==Enum.KeyCode.C then move('walk') end end)
player:GetAttributeChangedSignal('Result'):Connect(function()
 local text=player:GetAttribute('Result'); if not text then return end
 result.Text=text; resultBackground.Visible=true; task.delay(7,function() resultBackground.Visible=false; shade.Visible=true end)
end)
local nextUpdate=0
RunService.Heartbeat:Connect(function()
 if os.clock()<nextUpdate then return end; nextUpdate=os.clock()+.2
 local role=player:GetAttribute('Role'); local status=player:GetAttribute('Status'); local killer=role=='Monster'
 exitButton.Visible=player:GetAttribute('Hidden')==true; attackButton.Visible=killer and status=='Monster'
 objectiveCount.Text=killer and '!' or tostring(math.max(0,config.FuseCount-(state:GetAttribute('Completed') or 0)))
 objectiveName.Text=killer and 'НАЙДИТЕ ВЫЖИВШИХ' or 'ВОССТАНОВИТЕ ПИТАНИЕ'; objectiveStatus.Text=state.Value
 roleLabel.Text=killer and 'СЛУШАТЕЛЬ' or (status=='Downed' and ('РАНЕНИЕ  •  '..(player:GetAttribute('Bleedout') or 0)..' С ДО ГИБЕЛИ') or (role=='Survivor' and 'ВЫЖИВШИЙ' or ''))
 roleLabel.TextColor3=status=='Downed' and red or white
 tips.Text=killer and 'F / ЛКМ — атака  •  Следите за шумом' or 'SHIFT бег   •   C присесть   •   H аптечка   •   Q шум   •   E взаимодействие   •   X выйти'
 itemText.Text=killer and 'F   АТАКА\nСЛУШАЙТЕ И ИЩИТЕ' or ('[H] АПТЕЧКА   '..(player:GetAttribute('Medkit') or 0)..'\n[Q] ШУМОВАЯ ПРИМАНКА   '..(player:GetAttribute('Noise') or 0)..'\nСТРАХ   '..(player:GetAttribute('Fear') or 0))
 local h=player.Character and player.Character:FindFirstChildOfClass('Humanoid'); local health=h and h.Health or 0; local maxHealth=h and h.MaxHealth or 100; local stamina=player:GetAttribute('Stamina') or 0
 hpValue.Text=string.format('%.0f / %.0f',health,maxHealth); hpFill.Size=UDim2.fromScale(math.clamp(health/math.max(1,maxHealth),0,1),1)
 staminaValue.Text=string.format('%.0f / 100',stamina); staminaFill.Size=UDim2.fromScale(math.clamp(stamina/100,0,1),1)
 local all=Players:GetPlayers(); table.sort(all,function(a,b) return a.UserId<b.UserId end)
 local rank=0
 for _,other in ipairs(all) do
  local otherRole=other:GetAttribute('Role'); local visible=otherRole~='Monster' and (otherRole=='Survivor' or role=='Waiting')
  local card=cardByPlayer[other] or makeCard(other); card.root.Visible=visible
  if visible then
   rank+=1; card.root.LayoutOrder=rank
   local condition=other:GetAttribute('Status'); local oh=other.Character and other.Character:FindFirstChildOfClass('Humanoid')
   local labelText=condition=='Downed' and 'РАНЕН' or condition=='Dead' and 'ПОГИБ' or condition=='Escaped' and 'СПАСЁН' or (oh and oh.Health<oh.MaxHealth and 'УШИБ' or 'ЦЕЛ')
   card.name.Text=other.DisplayName; card.status.Text=labelText; card.status.TextColor3=(condition=='Downed' or condition=='Dead') and red or white
   card.icon.BackgroundColor3=(condition=='Downed' or condition=='Dead') and red or Color3.fromRGB(92,100,88)
   card.iconText.Text=condition=='Dead' and '×' or condition=='Downed' and '!' or '•'
  end
 end
 local active=status=='Alive' or status=='Downed'; local monster=workspace:FindFirstChild('SilenceMap'); monster=monster and monster:FindFirstChild('TheListener'); local mr=monster and monster:FindFirstChild('HumanoidRootPart'); local pr=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
 if not mr then for _,other in ipairs(all) do if other:GetAttribute('Status')=='Monster' and other.Character then mr=other.Character:FindFirstChild('HumanoidRootPart'); break end end end
 local proximity=mr and pr and math.clamp(1-(mr.Position-pr.Position).Magnitude/85,0,1) or 0
 ambience.Volume=(soundEnabled and active) and (.05+proximity*.12) or 0; footsteps.Volume=(soundEnabled and active) and proximity*.3 or 0
end)
]=]
source.Animation = [=[-- Procedural poses are rendered locally for every player; gameplay remains server-authoritative.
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
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")
for _, spec in ipairs({{ReplicatedStorage, "Silence"}, {ServerScriptService, "SilenceModules"}, {ServerScriptService, "SilenceServer"}, {StarterPlayer.StarterPlayerScripts, "SilenceClient"}, {StarterPlayer.StarterPlayerScripts, "SilenceAnimation"}}) do local item = spec[1]:FindFirstChild(spec[2]); if item then item:Destroy() end end
local shared = Instance.new("Folder"); shared.Name = "Silence"; shared.Parent = ReplicatedStorage
local action = Instance.new("RemoteEvent"); action.Name = "Action"; action.Parent = shared
local state = Instance.new("StringValue"); state.Name = "State"; state.Value = "Загрузка..."; state.Parent = shared
local function scriptObject(class, name, text, parent)
 local s = Instance.new(class); s.Name = name; s.Source = text; s.Parent = parent; return s
end
scriptObject("ModuleScript", "Config", source.Config, shared)
local modules = Instance.new("Folder"); modules.Name = "SilenceModules"; modules.Parent = ServerScriptService
scriptObject("ModuleScript", "Map", source.Map, modules)
scriptObject("ModuleScript", "Monster", source.Monster, modules)
scriptObject("Script", "SilenceServer", source.Server, ServerScriptService)
scriptObject("LocalScript", "SilenceClient", source.Client, StarterPlayer.StarterPlayerScripts)
scriptObject("LocalScript", "SilenceAnimation", source.Animation, StarterPlayer.StarterPlayerScripts)
print("ПАЛАТА ТИШИНЫ установлена. Сохраните место и запустите Play для проверки.")
