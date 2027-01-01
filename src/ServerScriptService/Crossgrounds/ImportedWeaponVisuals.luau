-- Only geometry and appearance are copied. Imported code is never required or cloned.
local Root=game.ReplicatedStorage.Crossgrounds
local Registry=require(Root.WeaponAssetRegistry) local Catalog=require(Root.WeaponCatalog)
local Attachments=require(Root.AttachmentCatalog) local Config=require(Root.WeaponVisualConfiguration)
local AttachmentEffects=require(Root.AttachmentEffects)
local IronSights=require(Root.IronSightVisibility)
local NativeIrons=require(Root.NativeIronReferences)
local Visuals={}
local Hold=require(Root.WeaponHold)
local GripReferences=require(Root.WeaponGripReferences)
local SMG=require(Root.SMGGunsmith)
local Pilot=require(Root.ArsenalPilot)
local geometryCache={} local geometryOrder={}
-- Palm positions within the normalized grip meshes (left to right, bottom to
-- top, muzzle to receiver). Vertical grips sit in the hand below their clamp.
local foregripPalms={
 foregrips_commando_foregrip=Vector3.new(.22,.30,.60),
 foregrips_merc_foregrip=Vector3.new(.25,.42,.50),
 rialag_foregrips_magpul_afg2=Vector3.new(.22,.28,.58),
 rialag_foregrips_magpul_rvg=Vector3.new(.25,.40,.50),
}
local function pistolOrigin(source,id)
 local names={m1911="Grips",renetti="Default_Grip",m19="17rnd 9mm Para Magazine",x16="13-Round .45 ACP Magazine"}
 local part=source:FindFirstChild(names[id] or "Grip",true)
 if part and not part:IsA("BasePart") then part=part:FindFirstChild("Base") or part:FindFirstChild("Magazine") end
 return part and part:IsA("BasePart") and part
end
local function resolve(id)
 local path=Registry[id] or Attachments[id] and Attachments[id].physicalAssetPath local v=game
 if not path then return end
 for _,name in path do v=v:FindFirstChild(name) if not v then return end end return v
end
local function geometry(source,origin,rotation)
 local model=Instance.new("Model") model.Name=source.Name
 local items=source:GetDescendants() if source:IsA("BasePart") then table.insert(items,source) end
 for partKey,p in items do if p:IsA("BasePart") then
  local copy=p:Clone()
  for _,v in copy:GetDescendants() do if not v:IsA("DataModelMesh") and not v:IsA("SurfaceAppearance") and not v:IsA("Decal") and not v:IsA("Texture") then v:Destroy() end end
  copy.CFrame=rotation*(CFrame.new(origin):Inverse()*p.CFrame)
  copy.Anchored=true copy.CanCollide=false copy.CanTouch=false copy.CanQuery=false copy.Massless=true
  copy:SetAttribute('VisualPartKey',partKey)
  copy:SetAttribute('NativeStock',p.Name:lower():find('stock',1,true)~=nil or p.Parent.Name:lower():find('stock',1,true)~=nil)
  local path=p:GetFullName():lower()
  copy:SetAttribute('IronSightPart',IronSights.IsSourcePart(p,source))
  if source:GetFullName():find(".PISTOLS.",1,true) then
   local parentName=p.Parent.Name:lower() local name=p.Name:lower()
   if p.Parent~=source and parentName:find('speedloader',1,true) then copy:SetAttribute('ReloadGroup','Speedloader') copy:SetAttribute('ReloadOnly',true) copy.Transparency=1 copy:SetAttribute('ReloadVariant',parentName:find('snakeshot',1,true) and 'Snakeshot' or 'Standard')
   elseif parentName:find('magazine',1,true) or name=='magazine' then copy:SetAttribute('ReloadGroup','Magazine')
   elseif name=='cylinder' or name=='rod' or name=='rod part' then copy:SetAttribute('ReloadGroup','Cylinder')
   elseif parentName=='slide' or name=='slide' or name=='slide part' then copy:SetAttribute('ReloadGroup','Slide') end
  elseif path:find("magazine") then copy:SetAttribute("ReloadGroup","Magazine") elseif path:find("bolt") or path:find("slide") or path:find("charging handle") then copy:SetAttribute("ReloadGroup","Slide") end
  copy.Parent=model
 end end return model
