return function(t)
 local S=require(game.ServerScriptService.Crossgrounds.MapSpawns)
 local Selector=require(game.ServerScriptService.Crossgrounds.ArenaSpawnSelector)
 local Layout=require(game.ServerScriptService.Crossgrounds.ArenaSpawnLayout)
 local function scene(fn)
  local world=Instance.new('Folder')world.Name='ArenaSpawnSafetyQA'world.Parent=workspace
  local function part(position,size)
   local p=Instance.new('Part')p.Anchored=true p.Position=position p.Size=size p.Parent=world return p
  end
  local ok,err=pcall(fn,world,part)world:Destroy()if not ok then error(err)end
 end
 local origin=Vector3.new(8000,200,8000)
 local function candidate(id,d,v,a)
  return{cf=id,nearest=d,visible=v or 0,aimed=a or 0,recent=0,personal=0,death=0}
 end
 t.test('invisible clip ceilings cannot become Arena floors',function()scene(function(world,part)
  local floor=part(origin,Vector3.new(60,1,60))local cf=CFrame.new(origin+Vector3.new(0,4.1,0))
  t.expect.truthy(S.ArenaValidate(world,cf))floor.Transparency=1
  t.expect.truthy(S.Validate(world,cf))t.expect.falsy(S.ArenaValidate(world,cf))
 end)end)
 t.test('support covers the whole footprint at the map edge',function()scene(function(world,part)
  part(origin,Vector3.new(20,1,20))local cf=CFrame.new(origin+Vector3.new(9.5,4.1,0))
  t.expect.truthy(S.Validate(world,cf))t.expect.falsy(S.ArenaValidate(world,cf))
 end)end)
 t.test('exit rays cannot jump over an unsupported gap',function()scene(function(world,part)
  part(origin,Vector3.new(4,1,4))for i=0,7 do part(origin+Vector3.new(math.cos(i*math.pi/4),0,math.sin(i*math.pi/4))*9,Vector3.new(4,1,4))end
  local cf=CFrame.new(origin+Vector3.new(0,4.1,0))t.expect.truthy(S.SafeExits(world,cf))t.expect.falsy(S.ArenaExits(world,cf))
 end)end)
 t.test('Matrix ceiling and exterior are outside the reviewed layout',function()
  t.expect.falsy(Layout.Contains('matrix',CFrame.new(1800,83.6,340)))
  t.expect.falsy(Layout.Contains('matrix',CFrame.new(1902,-17.2,340)))
  t.expect.truthy(Layout.Contains('matrix',CFrame.new(1812,-17.2,349)))
 end)
 t.test('covered spawn wins over a distant enemy sightline',function()
  t.expect.equal(Selector.Choose({candidate('covered',35),candidate('exposed',140,1,1)},function()return .99 end),'covered')
 end)
 t.test('variety keeps lateral and nearer covered choices available',function()
  local counts={near=0,side=0,far=0}
  for i=1,900 do local id=Selector.Choose({candidate('near',35),candidate('side',60),candidate('far',140)},function()return(i-.5)/900 end)counts[id]+=1 end
  t.expect.truthy(counts.near>270 and counts.side>270 and counts.far<330)
 end)
 t.test('occupied points and empty pools have safe behavior',function()
  t.expect.equal(Selector.Choose({candidate('occupied',2),candidate('free',15,1,1)}),'free')
  t.expect.equal(Selector.Choose({}),nil)
 end)
 t.test('recent use and death penalize an area without forcing an opposite edge',function()
  local counts={used=0,fresh=0}
  for i=1,700 do
   local used=candidate('used',50)used.recent=1 used.death=1
   local id=Selector.Choose({used,candidate('fresh',50)},function()return(i-.5)/700 end)counts[id]+=1
  end
  t.expect.truthy(counts.used<80 and counts.fresh>620)
 end)
end
