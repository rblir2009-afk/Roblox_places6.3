local Players=game:GetService('Players'); local UIS=game:GetService('UserInputService'); local RS=game:GetService('ReplicatedStorage'); local RunService=game:GetService('RunService'); local SoundService=game:GetService('SoundService')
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
local function move(mode) remote:FireServer('Move',mode) end
UIS.InputBegan:Connect(function(input,processed)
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
 local active=player:GetAttribute('Status')=='Alive'
 local monster=workspace:FindFirstChild('SilenceMap'); monster=monster and monster:FindFirstChild('TheListener'); local mr=monster and monster:FindFirstChild('HumanoidRootPart'); local pr=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
 local proximity=mr and pr and math.clamp(1-(mr.Position-pr.Position).Magnitude/85,0,1) or 0
 ambience.Volume=(soundEnabled and active) and (.05+proximity*.12) or 0
 footsteps.Volume=(soundEnabled and active) and proximity*.3 or 0
 local h=player.Character and player.Character:FindFirstChildOfClass('Humanoid')
 stats.Text=string.format('ЗДОРОВЬЕ  %.0f\nВЫНОСЛИВОСТЬ  %.0f\nСТРАХ  %.0f\nАПТЕЧКА %d   •   ШУМ %d',h and h.Health or 0,player:GetAttribute('Stamina') or 0,player:GetAttribute('Fear') or 0,player:GetAttribute('Medkit') or 0,player:GetAttribute('Noise') or 0)
end)
