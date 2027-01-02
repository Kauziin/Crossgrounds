local Catalog=require(game.ReplicatedStorage.Crossgrounds.IdentityCatalog)
local Policy=require(game.ReplicatedStorage.Crossgrounds.CareerPolicy)
local Identity=require(script.Parent:WaitForChild("PlayerIdentityView"))
local Theme=require(script.Parent:WaitForChild("MenuTheme"))
local Nav=require(script.Parent:WaitForChild("MenuNavigation"))
local View={}
local sections={{"card","cards","Cartão"},{"frame","frames","Moldura"},{"title","titles","Título"},{"emblem","emblems","Emblema"},{"rankStyle","rankStyles","Insígnia"}}

function View.Attach(browser,options)
 local pane=browser.Panes.Identity
 pane.FullPage=true
 local host=Instance.new("Frame")
 host.Name="ProfileStudio"
 host.BackgroundColor3=Color3.fromRGB(15,27,38)
 host.BorderSizePixel=0
 host:SetAttribute("CascadeDecoration",true)
 Instance.new("UICorner",host).CornerRadius=UDim.new(0,12)
 host.Size=UDim2.new(1,-4,0,480)
 host.Parent=pane.List
 local pad=Instance.new("UIPadding",host)
 pad.PaddingLeft=UDim.new(0,12) pad.PaddingRight=UDim.new(0,12)
 pad.PaddingTop=UDim.new(0,12)
 local preview=Identity.new(host)
 preview.Frame:SetAttribute("ThemePreserve",true)
 local tabs=Instance.new("Frame")
 tabs.Name="Sections"
 tabs.BackgroundTransparency=1
 tabs.Position=UDim2.fromOffset(0,140)
 tabs.Size=UDim2.new(1,0,0,96)
 tabs.Parent=host
 local choices=Instance.new("Frame")
 choices.Name="Choices"
 choices.BackgroundTransparency=1
 choices.Position=UDim2.fromOffset(0,248)
 choices.Size=UDim2.new(1,0,0,100)
 choices.Parent=host
 local layout=Instance.new("UIGridLayout")
 layout.CellPadding=UDim2.fromOffset(8,8)
 layout.SortOrder=Enum.SortOrder.LayoutOrder
 layout.Parent=choices
 local detail=Theme.Text(host,"Selection","",44,14)
 local apply=Instance.new("TextButton")
 apply.Name="Apply"
 apply.Text="Aplicar ao perfil"
 apply.TextSize=16
 apply.Size=UDim2.fromOffset(220,48)
 apply.Parent=host
 Theme.Button(apply)
 local status=Theme.Text(host,"SaveStatus","Escolha uma categoria para experimentar.",42,13)
 local selectedSection=1
 local selected
 local rows={}
 local sectionButtons={}
 local paint
 local function resize()
  local width=host.AbsoluteSize.X
  local columns=width>=720 and 3 or width>=420 and 2 or 1
  layout.CellSize=UDim2.new(1/columns,-8,0,62)
  local wide=width>=840
  local fs=game.Players.LocalPlayer:GetAttribute("SettingFontScale") or 1
  local cell=math.ceil(math.max(68,58*fs))
  columns=wide and (width>=1350 and fs<=1.2 and 3 or 2) or math.max(1,math.min(2,math.floor(width/(240*fs))))
  local rowsCount=math.ceil((host:GetAttribute("ChoiceCount") or 0)/columns)
  local height=rowsCount*(cell+8)
  preview.Frame.Size=UDim2.new(wide and .38 or 1,-8,0,126)
  tabs.Size=UDim2.new(wide and .38 or 1,0,0,96)
  choices.Position=wide and UDim2.new(.42,0,0,0) or UDim2.fromOffset(0,248)
  choices.Size=UDim2.new(wide and .58 or 1,0,0,height)
  layout.CellSize=UDim2.new(1/columns,-8,0,cell)
  local contentEnd=wide and 244 or 248+height
  detail.Size=UDim2.new(wide and .38 or 1,-8,0,62)
  status.Size=UDim2.new(wide and .38 or 1,-8,0,58)
  apply.Size=UDim2.new(wide and .38 or 1,-8,0,48)
  detail.Position=UDim2.fromOffset(0,contentEnd+8)
  apply.Position=UDim2.fromOffset(0,contentEnd+76)
  status.Position=UDim2.fromOffset(0,contentEnd+132)
  host.Size=UDim2.new(1,-4,0,math.max(height,contentEnd+190)+24)
  for index,button in sectionButtons do
   local col=(index-1)%3
   local row=math.floor((index-1)/3)
   button.Position=UDim2.new(col/3,0,0,row*48)
   button.Size=UDim2.new(1/3,-8,0,44)
  end
 end
 local function allowed(state,section,id)
  if section[1]=="rankStyle" then return state.phase=="mastery" or state.phase=="legend" end
  return state.cosmetics[section[2]][id]==true
 end
 local function previewSelection()
  local state=options.Get()
  if not state then return end
  local section=sections[selectedSection]
  local public=Policy.Public(state,game.Players.LocalPlayer.UserId,game.Players.LocalPlayer.DisplayName)
  if section[1]=="rankStyle" then public.rankStyle=selected public.phase="mastery"
  else public.identity[section[1]]=selected end
  if section[1]=="frame" then public.frameLayers=nil end
  preview:Render(public)
  local item=Catalog[section[2]][selected]
  local equipped=section[1]=="rankStyle" and state.rankStyle or state.identity[section[1]]
  local available=allowed(state,section,selected)
  detail.Text=item.name.." · "..(selected==equipped and "Equipado" or available and "Prévia" or "Ainda não conquistado")
  if section[1]=="rankStyle" and not available then detail.Text=item.name.." · Disponível na Maestria" end
  if not available then
   local goals={prestige="Alcance o Prestígio 1",legend="Entre na Lenda",mastery="Entre na Maestria",clan="Clã nível 3 e 1.000 XP de contribuição",hunter="100 eliminações",objective="10 capturas"}
   status.Text=section[1]=="rankStyle" and "Alcance a Maestria." or goals[selected] or "Ainda não conquistado."
  else status.Text="Escolha um item para ver a prévia." end
  apply.Active=available and selected~=equipped
  apply.Text=selected==equipped and "Equipado" or available and "Aplicar ao perfil" or "Bloqueado"
  apply:SetAttribute("MenuSelected",apply.Active)
  for id,button in rows do button:SetAttribute("MenuSelected",id==selected) end
 end
 paint=function()
  for _,button in rows do button:Destroy() end
  table.clear(rows)
  local state=options.Get()
  if not state then return end
  local section=sections[selectedSection]
  selected=section[1]=="rankStyle" and state.rankStyle or state.identity[section[1]]
  local ids={}
  for id in Catalog[section[2]] do table.insert(ids,id) end
  table.sort(ids,function(a,b)
   local aa,bb=allowed(state,section,a),allowed(state,section,b)
   if aa~=bb then return aa end
   return Catalog[section[2]][a].name<Catalog[section[2]][b].name
  end)
  for index,id in ids do
   local item=Catalog[section[2]][id]
   local button=Instance.new("TextButton")
   button.Name="Cosmetic_"..id
   button.LayoutOrder=index
   button.Text=item.name..(allowed(state,section,id) and "" or "  ·  Bloqueado")
   button.TextWrapped=true
   button.TextSize=15
   button.Parent=choices
   Theme.Button(button)
   Nav:Connect(button,function() selected=id previewSelection() end)
   if section[1]=="emblem" or section[1]=="rankStyle" then
    local icon=require(game.ReplicatedStorage.Crossgrounds.InterfaceIcons).Image(button,Identity.Icon(id),24,item.color and Color3.fromRGB(table.unpack(item.color)) or Theme.Colors.Text)
    if icon then
     local pad=Instance.new("UIPadding",button)
     pad.PaddingLeft=UDim.new(0,44)
     icon.Position=UDim2.fromOffset(-34,19)
    end
   elseif section[1]=="card" then
    local swatch=Instance.new("Frame")
    swatch.Name="CardSample"
    swatch:SetAttribute("ThemePreserve",true)
    swatch.BorderSizePixel=0
    swatch.Position=UDim2.fromOffset(-56,10)
    swatch.Size=UDim2.fromOffset(48,42)
    swatch.BackgroundColor3=Color3.new(1,1,1)
    swatch.Parent=button
    Instance.new("UICorner",swatch).CornerRadius=UDim.new(0,6)
    Identity.paintCard(Instance.new("UIGradient",swatch),item)
    local padding=Instance.new("UIPadding",button)
    padding.PaddingLeft=UDim.new(0,64)
    padding.PaddingRight=UDim.new(0,6)
   elseif section[1]=="frame" then
    local sample=Instance.new("Frame")
    sample.Name="FrameSample"
    sample.BackgroundTransparency=1
    sample.Size=UDim2.fromOffset(28,28)
    sample.Position=UDim2.fromOffset(-36,17)
    sample.Parent=button
    require(script.Parent.ProfileFrameView).Render(sample,{identity={frame=id}})
    local padding=Instance.new("UIPadding",button)
    padding.PaddingLeft=UDim.new(0,44)
   end
   rows[id]=button
  end
  -- Dictionary rows are counted explicitly for responsive layout.
  local count=0 for _ in rows do count+=1 end
  host:SetAttribute("ChoiceCount",count)
  for index,button in sectionButtons do button:SetAttribute("MenuSelected",index==selectedSection) end
  previewSelection()
  resize()
 end
 for index,section in sections do
  local button=Instance.new("TextButton")
  button.Name=section[1]
  button.Text=section[3]
  button.TextSize=16
  button.Parent=tabs
  Theme.Button(button)
  Nav:Connect(button,function() selectedSection=index paint() end)
  sectionButtons[index]=button
  if index==1 then pane.InitialFocus=button end
 end
 Nav:Connect(apply,function()
  local state=options.Get()
  local section=sections[selectedSection]
  if not state or not allowed(state,section,selected) then return end
  local ok=options.Save(section[1],selected)
  status.Text=ok and "Perfil atualizado." or "Não foi possível aplicar. Tente novamente."
  if ok then options.Refresh() end
 end)
 host:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
 pane.Frame:GetPropertyChangedSignal("Visible"):Connect(function() if pane.Frame.Visible then paint() end end)
 return {Refresh=paint}
end
return View
