-- Approved plan 8: vertical catalog, wide attachment list, separate preview/statistics.
local View={}
local Theme=require(script.Parent.MenuTheme)
local Style=Theme.Style
local Art=require(game.ReplicatedStorage.Crossgrounds.AttachmentArt)
local Icons=require(game.ReplicatedStorage.Crossgrounds.InterfaceIcons)
local Accent=require(script.Parent:WaitForChild('AccentTheme'))
local Career=require(script.Parent:WaitForChild('CareerClient'))
local Policy=require(game.ReplicatedStorage.Crossgrounds.CareerPolicy)
local Unlocks=require(game.ReplicatedStorage.Crossgrounds.UnlockCatalog)
local names={guard='Protetor',['ASSAULT RIFLES']='Fuzis de Assalto',['LIGHT MACHINE GUNS']='Metralhadoras',['MARKSMAN RIFLES']='Atirador',['SNIPER RIFLES']='Precisão',['SUBMACHINE GUNS']='Submetralhadoras',LEGACY='Clássicas',SPECIAL='Especiais',PISTOLS='Pistolas',SHOTGUNS='Escopetas',MELEE='Corpo a corpo',optic='Mira',muzzle='Boca',barrel='Cano',underbarrel='Acoplamento',magazine='Carregador',stock='Coronha',laser='Laser',fireControl='Disparo',ammunition='Munição',mount='Montagem',auxiliary='Auxiliares'}
local function object(class,name,parent)
 local o=Instance.new(class) o.Name=name o:SetAttribute('CascadeDecoration',true)
 if o:IsA('GuiObject') then o.BackgroundTransparency=1 o.BorderSizePixel=0 end o.Parent=parent return o
end
local function label(parent,name,value,size)
 local t=object('TextLabel',name,parent) t.Text=value t.TextSize=size t.Font=Enum.Font.GothamMedium t.TextColor3=Color3.fromRGB(232,244,248) t.TextWrapped=true t.TextXAlignment=Enum.TextXAlignment.Left return t
end
local function surface(o)
 o.BackgroundColor3=Color3.fromRGB(8,23,29) o.BackgroundTransparency=.06 Instance.new('UICorner',o).CornerRadius=UDim.new(0,12)
 local e=Instance.new('UIStroke',o) e.ApplyStrokeMode=Enum.ApplyStrokeMode.Border e.Color=Color3.fromRGB(95,135,151) e.Transparency=.55 return e
end
local function scrolling(holder,name,horizontal)
 local f=object('ScrollingFrame',name,holder) f.AutomaticCanvasSize=horizontal and Enum.AutomaticSize.X or Enum.AutomaticSize.Y f.CanvasSize=UDim2.new() f.ScrollBarThickness=4 f.ScrollBarImageColor3=Color3.fromRGB(65,220,229)
 local l=Instance.new('UIListLayout',f) l.Padding=UDim.new(0,8) l.SortOrder=Enum.SortOrder.LayoutOrder l.FillDirection=horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical return f