end
-- A bounded cache of sanitized, normalized geometry. No imported code is retained.
local function cachedGeometry(key,source,origin,yawDegrees)
 local template=geometryCache[key]
 if not template then
  template=geometry(source,origin,CFrame.Angles(0,math.rad(yawDegrees or -90),0))
  geometryCache[key]=template table.insert(geometryOrder,key)
  if #geometryOrder>24 then local old=table.remove(geometryOrder,1) geometryCache[old]:Destroy() geometryCache[old]=nil end
 end
 return template:Clone()
end
local function attach(parent,name,cf) local a=Instance.new("Attachment") a.Name=name a.CFrame=cf a.Parent=parent return a end
local function mountNativeIrons(handle,id)
 local iron=NativeIrons[id]
 if iron then
  attach(handle,"IronRear",CFrame.new(iron[1]))
  attach(handle,"IronFront",CFrame.new(iron[2]))
 end
end
local assemble
function Visuals.Build(id,configuration)
 local weapon=Catalog.Get(id) local source=resolve(id)
 if Pilot.IsLegacy(id) and weapon then
  local factory=require(game.ServerScriptService.MainGameScript.GameManager.WeaponFactory)
  local tool=factory:Create(weapon.combatId)
  local native=tool.Handle
  local model=geometry(tool,native.Position,CFrame.identity)
  model.Name=id
  local handle=model.Handle model.PrimaryPart=handle
  for _,point in native:GetChildren() do
   if point:IsA("Attachment") then point:Clone().Parent=handle end
  end
  tool:Destroy()
  local rear=model:FindFirstChild("RearSight")
  if rear then
   -- Open a notch in the legacy solid rear block.
   rear.Size=Vector3.new(.24,.08,.16)
   rear.Position-=Vector3.new(0,.05,0)
   for _,side in {-1,1} do
    local ear=rear:Clone()
    ear.Name="RearSightPost"..side
    ear.Size=Vector3.new(.066,.10,.16)
    ear.Position+=Vector3.new(side*.087,.09,0)
    ear.Parent=model
   end
  end
  mountNativeIrons(handle,id)
  return assemble(model,handle,id,weapon,Vector3.zero,configuration)
 end
 if not weapon then source=resolve(id) end
 if not source then
  local templates=Root:FindFirstChild("LoadoutPreviews") local old=templates and templates:FindFirstChild(weapon and weapon.assetId or id)
  return old and old:Clone() or nil,"Asset indisponível."
 end
 local cf,size if source:IsA("Model") then cf,size=source:GetBoundingBox() elseif source:IsA("BasePart") then cf,size=source.CFrame,source.Size else
  local temporary=geometry(source,Vector3.zero,CFrame.new())
  if #temporary:GetChildren()==0 then temporary:Destroy() return nil,"Modelo sem geometria." end
  cf,size=temporary:GetBoundingBox() temporary:Destroy()
 end
 local pistol=weapon and weapon.category=="PISTOLS"
 local grip=pistol and pistolOrigin(source,id) or source:FindFirstChild("Grip",true)
 local origin=grip and grip:IsA("BasePart") and grip.Position or cf.Position
 local gripOrigin,supportPosition=GripReferences.Resolve(source,id)
 if gripOrigin then origin=gripOrigin end
 local model=cachedGeometry(gripOrigin and id..":gripReferences1" or id,source,origin) model.Name=id
 if id=="kar98k" then
  for _,p in model:GetChildren() do
   if p.Name=="Clip" or p.Name=="Bullet" then
    p:SetAttribute("ReloadGroup","Clip") p:SetAttribute("ReloadOnly",true) p.Transparency=1
   end
  end
 end
 if #model:GetChildren()==0 then model:Destroy() return nil,"Modelo vazio." end
 local handle=Instance.new("Part") handle.Name="Handle" handle.Size=Vector3.new(.2,.5,.25) handle.Transparency=1 handle.Anchored=true handle.CanCollide=false handle.CanTouch=false handle.CanQuery=false handle.Parent=model model.PrimaryPart=handle
 attach(handle,"RightHandGrip",CFrame.Angles(-math.pi/2,0,0))
 attach(handle,"SupportGrip",(pistol and CFrame.new(-.22,-.08,-.04) or CFrame.new(-.15,.45,-2.2))*CFrame.Angles(-math.pi/2,0,math.pi/2))
 if supportPosition then
  handle.SupportGrip.Position=CFrame.Angles(0,-math.pi/2,0):PointToWorldSpace(supportPosition-origin)
 end
 attach(handle,"Muzzle",CFrame.new(0,.8,-4.12))
 if pistol then
  local barrel=source:FindFirstChild("Barrel",true)
  if barrel and barrel:IsA("BasePart") then
   local minZ=math.huge local center=CFrame.Angles(0,-math.pi/2,0):PointToWorldSpace(barrel.Position-origin)
   for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
    local corner=barrel.CFrame:PointToWorldSpace(barrel.Size*Vector3.new(x,y,z)*.5)
    minZ=math.min(minZ,CFrame.Angles(0,-math.pi/2,0):PointToWorldSpace(corner-origin).Z)
   end end end
   handle.Muzzle.CFrame=CFrame.new(center.X,center.Y,minZ)
  end
  if id=='magnum_357' then
   local cylinder=model:FindFirstChild('Cylinder')
   if cylinder then
    attach(handle,'ReloadPivot_Cylinder',CFrame.new(cylinder.Position)) attach(handle,'ReloadPivot_Speedloader',CFrame.new(cylinder.Position))
    local loader=source:FindFirstChild('.357 Speedloader') local core=loader and loader:FindFirstChild('Speedloader')
    local loaderOrigin=core and CFrame.Angles(0,-math.pi/2,0):PointToWorldSpace(core.Position-origin)
    for _,part in model:GetChildren() do if part:IsA('BasePart') and part:GetAttribute('ReloadGroup')=='Speedloader' then
     if part:GetAttribute('ReloadVariant')=='Snakeshot' then part:Destroy()
     elseif loaderOrigin then part.CFrame=CFrame.new(cylinder.Position+Vector3.new(-.14,0,.22)-loaderOrigin)*part.CFrame end
    end end
   end
  end
 end
 if id=="m4a1" then
  attach(handle,"optic",CFrame.new(0,1.12,-.9)) attach(handle,"muzzle",CFrame.new(0,.8,-4.12)) attach(handle,"underbarrel",CFrame.new(0,.62,-2.4))
  local top
  for _,p in model:GetChildren() do if p:IsA("BasePart") and p:GetAttribute("ReloadGroup")=="Magazine" and p.Name=="Bullets" and (not top or p.Position.Y>top.Y) then top=p.Position end end
  if top then attach(handle,"magazine",CFrame.new(top)) end
 elseif id=="ax_50" then
   local bullet=model:FindFirstChild("Bullet",true)
   if bullet then
    attach(handle,"magazine",CFrame.new(bullet.Position))
   end
   local stock=model:FindFirstChild("Stock")
   if stock then attach(handle,"stock",CFrame.new(stock.Position-Vector3.new(0,0,stock.Size.X*.5))) end
   local muzzleZ=-7.29
   local nativeMuzzle=model:FindFirstChild("Muzzle")
   if nativeMuzzle and nativeMuzzle:IsA("BasePart") then
    muzzleZ=math.huge
    for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do
     muzzleZ=math.min(muzzleZ,nativeMuzzle.CFrame:PointToWorldSpace(nativeMuzzle.Size*Vector3.new(x,y,z)*.5).Z)
    end end end
   end
   local shotMuzzle=handle:FindFirstChild("Muzzle") if shotMuzzle then shotMuzzle.CFrame=CFrame.new(0,.79,muzzleZ) end
   attach(handle,"optic",CFrame.new(0,1.45,-1.6)) attach(handle,"muzzle",CFrame.new(0,.79,muzzleZ)) attach(handle,"barrel",CFrame.new(0,.79,-7.29)) attach(handle,"underbarrel",CFrame.new(0,.278,-3.1))
 end
 SMG.Mount(model,handle,id)
 if id=="as_val" then
  -- The integrated suppressor has a rear leaf but lacks a usable front post.
  local post=Instance.new("Part")
  post.Name="Front Sight" post.Size=Vector3.new(.045,.13,.075)
  post.CFrame=CFrame.new(0,.793,-4.27) post.Color=Color3.fromRGB(42,45,47) post.Material=Enum.Material.Metal
  post.Anchored=true post.CanCollide=false post.CanQuery=false post.CanTouch=false post.Massless=true
  post:SetAttribute("IronSightPart",true) post.Parent=model
  attach(handle,"IronRear",CFrame.new(0,.860,-2.10))
  attach(handle,"IronFront",CFrame.new(0,.860,-4.27))
 end
 mountNativeIrons(handle,id)
 return assemble(model,handle,id,weapon,origin,configuration)
