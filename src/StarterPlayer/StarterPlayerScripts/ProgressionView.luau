-- Dedicated progression presentation. Data and requests stay in ProgressionPanel.
local V={}
local Nav=require(script.Parent:WaitForChild("MenuNavigation"))
local Theme=require(script.Parent:WaitForChild("MenuTheme"))
local player=game.Players.LocalPlayer
local Style=Theme.Style
V.C={Surface=Color3.fromRGB(7,15,19),Card=Color3.fromRGB(22,31,36),Accent=Color3.fromRGB(0,231,233),Text=Color3.fromRGB(242,247,249),Muted=Color3.fromRGB(174,192,199),Edge=Color3.fromRGB(74,96,103),Peer=Color3.fromRGB(216,227,250)}
local C=V.C
local function make(class,parent,name)
 local o=Instance.new(class) o.Name=name or class
 if o:IsA("GuiObject") then o:SetAttribute("SettingsStyled",true) o.BorderSizePixel=0 end
 o.Parent=parent return o
end
function V.Round(o,r) local c=make("UICorner",o) c.CornerRadius=UDim.new(0,r or 12) return c end
function V.Edge(o,color,thickness)
 local s=o:FindFirstChild("Edge") or make("UIStroke",o,"Edge") s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Color=color or C.Edge s.Thickness=thickness or 1 s.Transparency=.3 return s
end
function V.Box(parent,name,height)
 local f=make("Frame",parent,name) f.Size=UDim2.new(1,0,0,height) f.BackgroundColor3=C.Card f.BackgroundTransparency=.12 V.Round(f) V.Edge(f) if name~="Navigation"and name~="Content"then Style.Surface(f,"inner")end return f
end
function V.Text(parent,name,value,x,y,w,h,size,color)
 local t=make("TextLabel",parent,name) t.BackgroundTransparency=1 t.Text=value t.Position=UDim2.fromOffset(x,y) t.Size=UDim2.fromOffset(w,h)
 t.Font=Enum.Font.GothamMedium t.TextSize=size or 16 t.TextColor3=color or C.Text t.TextXAlignment=Enum.TextXAlignment.Left t.TextWrapped=true return t
end
function V.Area(parent,name,order,gap)
 local f=make("Frame",parent,name) f.Size=UDim2.new(1,-4,0,0) f.AutomaticSize=Enum.AutomaticSize.Y f.BackgroundTransparency=1 f.LayoutOrder=order or 0
 local l=make("UIListLayout",f) l.Padding=UDim.new(0,gap or 12) l.SortOrder=Enum.SortOrder.LayoutOrder return f
end
function V.Clear(f) for _,v in f:GetChildren() do if v:IsA("GuiObject") then v:Destroy() end end end
function V.Button(parent,name,value,callback)
 local b=make("TextButton",parent,name) b.Text=value b.Font=Enum.Font.GothamMedium b.TextColor3=C.Text b.TextSize=15 b.TextWrapped=true b.AutoButtonColor=false b.BackgroundColor3=C.Card b.BackgroundTransparency=.08
 V.Round(b,12) local edge=V.Edge(b)
 b.MouseEnter:Connect(function() edge.Color=C.Accent end) b.MouseLeave:Connect(function() if b:GetAttribute("Selected")~=true then edge.Color=C.Edge end end)
 if callback then Nav:Connect(b,callback) end return b
end
function V.Select(b,on)
 b:SetAttribute("Selected",on)
 b.BackgroundTransparency=on and .08 or Style.Id()==1 and 1 or Style.Id()==2 and .3 or .08
 b.BackgroundColor3=on and Color3.fromRGB(15,48,54) or C.Card
 local edge=b:FindFirstChild("Edge") if edge then edge.Color=on and (b:GetAttribute("TrackNavigation") and Color3.fromRGB(161,120,255) or C.Accent) or C.Edge edge.Thickness=on and 2 or 1 edge.Transparency=on and 0 or Style.Id()==1 and 1 or Style.Id()==2 and .85 or .3 end
 local marker=b:FindFirstChild("SelectedMarker") if marker then marker.Visible=on end
