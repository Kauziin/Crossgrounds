local View={}
local slotNames={guard="Protetor",optic="Mira",muzzle="Boca",barrel="Cano",underbarrel="Acoplamento",magazine="Carregador",stock="Coronha",laser="Laser",fireControl="Disparo"}
local Root=game.ReplicatedStorage.Crossgrounds local Catalog=require(Root.WeaponCatalog) local Attachments=require(Root.AttachmentCatalog)
local Compatibility=require(Root.AttachmentCompatibility)
local Career=require(script.Parent:WaitForChild("CareerClient"))
local Config=require(Root.WeaponVisualConfiguration) local Stats=require(Root.WeaponStats)
local Http=game:GetService("HttpService") local UIS=game:GetService("UserInputService")
local PreviewStyle=require(script.Parent.ArsenalPreviewStyle)
local Theme=require(script.Parent.MenuTheme)
local function copy(v) return Http:JSONDecode(Http:JSONEncode(v)) end
function View.new(parent,options)
 local player,nav=options.Player,options.Navigation local remote=Root.Remotes:WaitForChild("ArsenalCommand")
 local connections={} local alive=true local generation=0 local page="loadouts" local index=1 local slot="primary" local candidate="m4a1" local selectedSlot local inspectedWeapon
 local draft=Config.Default(1) local attachments={} local yaw=-1.4 local pitch=.1 local zoom=1 local dragging local model
 local root=Instance.new("Frame") root.Name="Gunsmith" root.BackgroundTransparency=1 root.Size=UDim2.new(1,-8,0,660) root.Parent=parent
 local self={Root=root} local buttons={} local render,reflow local overview local inspect local selectionView local wholeWeapon=false local popup local openOptions local progression local progressionReward
 local modelCache={} local cacheOrder={} local cacheFolder=Instance.new('Folder') local displayedKey local pageTrail={}
 local function hook(signal,fn) local c=signal:Connect(fn) table.insert(connections,c) return c end
 local function label(name,p,size)
  local t=Instance.new("TextLabel") t.Name=name t.BackgroundTransparency=1 t.TextColor3=Color3.fromRGB(230,242,248) t.TextSize=size or 14 t.Font=Enum.Font.GothamMedium t.TextWrapped=true t.TextXAlignment=Enum.TextXAlignment.Left t.Parent=p return t
 end
 local title=label("Title",root,20) title.Size=UDim2.new(1,0,0,32)
 local notice=label("Notice",root,12) notice.Position=UDim2.fromOffset(0,34) notice.Size=UDim2.new(1,0,0,42) notice.Text=""
local function updateNotice()
 notice.Text=player:GetAttribute("CTFPracticeRange")==true and "Treino · aplicação imediata"  or player:GetAttribute("CrossgroundsMode")=="hub" and "Kit do Conflito" or "Aplicação ao renascer"
