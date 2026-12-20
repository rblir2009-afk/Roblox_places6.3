local Players=game:GetService('Players')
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
