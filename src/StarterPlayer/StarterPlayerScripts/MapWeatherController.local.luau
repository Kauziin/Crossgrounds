local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Profiles=require(game.ReplicatedStorage:WaitForChild("Crossgrounds"):WaitForChild("MapLightingProfiles"))
local player=Players.LocalPlayer
local terrain=workspace.Terrain
local clouds=terrain:FindFirstChildOfClass("Clouds")
local originalClouds=clouds and {Enabled=clouds.Enabled,Cover=clouds.Cover,Density=clouds.Density,Color=clouds.Color}
local ownClouds=false
local weatherPart local emitter local kind local roofCheck=0 local covered=false
local connections={}
local function hook(signal,callback) table.insert(connections,signal:Connect(callback)) end

local rates={rain={170,300,480,720},snow={64,110,170,250}}
local function quality()
 local value=player:GetAttribute("SettingGraphicsQuality")
 return typeof(value)=="number" and math.clamp(math.floor(value),1,4) or 2
end
local function setClouds(config)
 if not config then
  if ownClouds and clouds then clouds:Destroy() clouds=nil ownClouds=false
  elseif clouds and clouds.Parent and originalClouds then for key,value in originalClouds do clouds[key]=value end end
  return
 end
 if not clouds or not clouds.Parent then
  clouds=Instance.new("Clouds") clouds.Name="CrossgroundsLocalClouds" clouds.Parent=terrain ownClouds=true
 end
 clouds.Enabled=true clouds.Cover=config.Cover clouds.Density=config.Density clouds.Color=config.Color
end
local function clearWeather()
 if weatherPart then weatherPart:Destroy() end
 weatherPart=nil emitter=nil kind=nil covered=false
end
local function makeWeather(nextKind)
 clearWeather()
 if not nextKind then return end
 kind=nextKind roofCheck=0
 local part=Instance.new("Part") part.Name="CrossgroundsLocalWeather" part.Size=nextKind=="snow" and Vector3.new(180,60,180) or Vector3.new(105,1,105)
 part.Transparency=1 part.Anchored=true part.CanCollide=false part.CanTouch=false part.CanQuery=false
 part.CastShadow=false part.Parent=workspace weatherPart=part
 local particles=Instance.new("ParticleEmitter") particles.Name=nextKind=="rain" and "HeavyRain" or "Snowfall"
 particles.Shape=Enum.ParticleEmitterShape.Box particles.ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume
 particles.EmissionDirection=Enum.NormalId.Bottom particles.SpreadAngle=Vector2.new(6,6)
 particles.LightEmission=0 particles.LightInfluence=.25 particles.LockedToPart=false
 particles.Rotation=NumberRange.new(0) particles.RotSpeed=NumberRange.new(0)
 if nextKind=="rain" then
  particles.Texture="rbxasset://textures/particles/SquareParticle.png"
  particles.Color=ColorSequence.new(Color3.fromRGB(196,216,232))
  particles.Size=NumberSequence.new(.42) particles.Squash=NumberSequence.new(4)
  particles.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.45),NumberSequenceKeypoint.new(.75,.25),NumberSequenceKeypoint.new(1,1)})
  particles.Speed=NumberRange.new(75,94) particles.Lifetime=NumberRange.new(.55,.8)
  particles.Acceleration=Vector3.new(2,-18,0)
 else
  particles.Texture="rbxasset://textures/whiteCircle.png"
  particles.Color=ColorSequence.new(Color3.fromRGB(235,245,255))
  particles.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.2),NumberSequenceKeypoint.new(.5,.42),NumberSequenceKeypoint.new(1,.25)})
  particles.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.35),NumberSequenceKeypoint.new(.8,.2),NumberSequenceKeypoint.new(1,1)})
  particles.Speed=NumberRange.new(7,13) particles.Lifetime=NumberRange.new(6,8)
  particles.Acceleration=Vector3.new(3,-1,1) particles.Drag=.8
 end
 particles.Rate=rates[nextKind][quality()] particles.Parent=part emitter=particles
end
local function update()
 local profile=Profiles[player:GetAttribute("MapLightingProfile")]
 setClouds(profile and profile.Clouds)
 local nextKind=profile and profile.Weather
 if nextKind~=kind then makeWeather(nextKind)
 elseif emitter then emitter.Rate=rates[kind][quality()] end
end
hook(player:GetAttributeChangedSignal("MapLightingProfile"),update)
hook(player:GetAttributeChangedSignal("SettingGraphicsQuality"),update)
hook(Run.RenderStepped,function(dt)
 if not emitter then return end
 local camera=workspace.CurrentCamera
 if not camera then return end
 local position=camera.CFrame.Position
 weatherPart.Position=position+Vector3.new(0,kind=="snow" and 22 or 29,0)
 roofCheck-=dt
 if roofCheck<=0 then
  roofCheck=.25
  local ray=RaycastParams.new() ray.FilterType=Enum.RaycastFilterType.Exclude
  local ignored={weatherPart} if player.Character then table.insert(ignored,player.Character) end
  ray.FilterDescendantsInstances=ignored
  ray.RespectCanCollide=true
  covered=workspace:Raycast(position+Vector3.new(0,2,0),Vector3.new(0,70,0),ray)~=nil
 end
 emitter.Enabled=not covered
end)
script.Destroying:Connect(function() for _,connection in connections do connection:Disconnect() end clearWeather() setClouds(nil) end)
update()

