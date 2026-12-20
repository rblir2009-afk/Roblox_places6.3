local Players=game:GetService('Players'); local UIS=game:GetService('UserInputService'); local RS=game:GetService('ReplicatedStorage'); local RunService=game:GetService('RunService')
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