end
local function line(p,x1,y1,x2,y2,color,thick)
 local delta=Vector2.new(x2-x1,y2-y1) local f=make("Frame",p) f.BackgroundColor3=color f.AnchorPoint=Vector2.new(.5,.5) f.Position=UDim2.fromOffset((x1+x2)/2,(y1+y2)/2) f.Size=UDim2.fromOffset(delta.Magnitude,thick or 2) f.Rotation=math.deg(math.atan2(delta.Y,delta.X)) V.Round(f,1) return f
end
local function ring(p,x,y,w,h,color)
 local f=make("Frame",p) f.BackgroundTransparency=1 f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h) V.Round(f,100) V.Edge(f,color,2).Transparency=0 return f
end
local LibraryIcons=require(game.ReplicatedStorage.Crossgrounds.InterfaceIcons)
function V.Icon(parent,id,x,y,size,color)
 local p=LibraryIcons.Image(parent,id,size or 32,color or C.Accent)
 if p then p.Name="Icon"p.Position=UDim2.fromOffset(x,y)end return p
end
function V.Avatar(parent,data,x,y,size,color)
 local a=make("ImageLabel",parent,"Avatar") a.BackgroundColor3=Color3.fromRGB(18,43,48) a.Position=UDim2.fromOffset(x,y) a.Size=UDim2.fromOffset(size,size) a.Image="rbxthumb://type=AvatarHeadShot&id="..data.userId.."&w=150&h=150" V.Round(a,12) V.Edge(a,color or C.Accent,2).Transparency=0 return a
end
function V.Bar(parent,name,x,y,width,height,ratio,color)
 local track=make("Frame",parent,name) track.Position=UDim2.fromOffset(x,y) track.Size=UDim2.fromOffset(width,height) track.BackgroundColor3=Color3.fromRGB(20,38,44) V.Round(track,6)
 local fill=make("Frame",track,"Fill") fill.BackgroundColor3=color or C.Accent fill.Size=UDim2.fromScale(math.clamp(ratio,0,1),1) V.Round(fill,6) return track
end
function V.Format(key,value,S)
 if key=="Ratio" then return string.format("%.2f",value):gsub("%.",",") end
 if key=="PlaySeconds" then return V.Format("Count",math.floor(value/60),S).." min" end
 local s=tostring(math.floor(value)) local sign=s:sub(1,1)=="-" and "-" or "" s=s:gsub("^-","")
 return sign..s:reverse():gsub("(%d%d%d)","%1."):reverse():gsub("^%.","")
