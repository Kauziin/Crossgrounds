-- Objective notices: one transient event card, plus compact live carrier rows.
local Notice={}
Notice.__index=Notice
local Tween=game:GetService("TweenService")
local Players=game:GetService("Players")
local Style=require(script.Parent:WaitForChild("InterfaceStyle"))
local white=Color3.fromRGB(240,247,251)
local muted=Color3.fromRGB(163,185,199)
local danger=Color3.fromRGB(255,112,101)
local success=Color3.fromRGB(75,225,185)
local gold=Color3.fromRGB(255,208,109)
local function object(class,name,parent)
 local o=Instance.new(class) o.Name=name
 if o:IsA("GuiObject")then o:SetAttribute("CascadeDecoration",true)o.BorderSizePixel=0 end
 o.Parent=parent return o
end
local function text(parent,name,size,bold)
 local o=object("TextLabel",name,parent)o.BackgroundTransparency=1 o.Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
 o.TextSize=size o.TextColor3=white o.TextWrapped=true o.TextXAlignment=Enum.TextXAlignment.Left o.TextYAlignment=Enum.TextYAlignment.Center o.TextStrokeColor3=Color3.fromRGB(0,0,0) o.TextStrokeTransparency=.45 o.Text="" return o
end
local function corner(parent,r)local c=Instance.new("UICorner")c.CornerRadius=UDim.new(0,r)c.Parent=parent end
local function stroke(parent,color,alpha)
 local s=Instance.new("UIStroke")s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Color=color s.Transparency=alpha s.Thickness=1 s.Parent=parent return s
end
local function flag(parent)
 local tile=object("Frame","FlagIcon",parent)tile.Size=UDim2.fromOffset(52,52)tile.Position=UDim2.fromOffset(17,21)corner(tile,12)
 local pole=object("Frame","Pole",tile)pole.BackgroundColor3=white pole.Size=UDim2.fromOffset(2,29)pole.Position=UDim2.fromOffset(16,12)
 local cloth=object("Frame","Banner",tile)cloth.Size=UDim2.fromOffset(21,15)cloth.Position=UDim2.fromOffset(18,12)corner(cloth,2)
 return tile,cloth
end
local function flagColor(team)return team=="Blue" and Color3.fromRGB(93,179,255) or Color3.fromRGB(255,115,109)end
function Notice.new(player)
 local self=setmetatable({player=player,enabled=false,queue={},serial=0,tweens={},carriers={},rows={}},Notice)
 local gui=Instance.new("ScreenGui")gui.Name="CTFFlagAlerts"gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=84 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui")self.Gui=gui
 local root=object("Frame","ObjectiveNotices",gui)root.AnchorPoint=Vector2.new(.5,0)root.BackgroundTransparency=1 self.Root=root
 self.Scale=Instance.new("UIScale")self.Scale.Parent=root
 local event=object("CanvasGroup","EventCard",root)event.BackgroundColor3=Color3.fromRGB(10,23,32)event.Size=UDim2.new(1,0,0,112)event.Visible=false corner(event,12)self.Card=event event.BackgroundTransparency=1
 self.Edge=stroke(event,success,1)
 local accent=object("Frame","Accent",event)accent.Size=UDim2.new(0,4,1,-22)accent.Position=UDim2.fromOffset(0,11)corner(accent,2)self.Accent=accent accent.Visible=false
 self.Icon,self.Flag=flag(event) self.Icon.BackgroundTransparency=1
 self.Heading=text(event,"EventTitle",11,true)
 local track=object("Frame","TimeTrack",event)track.BackgroundColor3=Color3.fromRGB(39,59,71)track.Size=UDim2.new(1,-24,0,2)track.Position=UDim2.new(0,12,1,-7)
 track.Visible=true
 self.Time=object("Frame","Remaining",track)self.Time.Size=UDim2.fromScale(1,1)
 local host=object("Frame","LiveCarriers",root)host.BackgroundTransparency=1 self.Host=host
 for i=1,2 do
  local row=object("Frame","Carrier"..i,host)row.Size=UDim2.new(1,0,0,48)row.BackgroundColor3=Color3.fromRGB(11,24,33)row.Visible=false corner(row,9)
  local edge=stroke(row,success,1) row.BackgroundTransparency=1
  local bar=object("Frame","TeamAccent",row)bar.Size=UDim2.new(0,3,1,-16)bar.Position=UDim2.fromOffset(0,8)corner(bar,2)
  local label=text(row,"Directive",10,true)local name=text(row,"CarrierName",14,false)
  local badge,cloth=flag(row)
  badge.BackgroundTransparency=1
  badge.Position=UDim2.new(0,0,.5,-26)
  self.rows[i]={frame=row,edge=edge,bar=bar,title=label,name=name,badge=badge,cloth=cloth}
 end
 local function resize()self:Layout()end
 workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
 for _,key in {"SettingHUDScale","SettingFontScale","SettingHighContrast"}do player:GetAttributeChangedSignal(key):Connect(resize)end
 player:GetAttributeChangedSignal("CombatScoreBottom"):Connect(resize)
 Style.Observe(gui,function()self:Layout()self:UpdateCarrier()end)
 self:Layout()return self
