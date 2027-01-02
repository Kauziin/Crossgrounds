local Prestige=require(script.Parent:WaitForChild("PrestigeStyle"))
local Players=game:GetService("Players")
local CAS=game:GetService("ContextActionService")
local Router=require(script.Parent:WaitForChild("ControlRouter"))
local player=Players.LocalPlayer
local Theme=require(script.Parent:WaitForChild("MenuTheme"))
local Table=require(script.Parent:WaitForChild("StatsTable"))
local Request=require(script.Parent:WaitForChild("AsyncRequest"))
local remotes=game.ReplicatedStorage:WaitForChild("Crossgrounds"):WaitForChild("Remotes")
local remote=remotes:WaitForChild("Standings")
local gui=Instance.new("ScreenGui") gui.Name="HeldStandings" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=85 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui")
local shade=Instance.new("Frame") shade.Size=UDim2.fromScale(1,1) shade.BackgroundColor3=Color3.fromRGB(2,9,15) shade.BackgroundTransparency=.22 shade.Parent=gui
local panel=Instance.new("Frame") panel.Name="Scoreboard" panel.AnchorPoint=Vector2.new(.5,.5) panel.Position=UDim2.fromScale(.5,.5) panel.Size=UDim2.fromOffset(1180,560) panel.Parent=shade Theme.Surface(panel)
local function label(parent,name,text,size)
 local value=Theme.Text(parent,name,text,28,size or 16) value.TextYAlignment=Enum.TextYAlignment.Center return value
end
local title=label(panel,"Title","PLACAR",24) title.Position=UDim2.fromOffset(20,12) title.Size=UDim2.new(1,-40,0,36) title.Font=Enum.Font.GothamBold
local legend=label(panel,"Legend","K: eliminações · A: assistências · M: mortes · CAP: capturas · DEV: devoluções",15) legend.Position=UDim2.new(0,20,1,-32) legend.Size=UDim2.new(1,-40,0,22) legend.TextColor3=Theme.Colors.Muted
local content=Instance.new("Frame") content.Name="Teams" content.BackgroundTransparency=1 content.Position=UDim2.fromOffset(16,56) content.Size=UDim2.new(1,-32,1,-96) content.Parent=panel
local current={entries={}} local holding=false local panes={}
local function columns(mode)
 if mode=="ctf" then return {
  {id="rank",label="#",width=.07},{id="name",label="JOGADOR",width=.37},
  {id="kills",label="K",width=.09},{id="assists",label="A",width=.09},{id="deaths",label="M",width=.09},
  {id="captures",label="CAP",width=.10},{id="returns",label="DEV",width=.09},{id="damage",label="DANO",width=.10}}
 elseif mode=="get_out" then return {
  {id="rank",label="#",width=.05},{id="name",label="JOGADOR",width=.36},
  {id="objectives",label="PCS",width=.12},{id="rescues",label="RESG.",width=.12},{id="captures",label="PRIS.",width=.12},
  {id="escapes",label="FUGAS",width=.10},{id="status",label="ESTADO",width=.13}}
 end
 return {{id="rank",label="#",width=.06},{id="name",label="JOGADOR",width=.42},
  {id="kills",label="ELIMS.",width=.13},{id="assists",label="ASSIST.",width=.13},{id="deaths",label="MORTES",width=.13},{id="damage",label="DANO",width=.13}}
