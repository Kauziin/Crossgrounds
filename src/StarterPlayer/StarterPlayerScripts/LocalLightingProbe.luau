-- Approximate world illumination for the isolated weapon viewport.
local Probe={}
local Lighting=game:GetService("Lighting")
local lights={}
local function added(v) if v:IsA("Light") then lights[v]=true end end
for _,v in workspace:GetDescendants() do added(v) end
workspace.DescendantAdded:Connect(added) workspace.DescendantRemoving:Connect(function(v) lights[v]=nil end)
local function scaled(c,s)
 return Color3.new(c.R*s,c.G*s,c.B*s)
end
local function clamp(c)
 return Color3.new(math.clamp(c.R,.10,1),math.clamp(c.G,.10,1),math.clamp(c.B,.10,1))
end
-- Ignore one sheet of glass or a non-shadow-casting trigger without unbounded retries.
local function blocked(p,direction,ray,character,source)
 local hit=workspace:Raycast(p,direction,ray)
 if not hit or hit.Instance==source then return false end
 if hit.Instance.Transparency>.65 or not hit.Instance.CastShadow then
  ray.FilterDescendantsInstances={hit.Instance,character}
  hit=workspace:Raycast(p,direction,ray)
  ray.FilterDescendantsInstances=character and {character} or {}
 end
 return hit~=nil and hit.Instance~=source
end
function Probe.Sample(camera,character)
 local p=camera.CFrame.Position
 local ray=RaycastParams.new()
 ray.FilterType=Enum.RaycastFilterType.Exclude
 ray.FilterDescendantsInstances=character and {character} or {}
 ray.IgnoreWater=true
 local sun=Lighting:GetSunDirection()
 local roof=blocked(p,Vector3.new(0,120,0),ray,character)
 local exposed=sun.Y>0 and not blocked(p,sun*350,ray,character)
 local ambient=roof and scaled(Lighting.Ambient,.74) or Lighting.Ambient:Lerp(Lighting.OutdoorAmbient,.8)
 local direct=exposed and math.clamp(Lighting.Brightness*.34,0,.95)*math.clamp(sun.Y*5,0,1) or (Lighting.GlobalShadows and .055 or .16)
 local tint=Color3.new(direct,direct*.97,direct*.92)
 -- Trace only the four strongest candidates, irrespective of how many lights are in range.
 local candidates={}
 for light in lights do
  local parent=light.Parent
  if parent and light.Enabled and light.Brightness>0 then
   local attached=parent:IsA("Attachment")
   local frame=attached and parent.WorldCFrame or parent:IsA("BasePart") and parent.CFrame
   local delta=frame and frame.Position-p
   if delta and delta.Magnitude<light.Range then
    local strength=light.Brightness*(1-delta.Magnitude/light.Range)^2
    if not light:IsA("PointLight") and delta.Magnitude>.001 then
     local axis=frame:VectorToWorldSpace(Vector3.FromNormalId(light.Face))
     local edge=math.cos(math.rad(light.Angle*.5))
     strength*=math.clamp((-delta.Unit:Dot(axis)-edge)/.12,0,1)
    end
    if strength>.01 and (#candidates<4 or candidates[4].strength<strength) then
     local i=1
     while candidates[i] and candidates[i].strength>=strength do i+=1 end
     table.insert(candidates,i,{strength=strength,delta=delta,color=light.Color,source=attached and parent.Parent or parent})
     candidates[5]=nil
    end
   end
  end
 end
 for _,v in candidates do
  if not blocked(p,v.delta,ray,character,v.source) then
   local add=scaled(v.color,math.min(.52,v.strength*.18))
   ambient=Color3.new(ambient.R+add.R,ambient.G+add.G,ambient.B+add.B)
  end
 end
 local exposure=2^math.clamp(Lighting.ExposureCompensation,-2,1)
 return clamp(scaled(ambient,exposure)),clamp(scaled(tint,exposure))
end
function Probe.Update(renderer,dt,camera,character)
 local frame=renderer.viewport
 renderer.lightElapsed=(renderer.lightElapsed or 0)+dt
 if not renderer.ambient or renderer.lightElapsed>=.1 then
  renderer.lightElapsed=0
  local first=not renderer.ambient
  renderer.ambient,renderer.sunTint=Probe.Sample(camera,character)
  if first then frame.Ambient=renderer.ambient frame.LightColor=renderer.sunTint end
 end
 local blend=1-math.exp(-dt*10)
 frame.Ambient=frame.Ambient:Lerp(renderer.ambient,blend)
 frame.LightColor=frame.LightColor:Lerp(renderer.sunTint,blend)
 frame.LightDirection=camera.CFrame:VectorToObjectSpace(-Lighting:GetSunDirection())
end
return Probe
