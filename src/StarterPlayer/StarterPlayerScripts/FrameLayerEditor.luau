local P=require(game.ReplicatedStorage.Crossgrounds.CareerPolicy)
local Catalog=require(game.ReplicatedStorage.Crossgrounds.IdentityCatalog)
local Frames=require(game.ReplicatedStorage.Crossgrounds.ProfileFramePolicy)
local Identity=require(script.Parent.PlayerIdentityView)
local Theme=require(script.Parent.MenuTheme)
local Nav=require(script.Parent.MenuNavigation)
local FrameView=require(script.Parent.ProfileFrameView)
local Input=game:GetService("UserInputService")
local player=game.Players.LocalPlayer
local Editor={}
local ink=Color3.fromRGB(13,24,35)
local panel=Color3.fromRGB(23,39,53)
local tile=Color3.fromRGB(36,56,73)
local white=Color3.fromRGB(242,248,255)
local muted=Color3.fromRGB(182,201,216)
local accent=Color3.fromRGB(95,232,209)
local warning=Color3.fromRGB(255,166,142)
local function make(parent,kind,name,bg)
 local v=Instance.new(kind)
 v.Name=name
 v:SetAttribute("CascadeDecoration",true)
 v:SetAttribute("ThemePreserve",true)
 v.BackgroundTransparency=bg and 0 or 1
 v.BackgroundColor3=bg or ink
 v.BorderSizePixel=0
 v.AutoLocalize=false
 if bg then Instance.new("UICorner",v).CornerRadius=UDim.new(0,8) end
 if kind:find("Text") then
  v.Text="" v.TextSize=16 v.TextColor3=white v.Font=Enum.Font.GothamMedium
  v.TextTruncate=Enum.TextTruncate.AtEnd
 end
 v.Parent=parent
 return v
end
local function place(v,x,y,w,h)
 v.Position=UDim2.fromOffset(x,y) v.Size=UDim2.fromOffset(w,h)
 return v
end
local function label(parent,name,value,size)
 local t=make(parent,"TextLabel",name)
 t.Text=value t.TextSize=size or 16 t.TextXAlignment=Enum.TextXAlignment.Left
 return t
end
local function button(parent,name,value,fn)
 local b=make(parent,"TextButton",name,tile)
 b.Text=value b.AutoButtonColor=true
 local edge=Instance.new("UIStroke",b)
 edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border edge.Thickness=2 edge.Color=accent edge.Enabled=false
 b:GetAttributeChangedSignal("MenuSelected"):Connect(function()edge.Enabled=b:GetAttribute("MenuSelected")==true end)
 Nav:Connect(b,fn)
 return b
end
local function scroller(root,name)
 local s=make(root,"ScrollingFrame",name)
 s.ScrollingDirection=Enum.ScrollingDirection.Y s.ScrollBarThickness=4
 s.ScrollBarImageColor3=muted s.CanvasSize=UDim2.new()
 return s
