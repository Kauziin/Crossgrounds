if not require(script.Parent:WaitForChild("ModeScope")):HasCTFRuntime() then return end
local Scope=require(script.Parent:WaitForChild("ModeScope"))
local InputMode=require(script.Parent:WaitForChild("InputMode"))
local Nav=require(script.Parent:WaitForChild("MenuNavigation"))
local Router=require(script.Parent:WaitForChild("ControlRouter"))
local Icons=require(script.Parent:WaitForChild("InputIcons"))
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
local StarterGui=game:GetService("StarterGui")
local RunService=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local player=Players.LocalPlayer local events=game.ReplicatedStorage:WaitForChild("Events")
local Style=require(game.ReplicatedStorage.Crossgrounds.HUDStyle)
local Kits=require(game.ReplicatedStorage:WaitForChild("KitDefinitions"))
local gui=Instance.new("ScreenGui") gui.Name="CombatHUD" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=12 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui")
local function syncVisibility()
 gui.Enabled=Scope:IsCTF()and player:GetAttribute("ModeCharacterReady")==true and player:GetAttribute("ClientLoading")~=true
end
Scope.Changed:Connect(syncVisibility)
player:GetAttributeChangedSignal("ModeCharacterReady"):Connect(syncVisibility)
player:GetAttributeChangedSignal("ClientLoading"):Connect(syncVisibility)
syncVisibility()
local white=Color3.fromRGB(234,242,252) local muted=Color3.fromRGB(161,183,205) local dark=Color3.fromRGB(18,28,42)
local function frame(parent,name,pos,size,color,trans)
 local f=Instance.new("Frame") f.Name=name f.Position=pos f.Size=size f.BackgroundColor3=color or dark f.BackgroundTransparency=trans or 0 f.BorderSizePixel=0 f.Parent=parent return f
end
local function round(p,r) local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,r or 7) c.Parent=p end
local function label(parent,name,text,pos,size,fontSize,color)
 local t=Instance.new("TextLabel") t.Name=name t.Position=pos t.Size=size t.BackgroundTransparency=1 t.Text=text t.Font=Enum.Font.GothamMedium t.TextSize=fontSize t.TextColor3=color or white t.TextXAlignment=Enum.TextXAlignment.Left t.Parent=parent Style.Text(t) return t
end
local function button(parent,name,text,pos,size)
 local b=Instance.new("TextButton") b.Name=name b.Position=pos b.Size=size b.BackgroundColor3=Color3.fromRGB(32,48,67) b.BorderSizePixel=0 b.TextColor3=white b.Text=text b.TextSize=13 b.Font=Enum.Font.GothamMedium b.Selectable=true b.Parent=parent round(b) return b
end
task.spawn(function() for _=1,8 do local ok=pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false) StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health,false) end) if ok then break end task.wait(.5) end end)
local panel=frame(gui,"StatusPanel",UDim2.new(0,24,1,-24),UDim2.fromOffset(278,112),dark,.15) panel.AnchorPoint=Vector2.new(0,1) round(panel,9)
local weapon=label(panel,"Weapon","",UDim2.fromOffset(12,46),UDim2.fromOffset(145,24),15) weapon.Font=Enum.Font.GothamBold
local ammo=label(panel,"Ammo","",UDim2.fromOffset(153,44),UDim2.fromOffset(113,27),20) ammo.TextXAlignment=Enum.TextXAlignment.Right ammo.Font=Enum.Font.GothamBold
local hp=label(panel,"Health","200",UDim2.fromOffset(12,7),UDim2.fromOffset(252,22),15) hp.TextXAlignment=Enum.TextXAlignment.Left
local healthBack=frame(panel,"HealthBar",UDim2.fromOffset(12,33),UDim2.fromOffset(252,9),Color3.fromRGB(51,64,76)) round(healthBack,3) Style.Outline(healthBack)
local healthFill=frame(healthBack,"Fill",UDim2.new(),UDim2.fromScale(1,1),Color3.fromRGB(92,213,139)) round(healthFill,3)
-- Health is driven by the current Humanoid, independent of HUD visibility/polling.
local healthConnections={} local boundHumanoid
local function refreshHealth()
 local h=boundHumanoid local value=h and h.Health or 0 local maximum=h and h.MaxHealth or 1
 hp.Text="VIDA "..math.ceil(value).." / "..math.ceil(maximum)
 healthFill.Size=UDim2.fromScale(math.clamp(value/math.max(1,maximum),0,1),1)
 healthFill.BackgroundColor3=value/math.max(1,maximum)<.3 and Color3.fromRGB(239,102,88) or Color3.fromRGB(92,213,139)