end
local states={beast="Besta",survivor="Ativo",waiting="Aguardando",escaped="Escapou",captured="Capturado",beast_contained="Contida",eliminated_at_timeout="Eliminado"}
local function build(group,index,total,mode)
 local pane=Instance.new("Frame") pane.Name=index==1 and "TeamA" or "TeamB" pane.BackgroundTransparency=1 pane.Position=UDim2.new((index-1)/total,index>1 and 7 or 0,0,0) pane.Size=UDim2.new(1/total,total>1 and -7 or 0,1,0) pane.Parent=content
 local heading=label(pane,"TeamName",group.name or "CLASSIFICAÇÃO",18) heading.Font=Enum.Font.GothamBold heading.Size=UDim2.new(1,-8,0,30) heading.TextColor3=group.color or Theme.Colors.Text
 local scroll=Instance.new("ScrollingFrame") scroll.Name="Rows" scroll.BackgroundTransparency=1 scroll.BorderSizePixel=0 scroll.Position=UDim2.fromOffset(0,34) scroll.Size=UDim2.new(1,0,1,-34) scroll.ScrollBarThickness=4 scroll.ScrollingDirection=Enum.ScrollingDirection.XY scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y scroll.Parent=pane
 local compact=panel.AbsoluteSize.X<1000
 if compact then
  scroll.ScrollingDirection=Enum.ScrollingDirection.Y scroll.CanvasSize=UDim2.new()
  local layout=Instance.new("UIListLayout") layout.Padding=UDim.new(0,5) layout.SortOrder=Enum.SortOrder.LayoutOrder layout.Parent=scroll
  for i,entry in group.entries or {} do
   local row=Instance.new("Frame") row.Name="Row"..i row.LayoutOrder=i row.Size=UDim2.new(1,-5,0,84) row.BackgroundColor3=entry.userId==player.UserId and Theme.Colors.Selected or Theme.Colors.Button row.BackgroundTransparency=.15 row.BorderSizePixel=0 row.Parent=scroll
   local corner=Instance.new("UICorner") corner.CornerRadius=UDim.new(0,7) corner.Parent=row
   local id=entry.avatarUserId or entry.userId
   local avatar=Instance.new("ImageLabel") avatar.Name="Avatar" avatar.Size=UDim2.fromOffset(24,24) avatar.Position=UDim2.fromOffset(6,5) avatar.BackgroundTransparency=1 avatar.Image=id and id>0 and ("rbxthumb://type=AvatarHeadShot&id="..id.."&w=100&h=100") or "rbxasset://textures/ui/GuiImagePlaceholder.png" avatar.Parent=row
   local name=label(row,"Name",entry.name,15) name.Position=UDim2.fromOffset(35,3) name.Size=UDim2.new(1,-40,0,25) name.TextWrapped=false name.TextTruncate=Enum.TextTruncate.AtEnd name:SetAttribute("AccessibleLabel",entry.name) Prestige.Apply(name,entry.prestige)
   local primary=mode=="get_out" and string.format("PCS %d   RESG %d",entry.objectives or 0,entry.rescues or 0) or string.format("K %d   A %d   M %d",entry.kills or 0,entry.assists or 0,entry.deaths or 0)
   local secondary=mode=="ctf" and string.format("CAP %d  DEV %d  D %d",entry.captures or 0,entry.returns or 0,entry.damage or 0)
    or mode=="get_out" and string.format("PRIS %d  FUGAS %d",entry.captures or 0,entry.escapes or 0) or string.format("DANO %d",entry.damage or 0)
   local numbers=label(row,"CombatStats",primary,14) numbers.Position=UDim2.fromOffset(8,30) numbers.Size=UDim2.new(1,-12,0,23)
   local objectives=label(row,"ObjectiveStats",secondary,13) objectives.Position=UDim2.fromOffset(8,54) objectives.Size=UDim2.new(1,-12,0,23) objectives.TextColor3=Theme.Colors.Muted
  end
 else
  local width=math.max(total>1 and 650 or 760,(panel.AbsoluteSize.X-48)/total-14)
  scroll.CanvasSize=UDim2.fromOffset(width,0)
  local board=Table.new(scroll,"Statistics",columns(mode)) board.Holder.Size=UDim2.fromOffset(width,0)
  for i,entry in group.entries or {} do
   local values=table.clone(entry) values.rank="#"..i values.status=states[entry.status] or entry.status or "—"
   local row=board:Add(values,i) row.Frame.Size=UDim2.new(1,0,0,46)
   for key,field in row.Fields do if key~="name" then field.TextSize=15 end end
   Prestige.Apply(row.Fields.name,entry.prestige)
   if entry.userId==player.UserId then row.Frame.BackgroundColor3=Theme.Colors.Selected row.Frame.BackgroundTransparency=.15 end
   local avatar=Instance.new("ImageLabel") avatar.Name="Avatar" avatar.BackgroundTransparency=1 avatar.Size=UDim2.fromOffset(28,28) avatar.Position=UDim2.new(columns(mode)[1].width,6,.5,-14)
   local id=entry.avatarUserId or entry.userId
   avatar.Image=id and id>0 and ("rbxthumb://type=AvatarHeadShot&id="..id.."&w=100&h=100") or "rbxasset://textures/ui/GuiImagePlaceholder.png" avatar.Parent=row.Frame
   row.Fields.name.Position+=UDim2.fromOffset(34,0) row.Fields.name.Size-=UDim2.fromOffset(34,0)
  end
 end
 table.insert(panes,pane)
