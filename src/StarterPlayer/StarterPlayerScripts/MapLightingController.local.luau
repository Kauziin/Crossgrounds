local Lighting=game:GetService("Lighting")
local Tween=game:GetService("TweenService")
local player=game.Players.LocalPlayer
local Scope=require(script.Parent:WaitForChild("ModeScope"))
local Profiles=require(game.ReplicatedStorage:WaitForChild("Crossgrounds"):WaitForChild("MapLightingProfiles"))
local GraphicsProfiles=require(game.ReplicatedStorage:WaitForChild("Crossgrounds"):WaitForChild("GraphicsProfiles"))
local fields={"ClockTime","Brightness","ExposureCompensation","Ambient","OutdoorAmbient","ColorShift_Top","ColorShift_Bottom","EnvironmentDiffuseScale","EnvironmentSpecularScale","ShadowSoftness"}
local atmosphereFields={"Density","Offset","Color","Decay","Haze","Glare"}
local baseline={}for _,key in fields do baseline[key]=Lighting[key]end
local atmosphere=Lighting:FindFirstChildOfClass("Atmosphere")local originalAtmosphere=atmosphere local baseAtmosphere={}
if atmosphere then for _,key in atmosphereFields do baseAtmosphere[key]=atmosphere[key]end end
local current local currentQuality local lightingTween local atmosphereTween
local function update()
 local id
 if player:GetAttribute("AdminFreecam")==true then id=player:GetAttribute("AdminPhotoLightingProfile")
 elseif Scope:IsArena() then id=workspace:GetAttribute("ArenaLightingProfile") or workspace:GetAttribute("ArenaMapId")
 elseif Scope:IsCTF() and player:GetAttribute("CTFPracticeRange")~=true then id=workspace:GetAttribute("CurrentMapId")end
 if not Profiles[id] then id=nil end
 local value=player:GetAttribute("SettingGraphicsQuality")
 local quality=typeof(value)=="number" and math.clamp(math.floor(value),1,4) or GraphicsProfiles.Default
 if id==current and quality==currentQuality then return end current=id currentQuality=quality
 if lightingTween then lightingTween:Cancel()end if atmosphereTween then atmosphereTween:Cancel()end
 local profile=id and Profiles[id]
 local target={}for _,key in fields do target[key]=profile and profile[key]or baseline[key]end
 local graphics=GraphicsProfiles.Get(quality)
 if not graphics.Shadows then target.Ambient=target.OutdoorAmbient end
 if graphics.DiffuseFloor then target.EnvironmentDiffuseScale=math.max(target.EnvironmentDiffuseScale,graphics.DiffuseFloor)end
 if graphics.DiffuseCeiling then target.EnvironmentDiffuseScale=math.min(target.EnvironmentDiffuseScale,graphics.DiffuseCeiling)end
 if graphics.SpecularFloor then target.EnvironmentSpecularScale=math.max(target.EnvironmentSpecularScale,graphics.SpecularFloor)end
 if graphics.SpecularCeiling then target.EnvironmentSpecularScale=math.min(target.EnvironmentSpecularScale,graphics.SpecularCeiling)end
 if graphics.ShadowSoftnessMin then target.ShadowSoftness=math.max(target.ShadowSoftness,graphics.ShadowSoftnessMin)end
 if graphics.ShadowSoftnessMax then target.ShadowSoftness=math.min(target.ShadowSoftness,graphics.ShadowSoftnessMax)end
 if graphics.ExposureBoost then target.ExposureCompensation+=graphics.ExposureBoost end
 if graphics.BrightnessScale then target.Brightness*=graphics.BrightnessScale end
 lightingTween=Tween:Create(Lighting,TweenInfo.new(.8,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),target)lightingTween:Play()
 if profile then
  if not atmosphere or not atmosphere.Parent then atmosphere=Instance.new("Atmosphere")atmosphere.Name="LocalMapAtmosphere"atmosphere.Parent=Lighting end
  atmosphereTween=Tween:Create(atmosphere,TweenInfo.new(.8),profile.Atmosphere)atmosphereTween:Play()
 elseif atmosphere then
  if originalAtmosphere and originalAtmosphere.Parent then
   atmosphereTween=Tween:Create(originalAtmosphere,TweenInfo.new(.8),baseAtmosphere)atmosphereTween:Play()
  elseif atmosphere.Parent then atmosphere:Destroy()atmosphere=nil end
 end
 player:SetAttribute("MapLightingProfile",id)
end
Scope.Changed:Connect(update)
for _,name in {"AdminFreecam","AdminPhotoLightingProfile"}do player:GetAttributeChangedSignal(name):Connect(update)end
player:GetAttributeChangedSignal("CTFPracticeRange"):Connect(update)
player:GetAttributeChangedSignal("SettingGraphicsQuality"):Connect(update)
for _,name in {"ArenaMapId","ArenaLightingProfile","CurrentMapId"}do workspace:GetAttributeChangedSignal(name):Connect(update)end
update()


