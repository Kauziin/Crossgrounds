-- Explicit Studio authoring step. Pathfinding runs here, never in a live respawn.
local Review={}
local Layout=require(game.ServerScriptService.Crossgrounds.ArenaSpawnLayout)
local S=require(game.ServerScriptService.Crossgrounds.MapSpawns)
local Storage=game.ServerStorage
local function folder(parent,name)
 local f=parent:FindFirstChild(name) if not f then f=Instance.new('Folder')f.Name=name f.Parent=parent end return f
end
local function route(a,b)
 if (a-b).Magnitude<4 then return true end
 local path=game.PathfindingService:CreatePath({AgentRadius=1.5,AgentHeight=5.5,AgentCanJump=true,AgentCanClimb=true,WaypointSpacing=6})
 local ok=pcall(function()path:ComputeAsync(a,b)end)
 return ok and path.Status==Enum.PathStatus.Success
end
function Review.Check(world,id,cf,offset)
 offset=offset or Vector3.zero
 local config=Layout.Maps[id]
 if not config or not Layout.Contains(id,cf-offset)then return false,'Fora do layout de circulação revisado'end
 if not S.ArenaValidate(world,cf)then return false,'Sem apoio visível ou espaço para o personagem'end
 if not S.ArenaExits(world,cf)then return false,'Sem corredores de saída seguros'end
 local anchors={config.anchor}for _,a in config.otherAnchors or {}do table.insert(anchors,a)end
 for _,a in anchors do local p=Vector3.new(unpack(a))+offset if route(cf.Position,p)and route(p,cf.Position)then return true end end
 return false,'Sem caminho de ida e volta para a área principal'
