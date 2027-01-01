local Client={}
local player=game.Players.LocalPlayer
local P=require(game.ReplicatedStorage.Crossgrounds.CareerPolicy)
local Catalog=require(game.ReplicatedStorage.Crossgrounds.UnlockCatalog)
local changed=Instance.new("BindableEvent") Client.Changed=changed.Event
local state, busy, queued, last = nil, false, false, -10
function Client.Refresh()
 if player:GetAttribute("CareerReady")~=true then return end
 if busy then queued=true return end
 busy=true
 task.delay(math.max(0,1-(os.clock()-last)),function()
  -- Changes before this request are already included in its server snapshot.
  queued=false
  local remotes=game.ReplicatedStorage.Crossgrounds:FindFirstChild("Remotes")
  local remote=remotes and remotes:FindFirstChild("CareerCommand")
  if remote and player:GetAttribute("CareerReady")==true then
   local action=player:GetAttribute("CareerUnlockRevision")~=nil and "unlocks" or "get"
   local ok,success,data=pcall(remote.InvokeServer,remote,action)
   if ok and success and type(data)=="table" then
    state=data
    changed:Fire()
   end
  end
  last=os.clock()
  busy=false
  if queued then Client.Refresh() end
 end)
end
function Client.Get() if player:GetAttribute("CareerReady")==true then return state end end
function Client.Allows(mode,id,weapon)
 if mode=="ctf"and player:GetAttribute("CTFPracticeRange")==true then return Catalog.Get(mode,id)~=nil,"Somente prévia / indisponível."end
 if player:GetAttribute("CareerReady")==nil then return true end
 if not state then Client.Refresh() return false,"Carregando desbloqueios..." end
 local item=Catalog.Get(mode,id,weapon) if not item then return false,"Somente prévia / indisponível." end
 if state.permanent[mode] and state.permanent[mode][id] then return true end
 if item.weaponLevel then
  local canonical=Catalog.Canonical(weapon or item.weaponId)
  return canonical~=nil and P.WeaponLevel(state.weapons[canonical] or 0)>=item.weaponLevel,"Requer arma nível "..item.weaponLevel
 end
 return state.accountUnlocked==true or P.Level(state.cycleXP,state.phase)>=item.level,"Requer conta nível "..item.level
end
player:GetAttributeChangedSignal("CareerReady"):Connect(Client.Refresh)
player:GetAttributeChangedSignal("CareerUnlockRevision"):Connect(Client.Refresh)
-- Compatibility while the server and client sources are updated independently.
player:GetAttributeChangedSignal("CareerCycleXP"):Connect(function()
 if player:GetAttribute("CareerUnlockRevision")==nil then Client.Refresh() end
end)
player:GetAttributeChangedSignal("CTFPracticeRange"):Connect(function()changed:Fire()end)
Client.Refresh()
return Client