end
function V.Identity(parent,data,width,S,compact,peer)
 local height=compact and 132 or 154
 local f=make("Frame",parent,"Identity") f.BackgroundTransparency=1 f.Size=UDim2.fromOffset(width,height)
 local size=compact and (width<380 and 76 or 94) or 130 local x=size+24 local color=peer and C.Peer or C.Accent
 local avatar=V.Avatar(f,data,4,8,size,color)
 local appearance=data.appearance
 if appearance and appearance.identity then
  local catalog=require(game.ReplicatedStorage.Crossgrounds.IdentityCatalog)
  local identity=appearance.identity
  f:SetAttribute("ThemePreserve",true)
  f.BackgroundTransparency=0
  f.BackgroundColor3=Color3.new(1,1,1)
  V.Round(f,12)
  local art=catalog.cards[identity.card] or catalog.cards.default
  require(script.Parent.PlayerIdentityView).paintCard(Instance.new("UIGradient",f),art)
  require(script.Parent.ProfileFrameView).Render(avatar,appearance)
  local emblem=catalog.emblems[identity.emblem] or catalog.emblems.default
  local title=catalog.titles[identity.title] or catalog.titles.default
  local badge=V.Text(f,"Title",emblem.glyph.."  "..title.name,x,72,width-x-8,24,14,C.Text)
  badge.TextWrapped=false
  badge.TextTruncate=Enum.TextTruncate.AtEnd
  if width<650 then badge.Size=UDim2.fromOffset(math.max(0,width-x-112),24) end
 end
 local name=V.Text(f,"DisplayName",data.name,x,8,width-x-4,36,compact and (width<380 and 19 or 25) or 32) name.Font=Enum.Font.GothamBold name.TextWrapped=false name.TextTruncate=Enum.TextTruncate.AtEnd
 local xp=data.XP or 0 local level=S.Level(xp) local prev=math.floor(250*((level-1)^1.45)) local nextXP=math.floor(250*(level^1.45))
 if data.CareerLevel then xp=data.CareerCycleXP or 0 level,prev,nextXP=require(game.ReplicatedStorage.Crossgrounds.CareerPolicy).Progress(xp,data.CareerPhase) end
 V.Text(f,"Level",(data.CareerPhase=="legend" and "Lenda · " or data.CareerPhase=="mastery" and "Maestria · " or data.CareerPrestige and "P"..data.CareerPrestige.." · " or "").."Nível "..level..(not compact and ("  ·  "..V.Format("Wins",data.Wins or 0,S).." vitórias") or ""),x,45,width-x-4,27,20)
 if compact then V.Bar(f,"XP",x,89,width-x-10,12,(nextXP==prev and 1 or (xp-prev)/math.max(1,nextXP-prev)),color)
 else
  if width>=650 then
   name.Size=UDim2.fromOffset(math.min(300,width-x-190),36)
   local coins=V.Box(f,"Coins",38) coins.Position=UDim2.fromOffset(width-170,14) coins.Size=UDim2.fromOffset(162,38)
   V.Icon(coins,"Coins",10,7,24,Color3.fromRGB(250,208,72)) V.Text(coins,"Amount",V.Format("Coins",data.Coins or 0,S),42,0,110,38,20).Font=Enum.Font.GothamBold
  else V.Text(f,"Coins",V.Format("Coins",data.Coins or 0,S).." moedas",appearance and width-108 or x,74,appearance and 104 or width-x-4,22,14,C.Muted) end
  V.Text(f,"XPValue",V.Format("XP",xp,S).." XP",x,103,width-x-4,23,14)
  if width>=650 then local t=V.Text(f,"NextLevel",V.Format("XP",math.max(0,nextXP-xp),S).." XP para o próximo nível",x+160,103,width-x-164,23,13,C.Muted) t.TextXAlignment=Enum.TextXAlignment.Right end
  V.Bar(f,"XP",x,132,width-x-4,12,(nextXP==prev and 1 or (xp-prev)/math.max(1,nextXP-prev)),color)
 end
 return f