end
local function render()
 local positions={}
 for i,pane in panes do positions[i]=pane.Rows.CanvasPosition pane:Destroy() end panes={}
 local mode=player:GetAttribute("CrossgroundsMode")
 title.Text=mode=="ctf" and "PLACAR · CONFLITO" or mode=="arena" and "PLACAR · "..string.upper(require(game.ReplicatedStorage.Crossgrounds.GameCatalog).Gunfight) or mode=="get_out" and "PLACAR · GET OUT" or "PLACAR"
 legend.Text=mode=="ctf" and "K: eliminações · A: assistências · M: mortes · CAP: capturas · DEV: devoluções"
  or mode=="get_out" and "PCS: computadores · RESG.: resgates · PRIS.: aprisionamentos · FUGAS: saídas concluídas"
  or "Estatísticas desta rodada · eliminações · assistências · mortes · dano confirmado"
 local groups=current.mode==mode and current.teams
 if not groups then groups={{name="CLASSIFICAÇÃO",entries=current.mode==mode and current.entries or {}}} end
 for i,group in groups do build(group,i,#groups,mode) if positions[i] then panes[i].Rows.CanvasPosition=positions[i] end end
end
local function refresh()
 if Router:IsBlocked() then holding=false end
 local mode=player:GetAttribute("CrossgroundsMode")
 gui.Enabled=holding and table.find({"ctf","arena","get_out","duels"},mode)~=nil and not player:GetAttribute("ExperienceMenuOpen") and not player:GetAttribute("ProgressionMenuOpen") and not player:GetAttribute("HUDLayoutEditing") and not player:GetAttribute("LobbyMusicMenuOpen")
end
local function sync()
 task.spawn(function()
  local get=remotes:FindFirstChild("GetStandings")
  local ok,data=Request.Invoke(get,5)
  if ok and type(data)=="table" and data.mode==player:GetAttribute("CrossgroundsMode") then current=data if gui.Enabled then render() end end
 end)
end
remote.OnClientEvent:Connect(function(data)
 if type(data)~="table" or data.mode~=player:GetAttribute("CrossgroundsMode") then return end
 current=data if gui.Enabled then render() end
end)
if game:GetService("RunService"):IsStudio() then
 local event=Instance.new("BindableEvent") event.Name="StudioUIStandings" event.Parent=player.PlayerGui
 event.Event:Connect(function(on,data) if data then current=data end holding=on render() refresh() end)
end
local function action(_,state)
 if state==Enum.UserInputState.Begin then
  if Router:IsBlocked() then return Enum.ContextActionResult.Pass end
  holding=true render() refresh() sync()
 elseif state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then holding=false refresh() end
 return Enum.ContextActionResult.Sink
end
CAS:BindActionAtPriority("CrossgroundsHeldStandings",action,false,3000,Enum.KeyCode.Tab,Enum.KeyCode.ButtonSelect)
for _,key in {"CrossgroundsMode","ExperienceMenuOpen","ProgressionMenuOpen","HUDLayoutEditing","LobbyMusicMenuOpen"} do player:GetAttributeChangedSignal(key):Connect(refresh) end
local function resize()
 local camera=workspace.CurrentCamera if not camera then return end
 local size=camera.ViewportSize panel.Size=UDim2.fromOffset(math.max(240,math.min(1560,size.X-48)),math.max(160,math.min(840,size.Y-64)))
 title.TextSize=math.clamp(size.X/40,18,24)
 if gui.Enabled then render() end
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
Router.ContextChanged:Connect(refresh)
game:GetService("RunService").Heartbeat:Connect(function() if holding and Router:IsBlocked() then holding=false refresh() end end)
resize() refresh()
