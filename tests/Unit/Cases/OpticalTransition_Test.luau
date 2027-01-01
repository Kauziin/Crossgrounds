return function(t)
 local root=game.ReplicatedStorage.Crossgrounds
 local ADS=require(root.ADSTransition)
 local Spring=require(root.WeaponRecoil)
 local weapons=require(game.ReplicatedStorage.KitDefinitions).Weapons
 local e=t.expect
 t.test("a short trigger tap never removes the glass",function()
  for _,fps in {30,60,144} do
   local p=ADS.Advance(0,true,1/fps,2)
   e.equal(ADS.Sample(p).lens,0)
   e.equal(ADS.Advance(p,false,1/fps,2),0)
  end
 end)
 t.test("eye travel reverses without losing both reticles",function()
  local last=0
  for i=0,100 do
   local distance=3-2.5*i/100
   local approach=ADS.Proximity(Vector3.new(0,0,-distance),3,.5,1)
   local a=ADS.Sample(1,nil,approach)
   e.truthy(a.lens>=last and math.abs(a.hip+a.reticle-1)<.0001)
   if i<=50 then e.equal(a.lens,0) end
   last=a.lens
  end
  e.equal(last,1)
  local p=ADS.Advance(.7,false,.04,1)
  e.truthy(math.abs(ADS.Advance(p,true,.04,1)-.7)<.0001)
 end)
 t.test("optic levels and projected magnification match on every mount",function()
  local catalog=require(root.AttachmentCatalog)
  local Sights=require(root.SightDefinitions)
  local levels=require(root.WeaponAttachmentLevels)
  local Visual=require(game.ServerScriptService.Crossgrounds.ImportedWeaponVisuals)
  for id,power in {optics_xrk_operator_reflex_sight=1.35,optics_scout_combat_optic=2.75} do
   e.truthy(#catalog[id].compatible>0)
   for _,w in catalog[id].compatible do
    local fov=Sights.FOV(70,Sights.Get(w,id),1)
    e.truthy(math.abs(math.tan(math.rad(35))/math.tan(math.rad(fov/2))-power)<.001)
    e.truthy(levels[w][id]>levels[w].optics_solozero_mini_dot_sight)
    local model=assert(Visual.Build(w,{optic=id}))
    local lens=model:FindFirstChild("Accessory_"..id.."_Lens")
    e.truthy(lens and lens:GetAttribute("VisualAttachmentSlot")=="optic")
    model:Destroy()
   end
  end
 end)
 t.test("lateral patterns reset on a pause and punch reacts immediately",function()
  for _,id in {"m4a1","mp7","ak_47","ram_7","scar_h","oden"} do
   local profile=weapons[id].VisualRecoil
   local s=Spring.new()
   s:Kick(profile,s:Side(profile,1))
   e.equal(s.pitch>0,profile.Pattern=="Punch")
   s:Update(.1,profile)
   if profile.Pattern=="Horizontal" then e.equal(s:Side(profile,1),-1) end
   if profile.Pattern=="Diagonal" then e.equal(s:Side(profile,-1),1) end
   for _=1,30 do s:Update(.1,profile) end
   e.equal(s:Side(profile,-1),-1)
   e.truthy(math.abs(s.roll)+s.push+s.pitch<.001)
  end
 end)
 t.test("ten shots stay consistent at 30, 60 and 144 fps",function()
  for _,id in {"m4a1","mp7","ak_47","ram_7","scar_h","oden"} do
   local profile=weapons[id].VisualRecoil
   local function burst(fps)
    local s=Spring.new()
    local peak=0
    for frame=0,fps-1 do
     if math.floor(frame*10/fps)~=math.floor((frame-1)*10/fps) then s:Kick(profile,s:Side(profile,1)) end
     s:Update(1/fps,profile)
     peak=math.max(peak,s.pitch)
    end
    return peak
   end
   local ref=burst(60)
   for _,fps in {30,144} do e.truthy(math.abs(burst(fps)-ref)/ref<.10) end
  end
 end)
end
