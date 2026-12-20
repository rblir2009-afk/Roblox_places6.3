local Debris=game:GetService('Debris')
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