end
local function bindHealth(character)
 for _,c in healthConnections do c:Disconnect() end table.clear(healthConnections) boundHumanoid=nil
 local function attach(h)
  if not h:IsA("Humanoid") or player.Character~=character then return end
  boundHumanoid=h
  table.insert(healthConnections,h.HealthChanged:Connect(refreshHealth))
  table.insert(healthConnections,h:GetPropertyChangedSignal("MaxHealth"):Connect(refreshHealth))
  refreshHealth()
 end
 if character then
  local h=character:FindFirstChildOfClass("Humanoid") if h then attach(h) end
  table.insert(healthConnections,character.ChildAdded:Connect(function(child) if not boundHumanoid then attach(child) end end))
 end
 refreshHealth()
end
player.CharacterAdded:Connect(bindHealth)
player.CharacterRemoving:Connect(function(character) if boundHumanoid and boundHumanoid.Parent==character then bindHealth(nil) end end)
bindHealth(player.Character)
local staminaTitle=label(panel,"StaminaTitle","ESTAMINA",UDim2.fromOffset(12,72),UDim2.fromOffset(252,18),11)
local staminaBack=frame(panel,"StaminaBar",UDim2.fromOffset(12,95),UDim2.fromOffset(252,6),Color3.fromRGB(51,64,76)) round(staminaBack,2) Style.Outline(staminaBack,Color3.fromRGB(129,202,255))
local staminaFill=frame(staminaBack,"Fill",UDim2.new(),UDim2.fromScale(1,1),Color3.fromRGB(99,182,236)) round(staminaFill,2)
local neoStatus=require(script.Parent:WaitForChild("NeoCombatStatus")).new(gui,panel)
local activeWeapons
local function refreshActiveWeapons()
 activeWeapons=nil
 local ok,state=pcall(function() return game:GetService("HttpService"):JSONDecode(player:GetAttribute("CTFArsenalState") or "") end)
 if ok and state.active then
  local catalog=require(game.ReplicatedStorage.Crossgrounds.WeaponCatalog)
  local a,b=catalog.Get(state.active.primaryWeaponId),catalog.Get(state.active.secondaryWeaponId)
  if a and b then activeWeapons={a.combatId,b.combatId,state.active.meleeWeaponId} end
 end
end
player:GetAttributeChangedSignal("CTFArsenalState"):Connect(refreshActiveWeapons) refreshActiveWeapons()
local slots={}
for i=1,3 do slots[i]=button(panel,"Slot"..i,"",UDim2.fromOffset(12+(i-1)*86,112),UDim2.fromOffset(80,30)) Style.Outline(slots[i]) Style.Text(slots[i]) end
local menu=button(gui,"MenuButton","",UDim2.fromOffset(24,56),UDim2.fromOffset(155,30)) menu.BackgroundTransparency=.18 Style.Outline(menu) Style.Text(menu)
local menuGlyph=Icons:Glyph(menu,"Command",function() return Router:Key(player:GetAttribute("InMatch") and "Leave" or "KitMenu",InputMode:Get()==Enum.PreferredInput.Gamepad and "Gamepad" or "Keyboard") end,24) menuGlyph.Position=UDim2.new(0,5,.5,-12)
menu.TextXAlignment=Enum.TextXAlignment.Right
local menuPadding=Instance.new("UIPadding") menuPadding.PaddingRight=UDim.new(0,14) menuPadding.Parent=menu
Router.Changed:Connect(function() Icons:Refresh() end) player:GetAttributeChangedSignal("InMatch"):Connect(function() Icons:Refresh() end)

