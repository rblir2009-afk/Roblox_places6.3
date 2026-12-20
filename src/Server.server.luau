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
 player:SetAttribute('Status','Lobby'); player:SetAttribute('Stamina',100); player:SetAttribute('Fear',0); player:SetAttribute('Hidden',false); player:SetAttribute('Medkit',1); player:SetAttribute('Noise',2)
 player.CharacterAdded:Connect(function(char)
  local h=char:WaitForChild('Humanoid',10); if not h then return end
  h.WalkSpeed=Config.WalkSpeed
  h.Died:Connect(function() release(player,false); if player:GetAttribute('Status')=='Alive' then player:SetAttribute('Status','Dead') end end)
  task.wait(.2); if player:GetAttribute('Status')~='Alive' then teleport(player,map.lobby) end
 end)
 if player.Character then teleport(player,map.lobby) end
end
Players.PlayerAdded:Connect(setupPlayer); for _,p in ipairs(Players:GetPlayers()) do setupPlayer(p) end
Players.PlayerRemoving:Connect(function(p) release(p,false); lastRequest[p]=nil end)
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
  release(player,true)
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
    p:SetAttribute('Result',nil); p:SetAttribute('Status','Alive'); p:SetAttribute('Hidden',false); p:SetAttribute('Stamina',100); p:SetAttribute('Fear',0); p:SetAttribute('Noise',2); p:SetAttribute('Medkit',1); p:SetAttribute('MoveMode','walk'); p:SetAttribute('Exhausted',false)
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
    release(p,false)
    local won=p:GetAttribute('Status')=='Escaped'; p:SetAttribute('Result',won and 'ПОБЕГ' or 'ПОРАЖЕНИЕ'); p:SetAttribute('Status','Lobby'); p:SetAttribute('Hidden',false); p:SetAttribute('Ready',false)
    local c=p.Character; local r=c and c:FindFirstChild('HumanoidRootPart'); if r then r.Anchored=false end
    p:LoadCharacter()
   end
   publish('РАУНД ЗАВЕРШЁН'); task.wait(8)
  else publish('Нажмите PLAY, чтобы присоединиться'); task.wait(3) end
 end
end)
