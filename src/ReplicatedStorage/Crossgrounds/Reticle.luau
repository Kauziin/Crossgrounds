-- The exact same renderer is used in the weapon HUD and settings preview.
local Reticle={} Reticle.__index=Reticle
Reticle.Colors={Color3.fromRGB(245,246,249),Color3.fromRGB(70,245,135),Color3.fromRGB(80,225,255),Color3.fromRGB(255,225,80),Color3.fromRGB(255,120,220),Color3.fromRGB(255,100,100)}
function Reticle.new(parent,name)
 local root=Instance.new("Frame") root.Name=name or "Crosshair" root.Size=UDim2.fromOffset(1,1) root.AnchorPoint=Vector2.new(.5,.5) root.BackgroundTransparency=1 root.Parent=parent
 local self=setmetatable({Root=root,arms={}},Reticle)
 for i=1,5 do
  local part=Instance.new("Frame") part.Name=i==5 and "Dot" or "Arm"..i part.AnchorPoint=Vector2.new(.5,.5) part.BorderSizePixel=0 part.Parent=root
  local stroke=Instance.new("UIStroke") stroke.Thickness=1 stroke.Color=Color3.new(0,0,0) stroke.Parent=part
  self.arms[i]=part
 end
 local ring=Instance.new("Frame")
 ring.Name="SpreadRing"
 ring.BackgroundTransparency=1
 ring.AnchorPoint=Vector2.new(.5,.5)
 ring.Parent=root
 Instance.new("UICorner",ring).CornerRadius=UDim.new(.5,0)
 self.ring=ring
 self.edge=Instance.new("UIStroke",ring)
 return self
end
function Reticle:Update(get,radius,visibility)
 local color=Reticle.Colors[get("ReticleColor")] or Reticle.Colors[1]
 local size,thickness,gap=get("ReticleSize"),get("ReticleThickness"),get("ReticleGap")
 local style=get("ReticleStyle") or 1
 local dynamic=get("ReticleDynamic") and radius~=nil
 if dynamic then gap=radius end
 local hasRing=style==2 or style==3
 self.ring.Visible=hasRing and gap>0
 self.ring.Size=UDim2.fromOffset(gap*2,gap*2)
 self.edge.Color=color
 self.edge.Thickness=thickness
 local opacity=get("ReticleOpacity")*(visibility or 1)
 self.edge.Transparency=1-opacity
 local center=gap+(dynamic and size*.5 or 0)
 if style==3 then center=math.max(center,gap+size*.5+2) end
 for i,part in self.arms do
  part.BackgroundColor3=color part.BackgroundTransparency=1-opacity
  local stroke=part:FindFirstChildOfClass("UIStroke")
  stroke.Enabled=get("ReticleOutline")
  stroke.Transparency=1-(visibility or 1)
  if i==5 then part.Visible=get("ReticleDot") or (style==2 and gap==0) part.Size=UDim2.fromOffset(thickness+2,thickness+2) part.Position=UDim2.new()
  else
   part.Visible=style~=2 and not (style==4 and i==1)
   local horizontal=i>2 local sign=i%2==0 and 1 or -1
   part.Size=horizontal and UDim2.fromOffset(size,thickness) or UDim2.fromOffset(thickness,size)
   local x=horizontal and sign*center or 0
   local y=horizontal and 0 or sign*center
   if style==5 then x,y=(x-y)/math.sqrt(2),(x+y)/math.sqrt(2) end
   part.Rotation=style==5 and 45 or 0
   part.Position=UDim2.fromOffset(x,y)
  end
 end
end
return Reticle