local lobby=label(gui,"LobbyStatus","",UDim2.fromOffset(24,92),UDim2.fromOffset(430,40),14,muted) lobby.TextWrapped=true
local score=frame(gui,"Score",UDim2.new(.5,0,0,50),UDim2.fromOffset(300,38),dark,1) score.AnchorPoint=Vector2.new(.5,0) round(score)
local blue=label(score,"Blue","AZUL  0",UDim2.fromOffset(12,0),UDim2.fromOffset(95,38),15,Color3.fromRGB(114,186,255))
local timer=label(score,"Timer","",UDim2.fromOffset(105,0),UDim2.fromOffset(90,38),18) timer.TextXAlignment=Enum.TextXAlignment.Center
local red=label(score,"Red","0  VERMELHO",UDim2.fromOffset(195,0),UDim2.fromOffset(93,38),14,Color3.fromRGB(255,137,128)) red.TextXAlignment=Enum.TextXAlignment.Right
local objective=label(gui,"Objective","",UDim2.new(.5,-260,0,93),UDim2.fromOffset(520,25),13) objective.TextXAlignment=Enum.TextXAlignment.Center objective.TextStrokeTransparency=.55
local blueName=label(score,"BlueName","AZUL",UDim2.fromOffset(12,2),UDim2.fromOffset(90,16),10,Color3.fromRGB(114,186,255))
local redName=label(score,"RedName","VERMELHO",UDim2.fromOffset(198,2),UDim2.fromOffset(90,16),10,Color3.fromRGB(255,137,128))
redName.TextXAlignment=Enum.TextXAlignment.Right
local victory=label(gui,"Victory","",UDim2.new(.5,-240,.3,0),UDim2.fromOffset(480,60),28) victory.TextXAlignment=Enum.TextXAlignment.Center victory.Font=Enum.Font.GothamBold victory.TextStrokeTransparency=.45
local roundResult=require(script.Parent:WaitForChild("NeoRoundResult")).new(gui,"CONFLITO",victory)
local function showRoundResult()
 if not Scope:IsCTF() or workspace:GetAttribute("RoundState")~="Results" then roundResult:Set(nil) return end
 local blueScore=game.Teams.Blue:GetAttribute("Captures") or 0
 local redScore=game.Teams.Red:GetAttribute("Captures") or 0
 roundResult:Set(victory.Text~="" and victory.Text or "RODADA ENCERRADA",string.format("AZUL  %d  ×  %d  VERMELHO",blueScore,redScore))
end
workspace:GetAttributeChangedSignal("RoundState"):Connect(showRoundResult)
game.Teams.Blue:GetAttributeChangedSignal("Captures"):Connect(showRoundResult)
game.Teams.Red:GetAttributeChangedSignal("Captures"):Connect(showRoundResult)
local respawn=label(gui,"Respawn","",UDim2.new(.5,-180,.6,0),UDim2.fromOffset(360,32),20) respawn.TextXAlignment=Enum.TextXAlignment.Center respawn.TextStrokeTransparency=.4
local shade=frame(gui,"LeaveShade",UDim2.new(),UDim2.fromScale(1,1),Color3.new(0,0,0),.4) shade.Visible=false shade.BackgroundTransparency=1
local dialog=frame(shade,"Dialog",UDim2.fromScale(.5,.5),UDim2.fromOffset(360,155),dark) dialog.AnchorPoint=Vector2.new(.5,.5) round(dialog,12)
label(dialog,"Title","PREPARAÇÃO DO CTF?",UDim2.fromOffset(20,15),UDim2.fromOffset(320,30),21)
label(dialog,"Detail","Sair da partida e voltar ao treino do CTF.",UDim2.fromOffset(20,52),UDim2.fromOffset(320,25),13,muted)
local cancel=button(dialog,"Cancel","FICAR",UDim2.fromOffset(20,100),UDim2.fromOffset(152,38))
local confirm=button(dialog,"Confirm","VOLTAR AO TREINO",UDim2.fromOffset(188,100),UDim2.fromOffset(152,38)) confirm.BackgroundColor3=Color3.fromRGB(164,77,65)
cancel.NextSelectionRight=confirm confirm.NextSelectionLeft=cancel
local function close() shade.Visible=false end
local function open() if player:GetAttribute("InMatch") then shade.Visible=true end end
Nav:Connect(cancel,close)
Nav:SetBack(dialog,close,cancel)
Nav:Connect(confirm,function() close() events.LeaveMatch:FireServer() end)
Nav:Connect(menu,function()
 if player:GetAttribute("InMatch") then open() else Nav:OpenMenu("CTFKits") end
end)
Router:Register("Leave",function(state)
 if not player:GetAttribute("InMatch") then return Enum.ContextActionResult.Pass end
 if state==Enum.UserInputState.Begin then open() end
end)
local function equip(index)
 if shade.Visible or Router:IsBlocked() then return end
 local c=player.Character local h=c and c:FindFirstChildOfClass("Humanoid")
 if not h or h.Health<=0 then return end
 local weapons=activeWeapons if not weapons then return end
 for _,container in {player.Backpack,c} do for _,t in container:GetChildren() do if t:IsA("Tool") and t:GetAttribute("WeaponId")==weapons[index] then h:EquipTool(t) return end end end
