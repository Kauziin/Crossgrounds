return function(t)
 local root=game.ReplicatedStorage
 local controls=require(root.ControlDefinitions)
 local profile=require(root.Crossgrounds.PreferenceProfile)
 local function migrate(bindings)
  return profile.Migrate({Version=2,ControlBindingVersion=2,Devices={Keyboard=bindings}})
 end
 t.test("default keyboard layout has no conflicting shortcuts",function()
  for id,action in controls.Actions do
   assert(controls:IsAllowed("Keyboard",action.Keyboard,id),id)
   for other,b in controls.Actions do
    if other~=id and b.Keyboard==action.Keyboard then assert(not controls:Conflicts(id,other),id.." / "..other) end
   end
  end
 end)
 t.test("old stock keys move together and leave gamepad intact",function()
  local p=migrate({BindMenuKeyboard="F2",BindVoteMenuKeyboard="M",BindKitMenuKeyboard="K"})
  for action,key in {Menu="M",VoteMenu="T",KitMenu="B",MenuPrevious="Q",MenuNext="E",Sprint="LeftShift",Crouch="LeftControl"} do
   assert(profile.Resolve(p,"Bind"..action.."Keyboard","ctf")==key,action)
  end
  assert(profile.Resolve(p,"BindMenuGamepad","ctf")=="DPadRight")
 end)
 t.test("custom shortcuts keep priority across migration and reload",function()
  local p=profile.Migrate(migrate({BindShoulderKeyboard="T",BindReloadInteractKeyboard="B",BindSprintKeyboard="H"}))
  local keys=p.Devices.Keyboard
  assert(keys.BindShoulderKeyboard=="T" and keys.BindReloadInteractKeyboard=="B" and keys.BindSprintKeyboard=="H")
  assert(keys.BindMenuKeyboard=="M" and keys.BindVoteMenuKeyboard~="M" and keys.BindVoteMenuKeyboard~="T")
  assert(keys.BindKitMenuKeyboard~="B")
  assert(migrate({BindMenuKeyboard="P"}).Devices.Keyboard.BindMenuKeyboard=="P")
 end)
end
