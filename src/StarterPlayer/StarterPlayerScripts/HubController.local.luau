local player=game.Players.LocalPlayer
local Scope=require(script.Parent:WaitForChild("ModeScope"))
local Nav=require(script.Parent:WaitForChild("MenuNavigation"))
local Bridge=require(script.Parent:WaitForChild("HubBridge"))
local Cascade=require(script.Parent:WaitForChild("CascadeMenu"))
local Theme=require(script.Parent:WaitForChild("MenuTheme"))
local Catalog=require(game.ReplicatedStorage.Crossgrounds.GameCatalog)
local gui=Instance.new("ScreenGui") gui.Name="CrossgroundsHub" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=60 gui.Parent=player.PlayerGui
local browser=Cascade.new(gui,"BrowserBackdrop","CROSSGROUNDS")
browser:AddPane("Modes","JOGAR")
local catalogOpen=true local quickEntry local lastMode=Scope:Get()
local refresh local modeGrid local nova
local function stay()
 local data=Bridge:Get() local q=data and data.queue
 quickEntry=nil
 if q and (q.state=="joining" or q.state=="ready") then Bridge:Send("cancel",nil,q.ticket) end
 catalogOpen=false player:SetAttribute("LobbyMenuDismissed",true)
 if refresh then refresh() end
end
browser.OnClose=stay
local resume=browser:Button("RootPane","StayLobby","Permanecer no lobby",stay)
local function playModes() browser:Push({"RootPane","Modes"}) end
local function openProgress() player:SetAttribute("ProgressionMenuOpen",true) end
local function openSettings() Nav:OpenMenu("Settings") end
local function openMusic() Nav:OpenMenu("Playlist") end
local function openCareer() Nav:OpenMenu("Career") end
local function openSocial() Nav:OpenMenu("Social") end
browser:Button("RootPane","Modes","Jogar  ›",playModes)
browser:Button("RootPane","Progress","Progressão",openProgress)
browser:Button("RootPane","Career","Carreira e perfil",openCareer)
browser:Button("RootPane","Social","Grupo e clãs",openSocial)
browser:Button("RootPane","Settings","Configurações",openSettings)
browser:Button("RootPane","Music","Música / Playlist",openMusic)

-- A presentation owned by this controller, used only at the root of the hub.
-- The existing cascade, callbacks and all other menus retain their own styling.
local InputMode=require(script.Parent:WaitForChild("InputMode"))
local turquoise=Color3.fromRGB(22,220,235)
local function homeObject(class,name,parent)
 local object=Instance.new(class) object.Name=name
 if object:IsA("GuiObject") then object:SetAttribute("CascadeDecoration",true) object.BorderSizePixel=0 object.BackgroundTransparency=1 end
 object.Parent=parent return object
end
local function homeText(name,parent,value,size)
 local object=homeObject("TextLabel",name,parent) object.Text=value object.Font=Enum.Font.GothamMedium
 object.TextSize=size object.TextColor3=Color3.fromRGB(226,233,238) object.TextXAlignment=Enum.TextXAlignment.Left
 object.TextYAlignment=Enum.TextYAlignment.Center return object
end
local function homeCorner(object,radius)
 local corner=Instance.new("UICorner") corner.CornerRadius=UDim.new(0,radius) corner.Parent=object
end
local function homeStroke(object,thickness,transparency)
 local stroke=Instance.new("UIStroke") stroke.Color=turquoise stroke.Thickness=thickness
 stroke.Transparency=transparency stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border stroke.Parent=object return stroke