end
local function fitNative(model,handle,slot,scale)
 if slot=="magazine" then
  for _,p in model:GetChildren() do
   if p:GetAttribute("ReloadGroup")=="Magazine" and p.Name~="Bullets" then
    local delta=p.Size.Y*(scale-1)
    p.Size+=Vector3.new(0,delta,0)
    p.Position-=Vector3.new(0,delta*.5,0)
    return true
   end
  end
 elseif slot=="stock" then
  local stock=model:FindFirstChild("Stock")
  if not stock then return false end
  for _,p in model:GetChildren() do
   if p==stock or p.Name=="Stock Details" then
    p.Size*=Vector3.new(1,1,scale)
    p.Color=scale>1 and Color3.fromRGB(66,68,62) or Color3.fromRGB(54,61,68)
   end
  end
  return true
 elseif slot=="guard" then
  local guard=model:FindFirstChild("Handguard")
  if guard then
   guard.Size*=Vector3.new(1,1,scale)
   guard.Color=Color3.fromRGB(59,66,61)
   return true
  end
 elseif slot=="barrel" then
  local barrel=model:FindFirstChild("Barrel")
  if barrel then
   local delta=barrel.Size.X*(scale-1)
   barrel.Size+=Vector3.new(delta,0,0)
   barrel.Position-=Vector3.new(0,0,delta*.5)
   for _,point in {handle.Muzzle,handle.muzzle} do point.Position-=Vector3.new(0,0,delta) end
   return true
  end
 end
 return false
