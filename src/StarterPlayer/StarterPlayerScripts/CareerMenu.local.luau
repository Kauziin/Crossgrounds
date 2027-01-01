local gunfight=require(game.ReplicatedStorage.Crossgrounds.GameCatalog).Gunfight
local player=game.Players.LocalPlayer
local Nav=require(script.Parent:WaitForChild("MenuNavigation"))
local Scope=require(script.Parent:WaitForChild("ModeScope"))
local Cascade=require(script.Parent:WaitForChild("CascadeMenu"))
local P=require(game.ReplicatedStorage.Crossgrounds:WaitForChild("CareerPolicy"))
local Catalog=require(game.ReplicatedStorage.Crossgrounds:WaitForChild("IdentityCatalog"))
local Identity=require(script.Parent:WaitForChild("PlayerIdentityView"))
local Finishes=require(game.ReplicatedStorage.Crossgrounds.WeaponFinishCatalog)
local Weapons=require(game.ReplicatedStorage.Crossgrounds.WeaponCatalog)
local Kits=require(game.ReplicatedStorage.KitDefinitions)
local Unlocks=require(game.ReplicatedStorage.Crossgrounds.UnlockCatalog)
local remote=game.ReplicatedStorage.Crossgrounds:WaitForChild("Remotes"):WaitForChild("CareerCommand")
local gui=Instance.new("ScreenGui") gui.Name="CareerMenu" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=79 gui.Enabled=false gui.Parent=player.PlayerGui
local browser=Cascade.new(gui,"Backdrop","CARREIRA E IDENTIDADE")
browser:AddPane("Identity","PERSONALIZAR PERFIL") browser:AddPane("Prestige","CONFIRMAR TRANSIÇÃO")
browser:AddPane("Unlocks","DESBLOQUEIOS") browser:AddPane("UnlockConfirm","DESBLOQUEIO PERMANENTE")
browser:AddPane("Weapons","PROGRESSÃO DAS ARMAS")browser:AddPane("Finish","CAMUFLAGENS DA ARMA")
local weaponInfo=browser:Info("Finish","Summary","",100)
local weaponListInfo=browser:Info("Weapons","Summary","Nível e camuflagens são preservados ao prestigiar. A seleção visual entra no próximo nascimento.",80)
local state,busy
local selectedItem,selectedMode
local tokenInfo=browser:Info("Unlocks","Tokens","",76)
local tokenConfirm=browser:Info("UnlockConfirm","Description","",132)
local tokenStatus=browser:Info("UnlockConfirm","Status","",80)
local status=browser:Info("RootPane","Status","Carregando...",64)
local identityStatus=browser:Info("Identity","Status","Escolha um cosmético conquistado.",64)
local transitionStatus=browser:Info("Prestige","Status","",52)
status:GetPropertyChangedSignal("Text"):Connect(function() identityStatus.Text=status.Text transitionStatus.Text=status.Text tokenInfo.Text=status.Text tokenStatus.Text=status.Text end)
local previewHolder=browser:Info("RootPane","Preview","",138) previewHolder.Text=""
local preview=Identity.new(previewHolder) preview.Frame.Size=UDim2.new(1,0,0,126)
preview:Render({userId=player.UserId,name=player.DisplayName,level=player:GetAttribute("CareerLevel") or 1,phase=player:GetAttribute("CareerPhase"),prestige=player:GetAttribute("CareerPrestige") or 0})
local info=browser:Info("RootPane","Progress","",148)
info.TextSize=16 info.LayoutOrder=-2 previewHolder.LayoutOrder=-3
local track=Instance.new("Frame")
track.Name="LevelTrack" track.BackgroundColor3=Color3.fromRGB(45,66,83)
track.Position=UDim2.new(0,0,1,-12) track.Size=UDim2.new(1,-10,0,7)
track.BorderSizePixel=0 track.Parent=info
local fill=Instance.new("Frame")
fill.Name="LevelProgress" fill.BackgroundColor3=Color3.fromRGB(88,225,197)
fill.BorderSizePixel=0 fill.Parent=track
browser.Panes.RootPane.FullPage=true
browser.Panes.RootPane.MaxWidth=940
browser:Summary("RootPane",{previewHolder,info})
status.LayoutOrder=6
local unlockList=Unlocks.List("ctf")
local function progressText(profile)
 local level,base,target=P.Progress(profile.cycleXP,profile.phase)
 local capped=target<=base
 fill.Size=UDim2.fromScale(capped and 1 or math.clamp((profile.cycleXP-base)/(target-base),0,1),1)
 local nextReward
 for _,item in unlockList do
  if item.level and item.level>level and not profile.permanent.ctf[item.id] and not profile.accountUnlocked then
   nextReward="Nível "..item.level.."   ·   "..item.name
   break
  end
 end
 local line=capped and "Etapa completa · veja a próxima fase" or (target-profile.cycleXP).." XP para o nível "..(level+1)
 return line.."\n"..(nextReward or "Veja as armas e camuflagens").."\n"..profile.cycleXP.." XP na etapa   ·   "..profile.lifetimeXP.." total"