end
local scrimGui=Instance.new("ScreenGui") scrimGui.Name="CrossgroundsHomeBackdrop" scrimGui.ResetOnSpawn=false
scrimGui.IgnoreGuiInset=true scrimGui.ScreenInsets=Enum.ScreenInsets.None scrimGui.DisplayOrder=gui.DisplayOrder-1 scrimGui.Enabled=false scrimGui.Parent=player.PlayerGui
local scrim=homeObject("Frame","HomeScrim",scrimGui) scrim.Size=UDim2.fromScale(1,1) scrim.ZIndex=0
scrim.BackgroundColor3=Color3.fromRGB(1,5,9) scrim.BackgroundTransparency=.06
local fade=Instance.new("UIGradient") fade.Rotation=28
fade.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.25,.12),NumberSequenceKeypoint.new(.58,.58),NumberSequenceKeypoint.new(1,1)}) fade.Parent=scrim
local home=homeObject("Frame","Home",browser.Panel) home.Size=UDim2.fromScale(1,1)
local content=homeObject("Frame","Content",home)
local homeScale=Instance.new("UIScale") homeScale.Parent=content
local title=homeText("Wordmark",content,"CROSSGROUNDS",72) title.Font=Enum.Font.GothamBlack title.TextColor3=turquoise
local underline=homeObject("Frame","TitleRule",content) underline.BackgroundColor3=turquoise underline.BackgroundTransparency=0
local ruleTail=homeObject("Frame","RuleTail",content) ruleTail.BackgroundColor3=Color3.fromRGB(104,138,149) ruleTail.BackgroundTransparency=.7
local tailFade=Instance.new("UIGradient") tailFade.Transparency=NumberSequence.new(0,1) tailFade.Parent=ruleTail
local homeList=homeObject("ScrollingFrame","Actions",content) homeList.ScrollBarThickness=3 homeList.ScrollBarImageColor3=turquoise
homeList.CanvasSize=UDim2.new() homeList.AutomaticCanvasSize=Enum.AutomaticSize.Y homeList.ScrollingDirection=Enum.ScrollingDirection.Y
local homeLayout=Instance.new("UIListLayout") homeLayout.SortOrder=Enum.SortOrder.LayoutOrder homeLayout.Padding=UDim.new(0,2) homeLayout.Parent=homeList
local homePadding=Instance.new("UIPadding") homePadding.PaddingLeft=UDim.new(0,18) homePadding.PaddingTop=UDim.new(0,7) homePadding.PaddingBottom=UDim.new(0,7) homePadding.PaddingRight=UDim.new(0,10) homePadding.Parent=homeList
local homeButtons={} local homeRows={} local selectedHome local homeActive=false local focusPaint={}
local function iconLine(parent,x1,y1,x2,y2)
 local line=homeObject("Frame","Line",parent) line.BackgroundColor3=Color3.fromRGB(210,225,232) line.BackgroundTransparency=0
 line.AnchorPoint=Vector2.new(.5,.5) line.Position=UDim2.fromOffset((x1+x2)/2,(y1+y2)/2)
 line.Size=UDim2.fromOffset(Vector2.new(x2-x1,y2-y1).Magnitude,1.8) line.Rotation=math.deg(math.atan2(y2-y1,x2-x1)) return line
end
local function iconCircle(parent,x,y,w,h,solid)
 local shape=homeObject("Frame","Circle",parent) shape.Position=UDim2.fromOffset(x,y) shape.Size=UDim2.fromOffset(w,h)
 shape.BackgroundColor3=Color3.fromRGB(210,225,232) shape.BackgroundTransparency=solid and 0 or 1 homeCorner(shape,20)
 if not solid then local stroke=homeStroke(shape,1.6,0) stroke.Color=shape.BackgroundColor3 end
end
local LibraryIcons=require(game.ReplicatedStorage.Crossgrounds.InterfaceIcons)
local function drawIcon(parent,kind)
 local image=LibraryIcons.Image(parent,kind,26,Color3.fromRGB(210,225,232))if image then image.Size=UDim2.fromScale(1,1)end
end
local function restoreFocusPaint()
 for object,properties in focusPaint do if object.Parent then for key,value in properties do object[key]=value end end end focusPaint={}