end
for i,b in slots do Nav:Connect(b,function() equip(i) end) end
UIS.InputBegan:Connect(function(input,processed) if processed then return end if input.KeyCode==Enum.KeyCode.One then equip(1) elseif input.KeyCode==Enum.KeyCode.Two then equip(2) elseif input.KeyCode==Enum.KeyCode.Three then equip(3) end end)
local feed=frame(gui,"KillFeed",UDim2.new(1,-24,0,126),UDim2.fromOffset(345,155),dark,1) feed.AnchorPoint=Vector2.new(1,0)
local feedView=require(script.Parent:WaitForChild("KillFeedView")).new(feed,player,5,6)
events:WaitForChild("KillFeed").OnClientEvent:Connect(function(data)
 if Scope:IsCTF() then feedView:Add(data) end
end)
local toast=label(gui,"KillToast","",UDim2.new(.5,-220,1,-165),UDim2.fromOffset(440,28),16) toast.TextXAlignment=Enum.TextXAlignment.Center toast.Font=Enum.Font.GothamBold toast.TextStrokeTransparency=.45
local toastToken=0
events:WaitForChild("CombatFeedback").OnClientEvent:Connect(function(data)
 if not Scope:IsCTF() then return end
 if data.kind=="Kill" and not require(script.Parent.InterfaceStyle).IsNova() then
  toastToken+=1 local mine=toastToken
  toast.Text=(data.headshot and "HEADSHOT" or "ELIMINAÇÃO").." · "..tostring(data.victim)..(data.xp and " · +"..data.xp.." XP" or "") toast.TextTransparency=0
  task.delay(2.2,function() if mine==toastToken then Tween:Create(toast,TweenInfo.new(.35),{TextTransparency=1}):Play() end end)
 end
end)
events.DisplayVictory.OnClientEvent:Connect(function(team)
 if not Scope:IsCTF() then return end
 victory.Text=team and (team=="Tie" and "EMPATE" or (team.Name=="Blue" and "AZUL VENCEU" or "VERMELHO VENCEU")) or ""
 showRoundResult()
end)
local notificationToken=0
events.DisplayNotification.OnClientEvent:Connect(function(_,message)
 if not Scope:IsCTF() then return end
 notificationToken+=1 local n=notificationToken objective.Text=tostring(message)
 task.delay(2.5,function() if notificationToken==n then notificationToken=0 end end)
end)
local function resize()
 local v=workspace.CurrentCamera.ViewportSize
 local touch=InputMode:Get()==Enum.PreferredInput.Touch
 local gamepad=InputMode:Get()==Enum.PreferredInput.Gamepad
 local safeX=gamepad and math.max(24,v.X*.05) or 24
 local safeY=gamepad and math.max(24,v.Y*.05) or 24
 panel.AnchorPoint=touch and Vector2.new(0,0) or Vector2.new(0,1)
 panel.Position=touch and UDim2.fromOffset(18,135) or UDim2.new(0,safeX,1,-safeY)
 local room=not touch and v.X>=900
 local inner=room and 318 or 252
 panel.Size=UDim2.fromOffset(inner+26,touch and 168 or 164)
 hp.Size=UDim2.fromOffset(inner,24) hp.TextSize=room and 17 or 15
 healthBack.Size=UDim2.fromOffset(inner,9)
 weapon.Size=UDim2.fromOffset(inner-128,26) weapon.TextSize=room and 17 or 15
 weapon.TextTruncate=Enum.TextTruncate.AtEnd
 ammo.Position=UDim2.fromOffset(inner-112,44) ammo.Size=UDim2.fromOffset(124,28)
 staminaTitle.TextSize=room and 14 or 12 staminaTitle.Position=UDim2.fromOffset(12,75)
 staminaBack.Position=UDim2.fromOffset(12,98) staminaBack.Size=UDim2.fromOffset(inner,6)
 for i,b in slots do
  local step=(inner+6)/3
  b.Position=UDim2.fromOffset(12+(i-1)*step,113)
  b.Size=UDim2.fromOffset(step-6,touch and 44 or 38)
  b.TextSize=room and 14 or 12 b.TextTruncate=Enum.TextTruncate.AtEnd
 end
 local scale=panel:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",panel)
 local factor=gamepad and math.clamp(v.Y/720,1,1.5) or touch and 1 or math.clamp(v.X/1100,.72,1)
 scale.Scale=factor
 local ds=dialog:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",dialog) ds.Scale=math.min(gamepad and 1.35 or 1,(v.X-30)/360)
 menu.Position=UDim2.fromOffset(safeX,gamepad and safeY or 56)
 local font=math.clamp(player:GetAttribute("SettingFontScale") or 1,1,1.6)
 local menuWidth=room and math.ceil(52+150*font) or 160
 menu.Size=UDim2.fromOffset(menuWidth,(gamepad or touch) and 44 or 38)
 menu.TextSize=room and 16 or 13
 lobby.Position=UDim2.fromOffset(safeX,(gamepad and safeY or 56)+46)
 lobby.TextSize=room and 17 or 14
 local neo=require(script.Parent.InterfaceStyle).IsNova()
 local team=room and math.ceil((neo and 104 or 140)*font) or 100
 local middle=room and math.ceil(106*font) or 100
 local h=neo and (room and 68 or 56) or 46
 score.Position=UDim2.new(.5,0,0,gamepad and safeY or 50)
 score.Size=UDim2.fromOffset(team*2+middle,h)
 score.BackgroundTransparency=player:GetAttribute("SettingHighContrast") and 0 or .12
 for i,pair in {{blueName,blue},{redName,red}} do
  local heading,value=pair[1],pair[2]
  local x=i==1 and 12 or team+middle
  heading.Visible=neo heading.Position=UDim2.fromOffset(x,3)
  heading.Size=UDim2.fromOffset(team-12,room and 23 or 18) heading.TextSize=room and 15 or 12
  local y=neo and (room and 25 or 19) or 0
  value.Position=UDim2.fromOffset(x,y) value.Size=UDim2.fromOffset(team-12,h-y)
  value.TextSize=neo and 24 or (room and 16 or 13)
 end
 timer.Position=UDim2.fromOffset(team,0) timer.Size=UDim2.fromOffset(middle,h)
 timer.TextSize=neo and (room and 25 or 20) or 19
 local ss=score:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",score) ss.Scale=gamepad and factor or 1
  objective.AnchorPoint=Vector2.new(.5,0)
  objective.TextSize=gamepad and 19 or 18
 toast.TextSize=gamepad and 22 or 18
 feed.Position=UDim2.new(1,-safeX,0,gamepad and safeY+100 or 126)
 feed.Size=UDim2.fromOffset(math.min(require(script.Parent.InterfaceStyle).IsNova() and 285 or 345,v.X*.42),155)
 local fs=feed:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",feed) fs.Scale=gamepad and factor or 1
 -- Feed rows size themselves; no legacy text-entry list.
