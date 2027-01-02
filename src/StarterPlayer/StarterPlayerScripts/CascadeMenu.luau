local Theme=require(script.Parent:WaitForChild("MenuTheme"))
local Nav=require(script.Parent:WaitForChild("MenuNavigation"))
local Icons=require(game.ReplicatedStorage.Crossgrounds.InterfaceIcons)
local Tween=game:GetService("TweenService")
local player=game.Players.LocalPlayer
local Cascade={} Cascade.__index=Cascade
Cascade.CaptureInstances={}
function Cascade.new(gui,name,title)
 gui:SetAttribute('InterfaceStyleScope',true)
 gui.IgnoreGuiInset=false gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets
 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
 local backdrop=Instance.new("Frame") backdrop.Name=name backdrop.BackgroundTransparency=1 backdrop.Size=UDim2.fromScale(1,1) backdrop.Visible=false backdrop.Parent=gui
 local panel=Instance.new("Frame") panel.Name="Panel" panel:SetAttribute("CascadeRoot",true) panel.BackgroundTransparency=1 panel.Size=UDim2.new(1,-32,1,-48) panel.AnchorPoint=Vector2.new(.5,.5) panel.Position=UDim2.fromScale(.5,.5) panel.Parent=backdrop
 local heading=Theme.Text(panel,"Title",title,30,22)
 local self=setmetatable({Backdrop=backdrop,Panel=panel,Heading=heading,Panes={},Stack={},NeoEnabled=name~='BrowserBackdrop'},Cascade)
 if self.NeoEnabled then
  local full=Instance.new('ScreenGui')
  full.Name=gui.Name..'NeoBackdrop'
  full.ScreenInsets=Enum.ScreenInsets.None
  full.IgnoreGuiInset=true
  full.ResetOnSpawn=false
  full.DisplayOrder=gui.DisplayOrder-1
  full.Enabled=false
  full.Parent=player.PlayerGui
  local scrim=Instance.new('Frame',full)
  scrim.Size=UDim2.fromScale(1,1)
  scrim.BackgroundColor3=Color3.new()
  scrim.BackgroundTransparency=.07
  scrim.BorderSizePixel=0
  local fade=Instance.new('UIGradient',scrim)
  fade.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.6,.08),NumberSequenceKeypoint.new(1,.28)})
  local hints=require(script.Parent.NeoNavigationHints).new(panel)
  local function refresh()
   local neo=Theme.Style.IsNova()
   full.Enabled=neo and gui.Enabled and backdrop.Visible
   local context=Nav:GetHintContext(panel)
   context.Active=context.Active and full.Enabled
   hints:Refresh(Theme.Mobile() and Enum.PreferredInput.Touch or nil,context)
  end
  self.RefreshNeo=refresh
  local connections={
   gui:GetPropertyChangedSignal('Enabled'):Connect(refresh),
   backdrop:GetPropertyChangedSignal('Visible'):Connect(refresh),
   Nav.FocusChanged:Connect(refresh),
   Nav.HintContextChanged:Connect(refresh),
   require(script.Parent.InputIcons).Changed:Connect(refresh),
  }
  gui.Destroying:Once(function()
   for _,connection in connections do connection:Disconnect() end
   full:Destroy()
  end)
 end
 self:AddPane("RootPane",title)
 local viewport=backdrop:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() self:Resize(false) end)
 local menuScale=player:GetAttributeChangedSignal("SettingMenuScale"):Connect(function() self:Resize(false) end)
 local stopMobile=Theme.ObserveMobile(function() self:Resize(false)end)
 gui.Destroying:Once(function() viewport:Disconnect() menuScale:Disconnect() stopMobile() end)
 Theme.Style.Observe(backdrop,function()self:Resize(false)end)
 Nav:SetBack(panel,function()
  if #self.Stack>1 then
   local stack={self.Stack[1]}
   if self.NeoEnabled and Theme.Style.IsNova() or self.Panes[self.Stack[#self.Stack]].FullPage then
    for index=2,#self.Stack-1 do table.insert(stack,self.Stack[index]) end
   end
   self:Push(stack)
  elseif self.OnClose then self.OnClose() end
 end)
 if game:GetService("RunService"):IsStudio()then table.insert(Cascade.CaptureInstances,self)end
 return self
end
function Cascade:AddPane(id,title)
 local f=Instance.new("Frame") f.Name=id f.Visible=false f.Active=true f.ClipsDescendants=true f:SetAttribute("CascadePane",true) Theme.Surface(f) f.Parent=self.Panel
 local back=Instance.new("TextButton") back.Name="Back" back.Text="‹  "..title back.TextSize=17 back.TextXAlignment=Enum.TextXAlignment.Left back.Size=UDim2.new(1,-16,0,36) back.Position=UDim2.fromOffset(8,8) back.Parent=f Theme.Button(back)
 local list=Instance.new("ScrollingFrame") list.Name="List" list.BackgroundTransparency=1 list.BorderSizePixel=0 list.Position=UDim2.fromOffset(10,52) list.Size=UDim2.new(1,-20,1,-62) list.ScrollBarThickness=3 list.ScrollBarImageColor3=Theme.Colors.Muted list.CanvasSize=UDim2.new() list.AutomaticCanvasSize=Enum.AutomaticSize.Y list.Parent=f
 local layout=Instance.new("UIListLayout") layout.Padding=UDim.new(0,7) layout.SortOrder=Enum.SortOrder.LayoutOrder layout.Parent=list
 self.Panes[id]={Frame=f,List=list,Back=back}
 Nav:Connect(back,function() local at=table.find(self.Stack,id) if at and at>1 then local previous={} for i=1,at-1 do previous[i]=self.Stack[i] end self:Push(previous) elseif self.OnClose then self.OnClose() end end)
 return list
end
function Cascade:Button(id,name,text,callback,height)
 local list=self.Panes[id].List
 local b=Instance.new("TextButton") b.Name=name b.Text="  "..text b.TextXAlignment=Enum.TextXAlignment.Left b.TextWrapped=true b.TextSize=17 b.Size=UDim2.new(1,-4,0,height or 54) b.Parent=list Theme.Button(b)
 b:SetAttribute('NeoCascadeButton',self.NeoEnabled and Theme.Style.IsNova())
 Theme.RefreshAccessibility(b)
 local pad=Instance.new("UIPadding") pad.PaddingLeft=UDim.new(0,10) pad.PaddingRight=UDim.new(0,10) pad.Parent=b
 if Icons.Roles[name]then pad.PaddingLeft=UDim.new(0,42)local image=Icons.Image(b,name,22,Theme.Colors.Text)if image then image.Position=UDim2.new(0,-30,.5,-11)end end
 Nav:Connect(b,callback) return b
end
function Cascade:Info(id,name,text,height)
 local t=Theme.Text(self.Panes[id].List,name,text,height or 68,14) Nav:Register(t,function() end) return t
end
-- Group related, read-only information without making the player scroll past
-- multiple full-width rows before reaching the first action.
function Cascade:Summary(id,items)
 local pane=self.Panes[id]
 local host=Instance.new("Frame")
 host.Name="SummaryCards" host.BackgroundTransparency=1 host.LayoutOrder=-20
 host.Size=UDim2.new(1,-8,0,160) host.Parent=pane.List
 local cards={}
 for i,item in items do
  local card=Instance.new("Frame")
  card.Name=item.Name.."Card"
  card:SetAttribute("CascadeDecoration",true)
  card.BackgroundColor3=Color3.fromRGB(19,34,48)
  card.BorderSizePixel=0 card.Parent=host
  Instance.new("UICorner",card).CornerRadius=UDim.new(0,10)
  item.Parent=card item.Position=UDim2.fromOffset(14,12)
  item.Size=UDim2.new(1,-28,1,-24)
  cards[i]=card
 end
 local function layout()
  local scale=self.Panel:FindFirstChild("PreferenceScale")
  local w=host.AbsoluteSize.X/(scale and scale.Scale or 1)
  local count=0
  for _,item in items do if item.Visible then count+=1 end end
  if count==0 then host.Visible=false return end
  host.Visible=true
  local font=math.max(1,player:GetAttribute("SettingFontScale") or 1)
  local columns=w>=count*310*font and count or 1
  local h=math.ceil(166*font)
  local pos=0
  for i,card in cards do
   card.Visible=items[i].Visible
   if card.Visible then
    card.Position=UDim2.new((pos%columns)/columns,0,0,math.floor(pos/columns)*(h+8))
    card.Size=UDim2.new(1/columns,columns>1 and -8 or 0,0,h)
    pos+=1
   end
  end
  local total=math.ceil(count/columns)*(h+8)-8
  if host.Size.Y.Offset~=total then host.Size=UDim2.new(1,-8,0,total) end
 end
 for _,item in items do item:GetPropertyChangedSignal("Visible"):Connect(layout)end
 host:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
 local changed=player:GetAttributeChangedSignal("SettingFontScale"):Connect(layout)
 host.Destroying:Once(function()changed:Disconnect()end)
 layout()
end
function Cascade:Push(ids)
 self.Stack=ids self:Resize(true)
 task.delay(.04,function()
  local pane=self.Panes[ids[#ids]]
  if not self.Backdrop.Visible or self.Stack~=ids or not pane then return end
  local target=pane.InitialFocus
  if not target then
   for _,item in pane.List:GetChildren() do
    if item:IsA("TextButton") and item.Visible then target=item break end
   end
  end
  Nav:Focus(target or pane.Back)
 end)
end
function Cascade:SetOpen(on)
 self.Backdrop.Visible=on
 if on then if #self.Stack==0 then self.Stack={"RootPane"} end self:Resize(true) end
end
function Cascade:Resize(animate)
 local v=self.Backdrop.AbsoluteSize if v.X<200 or v.Y<150 then v=workspace.CurrentCamera.ViewportSize end
 v=Theme.MenuBounds(v)
 local w=math.min(1120,v.X-32) local h=math.min(660,v.Y-40) self.Panel.Size=UDim2.fromOffset(w,h)
 local scale=player:GetAttribute("SettingMenuScale") or 1
 local modifier=self.Panel:FindFirstChild("PreferenceScale") or Instance.new("UIScale") modifier.Name="PreferenceScale" modifier.Scale=scale*Theme.MobileFactor() modifier.Parent=self.Panel
 local activePane=self.Panes[self.Stack[#self.Stack]]
 local fullPage=activePane and activePane.FullPage
 local neo=self.NeoEnabled and Theme.Style.IsNova()
 self.Panel:SetAttribute('NeoIconHints',neo)
 if self.RefreshNeo then self.RefreshNeo() end
 if self.NeoEnabled then
  for _,pane in self.Panes do
   pane.Frame:SetAttribute('NeoSettingsPage',neo)
   pane.Back:SetAttribute('NeoCascadeButton',neo)
   Theme.RefreshAccessibility(pane.Back)
   for _,button in pane.List:GetChildren() do
    if button:IsA('TextButton') then
     button:SetAttribute('NeoCascadeButton',neo)
     Theme.RefreshAccessibility(button)
    end
   end
  end
 end
 if neo or fullPage then
  modifier.Scale=math.min(fullPage and math.max(.96,scale) or scale,math.max(.65,(v.X-24)/360))
  if fullPage and v.Y<480 then modifier.Scale=math.min(modifier.Scale,math.max(.65,v.Y/500)) end
  w=math.min(activePane and activePane.MaxWidth or (fullPage and 1100 or 1400),(v.X-32)/modifier.Scale)
  h=(v.Y-24)/modifier.Scale
  self.Panel.Size=UDim2.fromOffset(w,h)
  self.Panel:SetAttribute('CascadeDepth',2)
  self.Heading.Position=UDim2.fromOffset(8,0)
  self.Heading.Size=UDim2.new(1,-16,0,38)
  self.Heading.TextSize=fullPage and 24 or 22
  local active=self.Stack[#self.Stack]
  for id,pane in self.Panes do
   pane.Frame.Visible=id==active
   if id==active then
    Theme.CascadeDepth(pane.Frame,0,false)
    pane.Frame.Position=UDim2.fromOffset(0,44)
    pane.Frame.Size=UDim2.new(1,0,1,neo and -82 or -48)
    pane.Back.Visible=id~='RootPane' or self.OnClose~=nil
    if id=='RootPane' then pane.Back.Text='‹  Voltar' end
    pane.Back.Position=UDim2.fromOffset(8,0) pane.Back.Size=UDim2.new(1,-16,0,44)
    local top=pane.Back.Visible and 48 or 8
    pane.List.Position=UDim2.fromOffset(8,top)
    pane.List.Size=UDim2.new(1,-16,1,-top-8)
    for _,button in pane.List:GetChildren() do
     if button:IsA('TextButton') then
      button.TextWrapped=true
      button.TextTruncate=Enum.TextTruncate.None
     end
    end
   end
  end
  return
 end
 local style=Theme.Style.Metrics(false)
 w=math.min(style.Id==0 and 1120 or style.Width,(v.X-24)/scale) h=math.min(style.Id==0 and 660 or style.Height,(v.Y-20)/scale) self.Panel.Size=UDim2.fromOffset(w,h)
 local header=Theme.Style.Id()>0 and 70 or 38
 if Theme.Style.Id()>0 then Theme.Style.Hero(self.Panel,self.Heading)else
  local brand=self.Panel:FindFirstChild('StyleBrand')if brand then brand.Visible=false end
  self.Heading.Position=UDim2.fromOffset(0,0)self.Heading.TextSize=22 self.Heading.Size=UDim2.new(1,-8,0,30)
 end
 local narrow=w<720
 local n=#self.Stack self.Panel:SetAttribute("CascadeDepth",n) local step=218
 if step*(n-1)+330>w then step=math.max(28,(w-math.min(330,w-(n-1)*28))/math.max(1,n-1)) end
 for _,p in self.Panes do p.Frame.Visible=false end
 for i,id in self.Stack do
  local p=self.Panes[id] local x=(i-1)*step local target=UDim2.fromOffset(x,header+(i-1)*6)
  p.Frame.Visible=not narrow or i==n if narrow then x=0 target=UDim2.fromOffset(0,header) end p.Frame.ZIndex=i p.Frame.Size=UDim2.fromOffset(narrow and w or n==1 and math.min(w,310) or i==n and w-x or step-8,h-header-38-(i-1)*6)
  Theme.CascadeDepth(p.Frame,n-i,animate and not Theme.ReducedMotion())
  if self.NeoEnabled then
   p.Back.Size=UDim2.new(1,-16,0,36)
   p.Back.Visible=id~='RootPane'
   p.List.Position=UDim2.fromOffset(10,52)
   p.List.Size=UDim2.new(1,-20,1,-62)
  end
  for _,b in p.List:GetChildren() do if b:IsA("TextButton") then b.TextWrapped=i==n b.TextTruncate=i==n and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd end end
  if id=="RootPane" then
   p.Back.Visible=false p.List.Position=UDim2.fromOffset(10,10) p.List.Size=UDim2.new(1,-20,1,-20)
   local buttons={} for _,v in p.List:GetChildren() do if v:IsA("TextButton") then table.insert(buttons,v) end end
   for _,b in buttons do b.Size=UDim2.new(1,-4,0,math.clamp((p.Frame.Size.Y.Offset-20-math.max(0,#buttons-1)*7)/math.max(1,#buttons),46,58)) end
  end
  if animate and not Theme.ReducedMotion() then p.Frame.Position=target+UDim2.fromOffset(14,0) Tween:Create(p.Frame,TweenInfo.new(.18,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=target}):Play() else p.Frame.Position=target end
 end
end
return Cascade
