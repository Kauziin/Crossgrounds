-- Reservations bridge attribute replication and acknowledgements, including reordering.
local Prediction={} Prediction.__index=Prediction
local function decode(raw)
 if typeof(raw)~="string" then return end
 local version,ammo,last=raw:match("^(%d+):(%d+):(%d+)$")
 return tonumber(version),tonumber(ammo),tonumber(last)
end
function Prediction.new() return setmetatable({pending={},versions=setmetatable({},{__mode="k"})},Prediction) end
function Prediction:Available(tool)
 local version,ammo,last=decode(tool:GetAttribute("ShotAmmoSnapshot"))
 local known=self.versions[tool]
 if known and known.version>=(version or 0) then version,ammo,last=known.version,known.ammo,known.last end
 -- Before the first snapshot, retain the initial magazine across split attribute updates.
 if not version then
  ammo=tool:GetAttribute("Ammo")
  if ammo==nil then return 0 end
  self.versions[tool]={version=0,ammo=ammo,last=0}
 end
 for id,p in self.pending do if p.tool==tool and id>(last or 0) then ammo-=1 end end
 return math.max(0,ammo)
end
function Prediction:Reserve(id,tool,now) self:Available(tool) self.pending[id]={tool=tool,at=now} end
function Prediction:Confirm(message)
 local p=self.pending[message.shotId] if not p then return end
 local tool=p.tool
 if message.tool~=tool then return end
 local version,ammo,last=decode(message.snapshot)
 if version then
  local known=self.versions[tool]
  if not known or version>=known.version then self.versions[tool]={version=version,ammo=ammo,last=last} end
 end
 self.pending[message.shotId]=nil
end
function Prediction:Prune(now)
 for id,p in self.pending do if not p.tool.Parent or now-p.at>3 then self.pending[id]=nil end end
end
function Prediction:Clear() table.clear(self.pending) end
return Prediction