end
local function paintHomeFocus()
 if not homeActive or not browser.Backdrop.Visible then restoreFocusPaint() return end
 local cursorGui=player.PlayerGui:FindFirstChild("AccessibleMenuCursor") if not cursorGui then return end
 for _,name in {"FocusOutline","FocusGlow","Cursor"} do
  local object=cursorGui:FindFirstChild(name) local stroke=object and object:FindFirstChildOfClass("UIStroke")
  if stroke then
   if not focusPaint[stroke] then focusPaint[stroke]={Color=stroke.Color,Thickness=stroke.Thickness,Transparency=stroke.Transparency} end
   stroke.Color=turquoise
   if name=="FocusOutline" then stroke.Thickness=2 stroke.Transparency=.04
   elseif name=="FocusGlow" then stroke.Thickness=8 stroke.Transparency=.88 end
  end
 end
end
local function selectHome(button)
 if button then selectedHome=button end
 for object,row in homeRows do
  local active=object==selectedHome
  object.BackgroundTransparency=active and (player:GetAttribute("SettingHighContrast") and .08 or .48) or 1
  local gamepad=InputMode:Get()==Enum.PreferredInput.Gamepad
  row.Edge.Transparency=active and not gamepad and .12 or 1 row.Glow.Transparency=active and not gamepad and .88 or 1
  row.Label.TextColor3=active and Color3.new(1,1,1) or Color3.fromRGB(210,221,229)
  row.Diamond.Visible=active and InputMode:Get()~=Enum.PreferredInput.Gamepad
  row.Divider.Visible=not active
 end
 paintHomeFocus()
end
for index,entry in {{"Play","Jogar",playModes},{"Social","Grupo e clãs",openSocial},{"StayLobby","Permanecer no lobby",stay},{"Progress","Progressão",openProgress},{"Career","Carreira e perfil",openCareer},{"Settings","Configurações",openSettings},{"Music","Música / Playlist",openMusic}} do
 local button=homeObject("TextButton",entry[1],homeList) button.Text="" button.AutoButtonColor=false button.LayoutOrder=index
 button.BackgroundColor3=Color3.fromRGB(2,16,23) button.Size=UDim2.new(1,-2,0,60) button:SetAttribute("AccessibleLabel",entry[2]) homeCorner(button,11)
 local edge=homeStroke(button,1.6,1) local glow=homeStroke(button,7,1)
 local icon=homeObject("Frame","Icon",button) icon.Position=UDim2.new(0,22,.5,-12) icon.Size=UDim2.fromOffset(26,26) drawIcon(icon,entry[1])
 local text=homeText("Label",button,entry[2],19) text.Position=UDim2.new(0,72,0,0) text.Size=UDim2.new(1,-110,1,0)
 text.TextWrapped=true
 local chevron=homeText("Chevron",button,"›",26) chevron.Position=UDim2.new(1,-36,0,0) chevron.Size=UDim2.new(0,20,1,0) chevron.TextXAlignment=Enum.TextXAlignment.Center
 local divider=homeObject("Frame","Divider",button) divider.Position=UDim2.new(0,0,1,-1) divider.Size=UDim2.new(1,0,0,1) divider.BackgroundColor3=Color3.fromRGB(151,179,192) divider.BackgroundTransparency=.83
 local diamond=homeObject("Frame","Diamond",button) diamond.AnchorPoint=Vector2.new(.5,.5) diamond.Position=UDim2.new(0,-12,.5,0) diamond.Size=UDim2.fromOffset(9,9) diamond.Rotation=45 diamond.BackgroundColor3=Color3.fromRGB(220,252,255) diamond.BackgroundTransparency=0 homeStroke(diamond,1.5,.08)
 homeRows[button]={Edge=edge,Glow=glow,Label=text,Diamond=diamond,Divider=divider} homeButtons[index]=button
 Nav:Connect(button,entry[3])