end
assemble=function(model,handle,id,weapon,origin,configuration)
 if weapon then
  local clean,err=Config.Validate(id,configuration or {},false) if not clean then model:Destroy() return nil,err end
  Pilot.Mount(model,handle,id,clean)
  local slots={} for slot in clean do table.insert(slots,slot) end
  table.sort(slots,function(a,b) if a=="barrel" then return b~="barrel" elseif b=="barrel" then return false end return a<b end)
  for _,slot in slots do local attachmentId=clean[slot]
   if Attachments[attachmentId].nativeScale then
    if not fitNative(model,handle,slot,Attachments[attachmentId].nativeScale) then model:Destroy() return nil,"Peça nativa ausente." end
   elseif not Attachments[attachmentId].functionalBurst and not Attachments[attachmentId].functionalAutomatic then
   local src=resolve(attachmentId) local mount=handle:FindFirstChild(slot)
   if not src or not mount then model:Destroy() return nil,"Ponto de montagem ausente." end
   local bound=src:IsA("Model") and select(1,src:GetBoundingBox()) or src.CFrame
   local accessory=cachedGeometry(attachmentId,src,slot=="barrel" and id=="ax_50" and origin or bound.Position,Attachments[attachmentId].geometryYawDegrees)
    local visualScale=Attachments[attachmentId].visualScale or 1
    if visualScale~=1 then accessory:ScaleTo(visualScale) end
   local ac,sz=accessory:GetBoundingBox()
   local anchor=slot=="optic" and ac.Position-Vector3.new(0,sz.Y*.5,0) or slot=="underbarrel" and ac.Position+Vector3.new(0,sz.Y*.5,0) or ac.Position+Vector3.new(0,0,sz.Z*.5)
   local referenceName=Attachments[attachmentId].mountReferencePart
   if referenceName and (slot=="optic" or slot=="underbarrel") then
    local reference=accessory:FindFirstChild(referenceName)
    if not reference then model:Destroy() accessory:Destroy() return nil,"Accessory mounting reference missing." end
    local bottom,top=SMG.Bounds({reference})
    anchor=Vector3.new(reference.Position.X,slot=="optic" and bottom.Y or top.Y,reference.Position.Z)
   end
   local smg=table.find(SMG.Ids,id)~=nil
   local pilotBarrel=Pilot.BarrelWeapons[id] and slot=="barrel"
   if pilotBarrel then
    local barrel=accessory:FindFirstChild("Barrel")
    local _,hi=SMG.Bounds({barrel})
    anchor=Vector3.new(barrel.Position.X,barrel.Position.Y,hi.Z)
     if id=="cr_56_amax" then
      -- Fit the rear lip of the handguard to the receiver seam.
      local _,guardRear=SMG.Bounds({accessory.Handguard})
      local _,receiverJoint=SMG.Bounds({model["Rail Covers"]})
      anchor=Vector3.new(barrel.Position.X,accessory.Muzzle.Position.Y,guardRear.Z)
      mount.Position=Vector3.new(0,model.Muzzle.Position.Y,receiverJoint.Z)
     end
   elseif (smg or weapon.mountPoints and weapon.mountPoints.muzzle=="MuzzleThread") and slot=="muzzle" or smg and slot=="barrel" then
    local lo,hi=SMG.Bounds(accessory:GetChildren())
    anchor=Vector3.new(ac.Position.X,ac.Position.Y,hi.Z)
   end
   if slot=="magazine" then
    local spec=Attachments[attachmentId]
    if spec.alignmentMode=="Top" then
     anchor=ac.Position+Vector3.new(0,sz.Y*.5-(spec.insertionHeight or 0),0)
    else
     local alignment=accessory:FindFirstChild(spec.alignmentPart)
     if not alignment then model:Destroy() accessory:Destroy() return nil,"Magazine insertion reference missing." end
     anchor=alignment.Position
    end
    for _,native in model:GetChildren() do if native:IsA("BasePart") and not native:GetAttribute("VisualAttachmentId") and native:GetAttribute("ReloadGroup")=="Magazine" then native.Transparency=1 end end
    if smg and id=="aug" then local adapter=model:FindFirstChild("Conversion") if adapter then adapter.Transparency=1 end end
   elseif Attachments[attachmentId].alignmentMode=="Front" then
    -- The source long axis is X, rotated into -Z by normalized geometry.
    local front=math.huge
    for _,p in accessory:GetChildren() do if p:IsA("BasePart") then
     for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
      front=math.min(front,p.CFrame:PointToWorldSpace(p.Size*Vector3.new(x,y,z)*.5).Z)
     end end end
    end end
    anchor=Vector3.new(ac.Position.X,ac.Position.Y,front)
    if referenceName then
     local reference=accessory:FindFirstChild(referenceName)
     if not reference then model:Destroy() accessory:Destroy() return nil,"Stock mounting reference missing." end
     anchor=reference.Position
    end
    for _,native in model:GetChildren() do if native:IsA("BasePart") and not native:GetAttribute("VisualAttachmentId") and (native.Name=="Stock" or native:GetAttribute("NativeStock")) then native.Transparency=1 end end
   elseif slot=="barrel" then
    for _,native in model:GetChildren() do if native:IsA("BasePart") and not native:GetAttribute("VisualAttachmentId") and (native.Name=="Barrel" or native.Name=="Barrel Main" or native.Name=="Muzzle" or attachmentId=="barrels_ax_50_heavy" and native.Name=="Rails") then native.Transparency=1 end end
    local muzzle=accessory:FindFirstChild("Muzzle")
    if pilotBarrel then
     for _,name in {"Handguard","Rail Covers"} do local part=model:FindFirstChild(name) if part then part.Transparency=1 end end
    elseif muzzle and id=="ax_50" then
     local minZ=math.huge
     for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do minZ=math.min(minZ,muzzle.CFrame:PointToWorldSpace(muzzle.Size*Vector3.new(x,y,z)*.5).Z) end end end
     handle.muzzle.CFrame=CFrame.new(muzzle.Position.X,muzzle.Position.Y,minZ) handle.Muzzle.CFrame=handle.muzzle.CFrame
    end
   end
				-- Ajustes individuais de montagem.
				local spec = Attachments[attachmentId]

				-- Preferência para ajustes específicos de cada arma.
				local perWeapon = spec.mountAdjustments
				local adjustment =
					(perWeapon and perWeapon[id])
					or spec.mountAdjustment

				-- Compatibilidade com o sistema antigo.
				if typeof(adjustment) ~= "CFrame" then
					adjustment = CFrame.Angles(
						0,
						math.rad(spec.mountYawDegrees or 0),
						0
					)
				end
   if slot=="muzzle" and spec.replacesMuzzle then
    local native
    if clean.barrel then native=model:FindFirstChild("Accessory_"..clean.barrel.."_Muzzle") end
    native=native or model:FindFirstChild("Muzzle") or model:FindFirstChild("Flash Hider")
    if native and native:IsA("BasePart") and native.Transparency<1 then
     local _,rear=SMG.Bounds({native})
     mount.Position=Vector3.new(native.Position.X,native.Position.Y,rear.Z)
     native.Transparency=1
    end
    local tip=SMG.Bounds(accessory:GetChildren())
    handle.Muzzle.Position=(mount.CFrame*adjustment):PointToWorldSpace(Vector3.new(anchor.X,anchor.Y,tip.Z)-anchor)
   end
   local palm=slot=="underbarrel" and foregripPalms[attachmentId]
   if palm then
    local visible={}
    for _,p in accessory:GetChildren() do
     if p:IsA("BasePart") and p.Transparency<1 then table.insert(visible,p) end
    end
    if #visible>0 then
     local lo,hi=SMG.Bounds(visible)
     local contact=lo+(hi-lo)*palm
     handle.SupportGrip.Position=(mount.CFrame*adjustment):PointToWorldSpace(contact-anchor)
    end
   end
   for _,p in accessory:GetChildren() do if p:IsA("BasePart") then
						if slot ~= "barrel" or smg or pilotBarrel then
							p.CFrame =
								mount.WorldCFrame
								* adjustment
								* CFrame.new(-anchor)
								* p.CFrame
						end
    if attachmentId=="smg_uzi_unfolded_stock" and p.Name=="Unfolded Stock" then p.Transparency=0 end
     if slot=="magazine" then p:SetAttribute("ReloadGroup","Magazine") end p.Name="Accessory_"..attachmentId.."_"..p.Name p:SetAttribute("VisualAttachmentId",attachmentId) p:SetAttribute("VisualAttachmentSlot",slot) p.Parent=model end end accessory:Destroy()
   if (smg or pilotBarrel) and slot=="barrel" then
    local parts={} for _,p in model:GetChildren() do if p:IsA("BasePart") and p:GetAttribute("VisualAttachmentId")==attachmentId then table.insert(parts,p) end end
    local lo,hi=SMG.Bounds(parts) local front=Vector3.new((lo.X+hi.X)*.5,(lo.Y+hi.Y)*.5,lo.Z)
    local muzzle=model:FindFirstChild("Accessory_"..attachmentId.."_Muzzle")
     if muzzle then
      local muzzleMin=SMG.Bounds({muzzle})
      front=Vector3.new(muzzle.Position.X,muzzle.Position.Y,muzzleMin.Z)
     end
     handle.Muzzle.Position=front handle.muzzle.Position=front
     local replacement=model:FindFirstChild("Accessory_"..attachmentId.."_Front Sight")
     local nativeSight=model:FindFirstChild("Front Sight")
     if replacement and nativeSight and handle:FindFirstChild("IronFront") then
      handle.IronFront.Position+=replacement.Position-nativeSight.Position
      nativeSight.Transparency=1
      nativeSight:SetAttribute("IronSightOriginalTransparency",1)
      if clean.optic then replacement.Transparency=1 end
     elseif id=="cr_56_amax" then
      local barrel=model:FindFirstChild("Accessory_"..attachmentId.."_Barrel")
      handle.IronFront.Position=barrel.Position+Vector3.new(0,.229,0)
     end
    if pilotBarrel then
     local guard=model:FindFirstChild("Accessory_"..attachmentId.."_Handguard")
     if guard then
      local bottom=SMG.Bounds({guard})
      handle.underbarrel.Position=Vector3.new(0,bottom.Y,guard.Position.Z)
     end
    end
   end
   if slot=="underbarrel" and (smg or weapon.category=="ASSAULT RIFLES") then
    if not palm then
     local parts={} for _,p in model:GetChildren() do if p:IsA("BasePart") and p:GetAttribute("VisualAttachmentId")==attachmentId then table.insert(parts,p) end end
     local lo,hi=SMG.Bounds(parts) handle.SupportGrip.Position=(lo+hi)*.5
    end
    if id=="aug" then local native=model:FindFirstChild("Grip") if native then native.Transparency=1 end end
   end
   if slot=="optic" then for _,p in model:GetChildren() do if p:IsA('BasePart') and not p:GetAttribute('VisualAttachmentId') and id=="ax_50" and (p.Name:find("Scope",1,true) or p.Name=="Lens" or p.Name=="Stand") then p.Transparency=1 end end end
   end
  end
 end
 -- Align the whole optic after barrel/muzzle changes, including third-person and previews.
 if configuration and configuration.optic and handle:FindFirstChild("Muzzle") then
  for _,lens in model:GetChildren() do
   if lens:GetAttribute("VisualAttachmentSlot")=="optic" and lens.Name:find("Lens",1,true) then
    local dx=handle.Muzzle.WorldPosition.X-lens.Position.X
    for _,part in model:GetChildren() do
     if part:GetAttribute("VisualAttachmentSlot")=="optic" then part.Position+=Vector3.new(dx,0,0) end
    end
    break
   end
  end
 end
 IronSights.Apply(model,configuration~=nil and configuration.optic~=nil)
 model:SetAttribute("VisualWeaponId",id) return model