end
updateNotice()
table.insert(connections,player:GetAttributeChangedSignal("CTFPracticeRange"):Connect(updateNotice))
 local list=Instance.new("ScrollingFrame") list.Name="CascadeOptions" list.BackgroundTransparency=1 list.BorderSizePixel=0 list.ScrollBarThickness=4 list.AutomaticCanvasSize=Enum.AutomaticSize.Y list.CanvasSize=UDim2.new() list.Parent=root
 local layout=Instance.new("UIListLayout") layout.SortOrder=Enum.SortOrder.LayoutOrder layout.Padding=UDim.new(0,6) layout.Parent=list
 local preview=Instance.new("ViewportFrame") preview.Name="WeaponPreview" preview.BackgroundColor3=Color3.fromRGB(15,23,31) preview.BackgroundTransparency=.15 preview.Ambient=Color3.fromRGB(175,185,200) preview.LightColor=Color3.fromRGB(255,245,228) preview.LightDirection=Vector3.new(-1,-2,-2) preview.Active=true preview.Parent=root
 local camera=Instance.new("Camera") camera.FieldOfView=35 camera.Parent=preview preview.CurrentCamera=camera
 PreviewStyle.Attach(preview)
 local world=Instance.new("WorldModel") world.Parent=preview
 local previewModel=require(script.Parent.ArsenalPreview).new(world)
 local lastStats local lastBase
 local details=label("Statistics",root,13)
 local rotate=Instance.new("TextButton") rotate.Name="RotatePreview" rotate.Text="Girar prévia · analógico direito / arrastar" rotate.TextSize=12 rotate.Font=Enum.Font.GothamMedium rotate.TextColor3=Color3.new(1,1,1) rotate.BackgroundColor3=Color3.fromRGB(33,51,65) rotate.Parent=root
 nav:Connect(rotate,function() nav:Focus(rotate) end)
 rotate:SetAttribute("ConsumesRightStick",true)
 local pins={}
 local overlay=Instance.new("Frame") overlay.Name="MountPoints" overlay.Parent=root
 overlay.BackgroundTransparency=1 overlay.ZIndex=7 overlay.Visible=false
 local function clearPins()
  for _,pin in pins do pin:Destroy() end
  table.clear(pins) overlay.Visible=false
 end
 local function mountPart(key)
  local names={stock="Stock",barrel="Barrel",guard="Handguard"}
  if names[key] then return model:FindFirstChild(names[key]) end
  if key=="magazine" then
   for _,part in model:GetChildren() do
    if part:GetAttribute("ReloadGroup")=="Magazine" and part.Name~="Bullets" and part.Transparency<1 then return part end
   end
  end
 end
 local function partBounds(key)
  if not key then return end
  local lo=Vector3.new(math.huge,math.huge,math.huge) local hi=-lo
  local native=mountPart(key)
  for _,part in model:GetChildren() do
   if part:IsA("BasePart") and part.Transparency<1 and (part:GetAttribute("VisualAttachmentSlot")==key or part==native) then
    local cf=part.CFrame local half=part.Size*.5
    local extent=cf.RightVector:Abs()*half.X+cf.UpVector:Abs()*half.Y+cf.LookVector:Abs()*half.Z
    lo=lo:Min(part.Position-extent) hi=hi:Max(part.Position+extent)
   end
  end
  if lo.X<math.huge then return (lo+hi)*.5,hi-lo end
  local anchor=model.PrimaryPart and model.PrimaryPart:FindFirstChild(key)
  if anchor and anchor:IsA("Attachment") then return anchor.WorldPosition,Vector3.one*.9 end
 end
 local function projectPins()
  if not next(pins) then return end
  overlay.Position=preview.Position overlay.Size=preview.Size overlay.Visible=preview.Visible
  local sz=preview.AbsoluteSize
  local focal=sz.Y/(2*math.tan(math.rad(camera.FieldOfView*.5)))
  local handle=model and model:FindFirstChild("Handle")
  local occupied={}
  for _,key in {"optic","muzzle","underbarrel","magazine","stock","barrel","guard","laser","fireControl","ammunition","mount","auxiliary"} do
   local pin=pins[key] if not pin then continue end
   pin.Visible=false
   if key==selectedSlot and not wholeWeapon then continue end
   if not handle or not preview.Visible or sz.X<1 or sz.Y<1 then continue end
   local pos=partBounds(key)
   if not pos then continue end
   local p=camera.CFrame:PointToObjectSpace(pos)
   if p.Z>=-.01 then continue end
   local x,y=sz.X*.5-p.X*focal/p.Z,sz.Y*.5+p.Y*focal/p.Z
   if x<0 or x>sz.X or y<0 or y>sz.Y then continue end
   local px=math.clamp(x,math.min(20,sz.X/2),math.max(20,sz.X-20))
   local sign=(key=="magazine" or key=="underbarrel" or key=="guard") and 1 or -1
   local py=y
   local gap=math.min(96,sz.Y*.19)
   for i=0,12 do
    local test=y+sign*(gap+math.ceil(i/2)*(i%2==0 and 38 or -38))
    if test<42 or test>sz.Y-42 then continue end
    local free=true
    for _,q in occupied do if math.abs(q.X-px)<34 and math.abs(q.Y-test)<34 then free=false break end end
    if free then py=test break end
   end
   table.insert(occupied,Vector2.new(px,py))
   pin.Visible=true pin.Position=UDim2.fromScale(px/sz.X,py/sz.Y)
   pin.BackgroundColor3=key==selectedSlot and Color3.fromRGB(16,125,134) or Color3.fromRGB(11,27,34)
   local guide=pin.Guide
   local units=preview.Size.Y.Offset/sz.Y
   guide.Size=UDim2.fromOffset(2,math.max(0,math.abs(py-y)*units-14))
   guide.Position=UDim2.new(.5,0,.5,(y-py)*units*.5+(y>py and 7 or -7))
   guide.BackgroundColor3=Color3.fromRGB(112,215,219)
   pin.Caption.Visible=key==selectedSlot or nav:GetFocus()==pin
   pin.Caption.Position=UDim2.new(.5,math.clamp(px,math.min(74,sz.X*.5),math.max(74,sz.X-74))-px,.5,py>y and 32 or -32)
  end
 end
 local function buildPins(categories)
  for _,key in categories do
   local pin=Instance.new("TextButton") pin.Name="Mount_"..key pin.Text="+" pin.TextSize=21 pin.Font=Enum.Font.GothamBold
   pin.TextColor3=Color3.fromRGB(184,255,255) pin.AnchorPoint=Vector2.new(.5,.5)
   pin.Size=UDim2.fromOffset(28,28) pin.ZIndex=8 pin.Visible=false pin.Parent=overlay pin.BackgroundTransparency=.08
   Instance.new("UICorner",pin).CornerRadius=UDim.new(1,0)
   local edge=Instance.new("UIStroke",pin) edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border edge.Color=Color3.fromRGB(93,238,236)
   local guide=Instance.new("Frame") guide.Name="Guide" guide.BorderSizePixel=0 guide.AnchorPoint=Vector2.new(.5,.5)
   guide.BackgroundTransparency=.25 guide.ZIndex=7 guide.Parent=pin
   local cap=label("Caption",pin,15) cap.Text=slotNames[key] or key cap.TextXAlignment=Enum.TextXAlignment.Center
   cap.Size=UDim2.fromOffset(144,30) cap.AnchorPoint=Vector2.new(.5,.5) cap.ZIndex=9
   cap.BackgroundColor3=Color3.fromRGB(9,26,32) cap.BackgroundTransparency=.1
   Instance.new("UICorner",cap).CornerRadius=UDim.new(0,6)
   pins[key]=pin
   pin.MouseEnter:Connect(function() cap.Visible=true end)
   pin.MouseLeave:Connect(function() cap.Visible=key==selectedSlot end)
   local function choose()
    if selectionView and selectedSlot~=key then
     dragging=nil
     selectionView:ChooseSlot(key)
     projectPins()
    end
   end
   pin.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 then choose() end
   end)
   nav:Connect(pin,choose)
  end
 end
 local function positionCamera()
  if not model then return end local cf,size=model:GetBoundingBox()
  local close=false
  if page=="attachments" and not wholeWeapon then
   local center,extent=partBounds(selectedSlot)
   if center then
    cf=CFrame.new(center) size=extent:Max(Vector3.new(.65,.85,.85)) close=true
   end
  end
  local aspect=math.max(.25,preview.AbsoluteSize.X/math.max(1,preview.AbsoluteSize.Y))
  local direction=-CFrame.fromEulerAnglesYXZ(pitch,yaw,0).LookVector
  local basis=CFrame.lookAt(Vector3.zero,-direction) local tangent=math.tan(math.rad(camera.FieldOfView*.5)) local distance=0
  for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
   local p=basis:VectorToObjectSpace(cf:PointToWorldSpace(size*Vector3.new(x,y,z)*.5)-cf.Position)
   distance=math.max(distance,math.abs(p.X)/(tangent*aspect)+p.Z,math.abs(p.Y)/tangent+p.Z)
  end end end
  camera.CFrame=CFrame.lookAt(cf.Position+direction*math.max(.5,distance*(close and 1.27 or 1.12)*zoom),cf.Position)
  PreviewStyle.Aim(preview,camera)
  projectPins()
 end
 local function state() local ok,s=pcall(Http.JSONDecode,Http,player:GetAttribute("CTFArsenalState") or "") return ok and s or {} end
 local requestQueue={} local processing=false local lastRequest=0
 local function request(command,payload,fn,valid,failure)
  table.insert(requestQueue,{command,payload,fn,valid,failure})
  if processing then return end processing=true
  task.spawn(function()
   while alive and #requestQueue>0 do
    local item=table.remove(requestQueue,1)
    if not item[4] or item[4]() then
     task.wait(math.max(0,.16-(os.clock()-lastRequest)))
     if not alive then break end
     if not item[4] or item[4]() then
      local target=remote
      if item[1]=="preview"and game:GetService("RunService"):IsStudio()and player:GetAttribute("StudioInterfaceScenario")then target=Root:FindFirstChild("StudioInterfacePreview")or remote end
      lastRequest=os.clock() local ok,success,message=pcall(target.InvokeServer,target,item[1],item[2])
      if not alive then break end
      if not ok or not success then notice.Text=ok and tostring(message) or "Não foi possível completar a solicitação." if item[5] then item[5]() end elseif item[3] then item[3](message) else notice.Text=tostring(message) end
     end
    end
   end
   processing=false
  end)
 end
 local function showModel(id,configuration)
  generation+=1 local token=generation
  local w = Catalog.Get(id)
  local resolved=Stats.Get(id,configuration)
  local stats = resolved.effectiveGameplayStats
  lastStats=stats lastBase=resolved.baseStats
  if selectionView then
   if page=="attachments" then
    local comparison=copy(attachments)
    if configuration[selectedSlot]==comparison[selectedSlot] then comparison[selectedSlot]=nil end
    lastBase=Stats.Get(id,comparison).effectiveGameplayStats
   end
   selectionView:SetStatistics(lastStats,lastBase)
  end
  details.Text=(w and (w.name.." · "..w.category.."\n"..w.status) or "Variante · somente prévia").."\nDano: "..tostring(stats.damage or "desconhecido").." | Alcance: "..(stats.range and stats.range.." studs" or "desconhecido").."\nPrecisão: "..(stats.spreadDegrees and stats.spreadDegrees.."° de dispersão atual" or "desconhecida").."\nControle: não catalogado | Mobilidade: regra atual preservada\nCadência: "..(stats.rpm and math.floor(stats.rpm+.5).." RPM" or "desconhecida").."\nCapacidade: "..tostring(stats.capacity or "?").." | Recarga: "..(stats.reloadSeconds and stats.reloadSeconds.." s" or "?").."\nEstatísticas efetivas com os acessórios equipados."
  local compare=Stats.Compare(draft[slot.."WeaponId"],id)
  local combat=w and w.combatId and require(game.ReplicatedStorage.KitDefinitions).Weapons[w.combatId]
  local burst=combat and require(Root.BurstFire).Config(combat,configuration and configuration.fireControl=="aug_burst_conversion")
  if burst then details.Text..="\nDisparo: rajada de "..burst.count.." tiros por acionamento." end
  if compare.damage and draft[slot.."WeaponId"]~=id then details.Text..="\nComparação base · dano atual "..compare.damage.current.." → "..compare.damage.candidate.." (acessórios não entram no cálculo)." end
  local parts={id} for key,value in configuration or {} do table.insert(parts,key..'='..value) end table.sort(parts) local cacheKey=table.concat(parts,'|')
  if displayedKey==cacheKey and model and model.Parent==world then positionCamera() return end
  local function display(asset)
   model=previewModel:Show(asset,id,configuration) displayedKey=cacheKey require(Root.WeaponFinishVisual).Apply(model,page=='progression' and progressionReward and progressionReward.finish or 'default') positionCamera()
  end
  if modelCache[cacheKey] and previewModel:HasBase(id) then display(modelCache[cacheKey]) return end
  if modelCache[cacheKey] then modelCache[cacheKey]:Destroy() modelCache[cacheKey]=nil local old=table.find(cacheOrder,cacheKey) if old then table.remove(cacheOrder,old) end end
  task.delay(.12,function()
  if not alive or token~=generation then return end
  request("preview",{weaponId=id,attachments=configuration or {}},function(assetName)
   if token~=generation then return end local cache=player.PlayerGui:WaitForChild("ArsenalPreviewCache",5) local asset=cache and cache:WaitForChild(assetName,5)
   if not alive or token~=generation or not asset then return end
   local clone=previewModel:Capture(asset,id) clone.Parent=cacheFolder modelCache[cacheKey]=clone table.insert(cacheOrder,cacheKey) display(clone)
   while #cacheOrder>4 do local old=table.remove(cacheOrder,1) local value=modelCache[old] modelCache[old]=nil if value then value:Destroy() end end
  end,function() return alive and token==generation end)
  end)
 end
 local function action(text,fn)
  local b=Instance.new("TextButton") b.Name="Option"..(#buttons+1) b:SetAttribute("CascadeDecoration",page=="loadouts") b.LayoutOrder=#buttons+1 b.Text=text b.TextWrapped=true b.Size=UDim2.new(1,-8,0,44) b.BackgroundColor3=Color3.fromRGB(25,42,55) b.BackgroundTransparency=Theme.Style.IsNova()and 1 or 0 b.TextColor3=Color3.fromRGB(230,244,250) b.TextSize=14 b.Font=Enum.Font.GothamMedium b.AutoButtonColor=true b.Parent=list nav:Connect(b,fn) table.insert(buttons,b) return b
 end
 local function clear() clearPins() if progression then preview.Parent=root progression:Destroy() progression=nil end if popup then popup:Destroy() popup=nil end if selectionView then selectionView:Destroy() selectionView=nil end for _,b in buttons do b:Destroy() end buttons={} list.CanvasPosition=Vector2.zero end
 local function open(nextPage,back)
  if nextPage=='loadouts' then table.clear(pageTrail) elseif not back and nextPage~=page then table.insert(pageTrail,page) end
  page=nextPage render() if reflow then reflow() end local target=progression and progression:DefaultFocus() or selectionView and selectionView:DefaultFocus() or buttons[1] if page=='focused' then target=overview:DefaultFocus() end if target then nav:Focus(target) task.delay(.06,function() if alive and target.Parent then nav:Focus(target) end end) end end
 local saveRevision=0
 local function applyDraft(successText,stay)
  saveRevision+=1 local revision=saveRevision local payload={index=index,loadout=copy(draft)}
  request("save",payload,function(message)
   if revision~=saveRevision then return end
   notice.Text=successText or message or "Kit atualizado."
   if stay then if selectionView then selectionView:Refresh() end else open("loadouts") end
  end,nil,function()
   if revision~=saveRevision then return end
   local saved=state().presets and state().presets[payload.index]
   if saved and index==payload.index then
    draft=copy(saved) candidate=draft[slot.."WeaponId"] attachments=copy(draft[slot.."Attachments"] or {})
    if selectionView then selectionView:Refresh() end showModel(candidate,attachments)
   end
  end)
 end
 overview=require(script.Parent.CTFClassOverview).new(root,{
  Navigation=nav,Catalog=Catalog,Stats=Stats,Attachments=Attachments,Options=function() openOptions(index) end,PracticeRange=function() return player:GetAttribute("CTFPracticeRange")==true end,
  Inspect=function(n) inspect(n) end,
		Select = function(key)
   if key=="melee" then open("melee") return end
			slot = key
			candidate = draft[key.."WeaponId"]
			open("weapons")
		end,

		Edit = function(key)
			slot = key
			candidate = draft[key.."WeaponId"]
			attachments = copy(draft[key.."Attachments"] or {})
			selectedSlot = nil
			open("attachments")
		end,
  Preview=function(id,configuration,callback,valid)
   local library=Root:FindFirstChild("LoadoutPreviews") local existing=library and library:FindFirstChild(id)
   if existing then callback(existing) return end
   request("preview",{weaponId=id,attachments=configuration or {}},function(assetName)
    if not valid() then return end local cache=player.PlayerGui:FindFirstChild("ArsenalPreviewCache") local asset=cache and cache:WaitForChild(assetName,3)
    if asset and valid() then callback(asset) end
   end,valid)
  end,
 })
 inspect=function(n)
  index=n draft=copy(state().presets and state().presets[n] or Config.Default(n))
  showModel(draft.primaryWeaponId,draft.primaryAttachments) overview:Inspect(n,draft) overview:RefreshState(state())
 end
	function self:Back()
        if popup then popup:Destroy() popup=nil task.delay(.05,function() if alive then nav:Focus(self:DefaultFocus()) end end) return true end
		if page == "loadouts" then
			return false
		end

		open(table.remove(pageTrail) or "loadouts",true)
		return true
	end

	function self:Cycle(step)
        if selectionView then selectionView:Cycle(step) return end
		index = (index - 1 + step) % math.max(1,#(state().presets or {})) + 1
		draft = copy(
			state().presets and state().presets[index]
				or Config.Default(index)
		)
		if page ~= "loadouts" then
			open("loadouts")
		else
			inspect(index)
		end
	end
 openOptions=function(n)
  if popup then popup:Destroy() popup=nil return end
  index=n local preset=state().presets and state().presets[n] or Config.Default(n)
  popup=require(script.Parent.ClassOptionsView).new(root,{Navigation=nav,Name=preset.name,Close=function() self:Back() end,Action=function(op,name)
   request('manage',{index=n,op=op,name=name},function(message) index=math.min(index,#(state().presets or {1})) notice.Text=message open('loadouts') end)
  end})
 end
 render=function()
  clear() player:SetAttribute('ArsenalFocused',page=='focused') overview.Root.Visible=page=="loadouts" or page=='focused'  title.Text=page=="loadouts" and "CRIAR CLASSE" or "ARMAMENTOS / "..draft.name
  title.Font=Enum.Font.GothamBold title.TextSize=page=="loadouts" and 27 or 20
  notice.TextXAlignment=Enum.TextXAlignment.Left notice.Position=UDim2.fromOffset(0,34) notice.Size=UDim2.new(1,0,0,page=="loadouts" and 24 or 42)
  list.Visible=true
  if page=='progression' then
   if Theme.Style.IsNova() then title.Text='PROGRESSÃO DA ARMA' end
   local Track=require(script.Parent.ProgressionTrackView)
   local Data=require(Root.ProgressionTracks)
   local weapon=Catalog.Get(candidate)
   local categories={{id='all',label='Todas as recompensas'},{id='finish',label='Acabamentos'}}
   for _,key in weapon.slots do table.insert(categories,{id=key,label=Data.Slots[key] or key}) end
   progression=Track.new(root,{
    Accent=require(script.Parent.AccentTheme).Color(),Categories=categories,
    Data=function(category) return Data.Weapon(Career.Get(),candidate,category) end,
    CanEquip=function(reward) if reward.kind=='finish' then return reward.available==true and player:GetAttribute('CrossgroundsMode')=='hub','Volte ao lobby' end return Career.Allows('ctf',reward.id,candidate) end,
    Equip=function(reward,done)
     if reward.kind=='finish' then task.spawn(function()
      local ok,accepted,message=pcall(function() return Root.Remotes.CareerCommand:InvokeServer('finish',{weapon=require(Root.UnlockCatalog).Canonical(candidate),id=reward.finish,mode='ctf'}) end)
      if alive then Career.Refresh() done(ok and accepted and 'Acabamento salvo pelo fluxo de carreira.' or tostring(message or 'Não foi possível equipar.')) end
     end) else
      local a=Attachments[reward.id] if not a or not Compatibility.Check(weapon,a) then done('Montagem indisponível.') return end
      attachments[a.slot]=reward.id draft[slot..'Attachments']=copy(attachments) showModel(candidate,attachments) applyDraft('Acessório equipado.',true) done('Seleção enviada ao Armeiro.')
     end
    end,
    Inspect=function(reward)
     progressionReward=reward
     local configuration=copy(attachments)
     if reward and reward.kind=='attachment' then configuration[reward.slot]=reward.id end
     showModel(candidate,configuration)
     if model then require(Root.WeaponFinishVisual).Apply(model,reward and reward.finish or 'default') end
     if not reward then return end
     if reward.kind=='attachment' then
      local before=Stats.Get(candidate,attachments).effectiveGameplayStats local after=Stats.Get(candidate,configuration).effectiveGameplayStats
      local changes={}
      for _,pair in {{'spreadDegrees','Dispersão'},{'rpm','Cadência'},{'range','Alcance'},{'movementMultiplier','Movimento'}} do local a,b=before[pair[1]],after[pair[1]] if type(a)=='number' and type(b)=='number' and a~=b then table.insert(changes,string.format('%s: %.2f → %.2f',pair[2],a,b)) end end
      return #changes>0 and table.concat(changes,' · ') or 'Este acessório não altera os atributos efetivos desta arma.'
     end
    end,
   })
   progression.Root.Position=UDim2.fromOffset(0,66)
   local trackRoot=progression.Root
   local layoutConnection=trackRoot:GetPropertyChangedSignal('Size'):Connect(function()
    task.defer(function() if alive and progression and progression.Root==trackRoot then reflow() end end)
   end)
   trackRoot.Destroying:Once(function() layoutConnection:Disconnect() end)
   preview.Parent=progression.PreviewArea preview.Position=UDim2.fromScale(0,0) preview.Size=UDim2.fromScale(1,1) preview.Visible=true preview.BackgroundTransparency=1
   list.Visible=false rotate.Visible=false details.Visible=false Career.Refresh()
   return
  end
  if page=='weapons' or page=='attachments' then
   wholeWeapon=false zoom=1
   local accessories=page~='weapons' list.Visible=false
   local w=Catalog.Get(candidate) selectedSlot=selectedSlot or w.slots[1] or 'optic'
   local categories={} local seen={}
   if accessories then
    for _,key in w.slots do
     for _,result in Compatibility.ForSlot(w,Attachments,key) do
      if result.available and not seen[key] then table.insert(categories,key) seen[key]=true break end
     end
    end
   else for _,entry in Catalog.List(slot) do if not seen[entry.category] then seen[entry.category]=true table.insert(categories,entry.category) end end table.sort(categories) end
   if accessories and not seen[selectedSlot] then selectedSlot=categories[1] end
   local category=accessories and selectedSlot or (Catalog.Get(draft[slot..'WeaponId']).category)
   local tools={{'Progressão','XP, níveis e desbloqueios',function() candidate=accessories and candidate or inspectedWeapon or candidate attachments=candidate==draft[slot..'WeaponId'] and copy(draft[slot..'Attachments']) or {} open('progression') end}}
   if accessories then
    table.insert(tools,{'Restaurar','Configuração padrão',function() attachments={} draft[slot.."Attachments"]={} showModel(candidate,attachments) applyDraft("Acessórios removidos.",true) end})
    table.insert(tools,{'Salvar visual','Preset visual existente',function() request('visual',{name=draft.name..'/'..slot,weaponId=candidate,attachments=attachments}) end})
    for name,visual in state().visualPresets or {} do if visual.weaponId==candidate then table.insert(tools,{'Carregar '..name,'Preset visual salvo',function() attachments=copy(visual.attachments) draft[slot.."Attachments"]=copy(attachments) showModel(candidate,attachments) applyDraft("Visual carregado.",true) end}) end end
   end
   title.Text=accessories and 'ACESSÓRIOS' or 'ESCOLHA DE ARMAS'
   selectionView=require(script.Parent.ArsenalSelectionView).new(root,{
    Player=player,Navigation=nav,Accessories=accessories,Categories=categories,Category=category,WeaponName=w.name,WeaponId=candidate,Tools=tools,PreviewEnabled=true,
    Top=function() return parent.AbsoluteSize.X<540 and 62 or 40 end,
    Height=function() local factor=1 local a=parent while a do local scale=a:FindFirstChildOfClass('UIScale') if scale then factor*=scale.Scale end a=a.Parent end return parent.AbsoluteSize.Y/factor-58 end,
    LayoutChanged=function() if reflow then reflow() end end,
    PreviewChanged=function(on) wholeWeapon=on zoom=1 positionCamera() end,
    Entries=function(key)
     local entries={}
    if not accessories then for _,entry in Catalog.List(slot) do if entry.category==key then table.insert(entries,{id=entry.id,name=entry.name,equipped=draft[slot..'WeaponId']==entry.id,available=entry.combatId~=nil,status=draft[slot..'WeaponId']==entry.id and 'Em uso' or entry.combatId and 'Disponível' or 'Somente prévia',description=entry.combatId and entry.category or 'Somente prévia'}) end end
     else
      if selectedSlot~=key then zoom=1 end
      selectedSlot=key table.insert(entries,{id='none',name='Sem acessório',equipped=not attachments[key],available=true,status=not attachments[key] and 'Equipado' or 'Disponível',description='Usar a configuração padrão deste slot.'})
      for _,result in Compatibility.ForSlot(w,Attachments,key) do
       if result.available then
        local a=result.attachment
        table.insert(entries,{id=a.id,name=a.name,equipped=attachments[key]==a.id,status=attachments[key]==a.id and 'Equipado' or 'Disponível',description=a.description or 'Acessório visual compatível.',available=true})
       end
      end
     end
     for _,entry in entries do if entry.id~='none' and entry.available then local allowed,reason=Career.Allows('ctf',entry.id,accessories and candidate or nil) if not allowed then entry.available=false entry.status=reason entry.description=reason end end end
     table.sort(entries,function(a,b)
      if a.available~=b.available then return a.available end
      if a.id=='none' or b.id=='none' then return a.id=='none' and b.id~='none' end
      return a.name<b.name
     end) return entries
    end,
    Inspect=function(entry)
     if not accessories then inspectedWeapon=entry.id showModel(entry.id,entry.equipped and draft[slot..'Attachments'] or {})
     else
      local proposed=copy(attachments)
      proposed[selectedSlot]=entry.id~='none' and entry.id or nil
      showModel(candidate,proposed)
      local comparison=copy(attachments)
      if entry.equipped then comparison[selectedSlot]=nil end
      local baseline=Stats.Get(candidate,comparison).effectiveGameplayStats
      if selectionView then selectionView:SetStatistics(lastStats,baseline) end
     end
    end,
    Select=function(entry)
      if entry.available==false then notice.Text=entry.status return end
      if not accessories then
       local chosen=Catalog.Get(entry.id)
       if not chosen.combatId then notice.Text='Esta arma está disponível apenas para prévia.' return end
       if entry.equipped then return end
       draft[slot..'WeaponId']=entry.id draft[slot..'Attachments']={} candidate=entry.id attachments={}
       showModel(entry.id,{}) applyDraft(chosen.name..' equipado.',true)
      elseif entry.id=='none' or entry.available then
       if entry.equipped then return end
       attachments[selectedSlot]=entry.id~='none' and entry.id or nil
       draft[slot..'Attachments']=copy(attachments)
       showModel(candidate,attachments) applyDraft(entry.id=='none' and 'Acessório removido.' or 'Em uso · '..entry.name,true)
      else notice.Text='Montagem incompatível ou não verificada.' end
    end,
    Custom=function(entry) if entry.available==false then notice.Text=entry.status return end if not accessories then local chosen=Catalog.Get(entry.id) if not chosen or not chosen.combatId then notice.Text='Esta arma está disponível apenas para prévia.' return end draft[slot..'WeaponId']=entry.id draft[slot..'Attachments']={} candidate=entry.id attachments={} showModel(entry.id,{}) applyDraft(chosen.name..' equipado.',true) end end,
    ChangeWeapon=accessories and function() open('weapons') end or nil,
    Apply=nil,
   })
   if accessories then buildPins(categories) showModel(candidate,attachments) elseif lastStats then selectionView:SetStatistics(lastStats,lastBase) end
   return
  end
  if page~="loadouts" and page~="focused" then action("‹ Voltar",function() self:Back() end) end
  if page=="loadouts" or page=="focused" then
   for n=1,#(state().presets or {1,2,3,4,5}) do
    local preset=state().presets and state().presets[n] or Config.Default(n)
    local b=action(preset.name,function() request("save",{index=n,loadout=copy(state().presets and state().presets[n] or preset)}) end)
    overview:StyleRow(b,n,preset)
    nav:SetActions(b,{custom=function() index=n draft=copy(state().presets[n]) open('focused') end,options=function() openOptions(n) end})
   end
   action("Corpo a corpo · personalizar",function() open("melee") end)
   action("Acessórios e itens auxiliares · prévias",function() open("auxiliary") end)
   action("Variantes e conjuntos de peças · prévias",function() open("variants") end)
   inspect(index)
  elseif page=="melee" then
   local kits=require(game.ReplicatedStorage.KitDefinitions)
   for _,id in Config.MeleeOptions do
    local name=kits.Weapons[id].Name
    action(name..(draft.meleeWeaponId==id and " · Equipado" or ""),function()
     draft.meleeWeaponId=id
     showModel(id,{})
     applyDraft(name.." equipado.")
    end)
   end
   showModel(draft.meleeWeaponId,{})
  elseif page=="auxiliary" then
   local sorted={} for _,a in Attachments do table.insert(sorted,a) end table.sort(sorted,function(a,b)return a.name<b.name end)
   for _,a in sorted do action(a.name.." · "..a.status,function() showModel(a.id,{}) end) end
  elseif page=="variants" then
   local sorted={} for _,v in Catalog.Variants do table.insert(sorted,v) end table.sort(sorted,function(a,b)return a.name<b.name end)
   for _,v in sorted do action(v.name.." · somente prévia",function() showModel(v.id,{}) end) end
  end end
	reflow=function()
  local factor=1 local ancestor=parent
  while ancestor do local scale=ancestor:FindFirstChildOfClass("UIScale") if scale then factor*=scale.Scale end ancestor=ancestor.Parent end
  local small=parent.AbsoluteSize.X/factor<620 local height=math.max(170,parent.AbsoluteSize.Y/factor)
  if progression then root.Size=UDim2.new(1,-8,0,progression:Height()+70) preview.Visible=true rotate.Visible=false details.Visible=false positionCamera() return end
  if selectionView then
   title.TextSize=21 notice.TextSize=15
   local stacked=parent.AbsoluteSize.X<540
   notice.TextXAlignment=stacked and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
   notice.Position=stacked and UDim2.fromOffset(0,32) or UDim2.fromOffset(218,0)
   notice.Size=UDim2.new(1,stacked and 0 or -222,0,stacked and 28 or 38)
   local total=selectionView:Layout(math.max(310,parent.AbsoluteSize.X/factor-8)) root.Size=UDim2.new(1,-8,0,total)
   preview.Active=true preview.Visible=selectionView:PreviewVisible() preview.Position=selectionView.PreviewPosition preview.Size=selectionView.PreviewSize preview.ZIndex=3 preview.BackgroundTransparency=1 rotate.Visible=false details.Visible=false positionCamera() return
  end
  if page=="loadouts" or page=="focused" then
   list.Visible=page~="focused" preview.Active=false preview.Visible=true
   local width=math.max(310,parent.AbsoluteSize.X/factor-8)
   local left,x,center,total,offset=overview:Layout(width,page=='focused')
   local neo=Theme.Style.IsNova()
   root.Size=UDim2.new(1,-8,0,total)
   list.Position=UDim2.fromOffset(0,62) list.Size=UDim2.fromOffset(left,offset>0 and (neo and 230 or 194)or 492)
   preview.Position=UDim2.fromOffset(x+center*.23,72+offset) preview.Size=UDim2.fromOffset(center*.75,143)
   preview.ZIndex=3 rotate.ZIndex=3 preview.BackgroundTransparency=1 rotate.Position=UDim2.fromOffset(x+center-182,69+offset) rotate.Size=UDim2.fromOffset(76,28) rotate.TextSize=10 rotate.Text="Girar prévia" rotate.Visible=false
   details.Visible=false positionCamera() return
  end
  preview.Visible=true preview.BackgroundTransparency=.15 preview.ZIndex=1 rotate.ZIndex=1 rotate.Visible=true rotate.Text="Girar prévia · analógico direito / arrastar"
  local previewHeight=small and 150 or math.clamp(height-82,90,280)
  local statHeight=(page=="attachments") and 180 or 0 details.Visible=statHeight>0
  local listY=small and 82+previewHeight+42 or 82 local listHeight=small and 180 or math.max(90,height-82)
  root.Size=UDim2.new(1,-8,0,math.max(listY+listHeight,82+previewHeight+42)+statHeight+8)
  list.Position=UDim2.fromOffset(0,listY) list.Size=small and UDim2.new(1,0,0,listHeight) or UDim2.new(.42,-8,0,listHeight)
  preview.Position=small and UDim2.fromOffset(0,82) or UDim2.new(.43,0,0,82) preview.Size=small and UDim2.new(1,0,0,previewHeight) or UDim2.new(.57,0,0,previewHeight)
  rotate.Position=small and UDim2.fromOffset(0,82+previewHeight+6) or UDim2.new(.43,0,0,82+previewHeight+6) rotate.Size=small and UDim2.new(1,0,0,30) or UDim2.new(.57,0,0,30)
  details.Position=UDim2.fromOffset(0,math.max(listY+listHeight,82+previewHeight+42)+4) details.Size=UDim2.new(1,0,0,statHeight)
  positionCamera()
 end
 hook(parent:GetPropertyChangedSignal("AbsoluteSize"),reflow)
 hook(player:GetAttributeChangedSignal('SettingInterfaceStyle'),reflow)
 hook(preview:GetPropertyChangedSignal("AbsoluteSize"),positionCamera)
 hook(preview:GetPropertyChangedSignal("Visible"),projectPins)
 hook(preview.InputBegan,function(input) if page~='loadouts' and page~='focused' and (input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch) then dragging=input end end)
 hook(UIS.InputEnded,function(input) if dragging==input then dragging=nil end end)
 hook(UIS.InputChanged,function(input) if dragging and (input==dragging or input.UserInputType==Enum.UserInputType.MouseMovement) then yaw-=input.Delta.X*.008 pitch=math.clamp(pitch-input.Delta.Y*.008,-.9,.9) positionCamera() end end)
 hook(preview.InputChanged,function(input) if input.UserInputType==Enum.UserInputType.MouseWheel then zoom=math.clamp(zoom-input.Position.Z*.1,.6,2.5) positionCamera() end end)
 local pinchZoom=1
 hook(UIS.TouchPinch,function(points,scale,_,state)
  local point=points[1] if not point or not root.Visible or not root:IsDescendantOf(player.PlayerGui) then return end
  local pos,size=preview.AbsolutePosition,preview.AbsoluteSize
  if point.X<pos.X or point.Y<pos.Y or point.X>pos.X+size.X or point.Y>pos.Y+size.Y then return end
  if state==Enum.UserInputState.Begin then pinchZoom=zoom elseif state==Enum.UserInputState.Change then zoom=math.clamp(pinchZoom/math.max(.01,scale),.6,2.5) positionCamera() end
 end)
 hook(game:GetService("RunService").RenderStepped,function(dt) if nav:GetFocus()==rotate and UIS.GamepadEnabled then for _,input in UIS:GetGamepadState(Enum.UserInputType.Gamepad1) do if input.KeyCode==Enum.KeyCode.Thumbstick2 and input.Position.Magnitude>.15 then yaw-=input.Position.X*dt*2 pitch=math.clamp(pitch+input.Position.Y*dt,-.9,.9) positionCamera() end end end end)
 function self:ShowProgression(id) if not Catalog.Get(id) then return false end candidate=id attachments=id==draft[slot..'WeaponId'] and copy(draft[slot..'Attachments'] or {}) or {} open('progression') return true end
 function self:DefaultFocus() if progression then return progression:DefaultFocus() end if page=='focused' then return overview:DefaultFocus() end return selectionView and selectionView:DefaultFocus() or buttons[index] or buttons[1] end
 function self:Destroy() if not alive then return end alive=false for _,c in connections do c:Disconnect() end root:Destroy() end
 hook(player:GetAttributeChangedSignal("CTFArsenalState"),function() if page=="loadouts" or page=='focused' then overview:RefreshState(state()) end end)
 root.Destroying:Connect(function() alive=false player:SetAttribute('ArsenalFocused',false) generation+=1 previewModel:Destroy() cacheFolder:Destroy() table.clear(modelCache) for _,c in connections do c:Disconnect() end end)
 hook(Career.Changed,function() if progression then progression:Refresh() end if selectionView then selectionView:Refresh() end end)
 render() reflow() return self
end
return View