end
function View.new(parent,options)
 local self={} local nav=options.Navigation local player=options.Player local category=options.Category
 local rows={} local controls={} local connections={} local dead=false local width=1000 local reflow local currentId
 local accessories=options.Accessories local categoryButtons={} local toolButtons={}
 local previewOn=false local togglePreview local previewControl
 local root=object('Frame','ArsenalSelection',parent) root.Size=UDim2.fromScale(1,1) self.Root=root
 local left=object('Frame','Categories',root) surface(left) left.Visible=not accessories
 local center=object('Frame','Catalog',root) surface(center)
 local right=object('Frame','WeaponPanel',root) surface(right)
 local statsPanel=object('Frame','StatisticsPanel',root) surface(statsPanel)
 local heading=label(center,'Heading','',20) heading.Font=Enum.Font.GothamBold
 local detailName=label(right,'Name',options.WeaponName or '',22) detailName.Font=Enum.Font.GothamBold detailName.Position=UDim2.fromOffset(16,10) detailName.Size=UDim2.new(1,-32,0,44)
 local xpText=label(right,'WeaponXP','Carregando progresso da arma...',12)
 xpText.Position=UDim2.fromOffset(16,54) xpText.Size=UDim2.new(1,-32,0,22)
 local xpBack=object('Frame','WeaponXPBar',right) xpBack.BackgroundTransparency=0 xpBack.BackgroundColor3=Color3.fromRGB(30,52,62)
 xpBack.Position=UDim2.fromOffset(16,79) xpBack.Size=UDim2.new(1,-32,0,5) xpBack.ClipsDescendants=true
 local xpFill=object('Frame','Fill',xpBack) xpFill.BackgroundTransparency=0 xpFill.BackgroundColor3=Color3.fromRGB(65,220,229) xpFill.Size=UDim2.fromScale(0,1)
 local function progress(id)
  local profile=Career.Get() local canonical=id and Unlocks.Canonical(id)
  if profile and canonical then return Policy.WeaponProgress(profile.weapons[canonical]) end
 end
 local function refreshXP()
  local id=accessories and options.WeaponId or currentId
  local level,fraction,xp,required=progress(id)
  if not level then xpText.Text='Progresso da arma indisponível' xpFill.Size=UDim2.fromScale(0,1) return end
  xpFill.Size=UDim2.fromScale(fraction,1)
  xpText.Text=level>=55 and 'Nível 55 · MÁXIMO' or string.format('Nível %d · %d / %d XP',level,xp,required)
 end
 local context=label(left,'Context','CATEGORIAS',15) context.Position=UDim2.fromOffset(14,8) context.Size=UDim2.new(1,-28,0,32)
 local categories=scrolling(accessories and center or left,'Slots',accessories)
 local items=scrolling(center,'Items')
 local description=scrolling(statsPanel,'DescriptionScroll')
 local detailText=label(description,'Description','',13) detailText.TextYAlignment=Enum.TextYAlignment.Top detailText.Size=UDim2.new(1,-8,0,0) detailText.AutomaticSize=Enum.AutomaticSize.Y
 local statsTitle=label(statsPanel,'Selection','ATRIBUTOS EFETIVOS',18) statsTitle.Font=Enum.Font.GothamBold statsTitle.Position=UDim2.fromOffset(14,8) statsTitle.Size=UDim2.new(1,-28,0,40)
 local statsList=scrolling(statsPanel,'Attributes') local statRows={}
 for i,v in {{'damage','Dano',''},{'rpm','Cadência',' RPM'},{'spreadDegrees','Dispersão','°',-1},{'controlRollDegrees','Recuo lateral','°',-1},{'recoilPush','Coice',' studs',-1},{'movementMultiplier','Mobilidade','×'},{'range','Alcance',' studs'},{'capacity','Capacidade',''},{'reloadSeconds','Tempo de recarga',' s',-1},{'adsMultiplier','Velocidade de mira','×'},{'adsMotionMultiplier','Balanço ao mirar','×',-1}} do
  local row=object('Frame',v[1],statsList) row.LayoutOrder=i row.Size=UDim2.new(1,-4,0,25)
  local text=label(row,'Value','',13) text.Size=UDim2.new(1,-48,1,0)
  text.TextWrapped=false text.TextTruncate=Enum.TextTruncate.AtEnd
  local change=label(row,'Change','',16)
  local result=label(row,'Result','',16)
  for _,field in {change,result} do
   field.TextWrapped=false field.TextTruncate=Enum.TextTruncate.AtEnd
   field.TextXAlignment=Enum.TextXAlignment.Right
  end
  local arrows=object('Frame','Delta',row) arrows.Position=UDim2.new(1,-38,0,0) arrows.Size=UDim2.new(0,36,1,0)
  for j=1,3 do
   local mark=object('Frame','Mark'..j,arrows)
   mark.Size=UDim2.fromOffset(10,18) mark.AnchorPoint=Vector2.new(.5,.5)
   mark.Position=UDim2.new(0,30-(j-1)*11,.5,0) mark.Visible=false
   for _,sign in {-1,1} do
    local stroke=object('Frame','Stroke',mark) stroke.BackgroundTransparency=0
    stroke.AnchorPoint=Vector2.new(.5,.5) stroke.Size=UDim2.fromOffset(2,10)
    stroke.Position=UDim2.new(.5,0,.5,sign*4) stroke.Rotation=sign*31
   end
  end
  statRows[v[1]]={index=i,frame=row,text=text,result=result,changeLabel=change,arrows=arrows,title=v[2],suffix=v[3],direction=v[4] or 1}
 end
 local tools=scrolling(root,'Utilities',true)
 local footer=label(root,'Information','',13) footer.TextColor3=Color3.fromRGB(179,210,222)
 local function scale() return math.clamp(player and player:GetAttribute('SettingFontScale') or 1,.8,1.6) end
 local function button(holder,name,title,subtitle,callback,entry)
  local b=object('TextButton',name,holder) b:SetAttribute('ArsenalFocus',true) b.Text='' b.AutoButtonColor=false b.Selectable=true local edge=surface(b)
  local t=label(b,'Name',title,16) t.Font=Enum.Font.GothamBold local sub=label(b,'Status',subtitle or '',12) sub.TextColor3=Color3.fromRGB(168,201,214)
  local icon=label(b,'Icon',entry and entry.id=='none' and not accessories and '—' or '',24) icon.TextXAlignment=Enum.TextXAlignment.Center
  if entry and not accessories then
   -- Small vector silhouettes avoid unsupported glyphs and extra viewport models.
   local function shape(x,y,w,h)
    local p=object('Frame','Silhouette',icon) p.BackgroundTransparency=0 p.BackgroundColor3=Color3.fromRGB(168,201,214) p.Position=UDim2.new(0,x,.5,y) p.Size=UDim2.fromOffset(w,h)
   end
   if category=='PISTOLS' then shape(4,-6,25,5) shape(20,-2,7,13)
   else shape(1,-3,12,8) shape(12,-5,14,6) shape(24,-4,11,3) shape(17,0,5,9) end
  end
  local thumbnail local statusMark local lock local cardXP
  if entry and not accessories then
   local track=object('Frame','WeaponXPBar',b) track.BackgroundTransparency=0 track.BackgroundColor3=Color3.fromRGB(32,53,64)
   track.Position=UDim2.new(0,46,1,-5) track.Size=UDim2.new(1,-62,0,2)
   cardXP=object('Frame','Fill',track) cardXP.BackgroundTransparency=0 cardXP.BackgroundColor3=Color3.fromRGB(65,220,229)
  end
  if entry and accessories then
   thumbnail=object('ImageLabel','AttachmentArt',b) Art.Apply(thumbnail,entry.id)
   local badge=entry.id:match("_mag_(%d+)$") or ({ak_47_stock="AK",fal_stock="FAL",scar_h_stock="SCAR",oden_mag_15="15",oden_mag_30="30",as_val_mag_15="15",as_val_mag_30="30",oden_guard="−28%",oden_long="+15%"})[entry.id]
   if badge then
    thumbnail.Image=""
    local tag=label(thumbnail,'Variant',badge,15)
    tag.TextXAlignment=Enum.TextXAlignment.Center tag.Size=UDim2.fromScale(1,1)
    tag.TextColor3=Color3.fromRGB(102,223,226)
   end
   statusMark=object('Frame','EquippedMark',b) statusMark.BackgroundColor3=Color3.fromRGB(40,230,235) statusMark.BackgroundTransparency=0 statusMark.Size=UDim2.fromOffset(6,6) statusMark.Position=UDim2.new(1,-14,.5,-3) Instance.new('UICorner',statusMark).CornerRadius=UDim.new(1,0)
   b:SetAttribute('ArsenalItemStatus',entry.status)
   lock=Icons.Image(b,'lock-keyhole',16,Color3.fromRGB(184,199,209)) or label(b,'Locked','🔒',14)
   lock.Name='Locked' lock.Position=UDim2.new(1,-25,.5,-8) lock.Size=UDim2.fromOffset(16,16)
  end
  local diamond=object('Frame','FocusDiamond',b) diamond.Rotation=45 diamond.BackgroundColor3=Color3.fromRGB(226,252,255) diamond.Size=UDim2.fromOffset(7,7) diamond.Position=UDim2.new(0,5,.5,-3) diamond.Visible=false
  nav:Connect(b,callback) nav:SetActions(b,{custom=entry and not accessories and options.Custom and function() options.Custom(entry) end or nil,reset=accessories and function()togglePreview()end or nil})
  if accessories then b:SetAttribute('MenuResetLabel','Alternar zoom')end
  local r={Button=b,Edge=edge,Name=t,Status=sub,Icon=icon,Diamond=diamond,Entry=entry,Art=thumbnail,Mark=statusMark,Lock=lock,XP=cardXP} table.insert(controls,r) return r
 end
 local function inspect(entry)
  if currentId==entry.id then return end currentId=entry.id
  if not accessories then detailName.Text=entry.name end
  statsTitle.Text=accessories and entry.name or 'ATRIBUTOS EFETIVOS' detailText.Text=entry.description or '' options.Inspect(entry) refreshXP()
 end
 local function paint(focus)
  local contrast=player and player:GetAttribute('SettingHighContrast')
  for _,r in controls do if r.Button.Parent then
   local on=focus==r.Button local selected=r.Category==category or r.Entry and r.Entry.equipped
   r.Diamond.Visible=on r.Edge.Color=on and Color3.fromRGB(226,252,255) or selected and Color3.fromRGB(40,230,235) or Color3.fromRGB(106,148,162)
   r.Edge.Thickness=on and 2 or 1 r.Edge.Transparency=on and 0 or selected and .15 or contrast and .25 or .65
   r.Button.BackgroundTransparency=Style.Id()==1 and not on and not selected and 1 or Style.Id()>0 and .28 or .06
   if Style.IsNova()then r.Button.BackgroundTransparency=contrast and 0 or(on or selected)and .45 or 1 if not on and not selected then r.Edge.Transparency=1 end end
   if not on and not selected and not contrast then r.Edge.Transparency=1 r.Button.BackgroundTransparency=r.Entry and .62 or 1 end
   r.Button.BackgroundColor3=on and Color3.fromRGB(14,63,72) or selected and Color3.fromRGB(13,46,54) or Color3.fromRGB(15,35,43)
   if r.Art then r.Art.ImageTransparency=r.Entry.available==false and .25 or 0 r.Mark.Visible=r.Entry.equipped==true r.Button:SetAttribute('ArsenalItemStatus',r.Entry.status) end
   if r.Lock then
    r.Lock.Visible=r.Entry.available==false
    if r.Lock.Visible then r.Button.BackgroundTransparency=.04 r.Button.BackgroundColor3=Color3.fromRGB(8,17,23) end
   end
   if r.XP then local level,fraction=progress(r.Entry.id) r.XP.Parent.Visible=level~=nil and (fraction or 0)>0 r.XP.Size=UDim2.fromScale(fraction or 0,1) end
   if r.Entry then r.Status.TextColor3=r.Entry.equipped and Color3.fromRGB(91,234,199) or r.Entry.available==false and Color3.fromRGB(160,176,184) or Color3.fromRGB(168,201,214) end
  end end
 end
 local function renderItems()
  local oldFocus=nav:GetFocus() local wanted
  for _,r in rows do if r.Button==oldFocus then wanted=r.Entry.id end r.Button:Destroy() end rows={} currentId=nil
  local live={} for _,r in controls do if r.Button.Parent then table.insert(live,r) end end controls=live
  heading.Text=names[category] or category or 'ARMAS'
  local entries=options.Entries(category)
  if Style.Id()>0 then
   local ordered={}for i,e in entries do ordered[i]={entry=e,order=i}end
   table.sort(ordered,function(a,b)
    if (a.entry.available~=false)~=(b.entry.available~=false)then return a.entry.available~=false end return a.order<b.order
   end)
   entries={}for _,v in ordered do table.insert(entries,v.entry)end
  end
  for i,entry in entries do
   local r
   r=button(items,'Item_'..entry.id,entry.name,entry.status,function() inspect(r.Entry) options.Select(r.Entry) end,entry)
   r.Button.LayoutOrder=i table.insert(rows,r)
  end
  for i,r in rows do
   r.Button.NextSelectionUp=rows[i-1] and rows[i-1].Button or categoryButtons[category]
   r.Button.NextSelectionDown=rows[i+1] and rows[i+1].Button or toolButtons[1]
  end
  for _,b in categoryButtons do b.NextSelectionDown=rows[1] and rows[1].Button end
  local initial=rows[1] for _,r in rows do if r.Entry.id==wanted or not wanted and r.Entry.equipped then initial=r end end
  if initial then inspect(initial.Entry) end items.CanvasPosition=Vector2.zero
  if reflow then reflow() end if wanted and initial then nav:Focus(initial.Button) end paint(nav:GetFocus())
 end
 for i,key in options.Categories do
  local r=button(categories,'Category_'..key,names[key] or key,'',function() category=key renderItems() end) r.Category=key r.Button.LayoutOrder=i categoryButtons[key]=r.Button
 end
 local expanded=false
 local function summarize()
  local ordered={}
  for _,row in statRows do table.insert(ordered,row) end
  table.sort(ordered,function(a,b)
   if not expanded and (a.change or 0)~=(b.change or 0) then return (a.change or 0)>(b.change or 0) end
   return a.index<b.index
  end)
  local aChanged=(ordered[1].change or 0)>=.005
  for index,row in ordered do
   row.frame.Visible=expanded or (aChanged and row.change>=.005 or not aChanged and index<=3)
   row.frame.LayoutOrder=index
  end
  statsList.CanvasPosition=Vector2.zero
 end
 local toggle
 toggle=button(tools,'AllStats','Ver atributos','',function()
  expanded=not expanded
  toggle.Name.Text=expanded and 'Resumo' or 'Ver atributos'
  summarize()
  if reflow then reflow() end
 end)
 toggle.Button.LayoutOrder=-1
 table.insert(toolButtons,toggle.Button)
 if options.ChangeWeapon then table.insert(toolButtons,button(tools,'ChangeWeapon','↔  Trocar arma','',options.ChangeWeapon).Button) end
 for i,t in options.Tools or {} do local b=button(tools,'Tool'..i,t[1],'',t[3]).Button b.LayoutOrder=i table.insert(toolButtons,b) end
 function self:Refresh()
  refreshXP()
  -- Acknowledgments update rows in place: focus, slot and scroll survive.
  local entries={} for _,e in options.Entries(category) do entries[e.id]=e end
  for _,r in rows do local e=entries[r.Entry.id] if e then r.Entry=e r.Name.Text=e.name r.Status.Text=e.status if e.id==currentId then detailText.Text=e.description or '' end end end paint(nav:GetFocus())
 end
 function self:SetStatistics(value,baseline)
  for key,row in statRows do
   local v=value and value[key] local base=baseline and baseline[key]
   local function fmt(n) return (string.format(n%1==0 and '%.0f' or '%.2f',n):gsub('%.',',')) end
   row.text.Text=row.title
   row.result.Text=typeof(v)=='number' and fmt(v)..row.suffix or '—'
   row.changeLabel.Text=''
   local delta=type(v)=='number' and type(base)=='number' and math.abs(base)>1e-6 and (v-base)/math.abs(base)*row.direction or 0
   local magnitude=math.round(math.abs(delta)*1000)/1000
   row.change=magnitude
   local count=magnitude<.005 and 0 or magnitude<.10 and 1 or magnitude<.25 and 2 or 3
   local color=delta>0 and Color3.fromRGB(101,232,177) or Color3.fromRGB(255,143,136)
   if count>0 then
    local percent=delta*row.direction*100
    local change=string.format("%+.1f%%",percent):gsub("%.0%%","%%"):gsub("%.",",")
    row.changeLabel.Text=change row.changeLabel.TextColor3=color
   end
   row.frame:SetAttribute("Impact",count)
   for j=1,3 do
    local mark=row.arrows["Mark"..j] mark.Visible=j<=count mark.Rotation=delta>0 and 0 or 180
    for _,stroke in mark:GetChildren() do stroke.BackgroundColor3=color end
   end
  end
  summarize()
 end
 function self:ChooseSlot(key)
  if not categoryButtons[key] then return end
  category=key renderItems()
  local target=self:DefaultFocus()
  if target then nav:Focus(target) end
 end
 function self:Cycle(step)
  if #options.Categories==0 then return end local i=table.find(options.Categories,category) or 1 category=options.Categories[(i-1+step)%#options.Categories+1] renderItems() if rows[1] then nav:Focus(rows[1].Button) end
 end
 table.insert(connections,nav.FocusChanged:Connect(function(focus) if dead then return end for _,r in rows do if r.Button==focus then inspect(r.Entry) break end end paint(focus) end))
 table.insert(connections,Career.Changed:Connect(function()
  local scroll=items.CanvasPosition
  renderItems()
  items.CanvasPosition=scroll
  refreshXP()
 end))
 reflow=function()
  local s=scale() local top=options.Top and options.Top() or 64
  for _,r in controls do nav:SetActions(r.Button,{custom=r.Entry and not accessories and options.Custom and function()options.Custom(r.Entry)end or nil,reset=accessories and function()togglePreview()end or nil})end
  local wide=width>=670
  local showPreview=true
  local strip=math.ceil(44*s)
  local cy=top+strip+8
  local height=math.clamp((options.Height and options.Height() or 530)-strip-52*s,166,960)
  local split=wide and showPreview and width>=930*math.min(s,1.35)
  local dock=split and height>=410*s
  local cw=wide and math.floor(width*(dock and .34 or .40)) or width
  local rx=wide and cw+28 or 0 local rw=width-rx
  local comparison=dock and math.floor(math.clamp(height*.39,222*s,300*s)) or 0
  local listHeight=dock and math.min(height-comparison-16,math.max(80,#rows*(52*s+5)+8)) or height
  local ry=wide and cy or cy+height+10
  local toggleWidth=accessories and math.ceil(166*s) or 0
  left.Visible=false heading.Visible=false footer.Visible=false
  categories.Parent=root categories.AutomaticCanvasSize=Enum.AutomaticSize.X
  categories.UIListLayout.FillDirection=Enum.FillDirection.Horizontal
  categories.Position=UDim2.fromOffset(0,top) categories.Size=UDim2.new(1,-toggleWidth,0,strip)
  for _,panel in {center,right,statsPanel} do
   panel.BackgroundTransparency=1 panel.UIStroke.Transparency=1
  end
  center.Position=UDim2.fromOffset(0,cy) center.Size=UDim2.fromOffset(cw,listHeight)
  items.Position=UDim2.fromOffset(4,3) items.Size=UDim2.new(1,-8,1,-6)
  items.UIListLayout.Padding=UDim.new(0,5)
  local header=math.ceil(42*s)
  local ph=dock and height-header or showPreview and math.max(138,height-header-156*s) or 0
  right.Position=UDim2.fromOffset(rx,ry) right.Size=UDim2.fromOffset(rw,header+ph)
  detailName.Position=UDim2.fromOffset(6,0) detailName.Size=UDim2.new(.53,-8,0,header-6)
  detailName.TextSize=22 xpText.TextSize=15 detailName.TextWrapped=false detailName.TextTruncate=Enum.TextTruncate.AtEnd
  xpText.Position=UDim2.fromScale(.53,0) xpText.Size=UDim2.new(.47,-6,0,header-6)
  xpText.TextXAlignment=Enum.TextXAlignment.Right
  xpBack.Position=UDim2.fromOffset(6,header-5) xpBack.Size=UDim2.new(1,-12,0,3)
  self.PreviewPosition=right.Position+UDim2.fromOffset(0,header)
  self.PreviewSize=UDim2.fromOffset(rw,ph)
  local sy=dock and cy+listHeight+16 or ry+header+ph
  local sh=dock and (expanded and height-listHeight-16 or math.min(height-listHeight-16,242*s)) or math.max(206*s,height-header-ph)
  statsPanel.Position=UDim2.fromOffset(dock and 0 or rx,sy) statsPanel.Size=UDim2.fromOffset(dock and cw or rw,sh)
  statsPanel.BackgroundTransparency=.48 statsPanel.BackgroundColor3=Color3.fromRGB(10,26,32)
  statsTitle.Position=UDim2.fromOffset(16,6) statsTitle.Size=UDim2.new(1,-32,0,30*s) statsTitle.TextSize=18 detailText.TextSize=15
  description.Position=UDim2.fromOffset(16,34*s) description.Size=UDim2.new(1,-32,0,40*s)
  statsList.Position=UDim2.fromOffset(16,78*s) statsList.Size=UDim2.new(1,-32,1,-82*s)
  statsList.UIListLayout.Padding=UDim.new(0,2)
  for _,row in statRows do
   local compact=(dock and cw or rw)<440*s
   row.frame.Size=UDim2.new(1,-6,0,(compact and 44 or 30)*s)
   row.text.TextSize=16
   row.text.Size=compact and UDim2.new(1,-40,.5,0) or UDim2.new(.47,-4,1,0)
   row.changeLabel.Position=compact and UDim2.fromScale(0,.5) or UDim2.fromScale(.47,0)
   row.changeLabel.Size=compact and UDim2.fromScale(.38,.5) or UDim2.fromScale(.20,1)
   row.changeLabel.TextXAlignment=compact and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
   row.result.Position=compact and UDim2.fromScale(.38,.5) or UDim2.fromScale(.67,0)
   row.result.Size=compact and UDim2.new(.62,-46,.5,0) or UDim2.new(.33,-48,1,0)
  end
  for _,r in controls do
   local tab=r.Category or table.find(toolButtons,r.Button)
   local inset=r.Art and 78*s or r.Entry and 46 or 14
   r.Button.Size=tab and UDim2.fromOffset(math.clamp(#r.Name.Text*10+36,104,314)*s,strip-6) or UDim2.new(1,-8,0,52*s)
   r.Icon.Position=UDim2.fromOffset(8,0) r.Icon.Size=UDim2.new(0,34,1,0)
   local sub=r.Entry and not r.Art and r.Status.Text~=''
   r.Name.TextWrapped=false r.Name.TextTruncate=Enum.TextTruncate.AtEnd
   r.Name.Position=UDim2.fromOffset(inset,sub and 3*s or 0)
   r.Name.Size=UDim2.new(1,-inset-(tab and 10 or 28),sub and 0 or 1,sub and 25*s or 0)
   r.Name.TextSize=tab and 16 or 17
   r.Status.Visible=sub==true r.Status.Position=UDim2.fromOffset(inset,25*s)
   r.Status.Size=UDim2.new(1,-inset-18,0,20*s) r.Status.TextWrapped=false r.Status.TextTruncate=Enum.TextTruncate.AtEnd
   if r.Art then r.Art.Position=UDim2.fromOffset(10*s,7*s) r.Art.Size=UDim2.fromOffset(60*s,38*s) end
  end
  if previewControl then
   previewControl.Button.Visible=toggleWidth>0 previewControl.Button.Position=UDim2.new(1,-toggleWidth,0,top)
   previewControl.Button.Size=UDim2.fromOffset(toggleWidth,strip-6)
   previewControl.Name.Text=previewOn and 'Ver acessório' or 'Ver arma inteira'
   previewControl.Name.Size=UDim2.fromScale(1,1) previewControl.Name.Position=UDim2.new()
   previewControl.Name.TextXAlignment=Enum.TextXAlignment.Center previewControl.Name.TextSize=16
  end
  local bottom=math.max(cy+height,sy+sh)
  statsTitle.TextWrapped=false statsTitle.TextTruncate=Enum.TextTruncate.AtEnd
  tools.Position=UDim2.fromOffset(0,bottom+8) tools.Size=UDim2.new(1,0,0,strip)
  self.TotalHeight=bottom+strip+12 paint(nav:GetFocus())
 end
 function self:Layout(value) width=value reflow() return self.TotalHeight end
 togglePreview=function()previewOn=not previewOn reflow()if options.PreviewChanged then options.PreviewChanged(previewOn)end end
 if accessories then previewControl=button(root,'TogglePreview','Mostrar prévia','',function()togglePreview()end)end
 function self:PreviewVisible() return true end
 function self:DefaultFocus() for _,r in rows do if r.Entry.equipped then return r.Button end end return rows[1] and rows[1].Button or categoryButtons[category] end
 function self:Destroy() if dead then return end dead=true for _,c in connections do c:Disconnect() end root:Destroy() end
 root.Destroying:Connect(function() dead=true for _,c in connections do c:Disconnect() end end)
 if player then for _,a in {'SettingFontScale','SettingHighContrast','SettingInterfaceStyle'} do table.insert(connections,player:GetAttributeChangedSignal(a):Connect(function() reflow() paint(nav:GetFocus()) if options.LayoutChanged then options.LayoutChanged() end end)) end end
 renderItems() reflow() return self
end
return View
