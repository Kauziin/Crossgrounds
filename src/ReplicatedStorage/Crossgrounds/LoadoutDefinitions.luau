local Kits=require(game.ReplicatedStorage.KitDefinitions)
local Loadouts={Names={arena={}}}
function Loadouts.List(mode)
 local out={}
 if mode~="arena" then return out end
 for i,id in Kits.ArenaPistolVisuals do
  table.insert(out,{id=id,number=i,name=Loadouts.Names.arena[id] or ("Loadout "..i),class="PISTOLA",
   primary=Kits.ArenaPistolNames[id],primaryAsset=id,secondaryAsset="Sword",secondary=Kits.Weapons.Sword.Name})
 end
 return out
end
function Loadouts.Valid(mode,id) return mode=="arena" and typeof(id)=="string" and Kits:IsPistolVisual(id) or false end
function Loadouts.ActiveAttribute() return "ArenaPistolVisual" end
function Loadouts.PendingAttribute() return "PendingArenaLoadout" end
return Loadouts