end
local function code(rgb)return string.format("#%02X%02X%02X",table.unpack(rgb))end
function Editor.Attach(browser,options)
 browser:AddPane("Frames","EDITOR DE MOLDURA")
 local pane=browser.Panes.Frames
 pane.FullPage=true pane.List.Visible=false
 local root=make(pane.Frame,"Frame","FrameStudio",ink)
 root.Position=UDim2.fromOffset(6,54)
 root.Size=UDim2.new(1,-12,1,-60)
 local left=make(root,"Frame","PreviewPanel",panel)
 local preview=Identity.new(left)
 local layersTitle=label(left,"Title","CAMADAS",15)
 local layers=scroller(left,"Layers")
 local right=scroller(root,"Inspector")
 local current=label(right,"Current","",21)
 current.Font=Enum.Font.GothamBold
 local swatch=make(right,"Frame","Swatch",white)
 local hex=make(right,"TextBox","Hex",tile)
 hex.ClearTextOnFocus=false hex.PlaceholderText="#RRGGBB"
 Nav:Register(hex,function()hex:CaptureFocus()end)
 local modelTitle=label(right,"Models","MODELOS",15)
 local status=label(root,"Status","",15)
 local draft,original,selected,undo={},nil,1,{}
 local rows,channels,models,order={},{},{},{}
 local paint,resize
 local compactRows=false
 local busy,invalid=false,false
 local function message(value,errorState)
  status.Text=value status.TextColor3=errorState and warning or muted
 end
 local function snapshot()
  table.insert(undo,{layers=P.Copy(draft),selection=selected})
  if #undo>40 then table.remove(undo,1)end
 end
 local function change(fn)
  if busy or not draft[selected] then return end
  snapshot() fn() paint() message("Prévia · alterações por salvar")
 end
 local function applyHex()
  if not draft[selected] or busy then return false end
  local value=hex.Text:match("^%s*#?(%x%x%x%x%x%x)%s*$")
  invalid=not value
  hex.TextColor3=invalid and warning or white
  if invalid then message("Use 6 dígitos hexadecimais.",true) return false end
  if code(draft[selected].color)~="#"..value:upper() then
   change(function()draft[selected].color={tonumber(value:sub(1,2),16),tonumber(value:sub(3,4),16),tonumber(value:sub(5,6),16)}end)
  end
  return true
 end
 hex.FocusLost:Connect(applyHex)
 local function move(step)
  local nextSlot=selected+step
  if not draft[nextSlot] then message("Limite da ordem de camadas.",true) return end
  change(function()
   draft[selected],draft[nextSlot]=draft[nextSlot],draft[selected]
   selected=nextSlot
  end)
 end
 local inner=button(left,"Inner","Para dentro",function()move(-1)end)
 local outer=button(left,"Outer","Para fora",function()move(1)end)
 local remove=button(left,"Remove","Remover",function()
  if #draft<=1 then message("Mantenha uma camada.",true)return end
  change(function()table.remove(draft,selected) selected=math.min(selected,#draft)end)
 end)
 remove.TextColor3=warning
 local function selectLayer(i)
  if busy then return end
  if i>#draft then
   change(function()table.insert(draft,{frame="default",color={255,255,255}})selected=#draft end)
  else selected=i paint() message("Edite a cor e escolha o modelo.") end
 end
 for i=1,Frames.MaxLayers do
  local b=button(layers,"Layer"..i,"",function()selectLayer(i)end)
  b.TextXAlignment=Enum.TextXAlignment.Left
  local chip=place(make(b,"Frame","Color",white),10,9,24,24)
  local caption=label(b,"Caption","",16)
  caption.Position=UDim2.fromOffset(44,0)caption.Size=UDim2.new(1,-50,1,0)
  rows[i]={button=b,chip=chip,label=caption}
 end
 pane.InitialFocus=rows[1].button
 local drag
 for i,key in {"Vermelho","Verde","Azul"}do
  local function set(n,continuous)
   if not draft[selected] or busy then return end
   n=math.clamp(math.round(n),0,255)
   if n==draft[selected].color[i] then return end
   if not continuous then snapshot() end
   draft[selected].color[i]=n paint() message("Prévia · alterações por salvar")
  end
  local function adjust(delta)if draft[selected] then set(draft[selected].color[i]+delta) end end
  local b=make(right,"TextButton","RGB"..i,panel)
  b.AutoButtonColor=false
  b:SetAttribute("AccessibleLabel",key)
  local caption=label(b,"Channel",key,15)
  local val=label(b,"Value","",17)
  val.TextXAlignment=Enum.TextXAlignment.Right
  local rail=make(b,"Frame","Track",tile)
  local fill=make(rail,"Frame","Fill",({Color3.fromRGB(255,119,123),Color3.fromRGB(105,225,157),Color3.fromRGB(102,177,255)})[i])
  local thumb=make(rail,"Frame","Thumb",white)
  thumb.Size=UDim2.fromOffset(12,20)thumb.AnchorPoint=Vector2.new(.5,.5)
  local function slide(x)
   set(255*(x-rail.AbsolutePosition.X)/math.max(1,rail.AbsoluteSize.X),true)
  end
  b.InputBegan:Connect(function(input)
   if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
   if busy or input.Position.X<rail.AbsolutePosition.X-8 then return end
   snapshot() drag={input=input,slide=slide} slide(input.Position.X)
  end)
  Nav:Register(b,function()adjust(1)end,adjust)
  local minus=button(right,"Minus"..i,"−",function()adjust(-1)end)
  local plus=button(right,"Plus"..i,"+",function()adjust(1)end)
  channels[i]={button=b,caption=caption,value=val,rail=rail,fill=fill,thumb=thumb,minus=minus,plus=plus}
 end
 local motion=Input.InputChanged:Connect(function(input)
  if drag and (input==drag.input or input.UserInputType==Enum.UserInputType.MouseMovement and drag.input.UserInputType==Enum.UserInputType.MouseButton1)then drag.slide(input.Position.X) end
 end)
 local release=Input.InputEnded:Connect(function(input)if drag and (drag.input==input or input.UserInputType==Enum.UserInputType.MouseButton1)then drag=nil end end)
 root.Destroying:Once(function()motion:Disconnect()release:Disconnect()end)
 pane.Frame:GetPropertyChangedSignal("Visible"):Connect(function()drag=nil end)
 for id,item in Catalog.frames do
  table.insert(order,id)
  local b=button(right,"Shape_"..id,"",function()
   local state=options.Get()
   if not state or not state.cosmetics.frames[id]then message(({clan="Clã nível 3 e 1.000 XP pessoais",legend="Chegue à Lenda.",mastery="Chegue à Maestria.",prestige="Alcance o Prestígio 1."})[id] or "Modelo bloqueado.",true) return end
   change(function()draft[selected].frame=id end)
  end)
  local sample=place(make(b,"Frame","Sample"),14,13,26,26)
  FrameView.Render(sample,{identity={frame=id}})
  local t=label(b,"Model",item.name,15)
  t.TextWrapped=true
  t.Position=UDim2.fromOffset(54,0)t.Size=UDim2.new(1,-60,1,0)
  models[id]={button=b,label=t}
 end
 local undoButton=button(root,"Undo","Desfazer",function()
  if busy then return end
  local last=table.remove(undo)
  if not last then paint()message("Sem outras alterações.")return end
  selected=last.selection draft=last.layers paint()message("Alteração desfeita.")
 end)
 local reset=button(root,"Reset","Restaurar",function()
  change(function()draft=P.Copy(original) selected=1 end)
 end)
 local save=button(root,"Save","Salvar",function()
  if busy or not applyHex() then return end
  busy=true message("Salvando…")
  local ok=options.Save(P.Copy(draft))
  if ok then
   original=P.Copy(draft) table.clear(undo) options.Refresh()
   message("Moldura salva.")
  else message("Falha ao salvar. Prévia mantida.",true) end
  busy=false
 end)
 save.BackgroundColor3=accent save.TextColor3=ink save.Font=Enum.Font.GothamBold
 paint=function()
  local layer=draft[selected]local state=options.Get()
  if not layer or not state then return end
  local public=P.Public(state,player.UserId,player.DisplayName)
  public.frameLayers=draft preview:Render(public)
  current.Text="Camada "..selected.."  /  "..Catalog.frames[layer.frame].name
  layersTitle.Text="CAMADAS    "..#draft.." / "..Frames.MaxLayers
  for i,row in rows do
   local item=draft[i]
   row.button.Visible=i<=#draft+1
   row.button:SetAttribute("MenuSelected",selected==i)
   row.chip.Visible=item~=nil
   row.label.Text=compactRows and (item and tostring(i) or "+") or item and (i.."    "..Catalog.frames[item.frame].name.."   "..code(item.color)) or "+  Adicionar camada"
   row.label.TextColor3=item and white or accent
   if item then row.chip.BackgroundColor3=Color3.fromRGB(table.unpack(item.color)) end
  end
  invalid=false hex.TextColor3=white hex.Text=code(layer.color)
  swatch.BackgroundColor3=Color3.fromRGB(table.unpack(layer.color))
  for i,c in channels do
   local value=layer.color[i]
   c.value.Text=tostring(value)
   c.fill.Size=UDim2.fromScale(value/255,1)
   c.thumb.Position=UDim2.fromScale(value/255,.5)
  end
  for id,m in models do
   m.button:SetAttribute("MenuSelected",layer.frame==id)
   m.label.TextColor3=state.cosmetics.frames[id]and white or muted
   m.label.Text=Catalog.frames[id].name..(state.cosmetics.frames[id]and "" or "\nBloqueado")
  end
 end
 resize=function()
  local modifier=browser.Panel:FindFirstChild("PreferenceScale")
  local scale=modifier and modifier.Scale or 1
  local width,height=math.floor(root.AbsoluteSize.X/scale),math.floor(root.AbsoluteSize.Y/scale)
  if width<230 or height<120 then return end
  local narrow=width<700 and not (height<380 and width>=580)
  local short=height<410 and (not narrow or width>=500)
  local footer=width<740 and 84 or 62
  local leftWidth=narrow and width-24 or math.floor(width*.39)
  local leftHeight=narrow and (short and 84 or 220) or height-footer-12
  place(left,12,12,leftWidth,leftHeight)
  local cardScale=short and .52 or narrow and .8 or math.min(1,(leftWidth-24)/310)
  local zoom=preview.Frame:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",preview.Frame)
  zoom.Scale=cardScale
  local sideBySide=narrow and width>=500
  local cw=sideBySide and math.min(leftWidth*.43,242) or leftWidth-24
  place(preview.Frame,12,short and 4 or 12,cw/cardScale,126)
  local lx=sideBySide and cw+22 or 12
  local lw=leftWidth-lx-12
  local ly=sideBySide and 6 or math.floor(126*cardScale)+16
  layersTitle.Visible=not narrow and not short
  if layersTitle.Visible then place(layersTitle,lx,ly,lw,28) ly+=32 end
  local horizontal=narrow
  compactRows=horizontal
  local barY=leftHeight-(short and 34 or 47)
  place(layers,lx,ly,lw,math.max(30,barY-ly-4))
  for i,row in rows do
   if horizontal then
    local slot=math.floor(lw/4)
    place(row.button,3+(i-1)*slot,2,slot-6,short and 28 or 38)
    place(row.chip,5,short and 7 or 11,14,14)
    row.label.Position=UDim2.fromOffset(22,0)row.label.Size=UDim2.new(1,-22,1,0)
    row.label.Text= draft[i] and tostring(i) or "+"
   else place(row.button,3,3+(i-1)*48,lw-12,42) place(row.chip,10,9,24,24)
    row.label.Position=UDim2.fromOffset(44,0)row.label.Size=UDim2.new(1,-50,1,0)
   end
  end
  if draft[1] and not hex:IsFocused() then paint() end
  layers.CanvasSize=UDim2.fromOffset(0,horizontal and 0 or math.min(#draft+1,Frames.MaxLayers)*48)
  local part=math.floor(lw/3)
  for i,b in {inner,outer,remove}do
   place(b,lx+(i-1)*part,barY,part-4,short and 30 or 38)
   b.Text=part<109 and ({"Dentro","Fora","Excluir"})[i] or ({"Para dentro","Para fora","Remover"})[i]
   b.TextSize=part<90 and 13 or 15
  end
  local x=narrow and 12 or leftWidth+28
  local y=narrow and leftHeight+20 or 12
  local w=width-x-20
  place(right,x,y,w+8,math.max(60,height-y-footer))
  place(current,4,0,w-6,32)
  place(swatch,4,40,w-158,40)place(hex,w-146,40,140,40)
  for i,c in channels do
   local top=90+(i-1)*54
   place(c.button,4,top,w-104,46)
   local pad=w<440 and 42 or 104
   c.caption.Text=w<440 and ({"R","G","B"})[i] or ({"Vermelho","Verde","Azul"})[i]
   place(c.caption,10,0,pad-10,46)
   place(c.rail,pad,19,math.max(18,w-178-pad),8)
   place(c.value,w-164,0,48,46)
   place(c.minus,w-92,top,40,46)place(c.plus,w-46,top,40,46)
   c.button.NextSelectionUp=i==1 and hex or channels[i-1].button
   c.button.NextSelectionDown=i<3 and channels[i+1].button or models[order[1]].button
  end
  place(modelTitle,4,252,w-8,28)
  local columns=math.clamp(math.floor(w/180),1,3)
  local cell=math.floor(w/columns)
  for i,id in order do place(models[id].button,4+(i-1)%columns*cell,286+math.floor((i-1)/columns)*60,cell-10,52)end
  right.CanvasSize=UDim2.fromOffset(0,288+math.ceil(#order/columns)*60)
  local bw=math.min(144,math.floor((width-32)/3))
  for i,b in {undoButton,reset,save}do place(b,width-8-(4-i)*bw,height-52,bw-6,42)end
  place(status,16,height-footer,width-(footer==84 and 32 or 3*bw+30),footer==84 and 30 or 58)
 end
 root:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
 local function start()
  local state=options.Get()
  if not state or busy then return end
  local id=state.identity.frame
  local saved=state.frameLayers or {{frame=id,color=Catalog.frames[id].color}}
  if not original or #undo==0 then
   original=P.Copy(saved)draft=P.Copy(saved)selected=1
  end
  table.sort(order,function(a,b)
   local aa,bb=state.cosmetics.frames[a]==true,state.cosmetics.frames[b]==true
   if aa~=bb then return aa end
   return Catalog.frames[a].name<Catalog.frames[b].name
  end)
  browser:Push({"RootPane","Identity","Frames"})
  resize()paint()
  message(#undo>0 and "Rascunho mantido." or "Escolha uma camada para editar.")
 end
 local launch=browser:Button("Identity","Frames","Editar moldura por camadas",start)
 launch.LayoutOrder=-2
 launch:SetAttribute("MenuSelected",true)
end
return Editor
