-- Paste the entire file into the Roblox Studio command bar in EDIT mode.
local source = {}
source.Config = [=[local Config = {
 Title = "ПАЛАТА ТИШИНЫ", MinimumPlayers = 1, Intermission = 20, RoundDuration = 480,
 WalkSpeed = 12, SprintSpeed = 20, CrouchSpeed = 7, StaminaMax = 100,
 FuseCount = 3, MonsterSpeed = 13, ChaseSpeed = 19,
}
return Config
]=]
source.Map = [=[local Map = {}
local function part(parent, name, size, pos, color, material)
 local p = Instance.new('Part'); p.Name = name; p.Size = size; p.Position = pos; p.Anchored = true
 p.Color = color or Color3.fromRGB(52,55,54); p.Material = material or Enum.Material.Concrete; p.Parent = parent
 return p
end
local function prompt(parent, action, object, hold)
 local p = Instance.new('ProximityPrompt'); p.ActionText = action; p.ObjectText = object; p.HoldDuration = hold or 0.7
 p.MaxActivationDistance = 9; p.RequiresLineOfSight = false; p.Parent = parent; return p
end
function Map.build()
 local old = workspace:FindFirstChild('SilenceMap'); if old then old:Destroy() end
 local root = Instance.new('Folder'); root.Name = 'SilenceMap'; root.Parent = workspace
 local floor = Color3.fromRGB(46,49,48); local wall = Color3.fromRGB(76,80,74)
 part(root,'Ground',Vector3.new(240,2,180),Vector3.new(0,-1,0),floor)
 part(root,'Ceiling',Vector3.new(240,2,180),Vector3.new(0,19,0),Color3.fromRGB(35,38,37))
 for _, x in ipairs({-120,120}) do part(root,'OuterWall',Vector3.new(2,20,180),Vector3.new(x,9,0),wall) end
 for _, z in ipairs({-90,90}) do part(root,'OuterWall',Vector3.new(240,20,2),Vector3.new(0,9,z),wall) end
 -- Each partition contains generous openings for pathfinding and looping chases.
 for _, z in ipairs({-50,-18,18,50}) do
  for _, x in ipairs({-90,-30,30,90}) do
   part(root,'Partition',Vector3.new(42,20,2),Vector3.new(x,9,z),wall)
  end
 end
 for _, x in ipairs({-60,0,60}) do
  for _, z in ipairs({-70,-34,0,34,70}) do
   part(root,'Divider',Vector3.new(2,20,20),Vector3.new(x,9,z),wall)
  end
 end
 local patrol = {}
 for _, x in ipairs({-100,-40,20,80}) do for _, z in ipairs({-75,-35,0,35,75}) do
  table.insert(patrol,Vector3.new(x,2,z))
  local lamp = part(root,'Lamp',Vector3.new(5,0.4,2),Vector3.new(x,17.7,z),Color3.fromRGB(176,174,143),Enum.Material.Glass)
  local light = Instance.new('PointLight'); light.Range = 29; light.Brightness = 0.8; light.Color = Color3.fromRGB(186,199,167); light.Parent = lamp
 end end
 for i=1,24 do
  local x = ((i*47)%210)-105; local z = ((i*67)%150)-75
  local desk = part(root,'AbandonedDesk',Vector3.new(8,3,4),Vector3.new(x,1.5,z),Color3.fromRGB(69,55,48),Enum.Material.Wood)
  if i%4==0 then local stain=part(root,'Stain',Vector3.new(5,.03,3),Vector3.new(x,0.03,z+4),Color3.fromRGB(89,25,24)); stain.CanCollide=false end
 end
 local lobby = part(root,'LobbyFloor',Vector3.new(42,2,42),Vector3.new(0,99,0),Color3.fromRGB(38,42,42))
 for _, x in ipairs({-21,21}) do part(root,'LobbyWall',Vector3.new(2,12,42),Vector3.new(x,106,0),wall) end
 for _, z in ipairs({-21,21}) do part(root,'LobbyWall',Vector3.new(42,12,2),Vector3.new(0,106,z),wall) end
 local lobbyLight=Instance.new('PointLight'); lobbyLight.Range=45; lobbyLight.Brightness=2; lobbyLight.Parent=lobby
 local objects = Instance.new('Folder'); objects.Name='Interactive'; objects.Parent=root
 return {root=root, objects=objects, patrol=patrol, lobby=Vector3.new(0,103,0), spawn=Vector3.new(-105,3,-75), make=part, prompt=prompt}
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
 for _, side in ipairs({-1,1}) do
  local limb=Instance.new('Part'); limb.Name='Arm'; limb.Size=Vector3.new(.8,6,.8); limb.Color=torso.Color; limb.CanCollide=false; limb.CFrame=root.CFrame*CFrame.new(side*2,-.2,0); limb.Parent=model
  local w=Instance.new('WeldConstraint'); w.Part0=root; w.Part1=limb; w.Parent=root
 end
 local hum=Instance.new('Humanoid'); hum.MaxHealth=100000; hum.Health=100000; hum.WalkSpeed=config.MonsterSpeed; hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None; hum.Parent=model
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
    nextAttack=now+2; local victim=nearest.Character and nearest.Character:FindFirstChildOfClass('Humanoid'); if victim then victim:TakeDamage(40); emit('attack',nearest) end
   end
   if now>=nextPath and destination then
    nextPath=now+1.5; local path=PathfindingService:CreatePath({AgentRadius=2,AgentHeight=6,AgentCanJump=true})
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
local function publish(text) state.Value=text end
local function teleport(player, pos)
 local c=player.Character; if c then c:PivotTo(CFrame.new(pos)) end
end
local function setupPlayer(player)
 player:SetAttribute('Status','Lobby'); player:SetAttribute('Stamina',100); player:SetAttribute('Fear',0); player:SetAttribute('Hidden',false); player:SetAttribute('Medkit',1); player:SetAttribute('Noise',2)
 player.CharacterAdded:Connect(function(char)
  local h=char:WaitForChild('Humanoid',10); if not h then return end
  h.WalkSpeed=Config.WalkSpeed
  h.Died:Connect(function() if player:GetAttribute('Status')=='Alive' then player:SetAttribute('Status','Dead'); player:SetAttribute('Hidden',false) end end)
  task.wait(.2); if player:GetAttribute('Status')~='Alive' then teleport(player,map.lobby) end
 end)
 if player.Character then teleport(player,map.lobby) end
end
Players.PlayerAdded:Connect(setupPlayer); for _,p in ipairs(Players:GetPlayers()) do setupPlayer(p) end
Players.PlayerRemoving:Connect(function(p) lastRequest[p]=nil end)
remote.OnServerEvent:Connect(function(player, action, value)
 if type(action)~='string' or #action>20 then return end
 local now=os.clock(); local last=lastRequest[player] or 0; if now-last<.02 then return end; lastRequest[player]=now
 if action=='Play' then player:SetAttribute('Ready',true); return end
 if phase~='Round' or player:GetAttribute('Status')~='Alive' then return end
 local c=player.Character; local h=c and c:FindFirstChildOfClass('Humanoid'); local r=c and c:FindFirstChild('HumanoidRootPart'); if not h or not r or h.Health<=0 then return end
 if action=='Move' and (value=='walk' or value=='sprint' or value=='crouch') then player:SetAttribute('MoveMode',value)
 elseif action=='Noise' and (player:GetAttribute('Noise') or 0)>0 then
  player:SetAttribute('Noise',player:GetAttribute('Noise')-1); hear(r.Position,110)
 elseif action=='Heal' and (player:GetAttribute('Medkit') or 0)>0 and h.Health<h.MaxHealth then
  player:SetAttribute('Medkit',player:GetAttribute('Medkit')-1); h.Health=math.min(h.MaxHealth,h.Health+45); hear(r.Position,25)
 elseif action=='Unhide' and player:GetAttribute('Hidden') then
  player:SetAttribute('Hidden',false); r.Anchored=false; for _,p in ipairs(c:GetDescendants()) do if p:IsA('BasePart') and p.Name~='HumanoidRootPart' then p.Transparency=0 end end
 end
end)
local function interactPart(name,pos,color,action,hold,callback)
 local p=map.make(map.objects,name,Vector3.new(4,4,4),pos,color,Enum.Material.Metal)
 local pr=map.prompt(p,action,name,hold)
 pr.Triggered:Connect(function(player)
  local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
  if phase~='Round' or player:GetAttribute('Status')~='Alive' or not root or (root.Position-p.Position).Magnitude>12 then return end
  callback(player,p,pr)
 end)
 return p
end
local function roundObjects()
 map.objects:ClearAllChildren(); completed=0; escapeOpen=false
 local candidates={Vector3.new(-95,2,55),Vector3.new(-45,2,-65),Vector3.new(15,2,35),Vector3.new(75,2,-35),Vector3.new(95,2,65),Vector3.new(-90,2,-30),Vector3.new(35,2,-70)}
 for i=#candidates,2,-1 do local j=math.random(i); candidates[i],candidates[j]=candidates[j],candidates[i] end
 for i=1,Config.FuseCount do
  interactPart('Реле '..i,candidates[i],Color3.fromRGB(135,102,50),'Восстановить питание',4,function(player,p,pr)
   if p:GetAttribute('Done') then return end; p:SetAttribute('Done',true); completed+=1; p.Color=Color3.fromRGB(64,160,115); pr.Enabled=false; hear(p.Position,85)
   publish('Реле: '..completed..'/'..Config.FuseCount..'  •  '..(completed==Config.FuseCount and 'Откройте эвакуационный шлюз' or 'Восстановите питание'))
  end)
 end
 interactPart('Эвакуационный шлюз',Vector3.new(105,3,-77),Color3.fromRGB(130,45,45),'Открыть / сбежать',3,function(player,p)
  if completed<Config.FuseCount then return end
  escapeOpen=true; p.Color=Color3.fromRGB(55,170,105); player:SetAttribute('Status','Escaped'); teleport(player,map.lobby)
 end)
 for i,pos in ipairs({Vector3.new(-100,3,0),Vector3.new(-35,3,68),Vector3.new(35,3,-35),Vector3.new(95,3,10)}) do
  interactPart('Шкаф',pos,Color3.fromRGB(70,78,72),'Спрятаться',.7,function(player,p)
   if player:GetAttribute('Hidden') or p:GetAttribute('Occupied') then return end
   local c=player.Character; local r=c and c:FindFirstChild('HumanoidRootPart'); if not r then return end
   p:SetAttribute('Occupied',true); player:SetAttribute('Hidden',true); c:PivotTo(p.CFrame*CFrame.new(0,0,-3)); r.Anchored=true
   for _,part in ipairs(c:GetDescendants()) do if part:IsA('BasePart') then part.Transparency=1 end end
   task.spawn(function() while p.Parent and player.Parent and player:GetAttribute('Hidden') and player:GetAttribute('Status')=='Alive' do task.wait(.5) end; if p.Parent then p:SetAttribute('Occupied',false) end; if r.Parent then r.Anchored=false end end)
  end)
 end
end
-- Server owns movement speed, stamina, fear and noise; clients only request intent.
task.spawn(function()
 while true do
  for _,p in ipairs(Players:GetPlayers()) do
   if phase=='Round' and p:GetAttribute('Status')=='Alive' then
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
     local monster=map.root:FindFirstChild('TheListener'); local mr=monster and monster:FindFirstChild('HumanoidRootPart'); local fear=p:GetAttribute('Fear') or 0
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
   for i,p in ipairs(ready) do
    p:SetAttribute('Status','Alive'); p:SetAttribute('Hidden',false); p:SetAttribute('Stamina',100); p:SetAttribute('Fear',0); p:SetAttribute('Noise',2); p:SetAttribute('Medkit',1); p:SetAttribute('MoveMode','walk'); p:SetAttribute('Exhausted',false)
    if not p.Character or not p.Character:FindFirstChildOfClass('Humanoid') or p.Character:FindFirstChildOfClass('Humanoid').Health<=0 then p:LoadCharacter() end
    teleport(p,map.spawn+Vector3.new((i-1)*3,0,0))
   end
   hear=Monster.start(map,Config,function() return phase=='Round' and thisRound==roundId end,function() end)
   for t=Config.RoundDuration,1,-1 do
    local alive=0; for _,p in ipairs(Players:GetPlayers()) do if p:GetAttribute('Status')=='Alive' then alive+=1 end end
    publish('Реле '..completed..'/'..Config.FuseCount..'  •  '..(escapeOpen and 'Шлюз открыт' or 'Найдите реле')..'  •  '..string.format('%02d:%02d',math.floor(t/60),t%60)..'  •  Живы: '..alive)
    if alive==0 then break end; task.wait(1)
   end
   phase='Results'; hear=function() end
   for _,p in ipairs(ready) do
    local won=p:GetAttribute('Status')=='Escaped'; p:SetAttribute('Result',won and 'ПОБЕГ' or 'ПОРАЖЕНИЕ'); p:SetAttribute('Status','Lobby'); p:SetAttribute('Hidden',false); p:SetAttribute('Ready',false)
    local c=p.Character; local r=c and c:FindFirstChild('HumanoidRootPart'); if r then r.Anchored=false end
    p:LoadCharacter()
   end
   publish('РАУНД ЗАВЕРШЁН'); task.wait(8)
  else publish('Нажмите PLAY, чтобы присоединиться'); task.wait(3) end
 end
end)
]=]
source.Client = [=[local Players=game:GetService('Players'); local UIS=game:GetService('UserInputService'); local RS=game:GetService('ReplicatedStorage'); local RunService=game:GetService('RunService')
local player=Players.LocalPlayer; local remote=RS:WaitForChild('Silence'):WaitForChild('Action'); local state=RS.Silence:WaitForChild('State')
local gui=Instance.new('ScreenGui'); gui.Name='SilenceHUD'; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild('PlayerGui')
local function label(name,size,pos,text,parent)
 local l=Instance.new('TextLabel'); l.Name=name; l.Size=size; l.Position=pos; l.BackgroundTransparency=1; l.TextColor3=Color3.fromRGB(222,226,215); l.Font=Enum.Font.Gotham; l.TextSize=16; l.Text=text; l.TextWrapped=true; l.Parent=parent or gui; return l
end
local shade=Instance.new('Frame'); shade.Size=UDim2.fromScale(1,1); shade.BackgroundColor3=Color3.fromRGB(5,9,9); shade.BackgroundTransparency=.18; shade.Parent=gui
local title=label('Title',UDim2.fromScale(.8,.16),UDim2.fromScale(.1,.25),'ПАЛАТА ТИШИНЫ',shade); title.Font=Enum.Font.GothamBold; title.TextSize=40
local subtitle=label('Subtitle',UDim2.fromScale(.8,.1),UDim2.fromScale(.1,.4),'Он слышит то, чего не видит.',shade)
local play=Instance.new('TextButton'); play.Size=UDim2.fromOffset(220,54); play.Position=UDim2.new(.5,-110,.57,0); play.BackgroundColor3=Color3.fromRGB(90,110,96); play.Text='PLAY'; play.Font=Enum.Font.GothamBold; play.TextSize=20; play.TextColor3=Color3.new(1,1,1); play.Parent=shade
play.Activated:Connect(function() remote:FireServer('Play'); shade.Visible=false end)
local top=label('Objectives',UDim2.new(.8,0,0,60),UDim2.new(.1,0,0,12),'',gui); top.Font=Enum.Font.GothamBold
local stats=label('Stats',UDim2.fromOffset(300,100),UDim2.new(0,20,1,-120),'',gui); stats.TextXAlignment=Enum.TextXAlignment.Left; stats.TextYAlignment=Enum.TextYAlignment.Bottom
local tips=label('Tips',UDim2.new(.65,0,0,50),UDim2.new(.175,0,1,-60),'SHIFT бег  •  C присесть  •  H аптечка  •  Q шум  •  E взаимодействие / выйти',gui); tips.TextSize=13
local result=label('Result',UDim2.fromScale(.6,.2),UDim2.fromScale(.2,.38),'',gui); result.Font=Enum.Font.GothamBold; result.TextSize=36; result.Visible=false
local function move(mode) remote:FireServer('Move',mode) end
UIS.InputBegan:Connect(function(input,processed)
 if processed then return end
 if input.KeyCode==Enum.KeyCode.LeftShift then move('sprint') elseif input.KeyCode==Enum.KeyCode.C then move('crouch') elseif input.KeyCode==Enum.KeyCode.H then remote:FireServer('Heal') elseif input.KeyCode==Enum.KeyCode.Q then remote:FireServer('Noise') elseif input.KeyCode==Enum.KeyCode.E and player:GetAttribute('Hidden') then remote:FireServer('Unhide') end
end)
UIS.InputEnded:Connect(function(input) if input.KeyCode==Enum.KeyCode.LeftShift or input.KeyCode==Enum.KeyCode.C then move('walk') end end)
player:GetAttributeChangedSignal('Result'):Connect(function()
 local text=player:GetAttribute('Result'); if not text then return end; result.Text=text; result.Visible=true; task.delay(7,function() result.Visible=false; shade.Visible=true end)
end)
RunService.RenderStepped:Connect(function()
 top.Text=state.Value
 local h=player.Character and player.Character:FindFirstChildOfClass('Humanoid')
 stats.Text=string.format('ЗДОРОВЬЕ  %d\nВЫНОСЛИВОСТЬ  %d\nСТРАХ  %d\nАПТЕЧКА %d   •   ШУМ %d',h and h.Health or 0,player:GetAttribute('Stamina') or 0,player:GetAttribute('Fear') or 0,player:GetAttribute('Medkit') or 0,player:GetAttribute('Noise') or 0)
end)
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")
for _, spec in ipairs({{ReplicatedStorage, "Silence"}, {ServerScriptService, "SilenceModules"}, {ServerScriptService, "SilenceServer"}, {StarterPlayer.StarterPlayerScripts, "SilenceClient"}}) do local item = spec[1]:FindFirstChild(spec[2]); if item then item:Destroy() end end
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
print("ПАЛАТА ТИШИНЫ установлена. Сохраните место и запустите Play для проверки.")