end
selectedHome=homeButtons[1]
for index,button in homeButtons do button.NextSelectionUp=homeButtons[index-1] or button button.NextSelectionDown=homeButtons[index+1] or button end
local function layoutHome()
 local size=home.AbsoluteSize if size.X<100 or size.Y<100 then return end
 size=Theme.MenuBounds(size)
 local scale=player:GetAttribute("SettingMenuScale") or 1 homeScale.Scale=scale*Theme.MobileFactor()
 content.AnchorPoint=Theme.Mobile()and Vector2.new(.5,.5)or Vector2.zero content.Position=Theme.Mobile()and UDim2.fromScale(.5,.5)or UDim2.new()
 local w,h=size.X/scale,size.Y/scale content.Size=UDim2.fromOffset(w,h)
 local compact=h<520 local left=math.clamp(w*.064,22,108) local top=compact and 12 or math.clamp(h*.12,24,112)
 local fontSize=math.clamp(math.min(w*.058,h*(compact and .12 or .108)),27,90)
 local fontScale=player:GetAttribute("SettingFontScale") or 1
 local textService=game:GetService("TextService")
 local wordmarkWidth=textService:GetTextSize(title.Text,fontSize*fontScale,Enum.Font.GothamBlack,Vector2.new(10000,1000)).X
 fontSize*=math.min(1,(w-left-20)/math.max(1,wordmarkWidth))
 local titleHeight=fontSize*fontScale*1.2
 title.TextSize=fontSize title.Position=UDim2.fromOffset(left,top) title.Size=UDim2.new(1,-left-20,0,titleHeight)
 local ruleY=top+titleHeight+(compact and 6 or 14)
 underline.Position=UDim2.fromOffset(left+4,ruleY) underline.Size=UDim2.fromOffset(compact and 48 or 76,3)
 ruleTail.Position=UDim2.fromOffset(left+(compact and 52 or 80),ruleY) ruleTail.Size=UDim2.fromOffset(math.min(350,w*.25),2)
 local listTop=ruleY+(compact and 12 or 40)
 local listWidth=math.min(w-left-18,math.clamp(w*(compact and .45 or .29),compact and 320 or 290,450))
 local labelSize=compact and 16 or math.clamp(h*.025,17,21)
 local textHeight=textService:GetTextSize("Permanecer no lobby",labelSize*fontScale,Enum.Font.GothamMedium,Vector2.new(math.max(60,listWidth-112),1000)).Y
 local rowHeight=math.max(math.clamp(h*.078,44,68),textHeight+12)
 -- Leave room for the existing console footer and admin notice on short screens.
 local bottomSpace=compact and (player:GetAttribute("CrossgroundsAdmin")==true and 104 or 40) or 16
 homeList.Position=UDim2.fromOffset(left-18,listTop) homeList.Size=UDim2.fromOffset(listWidth+28,math.max(44,h-listTop-bottomSpace))
 for _,button in homeButtons do
  button.Size=UDim2.new(1,-2,0,rowHeight)
  homeRows[button].Label.TextSize=labelSize
 end
end
local cascadeResize=browser.Resize
function browser:Resize(animate)
 local showingModes=#self.Stack==2 and self.Stack[2]=="Modes"
 -- The modes pane uses the full panel width and owns its position.
 cascadeResize(self,animate and not showingModes)
 homeActive=#self.Stack==1 and self.Stack[1]=="RootPane"
 home.Visible=homeActive scrimGui.Enabled=homeActive and self.Backdrop.Visible self.Heading.Visible=not homeActive
 if homeActive then
  self.Panel.Size=UDim2.fromScale(1,1) self.Panel.Position=UDim2.fromScale(.5,.5)
  self.Panel.PreferenceScale.Scale=1 self.Panes.RootPane.Frame.Visible=false
  layoutHome() selectHome(selectedHome)
 else
  restoreFocusPaint()
  if showingModes then
   local w=self.Panel.Size.X.Offset local h=self.Panel.Size.Y.Offset
   self.Panes.RootPane.Frame.Visible=false
   self.Panes.Modes.Frame.Position=UDim2.fromOffset(0,38)
   self.Panes.Modes.Frame.Size=UDim2.fromOffset(w,h-44)
   local notice=self.Panes.Modes.Frame:FindFirstChild("EntryStatus")
   if notice and notice.Visible then self.Panes.Modes.List.Position=UDim2.fromOffset(10,100) self.Panes.Modes.List.Size=UDim2.new(1,-20,1,-110) end
   if modeGrid then modeGrid:Resize() end
  end
 end