end
player:GetAttributeChangedSignal("SettingFontScale"):Connect(resize)
require(script.Parent.InterfaceStyle).Observe(gui,resize)
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize) InputMode.Changed:Connect(resize) resize()
local function alignObjective()
 local bottom=math.round(score.AbsolutePosition.Y+score.AbsoluteSize.Y-gui.AbsolutePosition.Y)
 player:SetAttribute("CombatScoreBottom",bottom)
 objective.Position=UDim2.new(.5,0,0,bottom+8)
end
score:GetPropertyChangedSignal("AbsolutePosition"):Connect(alignObjective)
score:GetPropertyChangedSignal("AbsoluteSize"):Connect(alignObjective)
alignObjective()
local elapsed=0
RunService.RenderStepped:Connect(function(dt)
 elapsed+=dt if elapsed<.1 then return end elapsed=0
 syncVisibility()if not gui.Enabled then return end
 local inArena=player:GetAttribute("InArena")==true local joined=player:GetAttribute("InMatch")==true
 local c=player.Character local h=c and c:FindFirstChildOfClass("Humanoid")
 local t=c and c:FindFirstChildOfClass("Tool") local data=t and Kits.Weapons[t:GetAttribute("WeaponId")]
 local health=h and h.Health or 0
 panel.Visible=h and health>0 or false feed.Visible=inArena
 menu.Text=joined and "SAIR DA RODADA" or "KITS CONFLITO"
 lobby.Visible=not inArena
 local state=workspace:GetAttribute("RoundState")
 lobby.Text=joined and "" or (state=="Playing" and "Rodada em andamento" or "Treine ou escolha seu kit")
 if not joined and shade.Visible then close() end
 -- Health is updated by Humanoid signals above.
 local stamina=player:GetAttribute("Stamina") or 100 staminaFill.Size=UDim2.fromScale(stamina/100,1)
 weapon.Text=data and data.Name or "—"
 ammo.Text=data and (data.Kind=="Gun" and (t:GetAttribute("Reloading") and "···" or tostring(t:GetAttribute("PredictedAmmo") or t:GetAttribute("Ammo") or 0).." / "..(data.InfiniteReserve and "∞" or tostring(t:GetAttribute("ReserveAmmo") or 0))) or "MELEE") or ""
 local weaponIds=activeWeapons
 for i,b in slots do local id=weaponIds and weaponIds[i] b.Visible=id~=nil local d=id and Kits.Weapons[id] b.Text=tostring(i).."  "..(d and d.Name or "—") b.Outline.Color=t and t:GetAttribute("WeaponId")==id and Color3.fromRGB(99,196,255) or Color3.fromRGB(229,239,248) end
 blue.Text="AZUL  "..tostring(game.Teams.Blue:GetAttribute("Captures") or 0) red.Text=tostring(game.Teams.Red:GetAttribute("Captures") or 0).."  VERMELHO"
 local time=workspace:FindFirstChild("MapPurgeProof") time=time and time:FindFirstChild("Time")
 feed.Visible=player:GetAttribute("SettingKillFeedVisible")~=false
 local neo=require(script.Parent.InterfaceStyle).IsNova()
 if neo then blue.Text=tostring(game.Teams.Blue:GetAttribute("Captures") or 0)red.Text=tostring(game.Teams.Red:GetAttribute("Captures") or 0)end
 local seconds=time and time.Value or 0 timer.Text=state=="Lobby" and "LOBBY" or string.format("%02d:%02d",math.floor(seconds/60),seconds%60)
 local urgent = state=="Playing" and seconds<=45
 timer.TextColor3=urgent and Color3.fromRGB(255,190,103) or white
 local notices=gui.Parent:FindFirstChild("CTFFlagAlerts")
 objective.Visible=not (notices and notices.Enabled and notices:GetAttribute("HasDirective"))
 if notificationToken==0 then
  local own=player.Team and workspace:FindFirstChild("CTFInfrastructure") and workspace.CTFInfrastructure:FindFirstChild(player.Team.Name.."Base")
  local flag=own and own:GetAttribute("FlagState")
  if inArena and state=="Playing" then
   objective.Text=flag=="carried" and "INTERCEPTE O PORTADOR" or flag=="dropped" and "RECUPERE SUA BANDEIRA · "..math.max(0,math.ceil((own:GetAttribute("FlagReturnAt") or 0)-workspace:GetServerTimeNow())).."s" or "Capture a bandeira inimiga"
  else objective.Text=state=="Countdown" and "PREPARE-SE" or "" end
 end
 neoStatus:Update(t,weaponIds,health>0)
 local at=player:GetAttribute("RespawnAt") or 0
 respawn.Text=health<=0 and at>workspace:GetServerTimeNow() and "REAPARECENDO EM "..math.ceil(at-workspace:GetServerTimeNow()) or ""
end)
Scope.Changed:Connect(function()
 syncVisibility()
 close() toastToken+=1 notificationToken=0
 toast.Text="" victory.Text="" objective.Text=""
 showRoundResult()
 for _,entry in feedView.Rows do entry:Destroy() end table.clear(feedView.Rows)
end)
showRoundResult()