end
function Visuals.Apply(tool,id,configuration)
 local weapon=Catalog.Get(id) if not weapon or weapon.sourcePack=="Crossgrounds" and not Pilot.IsLegacy(id) then return tool end
 local model,err=Visuals.Build(id,configuration) if not model then return nil,err end
 local handle=tool:FindFirstChild("Handle") if not handle then model:Destroy() return nil,"Handle ausente." end
 local original=handle.CFrame
 for _,v in tool:GetChildren() do if v:IsA("BasePart") and v~=handle then v:Destroy() end end
 for _,name in {"IronRear","IronFront"} do
  local old=handle:FindFirstChild(name)
  if old then old:Destroy() end
 end
 for _,v in model.Handle:GetChildren() do if v:IsA("Attachment") then local old=handle:FindFirstChild(v.Name) if old then old:Destroy() end v:Clone().Parent=handle end end
 for _,p in model:GetChildren() do if p:IsA("BasePart") and p~=model.Handle then
  p.CFrame=original*p.CFrame p.Anchored=false p.Parent=tool
  local joint=Instance.new("Motor6D") joint.Name=p:GetAttribute("ReloadGroup") or "VisualPart" joint.Part0=handle joint.Part1=p joint.C0=original:ToObjectSpace(p.CFrame) joint.Parent=p
 end end
 local applied,why=AttachmentEffects.Apply(tool,id,configuration) if not applied then model:Destroy() return nil,why end
 tool:SetAttribute("OpticalAttachmentId",configuration and configuration.optic)
 tool:SetAttribute("BurstConversion",id=="aug" and configuration and configuration.fireControl=="aug_burst_conversion" or false)
 tool.Name=weapon.name tool.ToolTip=weapon.name.." · adaptação visual; regras atuais preservadas"
 tool:SetAttribute("VisualWeaponId",id) tool:SetAttribute("VisualConfiguration",game.HttpService:JSONEncode(configuration or {})) tool:SetAttribute("TwoHanded",true) tool:SetAttribute("PistolPose",Hold.IsPistol(tool))
 model:Destroy() return tool
end
return Visuals