end
function V.Metrics(parent,data,mode,width,S)
 local fields=mode=="general" and {"Kills","Deaths","Ratio","Captures","Coins","PlaySeconds","TrainingKills","BotKills"} or S.Display[mode] local cols=width>=700 and 4 or width>=580 and 3 or 2
 local holder=make("Frame",parent,"Metrics") holder.BackgroundTransparency=1 holder.Size=UDim2.new(1,-4,0,math.ceil(#fields/cols)*94-10)
 local grid=make("UIGridLayout",holder) grid.CellPadding=UDim2.fromOffset(12,10) grid.CellSize=UDim2.new(1/cols,-12*(cols-1)/cols,0,84) grid.SortOrder=Enum.SortOrder.LayoutOrder
 for i,key in fields do
  local card=V.Box(holder,key,84) card.LayoutOrder=i
  local iconBox=make("Frame",card,"IconTile") iconBox.BackgroundColor3=Color3.fromRGB(14,55,60) iconBox.Position=UDim2.fromOffset(12,14) iconBox.Size=UDim2.fromOffset(48,56) V.Round(iconBox,9)
  V.Icon(iconBox,key,8,12,32,(key=="Deaths" or key=="Ratio") and C.Peer or C.Accent)
  local label=V.Text(card,"Label",S.Labels[key],72,9,200,31,14,C.Text) label.Size=UDim2.new(1,-80,0,31)
  local value=V.Text(card,"Value",V.Format(key,S.Value(data,mode,key),S),72,40,200,32,27) value.Size=UDim2.new(1,-80,0,32) value.Font=Enum.Font.GothamBold
 end
 return holder
end
local modeLines={arena={"Ratio","Kills"},get_out={"Wins","Escapes"},duels={"Wins","Losses"},ctf={"Captures","Ratio"}}
function V.ModeCards(parent,data,selected,width,S,activate)
 local holder=make("Frame",parent,"ModeCards") holder.BackgroundTransparency=1
 local cols=width>=800 and 4 or 2 holder.Size=UDim2.new(1,-4,0,math.ceil(4/cols)*132-12)
 local grid=make("UIGridLayout",holder) grid.CellSize=UDim2.new(1/cols,-12*(cols-1)/cols,0,120) grid.CellPadding=UDim2.fromOffset(12,12) grid.SortOrder=Enum.SortOrder.LayoutOrder
 local tints={arena=Color3.fromRGB(16,53,68),get_out=Color3.fromRGB(45,21,29),duels=Color3.fromRGB(30,33,42),ctf=Color3.fromRGB(27,45,37)}
 for i,m in {"arena","get_out","duels","ctf"} do
  local b=V.Button(holder,m,"",function() activate(m) end) b.LayoutOrder=i b.BackgroundColor3=tints[m] V.Select(b,selected==m)
  local gradient=make("UIGradient",b) gradient.Color=ColorSequence.new(tints[m],C.Surface) gradient.Rotation=25
  if m=="arena" then
   local image=make("ImageLabel",b,"MapPreview") image.BackgroundTransparency=1 image.Size=UDim2.fromScale(1,1) image.Image=require(game.ReplicatedStorage.Crossgrounds.ArenaMapIcons).arena image.ScaleType=Enum.ScaleType.Crop image.ImageTransparency=.74 V.Round(image,12)
  end
  V.Icon(b,m,14,12,26,C.Text)
  local name=V.Text(b,"Title",S.Names[m],50,8,200,35,16) name.Size=UDim2.new(1,-58,0,35) name.Font=Enum.Font.GothamBold
  for j,key in modeLines[m] do
   local label=(key=="Kills" and "Elim." or key=="Ratio" and "E/M" or S.Labels[key]).."   "..V.Format(key,S.Value(data,m,key),S)
   V.Text(b,key,label,16,44+j*22,200,22,14).Size=UDim2.new(1,-24,0,22)
  end
 end
 return holder
end
function V.RankRow(parent,entry,metric,width,S,prestige,scope,mode)
 local row=V.Box(parent,"Rank"..entry.rank,40) row.LayoutOrder=entry.rank row.BackgroundTransparency=.22 Nav:Register(row,function() end)
 local small=width<620 local top=entry.rank<=3 local colors={Color3.fromRGB(255,214,82),Color3.fromRGB(216,229,244),Color3.fromRGB(232,155,87)}
 if top then V.Icon(row,"Crown",small and 6 or 14,10,20,colors[entry.rank]) end
 local badge=V.Text(row,"Position",tostring(entry.rank),top and (small and 30 or 44) or 14,0,small and 32 or 52,40,small and 15 or 19,colors[entry.rank] or C.Text) badge.Font=Enum.Font.GothamBold
 V.Avatar(row,entry,small and 64 or 104,4,32,colors[entry.rank] or C.Edge)
 local name=V.Text(row,"Player",entry.name,small and 108 or 152,0,width-(small and 218 or 310),40,small and 13 or 16) name.TextWrapped=false name.TextTruncate=Enum.TextTruncate.AtEnd
 if top and scope=="global" and S.Primary[mode]==metric then prestige.Apply(name,entry.rank) end
 local val=V.Text(row,"Value",V.Format(metric,entry.value,S),width-(small and 106 or 164),0,small and 94 or 148,40,small and 13 or 17) val.TextXAlignment=Enum.TextXAlignment.Right
 if top then V.Edge(row,colors[entry.rank]).Transparency=.45 end
 return row
end
function V.CompareRow(parent,key,a,b,width,S)
 local row=V.Box(parent,key,50) Nav:Register(row,function() end) local small=width<620
 local tile=make("Frame",row,"IconTile") tile.BackgroundColor3=Color3.fromRGB(12,48,53) tile.Position=UDim2.fromOffset(8,6) tile.Size=UDim2.fromOffset(38,38) V.Round(tile,7) V.Icon(tile,key,6,6,26)
 local label=V.Text(row,"Label",S.Labels[key],56,0,width*.20,50,14)
 local leftX=width*.30 local barsX=width*.40 local barsW=width*.35 local rightX=width*.76
 if small then label.Size=UDim2.fromOffset(width*.31,24) label.Position=UDim2.fromOffset(54,1) leftX=54 barsX=width*.43 barsW=width*.30 rightX=width*.76 end
 local left=V.Text(row,"You",V.Format(key,a,S),leftX,small and 23 or 0,width*.10,small and 23 or 50,small and 13 or 17) left.Font=Enum.Font.GothamBold
 V.Bar(row,"YourBar",barsX,14,barsW,9,a/math.max(1,a,b),C.Accent)
 V.Bar(row,"FriendBar",barsX,28,barsW,9,b/math.max(1,a,b),C.Peer)
 local right=V.Text(row,"Friend",V.Format(key,b,S),rightX,0,width*.10,50,small and 12 or 17) right.TextXAlignment=Enum.TextXAlignment.Center right.Font=Enum.Font.GothamBold
 local delta=a-b local good=(key=="Deaths" or key=="Losses") and delta<0 or key~="Deaths" and key~="Losses" and delta>0
 local color=(key=="Coins" or key=="PlaySeconds" or delta==0) and C.Muted or good and Color3.fromRGB(46,232,159) or Color3.fromRGB(255,100,109)
 local d=V.Text(row,"Difference",(delta>0 and "+" or "")..V.Format(key,delta,S),width*.87,0,width*.12-8,50,small and 11 or 16,color) d.TextXAlignment=Enum.TextXAlignment.Right d.Font=Enum.Font.GothamBold
 if small then
  row.Size=UDim2.new(1,0,0,76) tile.Position=UDim2.fromOffset(8,16)
  label.Position=UDim2.fromOffset(56,2) label.Size=UDim2.fromOffset(width-70,23)
  left.Position=UDim2.fromOffset(56,26) left.Size=UDim2.fromOffset((width-70)*.33,22)
  right.Position=UDim2.fromOffset(56+(width-70)*.33,26) right.Size=UDim2.fromOffset((width-70)*.33,22)
  d.Position=UDim2.fromOffset(56+(width-70)*.66,26) d.Size=UDim2.fromOffset((width-70)*.34,22)
  row.YourBar.Position=UDim2.fromOffset(56,54) row.YourBar.Size=UDim2.fromOffset(width-72,6)
  row.FriendBar.Position=UDim2.fromOffset(56,65) row.FriendBar.Size=UDim2.fromOffset(width-72,6)
 end
 return row
end
function V.new(gui)
 gui.IgnoreGuiInset=false gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
 local backdrop=make("Frame",gui,"Backdrop") backdrop.BackgroundTransparency=1 backdrop.Size=UDim2.fromScale(1,1)
 local fullBackdrop=Instance.new('ScreenGui')
 fullBackdrop.Name='NeoProgressionBackdrop'
 fullBackdrop.ScreenInsets=Enum.ScreenInsets.None
 fullBackdrop.IgnoreGuiInset=true
 fullBackdrop.DisplayOrder=gui.DisplayOrder-1
 fullBackdrop.ResetOnSpawn=false
 fullBackdrop.Enabled=false
 fullBackdrop.Parent=player.PlayerGui
 local scrim=make('Frame',fullBackdrop,'FullViewport')
 scrim.Size=UDim2.fromScale(1,1)
 scrim.BackgroundColor3=Color3.new()
 scrim.BackgroundTransparency=.07
 local fade=Instance.new('UIGradient',scrim)
 fade.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.6,.08),NumberSequenceKeypoint.new(1,.28)})
 local function syncBackdrop() fullBackdrop.Enabled=gui.Enabled and Style.IsNova() end
 gui:GetPropertyChangedSignal('Enabled'):Connect(syncBackdrop)
 gui.Destroying:Once(function() fullBackdrop:Destroy() end)
 local panel=make("Frame",backdrop,"Panel") panel:SetAttribute("CascadeDepth",2) panel:SetAttribute("ProgressionSurface",true) panel.BackgroundTransparency=1 panel.AnchorPoint=Vector2.new(.5,.5) panel.Position=UDim2.fromScale(.5,.5)
 local hints=require(script.Parent.NeoNavigationHints).new(panel)
 local function refreshHints()
  hints:Refresh(Theme.Mobile() and Enum.PreferredInput.Touch or nil,Nav:GetHintContext(panel))
  if not Style.IsNova() then hints.Root.Visible=false end
 end
 Nav.FocusChanged:Connect(refreshHints)
 Nav.HintContextChanged:Connect(refreshHints)
 require(script.Parent.InputIcons).Changed:Connect(refreshHints)
 local scale=make("UIScale",panel,"Fit")
 local title=V.Text(panel,"Title","PROGRESSÃO",8,0,240,32,24)
 local side=V.Box(panel,"Navigation",600) side.BackgroundColor3=C.Surface side.BackgroundTransparency=.05
 local content=V.Box(panel,"Content",600) content.BackgroundColor3=C.Surface content.BackgroundTransparency=.04
 local heading=V.Text(content,"Heading","ESTATÍSTICAS PESSOAIS",20,0,500,48,17)
 local separator=make("Frame",content,"Separator") separator.BackgroundColor3=C.Edge separator.BackgroundTransparency=.35 separator.Position=UDim2.fromOffset(18,49) separator.Size=UDim2.new(1,-36,0,1)
 local self={Backdrop=backdrop,Panel=panel,Content=content,Heading=heading,Panes={},Buttons={},Width=1100,Compact=false}
 local titles={Profile="ESTATÍSTICAS PESSOAIS",Leaders="PLACAR DE LÍDERES",Friends="COMPARATIVO COM AMIGOS",Unlocks="DESBLOQUEIOS DE NÍVEL",Guild="PROGRESSÃO DA GUILDA"}
 for _,id in {"Profile","Leaders","Friends","Unlocks","Guild"} do
  local pane=make("Frame",content,id) pane.BackgroundTransparency=1 pane.Size=UDim2.fromScale(1,1) pane.Visible=id=="Profile"
  local filters=make("Frame",pane,"Filters") filters.BackgroundTransparency=1
  local list=make("ScrollingFrame",pane,"List") list.BackgroundTransparency=1 list.ScrollBarThickness=3 list.ScrollBarImageColor3=C.Accent list.CanvasSize=UDim2.new() list.AutomaticCanvasSize=Enum.AutomaticSize.Y list.BorderSizePixel=0
  local layout=make("UIListLayout",list) layout.Padding=UDim.new(0,12) layout.SortOrder=Enum.SortOrder.LayoutOrder
  self.Panes[id]={Frame=pane,List=list,Filters=filters}
 end
 local entries={{"Profile","Estatísticas Pessoais"},{"Leaders","Placar de Líderes"},{"Unlocks","Desbloqueios de Nível"},{"Friends","Comparativo com Amigos"},{"Guild","Progresso da Guilda"},{"Close","Voltar ao menu"}}
 for i,entry in entries do
  local id=entry[1] local b=V.Button(side,id,"",function() if self.OnSelect then self.OnSelect(id) end end) b.LayoutOrder=i
  V.Icon(b,id=="Close" and "Back" or id=="Guild" and "Clan" or id,18,20,28,C.Text)
  local label=V.Text(b,"Label",entry[2],62,0,150,68,15) label.Size=UDim2.new(1,-70,1,0)
  if id=="Unlocks" or id=="Guild" then b:SetAttribute("TrackNavigation",true) end
  local marker=make("Frame",b,"SelectedMarker") marker.BackgroundColor3=C.Accent marker.Size=UDim2.fromOffset(10,10) marker.Rotation=45 marker.AnchorPoint=Vector2.new(.5,.5) marker.Position=UDim2.fromScale(0,.5) marker.Visible=false
  self.Buttons[id]=b
 end
 local pageSelector=V.Button(panel,"PageSelector","Selecionar seção",function()
  local popup=Instance.new("ScreenGui") popup.Name="ProgressionPages" popup.DisplayOrder=92 popup.IgnoreGuiInset=true popup.Parent=gui.Parent
  local visibility=gui:GetPropertyChangedSignal("Enabled"):Connect(function() if not gui.Enabled then popup:Destroy() end end) popup.Destroying:Once(function() visibility:Disconnect() end)
  local shade=Instance.new("TextButton") shade.Size=UDim2.fromScale(1,1) shade.BackgroundColor3=Color3.new() shade.BackgroundTransparency=.35 shade.Text="" shade.Parent=popup
  local choices=V.Box(shade,"Choices",#entries*48+16) choices.AnchorPoint=Vector2.new(.5,.5) choices.Position=UDim2.fromScale(.5,.5) choices.Size=UDim2.fromOffset(310,#entries*48+16)
  local first
  local function close(restore) popup:Destroy() if restore~=false then task.delay(.05,function() if gui.Enabled then Nav:Focus(panel.PageSelector) end end) end end
  Nav:Connect(shade,close)
  for i,e in entries do local b=V.Button(choices,"Page"..i,e[2],function() close(false) if self.OnSelect then self.OnSelect(e[1]) end end) b.Size=UDim2.new(1,-16,0,44) b.Position=UDim2.fromOffset(8,8+(i-1)*48) first=first or b end
  Nav:SetFloatingRoot(choices,close,first) task.defer(function() if first.Parent then Nav:Focus(first) end end)
 end)
 pageSelector.Visible=false
 function self:Select(id)
  self.Selected=id self.Heading.Text=titles[id] or "PROGRESSÃO" pageSelector.Text=(titles[id] or "PROGRESSÃO").." · SEÇÕES"
  for key,p in self.Panes do p.Frame.Visible=key==id end
  for key,b in self.Buttons do V.Select(b,key==id) end
 end
 function self:Resize()
  syncBackdrop()
  local viewport=backdrop.AbsoluteSize if viewport.X<100 then viewport=workspace.CurrentCamera.ViewportSize end
  local theme=require(script.Parent.MenuTheme) viewport=theme.MenuBounds(viewport)
  local preference=math.clamp(player:GetAttribute("SettingMenuScale") or 1,.65,1.5)
  panel:SetAttribute('NeoIconHints',Style.IsNova())
  if Style.IsNova() then
   scale.Scale=math.min(preference,math.max(.65,(viewport.X-32)/400))
   local w=(viewport.X-32)/scale.Scale
   local h=(viewport.Y-24)/scale.Scale
   panel.Size=UDim2.fromOffset(w,h)
   side.Visible=false
   title.Position=UDim2.fromOffset(0,0)
   title.Size=UDim2.new(1,0,0,32)
   title.Text='CROSSGROUNDS / PROGRESSÃO'
   title.TextSize=17
   pageSelector.Visible=true
   pageSelector.Position=UDim2.fromOffset(0,38)
   pageSelector.Size=UDim2.new(1,0,0,44)
   content.Position=UDim2.fromOffset(0,90)
   content.Size=UDim2.new(1,0,1,-126)
   content.BackgroundTransparency=1
   content.Edge.Transparency=1
   heading.Visible=false
   separator.Visible=false
   self.Width=w-12
   self.Compact=true
   self.HeaderHeight=44
   for id,p in self.Panes do
    local filtersVisible=id=='Leaders' or id=='Friends'
    local top=filtersVisible and 44 or 0
    p.Filters.Position=UDim2.fromOffset(0,0)
    p.Filters.Size=UDim2.new(1,0,0,38)
    p.List.Position=UDim2.fromOffset(0,top)
    p.List.Size=UDim2.new(1,-12,1,-top-(id=='Leaders' and 70 or 0))
   end
   refreshHints()
   if self.OnResize then self.OnResize() end
   return
  end
  title.Text='PROGRESSÃO'
  heading.Visible=true
  separator.Visible=true
  content.BackgroundTransparency=.04
  content.Edge.Transparency=.3
  hints.Root.Visible=false
  local style=Style.Metrics(false)
  local maxWidth=style.Id==0 and 1400 or style.Width local maxHeight=style.Id==0 and 710 or style.Height
  local desktop=viewport.X>=1000 and viewport.X/viewport.Y>1.3
  scale.Scale=desktop and math.min(preference,(viewport.X-32)/maxWidth,(viewport.Y-50)/maxHeight) or math.min(preference,math.max(.65,(viewport.X-24)/360))
  local w=math.min(maxWidth,(viewport.X-32)/scale.Scale) local h=math.min(maxHeight,(viewport.Y-76)/scale.Scale)
  if style.Id>0 and desktop then scale.Scale=math.min(preference,math.max(.9,(viewport.X-32)/1400),math.max(.9,(viewport.Y-50)/710))
   w=math.min(maxWidth,(viewport.X-32)/scale.Scale)h=math.min(maxHeight,(viewport.Y-76)/scale.Scale)
  end
  scale.Scale*=theme.MobileFactor()
  if w<780 then h=math.max(h,(viewport.Y-56)/scale.Scale) end
  panel.Size=UDim2.fromOffset(w,h) self.Compact=w<780
  local header=Style.Hero(panel,title,self.Compact)
  Style.Surface(side,'navigation')Style.Surface(content,'panel')
  for id,b in self.Buttons do V.Select(b,self.Selected==id)end
  local compact=self.Compact local selectorHeight=math.ceil(44/scale.Scale) local compactTop=header+selectorHeight+8
  side.Visible=not compact pageSelector.Visible=compact pageSelector.Position=UDim2.fromOffset(0,header) pageSelector.Size=UDim2.fromOffset(w,selectorHeight) pageSelector.TextSize=compact and math.ceil(14/scale.Scale) or 15
  local sidebar=compact and 0 or w<1150 and 218 or 240 local gap=compact and 0 or 12
  side.Position=UDim2.fromOffset(0,header) side.Size=compact and UDim2.fromOffset(w,112) or UDim2.fromOffset(sidebar,h-header)
  content.Position=UDim2.fromOffset(sidebar+gap,compact and compactTop or header) content.Size=UDim2.fromOffset(w-sidebar-gap,h-(compact and compactTop or header))
  for i,entry in entries do
   local b=self.Buttons[entry[1]] local icon=b:FindFirstChild("Icon") local label=b.Label
   if compact then
    b.Position=UDim2.fromOffset(((i-1)%3)*w/3+4,5+math.floor((i-1)/3)*54) b.Size=UDim2.fromOffset(w/3-8,50) icon.Visible=false label.Position=UDim2.fromOffset(4,0) label.Size=UDim2.new(1,-8,1,0) label.TextSize=w<520 and 11 or 13 label.TextXAlignment=Enum.TextXAlignment.Center
   else
    b.Position=UDim2.fromOffset(12,18+(i-1)*76) b.Size=UDim2.fromOffset(sidebar-24,68) icon.Visible=true label.Position=UDim2.fromOffset(62,0) label.Size=UDim2.new(1,-70,1,0) label.TextSize=15 label.TextXAlignment=Enum.TextXAlignment.Left
   end
  end
  self.Width=w-sidebar-gap-40 self.HeaderHeight=compact and math.ceil(44/scale.Scale) or self.Width<970 and 106 or 58
  heading.TextSize=compact and math.ceil(13/scale.Scale) or 17
  heading.Size=UDim2.fromOffset(self.Width,46)
  separator.Position=UDim2.fromOffset(18,self.HeaderHeight-8)
  for id,p in self.Panes do
   local filtersWidth=id=="Leaders" and math.min(660,self.Width) or id=="Friends" and math.min(300,self.Width) or math.min(260,self.Width)
   p.Filters.Position=UDim2.fromOffset(20+self.Width-filtersWidth,self.HeaderHeight==58 and 7 or 48) p.Filters.Size=UDim2.fromOffset(filtersWidth,36)
   p.List.Position=UDim2.fromOffset(20,self.HeaderHeight+4) p.List.Size=UDim2.new(1,-40,1,-self.HeaderHeight-18-(id=="Leaders" and 70 or 0))
  end
  if self.OnResize then self.OnResize() end
 end
 self.PageSelector=pageSelector
 self:Select("Profile")
 workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() self:Resize() end)
 backdrop:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() self:Resize() end)
 player:GetAttributeChangedSignal("SettingMenuScale"):Connect(function() self:Resize() end)
 require(script.Parent.MenuTheme).ObserveMobile(function()self:Resize()end)
 Style.Observe(panel,function()self:Resize()end)
 self:Resize() return self
end
return V