end
local cascadePush=browser.Push
function browser:Push(ids)
 cascadePush(self,ids)
 if #ids==2 and ids[2]=="Modes" then task.delay(.05,function() if self.Backdrop.Visible and gui.Enabled and self.Stack==ids and modeGrid then Nav:Focus(modeGrid:DefaultFocus()) end end) end
 if #ids==1 and ids[1]=="RootPane" then
  selectedHome=homeButtons[1] self.Panes.RootPane.InitialFocus=selectedHome selectHome(selectedHome)
  task.defer(function() if self.Backdrop.Visible and home.Visible then Nav:Focus(selectedHome) end end)
 end
end
local pushWithNeo=browser.Push
function browser:Push(ids)
 pushWithNeo(self,ids)
 if nova then
  if #ids>1 then nova:Modes()end
  if refresh then refresh()end
 end
end
home:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutHome)
Theme.ObserveMobile(layoutHome)
player:GetAttributeChangedSignal("SettingMenuScale"):Connect(layoutHome)
Nav.FocusChanged:Connect(function(object) if homeActive and object and homeRows[object] then selectHome(object) end end)
InputMode.Changed:Connect(function() selectHome(selectedHome) end)
browser.Backdrop:GetPropertyChangedSignal("Visible"):Connect(function()
 scrimGui.Enabled=homeActive and browser.Backdrop.Visible
 if not browser.Backdrop.Visible then restoreFocusPaint() elseif homeActive then selectHome(selectedHome) end
end)
player:GetAttributeChangedSignal("SettingHighContrast"):Connect(function() selectHome(selectedHome) end)
player:GetAttributeChangedSignal("SettingFontScale"):Connect(layoutHome)
player:GetAttributeChangedSignal("CrossgroundsAdmin"):Connect(layoutHome)
-- Match the requested mode, variant and ticket before confirming on either layout.
local function enterMode(id,practice)
 local data=Bridge:Get()
 if not data or Bridge.Pending or not Scope:IsHub() then return end
 local item
 for _,entry in data.catalog or {} do if entry.id==id then item=entry break end end
 if not item or not item.canEnter or practice and id~="ctf" then return end
 local q=data.queue or {state="idle"}
 local variant=practice and "practice" or nil
 if q.state=="ready" then
  if q.gameId==id and q.variant==variant then Bridge:Send("enter",nil,q.ticket) end
 elseif q.state=="idle" or q.state=="failed" then
  quickEntry={id=id,variant=variant}
  Bridge:Send("join",id,nil,variant)
 end
end
local function cancelEntry()
 local data=Bridge:Get() local q=data and data.queue
 if q and (q.state=="ready" or q.state=="joining") then quickEntry=nil Bridge:Send("cancel",nil,q.ticket) end
end
local function kit()
 if Bridge.Pending then return end
 Nav:OpenMenu("Loadout")