end
local confirmInfo=browser:Info("Prestige","Effects","",170)
local function close()
 gui.Enabled=false browser:SetOpen(false) player:SetAttribute("CareerMenuOpen",false) Nav:OpenMenu(Scope:IsHub() and "Hub" or "Main")
end
browser.OnClose=close
local careerOnly={}
local profileEditor
local refresh,renderUnlocks,renderWeapons,renderFinishes
local function call(action,payload)
 if busy then return false end busy=true
 local ok,success,result=pcall(function() return remote:InvokeServer(action,payload) end)
 busy=false
 if not ok then status.Text="Não foi possível concluir. Tente atualizar." return false end
 if not success then status.Text=tostring(result) return false end
 return true,result
end
refresh=function()
 local ok,data=call("get") if not ok then return end state=data
 preview:Render(P.Public(state,player.UserId,player.DisplayName))
 if profileEditor then profileEditor.Refresh() end
 for _,button in careerOnly do button.Visible=not state.identityOnly end
 if state.identityOnly then
  info.Visible=false
  status.Text="Escolha os elementos do seu perfil."
  return
 end
 info.Visible=true
 info.Text=progressText(state)
 if player:GetAttribute("CareerSaveState")=="StudioSessionOnly" then info.Text..="\nStudio · progresso nesta sessão" end
 status.Text="Progressão das armas e cosméticos conquistados permanecem após o prestígio."
 tokenInfo.Text="Tokens · Conflito: "..state.tokens.ctf.." · "..gunfight..": "..state.tokens.arena.."\nDesbloqueios permanentes atravessam os resets."
 if renderUnlocks then renderUnlocks() end if renderWeapons then renderWeapons()end if renderFinishes then renderFinishes()end
 confirmInfo.Text=(state.phase=="mastery" and "Entrar na Lenda" or state.prestige==10 and "Entrar na Maestria" or "Entrar no Prestígio "..(state.prestige+1)).."\n\nNível volta a 1. "..(state.phase=="mastery" and "Desbloqueios da conta permanecem." or "Desbloqueios funcionais por nível serão reiniciados.").."\nArmas, cosméticos e permanências são preservados.\nVocê recebe um token por modalidade."
