-- Physical sights share the renderer's eye travel. Closed telescopes use the UI mask.
local Sight={} Sight.__index=Sight
local function fade(part,opacity)
 part.BackgroundTransparency=1-opacity
 local outline=part:FindFirstChildOfClass("UIStroke")
 if outline then outline.Transparency=1-.65*opacity end
end
function Sight.new(player)
 local self=setmetatable({rows={}},Sight)
 local gui=Instance.new("ScreenGui") gui.Name="OpticalSightHUD" gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=-20 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui") self.gui=gui
 local reticle=gui:Clone() reticle.Name="OpticalReticle" reticle.DisplayOrder=-9 reticle.Parent=gui.Parent self.reticle=reticle
 local ring=Instance.new('Frame') ring.Name='OcularRing' ring.BackgroundTransparency=1 ring.AnchorPoint=Vector2.new(.5,.5) ring.Parent=reticle self.ring=ring
 Instance.new('UICorner',ring).CornerRadius=UDim.new(1,0)
 local edge=Instance.new('UIStroke',ring) edge.Color=Color3.fromRGB(48,54,58) edge.Thickness=5 self.edge=edge
 local function rectangle(parent,name)
  local f=Instance.new("Frame") f.Name=name f.BorderSizePixel=0 f.BackgroundColor3=Color3.new() f.Parent=parent return f
 end
 -- Horizontal slices meet exactly; there are no rotated wedges or radial gaps.
 for i=1,256 do self.rows[i]={rectangle(gui,"PeripheralLeft"),rectangle(gui,"PeripheralRight")} end
 for _,axis in {0,90} do
  local line=rectangle(reticle,"Reticle") line.AnchorPoint=Vector2.new(.5,.5) line.Rotation=axis
  self[axis==0 and "horizontal" or "vertical"]=line
  line.BackgroundColor3=Color3.fromRGB(205,215,208)
  local outline=Instance.new('UIStroke',line) outline.Thickness=1 outline.Transparency=.45 outline.Color=Color3.new()
 end
 self.dots={}
 local red=rectangle(reticle,"ReflexDot") red.Size=UDim2.fromOffset(4,4) red.AnchorPoint=Vector2.new(.5,.5) red.BackgroundColor3=Color3.fromRGB(255,45,35) red.Visible=false Instance.new("UICorner",red).CornerRadius=UDim.new(1,0) self.red=red
 Instance.new("UIStroke",red).Thickness=1
 local circle=ring:Clone()
 circle.Name="CircleDot" circle.Visible=false circle.Parent=reticle
 circle.UIStroke.Color=Color3.fromRGB(255,74,45) circle.UIStroke.Thickness=1.5
 self.circle=circle
 self.marks={}
 local function mark(x,y,w,angle,color)
  local part=rectangle(reticle,"ChevronMark")
  part.AnchorPoint=Vector2.new(.5,.5) part.Rotation=angle part.BackgroundColor3=color
  Instance.new("UIStroke",part).Thickness=1
  table.insert(self.marks,{part=part,x=x,y=y,w=w})
 end
 for _,side in {-1,1} do mark(side*4,4,12,side*45,Color3.fromRGB(255,82,44)) end
 for i=1,3 do mark(0,9+i*6,14-i*3,0,Color3.fromRGB(255,221,170)) end
 for i=-4,4 do if i~=0 then for _,axis in {0,1} do
  local dot=rectangle(reticle,"MilDot") dot.AnchorPoint=Vector2.new(.5,.5) dot.Size=UDim2.fromOffset(3,3)
  Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0)
  table.insert(self.dots,{part=dot,x=axis==0 and i or 0,y=axis==1 and i or 0})
 end end end
 return self
end
function Sight:Update(profile,viewport,point,transition,aperture)
 local visible=profile~=nil and profile.reticle~="Iron"
 self.reticle.Enabled=visible
 if not visible then self.gui.Enabled=false return end
 local mil=profile.reticle=="MilDot"
 local circle=profile.reticle=="CircleDot"
 local chevron=profile.reticle=="Chevron"
 local opacity=aperture and aperture.visible or transition.reticle
 self.gui.Enabled=mil and not aperture
 self.ring.Visible=self.gui.Enabled
 self.red.Visible=circle or profile.reticle=="RedDot"
 self.circle.Visible=circle
 local scale=math.clamp(viewport.Y/720,.8,1.7)
 if self.red.Visible then
  self.red.Position=UDim2.fromOffset(point.X,point.Y)
  local diameter=(circle and 3 or 4)*scale
  self.red.Size=UDim2.fromOffset(diameter,diameter)
  fade(self.red,opacity)
  if circle then
   self.circle.Position=self.red.Position
   self.circle.Size=UDim2.fromOffset(21*scale,21*scale)
   self.circle.UIStroke.Transparency=1-.9*opacity
  end
 end
 for _,m in self.marks do
  m.part.Visible=chevron
  if chevron then
   m.part.Size=UDim2.fromOffset(m.w*scale,(m.y==4 and 2.5 or 1.5)*scale)
   m.part.Position=UDim2.fromOffset(point.X+m.x*scale,point.Y+m.y*scale)
   fade(m.part,opacity)
  end
 end
 for _,part in {self.horizontal,self.vertical} do
  part.Visible=mil
  if mil then
   fade(part,opacity)
   part.BackgroundColor3=Color3.fromRGB(205,215,208)
  end
 end
 for _,dot in self.dots do dot.part.Visible=mil if mil then fade(dot.part,opacity) end end
 if not mil then return end
 self.edge.Transparency=1-opacity
 if not aperture and self.maskOpacity~=transition.peripheral then
  self.maskOpacity=transition.peripheral
  for _,row in self.rows do for _,part in row do part.BackgroundTransparency=1-transition.peripheral end end
 end
 local radius=aperture and aperture.radius or math.min(viewport.X,viewport.Y)*.36
 if aperture then point=aperture.point end
 self.ring.Position=UDim2.fromOffset(point.X,point.Y) self.ring.Size=UDim2.fromOffset(radius*2,radius*2)
 local key=tostring(viewport)..tostring(point)..tostring(radius)
 if key==self.layoutKey then return end self.layoutKey=key
 if not aperture then for i,row in self.rows do
  local top=math.floor((i-1)*viewport.Y/256) local bottom=math.ceil(i*viewport.Y/256)
  local dy=math.max(math.abs(top-point.Y),math.abs(bottom-point.Y))
  local half=dy<radius and math.sqrt(radius*radius-dy*dy) or 0
  row[1].Position=UDim2.fromOffset(0,top) row[1].Size=UDim2.fromOffset(math.ceil(point.X-half),bottom-top)
  row[2].Position=UDim2.fromOffset(math.floor(point.X+half),top) row[2].Size=UDim2.fromOffset(math.ceil(viewport.X-point.X-half),bottom-top)
 end end
 for _,line in {self.horizontal,self.vertical} do line.Position=UDim2.fromOffset(point.X,point.Y) line.Size=UDim2.fromOffset(radius*1.4,1) end
 for _,dot in self.dots do dot.part.Position=UDim2.fromOffset(point.X+dot.x*radius*.11,point.Y+dot.y*radius*.11) end
end
return Sight
