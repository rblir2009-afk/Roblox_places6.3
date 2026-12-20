local Debris=game:GetService('Debris'); local Players=game:GetService('Players'); local UIS=game:GetService('UserInputService'); local RS=game:GetService('ReplicatedStorage'); local RunService=game:GetService('RunService'); local SoundService=game:GetService('SoundService')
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
local tips=label('Tips',UDim2.new(.65,0,0,50),UDim2.new(.175,0,1,-60),'SHIFT бег  •  C присесть  •  H аптечка  •  Q шум  •  E взаимодействие  •  X выйти из шкафа',gui); tips.TextSize=13
local exitButton=Instance.new('TextButton'); exitButton.Size=UDim2.fromOffset(250,48); exitButton.Position=UDim2.new(.5,-125,.72,0); exitButton.BackgroundColor3=Color3.fromRGB(99,72,66); exitButton.TextColor3=Color3.new(1,1,1); exitButton.Font=Enum.Font.GothamBold; exitButton.TextSize=17; exitButton.Text='ВЫЙТИ ИЗ ШКАФА [X]'; exitButton.Visible=false; exitButton.Parent=gui
exitButton.Activated:Connect(function() remote:FireServer('Unhide') end)
local attackButton=Instance.new('TextButton'); attackButton.Size=UDim2.fromOffset(160,48); attackButton.Position=UDim2.new(1,-180,1,-100); attackButton.BackgroundColor3=Color3.fromRGB(120,35,35); attackButton.TextColor3=Color3.new(1,1,1); attackButton.Font=Enum.Font.GothamBold; attackButton.TextSize=18; attackButton.Text='АТАКА [F]'; attackButton.Visible=false; attackButton.Parent=gui
attackButton.Activated:Connect(function() remote:FireServer('Attack') end)
local roleLabel=label('Role',UDim2.fromOffset(300,35),UDim2.new(0,20,0,72),'',gui); roleLabel.TextXAlignment=Enum.TextXAlignment.Left; roleLabel.Font=Enum.Font.GothamBold

local soundButton=Instance.new('TextButton'); soundButton.Size=UDim2.fromOffset(120,34); soundButton.Position=UDim2.new(1,-130,0,15); soundButton.BackgroundColor3=Color3.fromRGB(48,58,54); soundButton.TextColor3=Color3.new(1,1,1); soundButton.Font=Enum.Font.Gotham; soundButton.TextSize=14; soundButton.Text='ЗВУК: ВКЛ'; soundButton.Parent=gui
local soundEnabled=true
soundButton.Activated:Connect(function() soundEnabled=not soundEnabled; soundButton.Text=soundEnabled and 'ЗВУК: ВКЛ' or 'ЗВУК: ВЫКЛ' end)
-- Roblox's own character sound files; no third-party or invented asset IDs.
local function sound(name,id,speed)
 local s=Instance.new('Sound'); s.Name=name; s.SoundId=id; s.Volume=0; s.Looped=true; s.PlaybackSpeed=speed; s.Parent=SoundService; s:Play(); return s
end
local ambience=sound('SilenceAmbience','rbxasset://sounds/action_falling.ogg',.4)
local footsteps=sound('SilenceThreat','rbxasset://sounds/action_footsteps_plastic.mp3',.65)
local result=label('Result',UDim2.fromScale(.6,.2),UDim2.fromScale(.2,.38),'',gui); result.Font=Enum.Font.GothamBold; result.TextSize=36; result.Visible=false
-- Noise markers are local to the player controlling the monster.
remote.OnClientEvent:Connect(function(kind, pos)
 if kind~='Noise' or typeof(pos)~='Vector3' or player:GetAttribute('Role')~='Monster' then return end
 local marker=Instance.new('Part'); marker.Name='NoiseMarker'; marker.Size=Vector3.new(1,1,1); marker.Transparency=1; marker.Anchored=true; marker.CanCollide=false; marker.CanQuery=false; marker.Position=pos+Vector3.new(0,5,0); marker.Parent=workspace
 local b=Instance.new('BillboardGui'); b.Size=UDim2.fromOffset(90,38); b.AlwaysOnTop=true; b.Parent=marker
 local text=Instance.new('TextLabel'); text.Size=UDim2.fromScale(1,1); text.BackgroundTransparency=1; text.Text='ШУМ'; text.TextColor3=Color3.fromRGB(255,130,75); text.TextStrokeTransparency=.3; text.Font=Enum.Font.GothamBold; text.TextSize=20; text.Parent=b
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
 local text=player:GetAttribute('Result'); if not text then return end; result.Text=text; result.Visible=true; task.delay(7,function() result.Visible=false; shade.Visible=true end)
end)
local nextUpdate=0
RunService.Heartbeat:Connect(function()
 if os.clock()<nextUpdate then return end; nextUpdate=os.clock()+.2
 top.Text=state.Value
 exitButton.Visible=player:GetAttribute('Hidden')==true
 local role=player:GetAttribute('Role'); local status=player:GetAttribute('Status')
 attackButton.Visible=role=='Monster' and status=='Monster'
 roleLabel.Text=role=='Monster' and 'РОЛЬ: СЛУШАТЕЛЬ' or (status=='Downed' and ('ВЫ РАНЕНЫ — ПОМОЩЬ: '..(player:GetAttribute('Bleedout') or 0)..' С') or (role=='Survivor' and 'РОЛЬ: ВЫЖИВШИЙ' or ''))
 tips.Text=role=='Monster' and 'F / ЛКМ — атаковать  •  Найдите выживших' or 'SHIFT бег  •  C присесть  •  H аптечка  •  Q шум  •  E взаимодействие  •  X выйти из шкафа'
 local active=status=='Alive' or status=='Downed'
 local monster=workspace:FindFirstChild('SilenceMap'); monster=monster and monster:FindFirstChild('TheListener'); local mr=monster and monster:FindFirstChild('HumanoidRootPart'); local pr=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
 if not mr then for _,other in ipairs(Players:GetPlayers()) do if other:GetAttribute('Status')=='Monster' and other.Character then mr=other.Character:FindFirstChild('HumanoidRootPart'); break end end end
 local proximity=mr and pr and math.clamp(1-(mr.Position-pr.Position).Magnitude/85,0,1) or 0
 ambience.Volume=(soundEnabled and active) and (.05+proximity*.12) or 0
 footsteps.Volume=(soundEnabled and active) and proximity*.3 or 0
 local h=player.Character and player.Character:FindFirstChildOfClass('Humanoid')
 stats.Text=string.format('ЗДОРОВЬЕ  %.0f\nВЫНОСЛИВОСТЬ  %.0f\nСТРАХ  %.0f\nАПТЕЧКА %d   •   ШУМ %d',h and h.Health or 0,player:GetAttribute('Stamina') or 0,player:GetAttribute('Fear') or 0,player:GetAttribute('Medkit') or 0,player:GetAttribute('Noise') or 0)
end)
