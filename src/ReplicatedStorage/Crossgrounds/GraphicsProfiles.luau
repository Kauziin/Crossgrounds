-- Local presentation presets. Map identity and Roblox's device quality remain independent.
local Profiles={}
Profiles.Default=2
Profiles.List={
 {Name="Baixo",Shadows=false,LightShadows=false,Bloom=0,Rays=0,Saturation=0,Contrast=0,DiffuseCeiling=0,SpecularCeiling=0},
 {Name="Médio",Shadows=false,LightShadows=false,Bloom=.06,BloomSize=20,BloomThreshold=1.5,Rays=0,Saturation=.015,Contrast=.015,DiffuseFloor=.12,DiffuseCeiling=.18,SpecularFloor=.05,SpecularCeiling=.08},
 {Name="Alto",Shadows=true,LightShadows=false,Bloom=.12,BloomSize=24,BloomThreshold=1.4,Rays=.02,RaysSpread=.8,Saturation=.035,Contrast=.025,DiffuseFloor=.3,DiffuseCeiling=.5,SpecularFloor=.25,SpecularCeiling=.4,ShadowSoftnessMin=.65},
 {Name="Ultra",Shadows=true,LightShadows=true,Bloom=.32,BloomSize=30,BloomThreshold=1.2,Rays=.12,RaysSpread=.75,Saturation=.09,Contrast=.07,Tint=Color3.fromRGB(255,250,243),DiffuseFloor=1,SpecularFloor=1,ShadowSoftnessMax=.14,ExposureBoost=.06,BrightnessScale=1.05,SunAngularSizeMax=14},
}
function Profiles.Get(value)
 return Profiles.List[value] or Profiles.List[Profiles.Default]
end
return Profiles