end
function Review.Prepare(id)
 assert(not game:GetService('RunService'):IsRunning(),'Revise os mapas com Play parado.')
 Review.RepairTraversal(id)
 local config=assert(Layout.Maps[id],'Layout sem revisão.')
 local source=Storage.CrossgroundsMaps.Arena[id]
 local world=Instance.new('Folder')world.Name='ArenaSpawnReviewGeometry'world.Parent=workspace
 local ok,result=xpcall(function()
  for _,b in source.Geometry:GetChildren()do b:Clone().Parent=world task.wait()end task.wait(.6)
  local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={world}rp.RespectCanCollide=true
  local regions=source:FindFirstChild('SpawnRegions')
  local function valid(cf) return Layout.Contains(id,cf) and S.InRegions(cf,regions) and S.ArenaValidate(world,cf) and S.ArenaExits(world,cf) end
  local anchors={Vector3.new(unpack(config.anchor))}
  for _,a in config.otherAnchors or {}do table.insert(anchors,Vector3.new(unpack(a)))end
  local function connected(cf)
   for i,a in anchors do if route(cf.Position,a)and route(a,cf.Position)then return true,i end end return false
  end
  local candidates={}local rejected={}
  local function add(cf,name)
   if not valid(cf)then if name then table.insert(rejected,{name=name,reason='layout/support/exits'})end return end
   for _,p in candidates do if (p.cf.Position-cf.Position).Magnitude<6 then return end end
   table.insert(candidates,{cf=cf,name=name})
  end
  for _,p in source.Spawns:GetChildren()do if p:IsA('BasePart')then add(p.CFrame,p.Name)end end
  for _,polygon in config.polygons do
   local x1,z1,x2,z2=math.huge,math.huge,-math.huge,-math.huge
   for _,v in polygon do x1=math.min(x1,v[1])z1=math.min(z1,v[2])x2=math.max(x2,v[1])z2=math.max(z2,v[2])end
   for x=x1+3,x2-3,config.step do
    for z=z1+3,z2-3,config.step do for _,level in config.floors do
     local hit=workspace:Raycast(Vector3.new(x,level+6,z),Vector3.new(0,-12,0),rp)
     if hit and math.abs(hit.Position.Y-level)<=5 then
      local p=hit.Position+Vector3.new(0,3.6,0)
      local cf=CFrame.new(p)
      local exits,dirs=S.ArenaExits(world,cf)
      if exits then add(CFrame.lookAt(p,p+dirs[1]))end
     end
    end end task.wait()
   end
  end
  local selected={}local rejectedPaths={}local sectors={}
  -- Spread candidates across the circulation area before doing the expensive path checks.
  while #selected<config.limit and #candidates>0 do
   local best,score=1,-math.huge
   for i,p in candidates do
    local d=math.huge
    for _,old in selected do d=math.min(d,(p.cf.Position-old.cf.Position).Magnitude)end
    local value=#selected==0 and -(p.cf.Position-anchors[1]).Magnitude or d
    if value>score then best=i score=value end
   end
   if #selected>0 and score<8 then break end
   local p=table.remove(candidates,best)
   local pass,group=connected(p.cf)
   if pass then p.group=group table.insert(selected,p)sectors[group]=(sectors[group]or 0)+1
   else table.insert(rejectedPaths,p.name or tostring(p.cf.Position))end
  end
  assert(#selected>=4,'Menos de quatro spawns conectados em '..id)
  local points=Instance.new('Folder')points.Name='Spawns'
  for i,p in selected do
   local marker=Instance.new('Part')marker.Name=string.format('Spawn%03d',i)marker.Size=Vector3.one marker.CFrame=p.cf
   marker.Anchored=true marker.Transparency=1 marker.CanCollide=false marker.CanTouch=false marker.CanQuery=false
   marker:SetAttribute('SpawnRole','Player')marker:SetAttribute('SpawnLayoutVersion',Layout.Version)
   marker:SetAttribute('ReviewedPosition',p.cf.Position)marker:SetAttribute('CirculationGroup',p.group)marker.Parent=points
  end
  local backup=folder(folder(Storage.Development.Revisions,'Maps'),id..'_layout_'..os.date('!%Y%m%d_%H%M%S'))
  source.Spawns.Parent=backup points.Parent=source
  source:SetAttribute('SpawnCount',#selected)source:SetAttribute('ValidatedSpawnCount',#selected)source:SetAttribute('SpawnsNeedReview',false)
  source:SetAttribute('SpawnLayoutVersion',Layout.Version)source:SetAttribute('SpawnAuthoring','layout_review_2026-11-21')
  -- Keep future imports and the parked/manual editor consistent with the template.
  for _,original in Storage.Development.MapSources.Arena:GetChildren()do if original:GetAttribute('CrossgroundsMapId')==id then
   local offset=assert(source:GetAttribute('SourceOffset'),'SourceOffset ausente')
   local old=original:FindFirstChild('AuthoredSpawns')if old then old.Name='OriginalAuthoredSpawns'old.Parent=backup end
   local authored=points:Clone()authored.Name='AuthoredSpawns'
   for _,p in authored:GetChildren()do p.CFrame-=offset p:SetAttribute('ReviewedPosition',nil)p:SetAttribute('SpawnLayoutVersion',nil)end authored.Parent=original
  end end
  local editors=Storage.Development:FindFirstChild('Editors')
  local editorRoots={}local visible=workspace:FindFirstChild('ArenaSpawnEditor')local parked=editors and editors:FindFirstChild('ArenaSpawnEditor')
  if visible then table.insert(editorRoots,visible)end if parked then table.insert(editorRoots,parked)end
  for _,editor in editorRoots do if editor then
   local map=editor:FindFirstChild(id)
   if not map then
    local x,z=math.huge,math.huge local sx,sz=0,0
    for _,m in editor:GetChildren()do local o=m:GetAttribute('EditorOffset')if o then x=math.min(x,o.X)z=math.min(z,o.Z)end end
    for _,m in Storage.CrossgroundsMaps.Arena:GetChildren()do local size=m:GetAttribute('FloorSize')if size then sx=math.max(sx,size.X)sz=math.max(sz,size.Z)end end
    local index=#editor:GetChildren()local offset=Vector3.new(x+(index%4)*(sx+140),0,z+math.floor(index/4)*(sz+140))
    map=Instance.new('Model')map.Name=id map:SetAttribute('MapId',id)map:SetAttribute('DisplayName',source:GetAttribute('DisplayName'))map:SetAttribute('EditorOffset',offset)map.Parent=editor
    local geometry=folder(map,'Geometry')for _,b in source.Geometry:GetChildren()do local c=b:Clone()for _,p in c:GetDescendants()do if p:IsA('BasePart')then p.CFrame+=offset p.Locked=true end end c.Parent=geometry task.wait()end
   end
   if map then
    local offset=map:GetAttribute('EditorOffset')local old=map:FindFirstChild('Spawns')if old then old.Name='EditorSpawnsBefore'old.Parent=backup end
    local copy=points:Clone()for _,p in copy:GetChildren()do
     p.CFrame+=offset p.Size=Vector3.new(2,1,3)p.Transparency=.25 p.Color=Color3.fromRGB(40,235,170)
     local face=Instance.new('SurfaceGui')face.Name='EditorDirection'face.Face=Enum.NormalId.Top face.CanvasSize=Vector2.new(120,180)face.LightInfluence=0 face.Parent=p
     local arrow=Instance.new('TextLabel')arrow.Size=UDim2.fromScale(1,1)arrow.BackgroundTransparency=1 arrow.Text='FRONT\n↑'arrow.TextScaled=true arrow.TextColor3=Color3.new(0,0,0)arrow.Parent=face
    end copy.Parent=map
   end
  end end
  return {id=id,count=#selected,groups=sectors,rejected=rejected,rejectedPaths=rejectedPaths,remainingCandidates=#candidates}
 end,debug.traceback)
 world:Destroy()if not ok then error(result)end return result
end
function Review.RepairTraversal(id)
 assert(not game:GetService('RunService'):IsRunning(),'Corrija a geometria com Play parado.')
 if id~='glacier'then return 0 end
 local roots={Storage.CrossgroundsMaps.Arena.glacier.Geometry}
 for _,source in Storage.Development.MapSources.Arena:GetChildren()do if source:GetAttribute('CrossgroundsMapId')==id then table.insert(roots,source)end end
 local editors=Storage.Development:FindFirstChild('Editors')local parked=editors and editors:FindFirstChild('ArenaSpawnEditor')local visible=workspace:FindFirstChild('ArenaSpawnEditor')
 for _,editor in {parked or false,visible or false}do if editor and editor:FindFirstChild(id)then table.insert(roots,editor[id].Geometry)end end
 local changed=0
 for _,root in roots do for _,p in root:GetDescendants()do
  if p:IsA('UnionOperation')and p.Name=='GlacierTopIce'and p.CollisionFidelity~=Enum.CollisionFidelity.PreciseConvexDecomposition then
   local backup=folder(folder(Storage.Development.Revisions,'Maps'),'GlacierIceCollision_20261121')
   local copy=p:Clone()copy:SetAttribute('OriginalPath',p:GetFullName())copy.Parent=backup
   p.CollisionFidelity=Enum.CollisionFidelity.PreciseConvexDecomposition changed+=1
  end
 end end
 return changed
end
-- Recheck moved/manual points by preparing this map again; stale approval never travels with a moved marker.
return Review
