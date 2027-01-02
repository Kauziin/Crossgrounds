return function(t)
 local Motion=require(game.ReplicatedStorage.Crossgrounds.FirstPersonLocomotion)
 local function advance(m,speed,blocked,slide,air,fps)
  fps=fps or 60
  for _=1,fps*2 do
   m:Update(1/fps,Vector3.new(0,90,-speed),not air,true,blocked,slide)
  end
  return m.run
 end
 t.test("speed changes pose through kit sprint speed",function()
  local m=Motion.new()
  local previous=0
  for _,speed in {10,13,18,25,30} do
   local run=advance(m,speed)
   t.expect.truthy(run>previous and run<=1)
   previous=run
  end
  t.expect.truthy(advance(m,0)<.001)
 end)
 t.test("slide and air remove strides, ADS preserves walking",function()
  local m=Motion.new()
  advance(m,25)
  advance(m,25,true)
  t.expect.truthy(m.run<.001 and m.walk>.99)
  advance(m,25,false,true)
  t.expect.truthy(m.walk<.001 and m.run<.001)
  advance(m,25)
  advance(m,25,false,false,true)
  t.expect.truthy(m.walk<.001 and m.run<.001)
 end)
 t.test("stride rate capped at 4.2 steps per second",function()
  local m=Motion.new()
  advance(m,100)
  local before=m.phase
  m:Update(.05,Vector3.new(100,0,0),true,true,false,false)
  t.expect.truthy(math.abs((m.phase-before)%(2*math.pi)-.21*math.pi)<.0001)
 end)
 t.test("sprint weight independent of frame rate",function()
  for _,fps in {30,60,144} do
   t.expect.truthy(math.abs(advance(Motion.new(),25,false,false,false,fps)-24.4/29.4)<.001)
  end
 end)
 t.test("nine weapon families and legacy fallback",function()
  local tool=Instance.new("Tool")
  local m=Motion.new()
  local seen={}
  for _,id in {"m4a1","mp5","ax_50","pkm","kar98k","model_680","m1911","riot_shield","combat_knife"} do
   tool:SetAttribute("VisualWeaponId",id)
   m:SetTool(tool)
   t.expect.truthy(not seen[m.profile])
   seen[m.profile]=id
  end
  tool:SetAttribute("VisualWeaponId","legacy_SPAS12")
  m:SetTool(tool)
  t.expect.equal(seen[m.profile],"model_680")
  tool:Destroy()
 end)
end
