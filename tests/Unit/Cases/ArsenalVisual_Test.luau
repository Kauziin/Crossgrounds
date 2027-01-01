return function(t)
 local Root=game.ReplicatedStorage.Crossgrounds
 local Catalog=require(Root.WeaponCatalog) local Config=require(Root.WeaponVisualConfiguration)
 local Stats=require(Root.WeaponStats) local A=require(Root.AttachmentCatalog)
 local Visual=require(game.ServerScriptService.Crossgrounds.ImportedWeaponVisuals)
 t.test("rifle stocks, native magazines and preview restoration",function()
  local Preview=require(game.StarterPlayer.StarterPlayerScripts.ArsenalPreview)
  local world=Instance.new("WorldModel")
  local view=Preview.new(world)
  for id,sizes in {ak_47={20},scar_h={15,25},fal={15,30}} do
   local original
   for _,capacity in sizes do
    local mag=id.."_mag_"..capacity
    local cfg={stock=id.."_stock",magazine=mag}
    t.expect.equal(Stats.Get(id,cfg).effectiveGameplayStats.capacity,capacity)
    t.expect.falsy(Config.Validate(id,{stock=id=="fal" and "scar_h_stock" or "fal_stock"},true))
    for _,selection in {{},cfg,{}} do
     local model=assert(Visual.Build(id,selection))
     local snapshot=view:Capture(model,id)
     local shown=view:Show(snapshot,id,selection)
     original=original or shown.Stock.Size
     t.expect.equal(shown.Stock.Size,model.Stock.Size)
     t.expect.equal(shown.Stock.Size==original,selection.stock==nil)
     snapshot:Destroy() model:Destroy()
    end
   end
  end
  view:Destroy() world:Destroy()
 end)
 t.test("physical attachment lenses stay on the bore axis",function()
  for key in require(Root.SightDefinitions).Optics do
   for _,id in A[key].compatible do
    local model=assert(Visual.Build(id,{optic=key}))
    local aligned=false
    for _,p in model:GetChildren() do
     if p:GetAttribute("VisualAttachmentId")==key and p.Name:find("Lens",1,true) then
      aligned=math.abs(p.Position.X-model.Handle.Muzzle.WorldPosition.X)<.0001
      break
     end
    end
    model:Destroy()
    assert(aligned,id.." / "..key)
   end
  end
 end)
 t.test("native magazine capacities and suppressors",function()
  local effects=require(Root.AttachmentEffects)
  for _,id in {"oden","as_val"} do
   for _,size in {15,30} do
    local cfg={magazine=id.."_mag_"..size}
    if id=="oden" then cfg.guard="oden_guard" cfg.barrel="oden_long" cfg.muzzle="suppressors_monolithic_suppressor" end
    local model=assert(Visual.Build(id,cfg))
    model:Destroy()
    t.expect.equal(Stats.Get(id,cfg).effectiveGameplayStats.capacity,size)
    t.expect.truthy(effects.Configuration(id,cfg).suppressed)
   end
  end
  t.expect.falsy(effects.Configuration("oden",{}).suppressed)
  t.expect.falsy(Config.Validate("as_val",{magazine="oden_mag_30"},true))
 end)
 t.test("primary and pistol are independently validated",function() t.expect.truthy(Config.Loadout(Config.Default(1))) end)
 t.test("legacy melee is preserved and cannot become a third firearm",function()
  local d=Config.Default(1) d.meleeWeaponId="Knife" t.expect.equal(Config.Loadout(d).meleeWeaponId,"Knife")
  d.meleeWeaponId="Rifle" t.expect.falsy(Config.Loadout(d))
 end)
 t.test("preview-only weapons cannot be equipped",function() local d=Config.Default(1) d.primaryWeaponId="riot_shield" t.expect.falsy(Config.Loadout(d)) end)
 t.test("a rifle cannot occupy the pistol slot",function() local d=Config.Default(1) d.secondaryWeaponId="m4a1" t.expect.falsy(Config.Loadout(d)) end)
 t.test("cross-weapon attachments and fake slots are rejected",function()
  t.expect.falsy(Config.Validate("m1911",{optic="optics_g_i_mini_reflex"},true))
  t.expect.falsy(Config.Validate("m4a1",{ammunition="suppressors_monolithic_suppressor"},true))
 end)
 t.test("Commando affects spread without changing damage or capacity",function()
  local before=Stats.Get("m4a1").effectiveGameplayStats
  t.expect.truthy(Config.Validate("m4a1",{optic="optics_g_i_mini_reflex",muzzle="suppressors_monolithic_suppressor",underbarrel="foregrips_commando_foregrip"},true))
  local after=Stats.Get("m4a1",{underbarrel="foregrips_commando_foregrip"}).effectiveGameplayStats
  t.expect.equal(after.spreadDegrees,before.spreadDegrees*.6)
  t.expect.equal(after.damage,before.damage) t.expect.equal(after.capacity,before.capacity)
 end)
 t.test("sanitized visuals keep moving groups without imported scripts",function()
  local model=assert(Visual.Build("m4a1",{optic="optics_g_i_mini_reflex"})) local groups=0
  for _,v in model:GetDescendants() do
   t.expect.falsy(v:IsA("LuaSourceContainer") or v:IsA("RemoteEvent"))
   if v:IsA("BasePart") then t.expect.falsy(v.CanCollide or v.CanQuery) if v:GetAttribute("ReloadGroup") then groups+=1 end end
  end
  t.expect.truthy(groups>0) t.expect.truthy(model.Handle.Muzzle and model.Handle.RightHandGrip and model.Handle.SupportGrip) model:Destroy()
 end)
 t.test("Arena pistol cosmetics remain independent",function()
  local tool=require(game.ServerScriptService.MainGameScript.GameManager.WeaponFactory):Create("ArenaPistol","Magnum")
  t.expect.equal(tool:GetAttribute("CosmeticId"),"Magnum") t.expect.equal(tool:GetAttribute("VisualWeaponId"),nil) tool:Destroy()
 end)
 t.test("MW replaces external duplicates without losing attachment variants",function()
  for _,id in {"m4a1","mp7","725","fal","pkm"} do t.expect.equal(Catalog.Get(id).sourcePack,"mw2019") end
  for _,id in {"suppressors_monolithic_suppressor","foregrips_commando_foregrip","barrels_ax_50_extended","barrels_ax_50_heavy"} do t.expect.truthy(A[id] and A[id].physicalAssetPath) end
 end)
 t.test("legacy primary choices and preview melee occupy different lists",function()
  for _,v in Catalog.List("primary") do t.expect.falsy(v.category=="PISTOLS" or v.category=="MELEE") end
  t.expect.truthy(#Catalog.List("melee")>=32)
 end)
end