end
function Notice:UpdateCarrier()
 if not self.CarrierGui then
  local gui=object("ScreenGui","CTFCarrierFeedback",self.player.PlayerGui)
  gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=13 gui.Enabled=false
  self.CarrierGui=gui
  self.Corners={}
  for i,origin in {Vector2.new(0,0),Vector2.new(1,0),Vector2.new(0,1),Vector2.new(1,1)} do
   local tint=object("Frame","FlagCorner"..i,gui)
   tint.AnchorPoint=origin tint.Position=UDim2.fromScale(origin.X,origin.Y) tint.Size=UDim2.fromScale(.14,.25)
   local fade=Instance.new("UIGradient",tint)
   fade.Rotation=({45,135,315,225})[i]
   fade.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.72),NumberSequenceKeypoint.new(.65,.96),NumberSequenceKeypoint.new(1,1)})
   table.insert(self.Corners,tint)
  end
  local host=object("Frame","CarriedFlag",gui)
  host.BackgroundTransparency=1 host.Position=UDim2.fromOffset(24,128)host.Size=UDim2.fromOffset(96,96)
  self.CarrierIcon,self.CarrierCloth=flag(host)
  self.CarrierIcon.AnchorPoint=Vector2.new(.5,.5)
  self.CarrierIcon.Position=UDim2.fromScale(.5,.5)self.CarrierIcon.BackgroundTransparency=1
  self.CarrierIcon.Size=UDim2.fromOffset(76,76)
  self.CarrierIcon.Pole.Size=UDim2.fromOffset(4,60)self.CarrierIcon.Pole.Position=UDim2.fromOffset(12,7)
  self.CarrierCloth.Size=UDim2.fromOffset(46,32)self.CarrierCloth.Position=UDim2.fromOffset(16,7)
  self.CarrierScale=Instance.new("UIScale",self.CarrierIcon)
 end
 local character=self.player.Character
 local flagTeam=character and character:GetAttribute("CarryingFlag")
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 local on=self.enabled and (flagTeam=="Blue"or flagTeam=="Red")
  and humanoid and humanoid.Health>0 and not self.player:GetAttribute("ExperienceMenuOpen")
  and not self.player:GetAttribute("ProgressionMenuOpen") and not game:GetService("GuiService").MenuIsOpen
 self.CarrierGui.Enabled=on==true
 if not on then
  if self.Pulse then self.Pulse:Cancel()self.Pulse=nil end
  self.CarrierScale.Scale=1 return
 end
 local color=flagColor(flagTeam)
 for _,corner in self.Corners do corner.BackgroundColor3=color end
 self.CarrierCloth.BackgroundColor3=color
 if self.player:GetAttribute("SettingReducedMenuMotion") then
  if self.Pulse then self.Pulse:Cancel()self.Pulse=nil end self.CarrierScale.Scale=1
 elseif not self.Pulse then
  self.Pulse=Tween:Create(self.CarrierScale,TweenInfo.new(.65,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Scale=1.12})
  self.Pulse:Play()
 end
end
function Notice:CancelTweens()
 for _,t in self.tweens do t:Cancel()end table.clear(self.tweens)
