-- A round participant keeps its assigned modern weapon across lives.
local Arsenal={}
local Catalog=require(game.ReplicatedStorage.Crossgrounds.WeaponCatalog)
local Kits=require(game.ReplicatedStorage.KitDefinitions)
local Factory=require(game.ServerScriptService.MainGameScript.GameManager.WeaponFactory)
local Visuals=require(script.Parent.ImportedWeaponVisuals)
local pools={
 Runner={"mp5","mp7","uzi","p90","pp_19_bizon","aug"},
 Soldier={"m4a1","ak_47","cr_56_amax","grau_5_56","kilo_141","m13"},
 Guardian={"ax_50","hdr","dragunov"},
}
local decks,cursors={},{}
function Arsenal.Available(role)
 local ids={}
 for _,id in pools[role] or pools.Soldier do
  local entry=Catalog.Get(id)
  if entry and entry.combatId==id and Kits.Weapons[id] and Kits.Weapons[id].Kind=="Gun" then table.insert(ids,id) end
 end
 return ids
end
function Arsenal.BeginRound()
 decks={} cursors={}
 for role in pools do
  local ids=Arsenal.Available(role)
  for i=#ids,2,-1 do local j=math.random(i) ids[i],ids[j]=ids[j],ids[i] end
  decks[role]=ids cursors[role]=0
 end
end
function Arsenal.Assign(role)
 role=pools[role] and role or "Soldier"
 if not decks[role] then Arsenal.BeginRound() end
 local ids=decks[role] assert(#ids>0,"Sem armas modernas para "..role)
 cursors[role]+=1 return ids[(cursors[role]-1)%#ids+1]
end
function Arsenal.Create(id)
 local entry=Catalog.Get(id)
 assert(entry and entry.combatId==id,"Arma moderna sem definição: "..tostring(id))
 local tool=assert(Factory:Create(id),"Falha ao construir arma: "..id)
 local ok,result,err=pcall(Visuals.Apply,tool,id,{})
 if not ok or not result then tool:Destroy() error("Visual do bot "..id..": "..tostring(err or result)) end
 assert(tool:GetAttribute("VisualWeaponId")==id,"Visual moderno não aplicado: "..id)
 tool:SetAttribute("BotWeapon",true)
 return tool
end
return Arsenal