end
browser:Button("RootPane","Refresh","Atualizar",refresh).LayoutOrder=8
browser.Panes.RootPane.InitialFocus=browser:Button("RootPane","Identity","Personalizar perfil  ›",function() browser:Push({"RootPane","Identity"}) end)
table.insert(careerOnly,browser:Button("RootPane","Unlocks","Desbloqueios e tokens  ›",function() browser:Push({"RootPane","Unlocks"}) end))
table.insert(careerOnly,browser:Button("RootPane","Weapons","Armas e camuflagens  ›",function()browser:Push({"RootPane","Weapons"})end))
table.insert(careerOnly,browser:Button("RootPane","Prestige","Prestígio / próxima etapa  ›",function() if state and state.phase~="legend" then browser:Push({"RootPane","Prestige"}) else status.Text="A Lenda não possui outro reset." end end))
browser:Button("RootPane","Close","Voltar",close)
browser:Button("Prestige","Confirm","Confirmar transição",function()
 if not state then return end local ok=call("prestige",state.transitions) if ok then browser:Push({"RootPane"}) refresh() end
end)
local spend=browser:Button("UnlockConfirm","Confirm","Usar 1 token desta modalidade",function()
 if not selectedItem then return end
 local ok=call("unlock",{mode=selectedMode,item=selectedItem.id})
 if ok then browser:Push({"RootPane","Unlocks"}) refresh() end
end)
local unlockRows={} local unlockPage=1 local unlockMode="ctf"
renderUnlocks=function()
 for _,row in unlockRows do row:Destroy() end table.clear(unlockRows)
 local items=Unlocks.List(unlockMode) local last=math.min(#items,unlockPage*20)
 for i=(unlockPage-1)*20+1,last do
  local item=items[i]
  local permanent=state and state.permanent[unlockMode][item.id]
  table.insert(unlockRows,browser:Button("Unlocks","Item"..i,item.name.." · "..(permanent and "Permanente" or item.level and "Conta nível "..item.level or "Arma nível "..item.weaponLevel),function()
   selectedItem=item selectedMode=unlockMode
   spend.Visible=not permanent and state.tokens[unlockMode]>0
   tokenStatus.Text=permanent and "Este item já é permanente." or spend.Visible and "Saldo de tokens nesta modalidade  ·  "..state.tokens[unlockMode] or "Sem tokens. Ganhe um ao passar de etapa. Você também pode liberar o item pelo nível indicado."
   tokenStatus.Size=UDim2.new(1,-8,0,96)
   tokenConfirm.Text=item.name.."\n"..(unlockMode=="ctf" and "Conflito" or gunfight).."\nCusta 1 token. A permanência sobrevive aos resets. Acessórios continuam exigindo uma arma compatível."
   browser:Push({"RootPane","Unlocks","UnlockConfirm"})
  end,52))
 end
end
browser:Button("Unlocks","Mode","Alternar Conflito / "..gunfight,function() unlockMode=unlockMode=="ctf" and "arena" or "ctf" unlockPage=1 renderUnlocks() end)
browser:Button("Unlocks","NextPage","Próxima página",function() local count=#Unlocks.List(unlockMode) unlockPage=unlockPage*20<count and unlockPage+1 or 1 renderUnlocks() end)
renderUnlocks()
local weaponRows,finishRows={},{}local weaponPage,weaponMode=1,"ctf"local chosenWeapon
local function weaponsForMode()
 local rows={}local seen={}
 if weaponMode=="ctf"then for _,w in Weapons.Weapons do if w.combatId and not seen[w.combatId]and Unlocks.FinishWeapon(weaponMode,w.combatId)then seen[w.combatId]=true table.insert(rows,{id=w.combatId,name=w.name})end end
 else for _,visual in Kits.ArenaPistolVisuals do local id=Kits.ArenaGunId(visual)if not seen[id]then seen[id]=true table.insert(rows,{id=id,name=Kits.Weapons[id].Name})end end end
 table.sort(rows,function(a,b)return a.name<b.name end)return rows
end
renderFinishes=function()
 for _,b in finishRows do b:Destroy()end table.clear(finishRows)
 if not chosenWeapon or not state then return end
 local xp=P.Number(state.weapons[chosenWeapon.id])local level=P.WeaponLevel(xp)
 weaponInfo.Text=chosenWeapon.name.." · nível "..level.." / 55\n"..xp.." XP de arma\nAcessórios e camuflagens desta arma sobrevivem aos resets."
 local ids={}for id in Finishes.Items do table.insert(ids,id)end table.sort(ids,function(a,b)return Finishes.Items[a].level<Finishes.Items[b].level end)
 for _,id in ids do local item=Finishes.Items[id]local allowed=Finishes.Allows(state,chosenWeapon.id,id,weaponMode,level)local equipped=(state.weaponFinishes and state.weaponFinishes[chosenWeapon.id]or"default")==id
  local b=browser:Button("Finish","Finish_"..id,item.name.." · "..(equipped and"Selecionada"or allowed and"Disponível"or"Arma nível "..item.level),function()
   if not allowed then weaponInfo.Text="Requer nível "..item.level.." da arma, ou um desbloqueio permanente por token."return end
   if call("finish",{weapon=chosenWeapon.id,id=id,mode=weaponMode})then refresh()end
  end)if item.a then b.TextColor3=Color3.fromRGB(table.unpack(item.a))end table.insert(finishRows,b)
 end
end
renderWeapons=function()
 for _,b in weaponRows do b:Destroy()end table.clear(weaponRows)
 local rows=weaponsForMode()local count=math.max(1,math.ceil(#rows/12))weaponPage=math.min(weaponPage,count)
 weaponListInfo.Text=(weaponMode=="ctf"and"Conflito"or gunfight).." · página "..weaponPage.." / "..count.."\nArmas preservam nível e camuflagens ao prestigiar. Seleção aplicada no próximo nascimento."
 for i=(weaponPage-1)*12+1,math.min(#rows,weaponPage*12)do local w=rows[i]
  table.insert(weaponRows,browser:Button("Weapons","Weapon_"..w.id,w.name.." · nível "..P.WeaponLevel(state and state.weapons[w.id]),function()chosenWeapon=w renderFinishes()browser:Push({"RootPane","Weapons","Finish"})end))
 end
end
browser:Button("Weapons","Mode","Alternar Conflito / "..gunfight,function()weaponMode=weaponMode=="ctf"and"arena"or"ctf"weaponPage=1 renderWeapons()end)
browser:Button("Weapons","Page","Próxima página",function()local count=math.max(1,math.ceil(#weaponsForMode()/12))weaponPage=weaponPage%count+1 renderWeapons()end)
renderWeapons()
profileEditor=require(script.Parent.ProfileCustomizationView).Attach(browser,{
 Get=function()return state end,
 Save=function(slot,id)
  if slot=="rankStyle" then return call("rankStyle",id) end
  return call("identity",{slot=slot,id=id})
 end,
 Refresh=refresh,
})
identityStatus.Visible=false
require(script.Parent.FrameLayerEditor).Attach(browser,{Get=function()return state end,Save=function(layers)return call("frameLayers",layers)end,Refresh=refresh})
Nav.MenuRequested:Connect(function(id)
 if id=="Career" or id=="CustomizeProfile" then
  player:SetAttribute("ProgressionMenuOpen",false) player:SetAttribute("LobbyMusicMenuOpen",false) player:SetAttribute("CareerMenuOpen",true)
  gui.Enabled=true browser.Panes.RootPane.List.CanvasPosition=Vector2.zero browser:Push({"RootPane"}) browser:SetOpen(true) refresh()
  if id=="CustomizeProfile" then browser:Push({"RootPane","Identity"}) end
  if not state then task.delay(.35,function() if gui.Enabled and not state then refresh() end end) end
 elseif table.find({"Clan","Social","Main","Hub","Settings","Resume","Playlist","Progress","Pause"},id) then gui.Enabled=false browser:SetOpen(false) player:SetAttribute("CareerMenuOpen",false) end
end)
Scope.Changed:Connect(function() gui.Enabled=false browser:SetOpen(false) player:SetAttribute("CareerMenuOpen",false) end)