end
local modes=browser.Panes.Modes
local modesList=modes.List
local oldLayout=modesList:FindFirstChildOfClass("UIListLayout") if oldLayout then oldLayout:Destroy() end
modesList.AutomaticCanvasSize=Enum.AutomaticSize.None
local progress=Theme.Text(modes.Frame,"EntryStatus","",38,15)
progress.Position=UDim2.fromOffset(18,56) progress.Size=UDim2.new(1,-198,0,42)
progress.TextYAlignment=Enum.TextYAlignment.Center
local cancel=Instance.new("TextButton")
cancel.Name="CancelEntry" cancel.Text="Cancelar entrada" cancel.TextSize=15
cancel.Size=UDim2.fromOffset(164,40)cancel.Position=UDim2.new(1,-174,0,54)
cancel.Parent=modes.Frame Theme.Button(cancel) Nav:Connect(cancel,cancelEntry)
modeGrid=require(script.Parent:WaitForChild("ModeSelectGrid")).new(modesList,Nav,{
 Practice=function(id)enterMode(id,true)end,
 Kit=kit,
 Details=function(id)
  local state=Bridge:Get()
  for _,entry in state and state.catalog or {} do
   if entry.id==id then
    require(script.Parent.MenuDialog).new({Navigation=Nav,Title=id=="arena" and Catalog.Gunfight or entry.name,Message=entry.description.."\n\n"..(entry.reason or ""),Actions={{Text="Voltar"}}})
    break
   end
  end
 end,
 Play=function(id)enterMode(id,false)end,
})
local overlay=Instance.new("Frame") overlay.Name="StatusPanel" overlay.AnchorPoint=Vector2.new(.5,.5) overlay.Position=UDim2.fromScale(.5,.5) overlay.Size=UDim2.fromOffset(360,220) overlay.Visible=false overlay.Parent=gui Theme.Surface(overlay)
local message=Theme.Text(overlay,"Message","",120,16) message.Position=UDim2.fromOffset(16,16) message.Size=UDim2.new(1,-32,0,128)
local acknowledge=Instance.new("TextButton") acknowledge.Name="Continue" acknowledge.Text="Voltar ao lobby" acknowledge.Position=UDim2.new(0,16,1,-64) acknowledge.Size=UDim2.new(1,-32,0,48) acknowledge.Parent=overlay Theme.Button(acknowledge)
Nav:Connect(acknowledge,function() Bridge:Send("dismiss") end) Nav:SetBack(overlay,function() Bridge:Send("dismiss") end,acknowledge)
local reopen=Instance.new("TextButton") reopen.Name="OpenModes" reopen.Text="Menu principal" reopen.AnchorPoint=Vector2.new(0,1) reopen.Position=UDim2.new(0,20,1,-22) reopen.Size=UDim2.fromOffset(214,42) reopen.TextSize=15 reopen.Parent=gui Theme.Button(reopen)
local function homeMenu(focus)
 quickEntry=nil
 catalogOpen=true
 player:SetAttribute("LobbyMenuDismissed",false)
 browser:Push({"RootPane"})
 if focus then
  for _,button in homeButtons do
   if button.Name==focus then selectedHome=button browser.Panes.RootPane.InitialFocus=button selectHome(button) break end
  end
 end
 refresh()