end
function Notice:Layout()
 local v=workspace.CurrentCamera.ViewportSize
 local compact = v.Y < 560 or v.X < 640
 local font = math.max(1,self.player:GetAttribute("SettingFontScale") or 1)
 local preference = self.player:GetAttribute("SettingHUDScale") or 1
 -- Keep critical commands legible even at minimum HUD scale.
 local scale = math.min(math.clamp(preference,1,1.18),math.max(.5,(v.X-24)/330))
 local width = math.min((v.X-24)/scale,(#self.carriers>1 and 620 or 476)*font)
 self.Scale.Scale = scale
 self.Root.Position = UDim2.new(.5,0,0,(self.player:GetAttribute("CombatScoreBottom") or 104)+8)
 self.Root.Size = UDim2.fromOffset(width,150)
 local contrast = self.player:GetAttribute("SettingHighContrast")
 local height = math.max(50,46*font)
 self.Card.Size = UDim2.new(1,0,0,height)
 self.Card.BackgroundTransparency = contrast and 0 or .04
 self.Edge.Transparency = .24
 self.Accent.Visible = true
 self.Icon.Position = UDim2.new(0,0,.5,-26)
 local function headline(label,top,left,maxSize)
  -- Disabling wrapping after TextScaled also disables scaling in Studio.
  label.TextSize=math.round(maxSize*font)
  label.TextWrapped=false
  label.TextScaled=true
  local cap=label:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint",label)
  cap.MaxTextSize=math.round(maxSize*font)
  label.Position=UDim2.fromOffset(left,top)
  label.Size=UDim2.new(1,-left-12,0,(maxSize+5)*font)
 end
 headline(self.Heading,(height-(compact and 24 or 28)*font)/2-2,52,compact and 19 or 23)
 local visible = {}
 for _,item in self.carriers do
  if not self.current or self.current.team~=item.team then table.insert(visible,item) end
 end
 local count = #visible
 self.Gui:SetAttribute("HasDirective",self.enabled and (self.Card.Visible or count>0))
 self.Host.Position = UDim2.fromOffset(0,self.Card.Visible and height+6 or 0)
 local brief=compact or count==2
 local rowHeight=(brief and 34 or 46)*font
 self.Host.Size = UDim2.new(1,0,0,rowHeight)
 for i,row in self.rows do
  local item = visible[i]
  row.frame.Visible = item ~= nil
  if item then
   local small=count==2 or width<390
   row.title.Text = small and item.short or item.title
   row.title.TextColor3 = item.color
   if item.seconds then row.title.Text..="  ·  "..item.seconds.." s" end
   row.bar.BackgroundColor3 = item.color
   row.edge.Color = item.color
   row.frame.Size = UDim2.new(1/count,count==1 and 0 or -3,1,0)
   row.frame.Position = UDim2.new((i-1)/count,(i-1)*3,0,0)
   row.frame.BackgroundTransparency = contrast and 0 or .05
   row.edge.Transparency = .24
   row.badge.Visible = not brief
   row.cloth.BackgroundColor3 = flagColor(item.team)
   local left = brief and 12 or 52
   headline(row.title,brief and 4 or 9,left,small and 19 or 22)
   row.name.Visible=false
  end
 end
end
function Notice:SetEnabled(on)
 if self.enabled==on then return end self.enabled=on self.Gui.Enabled=on
 if not on then self.serial+=1 self:CancelTweens()self.current=nil table.clear(self.queue)self.Card.Visible=false self.carriers={} self.carrierSignature=nil end
 self:Layout()
 self:UpdateCarrier()
end
function Notice:SetCarriers(items)
 self:UpdateCarrier()
 -- The controller calls this as flags move; layout only when the displayed data changes.
 local signature=""for _,item in items do signature..=item.team..item.title..item.name end
 if self.carrierSignature==signature then return end self.carrierSignature=signature self.carriers=items
 self:Layout()
end
function Notice:Next()
 if self.current or not self.enabled or #self.queue==0 then return end
 self:CancelTweens()local item=table.remove(self.queue,1)self.current=item self.serial+=1 local serial=self.serial
 self.Heading.Text=item.title
 self.Heading.TextColor3=item.color self.Accent.BackgroundColor3=item.color self.Edge.Color=item.color self.Time.BackgroundColor3=item.color
 self.Icon.BackgroundColor3=item.color:Lerp(Color3.fromRGB(12,24,32),.83)self.Flag.BackgroundColor3=flagColor(item.team)
 self.Card.Visible=true self.Card.GroupTransparency=0 self.Time.Size=UDim2.fromScale(1,1)self:Layout()
 local reduced=self.player:GetAttribute("SettingReducedMenuMotion")
 if not reduced then
  self.Card.GroupTransparency=1 self.Card.Position=Style.IsNova()and UDim2.fromOffset(-28,0)or UDim2.fromOffset(0,-4)
  local enter=Tween:Create(self.Card,TweenInfo.new(.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{GroupTransparency=0,Position=UDim2.fromOffset(0,0)})table.insert(self.tweens,enter)enter:Play()
  local time=Tween:Create(self.Time,TweenInfo.new(2.4,Enum.EasingStyle.Linear),{Size=UDim2.fromScale(0,1)})table.insert(self.tweens,time)time:Play()
 else self.Card.Position=UDim2.new()end
 task.delay(2.4,function()
  if self.serial~=serial then return end
  local duration=reduced and 0 or .16
  if duration>0 then local fade=Tween:Create(self.Card,TweenInfo.new(duration),{GroupTransparency=1})table.insert(self.tweens,fade)fade:Play()end
  task.delay(duration,function()if self.serial~=serial then return end self.Card.Visible=false self.current=nil self:Layout()self:Next()end)
 end)
end
function Notice:Notify(data)
 if not self.enabled or typeof(data)~="table"or(data.team~="Blue"and data.team~="Red")then return end
 local own=self.player.Team and self.player.Team.Name==data.team
 local item={team=data.team,color=own and danger or success,kind=data.kind}
 if data.kind=="pickup"then
  item.urgent=true
  item.title=own and "BANDEIRA ROUBADA · INTERCEPTE" or data.self and "BANDEIRA EM MÃOS" or "ESCOLTE O ALIADO"
 elseif data.kind=="capture" then
  item.urgent=true
  item.title=own and "PONTO DO ADVERSÁRIO" or "CAPTURA CONFIRMADA"
 elseif data.kind=="return" then
  item.color=own and success or muted
  item.title=own and "SUA BANDEIRA VOLTOU" or "BANDEIRA INIMIGA NA BASE"
 elseif data.kind=="drop" then
  item.color=gold
  item.title=own and "RECUPERE SUA BANDEIRA" or "PEGUE A BANDEIRA INIMIGA"
 else return end
 if item.urgent or self.current and self.current.team==data.team then
  self.serial+=1 self:CancelTweens()self.current=nil table.clear(self.queue)
 end
 if #self.queue>=3 then table.remove(self.queue,1)end table.insert(self.queue,item)self:Next()
end
return Notice
