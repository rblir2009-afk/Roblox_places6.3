local Map = {}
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
