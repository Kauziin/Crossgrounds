local Maps={} Maps.__index=Maps
local Definitions=require(game.ReplicatedStorage.Crossgrounds.ArenaDefinitions)
local Library=require(script.Parent.MapLibrary)
local Spawns=require(script.Parent.MapSpawns)
local Layout=require(script.Parent.ArenaSpawnLayout)
local Selector=require(script.Parent.ArenaSpawnSelector)
function Maps.new() return setmetatable({world=nil,spawns={},lastSpawn={},personalSpawn={},deaths={},center=Definitions.Origin},Maps) end
function Maps:Catalog() return Library.Catalog("Arena") end
function Maps:Clear()
 if self.world then self.world:Destroy() end self.world=nil self.spawns={} self.lastSpawn={} self.personalSpawn={} self.deaths={} self.center=Definitions.Origin self.killPlaneY=nil workspace:SetAttribute("ArenaMapId",nil) workspace:SetAttribute("ArenaLightingProfile",nil)
end
local function shipmentDome(world,source)
 local center=source:GetAttribute("FloorCenter") or Definitions.Origin
 local size=source:GetAttribute("FloorSize") or Vector3.new(140,70,140)
 local radius=math.max(size.X,size.Z)*.88
 local fog=Instance.new("Folder") fog.Name="ShipmentFogDome" fog.Parent=world
 for layer=1,3 do
  local shell=Instance.new("Part") shell.Name="FogShell"..layer shell.Shape=Enum.PartType.Ball
  local r=radius+(layer-1)*23 shell.Size=Vector3.new(r*2,r*2,r*2)
  shell.Position=center-Vector3.new(0,48+(layer-1)*7,0)
  shell.Anchored=true shell.CanCollide=false shell.CanTouch=false shell.CanQuery=false shell.CastShadow=false
  shell.Material=Enum.Material.SmoothPlastic shell.Color=Color3.fromRGB(176+layer*7,189+layer*6,197+layer*5)
  shell.Transparency=.91+(layer-1)*.025 shell.Parent=fog
 end
end
function Maps:Load(id,canContinue)
 local source=Library.Get("Arena",id)
 if not source then return false,"Mapa de Arena indisponível." end
 self:Clear()
 local world=Instance.new("Folder") world.Name="CrossgroundsArenaRound" world:SetAttribute("CrossgroundsOwned",true) world.Parent=workspace self.world=world
 for _,batch in source.Geometry:GetChildren() do
  if canContinue and not canContinue() then if self.world==world then self:Clear() end return false,"Carregamento cancelado." end
  batch:Clone().Parent=world task.wait()
 end
 for _,marker in source.Spawns:GetChildren() do
  if marker:IsA("BasePart") and marker:GetAttribute("SpawnLayoutVersion")==Layout.Version and marker:GetAttribute("ReviewedPosition")==marker.Position and Layout.Contains(id,marker.CFrame) and Spawns.InRegions(marker.CFrame,source:FindFirstChild("SpawnRegions")) and Spawns.ArenaValidate(world,marker.CFrame) and Spawns.ArenaExits(world,marker.CFrame) then table.insert(self.spawns,marker.CFrame) end
 end
 if #self.spawns<4 then self:Clear() return false,"Mapa sem pontos de reaparecimento livres suficientes." end
 self.center=source:GetAttribute("FloorCenter") or Definitions.Origin
 if id=="shipment" then shipmentDome(world,source) end
 self.killPlaneY=source:GetAttribute("KillPlaneY") or 30
 workspace:SetAttribute("ArenaLightingProfile",source:GetAttribute("LightingProfile") or id)
 workspace:SetAttribute("ArenaMapId",id) return true
end
function Maps:RecordDeath(player,position)
 self.deaths[player]={position=position,time=os.clock()}
end
function Maps:ForgetPlayer(player)
 self.deaths[player]=nil self.personalSpawn[player]=nil
end
function Maps:ChooseSpawn(player,members)
 local enemies={}
 for other in members do
  local character=other~=player and other.Character
  local root=character and character:FindFirstChild("HumanoidRootPart")
  local humanoid=character and character:FindFirstChildOfClass("Humanoid")
  if root and humanoid and humanoid.Health>0 and other:GetAttribute("ArenaPlaying")==true then table.insert(enemies,{position=root.Position,look=root.CFrame.LookVector,velocity=root.AssemblyLinearVelocity}) end
 end
 local ray=RaycastParams.new() ray.FilterType=Enum.RaycastFilterType.Include ray.FilterDescendantsInstances={self.world} ray.RespectCanCollide=true
 local candidates={}local now=os.clock()local death=self.deaths[player]local personal=self.personalSpawn[player]
 for _,cf in self.spawns do
  if Spawns.ArenaValidate(self.world,cf) then
   local nearest=math.huge local exposed=0 local aimed=0
   for _,enemy in enemies do
    local delta=cf.Position-enemy.position local distance=delta.Magnitude
    nearest=math.min(nearest,distance,(cf.Position-(enemy.position+enemy.velocity*.6)).Magnitude)
    if distance<150 then
     local visible=false
     for _,height in {-1,1.5}do
      local origin=enemy.position+Vector3.new(0,1.5,0)local target=cf.Position+Vector3.new(0,height,0)
      if not workspace:Raycast(origin,target-origin,ray)then visible=true break end
     end
     if visible then exposed+=1 if distance>.01 and enemy.look:Dot(delta.Unit)>.65 then aimed+=1 end end
    end
   end
   local recent=0
   for old,time in self.lastSpawn do
    local age=now-time
    if age<12 then recent=math.max(recent,(1-age/12)*math.max(0,1-(cf.Position-old.Position).Magnitude/24))end
   end
   local personalPenalty=personal and math.max(0,1-(cf.Position-personal).Magnitude/32)or 0
   local deathPenalty=death and math.max(0,1-(now-death.time)/18)*math.max(0,1-(cf.Position-death.position).Magnitude/36)or 0
   table.insert(candidates,{cf=cf,nearest=nearest,visible=exposed,aimed=aimed,recent=recent,personal=personalPenalty,death=deathPenalty})
  end
 end
 local best=Selector.Choose(candidates)
 -- Never fall back to an unchecked marker when the scene has become obstructed.
 if not best then return nil end
 self.lastSpawn[best]=now self.personalSpawn[player]=best.Position
 return best
end
return Maps