end
-- A standalone control can be over bright snow, outside the Neo menu scrim.
local reopenBase=Instance.new("Frame")
reopenBase.Name="OpenModesBackdrop"
reopenBase:SetAttribute("ThemePreserve",true)
reopenBase:SetAttribute("CascadeDecoration",true)
reopenBase.AnchorPoint=reopen.AnchorPoint
reopenBase.Position=reopen.Position
reopenBase.Size=reopen.Size
reopenBase.BackgroundColor3=Color3.fromRGB(10,24,34)
reopenBase.BackgroundTransparency=.12
reopenBase.BorderSizePixel=0
homeCorner(reopenBase,10)
reopenBase.Parent=gui
reopen.ZIndex=reopenBase.ZIndex+1
Nav:Connect(reopen,function()homeMenu()end)
nova=require(script.Parent:WaitForChild('NovaHubView')).new({
 Home=function()browser:Push({'RootPane'})end,
 Stay=stay,Pending=function()return Bridge.Pending end,Error=function()return Bridge.LocalError end,
 Cancel=cancelEntry,Kit=kit,Play=enterMode,
})
refresh=function()
 local data=Bridge:Get() local mode=Scope:Get() local q=data and data.queue or {state="idle"}
 local open=mode=="hub" and catalogOpen and not player:GetAttribute("ClanMenuOpen") and not player:GetAttribute("SocialMenuOpen") and not player:GetAttribute("CareerMenuOpen") and not player:GetAttribute("ExperienceMenuOpen") and not player:GetAttribute("ProgressionMenuOpen") and not player:GetAttribute("LobbyMusicMenuOpen") and not player:GetAttribute("HUDLayoutEditing")
 if browser.Backdrop.Visible~=open then browser:SetOpen(open) end
 player:SetAttribute("LobbyBrowserOpen",open)
 local useNova=Theme.Style.IsNova()and not homeActive
 nova:Update(data)nova:SetOpen(open and useNova)
 gui.Enabled=not (open and useNova)
 if open and useNova then scrimGui.Enabled=false end
 reopen.Visible=mode=="hub" and not open and not player:GetAttribute("ClanMenuOpen") and not player:GetAttribute("SocialMenuOpen") and not player:GetAttribute("CareerMenuOpen") and not player:GetAttribute("ExperienceMenuOpen") and not player:GetAttribute("ProgressionMenuOpen") and not player:GetAttribute("LobbyMusicMenuOpen") and not player:GetAttribute("HUDLayoutEditing")
 reopenBase.Visible=reopen.Visible
 local attention=mode~="hub" and (q.state=="failed" or q.state=="entering" or q.state=="travelling" or data and data.error or Bridge.LocalError)
 overlay.Visible=attention and true or false message.Text=Bridge.LocalError or data and data.error or q.message or ""
 acknowledge.Visible=q.state~="entering" and q.state~="travelling"
 if not data then return end
 if q.state=="ready" and q.route=="local" and quickEntry and quickEntry.id==q.gameId and quickEntry.variant==q.variant and not Bridge.Pending then
  local intent=quickEntry
  task.defer(function()
   if quickEntry~=intent then return end
   quickEntry=nil
   local current=Bridge:Get().queue
   if current and current.state=="ready" and current.ticket==q.ticket and current.gameId==intent.id and current.variant==intent.variant then
    enterMode(intent.id,intent.variant=="practice")
   end
  end)
 elseif q.state=="failed" or Bridge.LocalError then quickEntry=nil end
 modeGrid:Update(data.catalog,q,Bridge.Pending)
 cancel.Visible=q.state=="ready" or q.state=="joining"
 progress.Text=Bridge.LocalError or data.error or (Bridge.Pending and "Preparando entrada…" or q.state~="idle" and q.message or "")
 progress.Visible=cancel.Visible or progress.Text~=""
 local y=progress.Visible and 100 or 52
 modesList.Position=UDim2.fromOffset(10,y)
 modesList.Size=UDim2.new(1,-20,1,-y-10)
end
Nav:SetBack(browser.Panel,function() if #browser.Stack>1 then browser:Push({"RootPane"}) else stay() end end,homeButtons[1])
Nav.MenuRequested:Connect(function(id)
 if id=="SocialBack" and Scope:IsHub() then homeMenu("Social")
 elseif id=="Hub" and Scope:IsHub() then nova:Modes()catalogOpen=true browser:Push({"RootPane","Modes"}) refresh()
 elseif id=="Resume" and Scope:IsHub() then stay() end
end)
Scope.Changed:Connect(function()
 local mode=Scope:Get()
 local returned=mode=="hub" and lastMode~="hub"
 lastMode=mode
 if returned then homeMenu() else refresh() end
end)
Bridge.Changed:Connect(refresh)
player:GetAttributeChangedSignal("ExperienceMenuOpen"):Connect(refresh)
player:GetAttributeChangedSignal("CareerMenuOpen"):Connect(refresh)
player:GetAttributeChangedSignal("SocialMenuOpen"):Connect(refresh)
player:GetAttributeChangedSignal("ClanMenuOpen"):Connect(refresh)
player:GetAttributeChangedSignal("ProgressionMenuOpen"):Connect(refresh)
player:GetAttributeChangedSignal("LobbyMusicMenuOpen"):Connect(refresh)
player:GetAttributeChangedSignal("HUDLayoutEditing"):Connect(refresh)
player:GetAttributeChangedSignal('SettingInterfaceStyle'):Connect(function()
 refresh()
 if not Theme.Style.IsNova() and browser.Backdrop.Visible then browser:Resize(false)task.defer(function()Nav:Focus(homeActive and homeButtons[1] or modeGrid:DefaultFocus())end)end
end)
browser:Push({"RootPane"}) refresh()
