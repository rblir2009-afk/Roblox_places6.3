local Map = {}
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
